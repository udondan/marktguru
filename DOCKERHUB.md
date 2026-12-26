# marktguru

Current **supermarket deals** from the weekly leaflets in **Germany and Austria**, from the terminal and from AI
assistants, via [Marktguru](https://www.marktguru.de).

The image contains the `marktguru` command line interface, a read-only HTTP API and an
[MCP](https://modelcontextprotocol.io) server for AI assistants such as Claude. It only reads public offers and needs no
account: the API key is fetched automatically from the Marktguru website.

> Unofficial community project. Not affiliated with, endorsed or authorized by marktguru.

Source code, full documentation and issues: **[github.com/udondan/marktguru](https://github.com/udondan/marktguru)**.
The same tool is on npm as [`@udondan/marktguru`](https://www.npmjs.com/package/@udondan/marktguru), and the server is
listed in the [MCP Registry](https://registry.modelcontextprotocol.io) as `io.github.udondan/marktguru`.

## Quick start

Without arguments, the image starts the MCP server on stdio. Arguments after the image name go to the `marktguru`
command:

```bash
docker run --rm -i udondan/marktguru                       # MCP server on stdio
docker run --rm -e MARKTGURU_COUNTRY=de -e MARKTGURU_ZIP=10115 udondan/marktguru search raw milch
```

With an alias, the image behaves like an installed `marktguru`:

```bash
alias marktguru='docker run --rm -e MARKTGURU_COUNTRY -e MARKTGURU_ZIP udondan/marktguru'

marktguru search raw 'kellys OR "erdnuss snips"' --retailer billa
marktguru search build --term milch --or soja --limit 5 --json
marktguru search syntax
```

The API key is fetched once per container, so with `--rm` every call logs in again. For many searches, prefer the MCP
server or `serve`.

## MCP server

The server has one read-only tool, `search_offers`:

| Argument   | Meaning                                                |
| ---------- | ------------------------------------------------------ |
| `query`    | Search query (required), e.g. `milch OR soja`          |
| `limit`    | Number of results                                      |
| `zip`      | ZIP code for location-based results                    |
| `country`  | `de` or `at`                                           |
| `retailer` | Only offers of this retailer                           |
| `format`   | `text` (default), `json` (a few fields) or `json-full` |

Claude Code:

```bash
claude mcp add marktguru -- docker run --rm -i -e MARKTGURU_COUNTRY=de -e MARKTGURU_ZIP=10115 udondan/marktguru
```

Claude Desktop and other clients (`claude_desktop_config.json` for Claude Desktop):

```json
{
  "mcpServers": {
    "marktguru": {
      "command": "docker",
      "args": [
        "run",
        "--rm",
        "-i",
        "-e",
        "MARKTGURU_COUNTRY",
        "-e",
        "MARKTGURU_ZIP",
        "udondan/marktguru"
      ],
      "env": { "MARKTGURU_COUNTRY": "de", "MARKTGURU_ZIP": "10115" }
    }
  }
}
```

### Docker MCP Toolkit

With the [Docker MCP Toolkit](https://docs.docker.com/ai/mcp-catalog-and-toolkit/toolkit/) of Docker Desktop, the MCP
Gateway starts the server on demand. Add the server definition
[`docker-mcp.yml`](https://github.com/udondan/marktguru/blob/main/docker-mcp.yml) to a profile:

```bash
mkdir -p ~/.docker/mcp/catalogs
curl -fsSL https://raw.githubusercontent.com/udondan/marktguru/main/docker-mcp.yml -o ~/.docker/mcp/catalogs/marktguru.yml
docker mcp profile create --name marktguru --id marktguru --server "file://$HOME/.docker/mcp/catalogs/marktguru.yml"

docker mcp profile config marktguru --set marktguru.country=de --set marktguru.zip=10115   # optional
docker mcp client connect claude-desktop --profile marktguru
```

The profile keeps the image at the version it had when it was added; run
`docker mcp profile server add marktguru --server "file://$HOME/.docker/mcp/catalogs/marktguru.yml"` again to update.
`docker mcp gateway run --profile marktguru --dry-run --verbose` checks the setup and should end with
`marktguru: (1 tools)`. Details in the [README](https://github.com/udondan/marktguru#docker-mcp-toolkit).

## Environment variables

| Variable                | Meaning                                                                         |
| ----------------------- | ------------------------------------------------------------------------------- |
| `MARKTGURU_COUNTRY`     | `de` (Germany, default) or `at` (Austria)                                       |
| `MARKTGURU_ZIP`         | ZIP code for location-based results (default 10115 in Germany, 1010 in Austria) |
| `MARKTGURU_SERVE_TOKEN` | Token for `serve` on an address other than loopback, at least 32 characters     |

All are optional. `~/.marktguru/config.json` of the host is not visible inside the container, so set the country and ZIP
code with these variables. Each MCP search can override both, a CLI search only the ZIP code (`--zip`).

## Commands

| Command                        | What it does                                                     |
| ------------------------------ | ---------------------------------------------------------------- |
| `search raw <query>`           | Search with a query string (`OR`, `*`, `"phrase"`, `( … )`)      |
| `search build --term … --or …` | Build the query from options, `--explain` prints it              |
| `search syntax`                | Show the supported query syntax                                  |
| `login`                        | Fetch the API key from the website (searches do it on their own) |
| `serve`                        | Read-only HTTP API: `GET /search`, `GET /health`                 |
| `mcp`                          | MCP server on stdio (the default command of the image)           |
| `config`                       | Show the configuration                                           |

Search options: `-z, --zip`, `-n, --limit` (default 10), `-r, --retailer`, `-j, --json` and `--json-full` (the complete
API response). `marktguru --help` lists everything.

### HTTP API

Inside a container, `serve` must listen on all addresses, which needs a token:

```bash
export MARKTGURU_SERVE_TOKEN="$(openssl rand -hex 32)"
docker run --rm -d --name marktguru-api -p 127.0.0.1:3000:3000 -e MARKTGURU_SERVE_TOKEN -e MARKTGURU_COUNTRY=de \
  udondan/marktguru serve --host 0.0.0.0

curl -H "Authorization: Bearer $MARKTGURU_SERVE_TOKEN" 'http://127.0.0.1:3000/search?q=milch&limit=5'
docker stop marktguru-api
```

`GET /search` takes `q` (required), `limit`, `zip` and `retailer` and returns the same JSON as `search raw --json-full`.
No endpoint returns the API key or changes the configuration. Requests with a foreign `Origin` are rejected.

## Tags

- `latest`: newest release
- `X.Y.Z`: exactly this version
- `X.Y`, `X`: newest release of this minor or major version

Platforms: `linux/amd64` and `linux/arm64`. A version tag is never pushed again once it exists.

## Signature

The images are signed keyless with [cosign](https://github.com/sigstore/cosign) by the publish workflow of the
repository, and carry SBOM and provenance attestations:

```bash
cosign verify udondan/marktguru:latest \
  --certificate-identity-regexp '^https://github\.com/udondan/marktguru/\.github/workflows/publish\.yml@refs/(tags/v|heads/main$)' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

The container runs as the unprivileged user `node` (UID 1000), on the official Node.js Alpine image without npm.

## Disclaimer

This is an unofficial, independent open-source project and is not affiliated with marktguru Deutschland GmbH or its
affiliates. marktguru is a product or trademark of marktguru Deutschland GmbH or its affiliates. The API used is not
public: the API key is read from the marktguru website, and both may change at any time. Use at your own risk and in
accordance with the marktguru terms of use.

## License

[MIT](https://github.com/udondan/marktguru/blob/main/LICENSE)
