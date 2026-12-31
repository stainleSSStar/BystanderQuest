local ADDON,ns=...
local C=BystanderQuest
local Metal=ns.Metal
local MEDIA="Interface\\AddOns\\"..ADDON.."\\media\\"
local FONT="Fonts\\ARIALN.TTF"
local W,H,N=748,548,8
local palette={
    gold={1,.69,.18}, orange={1,.42,.26}, green={.46,.84,.50},
    blue={.56,.76,.95}, white={.95,.94,.93}, dim={.66,.63,.64},
}
local function color(f,c) f:SetTextColor(unpack(palette[c] or palette.white)) end
local function rect(f,layer,x,y,w,h,r,g,b,a)
    local t=f:CreateTexture(nil,layer)
    t:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y)
    t:SetWidth(w) t:SetHeight(h) t:SetTexture(r,g,b,a or 1)
    return t
end
local function label(f,size,x,y,w,h,align,shade)
    local t=f:CreateFontString(nil,"OVERLAY")
    t:SetFont(FONT,size)
    t:SetShadowColor(0,0,0,1) t:SetShadowOffset(1,-1)
    t:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y)
    t:SetWidth(w) t:SetHeight(h)
    t:SetJustifyH(align or "LEFT") t:SetJustifyV("MIDDLE")
    color(t,shade)
    return t
end
local function button(f,x,y,w,h,text,fn)
    local b=CreateFrame("Button",nil,f)
    b:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y)
    b:SetWidth(w) b:SetHeight(h)
    Metal.Face(b)
    b.txt=label(b,13,1,0,w-2,h,"CENTER")
    b.txt:SetText(text)
    b.label=b.txt
    b:SetScript("OnEnter",function(self) self:SetBackdropBorderColor(unpack(Metal.HOVER)) end)
    b:SetScript("OnLeave",function(self) self:SetBackdropBorderColor(unpack(Metal.LINE)) end)
    b:SetScript("OnClick",fn)
    return b
end
-- A quest found by searching is described like in its series.
local function state(v)
    if v.step or not v.shown then return v.status,v.color end
    return v.shown,v.shownColor
end
local function showDetails(b)
    local v=b.entry
    if not v then return end
    if v.kind=="Dzial" or v.steps then
        GameTooltip:SetOwner(b,"ANCHOR_CURSOR")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(v.title,1,.69,.18,true)
        if v.steps then
            GameTooltip:AddLine("Poziom "..v.level.."   /   "..v.status.."   /   "..v.tag,.80,.77,.78,true)
            for line in v.detail:gmatch("[^\n]+") do GameTooltip:AddLine(line,.93,.92,.87,true) end
        else GameTooltip:AddLine(v.sub,.93,.92,.87,true) end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Kliknij, aby rozwinac lub zwinac.",.62,.59,.60,true)
        GameTooltip:Show()
        return
    end
    GameTooltip:SetOwner(b,"ANCHOR_CURSOR")
    GameTooltip:ClearLines()
    GameTooltip:AddLine((v.title:gsub("^%s+","")),1,.69,.18,true)
    GameTooltip:AddLine(v.kind.."  #"..v.id.."   /   poziom "..v.level.."   /   "..state(v),.80,.77,.78,true)
    if v.kind=="Trener" or (v.kind=="Bron" and not v.subIsTrainer) then
        GameTooltip:AddLine(v.sub,.86,.89,.92,true)
    end
    if v.detail and v.detail~="" then
        for line in v.detail:gmatch("[^\n]+") do GameTooltip:AddLine(line,.93,.92,.87,true) end
    end
    if v.giver and v.giver~="" then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(v.kind=="Quest" and "Poczatek zadania" or v.kind=="Bron" and "Mistrzowie broni" or "Gdzie zaczac",1,.69,.18)
        for line in v.giver:gmatch("[^\n]+") do GameTooltip:AddLine(line,.80,.77,.78,true) end
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Kliknij, aby wypisac szczegoly na swoim czacie.",.62,.59,.60,true)
    GameTooltip:Show()
