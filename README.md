# all-systems-nim

"Nim: an atypical systems language", a talk at FOSDEM 2027, in the Open Source Systems Languages devroom:
Sunday 31 January 2027, 14:20 to 14:45, room AY2.108
([schedule](https://fosdem.org/2027/schedule/event/fosdem-2027-12151-nim-an-atypical-systems-language/)).

The talk is prepared here with a first pilot of Isoletta, a way of preparing talks with agents:

- `talk.json` is the plan: the phases up to the day and after it, the sections with their minutes, and every slide with its state.
- `docs/index.html` shows the plan, one box per slide: planned, drafted, or yours (the speaker said it aloud and kept it).
- `docs/slides.html` is the deck. A planned slide shows a placeholder, so the whole talk can be said from the first week.
- `docs/blog.html` has every slide with what is said over it.

## Build

With Nim 2.2 and atlas (`scripts/install-nim.sh` installs both on a Linux machine, as root):

```
atlas rep atlas.lock    # the dependencies, at their pinned commits
nim r build.nim         # the pages into docs/, then the checks
```

The pages are built by the `pages` workflow and are not committed. Everything they load is in `docs/assets`, so they work offline.
