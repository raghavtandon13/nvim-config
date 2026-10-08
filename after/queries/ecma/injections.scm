; extends

; const FRAG = /* glsl */ `...`  (works for any parser name: /* sql */, /* html */, ...)
((comment) @injection.language
  .
  (template_string) @injection.content
  (#lua-match? @injection.language "^/%*%s*%w+%s*%*/$")
  (#gsub! @injection.language "^/%*%s*(%w+)%s*%*/$" "%1")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.include-children))
