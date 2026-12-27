## The deck: its look, and `talkSlide`, which ties every slide to the plan (talk.json).
import std/[json, strformat, strutils]
import nimib
import nimiSlides except speakerNote # blogpost.nim has its own
import offline, plan, blogpost
export blogpost, plan

const deckCss = """
:root { --r-background-color: #f7f7f4; --r-main-color: #0e1f53; --r-heading-color: #0e1f53; --r-link-color: #02798d;
  --r-main-font-size: 38px; --r-heading-text-transform: none; }
.reveal .slides { text-align: left; }
.reveal h1, .reveal h2 { text-transform: none; font-weight: 650; }
.reveal ul, .reveal ol { display: block; margin-left: 1em; }
.reveal pre { width: 100%; box-shadow: none; border: 1px solid #d8dce6; font-size: .55em; }
.reveal .draft-mark { font-size: .55em; color: #9a5a00; }
.reveal .draft-gives { font-size: .8em; color: #4a5578; }
"""

let talk* = loadPlan()
var shown*: seq[string]  ## the slides of the deck, in order

func revealCss(blk: JsonNode, nb: Nb): string =
  let r = nb.assetsDir & "/reveal.js"
  &"""<link rel="stylesheet" href="{r}/dist/reveal.css"><link rel="stylesheet" href="{r}/dist/theme/white.css"><link rel="stylesheet" href="{nb.assetsDir}/highlight/atom-one-light.css">"""

func revealJs(blk: JsonNode, nb: Nb): string =
  let r = nb.assetsDir & "/reveal.js"
  &"""<script src="{r}/dist/reveal.js"></script><script src="{r}/plugin/highlight/highlight.js"></script><script src="{r}/plugin/notes/notes.js"></script>"""

template deckInit*(file: string) =
  nbInit(thisFileRel = file, theme = revealTheme, renderer = freshRenderer())
  nb.backend.partials["revealCSS"] = revealCss
  nb.backend.partials["revealJS"] = revealJs
  setSlidesTheme(White)
  nb.addStyle deckCss

proc find(id: string): TalkSlide =
  for sec in talk.sections:
    for s in sec.slides:
      if s.id == id: return s
  doAssert false, "talk.json has no slide called " & id

newNbBlock(NbPlaceholder):
  gives: string
  toHtml:
    &"""<p class="draft-gives">{blk.gives}</p><p class="draft-mark">placeholder</p>"""

template talkSlide*(sid: string, body: untyped) =
  ## A slide of the plan. While it is `planned` the deck shows a placeholder, its title and what it
  ## should give, and `body` holds its notes; a slide that was `cut` is left out.
  block:
    let s = find(sid)
    if s.status != slCut:
      shown.add sid
      slide:
        if s.status == slPlanned:
          nbText: "## " & s.title
          nb.add newNbPlaceholder(gives = s.gives)
        body

proc checkDeck*() =
  ## the deck has the slides of the plan, in its order
  var planned: seq[string]
  for s in talk.kept: planned.add s.id
  doAssert shown == planned, "the deck and talk.json differ.\n  deck:      " & shown.join(", ") & "\n  talk.json: " & planned.join(", ")
