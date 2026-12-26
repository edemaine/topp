-- TOPP.py connects these streams to one Node process for the whole build.
-- Escape percent and line breaks so each request and response stays on one
-- line, even for multi-line equations.
local used = false

local function render(m)
  if not used then
    io.stdout:write("reset\n")
    used = true
  end
  -- Node readline also splits on Unicode line and paragraph separators.
  local tex = m.text:gsub("%%", "%%25"):gsub("\n", "%%0A"):gsub("\r", "%%0D")
                    :gsub("\u{2028}", "%%E2%%80%%A8"):gsub("\u{2029}", "%%E2%%80%%A9")
  io.stdout:write(m.mathtype, " ", tex, "\n")
  io.stdout:flush()
  local line = assert(io.stdin:read("*l"), "KaTeX renderer stopped")
  local html = line:gsub("%%0A", "\n"):gsub("%%0D", "\r"):gsub("%%25", "%%")
  return pandoc.RawInline("html", html)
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
