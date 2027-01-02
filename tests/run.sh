#!/bin/sh
# Cabtalk's tests:
#
#   elision: lines of Latin (Virgil's among them), shown with their
#   elisions marked and as they're said (tests/el.cby, el.expected);
#   what you know: words met, used and asked about, kept and read back;
#   its window run by a script with no screen, talking with a pretend
#   companion (tests/pretend.txt): it begins; a line typed and sent, put
#   right; a word tapped, its meaning, and asked about; the English
#   hidden in the settings; the conversation kept for next time; and with
#   a pretend Gemini (tests/gemini.py): the key sent as Google wants it,
#   the instructions, the words known, and its answer shown.
#
#   tests/run.sh ./cabtalk [where-to-put-the-pictures]
set -u
EXE=${1:-./cabtalk}
case $EXE in /*) ;; *) EXE=$PWD/$EXE ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'kill $GEMINI 2>/dev/null; rm -rf "$WORK"' EXIT
GEMINI=
fails=0
fail() { echo "FAIL: $*"; echo "--- what it said"; cat "$WORK/out"; fails=$((fails + 1)); }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
said() { grep -qx -- "$1" "$WORK/out"; }
export CABTALK_TELL=1 LANG=C.UTF-8 SDL_VIDEO_DRIVER=${SDL_VIDEO_DRIVER:-offscreen}
export HOME="$WORK/home" XDG_CONFIG_HOME="$WORK/home/.config" XDG_DATA_HOME="$WORK/home/.local/share"
# (not your desktop's keyring, with your own key in it: no session bus)
unset DBUS_SESSION_BUS_ADDRESS
export XDG_RUNTIME_DIR="$WORK/run"
mkdir -p "$HOME" "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
run() { CABBY_GUI_SCRIPT="wait 300; $1 close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "the window: $1"; }

# elision, and what you know
cabby "$HERE/el.cby" >"$WORK/el" 2>&1 || { echo "--- el.cby"; cat "$WORK/el"; }
if diff -u "$HERE/el.expected" "$WORK/el" >"$WORK/out"; then ok "elision: marked and said (Virgil, est, h, iam, interjections, full stops)"; else fail "elision"; fi
mkdir -p "$WORK/known"
[ "$(cabby "$HERE/kt.cby" "$WORK/known" 2>&1)" = "amīcus | via | 1" ] || { cabby "$HERE/kt.cby" "$WORK/known" >"$WORK/out" 2>&1; fail "what you know: kept, the best known, those to bring back"; }
ok "what you know: met, used, asked about, kept"

# a pretend companion: it begins; a line typed and sent, put right; a word
# tapped (amīce); the English hidden; kept for next time
export CABTALK_PRETEND="$HERE/pretend.txt"
run "$(shot begun) press 1 200 790; text Citharam lūdō et discipulōs doceō; key enter; wait 300; $(shot talked)"
said "lines 0, known 0, answering pretend" || fail "it starts with nothing said"
said "said: Salvē, amīce! Ego sum Lūcia. Quid hodiē agis?" || fail "the companion begins"
said "you: Citharam lūdō et discipulōs doceō" || fail "a line typed and sent"
said "said: Optimē! Multum ego quoque amō mūsicam. Cantāsne?" || fail "the companion answers"
grep -q '"correction":"Citharā lūdō et discipulōs doceō."' "$HOME/.local/share/cabtalk/talk.json" || fail "your line put right, kept ($(cat "$HOME/.local/share/cabtalk/talk.json"))"
grep -q "^discipulus	" "$HOME/.local/share/cabtalk/known.tsv" || fail "the words you used, known ($(cat "$HOME/.local/share/cabtalk/known.tsv"))"
ok "a pretend companion: it begins, a line sent and put right, the words you used kept"

# (where amīce is, as this computer's font lays it out: the first line's second word)
(CABTALK_TELL_ZONES=1 run "wait 50;") || exit 1
AT=$(grep -m1 "^zone word 0 1 at " "$WORK/out" | sed 's/^zone word 0 1 at //')
run "$(shot again) press 1 ${AT:-100 316}; wait 50; $(shot word)"
said "lines 3, known 2, answering pretend" || fail "the conversation kept for next time ($(head -1 "$WORK/out"))"
said "word amīce: amīcus, friend" || fail "a word tapped: its card ($(grep -E "tap|word" "$WORK/out"))"
ok "kept for next time; a word tapped, its meaning"

run "press 1 481 42; wait 50; $(shot settings) press 1 300 353; wait 50; key escape; wait 50; $(shot no-english)"
grep -q "english = no\|english no" "$XDG_CONFIG_HOME/cabtalk/settings" 2>/dev/null || fail "the English hidden, kept ($(grep -E 'tap|setting' "$WORK/out"))"
ok "the settings: the English hidden"
unset CABTALK_PRETEND

# a pretend Gemini: the key sent as Google wants it, the instructions, the
# words known with your line; its answer shown
if command -v python3 >/dev/null; then
	PORT=$((20000 + $$ % 20000))
	python3 "$HERE/gemini.py" "$PORT" "$WORK/gemini.log" &
	GEMINI=$!
	sleep 1
	rm -rf "$HOME/.local/share/cabtalk/talk.json"
	printf 'secret-key-123' >"$HOME/.local/share/cabtalk/gemini-key"
	(CABTALK_GEMINI="http://127.0.0.1:$PORT" run "wait 1500; press 1 200 790; text Rōmae habitō; key enter; wait 1500; $(shot gemini)") || exit 1
	grep -qx "path /v1beta/models/gemini-3.8-flash:generateContent" "$WORK/gemini.log" || fail "Gemini: its address ($(head -3 "$WORK/gemini.log"))"
	grep -qx "key secret-key-123" "$WORK/gemini.log" || fail "Gemini: the key, in x-goog-api-key"
	grep -qx "json application/json" "$WORK/gemini.log" || fail "Gemini: asked for JSON"
	grep -qx "temperature 1\(.0\)\?" "$WORK/gemini.log" || fail "Gemini: its temperature left at 1 ($(grep temperature "$WORK/gemini.log"))"
	grep -qx "thinking LOW" "$WORK/gemini.log" || fail "Gemini: told to think only a little ($(grep thinking "$WORK/gemini.log"))"
	grep -qx "schema OBJECT" "$WORK/gemini.log" || fail "Gemini: given the answer's form"
	grep -qx "most 4096" "$WORK/gemini.log" || fail "Gemini: a limit on the answer"
	grep -q "^status 200 after " "$HOME/.local/share/cabtalk/gemini.log" || fail "Gemini: each try written down ($(cat "$HOME/.local/share/cabtalk/gemini.log" 2>/dev/null))"
	grep -q "^instructions You are Lūcia" "$WORK/gemini.log" || fail "Gemini: the instructions"
	grep -q "^turn user: \[Words the learner knows: .*discipulus.*\] *Rōmae habitō$" "$WORK/gemini.log" || fail "Gemini: your line, with the words you know ($(grep turn "$WORK/gemini.log" | tail -2))"
	said "said: Salvē! Ubi habitās?" || fail "Gemini's answer shown"
	ok "a pretend Gemini: its address, the key, the instructions, the words known; its answer"
	# the playground: just the Latin (a short form, a short limit)
	: >"$WORK/gemini.log"
	(CABTALK_GEMINI="http://127.0.0.1:$PORT" run "press 1 390 41; wait 100; press 1 200 790; text Salvē; key enter; wait 1500") || exit 1
	said "mode playground" || fail "the playground, chosen ($(grep tap "$WORK/out"))"
	grep -qx "most 512" "$WORK/gemini.log" || fail "the playground: a short limit ($(grep most "$WORK/gemini.log"))"
	grep -q "^instructions You are Lūcia" "$WORK/gemini.log" || fail "the playground: its instructions"
	grep -q "^path /v1beta/models/gemini-3.8-flash:generateContent$" "$WORK/gemini.log" || fail "the playground: its model ($(grep path "$WORK/gemini.log"))"
	grep -qx "thinking level LOW" "$WORK/gemini.log" || fail "the playground: thinking a little"
	ok "the playground: just the Latin, asked for quickly"
	# a line said aloud: its recording sent with the conversation, heard and
	# answered in one asking
	: >"$WORK/gemini.log"
	OUT=$(CABTALK_GEMINI="http://127.0.0.1:$PORT" cabby "$HERE/heard.cby" "$WORK/said.wav" 2>&1)
	echo "$OUT" | grep -qx "heard: Rōmae habitō." || fail "said aloud: what was heard, given back ($OUT)"
	grep -qx "audio yes" "$WORK/gemini.log" || fail "said aloud: the recording sent with it"
	ok "a line said aloud: heard and answered in one asking"
	kill $GEMINI
else
	echo "skip a pretend Gemini (no python3)"
fi

[ "$fails" = 0 ] || { echo "$fails failed"; exit 1; }
echo "all passed"
