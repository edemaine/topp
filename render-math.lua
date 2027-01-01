-- TOPP.py connects these streams to a single katex --jsonl process.
local used = false

local function render(m)
  local options = {displayMode = m.mathtype == "DisplayMath", strict = "ignore"}
  if not used then
    -- Reset once per page. Omit macros later so \gdef survives within it.
    options.macros = {}
    used = true
  end
  io.stdout:write(pandoc.json.encode({tex = m.text, options = options}), "\n")
  io.stdout:flush()
  local line = assert(io.stdin:read("*l"), "KaTeX renderer stopped")
  local reply = pandoc.json.decode(line)
  if reply.error then error(reply.error.message, 0) end
  return pandoc.RawInline("html", assert(reply.output, "Missing KaTeX output"))
end

-- Preserve plain TeX in image alt text instead of stripping raw HTML.
local function describe_image(image)
  return pandoc.walk_inline(image, {Math = function(m) return pandoc.Str(m.text) end})
end

return {
  { Image = describe_image },
  { Math = render, Pandoc = function(doc)
      if used then doc.meta.katex = true end
      return doc
    end },
}
