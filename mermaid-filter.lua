local system = require "pandoc.system"
local path = require "pandoc.path"

local function has_class(classes, target)
  for _, c in ipairs(classes) do
    if c == target then
      return true
    end
  end
  return false
end

local function file_exists(name)
  local f = io.open(name, "rb")
  if f then
    f:close()
    return true
  end
  return false
end

local function write_file(name, content)
  local f = assert(io.open(name, "wb"))
  f:write(content)
  f:close()
end

local function extract_mermaid_meta(text)
  local meta = {}
  local in_header = true

  for line in text:gmatch("([^\n]*)\n?") do
    if line == "" then
      if in_header then
        in_header = false
      end
    elseif in_header then
      local key, value = line:match("^%%%%%s*([%w_-]+)%s*:%s*(.-)%s*$")
      if key and value and value ~= "" then
        meta[key:lower()] = value
      else
        in_header = false
      end
    else
      break
    end
  end

  return meta
end

local function make_figure(image_path, title_text, identifier)
  local caption = pandoc.Caption({ pandoc.Plain({ pandoc.Str(title_text) }) })
  local image = pandoc.Image("", image_path)
  local content = { pandoc.Plain({ image }) }
  return pandoc.Figure(content, caption, pandoc.Attr(identifier))
end

function CodeBlock(cb)
  if not has_class(cb.classes, "mermaid") then
    return nil
  end

  local cache_dir = "pandoc-mermaid"
  system.make_directory(cache_dir, true)

  local meta = extract_mermaid_meta(cb.text)
  local title_text = cb.attributes["title"] or meta.title or cb.attributes["alt"] or "mermaid diagram"
  local hash = pandoc.sha1(cb.text)
  local base = "mermaid-" .. hash
  local mmd_file = path.join({cache_dir, base .. ".mmd"})
  local png_file = path.join({cache_dir, base .. ".png"})

  if not file_exists(png_file) then
    write_file(mmd_file, cb.text)

    local ok, err = pcall(function()
      pandoc.pipe("mmdc", {
        "-i", mmd_file,
        "-o", png_file,
        "-b", "transparent"
      }, "")
    end)

    if not ok then
      error("Mermaid render failed. Ensure 'mmdc' is installed and usable.\\nError: " .. tostring(err))
    end
  end

  return make_figure(png_file, title_text, cb.identifier)
end
