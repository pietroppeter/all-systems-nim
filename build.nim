## Builds the pages into docs/ and checks them (needs the dependencies: `atlas rep atlas.lock`):
##
##   nim r build.nim          every page, then the checks
##   nim r build.nim check    only the checks
import std/[os, osproc, strutils, re, sets]

proc loadsNothing(): seq[string] =
  ## What a page, or a stylesheet it links, loads from another site: everything is in docs/assets/,
  ## so that the talk works offline. Links to other sites are fine.
  let
    remote = r"(?:https?:)?//[^""' >)]+"
    tagRe = re("<(?:script|link|img|iframe|source|video|audio)[^>]*?(?:src|href)=[\"']?(" & remote & ")")
    cssRe = re("(?:url\\(|@import)[\"' ]*(" & remote & ")")
    linkRe = re("<link[^>]*href=[\"']([^\"']+\\.css)")
  var sheets: HashSet[string]
  for page in walkFiles("docs/*.html"):
    let html = readFile(page)
    for m in html.findAll(tagRe) & html.findAll(cssRe): result.add page & " loads " & m
    var start = 0
    var caps: array[1, string]
    while (let at = html.find(linkRe, caps, start); at >= 0):
      start = at + 1
      if not caps[0].contains("//"): sheets.incl normalizedPath(page.parentDir / caps[0])
  for css in sheets:
    if fileExists(css):
      for m in readFile(css).findAll(cssRe): result.add css & " loads " & m

proc brokenLinks(): seq[string] =
  ## Links to a page or a file of the site that is not there.
  let linkRe = re("<(?:a|link|script|img|iframe|source)[^>]*?(?:href|src)=\"([^\"#?]*)")
  for page in walkFiles("docs/*.html"):
    let html = readFile(page)
    var start = 0
    var caps: array[1, string]
    while (let at = html.find(linkRe, caps, start); at >= 0):
      start = at + 1
      let url = caps[0]
      if url.len == 0 or url.contains(':') or url.startsWith("//"): continue
      let target = page.parentDir / url
      if not fileExists(target) and not dirExists(target): result.add page & " links to " & url

proc missingPages(): seq[string] =
  for page in ["index", "slides", "blog"]:
    if not fileExists("docs" / page & ".html"): result.add "docs/" & page & ".html was not built"

when isMainModule:
  setCurrentDir(currentSourcePath().parentDir)
  let args = commandLineParams()
  if args notin [newSeq[string](), @["check"]]: quit "build: only `check` can follow, not " & args.join(" "), 2
  if args.len == 0:
    if execCmd("nim r --hints:off all.nim") != 0: quit "build: a page failed", 1
  let problems = missingPages() & loadsNothing() & brokenLinks()
  for p in problems: echo "build: ", p
  if problems.len > 0: quit 1
  echo "build: pages built, nothing loaded from the network, every link between pages resolves"
