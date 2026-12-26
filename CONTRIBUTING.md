# Contributing

## Setup

Node.js and Bun are pinned in `mise.toml`, the only place for their versions;
the workflows install them from there with `jdx/mise-action`. Bun is the
package manager (`bun.lock`). Node runs the CLI and the tests. npm is only
used for `npm pack` and `npm publish`.

```sh
mise install
mise run install   # bun install --frozen-lockfile
```

Install the git hooks once per clone, before your first commit:

```sh
mise run hooks   # symlinks .githooks/* into the shared hooks directory
```

Run it again in the main checkout after a hook was added.

The hook checks what CI checks quickly. It needs [mise](https://mise.jdx.dev),
[jq](https://jqlang.org/download/) and
[qlty](https://docs.qlty.sh/cli/quickstart), and `mise run install` done.
A missing tool aborts the hook with a link to its installation. Git ignores
the installed hooks if `core.hooksPath` is set; `mise run hooks` then prints a
note, and the hooks in that path must call the ones in the hooks directory.

- `pre-commit` builds `dist/` (a type error blocks the commit and is
  printed), runs ESLint, the TDQS lint of the MCP tool descriptions (like
  `mise run lint-tools`), markdownlint-cli2 in the version of the CI action
  (offline, from the npm cache that `mise run hooks` fills), the check that `mcpName`
  in `package.json` equals `name` in `server.json`, `qlty check --all` and
  the gate on new `qlty` smells compared to `origin/main`. When the commit
  changes `.github/` or `mise.toml`, it also runs actionlint and
  `zizmor --offline`.

The tests, the live tests, the Docker build and the MCP Registry validation
are not part of the hook. Run `mise run test` yourself, CI runs the rest.
Never bypass the hooks with `--no-verify`.

Run the CLI from a checkout:

```sh
bun run dev --help     # Bun runs the TypeScript directly
bun run start --help   # Node, from dist/, needs a build first
```

## Checks

The mise tasks in `mise.toml` are what CI runs in `.github/workflows/test.yml`.
`mise tasks` lists all of them:

```sh
mise run eslint             # build, then lint with ESLint
mise run lint-tools         # build, then lint the MCP tool descriptions (TDQS)
mise run format             # prettier --write .
mise run test               # build, then all tests under c8, including live tests
mise run test-unit          # the same without the live tests
mise run validate-package   # npm pack and check the tarball contents
```

Longer task logic lives in `scripts/`.

CI also runs these, and all of them must report nothing:

```sh
qlty check --all        # plugins of .qlty/qlty.toml
qlty smells --all       # complexity, nesting, duplication
bunx markdownlint-cli2@0.24.2  # every Markdown file except CHANGELOG.md
```

On pull requests, `qlty smells` fails on new smells compared to `main`. The
`actions` job lints the workflows with actionlint (with shellcheck) and
zizmor, in the versions of `mise.toml`.

Fix findings instead of silencing them. Only a deliberate finding, such as a
fake key in a test fixture, gets a `[[triage]]` entry in `.qlty/qlty.toml`,
scoped to the single rule and file, with a comment that says why.

## Tests

The tests import the compiled `dist/`, so always run them through `mise run test`,
`mise run test-unit` or the package scripts, which build first. A bare
`node --test` tests whatever build is lying around. One file or one test:

```sh
bun run build && node --test tests/query.test.ts
bun run build && node --test --test-name-pattern "<name>" tests/query.test.ts
```

Node runs the test files by stripping their types, so they may only use
erasable syntax (no enums, namespaces or parameter properties).
`tsconfig-tests.json` enforces that.

Offline tests mock `fetch` and never reach the network. They set `HOME` to a
temporary directory before importing `dist/` (see `tests/helpers.ts`), so they
never touch your `~/.marktguru`.

Coverage must stay at 100 % of lines, branches, functions and statements. c8
fails both `mise run test` and `mise run test-unit` below that (`.c8rc.json`), and
Codecov requires 100 % patch coverage on pull requests. The offline tests
alone must reach it, because the Coverage workflow uploads the results of
`mise run test-unit` from `main`. Remove unreachable branches instead of adding
`c8 ignore` comments.

## The real service

Marktguru has no public API. `login` reads the key that the public website
embeds, and it breaks whenever Marktguru ships a new frontend. The offline
tests can't notice that, so `tests/live.test.ts` runs the built CLI end to end
against the live sites of both countries, with an isolated `HOME`. Live tests
have names starting with `live:`.

`mise run test` runs them and needs network access. `mise run test-unit` skips them.
CI runs `mise run test` in the `test` job, one run at a time: the jobs of the Test
workflow wait for their turn through boarding-gate.

Keep requests to Marktguru to what you need to check a change. Don't run the
live tests or the CLI in loops or unattended, and follow the Marktguru terms of
use.

## Project rules

- Exact dependency versions in `package.json`, no `^` or `~`.
- Don't relax the country check in `getApiBase()` and `extractApiKey()`. The
  country is part of the hostname, and only `at` and `de` exist.
- `serve` stays read-only: no endpoint may return the API key or change the
  configuration. Keep the bind, token, `Host` and `Origin` checks when adding
  endpoints.
- The text output of `config` and `login` shows the API key only truncated.
  Keep it that way.
- Results go to stdout. `--explain` and every warning go to stderr, so JSON
  output stays pipeable. In `marktguru mcp`, stdout carries the protocol, so
  nothing in the search path may write to it.
- `mise run validate-package` checks a fixed list of files in
  `scripts/validate-package.sh`. Extend it when you add a module under `src/`.
- When the code or the build starts to depend on a new file, add it to the
  `code` filter of the `changes` job in `.github/workflows/test.yml`. Otherwise
  the tests are skipped on pull requests that only change that file.
- CodeQL (`.github/workflows/codeql.yml`) runs from the Test workflow, one
  analysis per language, each only when its `codeql-<language>` filter matches.
  The `required` job covers it: a skipped analysis passes, and an analysis fails
  on an open alert of severity `error` or of security severity high or above.
  Fix such an alert, or dismiss a false positive on GitHub with its reason (for
  example "used in tests"): a dismissed alert no longer blocks.
- Keep the `oven/bun` tag of the `Dockerfile` on the Bun version of
  `mise.toml`.
- Never edit the version by hand. release-please owns it in `package.json`,
  `src/program.ts` (the `x-release-please-version` comment), `server.json` and
  `.release-please-manifest.json`.

## Documentation

`README.md` documents the commands and flags for people,
`skills/marktguru-grocery-deals/SKILL.md` documents them for agents. A change
to a command or flag updates both. The skill's directory name must match the
`name` in its frontmatter.

`DOCKERHUB.md` is the page of the image on Docker Hub. The publish workflow
sets it on every release. A change to the commands, the MCP tool, the
environment variables or the image tags updates it too. Docker Hub takes at
most 25,000 bytes, and every link and image needs an absolute URL. `SECURITY.md`
describes what the tool sends and stores and how to verify a release; keep it
in step with such changes as well.

## Commits

Commits follow [Conventional Commits](https://www.conventionalcommits.org).
Pull requests are squash merged with their title as the commit message, so the
title must be a conventional commit too. `.github/workflows/pr-conventional-title.yml`
checks it.

- `feat:` and `fix:` only for changes to the shipped CLI, HTTP API or MCP
  server. `fix:` only fixes broken behavior.
- `chore:` for tooling, CI, tests and dev dependencies.
- `build(deps):` for updates of runtime dependencies (`dependencies` in
  `package.json`). It is the only dependency type that makes a release.
- `docs:` for documentation only.

## Releases

release-please opens a release pull request on every push to `main`. Every
Monday at 09:00 UTC, the Schedule Release Automerge workflow enables auto-merge
on it. The release tag then publishes the package to npm with provenance, the
Docker image to Docker Hub with its description and the server to the MCP
Registry.

When a publish run fails, fix the cause on `main` and start the Publish
packages workflow by hand with the release tag as input `tag`
(`gh workflow run publish.yml --ref main -f tag=v1.2.3`). Re-running the tag's
run would use the workflow file of the tag. The run skips what is published
already: the version on npm, the image on Docker Hub (version tags are never
pushed again) and the version in the MCP Registry.
