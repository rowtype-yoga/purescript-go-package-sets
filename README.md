# purescript-go-package-sets

Package sets for PureScript on Go. Point your `spago.yaml` at one and the Go bindings, the gRPC
and HTTP libraries and the registry packages that work on Go are all there, at versions that build
together. No `extraPackages` lists.

It's what [purerl's package sets](https://github.com/purerl/package-sets) are for Erlang, for
[googoo](https://github.com/i-am-the-slime/iris-go-backend), the PureScript compiler with a Go
backend.

## Using it

```yaml
package:
  name: hello
  dependencies:
    - effect
    - go-io
    - prelude
workspace:
  packageSet:
    url: https://raw.githubusercontent.com/rowtype-yoga/purescript-go-package-sets/go-0.1.19-20261211/packages.json
```

```purescript
module Main where

import Prelude

import Effect (Effect)
import Go.IO (launchIO_)
import Go.IO.Console (log)

main :: Effect Unit
main = launchIO_ do
  log "hello from Go"
```

```
$ googoo run
hello from Go
```

You need googoo 0.1.19-go.5 or newer, Go 1.27 and Spago 1.0:

```bash
brew install spago i-am-the-slime/tap/googoo
```

`googoo go` builds the binary without running it and prints where it put it. `googoo add go-map`
adds a package from the set to your `spago.yaml`.

### Starting from `googoo new`

`googoo new` writes a `spago.yaml` on the registry's set. Swap its `packageSet` for the URL above,
and swap its test dependency too: `assert` isn't in this set, and Spago stops at the first
package that's missing, `googoo add` included.

### Tests

Specs run with go-spec's runner, as an ordinary program:

```yaml
package:
  name: hello
  dependencies:
    - effect
    - go-io
    - prelude
  test:
    main: Test.Main
    dependencies:
      - go-spec
      - spec
workspace:
  packageSet:
    url: https://raw.githubusercontent.com/rowtype-yoga/purescript-go-package-sets/go-0.1.19-20261211/packages.json
```

```purescript
module Test.Main where

import Prelude

import Effect (Effect)
import Test.Spec (describe, it)
import Test.Spec.Assertions (shouldEqual)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner.Go (runSpecAndExitProcess)

main :: Effect Unit
main = runSpecAndExitProcess [ consoleReporter ] do
  describe "addition" do
    it "adds" do
      (1 + 1) `shouldEqual` 2
```

```
$ googoo run --main Test.Main
addition
  ✓︎ adds

Summary
1/1 test passed
```

It exits with 1 when a spec fails. `googoo test` runs tests with Node.js, which the Go-only
packages here don't support.

## What's in it

| | Packages |
| --- | --- |
| Go's standard library, from [purescript-go](https://github.com/i-am-the-slime/purescript-go) `v0.12.2` | `go-io`, `go-os`, `go-exec`, `go-http`, `go-websocket`, `go-time`, `go-bytes`, `go-strings`, `go-map`, `go-spec`, `go-crypto` (HMAC, AES-GCM, Ed25519/ECDSA/RSA, JWK, argon2id passwords), `go-jwt`, `go-oauth` (OAuth 2.0 with PKCE, OpenID Connect), `go-otel` (OpenTelemetry traces and metrics), `go-prometheus`, `go-diagnostics` (health, readiness, pprof), `go-encoding`, `go-compress`, `go-archive`, `go-csv`, `go-sql` (SQLite without cgo), `go-config` (`.env`, YAML, TOML), `go-slog`, `go-signal` (not on Windows), `go-optparse` |
| [optparse](https://pursuit.purescript.org/packages/purescript-optparse) `5.0.1`, from the registry, with what it needs; on Go through `go-optparse`'s `Go.Options.Applicative` | `optparse`, `exitcodes`, `open-memoize`, `node-process`, `node-streams`, `node-buffer`, `node-event-emitter`, `posix-types` |
| [yoga-protobuf](https://github.com/rowtype-yoga/purescript-yoga-protobuf) `v0.3.0` | `yoga-protobuf` |
| [yoga-http-mog](https://github.com/rowtype-yoga/purescript-yoga-http-mog) `v0.6.0`, HTTP APIs as types serving Mog handlers (it was yoga-go-http-om); [Mog](https://github.com/rowtype-yoga/purescript-mog) `v0.2.0`: Om on Go, with yoga-om's error handlers, slog logging, ZLayer-style layers and `Mog.Prelude` | `yoga-http-mog`, `mog`, `mog-slog`, `mog-layer`, `mog-prelude` |
| [yoga-yaml](https://github.com/rowtype-yoga/purescript-yoga-yaml) `v0.1.0`: YAML with yoga-json's `ReadForeign` and `WriteForeign`, on JavaScript and Go | `yoga-yaml` |
| [yoga-om-layer](https://github.com/rowtype-yoga/purescript-yoga-om-layer) `v2.2.0` | `yoga-om-layer` |
| [yoga-postgres](https://github.com/rowtype-yoga/purescript-yoga-postgres) `v0.4.0`, [yoga-postgres-om](https://github.com/rowtype-yoga/purescript-yoga-postgres-om) `v0.2.0` (`yoga-postgres-omio` `v0.3.0`, on Mog) and [yoga-sql-types](https://github.com/rowtype-yoga/purescript-yoga-sql-types) `v0.3.0`, Postgres on pgx | `yoga-postgres`, `yoga-postgres-io`, `yoga-postgres-om`, `yoga-postgres-omio`, `yoga-sql-types` |
| [yoga-connect](https://github.com/rowtype-yoga/purescript-yoga-connect) `v0.4.0`, `yoga-connect-go` `v0.5.0` and `yoga-strom-io` `v0.5.3`, on Mog | `yoga-connect`, `yoga-connect-go`, `yoga-strom-io` |
| [Bubble Tea](https://github.com/i-am-the-slime/purescript-bubbletea) `v0.3.0`, [Bubbles](https://github.com/i-am-the-slime/purescript-bubbles), [Huh](https://github.com/i-am-the-slime/purescript-huh), [Lip Gloss](https://github.com/i-am-the-slime/purescript-lipgloss), [Harmonica](https://github.com/i-am-the-slime/purescript-harmonica) and [Glamour](https://github.com/i-am-the-slime/purescript-glamour) `v0.2.0` | `bubbletea`, `bubbles`, `huh`, `lipgloss`, `harmonica`, `glamour` |
| The registry, from its package set `80.8.1` | `prelude`, `effect`, `aff`, `avar`, `arrays`, `strings`, `ordered-collections`, `unordered-collections`, `foreign-object`, `refs`, `st`, `transformers`, `variant`, `record`, `datetime`, `now`, `int64`, `yoga-json`, `yoga-om`, `spec`, `uuid` and what they need |
| More of the registry, also from `80.8.1`, each one run on Go in `verify/parsers`, `verify/json` and `verify/libraries` | parsers and printers: `parsing`, `string-parsers`, `language-cst-parser`, `dodo-printer`; JSON: `json`, `argonaut-core`, `argonaut-codecs`, `argonaut-generic`, `argonaut-traversals`, `codec`, `codec-json`, `codec-argonaut`; optics and testing: `profunctor-lenses`, `quickcheck`, `quickcheck-laws`; data: `these`, `filterable`, `graphs`, `bigints`, `precise`, `fixed-precision`, `pathy`, `colors`, `css`; recursion and effects: `matryoshka`, `freet`, `coroutines`, `aff-coroutines`, `run`, `monad-loops`; type-level: `typelevel-lists`, `convertable-options`, `interpolate`, `yoga-format`. 124 registry packages in all |
| Registry libraries with JavaScript foreign imports that googoo implements in Go, also from `80.8.1`, each one run on Go in `verify/js-libraries` | `js-uri`, `uri`, `routing-duplex`, `formatters`, `strings-extra`, `uint`, `debug`, `untagged-union`, `undefined-is-not-a-problem`, `record-studio` |

`packages.json` has the full list with versions. A set never changes once it's tagged, a new one
gets a new tag.

## Tags

`go-<googoo version>-<date>`, like purerl's `erl-<purs version>-<date>`. The googoo version is
the oldest one the set was checked with, newer ones work too. A second set on the same day gets a
`.1`, a third a `.2`.

| Tag | googoo | Registry set | What changed |
| --- | --- | --- | --- |
| `go-0.1.19-20261216` | googoo main after 0.1.19-go.6 | 80.8.1 | purescript-go `v0.12.3`: `Go.Net.HTTP.sendWithin` gives up on a request once its Context is done, `Go.OS.Stdio.stderrIsTerminal` |
| `go-0.1.19-20261211` | 0.1.19-go.5 | 80.8.1 | purescript-go `v0.12.0`: go-otel, go-prometheus, go-diagnostics, go-jwt, go-oauth, go-strings, more go-crypto and go-http; yoga-go-http-om `v0.4.1`: tracing and bearer middleware, OmIO; js-uri, uri, routing-duplex, formatters, strings-extra, uint and debug, whose JavaScript foreign imports googoo now implements in Go |
| `go-0.1.18-20261201` | googoo main after 0.1.18-go.14 (iris-go v0.9.6) | 80.8.1 | purescript-go `v0.6.0`: go-crypto, go-csv, `Go.OS.File` line reading, go-http runs handlers with `aff.RunHere`; yoga-go-http-om `v0.3.0`: typed JSON replies, fewer allocations, readable 400s, middleware; yoga-connect `v0.4.0`: Connect JSON on Go and `map<k, v>` fields |
| `go-0.1.18-20261128` | 0.1.18-go.12 | 80.8.1 | checked with googoo 0.1.18-go.12, the same packages as before |
| `go-0.1.18-20261127` | 0.1.18-go.7 | 80.8.1 | checked with googoo 0.1.18-go.7, the same packages as before |
| `go-0.1.18-20261126.10` | 0.1.18-go.6 | 80.8.1 | go-map: Go's built-in map in Effect like a Ref, from purescript-go `v0.5.0`; yoga-go-http-om `v0.2.1` |
| `go-0.1.18-20261126.9` | 0.1.18-go.6 | 80.8.1 | go-spec: `runSpecAndExitProcess` for specs on Go, from purescript-go `v0.4.0` |
| `go-0.1.18-20261126.8` | 0.1.18-go.6 | 80.8.1 | yoga-connect `v0.3.2`: compiles with purs and runs on JavaScript, enums work there, and protoc reads the `.proto` of a method whose message has its name |
| `go-0.1.18-20261126.7` | 0.1.18-go.6 | 80.8.1 | yoga-connect `v0.3.1`: a bidi call reaches the server before the client has sent anything |
| `go-0.1.18-20261126.6` | 0.1.18-go.5 | 80.8.1 | yoga-connect `v0.3.0`: gRPC services as PureScript types, with their protocol buffer codecs and `.proto` worked out from them |
| `go-0.1.18-20261126.5` | 0.1.18-go.5 | 80.8.1 | Postgres: yoga-postgres `v0.4.0` with yoga-postgres-io, yoga-postgres-om `v0.2.0` with yoga-postgres-omio, yoga-sql-types `v0.3.0`; uuid |
| `go-0.1.18-20261126.4` | 0.1.18-go.5 | 80.8.1 | yoga-om-layer `v2.2.0`, which runs on Go |
| `go-0.1.18-20261126.3` | 0.1.18-go.5 | 80.8.1 | `Int` is Go's `int` in every Go binding (purescript-go `v0.3.0`, Bubble Tea `v0.3.0`, the rest `v0.2.0`); Harmonica and Glamour |
| `go-0.1.18-20261126.2` | 0.1.18-go.4 | 80.8.1 | checked with googoo 0.1.18-go.4, the same packages as before |
| `go-0.1.18-20261126.1` | 0.1.18-go.3 | 80.8.1 | Bubble Tea, Bubbles, Huh and Lip Gloss for terminal UIs |
| `go-0.1.18-20261126` | 0.1.18-go.3 | 80.8.1 | checked with googoo 0.1.18-go.3, the release that renamed `iris` to `googoo` |
| `go-0.1.18-20261125.1` | 0.1.18-go.2 | 80.8.1 | yoga-go-http-om `v0.1.2`, which takes yoga-om 2.x |
| `go-0.1.18-20261125` | 0.1.18-go.2 | 80.8.1 | the first set |

Switching sets is changing the tag in the URL.

## Adding a package

Open a pull request with:

1. The package in `packages.json`. From the registry it's just the version:

   ```json
   "variant": "8.0.0"
   ```

   From git it's the repository, a tag, the folder in it if there's more than one package, and
   what it depends on, as its `spago.yaml` says:

   ```json
   "go-io": {
     "git": "https://github.com/i-am-the-slime/purescript-go.git",
     "ref": "v0.2.0",
     "subdir": "packages/go-io",
     "dependencies": ["aff", "arrays", "console", "..."]
   }
   ```

2. For a package from git, a check in `verify/<package>/`: a `spago.yaml` for a package called
   `verify-<package>` with a `run.main`, a small program in `src/` that uses the package, and an
   `expected.txt` with exactly what the program prints. `verify/go-io` is a good one to copy.
   A registry package that needs Go to prove itself can get a line in `verify/base` instead.

3. A run of the checks:

   ```bash
   gogogo scripts/verify.purs
   ```

   or with googoo alone:

   ```bash
   googoo run -p verify-runner
   ```

## The checks

`scripts/verify.purs` makes a fresh project in a temporary folder that gets its packages from the
set and nowhere else. In it:

- every registry package compiles (`googoo build` of a package that depends on all of them),
- every package in `verify/` compiles to Go, runs, and prints exactly its `expected.txt`,
- and every package that comes from git has such a check.

CI has no database, so the Postgres checks point their pool at a port nothing listens on: they
prove a typed query program compiles, links pgx and fails the way it should. The libraries' own
specs run against a real Postgres.

```
ok    registry packages compile
ok    base on Go
ok    go-bytes on Go
...
ok    yoga-connect-go on Go
Every check passed.
```

Give it a URL to check a set that's already published:

```bash
gogogo scripts/verify.purs https://raw.githubusercontent.com/rowtype-yoga/purescript-go-package-sets/go-0.1.18-20261126.9/packages.json
```

`IRIS` picks another googoo binary. CI runs the checks on every push and tag, with the released
googoo the tag is named after.
