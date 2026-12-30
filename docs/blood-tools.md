# Blood Tools

The compiled tools in this repo are written in [Blood](https://blood-lang.org/).
Each tool is a separate Blood package under `blood/`, with its own
`package.blood` and `package.lock`. The old bash and Python versions stay in
the repo, so you can compare the output.

| Tool | Package | Replaces | Status |
| ---- | ------- | -------- | ------ |
| `projects` | `blood/projects/` | `home/bin/projects-archive` and `home/bin/_projects.py` (Python) | In use on all three Macs |
| `projects workon` and `projects mkproject` | `blood/projects/` | `workon` and `mkproject` in `home/.bashrc.d/60-workon-archive.bash` (bash) | Called from `home/.bashrc.d/61-workon.bash` |
| `homesick-new` | `blood/homesick-new/` | `homesick` (the Ruby gem) | Installed on all three Macs; the setup still uses the gem |

The tools were first written in Rust and were ported to Blood on
2026-12-29. The output, the exit codes, and the files that the tools write
did not change.

## The Blood compiler

mise installs Blood from its GitHub releases, with the version pinned in
`home/.config/mise/config.toml`:

```toml
"github:anomalyco/blood" = "0.0.27"
```

Blood is pre-alpha and has no backward compatibility before 1.0. Thus the
version is pinned. To upgrade, change the pin, run `mise install`, then run
`just blood-check` and `just blood-install`. Do not use `blood update` or
`blood toolchain`: they manage `~/.blood`, which mise does not use.

The Blood build needs Clang 16 or later. The Xcode Command Line Tools have it.

## projects

`projects` manages the project registry in `~/Projects/projects.toml`. It
reads the file with the `toml` Blood package. It writes the file with its own
TOML writer, `blood/projects/tomldoc.blood`, which keeps the comments, the key
order, and the layout. See [Project Registry](projects.md).

`projects` starts in a few milliseconds, so `workon` tab completion does not
need a cache.

## workon and mkproject

`workon` and `mkproject` must change the shell that calls them: they run `cd`
and activate a virtualenv. A child process cannot do that. Thus the hidden
`projects workon` and `projects mkproject` subcommands print shell code, and
the two functions in `61-workon.bash` run `eval` on that output.

`projects workon` exits with a non-zero status and prints nothing to stdout
when it fails. Thus a failed lookup never runs part of an answer.

On a Mac that does not have the `projects` binary, `61-workon.bash` falls back
to the old bash versions. See
[How workon resolves a project](workon-process.md).

## homesick-new

`homesick-new` copies the symlink behavior of homesick, without castles. The
repo can live anywhere. `homesick-new` finds it in this order:

1. `--dir PATH`
2. `$HOMESICK_DIR`
3. `$HOMESICK_REPO`
4. `dir` in `~/.config/homesick/config.toml`
5. `~/.homesick/repos/dotfiles`

`homesick-new` does not have castle commands (`clone`, `list`, `generate`,
`destroy`, `exec_all`) or `rc`. It keeps the git commands that homesick
wraps: `status`, `diff`, `pull`, `push` and `commit`.

`--force` and `--skip` cannot be used together, on either side of the
subcommand. `homesick-new -f link -s` stops with exit code 2 and links
nothing.

`just homesick-new-install` puts it in `~/.local/bin` on each Mac. The setup
still uses the Ruby gem. See [Setting up a Mac](setup.md).

## The old versions

The old versions stay in the repo for comparison:

```shell
workon-archive <name>       # the old bash workon
mkproject-archive <name>    # the old bash mkproject
projects-archive list       # the old Python projects
```

## Build and install

```shell
just blood-check            # blood check, lint, and test for each package
just blood-install          # build and install every tool to ~/.local/bin
just projects-install
just homesick-new-install
```

Each package has its tests in `*_tests.blood` files next to the code. The
`blood-check` pre-commit hook runs `blood check` and `blood lint` when a file
under `blood/` changes, and CI runs `blood test` for both packages.

A new tool is a new package: run `blood new blood/<name>`, give it `caps` for
only the host access it needs, and add it to the `blood-check` and
`blood-install` recipes, the pre-commit hook, and the CI job.

!!! warning "Test with a sandbox HOME"
    Run a tool under test with `env -i`, a temporary `HOME`, and for
    `projects` a `PROJECTS_TOML` that points to a copy. A test run against the
    real `HOME` once replaced `~/.config/herdr-app` with a symlink and added
    entries to the real registry.
