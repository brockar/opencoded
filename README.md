# OpenCode Dev Container

<!--toc:start-->
- [OpenCode Dev Container](#opencode-dev-container)
  - [Features](#features)
  - [Quick Start](#quick-start)
    - [Clone the repository](#clone-the-repository)
    - [Prerequisites](#prerequisites)
    - [Use Docker Compose](#use-docker-compose)
    - [Use the helper script](#use-the-helper-script)
  - [Docker Run Examples](#docker-run-examples)
    - [Web Server](#web-server)
    - [Terminal Mode](#terminal-mode)
  - [Configuration](#configuration)
    - [Helper Script Environment Variables](#helper-script-environment-variables)
    - [Volume Mounts](#volume-mounts)
    - [Environment Variables](#environment-variables)
  - [Shell Alias](#shell-alias)
  - [Customize the Container Image](#customize-the-container-image)
<!--toc:end-->

![OpenCode Banner](docs/assets/banner.webp)

This container runs [OpenCode 2](https://opencode.ai/v2/docs) inside Docker, in web or terminal mode.

## Features

- Use OpenCode in a browser or terminal.
- Keep settings, sessions, and provider credentials across restarts.
- Mount an SSH key to use Git over SSH.
- Run [one container per project](docs/multiple_instances.md) on separate ports.

## Quick Start

### Clone the repository

```bash
git clone https://github.com/brockar/opencoded.git ~/opencoded
cd ~/opencoded
```

### Prerequisites

- If you use Git over SSH, keep your key at `~/.ssh/id_ed25519` or change the mount. If you do not use SSH, remove the key mount from Compose or the Docker examples.
- Before upgrading from OpenCode 1, back up `~/.config/opencode` and your OpenCode data directory. Check the [migration guide](https://opencode.ai/v2/docs/migrate-v1) for plugin and API changes.

### Use Docker Compose

```bash
mkdir -p "$HOME/.config/opencode" "${OPENCODE_DATA_DIR:-$HOME/.local/share/opencode}"
HOST_UID="$(id -u)" HOST_GID="$(id -g)" docker compose up -d --pull always
```

Open <http://localhost:4096> and choose **Use password**. Set `OPENCODE_PASSWORD` before starting the container for a fixed password. Otherwise, run `docker compose logs opencode` to see the generated password. API clients use `opencode` as the username.

### Use the helper script

```bash
~/opencoded/run.sh
```

To run the container for a specific project:

```bash
PROJECT_PATH=/path/to/project ~/opencoded/run.sh
```

## Docker Run Examples

### Web Server

```bash
docker run -d \
  --name opencoded \
  --rm \
  --user "$(id -u):$(id -g)" \
  -p 127.0.0.1:4096:4096 \
  -v "$PWD:/workspace" \
  -v ~/.ssh/id_ed25519:/home/opencoded/.ssh/id_ed25519:ro \
  -v ~/.config/opencode:/home/opencoded/.config/opencode \
  -v "${OPENCODE_DATA_DIR:-$HOME/.local/share/opencode}:/home/opencoded/.local/share/opencode" \
  -e GH_TOKEN \
  -e OPENCODE_PASSWORD \
  ghcr.io/brockar/opencoded:latest serve --hostname 0.0.0.0 --port 4096
```

Open the web interface at **<http://localhost:4096>**.
If `OPENCODE_PASSWORD` is unset, find the generated password with `docker logs opencoded`.

### TUI Mode

```bash
docker run -it \
  --rm \
  --user "$(id -u):$(id -g)" \
  -v "$PWD:/workspace" \
  -v ~/.ssh/id_ed25519:/home/opencoded/.ssh/id_ed25519:ro \
  -v ~/.config/opencode:/home/opencoded/.config/opencode \
  -v "${OPENCODE_DATA_DIR:-$HOME/.local/share/opencode}:/home/opencoded/.local/share/opencode" \
  -e GH_TOKEN \
  ghcr.io/brockar/opencoded:latest
```

Press `Ctrl+C` or type `/exit` to stop OpenCode.

## Configuration

### Helper Script Environment Variables

| Variable | Description | Default |
| ---------- | ------------- | --------- |
| `PROJECT_PATH` | Path to project directory | `$(pwd)` |
| `OPENCODE_PORT` | Host port to expose | `4096` |
| `OPENCODE_BIND_HOST` | Host address for web mode. Compose and the shell functions also use this setting. | `127.0.0.1` |
| `HOST_UID`, `HOST_GID` | User and group IDs for bind-mounted files | `$(id -u)`, `$(id -g)` |

### Volume Mounts

- `/workspace`: Your project directory inside the container.
- `~/.ssh/id_ed25519`: The SSH key for Git.
- `~/.config/opencode`: OpenCode settings.
- `${OPENCODE_DATA_DIR:-$HOME/.local/share/opencode}`: Sessions and saved provider credentials.

Create the config and data directories as your user before using `docker run`. Give each instance its own data directory to keep sessions and credentials separate.

> [!TIP]
> **Mount your parent code directory:** Mount your `~/code` directory as the workspace. This allows you to open any project in the web interface without restarting the container:
>
> ```bash
> -v ~/code:/workspace
> ```
>
> Open the specific project directory inside the interface.

### Environment Variables

| Variable | Description | Default |
| ---------- | ------------- | --------- |
| `GH_TOKEN` | GitHub token (optional) | - |
| `OPENCODE_PASSWORD` | Fixed web password for username `opencode` | Generated on each server start |

## Shell Alias

Install the OpenCode shell functions for Zsh or Bash:

```bash
~/opencoded/setup_shell.sh
```

Reload your shell after setup. If you installed the OpenCode 1 functions, rerun the script to replace them. The [shell setup guide](docs/shell-setup.md) also has instructions for manual setup.

## Customize the Container Image

The standard image uses Debian 13. To add packages, edit `Dockerfile`:

```dockerfile
RUN apt-get update && apt-get install -y --no-install-recommends \
  your-package-here \
  && rm -rf /var/lib/apt/lists/*
```

The slim image uses Alpine 3.25. To add packages, edit `Dockerfile.slim`:

```dockerfile
RUN apk add --no-cache your-package-here
```

Rebuild the image locally:

```bash
# Standard image
docker build -t ghcr.io/brockar/opencoded:latest .
# Slim image
docker build -f Dockerfile.slim -t ghcr.io/brockar/opencoded:slim .
```

Set `--build-arg OPENCODE_VERSION=2.4.5` to build a specific OpenCode 2 release. Without it, the installer selects the current release.

GitHub Actions checks for OpenCode updates daily. The Sunday build pulls fresh base images and reinstalls packages even if the OpenCode version has not changed. Select `force` when running the publish workflow manually to do the same.

> [!NOTE]
> Combine `apt-get install` with `rm -rf /var/lib/apt/lists/*` in the same `RUN` instruction to keep the image size small.
