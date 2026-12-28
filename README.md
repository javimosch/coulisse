<p align="center"><img src="docs/icon.svg" width="112" alt="coulisse icon"></p>

# coulisse

<https://javimosch.github.io/coulisse/>

A small command line tool (Machin) for agents working on rendered scenes whose code has very long lines: read one
function instead of a 3,000-character line, draw named views with one command, time a recorded walk, install a build
on a Windows test PC.

## Try it (no test PC, no GPU)

Needs `machin`, `git` and ImageMagick.

    git clone https://github.com/javimosch/coulisse && cd coulisse
    ./build.sh && install -m755 coulisse ~/.local/bin/
    cp -r examples/hello /tmp/hello && cd /tmp/hello && git init -q
    coulisse src scene.glsl --func sky     # one function, in short lines with line numbers
    coulisse shot yard --build             # two views: ms, mean colour, one contact sheet
    coulisse time yard                     # the dearest views along a walk

The example paints its pictures with ImageMagick. In a real project `draw.sh` runs your program and fetches the PNGs.

## Use it on your project

Write `.coulisse.json` and up to three scripts (build, draw, time); start from `examples/hello`.
`coulisse guide --text` states what each script gets and must print, the config keys and the exit codes.

- `src` needs nothing else: GLSL, C and Machin files.
- `shot` and `time` need your scripts; where they run is up to them.
- `put` installs a new folder without taking your PC lock; only replacing one, or starting it, takes a turn.
- `shot --shared` draws beside other jobs and prints no times.
- `put`, and removing stale pictures on the PC, need `ssh`/`scp`, `tar` on both ends and a Windows test PC.

## Tests

    tests/check.sh            # no test PC needed

Early: used on one real project. Measured on one task, one run with and one without: about 12% fewer tokens and
9% fewer tool calls, waiting for the test PC not counted. A small gain, and one run proves little. No telemetry.

## Licence

MIT, see [LICENSE](LICENSE).

A tool from [Machin Technologies](https://machin-technologies.intrane.fr/).
