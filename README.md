# oh my unix cmd

> The Unix port of `cmd.exe` that this framework extends is made by
> [ChenPi11](https://github.com/ChenPi11/cmd). This project is a separate,
> standalone extension framework on top of it.

An oh-my-zsh style extension framework for the Unix port of the Windows
`cmd.exe` shell. It brings themes and plugins to the cmd prompt.

It is fully standalone: it does not require any build-time changes to the
cmd source tree. Everything lives in this directory and in the user's home.

## Requirements

- A POSIX shell (`sh`) for the `omuc` manager and `install.sh`.
- A working `cmd` shell for the runtime part (the `.bat` scripts), so that
  the startup hook (`~/.cmd/autorun.bat`) can `CALL` the framework's
  `init.bat`.

## Quick start

```
./install.sh
```

or, from anywhere:

```
bin/omuc init
```

This copies the framework into `$OMUC_HOME` (default
`~/.oh-my-unix-cmd`), writes the per-user AutoRun hook
`~/.cmd/autorun.bat`, and symlinks `bin/omuc` into `~/.local/bin`.

Start a new cmd session (or type `reload` once you are in one) and the
framework loads automatically. To verify the installation:

```
omuc status
omuc doctor
```

## Usage

```
omuc                      show the framework status
omuc init                 install the framework and enable startup
omuc off                  disable the startup hook
omuc remove [-f]          uninstall the framework completely
omuc theme                list available themes
omuc theme <name>         activate the given theme
omuc plugin               list plugins and their state
omuc plugin <name> [on|off]  enable, disable or toggle a plugin
omuc reload               apply the current configuration
omuc update               update the framework
omuc doctor               check the installation health
```

`omuc remove` (or `./install.sh remove`) removes `$OMUC_HOME`, the
startup hook and the manager symlink, and asks for confirmation unless
`-f` is given.

Themes and plugins are activated by editing `config.bat` (via `omuc theme`
/ `omuc plugin`, or by hand). Changes take effect when a new cmd session
starts or when you run `reload` in the running session; the framework
defines `reload` as a DOSKEY macro, so just type `reload`.

## Layout

```
bin/omuc        the manager (POSIX shell)
install.sh      convenience installer
init.bat        framework bootstrap, CALLed by the AutoRun hook
config.bat      user configuration (theme + enabled plugins)
lib/core.bat    shared definitions (ANSI color variables, helpers)
themes/         prompt themes (default, minimal, powerline, unix)
plugins/        opt-in extensions (aliases, colors, unix, suggest)
custom/         your own scripts (loaded at the end)
VERSION         framework version
```

### Runtime paths

- `OMUC_HOME`  where the framework is installed (default `~/.oh-my-unix-cmd`).
- `OMUC_SYSTEM` the source directory `omuc update` pulls from (the shipped
  copy next to this project by default).
- `OMUC_BIN`   where `omuc init` links the manager (default `~/.local/bin`).

## Writing a theme

Create `themes/mytheme.bat`. It should set the `PROMPT` variable; the
shared ANSI color variables from `lib/core.bat` (e.g. `%OMUC_FG_GREEN%`,
`%OMUC_RESET%`) are available. Example:

```
SET "PROMPT=%OMUC_FG_GREEN%$P$G%OMUC_RESET% "
```

## Writing a plugin

Create `plugins/mycool.bat`. It runs on every framework load and should
stay idempotent. Add the plugin to `OMUC_PLUGINS` in `config.bat` (or run
`omuc plugin mycool on`).

## The suggest plugin

`omuc plugin suggest on` turns on fish-style editing hints. It requires
the cmd shell built with the `lsuggest` editing support (the `cmd`
project); without it the plugin has no effect. It sets two switches:

- `OMUC_SUGGEST=on` — the most recent history command that starts with
  what you have typed is shown dimmed after the cursor. Press `Right` or
  `Ctrl+F` to accept the suggestion, keep typing to ignore it.
- `OMUC_CHECK=on` — the first word is painted green when it names an
  existing command (a builtin, a program on `PATH`, or a file) and red
  when the command is not found.

Both switches are re-read on every key press, so `omuc plugin suggest off`
(or setting `OMUC_SUGGEST=off` in `config.bat` + `reload`) disables them
immediately.

## Authors

- **FuncSonicYEAH** — author and maintainer of this project.

## License

GPL-3.0-or-later. See `LICENSE`.