set -euo pipefail

input="$(cat)"
[ -z "$input" ] && exit 0

c_reset=$'\033[0m'
c_sep=$'\033[90m'
c_cyan=$'\033[36m'
c_blue=$'\033[34m'
c_magenta=$'\033[35m'
c_yellow=$'\033[33m'
c_bright_blue=$'\033[94m'
c_green=$'\033[32m'

sep="${c_sep} | ${c_reset}"

make_bar() {
  awk -v p="$1" -v w="$2" 'BEGIN {
    if (p < 0) p = 0
    if (p > 100) p = 100
    filled = int((p / 100.0) * w + 0.5)
    if (filled > w) filled = w
    out = ""
    for (i = 0; i < filled; i++) out = out "█"
    for (i = filled; i < w; i++) out = out "░"
    printf "%s", out
  }'
}

fmt_tokens() {
  awk -v n="$1" 'BEGIN {
    if (n >= 1000000) printf "%.1fM", n / 1000000.0
    else if (n >= 1000) printf "%.0fk", n / 1000.0
    else printf "%.0f", n
  }'
}

fmt_duration() {
  local secs="$1"
  local d=$((secs / 86400))
  local h=$(((secs % 86400) / 3600))
  local m=$(((secs % 3600) / 60))
  if ((d > 0)); then
    printf '%dd %dhr %dm' "$d" "$h" "$m"
  elif ((h > 0)); then
    printf '%dhr %dm' "$h" "$m"
  else
    printf '%dm' "$m"
  fi
}

join_segments() {
  local out=""
  local seg
  for seg in "$@"; do
    if [ -n "$out" ]; then
      out+="${sep}"
    fi
    out+="$seg"
  done
  printf '%s' "$out"
}

