"""Rysuje okno bez gry: dane gracza z tests/test.lua, ramki z atrapy ponizej. Zapisuje docs/podglad.png.

    pip install lupa pillow numpy
    python tools/preview.py
"""
import locale
import os
from pathlib import Path
import sys

import lupa.lua51 as lupa

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
from draw import join, strip  # noqa: E402

FRAMES = r"""
local M, noop = {}, function() end
for n in ("RegisterForDrag SetMovable EnableMouse EnableMouseWheel SetClampedToScreen SetHighlightTexture SetShadowColor SetShadowOffset SetJustifyV SetAutoFocus SetMaxLetters SetTextInsets RegisterEvent ClearFocus Enable Disable"):gmatch("%S+") do M[n] = noop end
local function new(kind, parent, layer)
    local o = setmetatable({ kind = kind, parent = parent, layer = layer, pts = {}, scripts = {}, shown = true, kids = {}, w = 0, h = 0 }, { __index = M })
    if parent then table.insert(parent.kids, o) end
    return o
end
function M:CreateTexture(_, l) return new("Texture", self, l) end
function M:CreateFontString(_, l) return new("FontString", self, l) end
function M:SetScript(n, f) self.scripts[n] = f end
function M:fire(e, ...) if self.scripts[e] then self.scripts[e](self, ...) end end
function M:Show() self.shown = true end
function M:Hide() self.shown = false end
function M:IsShown() return self.shown end
function M:SetPoint(p, a, b, c, d)
    local rel, rp, x, y = self.parent, p, 0, 0
    if type(a) == "number" then x, y = a, b elseif a then rel, rp, x, y = a, b, c or 0, d or 0 end
    table.insert(self.pts, { p, rel, rp, x, y })
end
function M:SetAllPoints() self.pts = { { "TOPLEFT", self.parent, "TOPLEFT", 0, 0 }, { "BOTTOMRIGHT", self.parent, "BOTTOMRIGHT", 0, 0 } } end
function M:ClearAllPoints() self.pts = {} end
function M:SetWidth(v) self.w = v end
function M:SetHeight(v) self.h = v end
function M:GetWidth() return self.w end
function M:GetHeight() return self.h end
function M:GetFrameLevel() return 1 end
function M:SetFrameLevel() end
function M:SetScale(s) self.scale = s end
function M:SetFrameStrata(s) self.strata = s end
function M:SetBackdrop(b) self.bd = b end
function M:SetBackdropColor(...) self.bdc = { ... } end
function M:SetBackdropBorderColor(...) self.bdb = { ... } end
function M:SetTexture(a, b, c, d) if type(a) == "number" then self.rgba, self.tex = { a, b, c, d or 1 }, nil else self.tex, self.rgba = a, nil end end
function M:SetTexCoord(...) self.tc = { ... } end
function M:SetVertexColor(...) self.vc = { ... } if select("#", ...) > 3 then self.alpha = select(4, ...) end end
function M:SetFont(_, s) self.font = s end
function M:SetText(t) self.text = tostring(t) if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self) end end
function M:GetText() return self.text or "" end
function M:SetTextColor(...) self.tcol = { ... } end
function M:SetJustifyH(j) self.j = j end
function M:GetStringWidth() return #(self.text or "") * (self.font or 12) * 0.42 end
function M:SetNormalTexture(t) self.box = self:CreateTexture(nil, "ARTWORK") self.box:SetAllPoints() self.box:SetTexture(t) end
function M:SetCheckedTexture(t) self.tick = self:CreateTexture(nil, "OVERLAY") self.tick:SetAllPoints() self.tick:SetTexture(t) self.tick.shown = false end
function M:SetChecked(v) self.tick.shown = v and true or false end
UIParent = new("Frame") UIParent.w, UIParent.h = 1365, 768
Minimap = CreateFrame and nil
function CreateFrame(kind, _, parent) return new(kind, parent) end
"""

if __name__ == "__main__":
    os.chdir(ROOT)
    locale.setlocale(locale.LC_ALL, "C")
    lua = lupa.LuaRuntime(unpack_returned_tuples=True)
    head = (ROOT / "tests" / "test.lua").read_text(encoding="latin-1").split("local driver")[0]
    lua.execute(head + FRAMES + 'local ns = {} for _, f in ipairs(files) do assert(loadfile(f))("BystanderQuest", ns) end'
        # postac z czescia zadan i czarow, zeby kazdy stan byl na obrazku
        ' ClassQuestsPLChar = {} class, race, level = "WARRIOR", "Human", 80 known = { [71] = true, [355] = true, [7386] = true, [196] = true }'
        ' for i = 1638, 1705 do history[i] = true end local C = BystanderQuest C.result = C.audit(history) C.rebuild = noop'
        ' function C.refresh() end C.show(1)')
    page = "BystanderQuest.select(%d) if %d == 2 then for i = 1, 2 do local v = BystanderQuest.result.chains[i] BystanderQuest.open[v.key] = true end BystanderQuest.render() end"
    shots = []
    for i in (1, 2, 4, 7):
        lua.execute(page % (i, i))
        shots.append(strip(lua, ["BystanderQuest.window"]))
    (ROOT / "docs").mkdir(exist_ok=True)
    join(shots, 2).save(ROOT / "docs" / "podglad.png", optimize=True)
