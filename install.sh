#!/usr/bin/env bash
# Install for the current user; no sudo required.
set -euo pipefail

fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }
[[ "$(uname -s)" == Linux ]] || fail 'This installer supports Linux only.'
[[ "${EUID}" -ne 0 ]] || fail 'Run as your normal desktop user, without sudo.'
command -v xdg-mime >/dev/null || fail 'Install xdg-utils first (xdg-mime is required).'

REPO="${PSL_REPO:-synakkk/PythonScriptLauncher}"
REF="${PSL_REF:-main}"
PYTHON="${PSL_PYTHON:-/usr/bin/python3}"
if [[ ! -x "$PYTHON" ]]; then
    PYTHON="$(command -v python3)" || fail 'Install Python 3 and its venv module first.'
fi
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
APP_DIR="$DATA_DIR/python-script-launcher"
BIN_DIR="$HOME/.local/bin"
DESKTOP_DIR="$DATA_DIR/applications"
DESKTOP_ID=python-script-launcher.desktop
WORK_DIR="$(mktemp -d)"
trap 'rm -rf -- "$WORK_DIR"' EXIT

LOCAL_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$LOCAL_DIR/run-python-terminal.py" ]]; then
    cp -- "$LOCAL_DIR/run-python-terminal.py" "$WORK_DIR/launcher.py"
else
    URL="https://raw.githubusercontent.com/$REPO/$REF/run-python-terminal.py"
    printf 'Downloading %s\n' "$URL"
    if command -v curl >/dev/null; then
        curl --fail --show-error --silent --location --proto '=https' --tlsv1.2 "$URL" -o "$WORK_DIR/launcher.py"
    elif command -v wget >/dev/null; then
        wget -q --https-only -O "$WORK_DIR/launcher.py" "$URL"
    else
        fail 'Install curl or wget first.'
    fi
fi

"$PYTHON" - "$WORK_DIR/launcher.py" <<'PY'
import ast
import pathlib
import sys
ast.parse(pathlib.Path(sys.argv[1]).read_text())
PY

mkdir -p -- "$APP_DIR" "$BIN_DIR" "$DESKTOP_DIR"
printf 'Preparing launcher environment…\n'
if ! "$PYTHON" -m venv --system-site-packages "$APP_DIR/venv"; then
    fail 'Python venv is missing. On Debian/Ubuntu: sudo apt install python3-venv python3-pip; then rerun this installer.'
fi
if ! "$APP_DIR/venv/bin/python" -I -c 'from rich.console import Console; from rich.text import Text' 2>/dev/null; then
    "$APP_DIR/venv/bin/python" -I -m pip install 'rich>=13,<15'
fi

# Keep the previous launcher if this command was already used on this computer.
if [[ -f "$BIN_DIR/run-python-terminal" && ! -e "$BIN_DIR/run-python-terminal.before-python-script-launcher" ]]; then
    cp -p -- "$BIN_DIR/run-python-terminal" "$BIN_DIR/run-python-terminal.before-python-script-launcher"
fi
install -m 644 -- "$WORK_DIR/launcher.py" "$APP_DIR/launcher.py"

# Generate quoting with Python so spaces and shell metacharacters in paths work.
"$PYTHON" - "$APP_DIR" "$BIN_DIR" "$DESKTOP_DIR/$DESKTOP_ID" "$PYTHON" <<'PY'
from pathlib import Path
import shlex
import sys

app, bin_dir, desktop, python = map(Path, sys.argv[1:])
wrapper = bin_dir / 'run-python-terminal'
wrapper.write_text(
    '#!/bin/sh\n'
    f'export PYTHON_SCRIPT_LAUNCHER_PYTHON={shlex.quote(str(python))}\n'
    f'exec {shlex.quote(str(app / "venv/bin/python"))} -I '
    f'{shlex.quote(str(app / "launcher.py"))} "$@"\n'
)
wrapper.chmod(0o755)

def exec_quote(value):
    value = value.replace('%', '%%')
    for character in ('\\', '"', '`', '$'):
        value = value.replace(character, '\\' + character)
    # Desktop Entry string unescaping happens before Exec argument parsing.
    return '"' + value.replace('\\', '\\\\') + '"'

desktop.write_text(
    '[Desktop Entry]\n'
    'Type=Application\n'
    'Name=Python Script Launcher\n'
    'Comment=Run a Python script in a terminal with execution summary\n'
    f'Exec={exec_quote(str(wrapper))} %f\n'
    'Icon=python\n'
    'Terminal=true\n'
    'MimeType=text/x-python;text/x-python3;application/x-python;\n'
    'Categories=Development;\n'
    'NoDisplay=true\n'
)
PY

if command -v update-desktop-database >/dev/null; then
    update-desktop-database "$DESKTOP_DIR"
fi

# Record prior defaults once, so reinstalls do not overwrite the original values.
DEFAULTS="$APP_DIR/previous-defaults.tsv"
touch "$DEFAULTS"
for mime in text/x-python text/x-python3 application/x-python; do
    if ! awk -F '\t' -v mime="$mime" '$1 == mime { found=1 } END { exit !found }' "$DEFAULTS"; then
        previous="$(xdg-mime query default "$mime" || true)"
        printf '%s\t%s\n' "$mime" "$previous" >> "$DEFAULTS"
    fi
    xdg-mime default "$DESKTOP_ID" "$mime"
    actual="$(xdg-mime query default "$mime" || true)"
    [[ "$actual" == "$DESKTOP_ID" ]] || fail "Could not set the default for $mime. Choose Python Script Launcher in your file manager's Open With dialog."
done

printf '\nInstalled successfully. Double-click a .py file to run it.\n'
printf 'Launcher: %s\n' "$BIN_DIR/run-python-terminal"
printf 'If your file manager asks, choose Open (or Python Script Launcher).\n'
