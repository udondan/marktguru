#!/usr/bin/env bash
# Adds the server of docker-mcp.yml to a Docker MCP Toolkit profile, created
# if missing. docker mcp only reads server files from its catalogs directory.
# Usage: scripts/docker-register.sh [profile]   (default: marktguru)
set -euo pipefail

profile="${1:-marktguru}"
catalogs="$HOME/.docker/mcp/catalogs"
server="file://$catalogs/marktguru.yml"

echo "Adding the server to the Docker MCP Toolkit profile $profile"
mkdir -p "$catalogs"
cp docker-mcp.yml "$catalogs/marktguru.yml"
if docker mcp profile show "$profile" >/dev/null 2>&1; then
  docker mcp profile server add "$profile" --server "$server"
else
  docker mcp profile create --name "$profile" --id "$profile" --server "$server"
fi
