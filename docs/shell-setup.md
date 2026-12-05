# Shell Setup Guide

<!--toc:start-->
- [Shell Setup Guide](#shell-setup-guide)
  - [Option 1: Setup Script](#option-1-setup-script)
  - [Option 2: Manual Setup](#option-2-manual-setup)
  - [Usage](#usage)
<!--toc:end-->

## Option 1: Setup Script

Install the shell functions:

```bash
~/opencoded/setup_shell.sh
```

The script writes the functions to `~/.local/bin/opencoded-functions.sh` and adds a line to load them in `~/.zshrc` or `~/.bashrc`. The functions run the container with your user and group IDs and mount your SSH key, OpenCode settings, and data directory.

Reload your shell:

```bash
source ~/.zshrc   # or ~/.bashrc
```

## Option 2: Manual Setup

Add these functions directly to your `~/.zshrc` or `~/.bashrc` file:

```bash
opencoded() {
  local data_dir="${OPENCODE_DATA_DIR:-$HOME/.local/share/opencode}"
  mkdir -p "$HOME/.config/opencode" "$data_dir" || return
  docker run -d \
    --name opencoded \
    --rm \
    --user "$(id -u):$(id -g)" \
    -p "${OPENCODE_BIND_HOST:-127.0.0.1}:${OPENCODE_PORT:-4096}:4096" \
    -v "${OPENCODE_PATH:-$(pwd)}:/workspace" \
    -v "$HOME/.ssh/id_ed25519:/home/opencoded/.ssh/id_ed25519:ro" \
    -v "$HOME/.config/opencode:/home/opencoded/.config/opencode" \
    -v "$data_dir:/home/opencoded/.local/share/opencode" \
    -e GH_TOKEN \
    -e OPENCODE_PASSWORD \
    ghcr.io/brockar/opencoded:latest serve --hostname 0.0.0.0 --port 4096
}

opencodedt() {
  local data_dir="${OPENCODE_DATA_DIR:-$HOME/.local/share/opencode}"
  mkdir -p "$HOME/.config/opencode" "$data_dir" || return
  docker run -it \
    --rm \
    --name opencoded-tui \
    --user "$(id -u):$(id -g)" \
    -v "${OPENCODE_PATH:-$(pwd)}:/workspace" \
    -v "$HOME/.ssh/id_ed25519:/home/opencoded/.ssh/id_ed25519:ro" \
    -v "$HOME/.config/opencode:/home/opencoded/.config/opencode" \
    -v "$data_dir:/home/opencoded/.local/share/opencode" \
    -e GH_TOKEN \
    ghcr.io/brockar/opencoded:latest
}
```

Reload your shell:

```bash
source ~/.zshrc   # or ~/.bashrc
```

## Usage

```bash
# Start web mode
opencoded

# Start terminal mode
opencodedt

# Set a custom port
OPENCODE_PORT=5000 opencoded

# Set a custom project path
OPENCODE_PATH=/path/to/project opencoded

# Set both port and project path
OPENCODE_PORT=5000 OPENCODE_PATH=/path/to/project opencoded

# Stop the container
docker stop opencoded
```

In the browser, choose **Use password**. Set `OPENCODE_PASSWORD` before starting the container for a fixed password. Otherwise, run `docker logs opencoded` to see the generated password.
