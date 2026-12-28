# coulisse: notes for agents

- Sources `src/*.src` (order in `build.sh`): common (errors), config, img (decode, 4x3 colours), shot, time, put, scan (lexer and
  definitions), show (src command), guide (guide, help-json), main.
- `./build.sh`, then `tests/check.sh`. Exit codes are listed in `src/guide.src`.
- `scan.src` must keep printed lines verbatim pieces of the file (only breaks and indent added).
- machin has no character literals: byte values are numbers (34 is a double quote).
- Never put a game's name, paths or places here: they belong in that repo's `.coulisse.json`.
- The test PC is shared: every change that touches it goes through the lock and never stops a program it did not start.
