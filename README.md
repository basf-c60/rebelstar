# Rebelstar (1 player): a commented disassembly

Rebelstar is a turn-based tactical game by Julian Gollop, published by
Firebird in 1986 for the 48K ZX Spectrum. A squad of Raiders lands on Moonbase
Delta to destroy the ISAAC computer, defended by droids called the Operatives.
This is a complete, commented disassembly of the one-player version, made with
[SkoolKit](https://skoolkit.ca) 10.2.

The online website [disassembly is here](https://basf-c60.github.io/rebelstar/)

There is a zip of a tap file of a single player game based on the two player map where you are the operatives. [It can be downloaded from here](https://basf-c60.github.io/rebelstar/rebelops.zip).

## What is here

| Path | Contents |
| --- | --- |
| `index.html` | The disassembly as a web site: start here |
| `rebelstar.skool` | The SkoolKit source of the disassembly |
| `rebelstar*.ref` | The pages (overview, objects, units, terrain, combat, AI, random numbers, graphics, how to win, the 2 Players tape, two player differences, two player games, Gollop's own names, bugs, trivia) |
| `rebelstar.asm` | An assembler listing (hexadecimal) that rebuilds the original bytes |
| `rebelstar.ctl` | A SkoolKit control file for the same disassembly |
| `notes/` | The notes the skool file is built from (titles, descriptions and comments) |
| `tools/` | The build scripts, the simulator harness and the experiments |
| `work/obs/` | The output of every experiment quoted on the pages, and the caches (`work/*.json`, `work/costgrids.pkl`) the AI page needs |
| `sources/` | The same skool and ref files again, with the stylesheet (`rebelstar.css`, the reading theme of the Valhalla disassembly), the menu script (`rebelstar.js`) and the images, in the layout the build script expects |

The site has a card for each section on its front page. The objects page is
the most detailed: every object type with its picture, its record decoded,
where it is at the start of the game, and the rules for picking up, dropping,
changing, loading and using objects, each one tested in the simulator.

## Reading it

Every routine and data block has a title and a description, and every
instruction a comment. 5,249 of the 5,398 instruction comments were written by
hand; the other 149 (mostly saving and restoring registers, pointer steps and
calls whose meaning is plain from the routine's title) were written by
`tools/autocomment.py` from the names of the game's variables and record
fields. Each page says which of its rules were tested in the simulator and
which were only read from the code.

## The 2 Players tape and the AI

The disassembly covers the 1 Player tape. The 2 Players tape (a second tape in the same archive) is compared with it on the "2 Players tape" page: code matched by byte pattern (`tools/compare2p.py`), data differences, and tests run in the simulator (`tools/drive2.py`, `tools/strategies/two_*.py`). The AI page describes how the computer chooses targets and walks (no path search: a zone route table and a greedy walker), checked against a model (`tools/aimodel.py`, `tools/aireach.py`). The logs are in `work/obs/`.

## Whole games

The "How to win" page is based on complete games played by a script from the level menu to the end screen, with every order given through the game's own keyboard routines (`tools/commander.py`, `tools/plans.py`). To play them again, delete `work/games_dash.jsonl` and `work/games_full.jsonl` if they are there and run `python3 -I tools/drive.py fast_win` and `python3 -I tools/drive.py full_games`; together they take two to three hours on two processors.

The "Two player games" page does the same for the 2 Players tape, with a script for each side (`tools/commander2.py`, `tools/plans2.py`). To play those games again, delete `work/games_two.jsonl` if it is there and run `python3 -I tools/drive.py two_games` (about an hour and a quarter on two processors), then `two_replay`, `two_stray` and `two_owngoal`.

## Building it

You need Python 3, SkoolKit 10 (`pip install skoolkit`), Pillow
(`pip install pillow`), pyz80 (`pip install pyz80`, used as an independent
assembler) and the original tape images, which are not included. Put the
1 Player tape at `tape/rebelstar.tzx` and the 2 Players tape at
`tape/rebelstar2.tzx` (or pass their paths) and run, from the folder that holds
`notes/`, `sources/`, `tools/` and `work/`:

    sh tools/package.sh [TAPE [TAPE2]]

This loads the tape into a snapshot (`tap2sna.py`), generates the notes for the
text and data tables, builds `sources/rebelstar.skool`, draws the graphics by
running the game's own routines, generates the pages, and then runs
`skool2html.py`, `skool2asm.py`, `skool2ctl.py` and `skool2bin.py`. It checks
that the rebuilt binary is identical to the original 40,835 bytes, both with
`skool2bin.py` and by assembling the listing with pyz80, and zips the result.

The rebuilt binary (24700 to 65534) has the MD5 sum
`c12a560c4eea9de8ae70f6407a3eac92`.

The release checks (links, callers, wording, spelling) are run with
`python3 -I tools/checks.py`, and the experiments with
`python3 -I tools/drive.py NAME` (see `tools/strategies/`). The random number
counts come from `python3 -I tools/randomcount.py N`.

## Repository layout

    notes/           hand-written notes (01-13) and generated notes (50, 60)
    sources/         the skool and ref files, the stylesheet, the menu script and the images
    tools/           build: build.py, autocomment.py, symbols.py, linkify.py,
                     gen_text_notes.py, gen_data_notes.py, counts.py, render.py,
                     package.sh; pages: pages.py, aipage.py, twopage.py, twodiffpage.py,
                     strategypage.py, twogamespage.py, labelspage.py,
                     twosyms.py (the author's
                     labels), aiimages.py, twoimages.py; simulator:
                     sim.py, drive.py, drive2.py (2 Players), z80.py;
                     whole games: commander.py (gives the Raiders' orders
                     through the game's own keys), plans.py (how the Raiders
                     are played), winroute.py (routes to the computer),
                     commander2.py and plans2.py (both sides of the
                     2 Players game);
                     AI model: aimodel.py,
                     aireach.py, aistats.py, airoutes.py; 2 Players
                     comparison: two.py, twodata.py, twosyms.py, compare2p.py,
                     rooms2.py; random numbers: randomcount.py,
                     randompairs.py; checks: checks.py, asmcheck.py,
                     coverage.py, shots.py
    tools/strategies the experiments run in the simulator
    work/            snapshot, memory image and logs (made by the build)

## How it was made

The tape was loaded with `tap2sna.py`, and the game was played in SkoolKit's C
simulator by `tools/coverage.py`, pressing random keys in 160 games, to record
which instructions run. Code that never ran in those games was found by
following every branch statically from the code that did. The code was then
read routine by routine and the notes written. Rules were tested with the
experiments in `tools/strategies`, which set up a game state in the simulator
(moving units, giving them objects), press keys and log the result. Graphics
were drawn by calling the game's own drawing routines in the simulator.

sjasmplus could not be built in the environment used, so the independent
assembly check uses pyz80 instead.

## Copyright

Rebelstar is copyright 1986 Julian Gollop. This disassembly contains no copy
of the game's tape; the skool file and listings are derived from it and are
offered for study. The tools and notes are free to use.
