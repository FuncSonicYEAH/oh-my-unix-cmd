#!/bin/sh
# test.sh - automated tests for oh my unix cmd.
#
# Covers the omuc manager (init/theme/plugin/doctor/off/update/errors) and,
# when a cmd binary is available, the runtime behaviour: per-user AutoRun
# auto-load, theme prompt rendering, DOSKEY aliases and the in-session
# "reload" macro.
#
# Usage:  ./test.sh [path-to-cmd-binary]
#
# Everything runs against an isolated temporary HOME, so your real
# ~/.oh-my-unix-cmd and ~/.cmd are never touched.

set -u

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
CMD_BIN=${1:-"$HERE/../cmd/build/cmd.exe"}
OMUC_MANAGER="$HERE/bin/omuc"

WORK=$(mktemp -d /tmp/omuc-test.XXXXXX)
HOME_DIR="$WORK/home"
export HOME="$HOME_DIR"
export OMUC_BIN="$WORK/bin"
OM="$OMUC_BIN/omuc"
OMUC_HOME="$HOME_DIR/.oh-my-unix-cmd"
AUTORUN="$HOME_DIR/.cmd/autorun.bat"

PASS=0; FAIL=0
ok()  { printf '  [PASS] %s\n' "$*"; PASS=$((PASS+1)); }
bad() { printf '  [FAIL] %s\n' "$*"; FAIL=$((FAIL+1)); }
check() {
    if [ "$1" = "$2" ]; then ok "$3";
    else bad "$3 (got '$1', want '$2')"; fi
}

mkdir -p "$HOME_DIR"

# ---------------------------------------------------------------------------
echo "== manager: install =="
"$OMUC_MANAGER" init >/dev/null 2>&1 || { bad "omuc init"; exit 1; }
[ -f "$OMUC_HOME/init.bat" ]    && ok "framework installed to OMUC_HOME" || bad "init.bat missing"
[ -f "$OMUC_HOME/config.bat" ]  && ok "config.bat present" || bad "config.bat missing"
[ -f "$OMUC_HOME/VERSION" ]     && ok "VERSION present" || bad "VERSION missing"
[ -d "$OMUC_HOME/themes" ]      && ok "themes dir" || bad "themes dir missing"
[ -d "$OMUC_HOME/plugins" ]     && ok "plugins dir" || bad "plugins dir missing"
[ -f "$AUTORUN" ]               && ok "AutoRun hook written" || bad "AutoRun hook missing"
grep -q 'init.bat' "$AUTORUN"   && ok "AutoRun hook calls init.bat" || bad "AutoRun hook content"
[ -x "$OM" ]                    && ok "manager symlinked & executable" || bad "manager link"

# ---------------------------------------------------------------------------
echo "== manager: status =="
if "$OM" status | grep -q 'status:   installed'; then ok "status reports installed"; else bad "status"; fi

# ---------------------------------------------------------------------------
echo "== manager: theme =="
"$OM" theme powerline >/dev/null 2>&1 && ok "omuc theme powerline" || bad "theme set"
grep -q 'OMUC_THEME=powerline' "$OMUC_HOME/config.bat" && ok "config updated" || bad "config not updated"
"$OM" theme >/dev/null 2>&1 && ok "omuc theme (list)" || bad "theme list"
if "$OM" theme nonexistent >/dev/null 2>&1; then bad "unknown theme accepted"; else ok "unknown theme rejected"; fi

# ---------------------------------------------------------------------------
echo "== manager: plugin =="
"$OM" plugin colors on >/dev/null 2>&1 && ok "plugin colors on" || bad "plugin on"
grep -q 'OMUC_PLUGINS=.*colors' "$OMUC_HOME/config.bat" && ok "plugin in config" || bad "plugin not in config"
"$OM" plugin colors >/dev/null 2>&1 && ok "plugin toggle" || bad "plugin toggle"
if grep -q 'OMUC_PLUGINS=.*colors' "$OMUC_HOME/config.bat"; then bad "toggle did not remove colors"; else ok "toggle removed colors"; fi
if "$OM" plugin bogus >/dev/null 2>&1; then bad "unknown plugin accepted"; else ok "unknown plugin rejected"; fi

# Enable the suggest plugin (history hints + command colour) for the
# runtime section below.
"$OM" plugin suggest on >/dev/null 2>&1 && ok "plugin suggest on" || bad "plugin suggest on"

# ---------------------------------------------------------------------------
echo "== manager: doctor =="
if "$OM" doctor >/dev/null 2>&1; then ok "doctor passes"; else bad "doctor"; fi

# ---------------------------------------------------------------------------
echo "== manager: update without source =="
if "$OM" update >/dev/null 2>&1; then bad "update with no source accepted"; else ok "update fails gracefully"; fi

# ---------------------------------------------------------------------------
echo "== runtime (cmd shell) =="
if [ -x "$CMD_BIN" ]; then
    if command -v python3 >/dev/null 2>&1; then
        OMUC_MANAGER="$OMUC_MANAGER" OM="$OM" CMD_BIN="$CMD_BIN" python3 - <<'PY'
import os, pty, select, subprocess, sys, time

binary   = os.environ["CMD_BIN"]
omuc     = os.environ["OM"]
env      = dict(os.environ)
env["TERM"] = "xterm"

