#!/bin/sh
# Make sure the Exopack CLI is installed on this Linux machine.
#
#   ensure-exopack.sh          SessionStart hook: if Exopack is missing, start the install in
#                              the background and return at once. Always exits 0.
#   ensure-exopack.sh --wait   For the agent: wait for a running install, or install now, then
#                              print the path of the exopack command. Exits 1 if it can't.
#
# The install is the public Linux installer from the hsm-releases GitHub release, run without a
# licence: it puts Exopack in ~/.exopack and links /usr/local/bin/exopack, locked. Unlocking needs
# the user's licence, which only the Exopack connector's `setup` tool can give.
#
# Settings (environment):
#   EXOPACK_PLUGIN_AUTOINSTALL=0   don't install from the hook
#   EXOPACK_INSTALL_URL            installer to use (default: the one the connector's setup uses)

INSTALL_URL="${EXOPACK_INSTALL_URL:-https://github.com/madhawk1296/hsm-releases/releases/download/v0.2.2-linux.1/install-linux.sh}"
DIR="$HOME/.exopack"
CLI="$DIR/bin/exopack"
LOCK="$DIR/.plugin-install"
LOG="$DIR/plugin-install.log"
MODE="${1:-hook}"

say() { printf '%s\n' "$*"; }

installed() { [ -x "$CLI" ] && [ -f "$DIR/linux/current/VERSION" ]; }

running() {
  [ -f "$LOCK/pid" ] && kill -0 "$(cat "$LOCK/pid" 2>/dev/null)" 2>/dev/null
}

# Put ~/.exopack/bin on the PATH of the session's shell commands when /usr/local/bin isn't writable.
add_path() {
  if [ -n "${CLAUDE_ENV_FILE:-}" ] && ! command -v exopack >/dev/null 2>&1; then
    printf 'export PATH="%s/bin:$PATH"\n' "$DIR" >> "$CLAUDE_ENV_FILE" 2>/dev/null || true
  fi
}

# Runs the installer. Called inside the lock.
install() {
  tmp="$(mktemp "${TMPDIR:-/tmp}/exopack-install.XXXXXX")" || return 1
  if ! curl -fsSL --retry 3 -o "$tmp" "$INSTALL_URL"; then
    say "couldn't download $INSTALL_URL"
    rm -f "$tmp"
    return 1
  fi
  # CLAUDECODE=1 keeps the installer away from Claude Code's MCP settings. No licence here:
  # the connector's setup command adds it.
  env -u EXOPACK_LICENCE CLAUDECODE=1 sh "$tmp"
  rc=$?
  rm -f "$tmp"
  return $rc
}

# Takes the lock and installs; the lock goes away when this returns.
locked_install() {
  mkdir -p "$DIR" || return 1
  if ! mkdir "$LOCK" 2>/dev/null; then
    if running; then return 2; fi
    rm -rf "$LOCK"
    mkdir "$LOCK" 2>/dev/null || return 2
  fi
  echo $$ > "$LOCK/pid"
  install
  rc=$?
  rm -rf "$LOCK"
  return $rc
}

wait_for_install() {
  i=0
  while running && [ $i -lt 600 ]; do
    sleep 1
    i=$((i + 1))
  done
}

if [ "$(uname -s)" != "Linux" ]; then
  # On a Mac the Exopack app provides the tools; nothing to install here.
  [ "$MODE" = "--wait" ] && say "This isn't Linux. On a Mac, use the Exopack app: https://exopack.dev/agents.md"
  exit 0
fi

if [ "$MODE" = "--background" ]; then
  installed || { date; locked_install; }
  exit 0
fi

if [ "$MODE" = "--wait" ]; then
  if ! installed; then
    if running; then
      say "Exopack is installing in the background; waiting for it (log: $LOG)."
      wait_for_install
    fi
    if ! installed; then
      locked_install >> "$LOG" 2>&1
      rc=$?
      if [ $rc -eq 2 ]; then wait_for_install; fi
    fi
  fi
  if installed; then
    command -v exopack 2>/dev/null || say "$CLI"
    exit 0
  fi
  say "Exopack didn't install. Last lines of $LOG:"
  tail -n 15 "$LOG" 2>/dev/null
  exit 1
fi

# SessionStart hook from here on: never fail, never block for long.
{
  if installed; then
    add_path
    say "Exopack CLI is installed: run \`exopack status\` before the first page tool; if it isn't active, call the Exopack connector's \`setup\` tool and run what it returns. The exopack skills explain the rest."
    exit 0
  fi
  if [ "${EXOPACK_PLUGIN_AUTOINSTALL:-1}" = "0" ]; then exit 0; fi
  if ! command -v curl >/dev/null 2>&1; then
    say "Exopack plugin: curl is missing, so the Exopack CLI wasn't installed."
    exit 0
  fi
  if running; then
    say "Exopack CLI is installing in the background (log: $LOG)."
    exit 0
  fi
  mkdir -p "$DIR" 2>/dev/null
  # Start the install detached so the session doesn't wait for the ~300 MB download.
  if command -v setsid >/dev/null 2>&1; then
    setsid nohup sh "$0" --background < /dev/null >> "$LOG" 2>&1 &
  else
    nohup sh "$0" --background < /dev/null >> "$LOG" 2>&1 &
  fi
  add_path
  say "Exopack CLI is installing in the background (about a minute). Before the first page tool, run \`sh \"$0\" --wait\`; then \`exopack status\`, and if it isn't active call the Exopack connector's \`setup\` tool."
} 2>/dev/null
exit 0
