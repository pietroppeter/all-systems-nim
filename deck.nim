## The deck (docs/slides.html) and the slides with their notes (docs/blog.html).
## A section is a vertical stack: left and right move between sections, down goes through one.
import std/json
import nimib
import my, blocks, offline
import slides/[surprise, spectrum, along, quest_d, quest_zig, close]
export surprise, spectrum, along, quest_d, quest_zig, close

template buildDeck*() =
  block:
    deckInit "deck.nim"
    nb.doc.context["title"] = %talk.title
    surpriseSection
    spectrumSection
    alongSection
    quest_dSection
    quest_zigSection
    closeSection
    checkDeck()
    nb.doc.filename = "slides.html"
    nbSave
    nbSaveAsBlogPost("blog.nim", talk.title & ": slides and notes", "slides.html", ""):
      nb.useOfflineAssets
      nb.usePage(talk.title & ": slides and notes")
      nbText: "# " & talk.title & "\n\nEvery slide, then what is said over it. [Back to the plan](index.html)"

when isMainModule: buildDeck()
