# haxelib-monorepo

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Haxe: 4.3](https://img.shields.io/badge/Haxe-4.3-ea8220?logo=haxe&logoColor=white)](https://haxe.org/)
[![Output: haxelib .zip](https://img.shields.io/badge/output-haxelib%20.zip-0a7bbb)](#usage)
[![Docker: aljazmc/heaps-buildforlinux](https://img.shields.io/badge/Docker-aljazmc%2Fheaps--buildforlinux-2496ed?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/heaps-buildforlinux)
[![CI: local, act](https://img.shields.io/badge/CI-local%2C%20act-6b4fbb?logo=githubactions&logoColor=white)](#continuous-integration)

A monorepo of Haxe libraries for [lib.haxe.org](https://lib.haxe.org/), the haxelib repository. Each library has its own folder; a shared packer and test runner sit at the root.

## Repository layout

| Path | Purpose |
| --- | --- |
| `<library>/` | One library: `haxelib.json`, its sources in the `classPath` the JSON names, a `README.md` that lib.haxe.org displays, and `tests/TestMain.hx`. For example `starter/`. The folder name matches the `name` in the JSON. |
| `Build.hx` | Checks a library's `haxelib.json` and packs the library, without its tests, into `build/<library>-<version>.zip`. Run it with `haxe --run Build <library>`. |
| `test.sh` | Packs a library, installs the package into `.haxelib/`, the repository's local haxelib repository, and runs its tests with [utest](https://lib.haxe.org/p/utest/), on Haxe's interpreter and on HashLink. |
| `.github/act/ci.yml` | The local continuous integration workflow. |
| `.github/workflows/publish.yml` | The publishing workflow. Only its `lint` job (ShellCheck) is active until there is something to publish. |

## Libraries

`starter/` provides `starter.Greeter.greet(?name)`, which greets the given name, or the world when no name is passed. It also serves as the template for new libraries:

1. Copy `starter/` to `<name>/`.
2. Change `name`, `description` and `tags` in its `haxelib.json`.
3. Rename its package under `src/` and adapt its tests.

The [haxelib.json reference](https://lib.haxe.org/documentation/creating-a-haxelib-package/) describes the remaining fields.

## Usage

Haxe, haxelib and HashLink run in Docker, in [`aljazmc/heaps-buildforlinux`](https://hub.docker.com/r/aljazmc/heaps-buildforlinux), the same image the CI uses, so nothing needs to be installed on the host:

```sh
./project.sh test starter      # test the library, interpreted and on HashLink
./project.sh build starter     # check and pack it into build/starter-1.0.0.zip
./project.sh lint              # check the scripts with ShellCheck
./project.sh haxe <args>       # run any Haxe command, e.g. ./project.sh haxe --version
./project.sh haxelib <args>    # run haxelib on .haxelib/, e.g. ./project.sh haxelib list
./project.sh clean [-n]        # remove build/ and .haxelib/ (-n only lists them)
./project.sh shell             # open a shell in the container
```

`docker-compose.yml` runs every command as the host user on the repository, so the files it writes belong to that user. It bypasses the image's entrypoint, which would otherwise set up a haxelib repository with Heaps in the container's home folder. The image is pinned by tag and digest. `build/` and `.haxelib/` are ignored by git; the first test run downloads utest into `.haxelib/`. To use a package in another project, run `haxelib install build/starter-1.0.0.zip`.

`clean` removes only files that git ignores and does not track, so it never touches a committed file or a secret. It works from any directory and prints nothing unless something fails.

## Continuous integration

The CI runs locally only, with [act](https://github.com/nektos/act), never on GitHub:

```sh
gh act --trust-project-actrc
```

act reads `.actrc`, which runs `.github/act/ci.yml` in `aljazmc/heaps-buildforlinux`. Without `--trust-project-actrc`, act ignores the container options in `.actrc`, which mount the output volume. The workflow checks the scripts with ShellCheck, tests and packs every library, and copies the packages to the `haxelib-monorepo-ci` Docker volume, under `build/`.

## Publishing

`.github/workflows/publish.yml` stays commented out until there is something to publish, except for its `lint` job, which runs ShellCheck on a tag or when started manually. To enable publishing, remove the `# ` at the start of the remaining lines; the publishing job then runs after `lint`.

Once enabled, the workflow runs on GitHub's `ubuntu-latest` with Haxe installed from Ubuntu. Started manually, it tests and packs a library. On a tag `<library>-v<version>`, for example `starter-v1.0.0`, it also submits the package with `haxelib submit`. Ubuntu does not package HashLink, so there the tests run on Haxe's interpreter only. The header of the file lists the prerequisites for the first run: a user registered on lib.haxe.org, and its password in the repository secret `HAXELIB_PASSWORD`.

## License

Released under the [MIT License](LICENSE).
