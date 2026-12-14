#!/usr/bin/env python3
"""Run a Python script in its directory and keep the terminal open."""

import os
import platform
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import termios
import time
import tty

from rich.console import Console
from rich.text import Text


console = Console(highlight=False)


def duration_text(seconds):
    if seconds < 60:
        return f"{seconds:.2f}s"
    total = int(seconds)
    hours, remainder = divmod(total, 3600)
    minutes, seconds = divmod(remainder, 60)
    if hours:
        return f"{hours}h{minutes:02d}m{seconds:02d}s"
    return f"{minutes}m{seconds:02d}s"


def read_key():
    if not sys.stdin.isatty():
        return sys.stdin.read(1)
    fd = sys.stdin.fileno()
    original = termios.tcgetattr(fd)
    try:
        tty.setcbreak(fd)
        return sys.stdin.read(1)
    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, original)


def heading(label):
    console.print(Text(f"--- {label} " + "-" * max(0, 42 - len(label) - 5), style="bold cyan"))


def header(version):
    # Each segment follows one snake, including rows containing both colors.
    blue, yellow = "#3776AB", "#FFD43B"
    logo = [
        [("      ╭────────╮", blue)],
        [("      │ ●      │", blue)],
        [("      ╰────╮   │", blue)],
        [(" ╭─────────╯   │", blue), (" ╭─╮", yellow)],
        [(" │             │", blue), (" │ │", yellow)],
        [(" │   ╭─────────╯", blue), ("   │", yellow)],
        [(" │", blue), ("   │             │", yellow)],
        [(" ╰─╯", blue), (" │   ╭─────────╯", yellow)],
        [("     │   ╰────╮", yellow)],
        [("     │      ● │", yellow)],
        [("     ╰────────╯", yellow)],
    ]
    details = {
        2: ("Python script launcher v1.0", "bold white"),
        4: (f"Python {version} | {platform.system()} {platform.machine()}", "cyan"),
        6: ("Script execution utility", "dim"),
    }
    console.print()
    for index, segments in enumerate(logo):
        line = Text()
        for characters, color in segments:
            line.append(characters, style=color)
        line.append(" " * (20 - len(line)))
        if index in details:
            text, style = details[index]
            line.append("   ")
            line.append(text, style=style)
        console.print(line, soft_wrap=True)
    console.print()


def error(message):
    console.print(Text(f"✗ {message}", style="bold red"))
    console.print("\n[bold yellow]\\[ENTER][/] Close", end=" ")
    while read_key() not in ("", "\r", "\n"):
        pass
    console.print()
    return 1


def main():
    console.clear()
    if len(sys.argv) < 2:
        header(platform.python_version())
        return error("No Python file was provided.")

    script = Path(sys.argv[1]).resolve()
    if not script.is_file():
        header(platform.python_version())
        return error(f"File does not exist: {script}")

    local_python = script.parent / ".venv/bin/python"
    interpreter = str(local_python) if os.access(local_python, os.X_OK) else (os.environ.get("PYTHON_SCRIPT_LAUNCHER_PYTHON") or shutil.which("python3"))
    if not interpreter:
        return error("python3 was not found.")
    try:
        version = subprocess.check_output(
            [interpreter, "-c", "import platform; print(platform.python_version())"],
            text=True, stderr=subprocess.STDOUT,
        ).strip()
        os.chdir(script.parent)
    except (OSError, subprocess.SubprocessError) as exc:
        header(platform.python_version())
        return error(f"Could not prepare script execution: {exc}")

    # Let the child receive Ctrl+C while keeping the launcher available afterwards.
    signal.signal(signal.SIGINT, lambda signum, frame: None)
    while True:
        header(version)
        heading("SCRIPT INFORMATION")
        for label, value in (("Directory", str(script.parent)), ("File", script.name), ("Interpreter", interpreter)):
            line = Text(f"{label}: ", style="bold")
            line.append(value, style="default")
            console.print(line, soft_wrap=True)
        console.print()

        started = time.monotonic()
        try:
            result = subprocess.run([interpreter, "./" + script.name])
            status = result.returncode
            if status < 0:
                status = 128 - status
        except OSError as exc:
            console.print(Text(str(exc), style="red"))
            status = 1
        elapsed = time.monotonic() - started

        console.print()
        heading("EXECUTION SUMMARY")
        console.print()
        if status == 0:
            console.print("[bold green]✓ Finished successfully[/]")
        elif status == 130:
            console.print("[bold red]✗ Execution interrupted[/]")
        else:
            console.print("[bold red]✗ Program exited with an error[/]")
        console.print(f"Exit code: [bold {'green' if status == 0 else 'red'}]{status}[/]")
        console.print(f"Duration: {duration_text(elapsed)}")
        console.print("\n[bold yellow]\\[ENTER][/] Close   [bold yellow]\\[SPACE][/] Run again", end=" ")
        while True:
            key = read_key()
            if key in ("", "\r", "\n"):
                console.print()
                return 0
            if key == " ":
                console.clear()
                break


if __name__ == "__main__":
    sys.exit(main())
