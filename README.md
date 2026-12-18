# haxelib-monorepo

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Haxe: 4.3](https://img.shields.io/badge/Haxe-4.3-ea8220?logo=haxe&logoColor=white)](https://haxe.org/)
[![Output: haxelib .zip](https://img.shields.io/badge/output-haxelib%20.zip-0a7bbb)](#running-things)
[![Docker: aljazmc/heaps-buildforlinux](https://img.shields.io/badge/Docker-aljazmc%2Fheaps--buildforlinux-2496ed?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/heaps-buildforlinux)
[![CI: local, act](https://img.shields.io/badge/CI-local%2C%20act-6b4fbb?logo=githubactions&logoColor=white)](#ci)

Haxe libraries for [lib.haxe.org](https://lib.haxe.org/), the haxelib repository: one folder a library, and a packer and a test runner at the root.

| Path | What it is |
| --- | --- |
| `<library>/` | A library: `haxelib.json`, its sources in the `classPath` of the JSON, a `README.md` that lib.haxe.org shows, and `tests/TestMain.hx`, e.g. `starter/`. The folder is named after the JSON's `name`. |
| `Build.hx` | Checks a library's `haxelib.json` and packs the library, without its tests, into `build/<library>-<version>.zip`: `haxe --run Build <library>`. |
| `test.sh` | Packs a library, installs the package into `.haxelib/`, the repository's own haxelib repository, and runs its tests with [utest](https://lib.haxe.org/p/utest/) on Haxe's interpreter and on HashLink. |
| `.github/act/ci.yml` | The local CI. |
| `.github/workflows/publish.yml` | Publishing, commented out until there is something to publish, but for its job `lint`, ShellCheck. |

## A library

`starter/` has `starter.Greeter.greet(?name)`, a greeting for someone, or for the world when nobody is named. A new library: copy `starter/` to `<name>/`, change `name`, `description` and `tags` in its `haxelib.json`, its package under `src/` and its tests. See the [haxelib.json reference](https://lib.haxe.org/documentation/creating-a-haxelib-package/) for the other fields.

## Running things

Haxe, haxelib and HashLink run in Docker, in [`aljazmc/heaps-buildforlinux`](https://hub.docker.com/r/aljazmc/heaps-buildforlinux), the image of the CI, nothing is installed on the host:

```sh
./project.sh test starter      # test it, interpreted and on HashLink
./project.sh build starter     # build/starter-1.0.0.zip
./project.sh lint              # ShellCheck the scripts
./project.sh haxe <args>       # any Haxe command, e.g. ./project.sh haxe --version
./project.sh haxelib <args>    # haxelib on .haxelib/, e.g. ./project.sh haxelib list
./project.sh clean [-n]        # remove build/ and .haxelib/ (-n only lists it)
./project.sh shell             # a shell in the container
```

`clean` removes only what git ignores and does not track, so never a committed file or a secret, works from whichever directory it is run, and prints nothing unless something fails.

`docker-compose.yml` runs them as the host user on the repository, without the image's entrypoint, which would set up a haxelib repository with Heaps in the container's home. `build/` and `.haxelib/` are ignored by git; the first test downloads utest into `.haxelib/`. To try a package elsewhere: `haxelib install build/starter-1.0.0.zip`.

## CI

The CI is local only, run from the root with `gh act --trust-project-actrc` ([act](https://github.com/nektos/act)), never on GitHub. It reads `.actrc`; act ignores its container options, which mount the volume, without `--trust-project-actrc`. `.actrc` runs `.github/act/ci.yml` in `aljazmc/heaps-buildforlinux`: it checks the scripts with ShellCheck, tests and packs every library and copies the packages into the `haxelib-monorepo-ci` Docker volume, under `build/`.

## Publishing

`.github/workflows/publish.yml` is commented out until there is something to publish, but for its job `lint`, ShellCheck, which runs on a tag or by hand: remove the `# ` at the start of the other lines to enable the rest, which then runs after `lint`. Enabled, it runs on GitHub's own `ubuntu-latest`, with Haxe installed from Ubuntu: run by hand, it tests and packs a library; on a tag `<library>-v<version>`, e.g. `starter-v1.0.0`, it also submits the package with `haxelib submit`. Ubuntu has no HashLink, so there the tests run on Haxe's interpreter only. The top of the file lists what it needs before the first run: a user registered on lib.haxe.org and its password in the secret `HAXELIB_PASSWORD`.

## License

[MIT](LICENSE)
