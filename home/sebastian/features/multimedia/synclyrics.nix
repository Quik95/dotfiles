{pkgs, ...}: {
  home.packages = [
    (pkgs.writeShellApplication {
      name = "synclyrics";
      runtimeInputs = [pkgs.python3Packages.syncedlyrics pkgs.ffmpeg];
      text = ''
        dir="''${1:-.}"
        mapfile -d "" -t files < <(find "$dir" -maxdepth 1 -name "*.mp3" -print0 | sort -z)
        total=''${#files[@]}

        if [ "$total" -eq 0 ]; then
          echo "Brak plików .mp3 w: $dir"
          exit 1
        fi

        i=0
        found=0
        for f in "''${files[@]}"; do
          i=$((i+1))
          if ! artist=$(ffprobe -v quiet -show_entries format_tags=artist -of default=nk=1:nw=1 "$f") ||
            ! title=$(ffprobe -v quiet -show_entries format_tags=title -of default=nk=1:nw=1 "$f"); then
            printf "[%d/%d] BŁĄD: nie można odczytać %s\n" "$i" "$total" "$(basename "$f")"
            continue
          fi
          # ffprobe exits 0 when a tag is missing.
          if [ -z "$artist" ] || [ -z "$title" ]; then
            printf "[%d/%d] SKIP: brak tagów artist/title w %s\n" "$i" "$total" "$(basename "$f")"
            continue
          fi
          lrc="''${f%.mp3}.lrc"

          if [ -s "$lrc" ]; then
            printf "[%d/%d] SKIP: %s\n" "$i" "$total" "$title"
            continue
          fi

          printf "[%d/%d] %s — %s - %s\n" "$i" "$total" "$(basename "$f")" "$artist" "$title"
          # syncedlyrics exits 0 even when it finds nothing, so check the file.
          syncedlyrics "$artist $title" -o "$lrc" --synced-only 2>/dev/null || true
          if [ -s "$lrc" ]; then
            found=$((found+1))
          else
            printf "       brak wyników\n"
            rm -f "$lrc"
          fi
        done

        echo "Gotowe: $found nowych lyrics z $total plików"
      '';
    })
  ];
}
