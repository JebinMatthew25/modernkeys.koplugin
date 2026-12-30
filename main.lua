--[[--
Modern Keys: a phone-style English keyboard for KOReader.

Four rows, no number row, as on phone keyboards; each letter shows a small hint and gives it
on a swipe up (or pick it after a long press):

    q w e r t y u i o p      1 2 3 4 5 6 7 8 9 0
     a s d f g h j k l       @ # ₹ _ & - + ( )
    ⇧ z x c v b n m ⌫        * " ' : ; ! ?
    ?123  ,  🌐  space  .  ⏎

?123 opens the symbol page (digits, then the same symbols as the hints); Shift on it
opens the second page (=\<): ~ ` | • √ π ÷ × ¶ ∆ / £ € $ ¢ ^ ° = { } / % \ < > [ ] ©.
"/" and "_" are also on a swipe up from "-" on the symbol page.
Long press still offers the accented letters (á, à, ä …), as in KOReader.

KOReader's English layout (frontend/ui/data/keyboardlayouts/en_keyboard.lua) is
changed when the plugin loads, before any keyboard opens; keyboards built on it, such
as Ligature, use it too. A plugin rather than a user patch, because the F-Droid build
of KOReader for Android does not run user patches. To undo: disable the plugin.
--]]--

local WidgetContainer = require("ui/widget/container/widgetcontainer")
local logger = require("logger")

local HINTS = {
    { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" },
    { "@", "#", "₹", "_", "&", "-", "+", "(", ")" },
    { "*", '"', "'", ":", ";", "!", "?" },
}
local SECOND = { -- Shift on the symbol page (=\<)
    { "~", "`", "|", "•", "√", "π", "÷", "×", "¶", "∆" },
    { "£", "€", "$", "¢", "^", "°", "=", "{", "}" },
    { "%", "\\", "<", ">", "[", "]", "©" },
}

-- a copy of a key table with `hint` as its swipe-up character and corner label
local function with_hint(key, hint)
    local k = {}
    if type(key) == "table" then
        for a, b in pairs(key) do k[a] = b end
    else
        k[1] = key
    end
    k.north, k.alt_label = hint, hint
    return k
end

local function apply()
    local ok, en = pcall(require, "ui/data/keyboardlayouts/en_keyboard")
    if not ok or type(en) ~= "table" or not en.keys or en._modernkeys then return end
    local old = en.keys
    -- the pieces of KOReader's layout we keep: letters with their accents, digits
    -- with theirs, the comma, period, space and Enter keys
    local letters = {
        { old[2], 1, 10 },  -- q … p
        { old[3], 1, 9 },   -- a … l
        { old[4], 2, 8 },   -- z … m
    }
    local digits = {}
    for i = 1, 10 do digits[i] = old[1][i][2] end
    local comma, period = old[3][10], old[5][3]
    local space, enter = old[5][4], old[5][7]

    local rows = {}
    for r, spec in ipairs(letters) do
        local src, from, to = spec[1], spec[2], spec[3]
        local row = {}
        for i = from, to do
            local n = i - from + 1
            local k = src[i]
            local hint = HINTS[r][n]
            local sym = r == 1 and digits[n] or HINTS[r][n]
            if sym == "-" then sym = { "-", north = "/", alt_label = "/", northeast = "_", east = "–", west = "—" } end
            row[#row + 1] = { with_hint(k[1], hint), with_hint(k[2], hint), SECOND[r][n], sym }
        end
        rows[r] = row
    end
    -- KOReader's own Shift and Backspace keys (their labels are icon characters)
    table.insert(rows[3], 1, old[4][1])
    table.insert(rows[3], old[4][#old[4]])
    space.width = 4.0
    rows[4] = {
        { label = "?123", width = 1.5, bold = true },        -- symbol page
        comma,
        { label = "🌐" },
        space,
        period,
        enter,
    }
    en.keys = rows
    en.symbolmode_keys = en.symbolmode_keys or {}
    en.symbolmode_keys["?123"] = true
    en._modernkeys = true
    logger.info("modernkeys: phone-style English layout")
end

apply() -- when the plugin is loaded, before any keyboard opens

return WidgetContainer:extend{ name = "modernkeys", is_doc_only = false }
