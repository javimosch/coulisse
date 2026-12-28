#!/bin/sh
# tests without a test PC: the reader on fixtures, shot's exit codes with stand-in scripts.   tests/check.sh [BINARY]
SRC=$(cd "$(dirname "$0")/.."; pwd); B=$(realpath "${1:-$(dirname "$0")/../coulisse}"); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"; git init -q; export HOME="$T/home"; mkdir -p "$HOME"; bad=0; n=0
ok() { n=$((n+1)); }; no() { n=$((n+1)); bad=$((bad+1)); echo "FAIL: $1"; }
has() { if printf '%s' "$2" | grep -qF -- "$3"; then ok; else no "$1: wanted '$3' in: $(printf '%s' "$2" | head -c 300)"; fi; }
code() { "$@" >/dev/null 2>&1; echo $?; }
is() { if [ "$2" = "$3" ]; then ok; else no "$1: $2, wanted $3"; fi; }
long() { printf 'x%s = %s; ' 1 1 2 2 3 3 4 4 5 5 6 6 7 7 8 8 9 9 10 10 11 11 12 12 13 13 14 14 15 15; }
printf '#define WIDE_ONE (1 + 2)\n// adds }\nfloat add(float a, float b) { float s = a + b; /* { */ %s return s; }\nstatic const char *S = "}{";\nstruct P { int a; } pp;\n' "$(long)" > a.glsl
printf 'func f(a) (r) { r = a + 1 }                 // one more\nvar g = []int{1, 2}\nfunc g2() {\n    x := "}"\n}\ntype T struct { a int }\n' > b.src
o=$("$B" src a.glsl --func add); has func "$o" "float add(float a, float b) {"; has split "$o" "return s;"; has own_line "$o" "x3 = 3;"
is widest "$(printf '%s' "$o" | awk 'length>130' | wc -l | tr -d ' ')" 0
o=$("$B" src a.glsl --func WIDE_ONE); has define "$o" "#define WIDE_ONE (1 + 2)"
o=$("$B" src a.glsl --list); has list "$o" "static const char *S"; has list_comment "$o" "adds }"; has list_struct "$o" "pp"
o=$("$B" src b.src --func g2); has mfl "$o" 'x := "}"'
o=$("$B" src b.src --list); has mfl_list "$o" "func f(a) (r)"; has mfl_type "$o" "type T struct"
o=$("$B" src . --list --match add); has list_dir "$o" "a.glsl (1)"
o=$("$B" src . --uses add); has uses "$o" "a.glsl"
is missing_name "$(code "$B" src a.glsl --func nothing)" 92
is missing_file "$(code "$B" src none.glsl --func add)" 92
is bad_flag "$(code "$B" src a.glsl --nope)" 80
is no_config "$(code "$B" shot x)" 92
has error_json "$("$B" --json src a.glsl --func nothing)" '"type":"not_found"'
# shot with stand-ins: a draw script that "draws" what MODE says
cat > draw.sh <<'EOT'
out=$1; shift
case "$MODE" in busy) echo "PC busy: someone"; exit 75;; empty) exit 0;; flat) for s in "$@"; do convert -size 64x48 xc:black "$out/$(echo $s | tr : _).png"; done;; esac
[ "$MODE" = good ] && for s in "$@"; do convert -size 64x48 gradient:red-blue "$out/$(echo $s | tr : _).png"; echo "gpu: step 1 hash 2, ready in 1 s, 13.5 ms a picture, 9 MB"; done
exit 0
EOT
printf '{"build":{"cmd":"echo \\"ERROR: a.glsl:3: oops\\" > $OUT/b.log; exit 1","log":"b.log"},"draw":{"cmd":"sh draw.sh \\"$OUT\\" $SPECS"},"places":[{"name":"p","walk":"w","views":[{"name":"v","step":1}]}]}' > .coulisse.json
is build_failed "$(code "$B" shot p --build)" 101
has build_lines "$("$B" shot p --build 2>&1)" "a.glsl:3: oops"
is busy "$(code env MODE=busy "$B" shot p)" 100
is empty "$(code env MODE=empty "$B" shot p)" 102
is flat "$(code env MODE=flat "$B" shot p)" 102
o=$(MODE=good "$B" shot p 2>/dev/null); has good "$o" "13.5 ms OVER 12.0"; has sheet "$o" "sheet: "
o=$(MODE=good "$B" shot p --beside home/.cache/coulisse/*/p/v.png --json 2>/dev/null); has json_ref "$o" '"ref_lum":'; is json_valid "$(printf '%s' "$o" | python3 -c 'import json,sys;json.load(sys.stdin);print("yes")')" yes
sed -i 's/"draw":/"time":{"cmd":"echo step 1 900 1300 800 700"},"draw":/' .coulisse.json
o=$("$B" time p 2>/dev/null); has time_over "$o" "1 views over 12.0"; has time_worst "$o" "step 1 right 13.0 ms"
is no_view "$(code "$B" shot p w)" 92
sed -i 's/"views":\[{"name":"v","step":1}\]/"views":[{"name":"v","step":1},{"name":"u","step":2}]/' .coulisse.json
o=$(MODE=good "$B" shot p v u --at 5,5 2>/dev/null); has at_both "$o" "drew 2/2"
has guide "$("$B" guide --text)" "coulisse shot"
is guide_json "$("$B" guide | python3 -c 'import json,sys;json.load(sys.stdin);print("yes")')" yes
has error_typed "$("$B" nothing 2>&1)" '"type":"unknown_command"'
# put stands in a queue with 'wait' (take is refused while others wait); the PC here does not exist
cat > q.sh <<'EOT'
echo "$1" >> verbs
case "$1" in take) [ -f got ] && echo yours || echo "HELD by x";; wait) touch got; echo yours;; who) echo me;; esac
EOT
mkdir -p built && touch built/a.exe
printf '{"pc":{"ssh":"nowhere.invalid","dir":"x"},"put":{"root":"C:\\\\x","lock":"q.sh"}}' > .coulisse.json
mkdir -p bin; printf '#!/bin/sh\nfor a; do case "$a" in *"echo THERE"*) echo "$PCSAYS";; *tasklist*) echo "nothing";; esac; done\ncat >/dev/null 2>&1; exit 0\n' > bin/ssh; printf '#!/bin/sh\nexit 0\n' > bin/scp; chmod +x bin/ssh bin/scp
PCSAYS=THERE PATH="$PWD/bin:$PATH" "$B" put built --name t --wait 30 >/dev/null 2>&1; has queue_wait "$(tr '\n' ' ' < verbs)" "take wait take "
# a folder that is new there takes no turn and frees none
rm -f verbs got; PCSAYS=NONE PATH="$PWD/bin:$PATH" "$B" put built --name t --no-start >/dev/null 2>&1; is new_folder_no_turn "$(cat verbs 2>/dev/null)" ""
# shared lane: the draw script is told, no times
cd "$T"; printf '{"draw":{"cmd":"echo shared=$COULISSE_SHARED >> seen; MODE=good sh draw.sh \\"$OUT\\" $SPECS"},"time":{"cmd":"true"},"places":[{"name":"p","walk":"w","views":[{"name":"v","step":1}]}]}' > .coulisse.json
o=$("$B" shot p --shared 2>/dev/null); has shared_says "$o" "no time: shared lane"; is shared_no_ms "$(printf '%s' "$o" | grep -c ' ms')" 0; has shared_env "$(cat seen)" "shared=1"
is shared_times "$(code "$B" shot p --shared --times)" 80; is shared_time "$(code "$B" time p --shared)" 80
# the example a stranger starts from
cp -r "$SRC/examples/hello" "$T/hello"; cd "$T/hello"; git init -q
o=$("$B" shot yard --build 2>/dev/null); has example_shot "$o" "sheet: "; has example_ms "$o" " ms  lum "
o=$("$B" time yard 2>/dev/null); has example_time "$o" "dearest:"
has example_src "$("$B" src scene.glsl --func sky)" "vec3 sky"
echo "$((n-bad)) of $n passed"; [ $bad = 0 ]
