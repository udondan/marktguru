# Security

## Reporting a vulnerability

Please report vulnerabilities privately through
[GitHub security advisories](https://github.com/udondan/marktguru/security/advisories/new),
not in a public issue.

## Scope

`marktguru` reads public supermarket offers from the Marktguru API
(`api.marktguru.de` or `api.marktguru.at`). It needs no Marktguru account.
`login`, and every search without a stored key, fetches the public website
(`www.marktguru.de` or `www.marktguru.at`) and reads the API key that the site
itself embeds for its visitors.

The country code is part of these hostnames. It is checked against `de` and
`at` before any URL is built, so a configured or passed country can't point
the requests to another host.

Each search sends the search terms and a ZIP code to Marktguru. Without a
configured ZIP code, it is 10115 (Berlin) in Germany and 1010 (Vienna) in
Austria. Nothing else about you is sent.

The API key, the country and the default ZIP code are stored in plaintext in
`~/.marktguru/config.json`. The file is written with the default file mode of
your system, not restricted to your user. `config` shows the key only
truncated, and so does the text output of `login`; `login --json` prints it in
full. The environment variables `MARKTGURU_COUNTRY` and
`MARKTGURU_ZIP` are never written to the file.

Offer texts, product names and retailer names come from Marktguru and are
untrusted. The CLI, the HTTP API and the MCP server pass them on as they are.

`marktguru serve` is a read-only HTTP API over plain HTTP. It has two `GET`
endpoints, `/search` and `/health`. No endpoint returns the API key or changes
the configuration.

- It listens on `127.0.0.1` by default. Any address other than `127.0.0.1`,
  `::1` or `localhost` needs a token (`--token` or `MARKTGURU_SERVE_TOKEN`),
  sent as `Authorization: Bearer <token>`. The token is compared in constant
  time.
- On loopback, it rejects requests whose `Host` header is not `127.0.0.1`,
  `localhost` or `[::1]` with the server's port, against DNS rebinding.
- It rejects requests with an `Origin` other than its own and sends no CORS
  headers, so web pages in a browser can't use it.

`marktguru mcp` is an MCP server on stdio only. Its one tool, `search_offers`,
only reads offers.

The Docker image runs as the unprivileged user `node`. Nothing in the project
needs elevated rights.

## Verifying releases

The npm package `@udondan/marktguru` is published with npm provenance. To
check the signatures and provenance of an installed package:

```sh
npm audit signatures
```

The Docker image `udondan/marktguru` is signed keyless with cosign by the
publish workflow, which runs for the release tag or, when a release is
finished by hand, from `main`:

```sh
cosign verify udondan/marktguru:<version> \
  --certificate-identity-regexp '^https://github\.com/udondan/marktguru/\.github/workflows/publish\.yml@refs/(tags/v|heads/main$)' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```
