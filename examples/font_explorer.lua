#!/usr/bin/env lua

local fl = require( "fltk4lua" )

-- Initialize system settings
fl.args( arg )
fl.get_system_colors()
local font_count = fl.set_fonts()

-- Pre-cache font names for fast searching
local font_list = {}
for i = 0, font_count - 1 do
  local name = fl.get_font_name( i )
  table.insert(font_list, { index = i, name = name or "<unnamed>" })
end

local window = fl.Window( 830, 430, "FLTK Font Explorer" )
window:begin()

  -- Left Container: Search + Browser + Size
  local left_group = fl.Group( 0, 0, 250, 430 )
  left_group:begin()

    -- 1. Search Box
    local search = fl.Input{
      10, 10, 230, 30, when=fl.WHEN_CHANGED,
      label="Search:", tooltip="Type to filter fonts..."
    }
    local search_labelw = search:measure_label()
    search:resize(10 + search_labelw, 10, 245 - search_labelw - 10, 30)

    -- 2. Font Size Slider
    local size_slider = fl.Value_Slider( 10 + search_labelw, 45, 235 - search_labelw, 20, "Size:" )
    size_slider.type = "FL_HORIZONTAL"
    size_slider.align = fl.ALIGN_LEFT
    size_slider:bounds( 8, 72 )
    size_slider.step = 1
    size_slider.value = 24

    -- 3. Font Browser
    local browser = fl.Browser{ 10, 70, 235, 350, type="FL_HOLD_BROWSER" }

  left_group:end_group()
  -- Ensure browser takes up extra vertical space in the left group
  left_group.resizable = browser

  -- 4. Multiline Input (Resizable Area)
  local display = fl.Input( 250, 10, 570, 410 )
  display.type = "FL_MULTILINE_INPUT_WRAP"
  display.textsize = size_slider.value
  display.value = ([[
    English: The quick brown fox jumps over the lazy dog.
    日本語 (Japanese): ひらがな カタカナ 漢字
    中文 (Chinese): 汉字 漢字
    한국어 (Korean): 한글
    Русский (Russian): Кириллица
    Ελληνικά (Greek): Ελληνικά
    हिन्दी (Hindi): हिन्दी
  ]]):gsub('\n *', '\n'):gsub('^ *', '')

window:end_group()

-- Resizing Logic:
-- The display area grows both horizontally and vertically.
window.resizable = display

local filtered_indices = {}

-- Update the browser content based on search filter
local function update_browser()
  browser:clear()
  filtered_indices = {}
  local filter = search.value:lower()

  for _, item in ipairs(font_list) do
    if filter == "" or item.name:lower():find(filter, 1, true) then
      browser:add(string.format("%d: %s", item.index, item.name))
      table.insert(filtered_indices, item.index)
    end
  end

  -- If there are results, select the first one
  if #filtered_indices > 0 then
    browser.value = 1
    browser:callback()
  end
end

function search:callback() update_browser() end

function size_slider:callback()
  display.textsize = self.value
  display:redraw()
end

-- Update display font when selection changes
function browser:callback()
  local val = self.value
  if val > 0 then
    local font_index = filtered_indices[val]
    display.textfont = font_index
    display:redraw()
    local name = fl.get_font_name( font_index ) or "Unknown"
    window.label = string.format("Font %d: %s", font_index, name)
  end
end

-- Initial population
update_browser()

window:show( arg )
fl.run()
