## The blocks of the pages: a page says what it shows, the HTML and the CSS are here.
import std/[json, strformat, strutils, xmltree]
import nimib
import plan

const pageCss* = """
:root { --paper: #f7f7f4; --card: #ffffff; --ink: #0e1f53; --soft: #4a5578; --line: #d8dce6; --mine: #ee961a; --step: #02798d; }
html { background: var(--paper); }
body { max-width: 44rem; margin: 0 auto; padding: 1.2rem 1rem 3rem; background: var(--paper); color: var(--ink);
  font: 1rem/1.5 system-ui, sans-serif; }
h1 { font-size: 1.75rem; line-height: 1.15; margin: 1rem 0 .3rem; }
h2 { font-size: 1.25rem; margin: 2.2rem 0 .3rem; }
a { color: var(--step); }
.lede { color: var(--soft); margin: 0 0 .8rem; }
.meter { font-weight: 650; margin: .8rem 0; }
.legend, .plan, .boxes, .slides { list-style: none; margin: 0; padding: 0; }
.legend { display: flex; flex-wrap: wrap; gap: .3rem 1.1rem; font-size: .88rem; color: var(--soft); }
.legend li { display: flex; align-items: center; gap: .4rem; }
.plan { display: grid; gap: .6rem; margin-top: .8rem; }
.plan > li { background: var(--card); border: 1px solid var(--line); border-radius: 6px; }
.plan > li.now { border: 2px solid var(--ink); }
.plan summary { display: block; cursor: pointer; padding: .7rem .9rem .8rem; list-style: none; }
.plan summary::-webkit-details-marker { display: none; }
.plan summary:focus-visible { outline: 2px solid var(--mine); outline-offset: 2px; }
.head { display: flex; justify-content: space-between; align-items: baseline; gap: 1rem; }
.name { font-weight: 700; }
.name::after { content: "\25B8"; margin-left: .4em; color: var(--step); display: inline-block; }
details[open] > summary .name::after { transform: rotate(90deg); }
.by, .count { flex: none; font-size: .85rem; color: var(--soft); font-variant-numeric: tabular-nums; }
.gives { display: block; font-size: .92rem; color: var(--soft); }
.row { display: flex; justify-content: space-between; align-items: center; gap: 1rem; margin-top: .5rem; }
.boxes { display: flex; flex-wrap: wrap; gap: 4px; }
i.box { --c: var(--step); box-sizing: border-box; flex: none; display: inline-block; width: .95rem; height: .95rem; border: 1.5px solid var(--c); border-radius: 2px; }
i.box.slide { --c: var(--mine); }
i.box.half { background: linear-gradient(to top, var(--c) 50%, transparent 50%); }
i.box.full { background: var(--c); }
.slides { border-top: 1px dashed var(--line); padding: .3rem 0 .5rem; }
.slides li { display: flex; gap: .7rem; padding: .4rem .9rem; }
.slides i.box { margin-top: .25rem; }
.slides b { display: block; font-weight: 600; }
.slides .cut b { text-decoration: line-through; color: var(--soft); }
.slides span span { font-size: .9rem; color: var(--soft); }
.blog-slide .slide-view { box-sizing: border-box; }
footer { margin-top: 3rem; font-size: .85rem; }
"""

func esc(s: string): string = xmltree.escape(s)

func box(st: StepStatus, slide = false): string =
  const look = [stPlanned: "", stStarted: " half", stDone: " full"]
  &"""<i class="box{(if slide: " slide" else: "")}{look[st]}"></i>"""

func box(st: SlideStatus): string =
  case st
  of slYours: box(stDone, true)
  of slDrafted: box(stStarted, true)
  else: box(stPlanned, true)

func num(m: float): string = (if m == m.int.float: $m.int else: $m)

