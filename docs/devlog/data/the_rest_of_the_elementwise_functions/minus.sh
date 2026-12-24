# Minus two squared, asked to the languages of this machine: is it -(2^2) or (-2)^2?
# Writes minus.txt (24 December 2026), whose first line is a comment. `|` separates the columns.
say() { printf '%s|%s|%s\n' "$1" "$2" "$3"; }
say "Python" "-2 ** 2" "$(python3 -c 'print(-2 ** 2)')"
say "Ruby" "-2 ** 2" "$(ruby -e 'puts(-2 ** 2)')"
say "Perl" "-2 ** 2" "$(perl -e 'print -2 ** 2')"
say "PHP" "-2 ** 2" "$(php -r 'echo -2 ** 2;')"
say "awk" "-2 ^ 2" "$(awk 'BEGIN { print -2 ^ 2 }')"
say "JavaScript" "-2 ** 2" "$(node -e 'try { console.log(eval("-2 ** 2")) } catch (e) { console.log("does not compile") }')"
say "bc" "-2 ^ 2" "$(echo '-2 ^ 2' | bc)"
cat > /tmp/minus_two.nim <<'N'
import std/math
let two = 2
echo -two ^ 2
N
say "Nim" "-two ^ 2" "$(nim r --hints:off /tmp/minus_two.nim 2>/dev/null)"
