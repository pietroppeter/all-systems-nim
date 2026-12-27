## The plan of the talk, read from talk.json: phases, sections and slides, with their states.
## A slide goes from planned (a title) to drafted (by anyone, agents included) to yours: the
## speaker has said it aloud and kept it. Only the speaker makes a slide `yours`.
import std/[json, os, sets, strutils, times]

type
  SlideStatus* = enum
    slPlanned = "planned", slDrafted = "drafted", slYours = "yours", slCut = "cut"
  StepStatus* = enum
    stPlanned = "planned", stStarted = "started", stDone = "done"
  TalkSlide* = object
    id*, title*, gives*: string
    status*: SlideStatus
  Section* = object
    id*, title*: string
    minutes*: float
    slides*: seq[TalkSlide]
  Step* = object
    title*: string
    status*: StepStatus
  Phase* = object
    id*, title*, doneWhen*: string
    by*: string           ## yyyy-MM-dd
    steps*: seq[Step]        ## the boxes of the phase, or
    slides*: string          ## "drafted" or "yours": its boxes are the slides, full when they got there
  Plan* = object
    title*, where*, time*: string
    day*: string           ## yyyy-MM-dd
    slot*, questions*: float
    phases*: seq[Phase]
    sections*: seq[Section]

const root = currentSourcePath().parentDir

proc date(n: JsonNode): string =
  result = n.getStr
  discard parse(result, "yyyy-MM-dd", utc())   # stops on a date that is not one

proc loadPlan*(file = root / "talk.json"): Plan =
  ## Stops with an error when the plan contradicts itself.
  let j = parseFile(file)
  result = Plan(title: j["title"].getStr, where: j["where"].getStr, time: j["time"].getStr, day: j["day"].date,
                slot: j["slot"].getFloat, questions: j["questions"].getFloat)
  var ids: HashSet[string]
  for s in j["sections"]:
    var sec = Section(id: s["id"].getStr, title: s["title"].getStr, minutes: s["minutes"].getFloat)
    for x in s["slides"]:
      let id = x["id"].getStr
      doAssert not ids.containsOrIncl(id), "talk.json: two slides are called " & id
      sec.slides.add TalkSlide(id: id, title: x["title"].getStr, gives: x["gives"].getStr,
                               status: parseEnum[SlideStatus](x["status"].getStr))
    result.sections.add sec
  for p in j["phases"]:
    var ph = Phase(id: p["id"].getStr, title: p["title"].getStr, doneWhen: p["done_when"].getStr, by: p["by"].date,
                   slides: p{"slides"}.getStr)
    doAssert (ph.slides in ["drafted", "yours"]) != ("steps" in p), "talk.json: phase " & ph.id & " has either steps or slides"
    for s in p.getOrDefault("steps").getElems: ph.steps.add Step(title: s["title"].getStr, status: parseEnum[StepStatus](s["status"].getStr))
    if result.phases.len > 0:
      doAssert result.phases[^1].by <= ph.by, "talk.json: phase " & ph.id & " ends before the one it follows"
    result.phases.add ph

proc kept*(p: Plan): seq[TalkSlide] =
  ## the slides of the talk, in order, without the ones that were cut
  for sec in p.sections:
    for s in sec.slides:
      if s.status != slCut: result.add s

proc boxes*(plan: Plan, ph: Phase): seq[StepStatus] =
  ## one state for each box of a phase
  if ph.steps.len > 0:
    for s in ph.steps: result.add s.status
  else:
    let there = parseEnum[SlideStatus](ph.slides)
    for s in plan.kept:
      result.add(if s.status >= there: stDone elif s.status == slDrafted: stStarted else: stPlanned)

proc minutes*(plan: Plan): float =
  for sec in plan.sections: result += sec.minutes

func short*(date: string): string =
  ## `Sun 31 Jan`
  {.cast(noSideEffect).}: parse(date, "yyyy-MM-dd", utc()).format("ddd d MMM")
