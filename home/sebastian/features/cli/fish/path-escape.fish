# Auto-escape spaces and special characters in paths typed or pasted on the command line.

function __path_expand_tilde
    string replace -r -- '^~(?=/|$)' $HOME $argv[1]
end

# Space: insert "\ " when the current token plus a space is a prefix of an
# existing path and the token alone is not a path; otherwise behave normally.
function __path_aware_space
    if commandline --search-field >/dev/null
        commandline --search-field -i -- ' '
        return
    end

    set -l tok (commandline -ct | string collect)
    if string length -q -- $tok
        and test (__fish_tokenizer_state -- $tok) = normal
        set -l path (__path_expand_tilde (string unescape -- $tok))
        if not test -e "$path"
            set -l matches "$path "*
            if set -q matches[1]
                commandline -i -- '\ '
                return
            end
        end
    end
    commandline -i -- ' '
    commandline -f expand-abbr
end

# Paste (Ctrl+V and terminal bracketed paste): escape single-line pastes that
# name an existing path, unless the cursor is inside quotes.
# Copy the original only once: after a second `source` the copy would be this
# wrapper, which would then call itself forever.
functions -q __path_escape_orig_paste
or functions -c __fish_paste __path_escape_orig_paste
function __fish_paste
    set -l data (string trim -- $argv[1])
    if test (count $data) -eq 1
        and not commandline --search-field >/dev/null
        and test (__fish_tokenizer_state -- (commandline -ct | string collect)) = normal
        and test -e (__path_expand_tilde $data)
        set -l rest (string replace -r -- '^~/' '' $data)
        set -l prefix ""
        test "$rest" != "$data"; and set prefix '~/'
        set -l escaped $prefix(string escape -- $rest)
        if test "$escaped" != "$data"
            commandline --insert-smart -- $escaped
            return
        end
    end
    __path_escape_orig_paste $argv
end

bind -M insert space __path_aware_space
