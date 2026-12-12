# Open follow-ups from every Backlog.md board, shown in every new interactive
# shell: the home board in ~/backlog and each repo board at
# ~/Developer/<owner>/<repo>/backlog, found at each start. A board's whole
# list shows when the shell starts inside its folder (always, for the home
# board), only the count anywhere else. A Claude Code start hook shows the
# same lists.
status is-interactive; or return

function __todo_board --argument-names label root
    test -d $root/backlog/tasks; or return
    set -l open (sh -c 'cd "$1" && exec backlog task list --plain --exclude-status Done' sh $root 2>/dev/null | string match -r '^\s+[A-Za-z]+-[0-9]+ .*')
    test (count $open) -gt 0; or return
    if string match -q -- $root $PWD; or string match -q -- "$root/*" $PWD
        echo "$label follow-ups: "(count $open)
        printf '%s\n' $open
    else
        echo "$label follow-ups: "(count $open)" (cd "(string replace -- $HOME '~' $root)", then: backlog board)"
    end
end

function fish_greeting
    command -q backlog; or return
    __todo_board Home $HOME
    for tasks in $HOME/Developer/*/*/backlog/tasks
        set -l repo (string replace -r -- '/backlog/tasks$' '' $tasks)
        __todo_board (path basename -- $repo) $repo
    end
end
