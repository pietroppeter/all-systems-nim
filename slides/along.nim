## Nim along the spectrum (7 minutes). The order of the slides is the one of talk.json.
import nimiSlides except speakerNote
import ../my

template alongSection*() =
  slide:
    talkSlide "one-language":
      discard
    talkSlide "demo-science":
      discard
    talkSlide "demo-cad":
      discard
    talkSlide "demo-game":
      discard
    talkSlide "demo-literate":
      discard
