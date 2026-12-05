#let variants = (
  "premise": (
    "en": "Premise",
    "es": "Premisa",
    "fr": "Prémisse",
    "de": "Prämisse",
    "pt": "Premissa",
    "it": "Premessa",
    "ru": "Посылка",
    "zh": "前提",
    "ja": "前提",
    "ko": "전제",
  ),
  "assumption": (
    "en": "Assumption",
    "es": "Suposición",
    "fr": "Supposition",
    "de": "Annahme",
    "pt": "Suposição",
    "it": "Assunzione",
    "ru": "Предположение",
    "zh": "假设",
    "ja": "仮定",
    "ko": "가정",
  ),
)

#let variant(key) = context {
  let map = variants.at(key, default: none)
  if map == none {
    return key
  }
  if text.lang != none and text.lang in map {
    return map.at(text.lang)
  }
  map.at("en")
}
