## The page to open while the talk is prepared (docs/index.html): phases, sections, slides.
import std/strformat
import nimib
import offline, plan, blocks

template buildIndex*() =
  block:
    let talk = loadPlan()
    nbInit(thisFileRel = "index.nim")
    nb.useOfflineAssets
    nb.usePage("Preparing: " & talk.title)
    nbText: &"""
# {talk.title}

{talk.where}. {talk.day.short}, {talk.time}. [Slides](slides.html) · [Slides with notes](blog.html)
"""
    nbMeter talk
    nbText: "## Phases"
    nbPhases talk
    nbText: "## The talk, slide by slide"
    nbLegend
    nbSections talk
    nbSave

when isMainModule: buildIndex()
