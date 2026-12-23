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
| `<library>/` | One library: `haxelib.json`, its sources in the `classPath` the JSON names, a `README.md` that lib.haxe.org displays, and its own tests, `tests/TestMain.hx`. For example `starter/`. The folder name matches the `name` in the JSON. |
| `tests/` | The universal tests, which every library passes: classes run with `haxe -cp tests --run <class> <library>`. It is not a library. |
| `Build.hx` | Checks a library's `haxelib.json` and packs the library, without its tests, into `build/<library>-<version>.zip`. Run it with `haxe --run Build <library>`. |
| `test.sh` | Runs the universal tests of `tests/`, then packs a library, installs the package into `.haxelib/`, the repository's local haxelib repository, and runs its tests with [utest](https://lib.haxe.org/p/utest/), on Haxe's interpreter and on HashLink. |
| `.github/act/ci.yml` | The local continuous integration workflow. |
| `.github/packages.sh` | The packages, their versions and release tags, shared by the local CI and the release workflow. |
| `.github/workflows/publish.yml` | The release workflow. Only its `lint` job (ShellCheck) is active until there is something to release. |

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
./project.sh check [name]      # pack and test every library, or one, as the release workflow does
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

## Naming conventions

A library's folder is named after the `name` in its `haxelib.json`, the name it has on lib.haxe.org, which `Build.hx` checks, and its `version` is a semantic version, as haxelib requires. A release is tagged `<name>-v<version>`, and its file is `<name>-<version>.zip`: for example, `starter-v1.0.0` and `starter-1.0.0.zip`.

## Releases

Each library is a package of its own: it is tested, versioned and released independently, while the tooling at the root is shared. `.github/packages.sh` defines the packages, the folders with a `haxelib.json`, for the local CI and the release workflow alike:

```sh
.github/packages.sh list                 # the packages
.github/packages.sh tag starter          # the release tag of one, starter-v1.0.0
.github/packages.sh unreleased           # the packages whose version has no release yet
```

`.github/workflows/publish.yml` releases on every push to `main`: each package whose version has no tag `<package>-v<version>` yet is tested and packed, released on GitHub with that tag, its `.zip`, and the commits since its previous release as notes, and submitted to lib.haxe.org with `haxelib submit`. Raising a package's version is therefore what releases it; a package that changed without a new version only produces a warning. A failed job can be rerun, as it keeps the release of its first run. To run the same checks locally, before raising a version or at any other time, use `./project.sh check`, or `./project.sh check <package>` for one package.

The workflow stays commented out until there is something to release, except for its `lint` job, which runs ShellCheck on every push to `main`. To enable it, remove the `# ` at the start of the remaining lines; the header of the file lists what has to be set up before the first run. The workflow runs on GitHub's `ubuntu-latest` with Haxe installed from Ubuntu, which does not package HashLink, so there the tests run on Haxe's interpreter only.

## License

Released under the [MIT License](LICENSE).
