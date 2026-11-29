# fastfetch that adapts to the terminal width:
#   wide    -> big gradient logo
#   medium  -> small gradient logo
#   narrow  -> no logo
function qsfetch --description "fastfetch that adapts to the terminal width"
    set -l cfg ~/.config/fastfetch

    # Tiled windows open at one size and get resized a moment later.
    # Wait until the real width stops changing before measuring.
    set -l cols 0
    set -l now $COLUMNS
    for i in (seq 20)
        set now (stty size </dev/tty 2>/dev/null | string split ' ')[2]
        test -z "$now"; and set now $COLUMNS
        test "$now" = "$cols"; and break
        set cols $now
        sleep 0.05
    end
    set cols $now

    set -l widest 0
    for line in (fastfetch -c $cfg/compact.jsonc --pipe true 2>/dev/null)
        set -l n (string length --visible -- $line)
        test $n -gt $widest; and set widest $n
    end

    if test $cols -ge (math $widest + 44)
        fastfetch
    else if test $cols -ge (math $widest + 27)
        fastfetch -c $cfg/small.jsonc
    else
        fastfetch -c $cfg/compact.jsonc
    end
end