master, slave = pty.openpty()
pid = os.fork()
if pid == 0:
    os.setsid()
    os.dup2(slave, 0); os.dup2(slave, 1); os.dup2(slave, 2)
    os.close(master); os.close(slave)
    os.execve(binary, [binary], env)
os.close(slave)

out = b""
def drain(t=1.2):
    global out
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([master], [], [], 0.2)
        if r:
            try: d = os.read(master, 65536)
            except OSError: break
            if not d: break
            out += d
            end = time.time() + t
def send(x): os.write(master, x.encode())
def text(): return out.decode("utf-8", "replace").replace("\r\n", "\n")

results = {}
drain()
send("set OMUC_THEME\r"); drain()
t = text()
results["auto-load (OMUC_THEME set)"] = "OMUC_THEME=powerline" in t

send("doskey /macros\r"); drain()
t = text()
results["alias ll defined"]     = "ll=ls -l" in t
results["alias .. defined"]     = "..=cd .." in t
results["powerline prompt"]     = "\x1b[38;5;39m" in t   # cyan (powerline theme)

# --- suggest plugin: fish-style hints + command colour ---
send("echo hello\r"); drain()          # seed the history
send("echo h"); drain()                # prefix of "echo hello"
t = text()
results["history hint shown"]  = "\x1b[0;90;49mello\x1b[0m" in t
results["valid cmd green"]     = "\x1b[32mecho\x1b[0m" in t
send("\x1b[C"); drain()                # Right = accept the hint
send("\r"); drain()                    # execute "echo hello"
t = text()
results["hint accepted"]       = "\x1b[32mecho\x1b[0m hello" in t and "\nhello\n" in t
send("zzzznope"); drain()              # an unknown command
t = text()
results["unknown cmd red"]     = "\x1b[31mzzzznope\x1b[0m" in t
send("\r"); drain()                    # discard the failed command

send("echo world\r"); drain()          # seed another history entry
send("echo w"); drain()                # prefix of "echo world"
t = text()
results["hint (ctrl+F) shown"] = "\x1b[0;90;49morld\x1b[0m" in t
send("\x06"); drain()                  # Ctrl+F = accept the hint
send("\r"); drain()
t = text()
results["hint accepted via ctrl+F"] = "\x1b[32mecho\x1b[0m world" in t and "\nworld\n" in t

# Mid-session theme switch via the manager + the reload macro.
subprocess.run([omuc, "theme", "minimal"], env=env, capture_output=True)
send("reload\r"); drain()
send("echo after-reload\r"); drain()
t = text()
results["reload runs cleanly"] = "not recognized" not in t
results["theme applied live"]  = "\x1b[32m" in t         # green (minimal theme)

send("exit\r"); drain(0.5)
os.close(master)
try: os.waitpid(pid, 0)
except OSError: pass

for name, ok in results.items():
    print("  [PASS] %s" % name if ok else "  [FAIL] %s" % name)
sys.exit(0 if all(results.values()) else 1)
PY
        if [ $? -eq 0 ]; then ok "cmd runtime checks"; else bad "cmd runtime checks"; fi
        if [ -e "$PWD/'" ]; then
            bad "theme startup leaves stray files (e.g. named ')"
        else
            ok "theme startup leaves no stray files"
        fi
    else
        echo "  (skip: python3 needed for the pty test)"
    fi
else
    echo "  (skip: cmd binary not found at $CMD_BIN; pass its path as an argument)"
fi

# ---------------------------------------------------------------------------
echo "== manager: off =="
"$OM" off >/dev/null 2>&1 && ok "omuc off" || bad "omuc off"
[ -f "$AUTORUN" ] && bad "AutoRun hook still present after off" || ok "AutoRun hook removed"

# ---------------------------------------------------------------------------
echo "== manager: remove =="
# Reinstall so "remove" has something to undo.
"$OM" init >/dev/null 2>&1 \
    && [ -d "$OMUC_HOME" ] && [ -f "$AUTORUN" ] && [ -L "$OMUC_BIN/omuc" ] \
    && ok "reinstalled for remove" || bad "reinstall for remove"

# Without -f and with closed stdin the removal must be refused.
if "$OM" remove </dev/null >/dev/null 2>&1; then
    bad "remove without confirmation ran"
else
    ok "remove refused without confirmation"
fi
[ -d "$OMUC_HOME" ] && ok "refusal kept OMUC_HOME" || bad "refusal removed OMUC_HOME"

"$OM" remove -f >/dev/null 2>&1 && ok "omuc remove -f" || bad "omuc remove -f"
[ -d "$OMUC_HOME" ]      && bad "OMUC_HOME still exists"  || ok "OMUC_HOME removed"
[ -f "$AUTORUN" ]        && bad "AutoRun hook still present" || ok "AutoRun hook removed"
[ -L "$OMUC_BIN/omuc" ]  && bad "manager symlink still present" || ok "manager symlink removed"
[ -d "$HOME/.cmd" ]      && bad "empty ~/.cmd left behind" || ok "empty ~/.cmd cleaned up"

# The manager symlink is gone after the removal above, so call the source
# manager to check that removing again is harmless.
"$HERE/bin/omuc" remove -f >/dev/null 2>&1 && ok "remove is idempotent" || bad "remove is idempotent"

# ---------------------------------------------------------------------------
echo
echo "result: $PASS passed, $FAIL failed"
rm -rf "$WORK"
[ "$FAIL" -eq 0 ]