end
local function clickRow(b)
    local v=b.entry
    if not v then return end
    if v.kind=="Dzial" or v.steps then
        C.toggle(v) C.render()
        return
    end
    C.say(v.title:gsub("^%s+","").."  #"..v.id.."  -  "..state(v))
    if not v.subIsTrainer then C.say((v.sub:gsub("^%s+",""))) end
    if v.detail then for line in v.detail:gmatch("[^\n]+") do C.say(line) end end
    if v.giver and (v.subIsTrainer or v.giver~=v.sub) then for line in v.giver:gmatch("[^\n]+") do C.say(line) end end
end
local function badge(f,x,y,icon)
    local t=f:CreateTexture(nil,"ARTWORK")
    t:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y) t:SetHeight(31) t:SetWidth(31)
    t:SetTexture(icon) t:SetTexCoord(.07,.93,.07,.93)
    return t
end
local function row(f,i)
    local b=CreateFrame("Button",nil,f)
    b:SetPoint("TOPLEFT",f,"TOPLEFT",16,-(157+(i-1)*42))
    b:SetWidth(W-32) b:SetHeight(41)
    rect(b,"BACKGROUND",0,0,W-32,41,1,1,1,i%2==1 and .06 or .025)
    b.glow=rect(b,"BORDER",0,0,W-32,41,1,1,1,1)
    b.glow:SetTexture(MEDIA.."metal_face") b.glow:SetVertexColor(.55,.05,.04,.75)
    b.glow:Hide()
    b.icon=badge(b,8,5,"Interface\\Icons\\INV_Misc_Book_09")
    b.level=label(b,15,42,0,42,41,"CENTER","gold")
    b.name=label(b,14,90,3,422,18)
    b.desc=label(b,12,90,21,422,15,"LEFT","dim")
    b.status=label(b,14,546,3,160,18,"RIGHT")
    b.tag=label(b,12,546,21,160,15,"RIGHT","dim")
    b:SetScript("OnEnter",function() b.glow:Show() showDetails(b) end)
    b:SetScript("OnLeave",function() b.glow:Hide() GameTooltip:Hide() end)
    b:SetScript("OnClick",clickRow)
    -- Only for things the game does not confirm on its own.
    b.check=CreateFrame("CheckButton",nil,b)
    b.check:SetPoint("TOPLEFT",b,"TOPLEFT",518,-10)
    b.check:SetWidth(20) b.check:SetHeight(20)
    b.check:SetNormalTexture(MEDIA.."metal_off")
    b.check:SetCheckedTexture(MEDIA.."metal_on")
    b.check:SetScript("OnEnter",function() b.glow:Show() showDetails(b) end)
    b.check:SetScript("OnLeave",function() b.glow:Hide() GameTooltip:Hide() end)
    b.check:SetScript("OnClick",function()
        if b.entry and b.entry.canMark then C.mark(b.entry.id) end
        C.rebuild()
    end)
    b.check:Hide()
    return b
end

C.page=1
C.offset=0
local tabs={"Braki","Zadania","Z questow","Trener","Pozostale","Startowe","Bron"}
local tabWidths={82,106,108,95,115,103,83}
local captions={
    "Brakujace skille, zadania do twojego poziomu i nauka u trenerow.",
    "Serie twojej postaci krok po kroku. Kliknij serie, aby ja rozwinac.",
    "Znajomosc umiejetnosci sprawdzana osobno od historii zadan.",
    "Najwyzsze rangi dla twojego poziomu i aktywnych talentow.",
    "Nic z tej zakladki nie jest brakiem. Dzialy mowia, co jest dla ciebie, a co dla innych ras.",
    "Podstawowe zdolnosci klasy. Wystarczy dowolna znana ranga.",
}
local function fold(s)
    -- Names pasted from guides can contain curly quotes and hard spaces.
    s=string.lower(C.plain(s))
    s=s:gsub("\226\128\153","'"):gsub("\226\128\152","'"):gsub("\202\188","'")
    return (s:gsub("\194\160"," "):gsub("\226\128\175"," "):gsub("%s+"," "))
end
local function matches(v,phrase,id)
    if phrase=="" then return true end
    if id then
        -- Only the two quest tabs cross-reference directly linked IDs.
        -- Keep the trainer and missing lists in their own ID spaces.
        if (C.page==2 or C.page==3) and v.relatedIDs then
            for _,other in ipairs(v.relatedIDs) do
                if tostring(other)==id then return true end
            end
        end
        return tostring(v.id)==id or (v.ids and string.find(" "..v.ids.." "," "..id.." ",1,true))
    end
    if not v.folded then v.folded=fold(v.search.." "..v.status.." "..(v.shown or "").." "..v.sub) end
    return string.find(v.folded,phrase,1,true)
