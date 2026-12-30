-- Things the spellbook does not show. Fist Weapons is a hidden proficiency,
-- and a cooking recipe is only listed in the profession link.
local C=BystanderQuest

-- Ticks set by the player, saved for this character only.
function C.marked(id)
    local marks=type(ClassQuestsPLChar)=="table" and ClassQuestsPLChar.marks
    return type(marks)=="table" and marks[id]==true
end
function C.mark(id)
    if type(ClassQuestsPLChar)~="table" then ClassQuestsPLChar={} end
    if type(ClassQuestsPLChar.marks)~="table" then ClassQuestsPLChar.marks={} end
    ClassQuestsPLChar.marks[id]=not C.marked(id) or nil
end
-- Add the tick to a row the game did not confirm. Returns true when ticked.
function C.tick(row)
    row.canMark=true
    row.marked=C.marked(row.id)
    local line=row.marked and "Potwierdzenie - zaznaczone recznie. Odznacz pole w wierszu, aby cofnac."
        or "Jesli masz to na tej postaci, zaznacz pole w wierszu."
    row.detail=(row.detail and row.detail.."\n" or "")..line
    return row.marked
end

-- The client colors the weapon type red when the character lacks the
-- proficiency. Vendor weapons, main hand, no class limit.
local fists={15905,15903,15904}
local scan
local tries=0
local function weaponType(id)
    scan:SetOwner(UIParent,"ANCHOR_NONE")
    scan:ClearLines()
    scan:SetHyperlink("item:"..id)
    local answer
    for i=2,(scan:NumLines() or 0) do
        local text=_G["BystanderQuestScanTextRight"..i]
        if text and text:IsShown() and (text:GetText() or "")~="" then
            local r,g,b=text:GetTextColor()
            if r>.9 and g>.9 and b>.9 then answer=true
            elseif r>.9 and g<.3 and b<.3 then answer=false end
            break
        end
    end
    scan:Hide()
    return answer
end
-- true / false, or nil while the client has no data for these items.
function C.fistWeapons()
    if not GetItemInfo then return nil end
    if not scan then
        scan=CreateFrame("GameTooltip","BystanderQuestScan",nil,"GameTooltipTemplate")
    end
    if not scan or not scan.SetHyperlink then return nil end
    for _,id in ipairs(fists) do
        if GetItemInfo(id) then
            local ok,answer=pcall(weaponType,id)
            if ok and answer~=nil then return answer end
        end
    end
    -- Showing an unknown item asks the server for it. Look again shortly.
    if tries<5 and C.defer then
        tries=tries+1
        pcall(weaponType,fists[(tries-1)%#fists+1])
        C.defer("item",1.5,function() C.rebuild() end)
    end
    return nil
end

-- "trade:spell:rank:max:guid:bits" has one bit for every Cooking row of
-- SkillLineAbility.dbc, six per character, lowest first.
-- Thistle Tea is row 39 of 181.
local cooking={[2550]=true,[3102]=true,[3413]=true,[18260]=true,[33359]=true,[51296]=true}
local digits="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
function C.thistleTea(link)
    if type(link)~="string" then return nil end
    local spell,bits=link:match("trade:(%d+):%d+:%d+:%x+:([%w%+/]+)")
    -- Another length means another recipe list. An empty one is not loaded yet.
    if not cooking[tonumber(spell)] or #bits~=31 or not bits:find("[^A]") then return nil end
    local value=digits:find(bits:sub(7,7),1,true)-1
    return math.floor(value/4)%2==1
end

-- Two talent sets. The count comes from the client, the other two confirm it.
function C.dualSpec(known)
    if (tonumber(GetNumTalentGroups()) or 1)>1 then return true end
    if GetActiveTalentGroup and (tonumber(GetActiveTalentGroup()) or 1)>1 then return true end
    return (known(63644) or known(63645)) and true or false
end
