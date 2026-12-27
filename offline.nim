## The nimib pages (the plan, the notes) without CDNs: `nb.useOfflineAssets` after `nbInit`
## loads nimib's default theme (water.css, highlight.js and its code theme)
## from docs/assets, so the pages also work offline.
## The slides do the same in my.nim (deckInit).
import std / [json, strutils]
import nimib
import nimib / themes

const
  cdnPrefixes = [
    # what nimib loads from a CDN, and where it is in docs/assets
    ("https://cdn.jsdelivr.net/npm/water.css@2/out/", "water.css/"),
    ("https://cdn.jsdelivr.net/gh/pietroppeter/nimib@main/assets/", "nimib/"),
    ("https://cdn.jsdelivr.net/gh/pietroppeter/nimib/assets/", "nimib/"),
  ]

func assetsDir*(nb: Nb): string =
  ## docs/assets, relative to the page being written
  {.cast(noSideEffect).}:
    nb.doc.relToRoot("assets")

func offlineHead(blk: JsonNode, nb: Nb): string =
  ## nimib's head, with every CDN link pointing to docs/assets
  let assets = nb.assetsDir
  result = headToHtml(blk, nb)
  for (cdn, local) in cdnPrefixes:
    result = result.replace(cdn, assets & "/" & local)
  doAssert "katex@" notin result, "offline.nim: KaTeX (useLatex) is not in docs/assets yet"

proc freshRenderer*(): NbRender =
  ## a copy of nimib's html renderer, for one page: a theme changes the renderer it is given,
  ## and nbInit gives every page the same one (nbToHtml), so when all.nim builds every page in one
  ## program, a deck's reveal.js theme would leak into the pages that come after it
  NbRender(funcs: nbToHtml.funcs, partials: nbToHtml.partials)

proc useOfflineAssets*(nb: var Nb) =
  nb.backend = freshRenderer()
  nb.backend.partials["head"] = offlineHead
