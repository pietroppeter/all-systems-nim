# Working on this talk

Read `talk.json` first: it says which phase the talk is in, and which slides exist.

## The states of a slide

- `planned`: a title and what it should give. The deck shows a placeholder.
- `drafted`: it has its content. Anyone can draft, agents included.
- `yours`: Pietro said it aloud and kept it. Only Pietro decides this: set it when Pietro says so, never because a draft looks finished.
- `cut`: out of the talk, kept in the plan.

Changing a slide that was `yours` puts it back to `drafted`, unless Pietro asked for that exact change.

## Making a change

- One idea on a slide. A new slide needs minutes: `minutes` of the sections and `questions` must fit `slot`, so say what gives way.
- The slides are in `slides/`, one file per section, each in a `talkSlide "id":` with the ids and the order of `talk.json`. The build fails when the two differ.
- To draft a slide, replace `discard` with its content, starting with `nbText: "## Title"`, and set `drafted` in `talk.json`.
- What is said goes in `speakerNote`, in Pietro's own words from a recording when there is one. `blogNote` is for the notes page only.
- Code on a slide runs when the deck is built (`nbCode`), so what it shows is true.
- Pages use blocks (`blocks.nim`), not raw HTML. Colours and sizes are in `blocks.nim` and `my.nim`.
- Nothing is loaded from the network. New libraries go in `docs/assets`.
- This repository is public: no private notes, no links to private documents.

## Before a pull request

`nim r build.nim` passes, and you looked at the slides you changed at 1280 by 720 and at the plan at 390 wide.

## Not here yet

- Sending a comment from a page to an agent ([sportello](https://github.com/pietroppeter/sportello)). It would start on `blog.html`, where every note already carries the file and line it comes from.
- Isoletta's own repository, after the talk, with the parts that helped.
