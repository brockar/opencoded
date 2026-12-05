#!/usr/bin/env bash
set -e

### VARIABLES
HOST_UID="${HOST_UID:-$(id -u)}"
HOST_GID="${HOST_GID:-$(id -g)}"
PORT="${OPENCODE_PORT:-4096}"
PROJECT_PATH="${PROJECT_PATH:-$(pwd)}"
CONTAINER_NAME="opencoded"
DATA_DIR="${OPENCODE_DATA_DIR:-$HOME/.local/share/opencode}"
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${BLUE}Setting up OpenCode Docker environment...${NC}"
mkdir -p "$HOME/.config/opencode" "$DATA_DIR"
echo -e "${GREEN}Directories created.${NC}"

ssh_mount=()
if [ ! -f "$HOME/.ssh/id_ed25519" ]; then
  echo -e "${YELLOW}WARNING: ~/.ssh/id_ed25519 not found. Git operations may not work.${NC}"
  echo -e "Generate one with:"
  echo -e "${CYAN}ssh-keygen -t ed25519 -C 'your@email.com'${NC}"
else
  ssh_mount=(-v "$HOME/.ssh/id_ed25519:/home/opencoded/.ssh/id_ed25519:ro")
fi

if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  echo ""
  echo -e "${YELLOW}Container '${CONTAINER_NAME}' already exists.${NC}"
  echo -e "Stopping and removing existing container..."
  docker stop "$CONTAINER_NAME" >/dev/null 2>&1 || true
  docker rm "$CONTAINER_NAME" >/dev/null 2>&1 || true
  echo -e "${GREEN}Existing container removed.${NC}"
fi

echo ""
echo -e "${BLUE}Project path: ${PROJECT_PATH}${NC}"
echo -e "${BLUE}Starting OpenCode container on port $PORT...${NC}"

docker run -d \
  --name "$CONTAINER_NAME" \
  --rm \
  --user "${HOST_UID}:${HOST_GID}" \
  -p "${OPENCODE_BIND_HOST:-127.0.0.1}:${PORT}:4096" \
  -v "${PROJECT_PATH}:/workspace" \
  "${ssh_mount[@]}" \
  -v "$HOME/.config/opencode:/home/opencoded/.config/opencode" \
  -v "$DATA_DIR:/home/opencoded/.local/share/opencode" \
  -e GH_TOKEN \
  -e OPENCODE_PASSWORD \
  ghcr.io/brockar/opencoded:latest serve --hostname 0.0.0.0 --port 4096

echo ""
echo -e "${GREEN}OpenCode is starting!${NC}"
echo -e "Access the web interface at: ${CYAN}http://localhost:$PORT${NC}"
echo ""
echo -e "${BLUE}Useful commands:${NC}"
echo -e "  ${CYAN}docker logs -f $CONTAINER_NAME${NC}  - View logs"
echo -e "  ${CYAN}docker stop $CONTAINER_NAME${NC}    - Stop container"
