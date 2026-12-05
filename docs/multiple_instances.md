# Run Multiple Instances

Run multiple OpenCode 2 containers on separate ports. Mount a separate data directory for each instance to isolate sessions and saved credentials.

```bash
mkdir -p "$HOME/.config/opencode" "$HOME/.local/share/opencode-project-a" "$HOME/.local/share/opencode-project-b"

# Instance 1: Project A on port 4096
docker run -d \
  --name opencoded-project-a \
  --rm \
  --user "$(id -u):$(id -g)" \
  -p 127.0.0.1:4096:4096 \
  -v /path/to/project-a:/workspace \
  -v ~/.ssh/id_ed25519:/home/opencoded/.ssh/id_ed25519:ro \
  -v ~/.config/opencode:/home/opencoded/.config/opencode \
  -v "$HOME/.local/share/opencode-project-a:/home/opencoded/.local/share/opencode" \
  -e GH_TOKEN \
  -e OPENCODE_PASSWORD \
  ghcr.io/brockar/opencoded:latest serve --hostname 0.0.0.0 --port 4096

# Instance 2: Project B on port 4097
docker run -d \
  --name opencoded-project-b \
  --rm \
  --user "$(id -u):$(id -g)" \
  -p 127.0.0.1:4097:4096 \
  -v /path/to/project-b:/workspace \
  -v ~/.ssh/id_ed25519:/home/opencoded/.ssh/id_ed25519:ro \
  -v ~/.config/opencode:/home/opencoded/.config/opencode \
  -v "$HOME/.local/share/opencode-project-b:/home/opencoded/.local/share/opencode" \
  -e GH_TOKEN \
  -e OPENCODE_PASSWORD \
  ghcr.io/brockar/opencoded:latest serve --hostname 0.0.0.0 --port 4096
```

Open each instance in your browser:

- Project A: <http://localhost:4096>
- Project B: <http://localhost:4097>

In each browser window, choose **Use password**. If you leave `OPENCODE_PASSWORD` unset, each container generates its own password. Run `docker logs opencoded-project-a` or `docker logs opencoded-project-b` to see it.