end
function C.render()
    local f,o=C.window,C.result
    if not f or not f:IsShown() or not o then return end
    if o.needChains then o.needChains() end
    local u=o.unit
    f.person:SetText(u.identity.."   /   poz. "..u.level)
    f.info:SetText(C.statusText())
    local w=o.weapons
    if C.page==7 then
        f.caption:SetText("Znane "..w.learned.."/"..w.total.."   Braki "..w.missing.."   Pozniej "..w.future.."   Nieznane "..w.unknown)
    else
        f.caption:SetText(captions[C.page])
    end
    local data=o.pages[C.page]
    local filtered={}
    local phrase=fold(f.search:GetText() or ""):match("^%s*(.-)%s*$")
    local id=phrase:match("^#?(%d+)$")
    if phrase=="" and o.tree[C.page] then
        filtered=C.treeLines(o,C.page,C.only)
    else
        for _,v in ipairs(data) do
            if (not C.only or v.missing) and matches(v,phrase,id) then
                filtered[#filtered+1]=v
            end
        end
        if C.page==5 then
            for _,v in ipairs(o.foreign) do
                if matches(v,phrase,id) then filtered[#filtered+1]=v end
            end
        end
    end
    C.total=#filtered
    local lastPage=math.floor(math.max(0,C.total-1)/N)*N
    C.offset=math.max(0,math.min(C.offset,lastPage))
    for i,b in ipairs(f.tabs) do
        b.txt:SetText(tabs[i].."  "..(i==7 and (w.learned.."/"..w.total) or i==5 and o.optional or #o.pages[i]))
        Metal.Lit(b,C.page==i)
    end
    f.flag.txt:SetText(C.only and "Tylko braki" or "Cala lista")
    Metal.Lit(f.flag,C.only)
    if C.page==1 or C.page==5 then f.flag:Hide() else f.flag:Show() end
    f.hint:SetText((phrase=="" and not f.editing) and "Szukaj nazwy, NPC lub ID" or "")
    f.empty:SetText("")
    if C.total==0 then
        local msg="Brak wynikow dla tego filtra."
        if phrase=="" then
            if C.page==1 then
                if not o.haveHistory or o.pending then msg="Czekam na historie zadan. Umiejetnosci sprawdzam osobno."
                elseif not o.haveSpells then msg="Brak danych o umiejetnosciach."
                else msg="Brak zaleglosci na liscie dla tego poziomu." end
            elseif C.page==3 and #data==0 then
                msg="Ta klasa nie ma na liscie stalych umiejetnosci z questow.\nPrzejdz do zakladki Trener."
            elseif C.page==7 and C.only then
                if w.unknown>0 then msg="Nie wszystkie dane sa dostepne. Wybierz Cala lista i sprawdz statusy."
                elseif w.future>0 then msg="Znasz wszystkie dostepne typy broni na tym poziomie."
                else msg="Znasz wszystkie typy broni od mistrzow dla swojej klasy." end
            end
        end
        f.empty:SetText(msg)
    end
    for i,b in ipairs(f.rows) do
        local v=filtered[C.offset+i]
        b.entry=v
        if v then
            local texture=v.icon or (v.kind=="Quest" and "Interface\\Icons\\INV_Scroll_03" or "Interface\\Icons\\INV_Misc_Book_09")
            if v.kind=="Dzial" then texture=v.isClosed and "Interface\\Buttons\\UI-PlusButton-Up" or "Interface\\Buttons\\UI-MinusButton-Up"
            elseif v.steps then texture=C.open[v.key] and "Interface\\Buttons\\UI-MinusButton-Up" or "Interface\\Buttons\\UI-PlusButton-Up" end
            -- A missing file would leave the icon of the previous entry.
            b.icon:SetTexture(nil) b.icon:SetTexture(texture)
            color(b.name,v.kind=="Dzial" and "gold" or "white")
            b.name:SetText(v.title) b.level:SetText(v.level)
            b.desc:SetText(v.sub) b.tag:SetText(v.tag or v.kind.."  #"..v.id)
            local status,shade=state(v)
            b.status:SetText(status) color(b.status,shade)
            if v.canMark then b.check:SetChecked(v.marked) b.check:Show() else b.check:Hide() end
            b:Show()
            if GameTooltip:IsOwned(b) then showDetails(b) end
        else
            if GameTooltip:IsOwned(b) then GameTooltip:Hide() end
            b:Hide()
        end
    end
    f.counter:SetText(C.total==0 and "0" or (C.offset+1).."-"..math.min(C.offset+N,C.total).." / "..C.total)
    if C.offset==0 then f.prev:Disable() else f.prev:Enable() end
    if C.offset+N>=C.total then f.next:Disable() else f.next:Enable() end
    color(f.prev.txt,C.offset==0 and "dim" or "gold")
    color(f.next.txt,C.offset+N>=C.total and "dim" or "gold")
    local q,s,t=C.counts(o)
    f.summary:SetText("Zadania "..q.."    Skille "..s.." (w tym u trenera "..t..")")
end
function C.select(n)
    C.page=n C.offset=0 C.only=false
    C.window.search:SetText("") C.window.search:ClearFocus()
    C.render()
end
local function scroll(n)
    C.offset=C.offset+n C.render()
end
local function draw()
    local f=CreateFrame("Frame","BystanderQuestWindow",UIParent)
    C.window=f
    f:Hide()
    f:SetWidth(W) f:SetHeight(H)
    f:SetScale(math.min(1,(UIParent:GetWidth()-30)/W,(UIParent:GetHeight()-30)/H))
    f:SetFrameStrata("DIALOG") f:SetPoint("CENTER",UIParent,"CENTER",0,0)
    f:SetMovable(true) f:SetClampedToScreen(true) f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) self:StartMoving() end)
    f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel",function(_,d) scroll(-d*3) end)
    f:SetScript("OnHide",function(self) self.search:ClearFocus() end)
    table.insert(UISpecialFrames,"BystanderQuestWindow")
    Metal.Window(f,.98)
    Metal.Head(rect(f,"BORDER",0,0,W,58,1,1,1,1),f)
    local emblem=badge(f,17,14,"Interface\\Icons\\INV_Misc_Book_09")
    emblem:SetWidth(35) emblem:SetHeight(35)
    if CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[C.result.unit.class] then
        emblem:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes")
        emblem:SetTexCoord(unpack(CLASS_ICON_TCOORDS[C.result.unit.class]))
    end
    label(f,18,64,9,306,23,"LEFT","dim"):SetText("|cffff2a2aBystander|r|cffffb02eQuest|r   Ksiega klasowa")
    f.person=label(f,13,64,31,360,19,"LEFT","white")
    f.info=label(f,12,391,9,315,20,"RIGHT","dim")
    f.summary=label(f,13,430,31,276,19,"RIGHT","gold")
    local close=CreateFrame("Button",nil,f)
    close:SetPoint("TOPRIGHT",f,"TOPRIGHT",-8,-10) close:SetWidth(18) close:SetHeight(18)
    local cross=close:CreateTexture(nil,"ARTWORK")
    cross:SetAllPoints() cross:SetTexture(MEDIA.."close") cross:SetVertexColor(.75,.73,.74)
    close:SetScript("OnEnter",function() cross:SetVertexColor(1,.24,.16) end)
    close:SetScript("OnLeave",function() cross:SetVertexColor(.75,.73,.74) end)
    close:SetScript("OnClick",function() f:Hide() end)
    f.tabs={}
    local left=16
    for i=1,#tabs do
        local x=i
        f.tabs[i]=button(f,left,69,tabWidths[i],30,tabs[i],function() C.select(x) end)
        left=left+tabWidths[i]+4
    end
    f.search=CreateFrame("EditBox",nil,f)
    local e=f.search
    e:SetPoint("TOPLEFT",f,"TOPLEFT",16,-109) e:SetWidth(202) e:SetHeight(25)
    Metal.Face(e,Metal.WELL) e:SetBackdropBorderColor(.27,.23,.24,1) e:SetTextInsets(7,7,0,0)
    e:SetFont(FONT,13) e:SetAutoFocus(false) e:SetMaxLetters(58)
    f.hint=label(e,13,8,0,186,25,"LEFT","dim")
    f.flag=button(f,228,109,111,25,"Cala lista",function()
        C.only=not C.only C.offset=0 C.render()
    end)
    f.caption=label(f,12,345,104,385,36,"RIGHT","dim")
    label(f,12,58,137,42,18,"CENTER","dim"):SetText("POZ.")
    label(f,12,106,137,312,18,"LEFT","dim"):SetText("NAZWA I ZRODLO")
    label(f,12,550,137,172,18,"RIGHT","dim"):SetText("STAN")
    f.empty=label(f,15,30,249,W-60,112,"CENTER","white")
    f.rows={}
    for i=1,N do f.rows[i]=row(f,i) end
    button(f,16,503,109,29,"Odswiez",function() C.refresh(true) end)
    local theme
    theme=button(f,131,503,144,29,"Motyw: "..Metal.ThemeName(),function()
        Metal.NextTheme(ClassQuestsPLChar)
        theme.txt:SetText("Motyw: "..Metal.ThemeName())
    end)
    label(f,12,285,503,242,29,"LEFT","dim"):SetText("Najedz po szczegoly, kliknij na czacie.")
    f.prev=button(f,535,503,44,29,"<",function() scroll(-N) end)
    f.counter=label(f,13,581,503,104,29,"CENTER","white")
    f.next=button(f,688,503,44,29,">",function() scroll(N) end)
    e:SetScript("OnTextChanged",function() C.offset=0 C.render() end)
    e:SetScript("OnEscapePressed",function(self) self:SetText("") self:ClearFocus() end)
    e:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
    e:SetScript("OnEditFocusGained",function() f.editing=true f.hint:SetText("") end)
    e:SetScript("OnEditFocusLost",function() f.editing=false C.render() end)
end
function C.show(n)
    C.rebuild()
    if not C.result then C.say("Nie rozpoznano klasy lub rasy postaci.") return end
    if not C.window then draw() end
    C.window:Show()
    C.select(n or 1)
    C.refresh(false)
end
function C.minimap()
    if not Minimap or C.pin then return end
    local pin=CreateFrame("Button","BystanderQuestPin",Minimap)
    C.pin=pin
    pin:SetWidth(31) pin:SetHeight(31) pin:SetFrameStrata("MEDIUM")
    pin:SetFrameLevel(Minimap:GetFrameLevel()+7)
    local ico=badge(pin,5,5,"Interface\\Icons\\INV_Misc_Book_09")
    ico:SetWidth(21) ico:SetHeight(21)
    local ring=pin:CreateTexture(nil,"OVERLAY")
    ring:SetWidth(53) ring:SetHeight(53) ring:SetPoint("TOPLEFT",pin,"TOPLEFT",0,0)
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    pin:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight","ADD")
    local function place()
        local a=ClassQuestsPLChar.angle or 3.82
        local radius=Minimap:GetWidth()/2+5
        pin:ClearAllPoints()
        pin:SetPoint("CENTER",Minimap,"CENTER",math.cos(a)*radius,math.sin(a)*radius)
    end
    pin:RegisterForDrag("LeftButton")
    pin:SetScript("OnDragStart",function(self)
        self:SetScript("OnUpdate",function()
            local x,y=GetCursorPosition()
            local cx,cy=Minimap:GetCenter()
            local s=Minimap:GetEffectiveScale()
            if cx and cy then ClassQuestsPLChar.angle=math.atan2(y/s-cy,x/s-cx) place() end
        end)
    end)
    pin:SetScript("OnDragStop",function(self) self:SetScript("OnUpdate",nil) end)
    pin:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_LEFT")
        GameTooltip:AddLine("|cffff2a2aBystander|r|cffffb02eQuest|r")
        GameTooltip:AddLine("Kliknij, aby otworzyc. Przeciagnij, aby przesunac.",1,1,1)
        GameTooltip:Show()
    end)
    pin:SetScript("OnLeave",function() GameTooltip:Hide() end)
    pin:SetScript("OnClick",function()
        if C.window and C.window:IsShown() then C.window:Hide() else C.show(1) end
    end)
    place()
    if ClassQuestsPLChar.hidden then pin:Hide() end
end
