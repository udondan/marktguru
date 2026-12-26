# AGENTS.md

Instructions for coding agents. `CLAUDE.md` is a symlink to this file.

Read [CONTRIBUTING.md](CONTRIBUTING.md) before you change anything: its rules for setup, tests and commits apply to agents too.

Run `mise run hooks` before your first commit, and never bypass the git hooks
with `--no-verify`. [CONTRIBUTING.md](CONTRIBUTING.md) explains what they check.

Guidance for coding agents working in this repository.

## Architecture

ESM throughout (`"type": "module"`), TypeScript compiled to `dist/` with
`NodeNext` resolution — relative imports must carry the `.js` extension.

`src/cli.ts` is the `bin` target and only calls `run()` from `src/program.ts`,
which builds the Commander program (`createProgram()`). Commands delegate to a
module in `src/commands/`, which calls `ensureApiKey` (reads `src/config.ts`,
falls through to `src/auth.ts` when no key is stored), then `search()` in
`src/api.ts`, then renders through `formatResultsText` or `simplifyOffer` in
`src/commands/search.ts`. `src/query.ts` is pure and I/O-free.

`src/commands/serve.ts` (`marktguru serve`) is a read-only HTTP API on
`node:http`. `GET /search` calls the same `performSearch()` and `toJsonFull()`
as `search raw --json-full`, so the CLI and the API return identical data.

`src/commands/mcp.ts` (`marktguru mcp`) is an MCP server on stdio
(`@modelcontextprotocol/sdk`, schemas in `zod`). Its one tool,
`search_offers`, also calls `performSearch()` and renders with the same
functions as the CLI. stdout carries the protocol, so nothing in the search
path may write to it (`performSearch` gets `jsonFull: true`, which keeps the
auto-login logs on stderr).

## Constraints

These are the things that are easy to break without noticing.

- **Tests run against `dist/`.** `tests/*.test.ts` import `../dist/*.js`.
  `tsconfig-tests.json` is type-checked against the declarations in `dist/`,
  and `tests/cli.test.ts` spawns `dist/cli.js`, whose coverage c8 collects as
  well. c8 maps coverage back to `src/*.ts` through source maps.
- **The version comment is load-bearing.** `src/program.ts` carries
  `.version('0.1.0') // x-release-please-version`, which matches `extra-files`
  in `release-please-config.json`.
- **Country validation is a security guard.** The country code is interpolated
  into a hostname, so `getApiBase()` and `extractApiKey()` hard-validate against
  `VALID_COUNTRIES` before building a URL.
- **API keys are country-scoped.** `set-country` deliberately clears `apiKey`
  when the country actually changes, and `search` auto-logs-in using the
  configured country.
- **A config file without a country is Austrian.** The default country is
  `de`, but versions up to 1.1 defaulted to `at` and stored the country only
  on `set-country`. `fallbackCountry()` in `src/config.ts` therefore reads a
  non-empty file without `country` as `at` (so its stored key keeps working),
  and `saveConfig()` always writes the country. The default ZIP code follows
  the country (`defaultZipCode()`).
- **`login` is scraping, not an account login.** It fetches the public site,
  regex-scans the HTML and boot scripts for an embedded key, and brute-force
  validates candidates against the live search endpoint. It breaks whenever
  Marktguru ships a new frontend bundle, which the offline tests in
  `tests/auth.test.ts` (mocked pages) cannot notice; only the live tests do.
- **The stored key belongs to the config file's country.** `getConfig()`
  applies `MARKTGURU_COUNTRY` / `MARKTGURU_ZIP` on top of the file,
  `getFileConfig()` doesn't, and `saveConfig()` never persists the
  environment. `ensureApiKey` uses the stored key only for the file's
  country; other countries (environment or a per-call `country`) log in and
  keep the key in memory, dropped again when a search with it fails.
- **`--retailer` filters client-side** on `advertisers[].name`, which is why
  `runSearch` over-fetches 100 results and rewrites `totalResults` to the
  post-filter count.
- **Two different default limits:** 10 in `src/commands/search.ts`, 20 in the
  `search()` fallback in `src/api.ts`.
- **ESLint covers `src/` and `tests/`** via the `tsconfig-lint.json` and
  `tsconfig-tests.json` projects. Linting the tests needs `dist/*.d.ts`, so
  `mise run eslint` builds first. A new `.ts` file anywhere else makes type-aware
  linting fail.
- **Source maps stay out of the package.** They are built for coverage and
  excluded via `!dist/**/*.map` in `files`.
- **`serve` guards every request in `checkRequest()`.** The `Host` allow-list
  is only set on loopback binds; other binds rely on the token, which
  `startServer()` requires for them.

## Docker

`Dockerfile` copies the prebuilt `dist/` (`mise run docker-build` builds
it first) and installs the runtime dependencies with Bun from `bun.lock`.
Without arguments the image runs `mcp`. `docker-mcp.yml` is the server
definition for the Docker MCP Toolkit, `mise run docker-register [<profile>]`
adds it to a profile. The `docker` CI job builds the image and lists its tools
through the gateway; `publish.yml` pushes `udondan/marktguru` multi-arch to
Docker Hub on release (environment `docker-hub`, secret `DOCKERHUB_TOKEN`,
variable `DOCKERHUB_USERNAME`), signs it keyless with cosign and sets the
Docker Hub description from `DOCKERHUB.md`. Started by hand with the input
`tag`, it finishes a release whose run failed and skips what is published
already.

## Documentation

- When a change touches what the docs describe, update every document that
  describes it in the same change: README.md, SECURITY.md,
  skills/marktguru-grocery-deals/SKILL.md and DOCKERHUB.md (see
  CONTRIBUTING.md).
- DOCKERHUB.md is the page on Docker Hub, set by the publish workflow on
  every release. Keep its quick start, variables, MCP tool, commands and tags
  in step with the README. Docker Hub takes at most 25,000 bytes, and every
  link must be an absolute URL.