newNbBlock(NbPhases):
  plan: Plan
  toHtml:
    var items = ""
    var current = true   # the first phase that is not done is the one under way
    for ph in blk.plan.phases:
      let onSlides = ph.steps.len == 0
      var boxes: seq[StepStatus]
      {.cast(noSideEffect).}: boxes = blk.plan.boxes(ph)
      var tiles, rows = ""
      var done = 0
      for b in boxes:
        if b == stDone: inc done
        tiles.add box(b, onSlides)
      for s in ph.steps: rows.add &"<li>{box(s.status)}<span><b>{esc(s.title)}</b></span></li>"
      if onSlides: rows = "<li><span>Its boxes are the slides below.</span></li>"
      let finished = done == boxes.len
      let cls = if current and not finished: " class=\"now\"" else: ""
      if not finished: current = false
      let unit = if onSlides: "slides" else: "steps"
      items.add &"""<li{cls}><details><summary><span class="head"><span class="name">{esc(ph.title)}</span><span class="by">by {ph.by.short}</span></span>""" &
        &"""<span class="gives">{esc(ph.doneWhen)}</span><span class="row"><span class="boxes" aria-hidden="true">{tiles}</span><span class="count">{done} of {boxes.len} {unit}</span></span></summary>""" &
        &"""<ul class="slides">{rows}</ul></details></li>""" & "\n"
    &"""<ol class="plan" aria-label="The phases, in order">{items}</ol>"""

newNbBlock(NbSections):
  plan: Plan
  toHtml:
    var items = ""
    for sec in blk.plan.sections:
      var tiles, rows = ""
      var yours, kept = 0
      for s in sec.slides:
        if s.status != slCut:
          inc kept
          tiles.add box(s.status)
        if s.status == slYours: inc yours
        let mark = if s.status == slCut: " class=\"cut\"" else: ""
        rows.add &"""<li{mark}>{box(s.status)}<span><b>{esc(s.title)}</b><span>{esc(s.gives)} ({s.status})</span></span></li>"""
      items.add &"""<li><details><summary><span class="head"><span class="name">{esc(sec.title)}</span><span class="by">{sec.minutes.num} min</span></span>""" &
        &"""<span class="row"><span class="boxes" aria-hidden="true">{tiles}</span><span class="count">{yours} of {kept} yours</span></span></summary>""" &
        &"""<ul class="slides">{rows}</ul></details></li>""" & "\n"
    &"""<ol class="plan" aria-label="The sections of the talk, in order">{items}</ol>"""

newNbBlock(NbMeter):
  plan: Plan
  toHtml:
    var kept: seq[TalkSlide]
    var total: float
    {.cast(noSideEffect).}:
      kept = blk.plan.kept
      total = blk.plan.minutes
    var yours = 0
    for s in kept:
      if s.status == slYours: inc yours
    let spare = blk.plan.slot - blk.plan.questions - total
    let fits = if spare >= 0: &"{spare.num} to spare" else: &"{(-spare).num} too many"
    &"""<p class="meter">{yours} of {kept.len} slides are yours. {total.num} minutes planned and {blk.plan.questions.num} for questions, in a slot of {blk.plan.slot.num}: {fits}.</p>"""

newNbBlock(NbLegend):
  toHtml:
    &"""<ul class="legend"><li>{box(slPlanned)}planned</li><li>{box(slDrafted)}drafted</li><li>{box(slYours)}yours: said aloud and kept</li></ul>"""

template nbPhases*(p: Plan) = nb.add newNbPhases(plan = p)
template nbSections*(p: Plan) = nb.add newNbSections(plan = p)
template nbMeter*(p: Plan) = nb.add newNbMeter(plan = p)
template nbLegend*() = nb.add newNbLegend()

proc usePage*(nb: var Nb, title: string) =
  ## The look of a page that is not the deck. Nothing is loaded from the network.
  nb.doc.context["title"] = %title
  nb.doc.context["stylesheet"] = %("<style>\n" & pageCss & "</style>")
