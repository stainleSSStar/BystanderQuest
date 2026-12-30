local files={}
local shared={}
function dofile(p) return assert(loadfile(p))("BystanderQuest",shared) end
for line in io.lines("BystanderQuest/BystanderQuest.toc") do
 line=line:gsub("\r$","")
 if line:match("%.lua$") then files[#files+1]="BystanderQuest/"..line end
end
local class,race,level="WARRIOR","Human",80
local a={Human=true,Dwarf=true,NightElf=true,Gnome=true,Draenei=true}
local function side() return a[race] and "Alliance" or "Horde" end
function UnitFactionGroup() return side() end
function UnitClass() return class,class end
function UnitName() return "Bohater" end
function UnitRace() return race,race end
function UnitLevel() return level end
local known,log,history={},{},{}
function GetNumQuestLogEntries() return #log end
function GetQuestLogTitle(i) return "Test",55,nil,0,false,false,log[i][2],nil,log[i][1] end
function GetQuestLink(i) return "|Hquest:"..log[i][3]..":12|h" end
function IsSpellKnown(id) return known[id] or (known.all and not known[-id]) or false end
function GetSpellInfo(id)
 if id==28272 then return "Polymorph","Pig","icon" end
 if id==355 then return "Taunt","","icon" end
 return nil
end
function GetNumSpellTabs() return 1 end
function GetSpellTabInfo() return "Test","",0,1 end
function GetSpellLink() return "|Hspell:123456|h" end
function GetNumCompanions() return 0 end
function GetCompanionInfo() return "",1,48778 end
local clock=0
function GetTime() return clock end
local calls,lines=0,{}
function QueryQuestsCompleted() calls=calls+1 end
function GetQuestsCompleted(t) for i in pairs(history) do t[i]=true end return t end
local function noop() end
local function new()
 local o={events={},scripts={},text="",shown=true}
 function o:RegisterEvent(e) self.events[e]=true end
 function o:SetScript(e,f) self.scripts[e]=f end
 function o:fire(e,...) if self.scripts[e] then self.scripts[e](self,...) end end
 function o:Show() self.shown=true end
 function o:Hide() self.shown=false self:fire("OnHide") end
 function o:IsShown() return self.shown end
 function o:GetWidth() return 1360 end
 function o:GetHeight() return 768 end
 function o:GetFrameLevel() return 1 end
 function o:GetText() return self.text end
 function o:SetText(t) assert(t~=nil) self.text=t self:fire("OnTextChanged") end
 function o:CreateTexture() return new() end
 function o:CreateFontString() return new() end
 function o:AddMessage(m) lines[#lines+1]=m end
 function o:SetChecked(v) self.checked=v and true or false end
 function o:GetEffectiveScale() return 1 end
 function o:GetCenter() return 500,400 end
 for k in ("SetBackdrop SetBackdropColor SetBackdropBorderColor SetFont SetShadowColor SetShadowOffset SetVertexColor SetTextInsets SetNormalTexture SetCheckedTexture SetAllPoints SetTexture SetPoint SetWidth SetHeight SetFontObject SetJustifyV SetJustifyH SetTextColor SetTexCoord SetHighlightTexture SetFrameStrata SetFrameLevel RegisterForDrag SetAutoFocus SetMaxLetters SetScale SetMovable SetClampedToScreen EnableMouse EnableMouseWheel SetOwner ClearLines AddLine ClearAllPoints ClearFocus HasFocus Disable Enable IsOwned StartMoving StopMovingOrSizing"):gmatch("%S+") do o[k]=noop end
 return o
end
UIParent,Minimap,GameTooltip,DEFAULT_CHAT_FRAME=new(),new(),new(),new()
UISpecialFrames={} SlashCmdList={} CLASS_ICON_TCOORDS={WARRIOR={0,.25,0,.25}}
local driver
function CreateFrame(kind,n,p,template) local f=new() if not driver then driver=f end return f end
function GetCursorPosition() return 452,433 end
for _,file in ipairs(files) do dofile(file) end
local C=BystanderQuest
local function event(e,...) assert(driver.events[e]) driver:fire("OnEvent",e,...) end
local function advance(dt)
 clock=clock+dt
 for i=1,10 do driver:fire("OnUpdate",dt) end
end
local function cmd(key) SlashCmdList.BYSTANDERQUEST(key) end
local function result(c,r,l,q,k,b)
 class,race,level,known,log=c,r,l,k or {},b or {}
 return C.audit(q)
end
local function row(o,page,id)
 for _,z in ipairs(o.pages[page]) do if z.id==id and (id~=1719 or z.kind=="Quest") then return z end end
end
local function has(o,page,id)
 return assert(row(o,page,id),class.." "..race.." MISSING PAGE "..page.." ID "..id)
end
local function no(o,page,id)
 assert(not row(o,page,id),class.." "..race.." UNEXPECTED PAGE "..page.." ID "..id)
end
event("PLAYER_LOGIN") event("PLAYER_ENTERING_WORLD") advance(1.4)
assert(calls==1 and not C.result.haveHistory and C.result.quests==0 and C.result.skills==5)
cmd("") assert(C.window:IsShown())
cmd("skille") assert(C.total==5)
C.window.search:SetText("Taunt") assert(C.total==1)
C.window.search:SetText("") C.window.flag:fire("OnClick")
C.window.rows[1]:fire("OnEnter") C.window.rows[1]:fire("OnClick") C.window.rows[1]:fire("OnLeave")
C.pin:fire("OnDragStart") C.pin:fire("OnUpdate") C.pin:fire("OnDragStop")
cmd("ikona") assert(not C.pin:IsShown()) cmd("ikona")
cmd("cisza") assert(ClassQuestsPLChar.quiet) cmd("cisza")
advance(15) assert(not C.result.haveHistory and C.result.quests==0)
cmd("odswiez") assert(calls==1)
advance(50) assert(calls==2)
history={[1665]=true} event("QUEST_QUERY_COMPLETE")
assert(C.result.haveHistory and C.result.quests>0) no(C.result,1,1665)
log={{1719,1}} event("QUEST_LOG_UPDATE") advance(1)
assert(C.result.questRows[1719].status=="Do oddania")
log={} event("QUEST_FINISHED") advance(1)
advance(64) assert(calls==3)
history[1719]=true
function GetQuestsCompleted() return history end
event("QUEST_QUERY_COMPLETE") no(C.result,1,1719)
-- Data of the addon's old name: one login with both enabled brings it over.
do
 local asked
 local wasDriver,wasAddon,wasChar,wasPin=driver,BystanderQuest,ClassQuestsPLChar,SlashCmdList.BYSTANDERQUEST
 ClassQuestsPLChar={angle=1,quiet=true,marks={[15590]=true}}
 function IsAddOnLoaded(n) asked=n return 1 end
 for _,f in ipairs(files) do driver=nil dofile(f) end
 local n=#lines
 SlashCmdList.BYSTANDERQUEST("cisza") SlashCmdList.BYSTANDERQUEST("cisza")
 driver:fire("OnEvent","PLAYER_LOGIN")
 assert(asked=="ClassQuestsPL" and ClassQuestsPLChar.marks[15590] and ClassQuestsPLChar.angle==1)
 local told for i=n+1,#lines do told=told or lines[i]:find("ClassQuestsPL",1,true) end assert(told)
 IsAddOnLoaded=nil
 driver,BystanderQuest,ClassQuestsPLChar,SlashCmdList.BYSTANDERQUEST=wasDriver,wasAddon,wasChar,wasPin
end
-- The client keeps the previous texture when a file does not exist.
-- Files used by the rows, checked against the icon tables of 3.3.5a.
do
 local exists={["Interface\\Icons\\INV_Scroll_03"]=true,["Interface\\Icons\\INV_Misc_Book_09"]=true,
  ["Interface\\Buttons\\UI-PlusButton-Up"]=true,["Interface\\Buttons\\UI-MinusButton-Up"]=true,icon=true}
 for _,b in ipairs(C.window.rows) do
  b.icon.SetTexture=function(self,t) if t==nil then self.file=nil elseif exists[t] then self.file=t end end
 end
 local function check(where)
  for i,b in ipairs(C.window.rows) do local v=b.entry
   if v then
    local want=v.icon or v.kind=="Quest" and "Interface\\Icons\\INV_Scroll_03" or "Interface\\Icons\\INV_Misc_Book_09"
    if v.kind=="Dzial" then want="Interface\\Buttons\\UI-"..(v.isClosed and "Plus" or "Minus").."Button-Up"
    elseif v.steps then want="Interface\\Buttons\\UI-"..(C.open[v.key] and "Minus" or "Plus").."Button-Up" end
    assert(b.icon.file==want,where..": row "..i.." shows "..tostring(b.icon.file).." instead of "..want)
   end
  end
 end
 local quests=0
 for _,page in ipairs({2,5,2,1,3,4,6,7,5}) do
  C.select(page)
  for _,c in ipairs(C.result.chains) do C.open[c.key]=true end C.render() check("page "..page)
  for _=1,12 do C.window:fire("OnMouseWheel",-1) check("down "..page)
   for _,b in ipairs(C.window.rows) do if b.entry and b.entry.kind=="Quest" and not b.entry.steps then quests=quests+1 end end
  end
  for _=1,12 do C.window:fire("OnMouseWheel",1) check("up "..page) end
  assert(C.offset==0)
 end
 assert(quests>20)
 -- even an unknown file never shows the icon of another entry
 C.select(4)
 local first=C.window.rows[1]
 assert(first.entry) first.icon.file="previous" first.entry.icon="missing file" C.render()
 assert(first.entry.icon=="missing file" and first.icon.file==nil)
 C.open={}
end
C.rebuild()
cmd("zadania") for _,c in ipairs(C.result.chains) do C.open[c.key]=true end C.render()
C.window.next:fire("OnClick") assert(C.offset>0)
C.window.prev:fire("OnClick") assert(C.offset==0)
C.window:fire("OnMouseWheel",-1) assert(C.offset==3) C.open={} C.render()
known[12294]=true event("ACTIVE_TALENT_GROUP_CHANGED") advance(1)
has(C.result,4,47486)
known[12294]=nil event("ACTIVE_TALENT_GROUP_CHANGED") advance(1)
no(C.result,4,47486)
level=9 event("PLAYER_LEVEL_UP") advance(1) assert(C.result.skills==0)
-- A queued spell scan can run while UnitLevel still reports 29.
level=29 event("PLAYER_LEVEL_UP",29) advance(1)
assert(C.result.skills==3)
event("SPELLS_CHANGED") advance(.55)
event("PLAYER_LEVEL_UP","30") advance(.7)
assert(C.result.unit.level==30 and C.result.skills==5)
assert(has(C.result,3,2458).missing and has(C.result,3,20252).missing)
C.rebuild()
assert(C.result.unit.level==30)
level=30 event("PLAYER_LEVEL_UP") advance(1) assert(C.result.skills==5)
known[355]=true event("SPELLS_CHANGED") advance(1) assert(C.result.skills==4)
cmd("raport") cmd("inne") cmd("braki") cmd("trener") cmd("lista") cmd("pomoc") cmd("")
assert(not C.window:IsShown())
local o=result("WARRIOR","Human",10,{}, {})
assert(o.skills==3) has(o,1,1665) no(o,1,1678) no(o,1,9582) no(o,1,1719) no(o,1,1498)
o=result("WARRIOR","Human",80,{[1718]=true}, { [71]=true,[355]=true,[7386]=true,[2458]=true,[20252]=true })
assert(o.skills==0 and o.questRows[1719].missing)
assert(has(o,1,1719).sub:find("Klannoc"))
o=result("WARRIOR","Tauren",80,{[1819]=true,[1719]=1},{[71]=true,[355]=true,[7386]=true,[2458]=true,[20252]=true})
assert(o.skills==0) no(o,1,1498) no(o,1,1819) no(o,1,1719) has(o,2,1819)
o=result("WARRIOR","Scourge",30,nil,{},{{nil,1,1819}})
assert(o.quests==1 and not o.haveHistory and has(o,1,1819).status=="Do oddania")
o=result("WARRIOR","Draenei",30,{[9582]=true},{[71]=true,[355]=true,[7386]=true})
assert(o.skills==2) has(o,1,10350) no(o,1,1665) no(o,1,1714)
o=result("HUNTER","BloodElf",10,{},{}); assert(o.skills==5)
has(o,1,9485) has(o,1,9673) no(o,1,6082) no(o,1,9593)
o=result("PALADIN","Dwarf",80,{},{[48950]=true})
no(o,1,7328) has(o,1,1785) no(o,1,1788) no(o,1,34767) no(o,1,53736) has(o,1,31801)
no(o,1,25899) no(o,4,20473)
o=result("PALADIN","BloodElf",80,{},{[20911]=true,[20473]=true})
has(o,1,9685) has(o,1,25899) has(o,1,53736) no(o,1,31801) no(o,1,23214) has(o,1,34769)
o=result("DRUID","NightElf",80,{},{[9634]=true,[34091]=true,[48480]=true})
no(o,1,5487) no(o,1,6807) has(o,1,18960) has(o,1,6001) has(o,1,11001) no(o,1,6002)
o=result("DRUID","NightElf",80,{},{})
no(o,1,40120) no(o,1,11001) assert(has(o,3,40120).status=="Riding 300")
o=result("SHAMAN","Orc",80,{},{[10408]=true})
has(o,1,2825) no(o,1,32182) has(o,1,14100) no(o,1,14111) no(o,1,8071) has(o,1,1531) no(o,1,1532)
o=result("SHAMAN","Draenei",80,{},{}); has(o,1,32182) no(o,1,2825) no(o,1,14100) has(o,1,14111)
o=result("MAGE","Troll",80,{},{[118]=true,[27090]=true})
assert(has(o,1,28272).title=="Polymorph (Pig)") no(o,1,10140) no(o,1,3561) has(o,1,3567) no(o,1,12172) has(o,1,12173)
o=result("WARLOCK","Orc",60,{},{}); has(o,1,688) no(o,1,1485) has(o,1,1504) no(o,1,1471) has(o,1,1513) no(o,1,1474)
o=result("ROGUE","Scourge",20,{},{}); no(o,1,2842) has(o,1,1804) has(o,1,14420) no(o,1,1886) assert(o.skills==0)
o=result("PRIEST","Human",80,{},{}); assert(o.skills==0) has(o,1,5624) no(o,1,5625) has(o,1,48171)
o=result("DEATHKNIGHT","Gnome",55,{},{}); has(o,1,12745) no(o,1,12742) has(o,1,13188) no(o,1,13189) assert(o.skills==3)
function GetNumCompanions() return 1 end
o=C.audit({}); assert(o.skills==2) no(o,1,48778)
local saved=IsSpellKnown IsSpellKnown=nil
o=C.audit({}) assert(o.skills==0 and o.trainer==0 and not o.haveSpells)
IsSpellKnown=saved
function GetNumCompanions() return 0 end
print("OK: login, throttling, timeout, log changes, spell ranks, routes, factions, menus, tooltips and controls")
local races={
 WARRIOR="Human Dwarf Gnome NightElf Draenei Orc Troll Tauren Scourge",
 ROGUE="Human Dwarf Gnome NightElf Orc Troll Scourge BloodElf",
 PRIEST="Human Dwarf NightElf Draenei Troll Scourge BloodElf",
 MAGE="Human Gnome Draenei Troll Scourge BloodElf",
 HUNTER="Dwarf NightElf Draenei Orc Troll Tauren BloodElf",
 WARLOCK="Human Gnome Orc Scourge BloodElf",
 PALADIN="Human Dwarf Draenei BloodElf",
 SHAMAN="Orc Troll Tauren Draenei",
 DRUID="NightElf Tauren",
 DEATHKNIGHT="Human Dwarf Gnome NightElf Draenei Orc Troll Tauren Scourge BloodElf",
}
local count={WARRIOR=5,PALADIN=3,SHAMAN=3,PRIEST=0,ROGUE=0,WARLOCK=6,MAGE=3,DRUID=7,DEATHKNIGHT=3,HUNTER=5}
do
local tests,pairsTested=0,0
for c,rs in pairs(races) do
 local db=C.data[c]
 local all={}
 for _,v in ipairs(db.quests) do assert(not all[v[1]]) all[v[1]]=true end
 for r in rs:gmatch("%S+") do
  pairsTested=pairsTested+1
  for _,l in ipairs({1,4,9,10,12,16,20,30,40,50,55,60,70,71,80}) do
   if c~="DEATHKNIGHT" or l>=55 then
    o=result(c,r,l,{},{[34091]=true}); tests=tests+1
    assert(#o.pages[1]==o.quests+o.trainer+o.skills+o.start)
    local ids={} local nstart=0
    for _,v in ipairs(o.pages[1]) do
     assert(v.level<=l and v.missing)
     local key=(v.kind=="Quest" and "Q" or "S")..v.id
     assert(not ids[key],c.." "..r.." duplicate "..key)
     ids[key]=true
     if v.kind=='Quest' and v.level==1 then nstart=nstart+1 end
    end
    if c~="DEATHKNIGHT" then assert(nstart==1,c.." "..r.." start "..nstart) end
    if l==80 then assert(o.skills==count[c],c.." "..r.." incorrect skills "..o.skills) end
    o=result(c,r,l,all,{all=true}) assert(#o.pages[1]==0)
    o=result(c,r,l,nil,{all=true}) assert(o.quests==0 and #o.pages[1]==0)
    if l==80 then
     C.result=result(c,r,l,{},{}); C.window:Show()
     for idx=1,7 do
      C.select(idx)
      for j=0,C.total,8 do
       C.offset=j C.render()
       for _,b in ipairs(C.window.rows) do if b.entry then b:fire("OnEnter") b:fire("OnLeave") end end
      end
     end
     C.window:Hide()
    end
   end
  end
 end
 end
print("OK: "..pairsTested.." class/race combinations, "..tests.." level profiles x 3 states, 7 UI tabs per max-level profile")
end

-- Targeted cases: race transfers, alternative branches, multi-step prerequisites.
do
 local function mentions(text,id)
  return text:find("#"..id,1,true)
 end
 for _,x in ipairs({{"Tauren",1521,1532},{"Orc",1518,1531},{"Troll",1518,1531}}) do
  local h={[96]=true,[1527]=true}
  local function relic() return has(result("SHAMAN",x[1],30,h,{}),2,14100) end
  local z=relic()
  assert(z.status=="Dalszy etap" and mentions(z.detail,x[2]) and mentions(z.detail,x[3]))
  h[x[2]]=true
  assert(relic().status=="Dalszy etap")
  h[x[3]]=true
  assert(relic().status=="Brak wpisu")
 end
 local z=has(result("SHAMAN","Tauren",40,{[1531]=true},{}),2,14100)
 assert(mentions(z.detail,1531) and not mentions(z.detail,1532))
 no(result("SHAMAN","Orc",80,{},{}),1,1103)
 for _,x in ipairs({{4963,4975,4964},{4962,4964,4975}}) do
  local o=result("WARLOCK","Orc",60,{[x[1]]=true,[4976]=true},{})
  assert(has(o,2,x[2]).status=="Brak wpisu")
  no(o,1,x[3])
  assert(mentions(has(o,2,x[2]).detail,x[1]))
  o=result("WARLOCK","Orc",60,{}, {},{{x[1],1}})
  has(o,1,x[2]) no(o,1,x[3])
 end
 z=has(result("WARLOCK","Human",60,{}, {},{{1799,0}}),1,4962)
 assert(z.status=="Do wyboru" and mentions(z.detail,4963))
 local o=result("DEATHKNIGHT","Gnome",58,{[12720]=true,[12714]=true,[12670]=true,[12679]=true,[12687]=true,[12733]=true},{})
 assert(has(o,2,12723).status=="Dalszy etap" and mentions(has(o,2,12723).detail,12722) and mentions(has(o,2,12723).sub,12716))
 assert(mentions(has(o,2,12697).sub,12678))
 local o=result("WARRIOR","Human",80,{[1498]=true,[1682]=true},{})
 has(o,1,1665) has(o,5,1498) no(o,1,1502)
 assert(mentions(has(o,3,71).detail,1665) and not mentions(has(o,3,71).detail,1498))
 o=result("PALADIN","BloodElf",80,{[7647]=true,[1785]=true},{})
 has(o,1,34767) no(o,3,23214) assert(mentions(has(o,3,7328).detail,9685))
 o=result("PALADIN","Human",80,{}, {[33391]=true})
 assert(mentions(has(o,4,23214).sub,13819) and mentions(has(o,4,48934).detail,48932))
 o=result("PALADIN","Human",80,{}, {[33391]=true,[13819]=true,[48932]=true})
 assert(has(o,4,48934).status=="Brakuje" and has(o,4,23214).status=="Brakuje")
 o=result("PRIEST","Human",80,{}, {})
 assert(mentions(has(o,4,48074).detail,14752))
 o=result("PRIEST","Human",80,{}, {[48073]=true})
 assert(has(o,4,48074).status=="Brakuje")
 o=result("MAGE","Human",80,{}, {})
 has(o,1,10140) no(o,1,27090) assert(mentions(has(o,1,10140).detail,27090))
 o=result("DRUID","NightElf",80,{}, {[33391]=true})
 has(o,1,33943) no(o,1,40120) assert(has(o,3,40120).status=="Riding 300")
 o=result("DRUID","NightElf",80,{}, {[33391]=true,[33943]=true})
 no(o,1,33943) no(o,1,40120)
 o=result("DRUID","NightElf",80,{}, {[34091]=true,[33943]=true})
 has(o,1,40120)
 for _,id in ipairs({21084,20154}) do
  o=result("PALADIN","Human",20,{}, {[id]=true})
  no(o,1,20154) no(o,1,21084)
 end
 o=result("WARRIOR","Human",80,nil,{},{{"1719",1}})
 assert(has(o,1,1719).status=="Do oddania" and o.quests==1)
 local save=GetSpellLink
 function GetSpellLink() return "|Hspell:71|h" end
 o=result("WARRIOR","Human",80,{}, {})
 no(o,1,71)
 GetSpellLink=save
 print("OK: partial quest chains, race/faction transfers, riding, trainer requirements, duplicate ranks, spellbook fallback")
end
-- Remove exactly one skill or trainer rank at a time from otherwise complete profiles.
do
 local checked,trained,checkedQ=0,0,0
 local evaluated={}
 for c,rs in pairs(races) do
  local db=C.data[c]
  for r in rs:gmatch("%S+") do
   local profile=result(c,r,80,{},{all=true})
   local hist={}
   for _,v in ipairs(profile.pages[2]) do hist[v.id]=true end
   local complete=result(c,r,80,hist,{all=true})
   assert(#complete.pages[1]==0,c.." "..r.." selected quests inconsistent")
   for _,v in ipairs(profile.pages[2]) do
    if v.missing then
     hist[v.id]=nil
     local test=result(c,r,80,hist,{all=true})
     if v.id==4962 or v.id==4963 or v.id==7645 or v.id==7638 or v.id==7670 or v.id==8419 or v.id==8420 or v.id==1642 or v.id==1646 then
      assert(#test.pages[1]==0 and has(test,2,v.id).status=="Etap minal",c.." "..r.." late "..v.id)
     else
      assert(#test.pages[1]==1 and test.pages[1][1].id==v.id,c.." "..r.." quest "..v.id)
     end
     hist[v.id]=true
     checkedQ=checkedQ+1
    end
   end
   for _,list in ipairs({db.rewards,db.initial}) do
    for _,v in ipairs(list) do
     local pg=list==db.rewards and 3 or 6
     if row(profile,pg,v[1]) then
      local k={all=true}
      for _,id in ipairs(v[3]) do k[-id]=true end
      local test=result(c,r,80,hist,k)
      assert(#test.pages[1]==1 and test.pages[1][1].id==v[1],c.." "..r.." skill "..v[1].." got "..#test.pages[1])
      checked=checked+1
     end
    end
   end
   for _,course in ipairs(db.courses) do
    local chain=course[6]
    for j,step in ipairs(chain) do
     local k={all=true}
     local id=step[1]
     local key=c.." "..id
     local bit=C.races[r]
     if not evaluated[key] and (course[3]==0 or course[3]%(2*bit)>=bit) then
      for i=j,#chain do k[-chain[i][1]]=true end
      if id==21084 then k[-20154]=true end
      -- A higher riding tier implies the lower one.
      for tier,spell in ipairs({33388,33391,34090,34091}) do
       if id==spell then for i=tier+1,4 do k[-({33388,33391,34090,34091})[i]]=true end end
      end
      local test=result(c,r,step[2],hist,k)
      local found
      local top=j
      while chain[top+1] and chain[top+1][2]<=step[2] do top=top+1 end
      for _,x in ipairs(test.pages[4]) do
       if x.id==chain[top][1] and x.missing then
        found=top==j or x.detail:find(step[3].." (poz. "..step[2]..")",1,true)
       end
      end
      assert(found and #test.pages[1]==1,key.." ("..r..") not found or duplicated, alerts "..#test.pages[1])
      evaluated[key]=true
      trained=trained+1
     end
    end
   end
  end
 end
 assert(trained==2070,trained)
 print("OK: single omissions: "..checkedQ.." character quests, "..checked.." starting/quest abilities and "..trained.." class trainer entries")
end

-- New client session, including failures and out-of-order WoW events.
do
 class,race,level="WARRIOR","Human",80
 driver=nil
 known={all=true}
 history={[3100]=true}
 local collapsed=false
 local oldTitle=GetQuestLogTitle
 function GetQuestLogTitle(i)
  if log[i][1]=="H" then return "Warrior",nil,nil,nil,true,collapsed end
  return oldTitle(i)
 end
 log={{"H"},{1719,1}}
 local count=0
 function QueryQuestsCompleted() count=count+1 end
 function GetQuestsCompleted(t) for i in pairs(history) do t[i]=true end end
 for _,file in ipairs(files) do dofile(file) end
 local C=BystanderQuest
 event("PLAYER_LOGIN") advance(2)
 assert(count==1)
 cmd("braki")
 has(C.result,1,1719)
 assert(C.result.quests==1 and not C.result.haveHistory)
 event("QUEST_QUERY_COMPLETE")
 assert(C.result.haveHistory and not C.result.pending)
 no(C.result,1,3100)
 collapsed=true log={{"H"}}
 event("QUEST_LOG_UPDATE") advance(1)
 assert(has(C.result,1,1719).status=="Zwiniete" and not C.result.pending)
 assert(count==1)
 collapsed=false log={{"H"},{1719,1}}
 event("QUEST_LOG_UPDATE") advance(1)
 assert(has(C.result,1,1719).status=="Do oddania")
 -- Turn-in with an extra rebuild before the log debounce expires.
 log={}
 event("QUEST_FINISHED") event("QUEST_LOG_UPDATE") event("SPELLS_CHANGED")
 cmd("raport") advance(1)
 no(C.result,1,1719)
 assert(C.result.pending and has(C.result,2,1719).status=="Czekam na dane")
 advance(60) assert(count==2)
 history[1719]=true
 event("QUEST_QUERY_COMPLETE")
 no(C.result,1,1719)
 assert(not C.result.pending and has(C.result,2,1719).status=="Oddane")
 -- A previous snapshot received after a log change must not confirm an abandonment.
 log={{1665,1}} event("QUEST_LOG_UPDATE") advance(1)
 cmd("odswiez") advance(61) assert(count==3)
 log={} event("QUEST_LOG_UPDATE") advance(1)
 event("QUEST_QUERY_COMPLETE")
 assert(C.result.pending) no(C.result,1,1665)
 advance(62) assert(count==4)
 event("QUEST_QUERY_COMPLETE")
 assert(not C.result.pending and has(C.result,1,1665).missing)
 cmd("start")
 assert(C.total==4 and C.page==6 and has(C.result,6,107) and has(C.result,6,2764))
 cmd("zadania")
 for _,c in ipairs(C.result.chains) do C.open[c.key]=true end C.render()
 local before=C.total
 assert(before>16 and before%8~=0)
 for j=1,math.floor((before-1)/8) do
  C.window.next:fire("OnClick")
  assert(C.offset==j*8)
 end
 for j=math.floor((before-1)/8)-1,0,-1 do
  C.window.prev:fire("OnClick")
  assert(C.offset==j*8)
 end
 -- Invalid response does not erase the last good history. Only one automatic retry.
 function GetQuestsCompleted() error("simulated failure") end
 advance(62) cmd("odswiez") event("QUEST_QUERY_COMPLETE")
 assert(count==5 and C.result.haveHistory and has(C.result,2,1719).status=="Oddane")
 advance(62) assert(count==6)
 advance(14) advance(70) assert(count==6)
 function GetQuestsCompleted() return {} end
 cmd("odswiez") event("QUEST_QUERY_COMPLETE")
 assert(has(C.result,2,1719).status=="Oddane")
 function GetQuestsCompleted() return history end
 event("QUEST_QUERY_COMPLETE")
 assert(has(C.result,2,1719).status=="Oddane")
 QueryQuestsCompleted=nil GetQuestsCompleted=nil
 cmd("odswiez")
 assert(C.statusText():find("Klient"))
 print("OK: turn-in, abandon, stale server response, timeout, collapsed headers, invalid/missing API, page navigation")
end
-- Run with a fresh addon session. Independent checks of data, log timing,
-- re-used server tables, unexpected response formats and search filters.
do
 class,race,level="WARRIOR","Human",80
 driver=nil
 known,log={},{}
 local count=0
 local reply={["3100"]="TRUE",[1665]=1,[1719]=0}
 function QueryQuestsCompleted() count=count+1 end
 function GetQuestsCompleted() return reply end
 ClassQuestsPLChar={angle="broken"}
 for _,file in ipairs(files) do dofile(file) end
 local C=BystanderQuest
 event("PLAYER_LOGIN") advance(1.5)
 assert(ClassQuestsPLChar.angle==3.82)
 event("QUEST_QUERY_COMPLETE")
 local function quest(id) return has(C.result,2,id) end
 assert(quest(3100).status=="Oddane" and quest(1665).status=="Oddane")
 assert(quest(1719).missing)
 reply[1665]=nil
 cmd("zadania")
 assert(quest(1665).status=="Oddane")
 local function search(tab,s,n)
  cmd(tab)
  C.window.search:SetText(s)
  assert(C.total==n,tab.." "..s.." returned "..C.total.." expected "..n)
 end
 search("zadania","#1719",1)
 assert(C.window.rows[1].entry.title=="The Affray")
 search("zadania","1719",1)
 search("trener","1719",1)
 assert(C.window.rows[1].entry.title=="Recklessness")
 search("skille","#71",1)
 search("skille","71",1)
 assert(C.window.rows[1].entry.id==71)
 search("trener","#6178",1)
 search("skille","TAUNT",1)
 search("zadania","#7",0)
 log={{1719,1}} event("QUEST_LOG_UPDATE")
 assert(quest(1719).status=="Do oddania")
 event("QUEST_COMPLETE") assert(quest(1719).status=="Do oddania")
 advance(.08)
 log={} event("QUEST_LOG_UPDATE") event("QUEST_FINISHED") advance(1)
 assert(C.result.pending and not quest(1719).missing)
 assert(count==1)
 advance(61)
 assert(count==2)
 reply={[3100]=true,[1665]=true,[1719]=true}
 event("QUEST_QUERY_COMPLETE")
 assert(not C.result.pending and quest(1719).status=="Oddane")
 -- A partial/malformed list must not be interpreted as every quest missing.
 advance(62) cmd("odswiez")
 reply={1719,3100}
 event("QUEST_QUERY_COMPLETE")
 assert(quest(1719).status=="Oddane" and C.result.haveHistory)
 reply={[1719]=true,[3100]=true,[1665]=true}
 event("QUEST_QUERY_COMPLETE")
 assert(quest(1719).status=="Oddane")
 -- Unrelated quest updates do not keep the query timer alive.
 for i=1,30 do
  log={{50000+i,1}} event("QUEST_LOG_UPDATE")
  log={} event("QUEST_LOG_UPDATE")
 end
 advance(65) assert(count==3)
 -- Book interface: no optional book is reported as a mandatory quest.
 class,race,level,known="MAGE","Human",80,{all=true,[-28271]=true,[-61305]=true,[-61721]=true,[-61024]=true,[-61316]=true}
 search("inne","KSIEGA",5)
 search("inne","ksiega",5)
 search("inne","Tome of Polymorph",3)
 search("inne","44709",1)
 assert(C.window.rows[1].entry.id==61305)
 for _,id in ipairs({28271,61305,61721,61024,61316}) do
  local item=has(C.result,5,id)
  assert(item.kind=="Z ksiegi" and item.status=="Nieznana / opcja")
  no(C.result,1,id)
 end
 level=59
 cmd("inne")
 assert(has(C.result,5,28271).status=="Od poz. 60")
 known[-28271]=nil
 event("SPELLS_CHANGED") advance(1)
 assert(has(C.result,5,28271).status=="Znana")
 class,race,level,known="WARLOCK","Human",80,{}
 search("skille","9214",1)
 assert(C.window.rows[1].entry.id==1122)
 search("skille","#4213",1)
 assert(C.window.rows[1].entry.id==18540)
 assert(has(C.result,1,397).sub:find("#335",1,true))
 -- Mount-only updates should recompute quest rewards too.
 class,race,level="DEATHKNIGHT","Gnome",58
 cmd("skille") has(C.result,1,48778)
 function GetNumCompanions() return 1 end
 event("COMPANION_UPDATE") advance(1)
 no(C.result,1,48778)
 function GetNumCompanions() return 0 end
 print("OK: quick turn-ins, exact ID/rank search, optional books, mounts, malformed replies, unrelated quests")
end

do
 -- Use the original local result() harness for static class and chain checks.
 local function at(c,r,hist,b)
  return result(c,r,80,hist,{all=true},b)
 end
 local q1=has(at("WARRIOR","Human",{}),2,3100)
 assert(q1.sub:find("#783",1,true) and q1.detail:find("Kobold Camp Cleanup",1,true) and q1.detail:find("Deputy Willem",1,true))
 assert(has(at("WARRIOR","Human",{[783]=true}),2,3100).sub:find("#7",1,true))
 assert(has(at("WARRIOR","Human",{[7]=true}),2,3100).status=="Brak wpisu")
 assert(has(at("WARRIOR","Human",{},{{7,1}}),2,3100).sub:find("Do oddania",1,true))
 assert(has(at("WARRIOR","Draenei",{}),2,9289).sub:find("#9279",1,true))
 assert(has(at("WARRIOR","Human",{},{{1712,0}}),2,1712).detail:find("Bath'rah's Cauldron",1,true))
 assert(has(at("WARLOCK","Human",{[335]=true}),2,397).sub:find("#336",1,true))
 no(at("WARLOCK","Orc",{}),2,397)
 for _,p in ipairs({{"PALADIN",7643,7645},{"WARLOCK",1799,4962}}) do
  local c,id,aux=unpack(p)
  local late=at(c,"Human",{[id]=true})
  no(late,1,aux)
  assert(has(late,2,aux).status=="Etap minal")
  local active=at(c,"Human",{},{{id,1}})
  assert(has(active,1,aux).status~="Etap minal")
  local complete=at(c,"Human",{[id]=true,[aux]=true})
  assert(has(complete,2,aux).status=="Oddane")
 end
 local contexts,checked={},0
 for c,data in pairs(C.data) do
  local ids={}
  for _,v in ipairs(data.quests) do ids[v[1]]=v end
  for _,v in ipairs(data.context) do
   assert(not ids[v[1]])
   ids[v[1]]=v
   contexts[v[1]]=v[4]
   assert(#v[8]>0)
  end
  local function walk(v,stack)
   assert(not stack[v[1]],"cycle at "..v[1])
   stack[v[1]]=true
   for _,p in ipairs(v[6]) do
    local prev=assert(ids[math.abs(p)],"unknown prerequisite "..p)
    walk(prev,stack)
   end
   stack[v[1]]=nil
  end
  for _,v in ipairs(data.quests) do
   if v[5]=="main" then walk(v,{}) checked=checked+1 end
  end
 end
 local distinct=0
 for _ in pairs(contexts) do distinct=distinct+1 end
 assert(distinct==12 and checked==635,checked)
 print("OK: "..checked.." main quest chains checked for cycles/unknown IDs, "..distinct.." named external prerequisites and limited-time steps")
end
do
 local starters={Human=7,Orc=788,Troll=788,Tauren=747,Scourge=364,NightElf=456,Dwarf=179,Gnome=179,BloodElf=8325,Draenei=9280}
 local starts=0
 for c,rs in pairs(races) do
  if c~="DEATHKNIGHT" then
   for r in rs:gmatch("%S+") do
    local expected=assert(starters[r])
    local new=result(c,r,1,{},{all=true})
    assert(new.quests==1 and #new.pages[1]==1,c.." "..r)
    local quest=new.pages[1][1]
    assert(quest.detail:find("#"..expected,1,true),c.." "..r.." expected prerequisite "..expected)
    local ready=result(c,r,1,{[expected]=true},{all=true})
    assert(has(ready,2,quest.id).status=="Brak wpisu")
    starts=starts+1
   end
  end
 end
 assert(starts==52)
 print("OK: 52 level-one character profiles before and after the non-class prerequisite")
end

-- Evidence from multiple paths, including a partial default path plus an
-- already handed-in quest from a different branch on the same faction.
do
 for _,p in ipairs({
  {"WARRIOR","Human",1638,9582,71,1665},
  {"WARRIOR","Orc",1505,1819,71,1498},
  {"WARRIOR","NightElf",1684,1665,71,1683},
  {"WARLOCK","Orc",1507,1474,712,1513},
 }) do
  local h={[p[3]]=true,[p[4]]=true}
  local o=result(p[1],p[2],80,h,{[p[5]]=true})
  no(o,1,p[6])
  local function checkReward(x)
   local s=has(x,3,p[5])
   assert(s.status=="Znana" and s.detail:find("#"..p[4],1,true),p[1].." "..p[2])
  end
  checkReward(o)
  local active=result(p[1],p[2],80,{[p[4]]=true},{[p[5]]=true},{{p[3],1}})
  assert(has(active,2,p[3]).active=="Do oddania")
  checkReward(active)
 end
 local variants=0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   for _,v in ipairs(C.data[c].quests) do
    if v[10][1] then
     local test=result(c,r,80,{[v[1]]=true},{all=true})
     assert(#test.pages[3]==count[c],c.." "..r.." history lost a reward, quest "..v[1])
     variants=variants+1
    end
   end
  end
 end
 print("OK: mixed routes and "..variants.." single variant histories")
end

-- Keep only the highest acquired rank of each skill, including awards
-- obtainable earlier through a quest. Exercise every legal level.
do
 local profiles=0
 for c,rs in pairs(races) do
  local d=C.data[c]
  for r in rs:gmatch("%S+") do
   local bit=C.races[r]
   local function fits(mask) return mask==0 or mask%(2*bit)>=bit end
   for lev=c=="DEATHKNIGHT" and 55 or 1,80 do
    local h,k={},{[34091]=true}
    for _,q in ipairs(d.quests) do
     if q[2]<=lev and fits(q[3]) then
      h[q[1]]=true
      for _,id in ipairs(q[9]) do k[id]=true end
     end
    end
    for _,s in ipairs(d.initial) do k[s[1]]=true end
    for _,t in ipairs(d.courses) do
     if fits(t[3]) then
      if t[4]>0 then k[t[4]]=true end
      local top
      for _,s in ipairs(t[6]) do
       if s[2]<=lev or k[s[1]] then top=s end
      end
      if top then
       k[t[1]]=nil
       for _,s in ipairs(t[6]) do k[s[1]]=nil end
       k[top[1]]=true
      end
     end
    end
    local x=result(c,r,lev,h,k)
    local extra=x.pages[1][1]
    assert(not extra,c.." "..r.." "..lev.." unexpected "..(extra and extra.title or ""))
    profiles=profiles+1
   end
  end
 end
 local x=result("DRUID","Tauren",70,{[11001]=true},{[40120]=true,[34091]=true})
 local flight=has(x,4,33943)
 assert(flight.status=="Znana" and flight.sub:find("Znana ranga 2") and flight.detail:find("Swift Flight Form"))
 local y=result("PALADIN","Human",80,{[1788]=true},{})
 assert(has(y,4,48950).status=="Brak podstawy" and has(y,3,7328).sub:find("Quest oddany"))
 assert(profiles==4420)
 print("OK: highest ranks only for all "..profiles.." class, race and level combinations")
end

-- A real quest log can have more quests than visible non-header lines.
-- Dropping an entry while collapsed needs a server check, not an assumed turn-in.
do
 class,race,level="WARRIOR","Human",80
 driver=nil
 known,log={all=true},{}
 local count=0
 local reply={[1718]=true}
 local closed=true
 local quests={1719,8423}
 function QueryQuestsCompleted() count=count+1 end
 function GetQuestsCompleted() return reply end
 function GetNumQuestLogEntries() return closed and 1 or #quests+1,#quests end
 function GetQuestLogTitle(i)
  if i==1 then return "Warrior",nil,nil,nil,true,closed end
  return "Test",30,nil,0,false,false,1,nil,quests[i-1]
 end
 ClassQuestsPLChar={quiet=true}
 for _,f in ipairs(files) do dofile(f) end
 local C=BystanderQuest
 local function setClosed(value) closed=value event("QUEST_LOG_UPDATE") end
 local function answerServer() event("QUEST_QUERY_COMPLETE") end
 local function checkSummary(n)
  assert(#lines==n+1)
  assert(lines[#lines]:find("zadania |cffffcb83"..C.result.quests.."|r",1,true),lines[#lines])
 end
 event("PLAYER_LOGIN") advance(1.5) answerServer()
 assert(count==1 and C.statusText():find("Ukryte wpisy: 2"))
 table.remove(quests,1) event("QUEST_LOG_UPDATE")
 assert(C.result.pending)
 advance(62) assert(count==2)
 reply[1719]=true answerServer()
 assert(not C.result.pending and has(C.result,2,1719).status=="Oddane")
 setClosed(false) assert(has(C.result,2,8423).status=="Do oddania")
 setClosed(true) assert(has(C.result,2,8423).status=="Zwiniete")
 for i=1,5 do setClosed(false) setClosed(true) end
 advance(62) assert(count==2 and not C.result.pending)
 -- An abandoned quest, in a section that remains collapsed after removal.
 quests={8423,8424}
 event("QUEST_LOG_UPDATE") setClosed(false) setClosed(true)
 table.remove(quests,1) event("QUEST_LOG_UPDATE")
 assert(C.result.pending and not has(C.result,2,8423).active)
 advance(2) assert(count==3)
 answerServer()
 assert(not C.result.pending and has(C.result,1,8423).missing)
 setClosed(false)
 assert(has(C.result,2,8424).status=="Do oddania")
 setClosed(true)
 -- During the cooldown the report labels its cached result.
 local n=#lines
 cmd("raport") assert(count==3 and #lines==n+1 and lines[#lines]:find("Ostatni odczyt"))
 -- While waiting on an existing request, coalesce reports. A newly
 -- removed hidden quest must also trigger a second fresh snapshot.
 advance(62)
 n=#lines
 cmd("raport") cmd("raport")
 assert(count==4 and #lines==n)
 local prev=C.result.quests
 reply[1712]=true
 answerServer()
 assert(C.result.quests==prev-1)
 checkSummary(n)
 advance(62) cmd("odswiez") assert(count==5)
 quests={} event("QUEST_LOG_UPDATE")
 assert(C.result.pending)
 answerServer() assert(C.result.pending)
 advance(62) assert(count==6)
 reply[8424]=true answerServer()
 assert(not C.result.pending and has(C.result,2,8424).status=="Oddane")
 advance(62)
 n=#lines
 cmd("raport") assert(count==7)
 advance(13) assert(#lines==n+1 and lines[#lines]:find("poprzednia historia"))
 print("OK: collapsed log, delayed answers, switching headers, pending history, manual reports and timeout")
end

-- Compare isolated notifications from the 3.3.5 quest log and spellbook.
-- Do not deliver a generic update to mask a missing event handler.
do
 class,race,level="WARRIOR","Human",80
 driver=nil
 known={all=true,[-355]=true,[-71]=true}
 local count=0
 local completed={[1718]=true}
 function QueryQuestsCompleted() count=count+1 end
 function GetQuestsCompleted() return completed end
 local entries={}
 local hidden=0
 function GetNumQuestLogEntries()
  local total=hidden
  for _,v in ipairs(entries) do if not v.header then total=total+1 end end
  return #entries,total
 end
 function GetQuestLogTitle(i)
  local v=entries[i]
  return v.title or "Test",30,nil,0,v.header,v.closed,v.state,nil,v.id,nil
 end
 function GetQuestLink(i)
  if entries[i].link then return "|cff808080|Hquest:"..entries[i].link..":30|h[Test]|h|r" end
 end
 local tabs=0
 local loaded=false
 BOOKTYPE_SPELL="spell"
 function GetNumSpellTabs() return tabs end
 local touched={}
 function GetSpellTabInfo(i)
  if not loaded then return nil end
  -- Last two output values point at the separate highest-rank view.
  if i==1 then return "General","icon",0,2,0,1 end
  if i==2 then return "Arms","icon",2,3,1,1 end
  if i==3 then return "Fury","icon",5,0,2,0 end
  if i==4 then return "Protection","icon",5,2,2,1 end
  error("unknown tab")
 end
 function GetSpellLink(slot,book)
  assert(book==BOOKTYPE_SPELL and slot>=1 and slot<=7)
  touched[slot]=true
  if slot==1 then return nil,"trade" end
  if slot==2 then return "|Htrade:123|h[Skill]|h" end
  if slot==7 then return "|cff71d5ff|Hspell:71|h[Defensive Stance]|h|r" end
  return "|Hspell:78|h[Heroic Strike]|h"
 end
 ClassQuestsPLChar={quiet=true}
 for _,f in ipairs(files) do dofile(f) end
 local C=BystanderQuest
 local function post(e,arg)
  assert(driver.events[e],"not registered: "..e)
  driver:fire("OnEvent",e,arg)
 end
 local function quest(id) return has(C.result,2,id) end
 post("PLAYER_LOGIN") advance(1.5) post("QUEST_QUERY_COMPLETE")
 assert(count==1 and not C.result.haveSpells)
 assert(has(C.result,3,355).status=="Nieznany" and not row(C.result,1,355))
 assert(has(C.result,3,2458).status=="Znana")
 tabs=4
 post("SPELLS_CHANGED") advance(1)
 assert(not C.result.haveSpells and C.result.skills==0 and C.result.start==0 and C.result.trainer==0)
 loaded=true
 post("LEARNED_SPELL_IN_TAB",4) advance(1)
 assert(C.result.haveSpells and C.result.skills==1)
 for i=1,7 do assert(touched[i],"missed full-rank spellbook slot "..i) end
 no(C.result,1,71)
 has(C.result,1,355)
 cmd("skille")
 known[-355]=nil
 post("LEARNED_SPELL_IN_TAB",4) advance(1)
 assert(has(C.result,3,355).status=="Znana" and C.result.skills==0)
 cmd("zadania")
 local head={title="Warrior",header=true}
 local other={title="Other",header=true}
 local a,b={id=0,link=1719},{id=8423}
 entries={head,a}
 post("QUEST_ACCEPTED",2)
 assert(quest(1719).status=="W toku")
 a.state=1
 post("UNIT_QUEST_LOG_CHANGED","party1")
 assert(quest(1719).status=="W toku")
 post("UNIT_QUEST_LOG_CHANGED","player")
 assert(quest(1719).status=="Do oddania")
 a.state=-1 post("QUEST_WATCH_UPDATE",2)
 assert(quest(1719).status=="Nieudane")
 -- Test a notification delivered just before the objective flag is written.
 a.state=1 advance(.5) assert(quest(1719).status=="Do oddania")
 post("QUEST_ACCEPTED",3)
 entries={head,a,b,other}
 advance(.5)
 assert(quest(8423).status=="W toku")
 head.closed=true
 hidden=2
 entries={head,other}
 post("QUEST_LOG_UPDATE")
 assert(quest(1719).status=="Zwiniete" and not C.result.pending)
 hidden=1
 entries={head,other,{id=40000}}
 post("QUEST_LOG_UPDATE")
 assert(C.result.pending and not quest(1719).active)
 advance(62) assert(count==2)
 completed[1719]=true post("QUEST_QUERY_COMPLETE")
 assert(quest(1719).status=="Oddane" and not C.result.pending)
 head.closed=false hidden=0 entries={head,b,other,{id=40000}}
 post("QUEST_LOG_UPDATE")
 assert(quest(8423).status=="W toku" and not C.result.pending)
 advance(65) assert(count==2)
 b.state=1 post("PLAYER_ENTERING_WORLD") advance(.7)
 assert(quest(8423).status=="Do oddania" and count==2)
 print("OK: 3.3.5a events, full spellbook offsets, late data, same-size log swaps, entering world")
end

-- Compare reports with the visible, filtered rows. Test a repeatable quest
-- and a single missing ability that can be acquired by two different routes.
do
 local C,requests
 function GetNumQuestLogEntries() return #log,#log end
 function GetQuestLogTitle(i) return "Test",30,nil,0,false,false,log[i][2],nil,log[i][1] end
 function GetNumSpellTabs() return 1 end
 function GetSpellTabInfo() return "Test","",0,1 end
 function GetSpellLink() return "|Hspell:123456|h" end
 function QueryQuestsCompleted() requests=requests+1 end
 function GetQuestsCompleted(t) for i in pairs(history) do t[i]=true end return t end
 local function fresh()
  driver=nil requests=0 ClassQuestsPLChar={quiet=true}
  for _,f in ipairs(files) do dofile(f) end
  C=BystanderQuest
  event("PLAYER_LOGIN") advance(1.5)
  event("QUEST_QUERY_COMPLETE") cmd("braki")
 end
 local function verifyReport()
  local function numbers(s)
   return s:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):lower():match("zadania (%d+).-skille (%d+).-u trenera (%d+)")
  end
  local q,s,t=numbers(lines[#lines])
  local a,b,d=numbers(C.window.summary.text)
  assert(q and a and q==a and s==b and t==d,lines[#lines].." != "..C.window.summary.text)
  local nq,ns,ids=0,0,{}
  for _,row in ipairs(C.result.pages[1]) do
   if row.kind=="Quest" then nq=nq+1 else
    assert(not ids[row.id],row.id)
    ids[row.id]=true ns=ns+1
   end
  end
  assert(nq==tonumber(q) and ns==tonumber(s) and tonumber(t)<=ns)
  local function filtered(page)
   C.select(page)
   C.window.flag:fire("OnClick")
   if page~=2 then return C.total end
   for _,c in ipairs(C.result.chains) do C.open[c.key]=true end
   local n=0
   for _,v in ipairs(C.treeLines(C.result,2,true)) do if v.step then n=n+1 end end
   C.open={}
   return n
  end
  assert(filtered(2)==nq and filtered(4)==tonumber(t))
  assert(filtered(3)==C.result.skills and filtered(6)==C.result.start)
  C.select(1) assert(C.total==nq+ns)
 end
 class,race,level="WARRIOR","Human",80
 known,history,log={all=true,[-20252]=true},{},{{1712,0},{1714,1}}
 for _,v in ipairs(BystanderQuest.data.WARRIOR.quests) do
  if v[5]=="main" and v[1]~=1712 and v[1]~=1713 and v[1]~=1792 then history[v[1]]=true end
 end
 fresh()
 cmd("raport") verifyReport()
 assert(C.result.atTrainer==1 and C.result.abilities==1 and C.result.quests==3)
 has(C.result,2,1714) no(C.result,1,1714)
 -- A report requested during cooldown must be delivered once, also in quiet mode.
 log={} event("QUEST_LOG_UPDATE")
 local before=#lines
 cmd("raport") cmd("raport")
 assert(#lines==before+1 and lines[#lines]:find("po potwierdzeniu"))
 history[1712]=true known[-20252]=nil
 advance(62) assert(requests==2)
 event("QUEST_QUERY_COMPLETE")
 assert(#lines==before+2 and C.result.quests==2 and C.result.abilities==0)
 verifyReport()
 -- The response to a query begun before a log change is not conclusive.
 log={{1713,1}} event("QUEST_LOG_UPDATE")
 advance(62) before=#lines cmd("raport")
 assert(requests==3 and #lines==before)
 log={} event("QUEST_LOG_UPDATE") event("QUEST_QUERY_COMPLETE")
 assert(C.result.pending and #lines==before)
 advance(62) assert(requests==4)
 history[1713]=true event("QUEST_QUERY_COMPLETE")
 assert(not C.result.pending and #lines==before+1 and C.result.quests==1)
 verifyReport()
 -- Abandonment and timeout must each settle the report exactly once.
 log={{1792,0}} event("QUEST_LOG_UPDATE")
 log={} event("QUEST_LOG_UPDATE") cmd("raport") before=#lines
 advance(62) event("QUEST_QUERY_COMPLETE")
 assert(#lines==before+1 and has(C.result,1,1792).missing)
 verifyReport()
 log={{1792,1}} event("QUEST_LOG_UPDATE")
 log={} event("QUEST_LOG_UPDATE") cmd("raport") before=#lines
 advance(62) advance(13)
 assert(lines[before+1]:find("Brak odpowiedzi") and lines[before+1]:find("?",1,true))
 print("OK: repeatable quests, shared trainer abilities, delayed reports, abandonment, stale snapshot, timeout")
 -- Deterministic mixes of earned rewards, ranks and partial histories.
 local runs=0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   class,race=c,r
   local db=BystanderQuest.data[c]
   for j=1,10 do
    level=(c=="DEATHKNIGHT") and 55+math.floor(25*(j-1)/9) or 8*j
    known,history,log={},{[424242]=true},{}
    for _,v in ipairs(db.quests) do
     if v[2]<=level and (v[1]*13+j)%7<4 then history[v[1]]=true end
    end
    for _,list in ipairs({db.initial,db.rewards}) do
     for _,v in ipairs(list) do if (v[1]+j)%3==0 then known[v[1]]=true end end
    end
    for _,course in ipairs(db.courses) do
     for _,s in ipairs(course[6]) do
      if s[2]<=level and (s[1]*7+j)%11<6 then known[s[1]]=true end
     end
    end
    if j%2==0 then known[34091]=true end
    fresh() cmd("raport") verifyReport()
    runs=runs+1
   end
  end
 end
 assert(runs==620)
 print("OK: window totals, filtered lists and chat match on "..runs.." mixed profiles")
end
-- Shared quests are optional and have class, faction and race variants.
do
 local series={24545,24743,24547,24749,24756,24757,24548,24912,24549,24748}
 local tests,steps=0,0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   local profile=result(c,r,80,{},{all=true})
   local function extra(id,expected)
    local v=profile.questRows[id]
    assert((v~=nil)==expected,c.." "..r.." #"..id)
    if expected then
     assert(not v.missing and has(profile,5,id)==v)
     no(profile,2,id)
    end
   end
   local dk=c=="DEATHKNIGHT"
   local ally=side()=="Alliance"
   extra(13408,ally and not dk) extra(13409,not ally and not dk)
   extra(13410,ally and dk) extra(13411,not ally and dk)
   extra(11010,c~="DRUID") extra(11102,c=="DRUID")
   extra(13104,not dk) extra(13105,dk)
   extra(8381,c=="MAGE" or c=="WARLOCK")
   local caster=c=="PRIEST" or c=="SHAMAN" or c=="DRUID"
   local purification=ally and (caster and 24595 or 24553) or
      r=="BloodElf" and (caster and 24596 or 24594) or (caster and 24598 or 24564)
   local victory=ally and (caster and 24795 or 24796) or
      r=="BloodElf" and (caster and 24798 or 24800) or (caster and 24799 or 24801)
   for _,id in ipairs({24553,24564,24594,24595,24596,24598,24795,24796,24798,24799,24800,24801}) do
    extra(id,id==purification or id==victory)
   end
   assert(profile.questRows[purification].status~="Archiwalne")
   assert(profile.questRows[victory].detail:find("#"..purification,1,true))
   local icc=c=="WARRIOR" or c=="PALADIN" or dk
   for _,id in ipairs(series) do extra(id,icc) end
   C.result=profile C.window:Show() C.select(5) C.window.search:SetText("shadowmourne")
   assert(C.total==(icc and 16 or 0))
   if icc then
    local h={}
    for i,id in ipairs(series) do
     local live=result(c,r,80,h,{all=true},{{id,1}})
     assert(has(live,5,id).status=="Do oddania" and has(live,2,id).active)
     assert(live.quests==profile.quests and live.abilities==profile.abilities)
     C.result=live C.select(5) C.window.search:SetText("Shadowmourne")
     assert(C.total==16)
     local pos=0
     for _,v in ipairs(live.pages[5]) do
      if v.chainStep then
       pos=pos+1
       assert(v.id==series[pos] and v.chainStep==pos)
      end
     end
     assert(pos==10)
     h[id]=true
     local after=result(c,r,80,h,{all=true})
     assert(has(after,5,id).status=="Oddane" and after.quests==profile.quests)
     if series[i+1] then assert(has(after,5,series[i+1]).status=="Brak wpisu") end
     steps=steps+1
    end
    local low=result(c,r,79,{},{all=true})
    assert(has(low,5,24545).status=="Od poz. 80")
   end
   if c=="ROGUE" then
    local id=ally and 2359 or 2478
    for _,k in ipairs({{},{[9513]=true}}) do
     local t=result(c,r,20,{[id]=true},k)
     assert(has(t,2,id).detail:find("Thistle Tea",1,true))
     local sub=has(t,5,9513)
     assert(sub.status==(k[9513] and "Znana" or "Sprawdz Cooking") and not sub.canMark==not not k[9513])
     assert(sub.detail:find("#"..id,1,true))
     no(t,1,9513)
     C.result=t C.select(5) C.window.search:SetText("#18160")
     assert(C.total==1 and C.window.rows[1].entry==sub)
     assert(C.window.rows[1].check.shown==not k[9513])
     C.window.search:SetText("")
     local boxes,offset=0,nil
     repeat
      offset=C.offset
      for _,b in ipairs(C.window.rows) do if b.shown and b.check.shown then boxes=boxes+1 assert(b.entry==sub) end end
      C.window.next:fire("OnClick")
     until C.offset==offset
     assert(boxes==(k[9513] and 0 or 1),boxes)
    end
   else no(profile,5,9513) end
   tests=tests+1
  end
 end
 assert(tests==62 and steps==230)
 print("OK: "..tests.." shared quest profiles, "..steps.." Shadowmourne turn-ins, Quel'Delar branches, rogue recipe")
end
-- Item-gated quests and book turn-ins required by server conditions.
do
 local paths,profiles,changes=0,0,0
 for _,p in ipairs({
  {"Human",1642,6775,"Duthorian Rall",{1642,1643,1644,1780,1781,1786,1787,1788}},
  {"Dwarf",1646,6916,"Tiza Battleforge",{1646,1647,1648,1778,1779,1783,1784,1785}}
 }) do
  local r,book,item,npc,chain=unpack(p)
  local function at(l,h,b) return result("PALADIN",r,l,h,{},b) end
  no(at(11,{}),1,book)
  local unknown=at(12,nil)
  assert(has(unknown,2,book).status=="Bez danych")
  no(unknown,1,book)
  local o=at(12,{})
  assert(has(o,1,book).giver:find(npc,1,true))
  assert(has(o,1,book).giver:find("#"..item,1,true))
  assert(has(o,3,7328).giver:find(npc,1,true))
  assert(has(o,2,book+1).status=="Dalszy etap")
  local v=at(12,{},{{book,1}})
  assert(has(v,1,book).status=="Do oddania" and has(v,3,7328).sub:find("#"..book,1,true))
  local h={}
  for i,id in ipairs(chain) do
   local before=at(12,h)
   assert(has(before,1,id).status=="Brak wpisu")
   assert(has(before,3,7328).sub:match("#(%d+)")==tostring(id))
   h[id]=true
   local after=at(12,h)
   assert(after.quests==before.quests-1 and has(after,2,id).status=="Oddane")
   changes=changes+1
  end
  assert(has(at(12,h),3,7328).sub:find("Quest oddany",1,true))
  assert(has(result("PALADIN",r,12,h,{[7328]=true}),3,7328).status=="Znana")
  assert(has(at(20,{}),1,1649).giver:find("#6776",1,true))
  paths=paths+1
 end
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   local function maxLevel(h,b) return result(c,r,80,h,{all=true},b) end
   local o=maxLevel({})
   local allowed=c=="PALADIN" or c=="PRIEST" or c=="SHAMAN" or c=="DRUID"
   local legacy=c=="PALADIN" or c=="WARRIOR"
   for _,id in ipairs({7507,7508,7509}) do
    if legacy then assert(has(o,5,id).status=="Archiwalne") else assert(not o.tracked[id]) end
    no(o,1,id)
   end
   for _,id in ipairs({1642,1646}) do
    assert((o.questRows[id]~=nil)==(c=="PALADIN" and ((r=="Human" and id==1642) or (r=="Dwarf" and id==1646))))
   end
   C.result=o C.window:Show() C.select(5) C.window.search:SetText("Val'anyr")
   assert(C.total==(allowed and 2 or 0),c.." "..r.." matches "..C.total)
   if allowed then
    assert(has(o,5,13622).detail:find("#45039",1,true))
    assert(has(o,5,13629).sub:find("#13622",1,true))
    local low=result(c,r,79,{},{all=true})
    assert(has(low,5,13622).status=="Od poz. 80")
    local h={}
    for _,id in ipairs({13622,13629}) do
     local live=maxLevel(h,{{id,1}})
     assert(has(live,5,id).status=="Do oddania" and has(live,2,id).active)
     assert(o.quests==live.quests and o.abilities==live.abilities)
     no(live,1,id)
     h[id]=true
     local done=maxLevel(h)
     assert(has(done,5,id).status=="Oddane" and o.quests==done.quests)
     if id==13622 then assert(has(done,5,13629).status=="Brak wpisu") end
     changes=changes+1
    end
   else
    assert(not o.tracked[13622] and not o.tracked[13629])
   end
   profiles=profiles+1
  end
 end
 assert(profiles==62 and paths==2 and changes==50)
 print("OK: "..profiles.." profiles, two Tome of Divinity routes, "..changes.." turn-ins including both Val'anyr quests; archive filter")
end
-- Two alternative prerequisites can be stored in NextQuestID on the starters.
do
 local paths,alts=0,0
 for _,cfg in ipairs({{"PALADIN",60,7638,7670,7637},{"WARLOCK",50,8419,8420,8421}}) do
  local c,lv,a,b,follow=unpack(cfg)
  for r in races[c]:gmatch("%S+") do
   local function at(l,h,log) return result(c,r,l,h,{all=true},log) end
   local start=at(lv,{})
   if c=="PALADIN" and r=="BloodElf" then
    assert(not start.questRows[a] and not start.questRows[b] and not start.questRows[follow])
   else
    local low=at(lv-1,{})
    no(low,1,a) no(low,1,b) no(low,1,follow)
    local empty=at(lv,nil)
    no(empty,1,a) no(empty,1,b) no(empty,1,follow)
    local choice=row(start,1,a) or row(start,1,b)
    assert(choice and choice.status=="Do wyboru" and not (row(start,1,a) and row(start,1,b)))
    local step=has(start,1,follow)
    assert(step.status=="Dalszy etap" and step.sub:find("#"..a,1,true) and step.sub:find("#"..b,1,true))
    C.result=start C.window:Show() C.select(1)
    for _,id in ipairs({a,b}) do
     C.window.search:SetText("#"..id)
     assert(C.total==1 and C.window.rows[1].entry==choice)
     local other=id==a and b or a
     local live=at(lv,{},{{id,1}})
     assert(has(live,1,id).active=="Do oddania" and has(live,2,follow).sub:find("#"..id,1,true))
     no(live,1,other)
     assert(live.quests==start.quests)
     local waiting=C.audit({}, {}, {[id]=true})
     assert(has(waiting,2,id).status=="Czekam na dane" and has(waiting,2,follow).sub:find("#"..id,1,true))
     no(waiting,1,a) no(waiting,1,b)
     local done=at(lv,{[id]=true})
     assert(has(done,2,id).status=="Oddane" and has(done,1,follow).status=="Brak wpisu")
     assert(done.quests==start.quests-1)
     no(done,1,a) no(done,1,b)
     local late=at(lv,{[follow]=true})
     no(late,1,a) no(late,1,b)
     assert(late.quests==start.quests-2)
     paths=paths+1
    end
   end
  end
 end
 local default={Orc=1839,Troll=1839,Tauren=1840,Scourge=1841}
 for r in races.WARRIOR:gmatch("%S+") do
  local base=result("WARRIOR",r,20,{[1848]=true},{all=true})
  for id=1839,1841 do
   if not default[r] then assert(not base.questRows[id]) else
    local p=default[r]==id and 2 or 5
    local v=has(base,p,id)
    assert(not v.missing and has(base,2,1842+2*(id-1839)).detail:find("#"..id,1,true))
    no(base,1,id)
    local active=result("WARRIOR",r,20,{[1848]=true},{all=true},{{id,0}})
    assert(has(active,2,id).status=="W toku")
    local done=result("WARRIOR",r,20,{[1848]=true,[id]=true},{all=true})
    assert(has(done,p,id).status=="Oddane" and done.quests==base.quests)
    if p==5 then alts=alts+1 end
   end
  end
 end
 assert(paths==16 and alts==8)
 print("OK: "..paths.." alternative starts, exact IDs, waiting for history, turn-in; "..alts.." non-default Horde warrior cases")
end
-- Both unresolved shard paths share a row. A chosen path must stop
-- matching the other path's numbers, even while history is pending.
do
 local checks=0
 local function find(o,p,id,primary)
  C.result=o C.window:Show() C.select(p)
  for _,prefix in ipairs({"","#"}) do
   C.window.search:SetText(prefix..id)
   local first=C.window.rows[1].entry
   assert(C.total==(primary and 1 or 0) and (not primary or first and first.id==primary),
    race.." page "..p.." search "..prefix..id.." got "..C.total)
   checks=checks+1
  end
 end
 for r in races.WARLOCK:gmatch("%S+") do
  local function at(l,h,b) return result("WARLOCK",r,l,h,{all=true},b) end
  local open=at(35,{},{{1799,0}})
  local low=at(34,{})
  local late=at(80,{[1799]=true,[4976]=true})
  for _,pair in ipairs({{4962,4963},{4964,4975}}) do
   for _,id in ipairs(pair) do
    for p=1,2 do find(open,p,id,pair[1]) end
    find(low,1,id,nil)
    find(late,2,id,pair[1]==4964 and 4964 or id==4962 and 4962 or nil)
   end
  end
  assert(has(late,2,4964).status=="Sprawdz wariant")
  for _,path in ipairs({{4962,4964,4963,4975},{4963,4975,4962,4964}}) do
   local shard,orb,other,opposite=unpack(path)
   local active=at(35,{},{{1799,0},{shard,0}})
   local pending=C.audit({},{[1799]="W toku"},{[shard]=true})
   local chosen=at(80,{[shard]=true,[1799]=true,[4976]=true})
   local done=at(80,{[shard]=true,[1799]=true,[4976]=true,[orb]=true})
   for _,o in ipairs({active,pending,chosen,done}) do
    for p=1,2 do
     find(o,p,other,nil) find(o,p,opposite,nil)
     find(o,p,shard,(p==2 or o==active) and shard or nil)
     find(o,p,orb,(p==2 or o~=done) and orb or nil)
    end
   end
   assert(has(done,2,orb).status=="Oddane" and active.quests==open.quests)
  end
 end
 C.window.search:SetText("")
 print("OK: "..checks.." numeric lookups, 5 warlock races, both shard and orb paths before and after selection")
end
-- Only the axe is class-restricted. The five hand-ins are independent.
do
 local icc={WARRIOR=true,PALADIN=true,DEATHKNIGHT=true}
 local inputs={51315,51317,51318,51319,51321,51320}
 local rewards={51316,52200,52251,52201,52253,52252}
 local profiles,changes,lookups,subsets=0,0,0,0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   local function at(l,h,b) return result(c,r,l,h,{all=true,[-73313]=true},b) end
   local initial=at(80,{})
   if not icc[c] then
    for id=24914,24919 do assert(not initial.tracked[id]) end
   else
    profiles=profiles+1
    local low=at(79,{})
    local late=at(80,{[24748]=true})
    local active=at(80,{},{{24748,0}})
    local missingHistory=at(80,nil)
    assert(has(active,5,24748).detail:find("#51315",1,true))
    assert(has(late,5,24914).status=="Brak wpisu")
    assert(has(active,5,24914).status=="Brak wpisu")
    C.result=initial C.window:Show() C.select(5)
    local function find(k,id)
     C.window.search:SetText("#"..k)
     assert(C.total==1 and C.window.rows[1].entry==has(initial,5,id),c.." "..r.." #"..k.." expected "..id.." got "..C.total)
     lookups=lookups+1
    end
    for i=1,6 do
     local id=24913+i
     assert(has(low,5,id).status=="Od poz. 80")
     assert(has(missingHistory,5,id).status=="Bez danych")
     local x=has(initial,5,id)
     assert(x.status==(i==1 and "Brak wpisu" or "Dalszy etap") and not x.missing)
     assert(initial.pages[5][#initial.pages[5]-6+i].id==id)
     no(initial,1,id) no(initial,2,id)
     find(id,id) find(inputs[i],id) find(rewards[i],id)
     if id==24915 then
      find(73313,id)
      assert(x.detail:find("sprawdz liste wierzchowcow",1,true))
      local owned=result(c,r,80,{},{all=true})
      assert(has(owned,5,id).detail:find("znany wierzchowiec",1,true))
      assert(owned.abilities==initial.abilities and owned.quests==initial.quests)
     end
     local h=i==1 and {} or {[24914]=true}
     local live=at(80,h,{{id,1}})
     assert(has(live,5,id).status=="Do oddania" and has(live,2,id).active)
     no(live,1,id)
     local waiting=C.audit(h,{},{[id]=true})
     assert(has(waiting,5,id).status=="Czekam na dane")
     h[id]=true
     local done=at(80,h)
     assert(has(done,5,id).status=="Oddane" and done.quests==initial.quests and done.abilities==initial.abilities)
     changes=changes+1
    end
    for mask=0,31 do
     local h={[24914]=true}
     for i=0,4 do if math.floor(mask/2^i)%2==1 then h[24915+i]=true end end
     local o=at(80,h)
     assert(o.quests==initial.quests and o.abilities==initial.abilities)
     for id=24915,24919 do
      assert(has(o,5,id).status==(h[id] and "Oddane" or "Brak wpisu"))
      no(o,1,id)
     end
     subsets=subsets+1
    end
   end
  end
 end
 C.window.search:SetText("")
 assert(profiles==23 and changes==138 and lookups==437 and subsets==736)
 print("OK: Sealed Chest on "..profiles.." profiles, "..changes.." turn-ins, "..lookups.." exact ID searches, "..subsets.." independent combinations")
end
-- Two trainers can start the same Air Totem step for a Horde shaman.
-- Both should be discoverable before a choice, and only one afterwards.
do
 local paths,lookups,profiles=0,0,0
 local names={[1531]="Searn Firewarder",[1532]="Xanis Flameweaver"}
 local function search(o,p,text,expected)
  C.result=o C.window:Show() C.select(p)
  C.window.search:SetText(text)
  local n=0
  for _,b in ipairs(C.window.rows) do
   if b.entry and b.entry.title=="Call of Air" then
    n=n+1
    assert(b.entry.id==expected,race.." unexpected "..b.entry.id.." for "..text)
   end
  end
  assert(n==(expected and 1 or 0),race.." page "..p.." missing "..text)
  if text:match("^#?%d+$") then assert(C.total==n) end
  lookups=lookups+1
 end
 local function find(o,p,id,primary)
  for _,key in ipairs({tostring(id),"#"..id,names[id]}) do search(o,p,key,primary) end
 end
 for r in races.SHAMAN:gmatch("%S+") do
  local h={[96]=true,[1527]=true,[r=="Tauren" and 1521 or 1518]=true}
  local function at(l,hist,b) return result("SHAMAN",r,l,hist,{all=true},b) end
  local base=at(30,h)
  profiles=profiles+1
  if r=="Draenei" then
   assert(not base.questRows[1531] and not base.questRows[1532])
   assert(has(base,2,9554).title=="Call of Air" and not base.questRows[14100])
   for id=1531,1532 do search(base,2,"#"..id,nil) end
  else
   local primary=r=="Tauren" and 1532 or 1531
   local choice=has(base,1,primary)
   local follow=has(base,2,14100)
   for id=1531,1532 do
    local other=3063-id
    for p=1,2 do find(base,p,id,primary) end
    find(at(29,h),1,id,nil)
    find(at(30,nil),1,id,nil)
    assert(follow.sub:find("#"..id,1,true) and follow.detail:find("#"..id,1,true))
    local current=at(30,h,{{id,1}})
    assert(has(current,1,id).status=="Do oddania" and current.quests==base.quests)
    local pending=C.audit(h,{},{[id]=true})
    assert(has(pending,2,id).status=="Czekam na dane" and C.counts(pending)=="?")
    local abandoned=at(30,h)
    h[id]=true
    local done=at(80,h)
    local done30=at(30,h)
    h[id]=nil
    assert(done30.quests==base.quests-1 and done30.abilities==base.abilities)
    assert(has(done,2,id).status=="Oddane" and has(done,2,14100).status=="Brak wpisu")
    assert(has(done,2,14100).detail:find("#"..id,1,true) and not has(done,2,14100).detail:find("#"..other,1,true))
    for _,o in ipairs({current,pending,done}) do
     for p=1,2 do
      find(o,p,id,(p==2 or o==current) and id or nil)
      find(o,p,other,nil)
     end
    end
    find(abandoned,1,id,primary) find(abandoned,1,other,primary)
    paths=paths+1
   end
   assert(choice.status=="Do wyboru" and choice.ids==tostring(3063-primary))
  end
 end
 C.window.search:SetText("")
 assert(profiles==4 and paths==6)
 print("OK: Call of Air on "..profiles.." shaman profiles, "..paths.." choices, "..lookups.." lookups")
end
-- Only one level 10 main option is valid at once. 1860 is not a turn-in
-- for the exclusive group, whereas 1861 itself is.
do
 local ids={1861,1880,9595}
 local function check(o,expected,description)
  local count=0
  for _,id in ipairs(ids) do
   if row(o,1,id) then
    count=count+1
    assert(id==expected,description.." unexpected "..id)
   end
  end
  assert(count==(expected and 1 or 0),description.." expected "..tostring(expected))
 end
 local tests=0
 for r in races.MAGE:gmatch("%S+") do
  local default=({Human=1861,Gnome=1880,Draenei=9595})[r]
  for _,lv in ipairs({9,10,11,80}) do
   local target=lv>=10 and default or nil
   local function at(h,log) return result("MAGE",r,lv,h,{all=true},log) end
   local base=at({})
   check(base,target,r.." base")
   local done=at({[1860]=true})
   check(done,target,r.." referral")
   assert(base.quests==done.quests and base.abilities==done.abilities)
   local mirror=at({[1861]=true})
   check(mirror,nil,r.." done")
   if default then
    assert(has(mirror,2,1861).status=="Oddane" and mirror.quests==base.quests-(target and 1 or 0))
    assert(has(at({[1860]=true,[1861]=true}),2,1861).done)
    local referral=at({},{{1860,1}})
    assert(has(referral,2,1860).status=="Do oddania")
    check(referral,target,r.." active referral")
    check(C.audit({},{},{[1860]=true}),target,r.." waiting on referral")
    local active=at({},{{1861,1}})
    check(active,1861,r.." active")
    local pending=C.audit({},{},{[1861]=true})
    check(pending,nil,r.." pending")
    assert(has(pending,2,1861).status=="Czekam na dane")
    for _,id in ipairs({1880,9595}) do
     local other=at({[1860]=true,[id]=true})
     assert(has(other,2,id).status=="Oddane")
     check(other,nil,r.." chosen "..id)
    end
   else
    assert(mirror.quests==base.quests and has(mirror,5,1861).status=="Oddane")
    assert(not base.questRows[1860] and not base.questRows[1861])
   end
   tests=tests+1
  end
 end
 print("OK: "..tests.." mage profiles including #1860 active, pending and done, exclusive choices and old faction")
end
-- Active or pending breadcrumb quests must not override actual progress in
-- either faction's exclusive mage level 10 series. Also check after transfer.
do
 local total,wrong,crossed=0,0,0
 for r in races.MAGE:gmatch("%S+") do
  local base=result("MAGE",r,10,{},{all=true})
  local alliance=side()=="Alliance"
  local mains=alliance and {1861,1880,9595} or {1882,1884,9402}
  local leads=alliance and {1860,1879} or {1881,1883}
  for _,q in ipairs(mains) do
   for _,lead in ipairs(leads) do
    for _,state in ipairs({"W toku","Czekam na dane","Oddane"}) do
     for _,intro in ipairs({"W toku","Czekam na dane","Oddane"}) do
      local knownQuests,active,waiting={},{},{}
      local function set(id,s)
       if s=="W toku" then active[id]=s
       elseif s=="Oddane" then knownQuests[id]=true
       else waiting[id]=true end
      end
      set(q,state) set(lead,intro)
      local o=C.audit(knownQuests,active,waiting)
      local good=row(o,2,q) and row(o,2,q).status==state
      for _,alt in ipairs(mains) do
       if alt~=q and row(o,1,alt) then good=false end
      end
      if state=="W toku" and not row(o,1,q) then good=false end
      if intro=="W toku" then assert(has(o,2,lead).active) end
      for _,id in ipairs({9403,9404}) do
       if (row(o,1,id)~=nil)~=(q==9402) then good=false end
      end
      if not good then
       wrong=wrong+1
       if wrong<=5 then print(r,q,state,lead,intro) end
      end
      total=total+1
     end
    end
   end
  end
  for _,lead in ipairs(alliance and {1881,1883} or {1860,1879}) do
   local o=C.audit({},{[lead]="W toku"},{})
   assert(has(o,2,lead).active)
   for _,alt in ipairs(mains) do assert((row(o,1,alt)~=nil)==(row(base,1,alt)~=nil)) end
   crossed=crossed+1
  end
 end
 print("Mage combinations",total,"mismatches",wrong,"opposite faction active leads",crossed)
 assert(wrong==0 and total==324 and crossed==12)
end
-- New entries must never add a mandatory quest.
do
 local sets,turned,dk,frames=0,0,0,0
 local last={PRIEST=9257,DRUID=9269,MAGE=9270,WARLOCK=9271}
 local function find(o,text,count,id)
  C.result=o C.window:Show() C.select(5) C.window.search:SetText(text) C.render()
  assert(C.total==count,class.." "..race.." "..text.." "..C.total.." vs "..count)
  if id then assert(C.window.rows[1].entry==has(o,5,id)) end
 end
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   local function at(l,h,b) return result(c,r,l,h,{all=true},b) end
   local o=at(80,{})
   if c=="DEATHKNIGHT" then
    find(o,"T0.5",0)
    local qid=12781
    for _,text in ipairs({"#12781","39713","Welcome!","Ebon Hold Gift Voucher","Siouxsie"}) do find(o,text,1,qid) end
    no(o,1,qid) no(o,2,qid)
    assert(has(at(55,nil),5,qid).status=="Bez danych")
    local live=at(55,{},{{qid,1}})
    assert(has(live,5,qid).status=="Do oddania" and has(live,2,qid).active)
    no(live,1,qid)
    local wait=C.audit({},{},{[qid]=true})
    assert(has(wait,5,qid).status=="Czekam na dane")
    local done=at(80,{[qid]=true})
    assert(has(done,5,qid).status=="Oddane" and done.quests==o.quests and done.completed==o.completed)
    dk=dk+1
   else
    no(o,5,12781)
    local ids={}
    local low=at(57,{})
    for _,z in ipairs(o.pages[5]) do
     if z.setStep then
      ids[#ids+1]=z.id
      assert(z.setStep==#ids and has(low,5,z.id).status=="Od poz. 58" and not z.missing)
     end
    end
    assert(#ids==29 and ids[2]==(side()=="Alliance" and 8922 or 8923))
    assert(ids[16]==9015 and ids[19]==8961 and ids[22]==8970 and ids[25]==8994)
    find(o,"T0.5",29,ids[1])
    find(o,"Dungeon Set 2",29,ids[1])
    local h={}
    for i,id in ipairs(ids) do
     local live=at(80,h,{{id,1}})
     local z=has(live,5,id)
     assert(z.active and z.status=="Do oddania" and has(live,2,id).active)
     if i>1 then assert(z.detail:find("#"..ids[i-1],1,true),c.." "..id) end
     if i<#ids then assert(z.detail:find("#"..ids[i+1],1,true),c.." "..id) end
     no(live,1,id)
     h[id]=true
     local done=at(80,h)
     assert(has(done,5,id).status=="Oddane" and done.completed==o.completed and done.quests==o.quests and done.abilities==o.abilities)
     if ids[i+1] then assert(has(done,5,ids[i+1]).status=="Brak wpisu",c.." "..r.." "..ids[i+1]) end
     turned=turned+1
    end
    sets=sets+1
   end
   if last[c] then
    find(o,"Atiesh",3)
    find(o,"#22726",1,9250) find(o,"#22727",1,9250)
    for _,id in ipairs({9250,9251,last[c]}) do
     local z=has(o,5,id)
     assert(z.status=="Archiwalne" and not z.missing)
     assert(has(at(80,{[id]=true}),5,id).status=="Oddane")
     no(o,1,id)
    end
    assert(has(o,5,9251).detail:find("#"..last[c],1,true))
    frames=frames+1
   else
    no(o,5,9250) no(o,5,9251)
   end
  end
 end
 C.window.search:SetText("")
 assert(dk==10 and sets==52 and turned==1508 and frames==20)
 print("OK: 10 DK voucher profiles, 20 Atiesh profiles, 52 Dungeon Set 2 paths, 1508 turn-ins")
end
-- Only a main quest selects an exclusive route conclusively. A separate
-- referral in the log must not hide that route or invent a second one.
do
 local total,wrong=0,0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   local d=C.data[c]
   class,race,level,known,log=c,r,80,{all=true},{}
   local function eligible(v) return v[3]==0 or math.floor(v[3]/C.races[r])%2==1 end
   for _,lead in ipairs(d.quests) do
    local branch=lead[10]
    if lead[5]=="lead" and branch[1] and eligible(lead) then
     for _,q in ipairs(d.quests) do
      if q[10][1]==branch[1] and q[10][2]~=branch[2] and q[5]=="main" and eligible(q) then
       for _,primary in ipairs({"W toku","Czekam na dane","Oddane"}) do
        for _,optional in ipairs({"W toku","Czekam na dane","Oddane"}) do
         local h,b,p={},{},{}
         local function add(id,stage)
          if stage=="Oddane" then h[id]=true elseif stage=="W toku" then b[id]=stage else p[id]=true end
         end
         add(q[1],primary)
         local orig=C.audit(h,b,p)
         add(lead[1],optional)
         local updated=C.audit(h,b,p)
         local mismatch=false
         for _,v in ipairs(d.quests) do
          if v[5]=="main" then
           local x,y=orig.questRows[v[1]],updated.questRows[v[1]]
           if (x==nil)~=(y==nil) or (x and y and (x.missing~=y.missing or x.status~=y.status)) then mismatch=true end
          end
         end
         if optional=="W toku" then assert(has(updated,2,lead[1]).active) end
         if mismatch then
          wrong=wrong+1
          if wrong<=3 then print(c,r,q[1],primary,lead[1],optional) end
         end
         total=total+1
        end
       end
      end
     end
    end
   end
  end
 end
 print("Mixed referrals and main quests",total,"unexpected route changes",wrong)
 assert(total>0 and wrong==0)
end
-- Independently remove one automatic ability at a time. Rogue Dual Wield
-- also has a trainer entry, but must count once across both sources.
do
 local added={WARRIOR={107}, PALADIN={107}, SHAMAN={107}, ROGUE={674},DEATHKNIGHT={674,3127,49410,59879,59921,61455}}
 local tests,profiles=0,0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   local first=c=="DEATHKNIGHT" and 55 or 1
   local ids=added[c] or {}
   local o=result(c,r,first,{},{all=true})
   assert(o.start==0 and o.abilities==0)
   C.result=o C.window:Show() C.select(6)
   C.window.search:SetText("pasywna") C.render()
   assert(C.total==#ids,c.." "..C.total)
   C.window.search:SetText("")
   profiles=profiles+1
   for _,id in ipairs(ids) do
    assert(has(o,6,id).status=="Znana")
    for _,lv in ipairs(c=="ROGUE" and {1,9,10,80} or {first,80}) do
     local a=result(c,r,lv,{},{all=true,[-id]=true})
     assert(a.abilities==1 and a.start==1 and a.skills==0,c.." "..lv.." "..id.." got "..a.abilities)
     local z=has(a,6,id)
     assert(z.missing and z.level==first and z.status=="Brakuje" and has(a,1,id)==z)
     assert(a.atTrainer==((c=="ROGUE" and lv>=10) and 1 or 0))
     if c=="ROGUE" and lv>=10 then assert(has(a,4,id).detail:find("od poziomu 1",1,true)) end
     tests=tests+1
    end
   end
  end
 end
 assert(profiles==62 and tests==186)
 print("OK: start passive filters",profiles,"individual missing checks",tests)
end
do
 local orig=GetSpellInfo
 C.window:Show()
 for _,r in ipairs({"Tauren","NightElf"}) do
  for _,id in ipairs({9634,40120}) do
   local expected=id==9634 and "Dire Bear Form" or "Swift Flight Form"
   local function check(label)
    local o=result("DRUID",r,80,{},{all=true})
    local z=has(o,4,id)
    assert(z.title==label and z.detail:find(label,1,true))
    C.result=o C.select(4) C.window.search:SetText(label) C.render()
    assert(C.total==1 and C.window.rows[1].entry==z)
    C.window.search:SetText("")
   end
   GetSpellInfo=function(n) if n~=id then return orig(n) end end
   check(expected)
   GetSpellInfo=function(n) if n==id then return "Localized "..id end return orig(n) end
   check("Localized "..id)
   GetSpellInfo=orig
  end
 end
 print("OK: 8 local and fallback rank name tests for druids")
end
-- Wands and Thrown supply active attacks. A different Shoot spell cannot
-- satisfy the wand attack. Check spellbook fallback and the empty login state.
do
 local classSpell={WARRIOR=2764,ROGUE=2764,PRIEST=5019,MAGE=5019,WARLOCK=5019}
 local origLink,origTab=GetSpellLink,GetSpellTabInfo
 local profiles,attacks,leads=0,0,0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   profiles=profiles+1
   local id=classSpell[c]
   local a=result(c,r,c=="DEATHKNIGHT" and 55 or 1,{},{all=true})
   for _,s in ipairs({2764,3018,5019}) do
    if id~=s then no(a,6,s) end
   end
   if id then
    assert(has(a,6,id).status=="Znana")
    for _,lv in ipairs({1,80}) do
     local k={all=true,[-id]=true}
     GetSpellTabInfo=function() return "General","",0,1 end
     GetSpellLink=function() return "|Hspell:3018|h[Shoot]|h" end
     local b=result(c,r,lv,nil,k)
     assert(b.start==1 and b.skills==0 and b.abilities==1 and has(b,1,id)==has(b,6,id))
     C.result=b C.window:Show() C.select(6)
     for _,word in ipairs({"#"..id,id==5019 and "wands" or "thrown"}) do
      C.window.search:SetText(word) C.render()
      assert(C.total==1 and C.window.rows[1].entry.id==id,c.." "..word)
     end
     GetSpellTabInfo=function() return "General","",0,0 end
     local noData=result(c,r,lv,{},k)
     assert(not noData.haveSpells and noData.start==0 and has(noData,6,id).status=="Nieznany")
     GetSpellTabInfo=function() return "General","",0,1 end
     GetSpellLink=function() return "|Hspell:"..id.."|h[Test]|h" end
     local restored=result(c,r,lv,{},k)
     assert(has(restored,6,id).status=="Znana" and restored.abilities==0)
     GetSpellLink,GetSpellTabInfo=origLink,origTab
     attacks=attacks+1
    end
   end
   for _,v in ipairs(C.data[c].quests) do
    local i=v[1]
    if v[5]=="lead" and (v[3]==0 or math.floor(v[3]/C.races[r])%2==1) then
     for _,stage in ipairs({0,1,-1}) do
      local b=result(c,r,80,{},{all=true},{{i,stage}})
      local z=has(b,2,i)
      assert(z.missing and z==has(b,1,i) and z.detail:find("Aktywne wprowadzenie",1,true))
      assert(not z.detail:find("Poza licznikiem",1,true))
      leads=leads+1
     end
     local done=result(c,r,80,{[i]=true},{all=true})
     assert(not done.questRows[i].missing and done.questRows[i].status=="Oddane")
    end
   end
  end
 end
 C.window.search:SetText("")
 print("OK: profiles, ranged attack scenarios, active lead states",profiles,attacks,leads)
 assert(profiles==62 and attacks==70 and leads==678)
end
-- Walk both directions on every main-quest link supported by a character.
do
 local edges,distinct,profiles=0,{},0
 local function entry(o,id) return o.questRows[id] end
 local function link(z,i) return z.detail:find("#"..i.."%f[%D]") end
 local function check(o,d,i)
  local v=o.tracked[i]
  for _,p in ipairs(v[6]) do
   local z=entry(o,p)
   if p>0 and z and o.tracked[p][5]=="main" and z.status~="Inna sciezka" and entry(o,i).status~="Inna sciezka" then
    assert(link(z,i),class.." "..race.." #"..p.." missing #"..i.." "..z.detail)
    assert(link(entry(o,i),p),class.." "..race.." #"..i.." missing prev #"..p)
    distinct[p.."/"..i]=true edges=edges+1
   end
  end
 end
 for c,rs in pairs(races) do
  local d=C.data[c]
  for r in rs:gmatch("%S+") do
   local a=result(c,r,80,{},{all=true})
   for _,q in ipairs(d.quests) do
    if q[5]=="main" and entry(a,q[1]) then
     check(a,d,q[1])
     if q[10][1] or q[7]~=0 then
      local alt=result(c,r,80,{[q[1]]=true},{all=true})
      for _,t in ipairs(d.quests) do
       if t[5]=="main" and entry(alt,t[1]) then check(alt,d,t[1]) end
      end
     end
    end
   end
   if c=="ROGUE" and side()=="Horde" then
    local b=result(c,r,10,{[1885]=true},{all=true})
    assert(link(entry(b,1885),14420) and not link(entry(b,1885),1886))
    assert(has(b,5,1886).status=="Archiwalne" and has(b,1,14420).missing)
    local prev=1885
    for _,n in ipairs({14420,14419,14421,14418}) do
     assert(link(entry(b,prev),n)) prev=n
    end
   elseif c=="DEATHKNIGHT" then
    local dsc=entry(a,12738).detail
    local number=0
    for _,z in ipairs(d.quests) do
     if z[4]=="A Special Surprise" and link(entry(a,12738),z[1]) then
      assert(C.races[r]==z[3],r.." "..dsc)
      number=number+1
     end
    end
    assert(number==1 and link(has(a,4,53341),12619) and link(has(a,4,53343),12619))
   elseif c=="WARRIOR" then
    assert(link(entry(a,1719),1791))
   end
   profiles=profiles+1
  end
 end
 local n=0 for _ in pairs(distinct) do n=n+1 end
 print("OK: both directions of quest links",profiles,edges,n)
 assert(profiles==62 and edges==10189 and n==382,edges.." "..n)
end
-- Two flight ranks in the same family. The level for the Swift quest
-- differs from the trainer. Absence of both forms still means one alert.
do
 local total,lookups=0,0
 for _,r in ipairs({"NightElf","Tauren"}) do
  for _,l in ipairs({59,60,69,70,71,80}) do
   for _,ride in ipairs({0,150,225,300}) do
    for _,rank in ipairs({0,1,2}) do
     for _,h in ipairs({false,{},{[11001]=true}}) do
      local k={all=true,[-33943]=rank~=1,[-40120]=rank~=2,[-33391]=ride~=150,[-34090]=ride~=225,[-34091]=ride~=300}
      local a=result("DRUID",r,l,h or nil,k)
      local trainer=rank==0 and l>=60 and ride>=150 or rank==1 and l>=71 and ride>=300
      local quest=l>=70 and ride>=300 and rank<2
      local n=(quest or trainer) and 1 or 0
      -- Every riding rank below the tier owes its own trainer visit.
      local expert=(l>=40 and ride<150 and 1 or 0)+(l>=60 and ride<225 and 1 or 0)+(l>=70 and ride<300 and 1 or 0)
      assert(a.abilities==n+expert and a.atTrainer==(trainer and 1 or 0)+expert and a.skills==(quest and 1 or 0),
        r.." "..l.." "..ride.." "..rank.." "..a.abilities)
      if quest then
       local z=has(a,1,40120)
       assert(z==has(a,3,40120))
       if trainer and l==70 then
        local low=has(a,4,33943)
        assert(z.detail:find("#33943",1,true) and z.detail:find("Flight Form",1,true) and low.missing)
        no(a,1,33943)
        C.result=a C.window:Show() C.select(1)
        for _,id in ipairs({33943,40120}) do
         C.window.search:SetText("#"..id)
         assert(C.total==1 and C.window.rows[1].entry==z)
         lookups=lookups+1
        end
       end
      elseif trainer then has(a,1,33943) end
      total=total+1
     end
    end
   end
  end
 end
 C.window.search:SetText("")
 print("OK: flight forms, riding, levels and history",total,"shared ID lookups",lookups)
 assert(total==432 and lookups==12)
end
-- Names shown in spell tooltips must be searchable, including NPCs
-- at the reward step and the currently suggested earlier step.
do
 local names,states=0,0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   for _,h in ipairs({false,{}}) do
    local a=result(c,r,80,h or nil,{[34091]=true})
    C.result=a C.window:Show() C.select(3)
    for _,s in ipairs(a.pages[3]) do
     local npc=s.giver:match("^(.-)  ") or s.giver:match("^[^\n]+")
     npc=npc:match("^(.-)\n") or npc
     C.window.search:SetText(npc)
     local found=false
     for _,button in ipairs(C.window.rows) do if button.entry==s then found=true end end
     assert(found,c.." "..r.." "..s.id.." "..npc)
     names=names+1
    end
    states=states+1
   end
  end
 end
 for r in races.WARRIOR:gmatch("%S+") do
  for _,h in ipairs({false,{},{[1718]=true}}) do
   C.result=result("WARRIOR",r,30,h or nil,{all=true,[-2458]=true,[-20252]=true})
   C.select(3) C.window.search:SetText("klannoc")
   assert(C.total==2)
   local ids={}
   for _,b in ipairs(C.window.rows) do if b.entry then ids[b.entry.id]=true end end
   assert(ids[2458] and ids[20252])
  end
 end
 C.window.search:SetText("")
 print("OK: NPC searches",names,"profile states",states,"Klannoc searches",27)
 assert(states==124 and names==392)
end
-- Pending queries must not make unrelated, inferred or future quests
-- appear in the missing count. Stay on a visible step also before login data.
do
 local total,arcs,profiles=0,{},0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   local base=result(c,r,80,nil,{all=true})
   local prevs={}
   for _,q in ipairs(C.data[c].quests) do
    if q[5]=="main" and base.questRows[q[1]] and base.questRows[q[1]].status=="Bez danych" then
     for _,p in ipairs(q[6]) do
      if p>0 and base.tracked[p] and base.tracked[p][5]=="main" and base.questRows[p] and base.questRows[p].status=="Bez danych" then
       prevs[p]=prevs[p] or {}
       table.insert(prevs[p],q[1])
      end
     end
    end
   end
   for p,targets in pairs(prevs) do
    for _,stage in ipairs({"W toku","Do oddania","Czekam na dane"}) do
     local wait=stage=="Czekam na dane"
     local a=C.audit(nil,wait and {} or {[p]=stage},wait and {[p]=true} or {})
     assert(a.quests==(wait and 0 or 1) and C.counts(a)=="?" and not a.haveHistory)
     for _,i in ipairs(targets) do
      local z=a.questRows[i]
      assert(z.status=="Bez danych" and not z.missing and z.sub:find("#"..p.."%f[%D]"),
       c.." "..r.." "..p.." to "..i.." "..z.sub)
      total=total+1 arcs[p.."/"..i]=true
     end
    end
   end
   profiles=profiles+1
  end
 end
 -- Non-default alternatives. For the Infernal path select the shard
 -- before checking the later prerequisite of the same hand-in.
 for r in races.WARLOCK:gmatch("%S+") do
  class,race,level,known,log="WARLOCK",r,80,{all=true},{}
  for _,pair in ipairs({{4976,4975},{4963,4975},{8420,8421}}) do
   local p,i=unpack(pair)
   for _,stage in ipairs({"W toku","Do oddania","Czekam na dane"}) do
    local wait=stage=="Czekam na dane"
    local l=wait and {} or {[p]=stage}
    if p==4976 then l[4963]="W toku" end
    local a=C.audit(nil,l,wait and {[p]=true} or {})
    local z=has(a,2,i)
    assert(z.status=="Bez danych" and not z.missing and z.sub:find("#"..p.."%f[%D]"),i.." "..p.." "..z.sub)
    assert(C.counts(a)=="?" and not a.haveHistory)
    total=total+1 arcs[p.."/"..i]=true
   end
  end
 end
 local count=0 for _ in pairs(arcs) do count=count+1 end
 local a=result("WARRIOR","Human",30,nil,{all=true,[-2458]=true,[-20252]=true},{{1718,1}})
 for _,id in ipairs({2458,20252}) do assert(has(a,3,id).sub:find("Do oddania / The Islander  #1718",1,true)) end
 assert(has(a,2,1719).status=="Bez danych" and a.quests==1)
 local b=result("WARRIOR","Human",30,nil,{all=true,[-2458]=true})
 assert(not has(b,3,2458).sub:find("1718",1,true) and b.quests==0)
 print("OK: incomplete history",profiles,total,count)
 assert(profiles==62 and total==4146 and count==382)
end
-- AzerothCore checks spell_required separately from trainer_spell.
-- Only the listed base spells require forms, not every feral ability.
do
 local groups={
  [5487]={99,779,5209,5211,5229,22842,33745,62600},
  [768]={1079,1082,1822,1850,5215,5217,5221,5225,6785,8998,9005,20719,22568,22570,52610,62078},
 }
 local courses={}
 for _,v in ipairs(C.data.DRUID.courses) do courses[v[1]]=v[6] end
 local checks,forms,book,links=0,0,0,0
 local orig=GetNumSpellTabs
 for _,r in ipairs({"NightElf","Tauren"}) do
  for need,abilities in pairs(groups) do
   local bear=need==5487
   local name=bear and "Bear Form" or "Cat Form"
   local first=r=="Tauren" and 5922 or 5921
   local final=r=="Tauren" and 6002 or 6001
   for _,id in ipairs(abilities) do
    local chain=courses[id]
    assert(chain[1][6]==need and chain[1][3]==1)
    local min=chain[1][2]
    local last=chain[#chain][1]
    local before=result("DRUID",r,min-1,{}, {})
    local future=has(before,4,id)
    assert(not future.missing and future.status=="Od poz. "..min)
    no(before,1,id)
    for _,step in ipairs(chain) do
     local a=result("DRUID",r,step[2],{}, {})
     local v=has(a,4,step[1])
     assert(v==has(a,1,step[1]) and v.status=="Warunek nauki",r.." "..step[1])
     assert(v.sub=="Najpierw "..name.." #"..need and v.detail:find(name.." #"..need,1,true))
     if bear then
      assert(v.detail:find("Moonglade  #"..first,1,true))
      local b=result("DRUID",r,step[2],nil,{})
      assert(has(b,4,step[1]).detail:find("Body and Heart  #"..final,1,true))
      links=links+2
     end
     local b=result("DRUID",r,step[2],{}, {[need]=true})
     local w=has(b,4,step[1])
     assert(w.missing and w.status=="Brakuje" and not w.sub:find("Najpierw"))
     if bear then
      local dire=result("DRUID",r,80,{}, {[9634]=true})
      assert(has(dire,4,last).status=="Brakuje" and not has(dire,3,5487).missing)
     end
     local learned=result("DRUID",r,step[2],{}, {[need]=true,[step[1]]=true})
     assert(has(learned,4,step[1]).status=="Znana")
     no(learned,1,step[1])
     checks=checks+1
    end
    GetNumSpellTabs=function() return 0 end
    local empty=result("DRUID",r,80,{}, {})
    assert(not empty.haveSpells and has(empty,4,last).status=="Nieznany" and not has(empty,4,last).missing)
    no(empty,1,last)
    GetNumSpellTabs=orig
    book=book+1
    forms=forms+1
   end
  end
 end
 print("OK: form requirements, rank cases, missing book, quest hints",forms,checks,book,links)
 assert(forms==48 and book==48)
end
-- Only the client knows the localized name. Keep the rank and numeric ID.
do
 local info=GetSpellInfo
 local names={[5487]="Forme d'ours",[768]="Forme de f\195\169lin",[339]="Sarments"}
 GetSpellInfo=function(id)
  if names[id] then return names[id],"","icon" end
  return info(id)
 end
 local a=result("DRUID","Tauren",80,{}, {})
 for n,expected in pairs({[48562]="Forme d'ours #5487",[48574]="Forme de f\195\169lin #768",[53312]="Sarments (ranga 1) #339"}) do
  local t=has(a,4,n)
  assert(t.sub=="Najpierw "..expected and t.detail:find(expected,1,true))
 end
 GetSpellInfo=info
 print("OK: 3 localized requirements with rank and ID")
end
-- Next quests can be in BreadcrumbForQuestId alone or come from a book.
do
 local added={[2205]=2206,[2241]=2242,[2260]=2281,[2298]=2281,[1715]=1688,[2996]=1801,[3001]=1801,
  [1793]=1649,[1794]=1649,[2997]=1646,[2999]=1646,[3000]=1646,[2998]=1642,[3681]=1642}
 local function ref(text,id) return text and text:find("#"..id.."%f[%D]") end
 local ends,links,states,forward,back,affected,confirmed=0,0,0,0,0,0,0
 for c,rs in pairs(races) do
  for _,v in ipairs(C.data[c].quests) do
   if v[5]=="lead" then
    local i,n=v[1],v[11]
    local npc=assert(C.introEnd[i])
    ends=ends+1
    if n>0 then links=links+1 end
    if added[i] then assert(n==added[i]) affected=affected+1 end
    for r in rs:gmatch("%S+") do
     local a=result(c,r,80,{},{})
     if a.questRows[i] then
      local item=a.questRows[i]
      assert(not item.missing and item.detail:find(npc,1,true))
      local b=result(c,r,80,{[i]=true},{})
      assert(b.questRows[i].done and not b.questRows[i].missing)
      confirmed=confirmed+1
      for _,stage in ipairs({"W toku","Do oddania","Czekam na dane"}) do
       for _,h in ipairs({false,{}}) do
        local wait=stage=="Czekam na dane"
        local x=C.audit(h or nil,wait and {} or {[i]=stage},wait and {[i]=true} or {})
        states=states+1
        local lead=x.questRows[i]
        assert(lead and lead.status==stage and (not not lead.missing)==not wait,c.." "..r.." "..i.." "..stage)
        if not h then assert(x.quests==(wait and 0 or 1) and C.counts(x)=="?") end
        if not wait then assert(lead.sub:find(npc,1,true)) end
        if n>0 and x.questRows[n] and x.questRows[n].status~="Inna sciezka" then
         local target=x.questRows[n]
         assert(ref(lead.detail,n),c.." "..r.." "..i.." forward "..n)
         forward=forward+1
         assert(ref(target.sub,i),c.." "..r.." "..i.." backward "..n.." "..target.sub)
         if not h then assert(not target.missing and target.status=="Bez danych") end
         back=back+1
        end
       end
      end
     end
    end
   end
  end
 end
 print("Intro NPCs, targets, states, forward, back, added, profile pairs",ends,links,states,forward,back,affected,confirmed)
 assert(ends==101 and links==98 and affected==14 and forward==back and forward>1000)
end
-- Active quest introductions and their recipients are independent of spell knowledge.
do
 local armor,warlock,others=0,0,0
 for r in races.WARRIOR:gmatch("%S+") do
  local base=result("WARRIOR",r,20,{},{})
  if side()=="Alliance" then
   for _,n in ipairs({1705,1708,1710}) do
    local x=result("WARRIOR",r,20,{[1701]=true},{})
    local z=has(x,2,n)
    assert(z.status=="Brak wpisu" and not z.sub:find("#1782",1,true))
    assert(z.detail:find("#1701",1,true) and z.detail:find("#1782",1,true))
    assert(has(x,2,1701).detail:find("#"..n,1,true))
    local y=result("WARRIOR",r,20,{}, {},{{1701,1}})
    assert(has(y,2,n).sub:find("#1701",1,true))
    armor=armor+1
   end
  else
   for intro=1839,1841 do
    local n=1842+2*(intro-1839)
    local x=result("WARRIOR",r,20,{[1838]=true},{})
    assert(has(x,2,n).sub:find("#"..intro,1,true) and has(x,2,n).status=="Dalszy etap")
    local y=result("WARRIOR",r,20,{[1838]=true},{},{{intro,1}})
    assert(has(y,2,n).sub:find("#"..intro,1,true) and has(y,2,n).sub:find("Do oddania"))
    local z=result("WARRIOR",r,20,{[1838]=true,[intro]=true},{})
    assert(has(z,2,n).status=="Brak wpisu" and not has(z,2,n).sub:find("#1848"))
    armor=armor+1
   end
  end
 end
 for r in races.WARLOCK:gmatch("%S+") do
  local base=result("WARLOCK",r,30,{}, {})
  local ids=side()=="Alliance" and {1798} or {2996,3001}
  local first=side()=="Alliance" and 1758 or 1801
  for _,id in ipairs(ids) do
   for _,h in ipairs({false,{}}) do
    for _,state in ipairs({"W toku","Do oddania","Nieudane","Czekam na dane"}) do
     local live=state~="Czekam na dane"
     local x=C.audit(h or nil,live and {[id]=state} or {},live and {} or {[id]=true})
     local a=has(x,3,691)
     assert(a.missing and a.sub:find("#"..id,1,true) and x.skills==base.skills)
     if live and state~="Nieudane" then
      assert(a.giver:find("Strahad Farsan",1,true) and a.sub:find(state,1,true))
     end
     if state=="Nieudane" then assert(not a.giver:find("Strahad Farsan",1,true)) end
     if not h then assert(x.quests==(live and 1 or 0)) end
     local done=result("WARLOCK",r,30,{[id]=true},{})
     assert(has(done,3,691).sub:find("#"..first,1,true))
     local later=result("WARLOCK",r,30,{}, {},{{first,1},{id,1}})
     assert(has(later,3,691).sub:find("#"..first,1,true))
     warlock=warlock+1
    end
   end
  end
 end
 for _,t in ipairs({{"PALADIN","Human",2998,7328},{"PALADIN","Dwarf",3000,7328},
   {"DRUID","Tauren",5926,18960},{"DRUID","NightElf",5923,5487},
   {"HUNTER","Dwarf",6074,1515},{"WARLOCK","Gnome",1715,697}}) do
  local c,r,id,skill=unpack(t)
  for _,h in ipairs({false,{}}) do
   local x=result(c,r,80,h or nil,{},{{id,1}})
   local v=has(x,3,skill)
   assert(v.sub:find("#"..id,1,true) and v.giver==C.introEnd[id],c.." "..r.." "..id.." "..v.sub)
   others=others+1
  end
 end
 print("Armor branches, Felhunter, other spell paths",armor,warlock,others)
 assert(armor==27 and warlock==64 and others==12)
end

-- Exercise the displayed list and the search index, including entries 9-11.
do
 C.window:Show()
 local n=0
 for _,t in ipairs({
  {"SHAMAN","Draenei",8410,"Haromm",false,5},
  {"SHAMAN","Orc",8410,"Haromm",true},
  {"DRUID","NightElf",9063,"Jannos Lighthoof",false},
  {"DRUID","Tauren",9063,"Jannos Lighthoof",true},
  {"DRUID","Tauren",9063,"Golhine the Hooded",false},
  {"DRUID","NightElf",9063,"Golhine the Hooded",true},
  {"WARLOCK","Human",7562,"Greshka",false},
  {"WARLOCK","Orc",7562,"Greshka",true},
  {"WARLOCK","Gnome",8419,"Kartosh",false},
  {"WARLOCK","Orc",8419,"Kartosh",true,11},
  {"HUNTER","Draenei",9757,"Acteon",true,9},
  {"PRIEST","Draenei",8254,"Caedmos",true,10},
  {"PRIEST","Draenei",8254,"Fallat",true},
  {"WARLOCK","Orc",8419,"Talionia",true},
  {"WARLOCK","BloodElf",8419,"Zanien",true},
  {"WARLOCK","Scourge",8419,"Babagaya Shadowcleft",true},
  {"WARLOCK","Human",8419,"Babagaya Shadowcleft",true},
 }) do
  local c,r,id,name,expect,count=unpack(t)
  local o=result(c,r,80,{},{})
  C.result=o C.select(2) C.window.search:SetText(name)
  local found=false
  for _,b in ipairs(C.window.rows) do if b.entry and b.entry.id==id then found=true end end
  local v=has(o,2,id)
  assert(found==expect and (not not v.giver:find(name,1,true))==expect,r.." "..name)
  if count then assert(select(2,v.giver:gsub("\n",""))+1==count) end
  if id==7562 then
   local spell=has(o,3,23161)
   assert((not not spell.giver:find(name,1,true))==expect)
   assert(spell.giver:find("Matero Zeshuwal",1,true))
  end
  if c=="SHAMAN" and r=="Draenei" then assert(v.sub:find("Sulaa",1,true)) end
  n=n+1
 end
 C.window.search:SetText("")
 print("Quest giver faction, search and long lists",n)
end
do
 local tests=0
 local function check(c,r,id,h,b,p,expected)
  class,race,level,known,log=c,r,80,{},{}
  local o=C.audit(h,b or {},p or {})
  local v=assert(o.questRows[id])
  assert(v.status==expected,r.." #"..id.." "..v.status.." expected "..expected)
  assert(not v.missing and not row(o,1,id))
  assert(v.detail:find(C.questNotes[id],1,true))
  tests=tests+1
 end
 local function pal(r,id,h,b,p,e) check("PALADIN",r,id,h,b,p,e) end
 for _,v in ipairs({{"Dwarf",1789,1779,1783},{"Human",1790,1781,1786}}) do
  local r,id,a,b=unpack(v)
  pal(r,id,nil,nil,nil,"Bez danych")
  pal(r,id,{},nil,nil,"Dalszy etap")
  pal(r,id,{[a]=true},nil,nil,"Powtarzalne")
  pal(r,id,{[a]=true},{[b]="W toku"},nil,"Powtarzalne")
  pal(r,id,{[a]=true},{[b]="Do oddania"},nil,"Powtarzalne")
  pal(r,id,{},nil,{[a]=true},"Czekam na dane")
  pal(r,id,{[a]=true},nil,{[b]=true},"Czekam na dane")
  pal(r,id,{[b]=true},nil,nil,"Etap minal")
  pal(r,id,{[b]=true},{[id]="W toku"},nil,"W toku")
  pal(r,id,{[id]=true,[b]=true},nil,nil,"Oddane")
 end
 pal("Human",1641,{},nil,nil,"Powtarzalne")
 pal("Human",1641,{},nil,{[1642]=true},"Czekam na dane")
 pal("Human",1641,{},{[1642]="Do oddania"},nil,"Ksiega uzyta")
 pal("Human",1641,{[1642]=true},nil,nil,"Etap minal")
 pal("Dwarf",1645,{},nil,nil,"Dalszy etap")
 for _,intro in ipairs({2997,2999,3000}) do
  pal("Dwarf",1645,{},nil,{[intro]=true},"Czekam na dane")
  pal("Dwarf",1645,{[intro]=true},nil,nil,"Powtarzalne")
 end
 for _,v in ipairs({{"Orc",1463,1517,1518},{"Troll",1463,1517,1518},{"Tauren",1462,1520,1521}}) do
  local r,id,a,b=unpack(v)
  check("SHAMAN",r,id,{},{[a]="W toku"},nil,"Powtarzalne")
  check("SHAMAN",r,id,{},{[b]="Do oddania"},nil,"Etap minal")
  check("SHAMAN",r,id,{[b]=true},nil,nil,"Etap minal")
  check("SHAMAN",r,id,{},nil,{[b]=true},"Czekam na dane")
 end
 C.window:Show()
 local n=0
 for r in races.DEATHKNIGHT:gmatch("%S+") do
  local o=result("DEATHKNIGHT",r,58,{},{});C.result=o C.select(2)
  C.window.search:SetText("punkty talentow")
  assert(C.total==23,r.." talent results "..C.total)
  local sum,choice=0,0
  for _,v in ipairs(o.pages[2]) do
   local p=v.detail:match("Punkty talentow / (%d+)")
   if p then
    sum=sum+tonumber(p)
    if v.title=="A Special Surprise" then choice=choice+1 end
   end
  end
  assert(sum==46 and choice==1)
  assert(has(o,2,12687).detail:find("Punkty talentow / 2",1,true))
  assert(has(o,3,48778))
  n=n+1
 end
 local w=result("WARRIOR","Human",80,{},{})
 C.result=w C.select(5) C.window.search:SetText("Zandalar Tribe")
 assert(C.total==5)
 for i,label in ipairs({"Friendly","Honored","Revered","Exalted"}) do
  assert(has(w,5,8040+i).detail:find(label,1,true))
 end
 assert(has(w,5,24545).detail:find("The Ashen Verdict",1,true))
 local rogue=result("ROGUE","Orc",80,{},{})
 assert(has(rogue,5,6701).detail:find("tylko Neutral",1,true))
 C.window.search:SetText("")
 print("Repeatable helpers, DK paths, points per path",tests,n,46)
end
do
 local a=result("ROGUE","Orc",23,{},{})
 assert(has(a,5,6701).status=="Od poz. 24")
 assert(has(result("ROGUE","Orc",24,nil,{}),5,6701).status=="Bez danych")
 assert(has(result("ROGUE","Orc",24,{},{}),5,6701).status=="Powtarzalne")
end
-- Order matters. Knowing an intermediate rank of Roots or a Blessing can
-- open several ranks at the trainer and still leave a later one blocked.
do
 local profiles,cases,partial,blocked,ready,done=0,0,0,0,0,0
 for _,sample in ipairs({
  {"PALADIN",{25782,25916,27141,48933,48934},{52,60,70,73,79},{19838,25291,27140,48931,48932}},
  {"PALADIN",{25894,25918,27143,48937,48938},{54,60,65,71,77},{19854,25290,27142,48935,48936}},
  {"DRUID",{16689,16810,16811,16812,16813,17329,27009,53312},{10,18,28,38,48,58,68,78},{339,1062,5195,5196,9852,9853,26989,53308}}
 }) do
  local c,sp,lv,req=unpack(sample)
  for r in races[c]:gmatch("%S+") do
   profiles=profiles+1
   for cap=1,#sp do
    for learned=0,cap do
     for base=learned,cap do
      local k={}
      if base>0 then k[req[base]]=true end
      if learned>0 then k[sp[learned]]=true end
      local o=result(c,r,lv[cap],{},k)
      local t=has(o,4,sp[cap])
      assert(t.missing==(learned<cap))
      if t.missing then assert(has(o,1,sp[cap])==t) end
      if learned==cap then
       done=done+1 assert(t.status=="Znana")
      elseif base==learned then
       blocked=blocked+1
       assert(t.status=="Warunek nauki" and t.sub:find("#"..req[learned+1],1,true))
      else
       assert(t.status==(learned>0 and "Nowa ranga" or "Brakuje"))
       if base<cap then
        partial=partial+1
        local range=base==learned+1 and "ranga "..base or "rangi "..(learned+1).."-"..base
        assert(t.sub:find("Teraz "..range,1,true) and t.sub:find("od rangi "..(base+1),1,true))
        assert(t.detail:find("#"..req[base+1],1,true) and t.search:find("#"..req[base+1],1,true))
       else
        ready=ready+1 assert(not t.sub:find("dodatkowy wymog",1,true))
       end
      end
      cases=cases+1
     end
    end
   end
  end
 end
 assert(profiles==10 and cases==partial+blocked+ready+done)
 print("Trainer rank series, cases, partly available, blocked, open, known",profiles,cases,partial,blocked,ready,done)
end
-- Session tests for loss of one known quest while other entries remain
-- collapsed. Keep incomplete history replies separate from abandonment.
do
 local C=BystanderQuest
 local closed,jobs,reply,requests
 function GetNumQuestLogEntries() return closed and 1 or #jobs+1,#jobs end
 function GetQuestLogTitle(i)
  if i==1 then return "Class",nil,nil,nil,true,closed end
  return "Title",30,nil,0,false,false,1,nil,jobs[i-1]
 end
 function QueryQuestsCompleted() requests=requests+1 end
 function GetQuestsCompleted() return reply end
 local function start(c,r,ids,completed)
  driver=nil ClassQuestsPLChar={quiet=true}
  class,race,level,known,log=c,r,80,{all=true},{}
  jobs,reply,requests,closed=ids,completed or {[424242]=true},0,false
  for _,file in ipairs(files) do dofile(file) end
  C=BystanderQuest
  event("PLAYER_LOGIN") advance(1.6) event("QUEST_QUERY_COMPLETE")
  assert(requests==1 and C.result.haveHistory)
 end
 local function fold(yes) closed=yes event("QUEST_LOG_UPDATE") end
 local function state(id) return assert(C.result.questRows[id]).status end
 local function remove()
  table.remove(jobs,1) event("QUEST_LOG_UPDATE") assert(C.result.pending)
 end
 local profiles,leads,repeated=0,0,0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   class,race,level,known,log=c,r,80,{all=true},{}
   local o=C.audit({}, {}, {})
   local mains,lead,rep={}
   for _,v in ipairs(o.pages[2]) do
    if o.tracked[v.id][5]=="main" then mains[#mains+1]=v.id
    elseif o.tracked[v.id][5]=="lead" and not lead then lead=v.id end
   end
   for _,v in ipairs(o.pages[5]) do
    if v.kind=="Quest" and o.tracked[v.id][5]=="rep" then rep=v.id break end
   end
   local a,b=mains[1],lead or mains[2]
   assert(a and b and a~=b)
   start(c,r,{a,b})
   fold(true)
   assert(state(a)=="Zwiniete" and state(b)=="Zwiniete")
   remove() advance(62)
   assert(requests==2 and C.result.pending)
   reply[a]=true event("QUEST_QUERY_COMPLETE")
   assert(not C.result.pending and state(a)=="Oddane" and state(b)=="Zwiniete",c.." "..r.." "..a.." "..b)
   assert(C.result.current==1 and C.result.questRows[b].missing)
   local count=C.result.quests
   reply={[424242]=true} event("QUEST_QUERY_COMPLETE")
   assert(state(a)=="Oddane" and state(b)=="Zwiniete" and count==C.result.quests)
   fold(false)
   assert(state(b)=="Do oddania" and count==C.result.quests)
   remove() cmd("raport") advance(62)
   assert(requests==3 and C.result.pending)
   local n=#lines
   event("QUEST_QUERY_COMPLETE")
   assert(#lines==n and C.result.pending and state(a)=="Oddane" and state(b)=="Czekam na dane")
   reply[tostring(a)]="TRUE" reply[b]=1 event("QUEST_QUERY_COMPLETE")
   assert(#lines==n+1 and not C.result.pending and state(b)=="Oddane")
   reply[b]=nil event("QUEST_QUERY_COMPLETE")
   assert(state(b)=="Oddane")
   profiles=profiles+1
   if lead then leads=leads+1 end
   if rep then
    start(c,r,{rep},{[rep]=true,[424242]=true})
    fold(true)
    assert(state(rep)=="Zwiniete" and C.result.current==1)
    fold(false)
    assert(state(rep)=="Do oddania")
    jobs={} event("QUEST_LOG_UPDATE")
    reply={[424242]=true} event("QUEST_QUERY_COMPLETE")
    assert(state(rep)~="Oddane" and C.result.current==0)
    repeated=repeated+1
   end
  end
 end
 assert(profiles==62 and repeated==62)
 print("Hidden survivors, surviving leads, repeated with prior history",profiles,leads,repeated)
 -- A second loss supersedes the first request. No stale report in between.
 start("WARRIOR","Human",{1719,1712,8417})
 fold(true) remove() advance(62)
 remove() reply[1719]=true event("QUEST_QUERY_COMPLETE")
 assert(C.result.pending)
 advance(62) reply[1712]=true event("QUEST_QUERY_COMPLETE")
 assert(requests==3 and not C.result.pending and state(8417)=="Zwiniete")
 -- An untracked ID read before folding still accounts for a known slot.
 -- A quest first added under a folded header really is unseen.
 for _,mode in ipairs({"abandoned","unseen","observed"}) do
  local ids=mode=="observed" and {1719,8417,99999} or {1719,8417}
  start("WARRIOR","Human",ids)
  fold(true)
  if mode=="unseen" then jobs[3]=99999 event("QUEST_LOG_UPDATE") end
  remove() advance(62)
  if mode~="abandoned" then reply[1719]=true end
  event("QUEST_QUERY_COMPLETE")
  assert(not C.result.pending)
  if mode=="observed" then assert(state(8417)=="Zwiniete")
  else assert(not C.result.questRows[8417].active) end
  fold(false)
  assert(state(8417)=="Do oddania")
 end
 -- Reopening the header before an answer always wins over a remembered row.
 start("WARRIOR","Human",{1719,8417})
 fold(true) remove() advance(62) fold(false)
 reply[1719]=true event("QUEST_QUERY_COMPLETE")
 assert(state(8417)=="Do oddania" and not C.result.pending)
 -- Allow an explicit idle resync even if it had to wait for the cooldown.
 start("HUNTER","Dwarf",{},{[6074]=true,[424242]=true})
 assert(state(6074)=="Oddane")
 cmd("odswiez") advance(62)
 assert(requests==2)
 reply[6074]=nil event("QUEST_QUERY_COMPLETE")
 assert(state(6074)~="Oddane")
 -- A disappearance between a manual request and its answer wins.
 start("WARRIOR","Human",{8417},{[1719]=true,[424242]=true})
 advance(62) cmd("odswiez")
 remove() reply[1719]=nil event("QUEST_QUERY_COMPLETE")
 assert(C.result.pending and state(1719)=="Oddane")
 reply[1719]=true reply[8417]=true event("QUEST_QUERY_COMPLETE")
 assert(state(8417)=="Oddane" and state(1719)=="Oddane")
 print("Repeated losses, ambiguous removal, unseen IDs, expansion OK")
end

-- Multiple collapsed sections, ordinary non-class quests and intervening
-- visibility changes. Observe actual quest IDs through the mock API only.
do
 local C=BystanderQuest
 local entries,folded,rows,requests,reply
 function GetNumQuestLogEntries()
  rows={}
  for k=1,3 do
   local started=false
   for _,q in ipairs(entries) do
    if q[2]==k then
     if not started then rows[#rows+1]={"Section "..k,folded[k]} started=true end
     if not folded[k] then rows[#rows+1]={q[1]} end
    end
   end
  end
  return #rows,#entries
 end
 function GetQuestLogTitle(i)
  local v=rows[i]
  if type(v[1])=="string" then return v[1],nil,nil,nil,true,v[2] end
  return "Quest",30,nil,0,false,false,1,nil,v[1]
 end
 function QueryQuestsCompleted() requests=requests+1 end
 function GetQuestsCompleted() return reply end
 local function update() event("QUEST_LOG_UPDATE") end
 local function respond() event("QUEST_QUERY_COMPLETE") end
 local function status(id) return assert(C.result.questRows[id]).status end
 local function start(jobs)
  entries,folded,requests,reply=jobs,{},0,{[424242]=true}
  driver=nil ClassQuestsPLChar={quiet=true}
  for _,file in ipairs(files) do dofile(file) end
  C=BystanderQuest
  event("PLAYER_LOGIN") advance(1.6) respond()
  assert(requests==1 and not C.result.pending and C.result.current==2)
  folded={true,true,true} update()
  assert(C.result.current==2 and not C.result.pending)
 end
 local profiles,cases=0,0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   class,race,level,known,log=c,r,80,{all=true},{}
   local o=C.audit({}, {}, {})
   local a,b
   for _,row in ipairs(o.pages[2]) do
    if o.tracked[row.id][5]=="main" and not a then a=row.id
    elseif o.tracked[row.id][5]=="lead" then b=row.id end
   end
   if not b then
    for _,row in ipairs(o.pages[2]) do
     if row.id~=a and o.tracked[row.id][5]=="main" then b=row.id break end
    end
   end
   assert(a and b and not o.tracked[12] and not o.tracked[9])
   for _,mode in ipairs({"other","class","same","reopen","before","during","swap","again"}) do
    start({{a,1},{b,1},{12,mode=="same" and 1 or 2},{9,3}})
    assert(not C.result.questRows[12] and not C.result.questRows[9])
    assert(status(a)=="Zwiniete" and status(b)=="Zwiniete")
    local other=mode=="other" or mode=="again"
    local gone=table.remove(entries,other and 3 or 1)[1]
    if mode=="reopen" or mode=="swap" then folded[2]=false end
    if mode=="swap" then entries[#entries+1]={15,2} end
    update()
    assert(C.result.pending,c.." "..r.." "..mode.." missing change")
    if mode=="before" then folded[2]=false update() end
    advance(62)
    assert(requests==2 and C.result.pending)
    if mode=="during" then folded[2]=false update() end
    reply[gone]=true respond()
    assert(not C.result.pending and status(b)=="Zwiniete",c.." "..r.." "..mode.." "..status(b))
    assert(status(a)==(other and "Zwiniete" or "Oddane"))
    assert(C.result.current==(other and 2 or 1))
    if mode=="again" then
     table.remove(entries,1) update() advance(62)
     assert(requests==3 and C.result.pending)
     reply[a]=true respond()
     assert(not C.result.pending and status(b)=="Zwiniete" and C.result.current==1)
    end
    local n,q=C.result.current,C.result.quests
    folded={} update()
    assert(status(b)=="Do oddania" and C.result.current==n and C.result.quests==q)
    assert(not C.result.pending)
    cases=cases+1
   end
   -- All hidden slots disappear before the first answer. A report should
   -- not treat the second quest as abandoned while it is unconfirmed.
   start({{a,1},{b,1}})
   table.remove(entries,1) update() advance(62)
   table.remove(entries,1) update()
   reply[a]=true respond()
   assert(C.result.pending and status(b)=="Czekam na dane" and status(a)=="Oddane")
   advance(62) reply[b]=true respond()
   assert(requests==3 and not C.result.pending and status(b)=="Oddane")
   -- A pure expansion, including a non-class section, needs no new query.
   start({{a,1},{b,1},{12,2}})
   folded[2]=false update() advance(62)
   assert(not C.result.pending and requests==1 and C.result.current==2)
   profiles=profiles+1
  end
 end
 assert(profiles==62 and cases==496)
 print("Mixed log profiles, confirmed removals, final slot losses, expansions",profiles,cases,profiles,profiles)
end

-- The server's completed list, the log data and QUEST_LOG_UPDATE do
-- not necessarily arrive in the same frame. Exercise every meaningful order.
do
 local C=BystanderQuest
 local jobs,fold,reply,requests
 function GetNumQuestLogEntries() return fold and 1 or #jobs+1,#jobs end
 function GetQuestLogTitle(i)
  if i==1 then return "Quests",nil,nil,nil,true,fold end
  return "Q",30,nil,0,false,false,1,nil,jobs[i-1]
 end
 function QueryQuestsCompleted() requests=requests+1 end
 function GetQuestsCompleted() return reply end
 local function update() event("QUEST_LOG_UPDATE") end
 local function send() event("QUEST_QUERY_COMPLETE") end
 local function state(id) return assert(C.result.questRows[id]).status end
 local function boot(ids)
  jobs,reply,requests,fold=ids,{[424242]=true},0,false
  driver=nil ClassQuestsPLChar={quiet=true}
  for _,file in ipairs(files) do dofile(file) end
  C=BystanderQuest
  event("PLAYER_LOGIN") advance(1.6) send()
  fold=true update()
  assert(requests==1 and not C.result.pending)
 end
 local profiles,cases,doubles=0,0,0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   class,race,level,known,log=c,r,80,{all=true},{}
   local o=C.audit({}, {}, {})
   local mains,lead={}
   for _,v in ipairs(o.pages[2]) do
    if o.tracked[v.id][5]=="main" then mains[#mains+1]=v.id
    elseif o.tracked[v.id][5]=="lead" then lead=v.id end
   end
   local a,b,h=mains[1],lead or mains[2],mains[3]
   assert(a and b and h and not o.tracked[12])
   for _,order in ipairs({"event","api","history"}) do
    for _,kind in ipairs({"class","other","double","mixed"}) do
     local double=(kind=="double" or kind=="mixed")
     local first=(kind=="other" or kind=="mixed") and 12 or a
     local second=kind=="double" and h or a
     local tag=c.." "..r.." "..order.." "..kind
     boot(double and {first,second,b} or {first,b})
     assert(state(b)=="Zwiniete")
     if double then
      table.remove(jobs,1) update() advance(62)
      assert(C.result.pending)
     else
      advance(62) cmd("raport")
     end
     assert(requests==2)
     if order~="history" then table.remove(jobs,1) end
     if order=="event" then update() end
     reply[first]=true
     if double then reply[second]=true end
     send()
     if order=="history" then
      event("SPELLS_CHANGED") advance(1)
      table.remove(jobs,1)
     end
     update()
     assert(C.result.pending and state(b)=="Czekam na dane",tag)
     advance(62)
     assert(requests==3,tag)
     send()
     assert(not C.result.pending and C.result.current==1 and state(b)=="Zwiniete",tag)
     if kind~="other" then assert(state(a)=="Oddane",tag) end
     if kind=="double" then assert(state(h)=="Oddane",tag) end
     local misses=C.result.quests
     fold=false update() advance(62)
     assert(requests==3 and C.result.current==1 and state(b)=="Do oddania" and misses==C.result.quests,tag)
     cases=cases+1
     if double then doubles=doubles+1 end
    end
   end
   profiles=profiles+1
  end
 end
 assert(profiles==62 and cases==744 and doubles==372)
 print("Event order profiles, all permutations, double turn-ins",profiles,cases,doubles)
 class,race="WARRIOR","Human"
 -- A permanently inconsistent count must not loop on history requests.
 boot({1719,1712,8417})
 table.remove(jobs,1) update() advance(62)
 reply[1719]=true reply[1712]=true send()
 assert(C.result.pending)
 advance(62) send() advance(62)
 assert(not C.result.pending and requests==3 and not C.result.questRows[8417].active)
 jobs={8417,12} fold=false update()
 assert(state(8417)=="Do oddania" and C.result.current==1)
 -- A manual reply cannot roll back progress if the API exposes an
 -- unconfirmed removal before the journal event.
 boot({8417})
 fold=false update()
 reply[1719]=true send()
 advance(62) cmd("odswiez")
 jobs={} reply[1719]=nil send()
 assert(C.result.pending and state(1719)=="Oddane")
 reply[1719]=true reply[8417]=true send()
 assert(not C.result.pending and state(8417)=="Oddane")
 print("Unchanged hidden count, bounded retry, early log change OK")
end

-- Metadata can arrive before the first spell link or before one whole
-- tab. Positive spell IDs, including ranks and mounts, remain usable.
do
 local C=BystanderQuest
 local mode,first,spell,historyNow
 local function tabCount() return 3 end
 local function tabs(tab)
  if tab==1 then return "General","icon",0,2 end
  if tab==2 then return "Class","icon",2,3 end
  return "Other","icon",5,0
 end
 local function links(i,kind)
  assert(i>0 and i<=5 and kind=="spell")
  if mode=="none" then return nil end
  if mode=="trade" then return nil,"|Htrade:234|h" end
  if mode=="zero" then return "|Hspell:0|h" end
  if i==1 then return "|Hspell:"..first.."|h" end
  if i==2 then return nil,"|Htrade:234|h" end
  if mode=="partial" or mode=="passives" then return nil end
  if mode=="tradeTab" then return "|Htrade:234|h" end
  if i==5 and mode=="riding" then return "|Hspell:34091|h" end
  return "|Hspell:6603|h"
 end
 GetNumSpellTabs,GetSpellTabInfo,GetSpellLink=tabCount,tabs,links
 function GetSpellName(i,kind)
  assert(kind=="spell")
  if mode=="passives" and i==5 then return "Passive","" end
 end
 function GetNumCompanions() return 0 end
 function IsSpellKnown(id) return spell==id end
 function QueryQuestsCompleted() end
 function GetQuestsCompleted() return historyNow end
 local profiles,bad,readable,updates=0,0,0,0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   class,race,level,log=c,r,80,{}
   local d=C.data[c]
   local a=d.initial[1]
   first,spell=a[3][#a[3]],nil
   for _,k in ipairs({"none","trade","zero","partial"}) do
    mode=k
    local x=C.audit({}, {}, {})
    local q,s,t=C.counts(x)
    assert(not x.haveSpells and s=="?" and t=="?" and x.abilities==0 and x.atTrainer==0,c.." "..k)
    assert((q=="?")==(c=="DRUID"))
    for _,v in ipairs(x.pages[1]) do assert(v.kind=="Quest") end
    assert(has(x,6,a[1]).status==(k=="partial" and "Znana" or "Nieznany"))
    bad=bad+1
   end
   mode="none" spell=first
   local y=C.audit({}, {}, {})
   assert(not y.haveSpells and has(y,6,a[1]).status=="Znana")
   spell=nil
   for _,k in ipairs({"valid","passives","tradeTab"}) do
    mode=k
    local x=C.audit({}, {}, {})
    local q,s,t=C.counts(x)
    assert(x.haveSpells and s==x.abilities and s>0 and t>0 and q==x.quests)
    assert(has(x,6,a[1]).status=="Znana")
    readable=readable+1
   end
   -- IsSpellKnown-only clients retain their original fallback.
   GetSpellLink=nil
   local z=C.audit({}, {}, {})
   assert(z.haveSpells and z.abilities>0)
   GetSpellLink=links
   -- Recovery with a hidden window, then with the UI open.
   driver=nil ClassQuestsPLChar={quiet=true} mode="none" historyNow={}
   for _,file in ipairs(files) do dofile(file) end
   C=BystanderQuest
   event("PLAYER_LOGIN") advance(1.6) event("QUEST_QUERY_COMPLETE")
   assert(not C.result.haveSpells)
   mode="valid" event("SPELLS_CHANGED") advance(1)
   assert(C.result.haveSpells and C.result.abilities>0)
   cmd("braki")
   mode="partial" event("SPELLS_CHANGED") advance(1)
   assert(not C.result.haveSpells and C.window.summary:GetText():find("Skille ?",1,true))
   cmd("raport") assert(lines[#lines]:find("skille |cffffcb83?|r",1,true))
   mode="valid" event("LEARNED_SPELL_IN_TAB",2) advance(1)
   assert(C.result.haveSpells and not C.window.summary:GetText():find("Skille ?",1,true))
   updates=updates+3
   profiles=profiles+1
  end
 end
 print("Book profiles, incomplete, readable, live changes",profiles,bad,readable,updates)
 assert(profiles==62 and bad==248 and readable==186 and updates==186)
 local druidCases=0
 for _,r in ipairs({"Tauren","NightElf"}) do
  class,race,first,spell="DRUID",r,5176,nil
  local h,full={},{}
  for _,v in ipairs(C.data.DRUID.quests) do
   full[v[1]]=true
   if v[12]==0 then h[v[1]]=true end
  end
  for lv=69,80 do
   level=lv
   mode="partial"
   local x=C.audit(h,{}, {})
   assert(C.counts(x)==(lv>=70 and "?" or 0))
   assert(C.counts(C.audit(full,{}, {}))==0)
   if lv>=70 then
    assert(x.questRows[10955].status=="Bez danych" and has(x,3,40120).status=="Nieznany")
    local one={}
    for id in pairs(full) do if id~=11001 then one[id]=true end end
    assert(C.counts(C.audit(one,{[11001]="W toku"},{}))==1)
   end
   spell=34091
   local k=C.audit(h,{}, {})
   assert(not k.haveSpells and C.counts(k)==(lv>=70 and 17 or 0))
   spell=nil mode="valid"
   assert(C.counts(C.audit(h,{}, {}))==0)
   mode="riding" assert(C.counts(C.audit(h,{}, {}))==(lv>=70 and 17 or 0))
   druidCases=druidCases+1
  end
 end
 assert(druidCases==24)
 print("Druid quest count profiles",druidCases)
end

-- Cross-tab lookup, including live spell changes and the Draenei warrior's
-- two visible sources of the same three abilities.
do
 local C=BystanderQuest
 local hints={}
 local owner
 function GameTooltip:SetOwner(b) owner=b end
 function GameTooltip:IsOwned(b) return owner==b and self:IsShown() end
 function GameTooltip:ClearLines() hints={} end
 function GameTooltip:AddLine(s) hints[#hints+1]=s end
 function GetNumQuestLogEntries() return 0,0 end
 function IsSpellKnown(id) return known[id] or known.all or false end
 function GetNumSpellTabs() return 1 end
 function GetSpellTabInfo() return "General","icon",0,1 end
 function GetSpellLink() return "|Hspell:6603|h" end
 function GetNumCompanions() return 0 end
 local requested=false
 function QueryQuestsCompleted() requested=true end
 function GetQuestsCompleted() return {[424242]=true} end
 driver=nil ClassQuestsPLChar={quiet=true}
 class,race,level,known,log="WARRIOR","Human",80,{},{}
 for _,f in ipairs(files) do dofile(f) end
 C=BystanderQuest
 event("PLAYER_LOGIN") advance(1.6) event("QUEST_QUERY_COMPLETE") requested=false cmd("zadania")
 local function search(tab,s)
  if C.page~=tab then C.select(tab) end
  C.window.search:SetText(s)
  local ids={}
  for _,button in ipairs(C.window.rows) do
   if button.entry then ids[button.entry.id]=button end
  end
  return ids
 end
 local function sig(tab,s)
  local found=search(tab,s)
  local a={tostring(C.total)}
  for _,b in ipairs(C.window.rows) do
   if b.entry then a[#a+1]=b.entry.kind..b.entry.id end
  end
  return table.concat(a,"/")
 end
 local profiles,relations,texts,changes=0,0,0,0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   class,race,known=c,r,{[34091]=true}
   C.rebuild()
   local o=C.result
   local keys={}
   for _,v in ipairs(o.pages[2]) do
    local ids=o.tracked[v.id][9]
    if #ids>0 then
     search(3,"#"..v.id)
     assert(C.total==#ids,c.." "..r.." #"..v.id)
     assert(sig(3,tostring(v.id))==sig(3,"#"..v.id))
     for _,sid in ipairs(ids) do
      local b=assert(search(3,"#"..v.id)[sid],c.." "..r.." "..sid)
      lines={} b:fire("OnEnter") b:fire("OnClick")
      assert(table.concat(hints,"\n"):find("#"..v.id,1,true))
      assert(table.concat(lines,"\n"):find("#"..v.id,1,true))
      b:fire("OnLeave")
      local q=assert(search(2,"#"..sid)[v.id])
      lines={} q:fire("OnEnter") q:fire("OnClick")
      assert(table.concat(hints,"\n"):find("#"..sid,1,true))
      assert(table.concat(lines,"\n"):find("#"..sid,1,true))
      q:fire("OnLeave")
      relations=relations+1
     end
    end
   end
   for _,p in ipairs({2,3,4,5,6}) do
    for _,v in ipairs(o.pages[p]) do
     for _,s in ipairs({v.title,(v.giver or ""):match("^(.-)  /  ") or ""}) do
      if s:find("'",1,true) and not keys[p.."/"..s] then
       keys[p.."/"..s]=true
       local expected=sig(p,s)
       assert(C.total>0,c.." "..r.." "..s)
       local copy=s:gsub("'","\226\128\153"):gsub(" ","\194\160")
       assert(sig(p,copy)==expected,c.." "..r.." "..s)
       texts=texts+1
      end
     end
    end
   end
   -- Keep a search in place as a missing skill becomes known.
   local t=assert(o.pages[6][1])
   local learned=t.id
   for _,entry in ipairs(C.data[c].initial) do
    if entry[1]==t.id then learned=entry[3][#entry[3]] break end
   end
   local b=assert(search(6,"#"..t.id)[t.id])
   assert(b.entry.missing)
   b:fire("OnEnter")
   known[learned]=true
   event("SPELLS_CHANGED") advance(1)
   assert(not b.entry.missing and b.status:GetText()=="Znana")
   assert(table.concat(hints,"\n"):find("Znana",1,true))
   lines={} b:fire("OnClick")
   assert(lines[1]:find("Znana",1,true))
   b:fire("OnLeave")
   local count=C.result.abilities
   assert(count==o.abilities-1,c.." "..r.." "..t.id)
   assert(C.window.summary:GetText():find("Skille "..count.." ",1,true))
   cmd("raport")
   if requested then requested=false event("QUEST_QUERY_COMPLETE") end
   assert(lines[#lines]:find("skille |cffffcb83"..count.."|r",1,true))
   C.window.flag:fire("OnClick")
   assert(C.total==0)
   known[learned]=nil event("SPELLS_CHANGED") advance(1)
   assert(C.total==1 and C.result.abilities==o.abilities)
   C.window.flag:fire("OnClick")
   changes=changes+2
   profiles=profiles+1
  end
 end
 assert(profiles==62 and relations==199 and texts>0)
 print("Lookup profiles, direct links, name comparisons, live changes",profiles,relations,texts,changes)
 class,race,known="WARRIOR","Human",{}
 C.rebuild()
 assert(search(3,"#1719")[2458] and C.total==2)
 assert(search(2,"#2458")[1719] and C.total==1)
 assert(search(4,"#1719")[1719].entry.title=="Recklessness" and C.total==1)
 assert(search(2,"#1719")[1719].entry.title=="The Affray" and C.total==1)
 assert(sig(2,"Bath'rah")==sig(2,"Bath\226\128\152rah") and C.total==3)
 assert(sig(2,"Bath'rah")==sig(2,"Bath\202\188rah"))
 assert(sig(2,"The Affray")==sig(2," The  Affray "))
 assert(sig(2,"The Affray")==sig(2,"The\226\128\175Affray"))
 search(3,"#171") assert(C.total==0)
 search(3,"#71719") assert(C.total==0)
 known[2458]=true event("SPELLS_CHANGED") advance(1)
 search(3,"#1719") assert(C.total==2)
 C.window.flag:fire("OnClick") assert(C.total==1 and C.window.rows[1].entry.id==20252)
 known[20252]=true event("LEARNED_SPELL_IN_TAB",1) advance(1)
 assert(C.total==0)
 C.window.flag:fire("OnClick") assert(C.total==2)
 print("Quest and trainer ID collision, filtered live results OK")
end

-- Unlinked passive entries are still in the player's book. Skill and item
-- metadata are useful only when the player learned or equipped them.
do
 local mode,shown,localized,subtype,rank,header
 local expected={[107]="Block",[674]="Dual Wield",[750]="Plate Mail",[1860]="Safe Fall",
  [2836]="Detect Traps",[3127]="Parry",[8737]="Mail",[12678]="Stance Mastery",
  [20608]="Reincarnation",[20719]="Feline Grace",[49410]="Forceful Deflection",
  [59879]="Blood Plague",[59921]="Frost Fever",[61455]="Runic Focus",[62600]="Savage Defense"}
 local function link(i,kind)
  assert(i>0 and i<=3 and kind=="spell")
  if mode=="partial" then return nil end
  if i==1 then return "|Hspell:6603|h[Attack]|h" end
  if i==2 then return nil,"|Htrade:123|h" end
  if mode=="other" or mode=="active" then return "|Hspell:123456|h" end
  if mode=="zero" then return "|Hspell:0|h" end
  if mode=="direct" then return "|Hspell:750|h" end
 end
 local function slot(i,kind)
  assert(i>0 and i<=3 and kind=="spell")
  if i==1 then return "Attack" end
  if i==2 then return (GetSpellLink and mode~="partial") and "Plate Armor" or "Alchemy" end -- trade data is not a class passive
  return shown,"Passive"
 end
 local function isKnown(i) return known[i] or false end
 function IsPassiveSpell(i,kind) return i==3 and mode~="active" end
 function GetNumSpellTabs() return 2 end
 function GetSpellTabInfo(i)
  if i==1 then return "General","icon",0,3 end
  return "Arms","icon",3,0
 end
 function GetSpellInfo(i)
  if localized and i==750 then return localized end
  return expected[i]
 end
 function GetNumSkillLines() return 1 end
 function GetSkillLineInfo() return "Plate Armor",header,nil,rank end
 function GetInventoryItemLink(unit,i)
  assert(unit=="player")
  if i==5 and subtype then return "item:123" end
 end
 function GetItemInfo(link)
  assert(link=="item:123")
  return "Plate Armor","item:123",2,40,40,"Armor",subtype
 end
 function GetNumCompanions() return 0 end
 function GetNumQuestLogEntries() return 0,0 end
 function QueryQuestsCompleted() end
 function GetQuestsCompleted() return {[424242]=true} end
 GetSpellLink,GetSpellName,IsSpellKnown=link,slot,isKnown
 driver=nil ClassQuestsPLChar={quiet=true}
 class,race,level,known,log="WARRIOR","Human",80,{},{}
 for _,f in ipairs(files) do dofile(f) end
 local C=BystanderQuest
 local function audit() return C.audit({},{},{}) end
 local function plate(status,src)
  local o=audit()
  local v=has(o,4,750)
  assert(v.status==status and (not not row(o,1,750))==(status=="Brakuje"),v.status)
  if src then assert(v.detail:find(src,1,true)) end
  return o
 end
 local absent=plate("Brakuje")
 shown="Plate Armor"
 local present=plate("Znana","ksiega zaklec")
 assert(present.atTrainer==absent.atTrainer-1 and present.abilities==absent.abilities-1)
 mode="partial"
 local pending=plate("Znana")
 assert(not pending.haveSpells and has(pending,4,3127).status=="Nieznany")
 shown=nil plate("Nieznany")
 mode="other" shown="plate mail" plate("Znana")
 mode="active" plate("Brakuje")
 mode="direct" shown=nil plate("Znana")
 mode="zero" localized="Plattenpanzer" shown=localized plate("Znana")
 localized=nil shown="  PLATE  Armour " plate("Znana")
 GetSpellLink=nil IsSpellKnown=nil plate("Znana")
 GetSpellBookItemName,GetSpellName=slot,nil plate("Znana")
 GetSpellBookItemName,GetSpellName,GetSpellLink,IsSpellKnown=nil,slot,link,isKnown
 mode=nil shown="Mail Armor" plate("Brakuje")
 shown="Plate Armor Specialization" plate("Brakuje")
 shown=nil rank=0 plate("Brakuje")
 rank=1 header=1 plate("Brakuje")
 header=nil plate("Znana","lista umiejetnosci")
 rank=nil subtype="Mail" plate("Brakuje")
 subtype="Plate" plate("Znana","zalozony pancerz")
 subtype=nil level=39 plate("Od poz. 40")
 level=40 plate("Brakuje")
 local n,seen=0,{}
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   class,race,level,shown=c,r,80,nil
   local base=audit()
   for _,p in ipairs({4,6}) do
    for _,v in ipairs(base.pages[p]) do
     local id=v.id
     if expected[id] then
      shown=id==750 and "Plate Armor" or id==8737 and "Mail Armor" or expected[id]
      local o=audit()
      assert(has(o,p,id).status=="Znana",c.." "..r.." "..id)
      no(o,1,id)
      assert(v.missing and o.abilities==base.abilities-1)
      seen[id]=true n=n+1
     end
    end
   end
  end
 end
 for id in pairs(expected) do assert(seen[id],id) end
 class,race,level,shown="WARRIOR","Human",80,nil
 local pl="\197\188\197\186\196\135\196\133\197\130\195\179\196\153\197\132\197\155"
 local up="\197\187\197\185\196\134\196\132\197\129\195\147\196\152\197\131\197\154"
 assert(C.plain(pl..up)=="zzcaloensZZCALOENS")
 function UnitName() return up end
 localized=pl
 event("PLAYER_LOGIN") advance(1.6) event("QUEST_QUERY_COMPLETE") cmd("trener")
 assert(C.window.person:GetText():find("ZZCALOENS",1,true))
 C.window.search:SetText("Plate Armor")
 assert(C.total==1 and C.window.rows[1].entry.title=="zzcaloens")
 C.window.search:SetText("#750")
 C.window.flag:fire("OnClick")
 assert(C.total==1)
 shown="Plate Mail" event("SPELLS_CHANGED") advance(1) assert(C.total==0)
 shown=nil event("SPELLS_CHANGED") advance(1) assert(C.total==1)
 rank=1 event("SKILL_LINES_CHANGED") advance(1) assert(C.total==0)
 rank=nil event("SKILL_LINES_CHANGED") advance(1) assert(C.total==1)
 subtype="Plate" event("UNIT_INVENTORY_CHANGED","party1") advance(1) assert(C.total==1)
 event("UNIT_INVENTORY_CHANGED","player") advance(1) assert(C.total==0)
 C.window.flag:fire("OnClick") assert(C.total==1)
 lines={} C.window.rows[1]:fire("OnClick")
 assert(table.concat(lines,"\n"):find("zalozony pancerz",1,true))
 assert(not table.concat(lines,"\n"):find("[\128-\255]"))
 cmd("umiej\196\153tno\197\155ci") assert(C.page==3)
 print("Passive spell IDs, class/race rows, gear and skill updates, Polish folding OK",15,n)
end

-- Weapon Master checks use their own counters. The first six tabs remain
-- independent of weapon training, including Throw, Shoot and Dual Wield.
do
 local ids={
  WARRIOR={196,197,198,199,200,201,202,227,264,266,1180,2567,5011,15590},
  PALADIN={196,197,198,199,200,201,202},
  HUNTER={196,197,200,201,202,227,264,266,1180,2567,5011,15590},
  ROGUE={196,198,201,264,266,1180,2567,5011,15590},
  PRIEST={198,227,1180}, DEATHKNIGHT={196,197,198,199,200,201,202},
  SHAMAN={196,197,198,199,227,1180,15590},
  MAGE={201,227,1180}, WARLOCK={201,227,1180}, DRUID={198,199,200,227,1180,15590},
 }
 local skills,gear,passive,link,localized={},nil,nil,nil,nil
 local function detect(id) return known[id] or false end
 function GetNumQuestLogEntries() return 0,0 end
 function GetNumSpellTabs() return 1 end
 function GetSpellTabInfo() return "General","icon",0,2 end
 function GetSpellName(i) if i==2 then return passive end end
 function GetSpellInfo(id) if id==201 then return localized end end
 function GetSpellLink(i)
  if i==1 then return "|Hspell:6603|h[Attack]|h" end
  if link then return "|Hspell:"..link.."|h" end
 end
 function GetNumSkillLines() return #skills end
 function GetSkillLineInfo(i)
  local z=skills[i]
  return z[1],z.header,nil,z[2],0,0,z[3]
 end
 function GetInventoryItemLink(unit,i)
  assert(unit=="player")
  if i==16 and gear then return "item:123" end
 end
 function GetItemInfo() return "Bows","item:123",2,40,40,"Weapon",gear end
 function QueryQuestsCompleted() end
 function GetQuestsCompleted() return {[424242]=true} end
 IsSpellKnown=detect
 -- The hidden scan tooltip: the weapon type is red without the proficiency,
 -- and an item the client has not seen yet has no lines.
 local fist,cached,asked=false,true,0
 local create,item=CreateFrame,GetItemInfo
 function GetItemInfo(id) if type(id)~="number" or cached then return item(id) end end
 local red,white={1,.125,.125},{1,1,1}
 function CreateFrame(kind,name,parent,template)
  local f=create(kind,name,parent,template)
  if name=="BystanderQuestScan" then
   assert(kind=="GameTooltip" and template=="GameTooltipTemplate")
   local right={}
   for i=1,4 do
    right[i]=new() _G[name.."TextRight"..i]=right[i]
    local cell=right[i]
    function cell:GetTextColor() return unpack(self.shade or white) end
   end
   function f:SetHyperlink(link)
    assert(link:match("^item:1590[345]$"))
    asked=asked+1
    for i=1,4 do right[i].text="stale" right[i].shown=false right[i].shade=fist and red or white end
    if cached then
     right[3].text,right[3].shown,right[3].shade="Fist Weapon",true,fist and white or red
     right[4].text,right[4].shown,right[4].shade="Speed 1.90",true,white
    end
   end
   function f:NumLines() return cached and 4 or 1 end
  end
  return f
 end
 local count,checks=0,0
 driver=nil ClassQuestsPLChar={quiet=true}
 for _,f in ipairs(files) do dofile(f) end
 local C=BystanderQuest
 local function audit() return C.audit({},{},{}) end
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   class,race,level,known,log=c,r,80,{[2764]=true,[3018]=true,[674]=true},{}
   skills={{"Unarmed",230,400}}
   local n=#ids[c]
   local base=audit()
   assert(#base.pages[7]==n and base.weapons.total==n and base.weapons.missing==n,c)
   for _,id in ipairs(ids[c]) do
    local v=has(base,7,id)
    assert(v.missing and v.status=="Brakuje" and #v.giver>0)
    assert(v.level==(id==200 and 20 or 1))
    for city in v.giver:gmatch("[^\n]+") do
     local alliance=city:find("Stormwind") or city:find("Exodar") or city:find("Ironforge") or city:find("Darnassus")
     assert((not not alliance)==(side()=="Alliance"),c.." "..r.." "..city)
    end
    known[id]=true
   end
   local full=audit()
   assert(full.weapons.learned==n and full.weapons.missing==0)
   assert(full.abilities==base.abilities and full.quests==base.quests)
   for _,id in ipairs(ids[c]) do
    known[id]=nil
    local a=audit()
    assert(a.weapons.missing==1 and a.weapons.learned==n-1 and a.pages[7][1].id==id)
    assert(#a.pages[1]==#base.pages[1])
    link=id
    assert(audit().weapons.learned==n)
    link=nil
    passive=has(base,7,id).title
    assert(audit().weapons.learned==n)
    passive=nil
    known[id]=true
    checks=checks+1
   end
   count=count+1
  end
 end
 assert(count==62)
 class,race,known,level="WARRIOR","Human",{},19
 local a=audit()
 assert(a.weapons.future==1 and a.weapons.missing==13 and not has(a,7,200).missing)
 assert(has(a,7,200).status=="Od poz. 20" and has(a,7,200).detail:find("1 g"))
 level=20 assert(audit().weapons.missing==14)
 level=80
 skills={{"Weapon Skills",header=true},{"Axes",1,400},{"Two-Handed Axes",99,400},
         {"Unarmed",345,400},{"Crossbows",7,400},{"Daggers",0,0},{"Guns",15,400,header=true}}
 a=audit()
 assert(a.weapons.learned==3 and has(a,7,196).sub:find("1/400"))
 assert(has(a,7,197).sub:find("99/400") and has(a,7,15590).missing)
 assert(has(a,7,264).missing and has(a,7,5011).status=="Znana")
 gear="Fist Weapons"
 a=audit()
 assert(a.weapons.learned==4 and has(a,7,15590).sub:find("Unarmed 345/400"))
 assert(has(a,7,264).missing)
 gear=nil
 -- Fist Weapons: the description decides, whatever the skill list shows.
 fist=true
 a=audit()
 assert(a.weapons.learned==4 and has(a,7,15590).status=="Znana" and not has(a,7,15590).canMark)
 assert(has(a,7,15590).detail:find("opis broni w grze",1,true))
 fist=false IsSpellKnown=nil
 a=audit()
 assert(a.weapons.unknown==0 and has(a,7,15590).missing)
 IsSpellKnown=detect
 -- No item data: unknown instead of a false gap, with a few retries.
 cached,asked=false,0
 a=audit()
 assert(a.weapons.unknown==1 and has(a,7,15590).status=="Nieznany" and has(a,7,15590).canMark)
 for i=1,9 do audit() end
 assert(asked==5,asked)
 -- Ticks belong to the character, count as learned and can be undone.
 for _,state in ipairs({false,true}) do
  cached,ClassQuestsPLChar=state,{quiet=true}
  C.mark(15590)
  a=audit()
  assert(a.weapons.learned==4 and has(a,7,15590).marked and has(a,7,15590).status=="Znana" and not has(a,7,15590).missing)
  assert(has(a,7,15590).detail:find("recznie",1,true) and ClassQuestsPLChar.marks[15590]==true)
  C.mark(15590)
  assert(audit().weapons.learned==3 and next(ClassQuestsPLChar.marks)==nil)
 end
 ClassQuestsPLChar={quiet=true,marks="broken"}
 assert(audit().weapons.learned==3)
 C.mark(15590) assert(audit().weapons.learned==4) C.mark(15590)
 skills={{"Weapon Skills",header=true},{"Skinning",200,450}}
 a=audit()
 assert(a.weapons.unknown==13 and a.weapons.missing==1 and has(a,7,15590).missing)
 known[196]=true assert(audit().weapons.learned==1)
 known={}
 localized="Schwerter"
 skills={{"Schwerter",10,400}}
 assert(has(audit(),7,201).status=="Znana" and has(audit(),7,202).missing)
 localized=nil
 skills={{"Unarmed",50,400}}
 event("PLAYER_LOGIN") advance(1.6) event("QUEST_QUERY_COMPLETE")
 cmd("bro\197\132")
 assert(C.page==7 and C.total==14)
 -- The tick is visible only on the row that needs it, and follows scrolling.
 local function ticks()
  local n,at=0
  for _,b in ipairs(C.window.rows) do
   if b.shown and b.check.shown then n,at=n+1,b assert(b.entry.id==15590) end
  end
  return n,at
 end
 C.window.search:SetText("#15590")
 local n,b=ticks()
 assert(n==1 and b.check.checked==false and b.status.text=="Brakuje")
 b.check:fire("OnClick")
 n,b=ticks()
 assert(n==1 and b.check.checked==true and b.status.text=="Znana" and C.result.weapons.learned==1)
 b.check:fire("OnEnter")
 b.check:fire("OnClick")
 assert(C.result.weapons.learned==0)
 fist=true C.rebuild() assert(ticks()==0 and C.result.weapons.learned==1) fist=false C.rebuild()
 C.window.search:SetText("")
 local total=0
 for page=1,2 do total=total+ticks() C.window.next:fire("OnClick") end
 assert(total==1)
 local function search(text,n)
  C.window.search:SetText(text)
  assert(C.total==n,text.." "..C.total)
 end
 search("Woo Ping",6) search("Sayoc",0) search("1h swords",1)
 search("Miecze dwureczne",1) search("#43",1) search("#201",1)
 lines={} C.window.rows[1]:fire("OnClick")
 assert(table.concat(lines,"\n"):find("Stormwind 64, 69"))
 C.window.flag:fire("OnClick") assert(C.total==1)
 skills[2]={"One-Handed Swords",1,400}
 event("SKILL_LINES_CHANGED") advance(1)
 assert(C.total==0 and C.result.weapons.learned==1)
 C.window.flag:fire("OnClick") assert(C.total==1)
 assert(C.window.rows[1].entry.status=="Znana")
 cmd("raport") assert(lines[#lines]:find("Bron 1/14",1,true))
 for _,id in ipairs(ids.WARRIOR) do known[id]=true end
 event("SPELLS_CHANGED") advance(1)
 cmd("bronie") C.window.flag:fire("OnClick")
 assert(C.total==0 and C.window.empty:GetText():find("Znasz wszystkie"))
 assert(C.window.tabs[7].txt:GetText():find("14/14"))
 print("Weapon checks: profiles, individual omissions, links and names",count,checks)
end

do
 local o
 -- Apprentice and Expert Riding are sold by class trainers.
 for _,v in ipairs({{"PALADIN","Human"},{"PALADIN","BloodElf"},{"WARLOCK","Orc"}}) do
  o=result(v[1],v[2],20,{},{}) assert(has(o,1,33388).missing and has(o,4,33388).detail:find("(K)",1,true))
  no(result(v[1],v[2],19,{},{}),1,33388)
  for _,id in ipairs({33388,33391,34090,34091}) do
   no(result(v[1],v[2],80,{},{[id]=true}),1,33388)
  end
 end
 o=result("DRUID","Tauren",60,{},{[33391]=true}) assert(has(o,1,34090).missing)
 -- Every missing rank counts. A rank with a missing one before it says so.
 o=result("DRUID","Tauren",60,{},{})
 assert(has(o,1,34090).status=="Warunek nauki" and has(o,1,34090).sub:find("#33391",1,true))
 no(result("DRUID","Tauren",60,{},{[34091]=true}),1,34090)
 -- The skill list alone also proves the tier.
 local count,info=GetNumSkillLines,GetSkillLineInfo
 function GetNumSkillLines() return 1 end
 function GetSkillLineInfo() return "Riding",nil,nil,150,0,0,150 end
 o=result("PALADIN","Dwarf",40,{},{}) no(o,1,33388) assert(has(o,4,33388).status=="Znana")
 GetNumSkillLines,GetSkillLineInfo=count,info

 -- A tome step skipped through another introduction is no longer missing.
 -- Earlier blocks leave their own quest log mocks behind.
 local entries,title=GetNumQuestLogEntries,GetQuestLogTitle
 function GetNumQuestLogEntries() return #log end
 function GetQuestLogTitle(i) return "Test",12,nil,0,false,false,log[i][2],nil,log[i][1] end
 for _,v in ipairs({{"Human",1642,1643,2998},{"Dwarf",1646,1647,2997}}) do
  local race_,step,nxt,intro=unpack(v)
  assert(has(result("PALADIN",race_,20,{},{}),1,step).missing)
  o=result("PALADIN",race_,20,{[intro]=true,[nxt]=true},{})
  no(o,1,step) assert(o.questRows[step].status=="Etap minal")
  o=result("PALADIN",race_,20,{[intro]=true},{},{{nxt,0,nxt}})
  no(o,1,step) assert(o.questRows[step].status=="Etap minal")
  o=result("PALADIN",race_,20,nil,{},{{nxt,0,nxt}}) no(o,1,step)
  o=result("PALADIN",race_,20,{[step]=true,[nxt]=true},{})
  assert(o.questRows[step].status=="Oddane")
 end

 GetNumQuestLogEntries,GetQuestLogTitle=entries,title

 -- Vendor mounts are optional extras.
 for _,v in ipairs({{"PALADIN","Human",66906,47179},{"DEATHKNIGHT","Orc",54729,40775}}) do
  o=result(v[1],v[2],80,{},{})
  local mount=has(o,5,v[3])
  assert(mount.kind=="Wierzchowiec" and mount.ids==tostring(v[4]) and not mount.missing)
  assert(mount.status=="Nieznana / opcja") no(o,1,v[3])
  assert(has(result(v[1],v[2],80,{},{[v[3]]=true}),5,v[3]).status=="Znana")
 end

 o=result("SHAMAN","Orc",60,{},{})
 assert(o.questRows[7669].giver:find("Sagorne",1,true) and o.questRows[7669].status=="Powtarzalne")
 no(o,1,7669) has(o,5,7669)
 local toc=io.open("BystanderQuest/BystanderQuest.toc"):read("*a"):match("## Version: (%S+)")
 assert(io.open("BystanderQuest/Instrukcja.txt"):read("*l"):find(toc,1,true))
 print("OK: riding tiers, skipped tome steps, vendor mounts, shaman repeatable giver")
end

-- Quest series: every quest once, in order, and a clear answer who it is for.
do
 local profiles,shown,series,foreign,taken=0,0,0,0,0
 -- Earlier blocks leave their own quest log and character behind.
 function GetNumQuestLogEntries() return #log end
 function GetQuestLogTitle(i) return "Test",55,nil,0,false,false,log[i][2],nil,log[i][1] end
 function IsSpellKnown(id) return known[id] or known.all or false end
 function GetNumSkillLines() return 0 end
 local function lines(o,page,only)
  C.closed={other5=false,old5=false}
  for _,c in ipairs(o.chains) do C.open[c.key]=true end
  local out=C.treeLines(o,page,only)
  C.open,C.closed={},{}
  return out
 end
 local function built(...) local o=result(...) if o.needChains then o.needChains() end return o end
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   local bit=C.races[r]
   for _,lv in ipairs({c=="DEATHKNIGHT" and 55 or 1,45,80}) do
    if c~="DEATHKNIGHT" or lv>=55 then
     profiles=profiles+1
     local o=built(c,r,lv,{},{all=true})
     local at,copies={},{}
     for _,page in ipairs({2,5}) do
      for i,v in ipairs(lines(o,page)) do
       if v.steps then series=series+1 assert(v.status and v.color and v.sub~="" and v.detail:find("Dla kogo / ",1,true))
       elseif v.step then
        shown=shown+1
        assert(v.sub and v.status and v.tag and v.color,c.." "..r.." "..v.id)
        if o.tracked[v.id] and o.tracked[v.id][5]~="context" then
         assert(not at[v.id],c.." "..r.." twice "..v.id)
        end
        at[v.id]={page,i}
       end
      end
     end
     -- Nothing visible on the flat lists may be lost in the series.
     for _,page in ipairs({2,5}) do
      for _,v in ipairs(o.pages[page]) do
       if v.kind=="Quest" and not C.dungeonSet[v.id] then assert(at[v.id],c.." "..r.." lost "..v.id) end
      end
     end
     local only={}
     for _,v in ipairs(lines(o,2,true)) do if v.step then only[v.id]=true end end
     for _,v in ipairs(o.pages[2]) do assert((only[v.id] or false)==v.missing,c.." "..r.." missing "..v.id) end
     for _,chain in ipairs(o.chains) do
      local pos={}
      for i,v in ipairs(chain.steps) do pos[v.id]=i end
      for _,v in ipairs(chain.steps) do
       local q=o.tracked[v.id]
       for _,p in ipairs(q and q[6] or {}) do
        p=math.abs(p)
        -- Either of two previous quests may open a step, all shown ones stand before it.
        if pos[p] and pos[v.id] then assert(pos[p]<pos[v.id],c.." "..r.." order "..p.." "..v.id) end
       end
       if chain.where=="other" then
        foreign=foreign+1
        assert(v.status=="Nie dla ciebie" and not v.missing,c.." "..r.." "..v.id)
       elseif chain.where=="mine" and q and q[5]=="main" then
        assert(q[3]==0 or q[3]%(2*bit)>=bit,c.." "..r.." foreign quest "..v.id)
       end
      end
     end
    end
   end
   -- Everything handed in: nothing is left to do in the class series.
   local h={}
   for _,v in ipairs(C.data[c].quests) do h[v[1]]=true end
   for _,v in ipairs(C.data[c].context) do h[v[1]]=true end
   for _,chain in ipairs(built(c,r,80,h,{all=true}).chains) do
    if chain.main then taken=taken+1 assert(chain.status=="Ukonczone",c.." "..r.." "..chain.title.." "..chain.status) end
   end
   for _,chain in ipairs(built(c,r,80,nil,{all=true}).chains) do
    assert(chain.where~="mine" or chain.status=="Bez danych")
   end
  end
 end
 local function find(o,id)
  for _,chain in ipairs(o.chains) do for _,v in ipairs(chain.steps) do if v.id==id then return chain,v end end end
 end
 local o=built("WARRIOR","Human",35,{[1718]=true},{})
 local chain,step=find(o,1719)
 assert(chain.title=="The Islander -> Whirlwind Weapon" and chain.status=="Niedokonczone" and chain.tag=="oddane 1 z 6")
 assert(chain.sub:find("Dalej: The Affray",1,true) and chain.detail:find("KONIEC / Whirlwind Weapon #1792",1,true))
 assert(chain.detail:find("Berserker Stance, Intercept",1,true) and step.title:find("2. The Affray",1,true))
 chain=find(o,8423) assert(chain.group=="later" and chain.status=="Od poz. 50")
 chain=find(o,1679)
 assert(chain.where=="other" and chain.races=="Dwarf, Gnome" and chain.sub:find("Twoja: A Warrior's Training",1,true))
 chain=find(o,1824) assert(chain.races=="Horda" and chain.group=="other")
 chain=find(built("WARRIOR","Human",35,{},{},{{1719,0}}),1719)
 assert(chain.status=="W toku" and chain.sub:find("Teraz: The Affray",1,true))
 chain=find(built("SHAMAN","Tauren",80,{},{}),14100) assert(chain.title:find("^Totemy szamana"))
 -- Following the header step by step finishes every class series, without a dead end.
 local played=0
 for c,rs in pairs(races) do
  for r in rs:gmatch("%S+") do
   local h={}
   for turn=1,150 do
    local now,todo
    for _,x in ipairs(built(c,r,80,h,{all=true}).chains) do
     if x.main and x.group=="now" and not now then
      now=x
      for _,v in ipairs(x.steps) do
       if not todo and (v.status=="Do zrobienia" or v.status=="Do wyboru" or v.status=="Sprawdz wariant") then todo=v end
      end
     end
     assert(not x.main or x.group~="later",c.." "..r.." "..x.title)
    end
    if not now then break end
    assert(todo,c.." "..r.." stuck: "..now.title.." "..now.sub)
    assert(turn<150 and not h[todo.id])
    h[todo.id]=true played=played+1
   end
  end
 end
 for _,x in ipairs({{"MAGE","Human",1861,1860,"Zaldimar"},{"MAGE","Scourge",1882,1881,""},{"WARLOCK","Human",1758,1798,""}}) do
  chain=find(built(x[1],x[2],40,{},{}),x[3])
  assert(chain.status=="Do zrobienia" and chain.sub:find("Start: "..x[5],1,true),x[1].." "..x[2].." "..chain.status)
  local _,lead=find(built(x[1],x[2],40,{},{}),x[4]) assert(lead.status=="Do zrobienia")
 end
 -- A druid without the riding skill is told so, and nothing counts as skipped.
 chain=find(built("DRUID","NightElf",80,{},{}),10955)
 assert(chain.group=="later" and chain.status=="Riding 300" and chain.sub:find("^Start: "))
 chain=find(built("WARRIOR","Orc",25,{[1824]=true,[1825]=true,[1838]=true},{}),1844)
 assert(find(built("WARRIOR","Orc",25,{},{}),1840).key and chain.sub:find("Dalej: Ula'elek",1,true))
 -- Clicking opens a series, its section closes, and other races can be found by ID.
 o=result("WARRIOR","Human",35,{},{})
 C.result=o C.window:Show() C.select(2)
 local n=C.total
 assert(C.window.rows[1].entry.kind=="Dzial" and C.window.rows[2].entry.steps)
 C.window.rows[2]:fire("OnEnter") C.window.rows[2]:fire("OnClick") assert(C.total==n+#C.window.rows[2].entry.steps)
 C.window.rows[3]:fire("OnEnter") C.window.rows[3]:fire("OnClick")
 C.window.rows[2]:fire("OnClick") assert(C.total==n)
 C.window.rows[1]:fire("OnClick") assert(C.total<n) C.window.rows[1]:fire("OnClick") assert(C.total==n)
 C.select(5) C.window.search:SetText("#1498")
 assert(C.total==1 and C.window.rows[1].entry.status=="Nie dla ciebie") C.window:Hide()
 function GetNumTalentGroups() return 1 end
 assert(has(result("MAGE","Human",40,{},{}),5,63624).status=="Brak / opcja")
 -- Other proof, and a tick where the client says there is one set.
 for _,spell in ipairs({63644,63645}) do
  assert(has(result("MAGE","Human",40,{},{[spell]=true}),5,63624).status=="Znana")
 end
 function GetActiveTalentGroup() return 2 end
 assert(has(result("MAGE","Human",40,{},{}),5,63624).status=="Znana")
 GetActiveTalentGroup=nil
 ClassQuestsPLChar={marks={[63624]=true,[9513]=true}}
 local dual=has(result("MAGE","Human",40,{},{}),5,63624)
 assert(dual.status=="Znana" and dual.marked and not dual.missing)
 assert(not has(result("MAGE","Human",39,{},{}),5,63624).canMark)
 assert(has(result("ROGUE","Human",80,{},{}),5,9513).marked)
 ClassQuestsPLChar=nil
 -- Thistle Tea is bit 39 of the Cooking link.
 local keepLink=GetSpellLink
 local function tea(bits,spell)
  function GetSpellLink() return "|Hspell:2550|h[Cooking]|h","|cffffd000|Htrade:"..(spell or 51296)..":450:450:0000000000ABCDEF:"..bits.."|h[Cooking]|h|r" end
  return has(result("ROGUE","Human",80,{},{}),5,9513)
 end
 local rest=("A"):rep(24)
 assert(tea("BAAAAAE"..rest).status=="Znana" and not tea("BAAAAAE"..rest).canMark)
 assert(tea("//////7"..rest).status=="Brak przepisu" and tea("//////7"..rest).canMark)
 assert(tea("///////"..rest,2550).status=="Znana")
 assert(tea("AAAAAAA"..rest).status=="Sprawdz Cooking")  -- not loaded yet
 assert(tea("//////").status=="Sprawdz Cooking")          -- another recipe list
 assert(tea("///////"..rest,2259).status=="Sprawdz Cooking") -- not Cooking
 GetSpellLink=keepLink
 assert(has(result("MAGE","Human",39,{},{}),5,63624).status=="Od poz. 40")
 function GetNumTalentGroups() return 2 end
 assert(has(result("MAGE","Human",40,{},{}),5,63624).status=="Znana")
 GetNumTalentGroups=nil
 -- A turn-in NPC for every quest that can still be done.
 for c,db in pairs(C.data) do
  for _,v in ipairs(db.quests) do assert(v[5]=="old" or C.questEnd[v[1]] or C.introEnd[v[1]],c.." no end "..v[1]) end
 end
 print("OK: quest series",profiles,shown,series,foreign,taken,played)
end

-- Riding belongs to every character: five ranks, a trainer for the race and
-- faction, and the quests that lead there.
do
 local S={33388,33391,34090,34091,54197}
 local need={20,40,60,70,77}
 local races={
  Human={14079,"Randal Hunter"},Dwarf={14083,"Ultham Ironhorn"},NightElf={14085,"Jartsam"},
  Gnome={14084,"Binjy Featherwhistle"},Draenei={14082,"Aalun"},Orc={14086,"Kildar"},
  Scourge={14089,"Velma Warnam"},Tauren={14087,"Kar Stormsinger"},Troll={14088,"Xar'Ti"},BloodElf={14081,"Perascamin"},
 }
 local play={WARRIOR="Human Dwarf NightElf Gnome Draenei Orc Scourge Tauren Troll",PALADIN="Human Dwarf Draenei BloodElf",
  HUNTER="Dwarf NightElf Draenei Orc Tauren Troll BloodElf",ROGUE="Human Gnome Scourge",PRIEST="NightElf Troll",
  SHAMAN="Orc Draenei",MAGE="Gnome BloodElf",WARLOCK="Human Orc",DRUID="NightElf Tauren",DEATHKNIGHT="Human Orc Gnome BloodElf"}
 function GetNumQuestLogEntries() return #log end
 function GetQuestLogTitle(i) return "Test",20,nil,0,false,false,log[i][2],nil,log[i][1] end
 function IsSpellKnown(id) return known[id] or (known.all and not known[-id]) or false end
 function GetNumSkillLines() return 0 end
 local n,quests=0,0
 local function only(ranks) -- everything known but the riding ranks above `ranks`
  local k={all=true}
  for i=ranks+1,5 do k[-S[i]]=true end
  return k
 end
 for c,rs in pairs(play) do
  local knight=c=="DEATHKNIGHT"
  for r in rs:gmatch("%S+") do
   local info=races[r]
   local fly=({Human=1,Dwarf=1,NightElf=1,Gnome=1,Draenei=1})[r] and 11497 or 11498
   for _,l in ipairs({19,20,39,40,59,60,69,70,76,77,80}) do
    for have=0,5 do
     local o=result(c,r,l,{},only(have))
     local late=false
     for i,id in ipairs(S) do
      local z=row(o,4,id)
      if knight and i<3 then assert(not z)
      else
       local lacks=i>have and l>=need[i]
       assert(z.missing==lacks and (row(o,1,id)~=nil)==lacks,c.." "..r.." "..l.." "..have.." "..id)
       if i>have and l<need[i] then assert(z.status=="Od poz. "..need[i]) end
       if i<=have then assert(z.status=="Znana") end
       if lacks then
        -- the second missing rank names the one before it
        assert((z.status=="Warunek nauki")==late or knight and i==3 or i==5 and have==3,c.." "..id.." "..z.status)
        late=true
       end
       assert(z.giver~="" and not z.giver:find("%?"))
       if i<3 then assert(z.giver:find("^"..info[2])) end
       n=n+1
      end
     end
     local first,second=o.questRows[info[1]],o.questRows[fly]
     if knight then assert(not first) else
      assert(first.missing==(have==0 and l>=20))
      assert(first.status==(have>0 and "Etap minal" or l<20 and "Od poz. 20" or "Brak wpisu"),first.status)
      if have>0 then assert(first.sub:find("^Niepotrzebne")) end
     end
     assert(second.missing==(have<3 and l>=70) and not o.questRows[fly==11497 and 11498 or 11497])
     for _,other in pairs(races) do
      if other[1]~=info[1] then assert(not o.questRows[other[1]]) end
     end
     quests=quests+1
    end
   end
   if not knight then
    local id=info[1]
    -- handed in, in the log, and unreadable spells
    assert(result(c,r,80,{[id]=true},only(0)).questRows[id].status=="Oddane")
    local o=result(c,r,80,{},only(5),{{id,1}})
    assert(o.questRows[id].status=="Do oddania" and has(o,1,id).missing)
    o=result(c,r,20,{},only(0)) o.needChains()
    local found,foreign=false,0
    for _,x in ipairs(o.chains) do
     for _,s in ipairs(x.steps) do
      if s.id==id then found=true assert(x.title=="Nauka jazdy (Riding)" and x.where=="mine" and x.group=="now" and x.missing) end
      if x.where=="other" and s.id>=14079 and s.id<=14089 then foreign=foreign+1 end
     end
    end
    assert(found and foreign>0)
    o=result(c,r,20,{},only(1)) o.needChains()
    for _,x in ipairs(o.chains) do
     if x.where=="mine" and x.steps[1].id==id then assert(x.group=="done" and x.status=="Ukonczone") end
    end
   end
  end
 end
 local link=GetSpellLink
 function GetSpellLink() end
 local names=GetSpellName
 function GetSpellName() return nil end
 local check=IsSpellKnown
 function IsSpellKnown() return nil end
 local o=result("MAGE","Gnome",80,{},{})
 assert(not o.haveSpells and o.questRows[14084].status=="Bez danych" and not o.questRows[14084].missing)
 GetSpellLink,GetSpellName,IsSpellKnown=link,names,check
 -- cheaper ways and the tome are mentioned only where they exist
 assert(has(result("PALADIN","Human",20,{},{}),4,33388).detail:find("Taniej u trenera klasowego",1,true))
 assert(not has(result("MAGE","Human",20,{},{}),4,33388).detail:find("Taniej",1,true))
 assert(has(result("MAGE","Human",77,{},{}),4,54197).detail:find("#49177",1,true))
 print("OK: riding ranks "..n..", profiles "..quests)
end
