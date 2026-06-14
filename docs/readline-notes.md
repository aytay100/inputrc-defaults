# Notes on the readline defaults

## Scope

This repository carries one hand written `.inputrc` and a small JSON
catalogue of named profiles. The installer only copies files; every
behaviour change comes from readline itself, so the notes below track
the readline manual rather than any wrapper code.

## Why the arrow keys are rebound

The default `previous-history` walks the whole history buffer, which is
rarely what a user wants after typing a prefix. `history-search-backward`
matches only the lines that start with the buffer text. The binding is
registered for both the CSI and SS3 sequences because terminals disagree
about which one they emit for the same physical key.

## Completion settings

- `completion-ignore-case` makes the match case insensitive.
- `completion-map-case` treats `-` and `_` as equivalent during matching,
  which helps with flags and file names.
- `show-all-if-ambiguous` prints candidates on the first tab instead of
  ringing the bell and waiting for a second press.
- `colored-stats` and `colored-completion-prefix` reuse `LS_COLORS`.

## Conditional blocks

`$if Bash` guards the mode indicator strings, since other readline hosts
such as the Python REPL ignore them or warn. Everything outside the
conditional is safe for any program linked against readline.

## Testing approach

`tests/check_inputrc.sh` parses the rc file with `sed` and `grep`, checks
that no key sequence is bound twice, and compares every bound command
against a short allow list. The JSON catalogue is validated with the
`json` module from the Python standard library, so no extra tooling is
required on a fresh machine.
