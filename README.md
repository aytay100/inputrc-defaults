# inputrc-defaults

Readline defaults for history search: the arrow keys walk the history
prefix instead of scrolling the whole buffer, and completion is case
insensitive with coloured candidates. The entry point is `.inputrc`.

## Behaviour

- `Up` and `Down` search backwards and forwards through lines that
  share the text before the cursor, which is the behaviour most people
  expect from a modern shell.
- `Ctrl-R` and `Ctrl-S` keep the classic incremental search, so the
  prefix binding is additive rather than a replacement.
- Completion ignores case, maps case for mixed input, and lists
  candidates on the first tab instead of the second.
- The bell is disabled and bracketed paste is enabled, so a pasted
  block is not executed line by line.
- `bashrc.d/readline.sh` exports `INPUTRC`, which lets a checkout be
  used without copying anything into the home directory.

## Usage

```sh
git clone https://github.com/aytay100/inputrc-defaults
cd inputrc-defaults
./install.sh --dry-run
./install.sh
```

The installer copies `.inputrc` to `~/.inputrc`, keeping a `.bak` of any
file it did not write, and appends one marker block to `~/.bashrc`.
Passing `--target` installs the rc file somewhere else.

## Caveats

- Only bash and readline are covered; zsh needs its own setup.
- `$include /etc/inputrc` is best effort and is skipped on systems
  without that file.
- The vi profile in `config/profiles.json` documents bindings; the
  installer does not apply it.
- Bindings assume a terminal that sends both CSI and SS3 arrow
  sequences, so both forms are registered.

## Tests

```sh
bash tests/check_inputrc.sh
```