mapfile -t fields < <(
  jq -r '
    (.model.display_name // .model.id // ""),
    (.model.effort // ""),
    ((.context_window.context_window_size // 0) | tostring),
    ((.context_window.used_percentage // -1) | tostring),
    (if .context_window.current_usage != null then
      ((.context_window.current_usage.input_tokens // 0)
       + (.context_window.current_usage.cache_creation_input_tokens // 0)
       + (.context_window.current_usage.cache_read_input_tokens // 0))
     else -1 end | tostring),
    (.workspace.current_dir // .cwd // ""),
    (.vim.mode // ""),
    ((.terminal_width // 120) | tostring)
  ' <<< "$input"
)

model_name="${fields[0]:-}"
model_effort="${fields[1]:-}"
ctx_size="${fields[2]:-0}"
ctx_pct="${fields[3]:--1}"
ctx_used="${fields[4]:--1}"
cwd="${fields[5]:-}"
vim_mode="${fields[6]:-}"
term_width="${fields[7]:-120}"

line1=()

if [ -n "$model_name" ]; then
  if [ -n "$model_effort" ] && [[ "${model_name,,}" != *"(${model_effort,,})"* ]]; then
    model_label="Model: ${model_name} (${model_effort})"
  else
    model_label="Model: ${model_name}"
  fi
  line1+=("${c_cyan}${model_label}${c_reset}")
fi

if ((ctx_size > 0)); then
  if [ "$ctx_pct" != "-1" ]; then
    ctx_used="$(awk -v s="$ctx_size" -v p="$ctx_pct" 'BEGIN { printf "%.0f", (s * p) / 100.0 }')"
  elif ((ctx_used >= 0)); then
    ctx_pct="$(awk -v u="$ctx_used" -v s="$ctx_size" 'BEGIN { printf "%.1f", (u / s) * 100.0 }')"
  else
    ctx_used="0"
    ctx_pct="0"
  fi
  ctx_pct_int="$(awk -v p="$ctx_pct" 'BEGIN { printf "%.0f", p }')"
  ctx_bar="$(make_bar "$ctx_pct" 16)"
  ctx_used_fmt="$(fmt_tokens "$ctx_used")"
  ctx_size_fmt="$(fmt_tokens "$ctx_size")"
  line1+=("${c_blue}Context: [${ctx_bar}] ${ctx_used_fmt}/${ctx_size_fmt} (${ctx_pct_int}%)${c_reset}")
elif [ "$ctx_pct" != "-1" ]; then
  ctx_pct_int="$(awk -v p="$ctx_pct" 'BEGIN { printf "%.0f", p }')"
  ctx_bar="$(make_bar "$ctx_pct" 16)"
  line1+=("${c_blue}Context: [${ctx_bar}] (${ctx_pct_int}%)${c_reset}")
fi

if [ -n "$cwd" ] && [ -d "$cwd" ] && git -C "$cwd" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch="$(git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null || git -C "$cwd" rev-parse --short HEAD 2>/dev/null || true)"
  if [ -n "$branch" ]; then
    line1+=("${c_magenta}⎇ ${branch}${c_reset}")
  fi
  read -r added deleted < <(
    {
      git -C "$cwd" diff --numstat 2>/dev/null || true
      git -C "$cwd" diff --cached --numstat 2>/dev/null || true
    } | awk '$1 ~ /^[0-9]+$/ && $2 ~ /^[0-9]+$/ { a += $1; d += $2 } END { printf "%d %d\n", a + 0, d + 0 }'
  )
  line1+=("${c_yellow}(+${added},-${deleted})${c_reset}")
fi

mapfile -t quota_rows < <(
  jq -r '
    (.quota // {})
    | to_entries
    | map(select(((.value.disabled // false) | not) and (.value.remaining_fraction != null) and ((.key | ascii_downcase | test("^3p(-|$)")) | not)))
    | sort_by(.value.reset_in_seconds // 999999999)
    | .[]
    | "\(.key)\u001f\(.value.remaining_fraction)\u001f\(.value.reset_in_seconds // -1)"
  ' <<< "$input"
)

weekly_count=0
short_count=0
for row in "${quota_rows[@]}"; do
  IFS=$'\x1f' read -r q_key _ _ <<< "$row"
  case "${q_key,,}" in
    *weekly*|*7d*|*week*) weekly_count=$((weekly_count + 1)) ;;
    *5h*|*session*|*short*) short_count=$((short_count + 1)) ;;
  esac
done

quota_bar_width=16
if ((term_width >= 150)); then
  if (( ${#quota_rows[@]} <= 1 )); then
    quota_bar_width=32
  else
    quota_bar_width=24
  fi
elif ((term_width < 110)); then
  quota_bar_width=10
fi

line2=()

for row in "${quota_rows[@]}"; do
  IFS=$'\x1f' read -r q_key q_rem q_reset <<< "$row"
  used_pct="$(awk -v r="$q_rem" 'BEGIN { u = (1.0 - r) * 100.0; if (u < 0) u = 0; if (u > 100) u = 100; printf "%.1f", u }')"
  q_bar="$(make_bar "$used_pct" "$quota_bar_width")"
  q_label="$q_key"
  reset_label="Reset"
  case "${q_key,,}" in
    *weekly*|*7d*|*week*)
      if ((weekly_count == 1)); then
        q_label="Weekly"
        reset_label="Weekly Reset"
      fi
      ;;
    *5h*|*session*|*short*)
      if ((short_count == 1)); then
        q_label="5h"
        reset_label="Reset"
      fi
      ;;
  esac
  seg="${c_bright_blue}${q_label}: [${q_bar}] ${used_pct}%"
  if [[ "$q_reset" =~ ^[0-9]+$ ]] && ((q_reset > 0)); then
    seg+=" ${reset_label}: $(fmt_duration "$q_reset")"
  fi
  seg+="${c_reset}"
  line2+=("$seg")
done

if [ -n "$vim_mode" ]; then
  case "$vim_mode" in
    INSERT) vim_badge="v-I" ;;
    NORMAL) vim_badge="v-N" ;;
    VISUAL|"VISUAL LINE") vim_badge="v-V" ;;
    *) vim_badge="v-${vim_mode:0:1}" ;;
  esac
  line2+=("${c_green}${vim_badge}${c_reset}")
fi

if (( ${#line1[@]} > 0 )); then
  join_segments "${line1[@]}"
  printf '\n'
fi
if (( ${#line2[@]} > 0 )); then
  join_segments "${line2[@]}"
  printf '\n'
fi
