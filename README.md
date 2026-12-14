# Python Script Launcher

A Python script launcher for Linux. Double-click a `.py` file to open a terminal with a blue and yellow Python logo, script information, and an execution summary.

- Automatically displays the Python version, operating system, and architecture.
- Shows the script directory, filename, and interpreter path.
- Displays a green success status or a red error status, the exit code, and execution time.
- **Enter** closes the window; **Space** runs the script again.
- **Ctrl+C** interrupts the script while keeping the summary and restart option available.
- Uses `.venv/bin/python` when a virtual environment exists in the script's directory.
- Runs the script in its own directory with direct terminal access, including support for `input()`.

## One-command installation

Copy this command into your terminal:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/synakkk/PythonScriptLauncher/main/install.sh)
```

Run it without `sudo`. This command downloads and runs the installer from this repository. The installer downloads the launcher, prepares an environment with Rich, and sets the launcher as the default application for Python files for the current user.

If you change the account, repository, or branch name, update the URL above and the default `REPO` / `REF` values in `install.sh`. Alternatively, pass them to the installer:

```bash
PSL_REPO=your-account/your-repo PSL_REF=main bash <(curl -fsSL https://raw.githubusercontent.com/your-account/your-repo/main/install.sh)
```

### Requirements

Linux with a graphical desktop that supports `.desktop` files, an installed terminal emulator, Bash, Python 3.9 or later with `venv` and `pip`, `xdg-utils`, and `curl` for the command above. Internet access is needed to download the launcher and, if necessary, Rich.

Install the required packages for your distribution:

```bash
# Debian / Ubuntu / Linux Mint
sudo apt install python3 python3-venv python3-pip xdg-utils curl

# Arch Linux
sudo pacman -S --needed python python-pip xdg-utils curl

# Fedora
sudo dnf install python3 python3-pip xdg-utils curl
```

The installer uses `/usr/bin/python3`. To select another interpreter, set `PSL_PYTHON=/absolute/path/to/python3`. Rich runs in a separate launcher environment; dependencies required by your scripts must still be available in their selected interpreter. The installer does not install dependencies for individual scripts.

### Installation from a local checkout

```bash
git clone https://github.com/synakkk/PythonScriptLauncher.git
cd PythonScriptLauncher
bash install.sh
```

When `install.sh` is next to `run-python-terminal.py`, the installer uses the local launcher file.

## Usage

Double-click a `.py` file in your file manager or on your desktop. The file does not need executable permissions or a shebang.

Some file managers have a separate setting for executable text files. If prompted, choose **Open** or **Python Script Launcher**. If your file manager runs executable text files directly, change its preferences to open them in their associated application. Desktop icon support depends on your desktop environment.

You can also run the launcher from an existing terminal:

```bash
~/.local/bin/run-python-terminal /absolute/path/to/script.py
```

Without a local `.venv`, scripts use the interpreter selected during installation. Double-clicking a `.py` file executes it, so only open scripts you trust this way.

## Installed files

| Path | Contents |
| --- | --- |
| `~/.local/bin/run-python-terminal` | Command that starts the launcher |
| `~/.local/share/python-script-launcher/launcher.py` | Launcher source code |
| `~/.local/share/python-script-launcher/venv/` | Environment for Rich |
| `~/.local/share/python-script-launcher/previous-defaults.tsv` | Previous file associations |
| `~/.local/share/applications/python-script-launcher.desktop` | File manager integration |

If `XDG_DATA_HOME` is set, the installer uses it instead of `~/.local/share`. If `~/.local/bin/run-python-terminal` already exists, it is backed up as `run-python-terminal.before-python-script-launcher`.

Run the installation command again to update the launcher. The original backup and saved file associations are preserved.

## Restoring the previous application

Open any `.py` file's properties, select **Open With**, choose your editor or another application, and set it as the default. Previous application IDs are saved in `previous-defaults.tsv`. You can restore them with `xdg-mime default APPLICATION-ID.desktop text/x-python`, repeating this for the other MIME types listed in the file.

After changing the file associations, you can remove the installed files listed above. To restore your previous launcher, move `run-python-terminal.before-python-script-launcher` back to `run-python-terminal`.

## Desktop integration

Installation uses the [Desktop Entry specification](https://specifications.freedesktop.org/desktop-entry/latest-single/) (`Terminal=true`, `Exec`, and `MimeType`) and `xdg-mime`. Your desktop environment selects the terminal emulator, so the launcher does not depend on GNOME Terminal.
