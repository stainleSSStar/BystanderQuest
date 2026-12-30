-- Only local, static data is needed. No quest history is persisted.
local C = BystanderQuest
C.races = {Human=1, Orc=2, Dwarf=4, NightElf=8, Scourge=16, Undead=16,
           Tauren=32, Gnome=64, Troll=128, BloodElf=512, Draenei=1024}
-- ASCII labels even on clients without Polish glyphs. Leave other locales intact.
local polish={
    ["\196\133"]="a",    ["\196\135"]="c",    ["\196\153"]="e",
    ["\197\130"]="l",    ["\197\132"]="n",    ["\195\179"]="o",
    ["\197\155"]="s",    ["\197\186"]="z",    ["\197\188"]="z",
    ["\196\132"]="A",    ["\196\134"]="C",    ["\196\152"]="E",
    ["\197\129"]="L",    ["\197\131"]="N",    ["\195\147"]="O",
    ["\197\154"]="S",    ["\197\185"]="Z",    ["\197\187"]="Z"
}
function C.plain(s)
    if type(s)~="string" or not s:find("[\195-\197]") then return s end
    return (s:gsub("[\195-\197][\128-\191]",polish))
end
local function spellInfo(id)
    local name,rank,icon=GetSpellInfo(id)
    return C.plain(name),C.plain(rank),icon
end
local function has(mask, bit)
    return mask==0 or (bit and mask % (2*bit) >= bit)
end
local function unit()
    local cn,c = UnitClass("player")
    local rn,r = UnitRace("player")
    local s = UnitFactionGroup("player")
    local level=UnitLevel("player")
    -- UnitLevel may still report the old value after PLAYER_LEVEL_UP.
    -- Keep the event's level across scans until the client catches up.
    if C.levelHint then
        if level and level>=C.levelHint then C.levelHint=nil else level=C.levelHint end
    end
    return {class=c, race=r, bit=C.races[r], faction=s, level=level,
        identity=C.plain((UnitName("player") or "").."   /   "..(cn or "?").."   /   "..(rn or "?").."   /   "..(s or "?"))}
end
C.unit=unit
local function logIndex()
    local log,headers,collapsed={},{},{}
    local entries,total=GetNumQuestLogEntries()
    local section,visible=nil,0
    for i=1,entries do
        local title,_,_,_,header,closed,complete,_,id=GetQuestLogTitle(i)
        if title and header then
            section=title
            if closed then collapsed[title]=true end
        elseif title then
            visible=visible+1
            id=tonumber(id)
            if (not id or id==0) and GetQuestLink then
                local link=GetQuestLink(i)
                id=type(link)=="string" and tonumber(link:match("quest:(%d+)"))
            end
            if id and id>0 then
                -- QuestLogFrame uses the sign of the completion flag.
                local state=tonumber(complete) or (complete==true and 1 or 0)
                log[id]=state>0 and "Do oddania" or state<0 and "Nieudane" or "W toku"
                headers[id]=section
            end
        end
    end
    local hidden=0
    if next(collapsed) then
        hidden=type(total)=="number" and math.max(0,total-visible) or -1
    end
    return log,headers,collapsed,total,hidden
end
C.logIndex=logIndex

-- Only unranked passives in this index can be identified by name.
-- A name match must never promote a lower rank or a talent to a known spell.
local passiveNames={
    [107]="Block", [674]="Dual Wield", [750]="Plate Mail", [1860]="Safe Fall",
    [2836]="Detect Traps", [3127]="Parry", [8737]="Mail", [12678]="Stance Mastery",
    [20608]="Reincarnation", [20719]="Feline Grace", [49410]="Forceful Deflection",
    [54197]="Cold Weather Flying",
    [59879]="Blood Plague", [59921]="Frost Fever", [61455]="Runic Focus", [62600]="Savage Defense",
}
local armorNames={
    [750]={"Plate Mail","Plate Armor","Plate Armour","Plate"},
    [8737]={"Mail","Mail Armor","Mail Armour"},
}
local armorSlots={1,3,5,6,7,8,9,10}
local function key(s)
    if type(s)~="string" then return "" end
    return (string.lower(C.plain(s)):gsub("%s+"," "):match("^%s*(.-)%s*$"))
end
C.spellKey=key
local function armorEvidence(aliases)
    -- Read only visible, learned skills. Never expand the player's headers.
    if GetNumSkillLines and GetSkillLineInfo then
        for i=1,(GetNumSkillLines() or 0) do
            local name,header,_,rank=GetSkillLineInfo(i)
            if (not header or header==0) and (tonumber(rank) or 0)>0 and aliases[key(name)] then
                return "lista umiejetnosci"
            end
        end
    end
    -- Only the subtype of an actually equipped armor piece counts.
    if GetInventoryItemLink and GetItemInfo then
        for _,slot in ipairs(armorSlots) do
            local link=GetInventoryItemLink("player",slot)
            if link then
                local _,_,_,_,_,_,subtype=GetItemInfo(link)
                if aliases[key(subtype)] then return "zalozony pancerz" end
            end
        end
    end
end

-- Riding is one skill: a higher tier replaces the lower spells.
local ridingRanks={[33388]=75,[33391]=150,[34090]=225,[34091]=300}
local function ridingSkill()
    if GetNumSkillLines and GetSkillLineInfo then
        for i=1,(GetNumSkillLines() or 0) do
            local name,header,_,rank=GetSkillLineInfo(i)
            if (not header or header==0) and key(name)=="riding" then return tonumber(rank) or 0 end
        end
    end
    return 0
end

-- Mounts can be in the companion tab, passives in the General tab.
local function knownSpells()
    local book,names,evidence,checked={},{},{},{}
    local tea
    local slotName=GetSpellName or GetSpellBookItemName
    local check=type(IsSpellKnown)=="function" and IsSpellKnown
    local ready=not not check
    if GetNumSpellTabs and GetSpellTabInfo then
        local tabs=tonumber(GetNumSpellTabs()) or 0
        local slots=0
        for tab=1,tabs do
            local _,_,offset,n=GetSpellTabInfo(tab)
            if type(offset)~="number" or type(n)~="number"
                or offset<0 or n<0 or offset%1~=0 or n%1~=0 then
                ready=false
            else
                slots=slots+n
                if (GetSpellLink or slotName) and n>0 then
                    local readable=false
                    local bookType=BOOKTYPE_SPELL or "spell"
                    for i=offset+1,offset+n do
                        local link,trade
                        if GetSpellLink then link,trade=GetSpellLink(i,bookType) end
                        local recipe=C.thistleTea(trade)
                        if recipe==nil then recipe=C.thistleTea(link) end
                        if recipe~=nil then tea=recipe end
                        local id=type(link)=="string" and tonumber(link:match("spell:(%d+)"))
                        if id and id>0 then
                            book[id]=true
                            readable=true
                            -- Some servers link a different ID for a passive.
                            if slotName and IsPassiveSpell and not passiveNames[id] then
                                local passive=IsPassiveSpell(i,bookType)
                                if passive and passive~=0 then
                                    local name=key(slotName(i,bookType))
                                    if name~="" then names[name]=true end
                                end
                            end
                        elseif (type(trade)=="string" and trade~="") or
                            (type(link)=="string" and link:find("trade:",1,true)) then
                            readable=true
                        elseif slotName then
                            -- Scan every unlinked slot, even after a readable one.
                            local name=key(slotName(i,bookType))
                            if name~="" then
                                readable=true
                                names[name]=true
                            end
                        end
                    end
                    if GetSpellLink and not readable then ready=false end
                end
            end
        end
        -- During login or a zone change the spellbook may not be populated.
        -- Positive evidence remains useful. A negative result is inconclusive.
        if slots==0 or (GetSpellLink and not next(book)) then ready=false end
    end
    if GetNumCompanions and GetCompanionInfo then
        for i=1,(GetNumCompanions("MOUNT") or 0) do
            local _,_,id=GetCompanionInfo("MOUNT",i)
            if tonumber(id) then book[tonumber(id)]=true end
        end
    end
    local function known(id)
        if book[id] then return true end
        local value=check and check(id)
        if value and value~=0 then return true end
        if id==9513 then return tea end
        local tier=ridingRanks[id]
        if tier then
            for spell,rank in pairs(ridingRanks) do
                local higher=rank>tier and (book[spell] or check and check(spell))
                if higher and higher~=0 then return true end
            end
            if ridingSkill()>=tier then evidence[id]="lista umiejetnosci" return true end
        end
        if passiveNames[id] and not checked[id] then
            checked[id]=true
            -- GetSpellInfo alone merely identifies the spell, not ownership.
            local localized=key(spellInfo(id))
            local aliases={[key(passiveNames[id])]=true}
            if localized~="" then aliases[localized]=true end
            if armorNames[id] then
                for _,alias in ipairs(armorNames[id]) do aliases[key(alias)]=true end
            end
            for name in pairs(aliases) do
                if names[name] then evidence[id]="ksiega zaklec" break end
            end
            if not evidence[id] and armorNames[id] then evidence[id]=armorEvidence(aliases) end
            if evidence[id] then book[id]=true return true end
        end
        if ready then return false end
        return nil
    end
    if known(20154) then book[21084]=true end
    return known,ready,evidence,names
end
local function seen(q,id)
    return q and q[id] and q[id]~=0
end
local function checkAny(known,ids)
    local flag=false
    for _,id in ipairs(ids) do
        local k=known(id)
        if k then return true end
        if k==nil then flag=nil end
    end
    return flag
end
local function spellName(id,fallback)
    local n,rank,icon=spellInfo(id)
    if id==28272 then n=(n or "Polymorph").." ("..(rank and rank~="" and rank or "Pig")..")" end
    return n or C.rankNames[id] or fallback,icon
end
local function firstLine(a)
    return a:match("^[^\n]+") or a
end
local function keep(page,row)
    page[#page+1]=row
end
local function less(a,b)
    if a.prio~=b.prio then return a.prio<b.prio end
    if a.level~=b.level then return a.level<b.level end
    if a.depth~=b.depth then return a.depth<b.depth end
    if a.title~=b.title then return a.title<b.title end
    return a.id<b.id
end
local function missingStatus(ok,future)
    if ok then return "Znana","green" end
    if future then return "Od poz. "..future,"dim" end
    if ok==nil then return "Nieznany","dim" end
    return "Brakuje","orange"
end

local function selectRoutes(db,u,q,log,pending)
    local routes,groups,eligible,idx,score={},{},{},{},{}
    local function fits(v)
        if has(v[3],u.bit) then return true end
        -- Some servers allow Mirror Lake for other Alliance mages. It
        -- excludes 1880 and 9595, but its optional referral 1860 does not.
        return v[1]==1861 and u.faction=="Alliance" and (pending[1861] or seen(q,1861))
    end
    -- If a character started more than one route, prefer a route that
    -- awarded its spell, then actual progress, then the race default.
    local progress={}
    for _,v in ipairs(db.quests) do
        local branch=v[10][2]
        -- A referral alone must not select a branch with no eligible main quest.
        if branch and v[5]=="main" and (fits(v) or log[v[1]]) then
            progress[branch]=progress[branch] or 0
            if seen(q,v[1]) then
                progress[branch]=progress[branch]+2+(v[9][1] and 100 or 0)
            end
        end
    end
    for _,v in ipairs(db.quests) do
        local id,rt=v[1],v[10]
        idx[id]=v
        -- A faction/race transfer can leave old IDs in the server history.
        if seen(q,id) then eligible[id]=true end
        -- Some servers offer all three Brutal Armor referrals to the Horde.
        -- Keep non-default variants visible in Extras, outside the count.
        if id>=1839 and id<=1841 and u.faction=="Horde" then eligible[id]=true end
        if fits(v) or log[id] then
            eligible[id]=true
            local evidence=log[id] and 10000 or pending[id] and 5000 or seen(q,id) and 1000 or 0
            if rt[1] and progress[rt[2]]~=nil then
                local g,k=rt[1],rt[2]
                local sc=evidence+progress[k]+(has(rt[3],u.bit) and 1 or 0)
                -- A referral can remain in the log after a different
                -- exclusive route has been selected. Prefer actual progress.
                if v[5]=="main" and evidence>0 then sc=sc+20000 end
                if v[5]=="old" and not log[id] then sc=0 end
                if sc>0 and sc>(score[g] or -1) then routes[g],score[g]=k,sc end
            end
            if v[7]>0 then
                local g=v[7]
                local sc=evidence>0 and evidence or v[5]=="old" and -1 or 1
                if (id==1532 and u.bit==32) or ((id==1794 or id==7670) and u.bit==4) then sc=sc+1 end
                if not groups[g] or groups[g][1]<sc then groups[g]={sc,id} end
            end
        end
    end
    local chosen={}
    for id in pairs(eligible) do
        local v=idx[id]
        local rt=v[10]
        chosen[id]=not not (log[id] or (fits(v) and
            (not rt[1] or routes[rt[1]]==rt[2]) and (v[7]==0 or groups[v[7]][2]==id)))
    end
    return idx,eligible,chosen,score,routes
end

function C.audit(history,logged,pending)
    local u=unit()
    local db=C.data[u.class]
    if not db or not u.bit then return nil end
    local known,haveSpells,evidence,slotNames=knownSpells()
    local log=logged or logIndex()
    pending=pending or {}
    local idx,eligible,chosen,routeScore,routes=selectRoutes(db,u,history,log,pending)
    -- Resolve faction-specific steps before linking the common parts.
    local setPath={}
    for _,v in ipairs(db.quests) do
        local step=C.dungeonSet[v[1]]
        if step and has(v[3],u.bit) then setPath[step]=v[1] end
    end
    for _,v in ipairs(db.context) do idx[v[1]],chosen[v[1]]=v,true end
    local out={unit=u, pages={{},{},{},{},{},{}}, quests=0, skills=0, trainer=0, start=0, completed=0, current=0,
        pending=next(pending)~=nil, tracked=idx,
        haveHistory=history~=nil, haveSpells=haveSpells}
    local missing,quests,rewards,training,extras,initial=unpack(out.pages)
    local questRows,rewardFor,info,byID={},{},{},{}
    local bookFor,sources={},{}
    for _,b in ipairs(db.books) do bookFor[b[1]]=b end
    for _,v in ipairs(db.rewards) do info[v[1]]=v end
    local function givers(v)
        local good,other={},{}
        for _,n in ipairs(v[8]) do
            local text=n[1]..(n[2]~="" and "  /  "..n[2] or "")
            keep(other,text)
            if n[3]==0 or (n[3]==1101 and u.faction=="Alliance") or (n[3]==690 and u.faction=="Horde") then
                keep(good,text)
            end
        end
        if #good==0 then good=other end
        if #good==0 then return "Brak potwierdzonego zleceniodawcy" end
        return table.concat(good,"\n")
    end
    local function unmet(v)
        local a={}
        for _,id in ipairs(v[6]) do
            local k=math.abs(id)
            if (not idx[k] or chosen[k]) and not seen(history,k) and not (id<0 and log[k]) then
                keep(a,k)
            end
        end
        return a
    end
    -- Some choices reward an item instead of unlocking a shared next quest.
    -- Use the exclusive group, limited to main quests this race can take.
    local options,otherStart={},{}
    for _,v in ipairs(db.quests) do
        local group=v[7]
        if group>0 and v[5]=="main" and has(v[3],u.bit) then
            options[group]=options[group] or {}
            keep(options[group],v[1])
        end
    end
    for _,pair in pairs(options) do
        if #pair==2 then
            local x,y=unpack(pair)
            otherStart[x],otherStart[y]=y,x
        end
    end
    local function openChoice(v)
        local id=v[1]
        local alt=otherStart[id]
        if alt and chosen[id] and not (log[id] or pending[id] or seen(history,id)
            or log[alt] or pending[alt] or seen(history,alt)
            or log[v[11]] or pending[v[11]] or seen(history,v[11])) then return idx[alt] end
    end
    -- Negative prerequisites describe a limited window while another quest
    -- is in the log. Completing that quest closes the window.
    local function limited(v)
        -- A riding quest only leads to a trainer. Its rank makes it pointless.
        if C.ridingQuest[v[1]] then
            local ok=known(C.ridingQuest[v[1]])
            if ok then return "Etap minal" end
            if ok==nil then return "Bez danych" end
        end
        -- Other introductions unlock the follow-up on their own. After that,
        -- AzerothCore no longer offers the skipped tome step.
        if v[1]==1642 or v[1]==1646 then
            if pending[v[11]] then return "Czekam na dane" end
            if log[v[11]] or seen(history,v[11]) then return "Etap minal" end
        end
        if otherStart[v[1]] and v[11]>0 then
            if pending[v[11]] then return "Czekam na dane" end
            if log[v[11]] or seen(history,v[11]) then return "Etap minal" end
        end
        for _,id in ipairs(v[6]) do
            if id<0 and not log[-id] then
                if pending[-id] then return "Czekam na dane" end
                if seen(history,-id) then return "Etap minal" end
            end
        end
    end
    -- Repeatable helpers have additional quest-state conditions in AzerothCore.
    -- Only describe access from known quest states. Inventory is not scanned.
    local function helperStatus(id)
        if id==1641 then
            if seen(history,1642) then return "Etap minal" end
            if log[1642] then return "Ksiega uzyta" end
            if pending[1642] then return "Czekam na dane" end
        elseif id==1645 then
            if seen(history,2997) or seen(history,2999) or seen(history,3000) then return end
            if pending[2997] or pending[2999] or pending[3000] then return "Czekam na dane" end
            if history then return "Dalszy etap" end
        elseif id==1789 or id==1790 then
            local before,after=id==1789 and 1779 or 1781,id==1789 and 1783 or 1786
            if seen(history,after) then return "Etap minal" end
            if pending[after] or pending[before] then return "Czekam na dane" end
            if history and not seen(history,before) then return "Dalszy etap" end
        elseif id==1462 or id==1463 then
            local after=id==1462 and 1521 or 1518
            if seen(history,after) or log[after]=="Do oddania" then return "Etap minal" end
            if pending[after] then return "Czekam na dane" end
        end
    end
    -- Follow a referral only while it is actually in progress. Never turn
    -- every optional starting point into a requirement. Two rogue routes
    -- have a second introduction before reaching the common destination.
    local liveIntro={}
    for _,v in ipairs(db.quests) do
        local id=v[1]
        if v[5]=="lead" and (log[id] or pending[id]) and
           (has(v[3],u.bit) or (id>=1839 and id<=1841 and u.faction=="Horde")) then
            local to=idx[v[11]]
            for hop=1,2 do
                if not to or not eligible[to[1]] or seen(history,to[1]) or log[to[1]] or pending[to[1]] then break end
                local prior=liveIntro[to[1]]
                if not prior or (log[id] and not log[prior[1]]) then liveIntro[to[1]]=v end
                if to[5]~="lead" then break end
                to=idx[to[11]]
            end
        end
    end
    local function destination(v)
        if log[v[1]] and log[v[1]]~="Nieudane" and C.introEnd[v[1]] then return C.introEnd[v[1]] end
        return givers(v)
    end
    -- If the server has not supplied history, follow only confirmed
    -- log entries. Never infer that all earlier steps are missing.
    local function visiblePredecessor(v)
        if not chosen[v[1]] or log[v[1]] or pending[v[1]] then return v,0 end
        local queue,distance={v},{[v[1]]=0}
        local pos=1
        while pos<=#queue do
            local cur=queue[pos]
            pos=pos+1
            local intro=liveIntro[cur[1]]
            if intro then return intro,distance[cur[1]]+1 end
            for _,p in ipairs(cur[6]) do
                local prev=idx[p]
                if p>0 and prev and chosen[p] and not distance[p] and
                   (prev[5]=="main" or prev[5]=="context") then
                    distance[p]=distance[cur[1]]+1
                    if log[p] or pending[p] then return prev,distance[p] end
                    keep(queue,prev)
                end
            end
        end
        return v,0
    end
    local function start(v)
        if not history then
            if next(log) or next(pending) then return visiblePredecessor(v) end
            return v,0
        end
        local cur,depth,t=v,0,{}
        while not log[cur[1]] and not pending[cur[1]] and not seen(history,cur[1]) and depth<60 do
            t[cur[1]]=true
            local live=chosen[cur[1]] and liveIntro[cur[1]]
            if live then return live,depth+1 end
            local id=unmet(cur)[1]
            local lead=C.introPrev[cur[1]]
            if not id and lead and chosen[cur[1]] and eligible[lead] and not seen(history,lead) then
                return idx[lead],depth+1
            end
            if not id or not idx[id] or t[id] or limited(idx[id]) then break end
            local optional=cur[5]=="extra" and idx[id][5]=="extra"
            if idx[id][5]~="main" and idx[id][5]~="context" and not optional then break end
            cur=idx[id]
            depth=depth+1
        end
        return cur,depth
    end
    local function label(v)
        local alt=openChoice(v)
        return v[4].."  #"..v[1]..(alt and " lub #"..alt[1] or "")
    end
    local function riding(n)
        if n>=300 then return known(34091) end
        return known(33391) or known(34090) or known(34091)
    end
    -- Some chains only specify a prerequisite on the later quest. Show
    -- these links as hints without making them new requirements.
    local helpers,following={},{}
    for _,v in ipairs(db.quests) do
        if chosen[v[1]] then
            for _,p in ipairs(v[6]) do
                if p<0 then
                    helpers[-p]=helpers[-p] or {}
                    keep(helpers[-p],v)
                elseif v[5]=="main" and idx[p] and idx[p][5]=="main" and
                       chosen[p] and idx[p][11]~=v[1] then
                    following[p]=following[p] or {}
                    keep(following[p],v)
                end
            end
        end
    end
    for _,v in ipairs(db.quests) do
        local id,lv,_,title,kind=v[1],v[2],v[3],v[4],v[5]
        if eligible[id] then
            local selected=chosen[id]
            local old=kind=="old"
            local done=seen(history,id)
            local active=log[id]
            local regular=selected and kind=="main"
            local future=lv>u.level
            local gated=v[12]>0 and not riding(v[12])
            local window=limited(v)
            -- Riding can change the number of eligible druid quests.
            -- Keep counts for other classes and for already resolved steps.
            if gated and not haveSpells and regular and not active and not done
                and not future and not window and not pending[id] then
                out.unknownQuestGate=true
            end
            local incomplete=(active~=nil and (regular or kind=="lead")) or
                (regular and history~=nil and not pending[id] and not done and not future and not gated and not window)
            local giver=givers(v)
            local first,depth=start(v)
            local pre=unmet(v)
            local details={}
            local needs={}
            local status,color
            if active then status,color=active,active=="Do oddania" and "green" or "blue"
            elseif pending[id] then status,color="Czekam na dane","dim"
            elseif done then status,color="Oddane","green"
            elseif old then status,color="Archiwalne","dim"
            elseif not selected then status,color="Inna sciezka","dim"
            elseif window then status,color=window,"dim"
            elseif future then status,color="Od poz. "..lv,"dim"
            elseif kind=="rep" then status,color=helperStatus(id) or (history and "Powtarzalne" or "Bez danych"),"dim"
            elseif not history then status,color="Bez danych","dim"
            elseif kind=="lead" then status,color="Wprowadzenie","dim"
            elseif gated then status,color=haveSpells and "Riding "..v[12] or "Bez danych","dim"
            elseif #pre>0 or depth>0 then status,color="Dalszy etap","dim"
            else status,color="Brak wpisu","orange" end
            local sub=firstLine(giver)
            local alt=openChoice(v)
            if alt then
                if alt[4]~=title then title=title.." lub "..alt[4] end
                if status=="Brak wpisu" then status="Do wyboru" end
                sub="Wybierz jedno zadanie / #"..id.." lub #"..alt[1]
                keep(details,"Wystarczy jedno z dwoch zadan. Druga mozliwosc / "..label(alt).."\n"..firstLine(givers(alt)))
            elseif window and C.ridingQuest[id] then
                if window=="Etap minal" and not active and not done then sub="Niepotrzebne. Znasz juz ten stopien Riding." end
            elseif window and (otherStart[id] or not v[6][1]) and not active and not done and selected then
                sub="Nastepny etap / "..label(idx[v[11]])
            elseif window and not active and not done and selected then
                sub="Dostepne tylko podczas zadania #"..math.abs(v[6][1])
            elseif (history or depth>0) and not old and not done and not active and selected and not future and not pending[id] then
                if pending[first[1]] then sub="Czekam na potwierdzenie zadania #"..first[1]
                elseif depth>0 and log[first[1]] then sub=log[first[1]].." / "..label(first)
                elseif depth>0 and first[5]=="lead" then sub="Sprawdz wprowadzenie / "..label(first)
                elseif depth>0 then sub="Zacznij od: "..label(first)
                elseif #pre>0 then sub="Sprawdz wymaganie: #"..pre[1] end
            end
            local chest=C.chest[id]
            local setStep=C.dungeonSet[id]
            local nextID=v[11]
            if setStep then
                keep(details,"Dungeon Set 2 / T0.5 / etap "..setStep.."/29")
                keep(details,"Opcjonalna seria ulepszen zestawu klasowego. Poza licznikiem brakow.")
                nextID=setPath[setStep+1] or 0
            elseif id==9250 or id==9251 or v[7]==9257 then
                keep(details,"Atiesh / seria historyczna. W standardowym WotLK nie mozna juz zdobyc odlamkow.")
                if id==9250 then keep(details,"Frame of Atiesh #22727 / z 40 odlamkow Splinter of Atiesh #22726.") end
            elseif id==12781 then
                keep(details,"Ebon Hold Gift Voucher #39713 / edycja kolekcjonerska")
                keep(details,"Jesli masz kupon, uzyj go i oddaj u Siouxsie the Banshee w Ebon Hold. Dostepnosc zalezy od serwera.")
                keep(details,"Opcjonalne zadanie poza licznikiem brakow.")
            elseif v[13] then
                keep(details,"Shadowmourne / etap "..v[13].."/10 / Icecrown Citadel")
                keep(details,"Opcjonalna seria dla wojownika, paladyna i rycerza smierci. Poza licznikiem brakow.")
                if id==24748 then
                    keep(details,"Przed oddaniem sprawdz lup z Lich Kinga. Sealed Chest #51315 rozpoczyna Personal Property #24914.")
                end
            elseif chest then
                keep(details,"Shadowmourne / opcjonalne zadania ze skrzyni / Icecrown Citadel")
                if id==24914 then
                    keep(details,"W AzerothCore walcz z Lich Kingiem z zalozonym Shadowmourne i zadaniem #24748 w dzienniku.")
                    keep(details,"Jesli masz juz Sealed Chest #51315, uzyj jej i zanies do Highlorda Dariona Mograine'a.")
                    keep(details,"Otworz otrzymana skrzynie. Piec kolejnych zadan mozesz oddawac w dowolnej kolejnosci.")
                else
                    keep(details,"W Unsealed Chest #51316 znajdziesz "..chest[2].." #"..chest[1]..".")
                end
                keep(details,"Nagroda / "..chest[4].." #"..chest[3])
                if id==24915 then
                    keep(details,"Crimson Deathcharger #73313 / "..(known(73313) and "znany wierzchowiec" or "sprawdz liste wierzchowcow"))
                end
            elseif kind=="rep" then keep(details,"Zadanie powtarzalne. Historia nie potwierdza wszystkich wykonan.")
            elseif old then keep(details,"Wpis historyczny lub bez pewnego startu w 3.3.5a.")
            elseif not selected then keep(details,"Alternatywa poza wybrana sciezka.")
            elseif kind=="lead" then
                keep(details,active and "Aktywne wprowadzenie liczy sie w brakach do czasu oddania lub porzucenia."
                    or "Wprowadzenie lub opcjonalny wariant. Poza licznikiem brakow.")
            elseif kind=="extra" then keep(details,"Zadanie spoza kategorii klasowej, np. wymiana zestawu.") end
            if C.questNotes[id] then keep(details,C.questNotes[id]) end
            if kind=="lead" then
                keep(details,"Zakonczenie / "..C.introEnd[id])
                if active and active~="Nieudane" then sub="Zakonczenie / "..C.introEnd[id] end
                if id==1793 or id==1794 then
                    keep(details,"Uzyj Tome of Valor #6776 z torby.")
                elseif v[11]==1642 or v[11]==1646 then
                    keep(details,"Odbierz ksiege z zadania #"..(v[11]-1).." i uzyj jej w torbie.")
                end
            end
            if v[12]>0 then keep(details,"Wymagana umiejetnosc Riding: "..v[12]) end
            if v[6][1] then
                for _,p in ipairs(v[6]) do
                    local z=math.abs(p)
                    if not idx[z] or chosen[z] then
                        keep(details,(p<0 and "W trakcie: " or "Poprzednie: ")..(idx[z] and label(idx[z]) or "#"..z))
                    end
                end
            end
            if idx[nextID] and chosen[nextID] and (old or idx[nextID][5]~="old") then
                keep(details,"Nastepne: "..label(idx[nextID]))
            elseif kind=="lead" and eligible[nextID] then
                keep(details,"Kolejny etap tego wariantu / "..label(idx[nextID]))
            end
            for _,later in ipairs(following[id] or {}) do
                local text=label(later)
                if id==4976 and later[1]==4964 and routeScore[7]==1 then
                    text=text.." lub "..label(idx[4975])
                end
                keep(details,"Dalszy etap / "..text)
            end
            for _,helper in ipairs(helpers[id] or {}) do
                keep(details,"W trakcie tego zadania / "..label(helper).."\n"..firstLine(givers(helper)))
                if id==1799 and routeScore[7]==1 then
                    keep(details,"Druga mozliwosc / "..label(idx[4963]).."\n"..firstLine(givers(idx[4963])))
                end
            end
            if depth>0 and not active and not done and not pending[first[1]] then
                local prefix=log[first[1]] and (log[first[1]].." / ") or
                    (first[5]=="lead" and "Sprawdz wprowadzenie / " or "Poczatek zaleglosci: ")
                keep(details,prefix..label(first).."\n"..firstLine(destination(first)))
            end
            for _,s in ipairs(v[9]) do
                local skill=info[s]
                local ok=checkAny(known,skill[3])
                keep(needs,skill[2]..(ok and " (+)" or ok==false and " (-)" or " (?)").." #"..s)
                if selected or (done and has(v[3],u.bit)) then
                    local before=rewardFor[s]
                    if not before or (done and (not seen(history,before[1]) or selected)) then rewardFor[s]=v end
                end
            end
            if #needs>0 then keep(details,"Umiejetnosci: "..table.concat(needs,", ")) end
            if id>=1839 and id<=1841 then
                keep(details,"Zaleznie od serwera Thun'grim oferuje wprowadzenie dla twojej rasy albo wszystkie trzy.")
            elseif id==1705 or id==1708 or id==1710 then
                keep(details,"Jesli po #1701 NPC nie oferuje zadania, sprawdz tez Furen's Armor #1782.")
            end
            if C.introPrev[id] then
                keep(details,"W AzerothCore najpierw oddaj "..label(idx[C.introPrev[id]])..". Na innych serwerach wprowadzenie moze byc opcjonalne.")
                if id==1842 or id==1844 or id==1846 then
                    keep(details,"Jesli Thun'grim nie oferuje wprowadzenia po #1838, sprawdz tez Brutal Hauberk #1848.")
                end
            end
            if id==1642 or id==1646 then
                keep(details,"Odbierz Tome of Divinity z zadania #"..(id-1)..". Uzyj ksiegi w torbie i oddaj zadanie przed kolejnym etapem.")
                if id==1646 then keep(details,"Jesli Tiza nie oferuje ksiegi, sprawdz wprowadzenie #2997, #2999 lub #3000.") end
            elseif id==1649 then
                keep(details,"Odbierz Tome of Valor z zadania #1793 lub #1794 i uzyj ksiegi w torbie.")
            elseif id==1783 or id==1786 then
                keep(details,"Po utracie Symbol of Life sprawdz zadanie #"..(id==1783 and 1789 or 1790)..".")
            elseif id==13622 then
                keep(details,"Val'anyr / 1/2 / Ulduar. Polacz 30 Fragment of Val'anyr #45038 i uzyj Shattered Fragments of Val'anyr #45039.")
            elseif id==13629 then
                keep(details,"Val'anyr / 2/2 / Ulduar. Po oddaniu Ancient History skorzystaj z Archivum Console.")
            elseif id==13794 or id==13795 then
                keep(details,"Wymaga oddania jednego z wariantow A Champion Rises na Argent Tournament.")
            end
            if id==5921 or id==5922 then keep(details,"Teleport otrzymujesz przy przyjeciu zadania.") end
            if id==1531 or id==1532 or id==9554 then keep(details,"Nagroda: Air Totem (przedmiot).") end
            if id==7647 or id==9737 or id==12687 or id==7631 then
                local ride=riding(150)
                keep(details,"Dodatkowo Journeyman Riding / "..(ride and "znane" or ride==false and "nie wykryto" or "brak danych"))
            end
            if id==12657 then keep(details,"Dominion Over Acherus / efekt ruchu w Acherus, poza lista zaklec.") end
            if id==14100 or id==14111 then keep(details,"Nagroda / Totem of the Earthen Ring (przedmiot). Do wymiany przygotuj cztery totemy. Dodatek nie sprawdza torby.") end
            if id==2359 or id==2478 then
                keep(details,"Nagroda / Recipe: Thistle Tea #18160. Uzyj przepisu przy Cooking 60, aby poznac Thistle Tea #9513.")
            end
            if id==1103 then keep(details,"Pomocniczy etap na wypadek pominiecia rozmowy z zywiolakiem.") end
            if v[10][1]==7 then
                keep(details,"Wybor odlamka decyduje o zakonczeniu. Felhound - Dar'Orahil, Infernal - Noh'Orahil.")
                if selected and routeScore[7]==1 and not window then
                    -- Keep both IDs on the shared row until the shard is chosen.
                    alt=idx[id==4962 and 4963 or 4975]
                    title=title.." lub "..alt[4]
                    keep(details,"Alternatywa / "..label(alt).."\n"..firstLine(givers(alt)))
                    if status=="Brak wpisu" then status="Do wyboru" end
                    if id==4964 and seen(history,1799) and seen(history,4976) and not log[1799] then
                        status,color="Sprawdz wariant","dim"
                        sub="W historii brakuje informacji o wybranym odlamku."
                    end
                end
            end
            if active=="Zwiniete" then keep(details,"Rozwin dzial dziennika, aby sprawdzic aktualny stan.") end
            local priority=active and 2 or depth==0 and 3 or 4
            local row={kind="Quest",id=id,level=lv,title=title,sub=sub,status=status,color=color,depth=depth,chainStep=v[13],
              prio=priority,detail=table.concat(details,"\n"),giver=giver,missing=incomplete,done=done,active=active}
            if alt then row.ids=tostring(alt[1]) end
            if setStep then row.setStep=setStep end
            if id==9250 then row.ids="22727 22726" end
            if id==12781 then row.ids="39713" end
            if chest then
                row.chestID=id
                row.ids=chest[1].." "..chest[3]..(id==24915 and " 73313" or "")
            end
            row.search=title.." "..giver.." "..id.." "..table.concat(needs," ").." "..row.detail
            questRows[id]=row
            if regular or (selected and kind=="lead") or active then
                keep(quests,row)
                if v[9][1] then
                    row.relatedIDs=v[9]
                    for _,sid in ipairs(v[9]) do
                        sources[sid]=sources[sid] or {}
                        keep(sources[sid],id)
                    end
                end
                if regular and done and not active and not pending[id] then out.completed=out.completed+1 end
            end
            -- Optional series remain searchable in Extras while in the log.
            if kind=="extra" or (not regular and not (selected and kind=="lead") and not active) then
                keep(extras,row)
            end
            if incomplete then keep(missing,row) out.quests=out.quests+1 end
            if active then out.current=out.current+1 end
        end
    end
    for _,skill in ipairs(db.rewards) do
        local id=skill[1]
        local v=rewardFor[id]
        if v then
            local lv=v[2]
            local learned=checkAny(known,skill[3])
            local future=not learned and lv>u.level and lv
            local title,icon=spellName(id,skill[2])
            if skill[5]>1 then title=title.."  /  ranga "..skill[5] end
            local status,color=missingStatus(learned,future)
            local blocked=v[12]>0 and not riding(v[12]) and not learned and not future
            if blocked and haveSpells then status,color="Riding "..v[12],"dim" end
            local first=start(v)
            local detail={label(v).."  /  "..questRows[v[1]].status}
            if v[12]>0 then keep(detail,"Riding: "..v[12]) end
            local checkIntro=first~=v and first[5]=="lead" and not log[first[1]]
            if first~=v and not pending[first[1]] then
                keep(detail,(log[first[1]] and log[first[1]].." / " or checkIntro and "Sprawdz wprowadzenie / " or "Zacznij od: ")..label(first))
            end
            if id==18960 then keep(detail,"Otrzymujesz przy przyjeciu zadania.") end
            if id==53428 then keep(detail,"Po nauce sprawdz w Runeforging pierwsze dwie runy / Rune of Cinderglacier i Rune of Razorice.") end
            if skill[4]>0 then keep(detail,"Rowniez u trenera od poziomu "..skill[4]..".") end
            local book=bookFor[id]
            if book then keep(detail,"Inne zrodlo / "..book[4].."  #"..book[2].." (poz. "..book[3]..")") end
            if learned==false and seen(history,v[1]) then keep(detail,"Serwer potwierdza oddanie. Sprawdz ksiege zaklec i zasady serwera.") end
            local sub=(first==v and "Quest: " or "Zacznij od: ")..label(first)
            if checkIntro then sub="Sprawdz wprowadzenie / "..label(first) end
            if learned==false and seen(history,v[1]) then sub="Quest oddany / "..label(v) end
            if log[first[1]] then sub=log[first[1]].." / "..label(first) end
            if pending[first[1]] then sub="Czekam na potwierdzenie zadania #"..first[1] end
            if skill[4]>0 and skill[4]<=u.level then sub=sub.."  /  trener" end
            local row={kind="Umiejetnosc",id=id,level=lv,title=title,icon=icon,sub=sub,
                detail=table.concat(detail,"\n"),status=status,color=color,giver=destination(first),depth=0,
                prio=1,missing=learned==false and not future and not blocked,search=title.." "..id.." "..skill[2].." "..label(v).." "..sub.." "..(book and book[4].." "..book[2] or "")}
            row.search=row.search.." "..row.giver
            -- One ability may be taught by more than one visible quest.
            -- Keep a single result and keep its primary route unchanged.
            row.relatedIDs={v[1]}
            for _,qid in ipairs(sources[id] or {}) do
                if qid~=v[1] then
                    keep(row.relatedIDs,qid)
                    local other=label(idx[qid])
                    row.detail=row.detail.."\nInne zadanie z ta umiejetnoscia / "..other
                    row.search=row.search.." "..other.." "..givers(idx[qid])
                end
            end
            if log[first[1]] and first[5]=="lead" then row.search=row.search.." "..givers(first) end
            if first~=v then row.search=row.search.." "..givers(v) end
            keep(rewards,row)
            row.ids=table.concat(skill[3]," ")..(book and " "..book[2] or "")
            byID[id]=row
            if row.missing then keep(missing,row) out.skills=out.skills+1 end
        end
    end
    -- Optional tomes belong in Extras. An alternate source for a quest spell
    -- is already attached to the original row above.
    for _,b in ipairs(db.books) do
        local id,item,lv,book,base,variant,vendor=unpack(b)
        if id==9513 then
            local quest=idx[u.faction=="Alliance" and 2359 or 2478]
            local title,icon=spellName(id,base)
            local learned=known(id)
            local detail=book.."  #"..item.."  /  Cooking 60\nNagroda za "..label(quest).." (poz. "..lv..")."
                .."\nOddanie zadania nie potwierdza uzycia przepisu."
                ..(learned==nil and "\nNie udalo sie odczytac listy przepisow Cooking. Sprawdz ja w grze."
                    or "\nOdczyt - lista przepisow Cooking.")
            local row={kind="Przepis",id=id,level=lv,title=title,icon=icon,sub=book.."  /  Cooking 60",
                detail=detail,depth=0,prio=6,missing=false,ids=tostring(item),search="przepis "..title.." "..detail}
            if learned or C.tick(row) then row.status,row.color="Znana","green"
            elseif learned==false then row.status,row.color="Brak przepisu","blue"
            else row.status,row.color="Sprawdz Cooking","dim" end
            keep(extras,row)
        elseif not byID[id] then
            local title,icon=spellName(id,base)
            if variant~="" then title=title.." ("..variant..")" end
            local learned=known(id)
            local status,color=missingStatus(learned,lv>u.level and lv)
            if learned==false and lv<=u.level then status,color="Nieznana / opcja","blue" end
            local detail="Opcjonalna zdolnosc z przedmiotu. Poza licznikiem brakow.\n"..book.."  #"..item
            if id==61024 then detail=detail.."\nWymaga Arcane Intellect." end
            if id==61316 then detail=detail.."\nWymaga Arcane Brilliance." end
            local kind,sub,tag="Z ksiegi",book.."  #"..item,"ksiega "
            if vendor then
                kind,sub,tag="Wierzchowiec",vendor,"wierzchowiec "..vendor.." "
                detail="Opcjonalny wierzchowiec klasowy od sprzedawcy. Poza licznikiem brakow.\n"
                    ..book.."  #"..item.."\n"..vendor
            end
            keep(extras,{kind=kind,id=id,level=lv,title=title,icon=icon,sub=sub,
                detail=detail,
                status=status,color=color,depth=0,prio=6,missing=false,
                ids=tostring(item),search=tag..title.." "..base.." "..book.." "..id.." "..item})
        end
    end
    -- Bought from a class trainer through a dialogue, so it is on no trainer's list.
    if GetNumTalentGroups then
        local learned=C.dualSpec(known)
        local row={kind="Dodatek",id=63624,level=40,title="Dual Talent Specialization",
            icon="Interface\\Icons\\INV_Misc_Book_09",sub="Trener klasowy / opcja w rozmowie",
            detail="Drugi zestaw talentow. Od poziomu 40 za 1000 sztuk zlota u trenera swojej klasy.\n"
                .."Wybierasz go w rozmowie z trenerem, a nie na liscie umiejetnosci. Poza licznikiem brakow.\n"
                .."Odczyt - gra podaje "..(learned and "dwa zestawy talentow." or "jeden zestaw talentow."),
            depth=0,prio=6,missing=false,
            search="dual talent specialization drugi zestaw talentow spec 63624"}
        if not learned and u.level<40 then row.status,row.color="Od poz. 40","dim"
        elseif learned or C.tick(row) then row.status,row.color="Znana","green"
        else row.status,row.color="Brak / opcja","blue" end
        keep(extras,row)
    end
    local missingStart={}
    for _,skill in ipairs(db.initial) do
        local id,base,ranks,lv,passive=unpack(skill)
        local learned=checkAny(known,ranks)
        local title,icon=spellName(id,base)
        local status,color=missingStatus(learned,lv>u.level and lv)
        local sub=passive and "Pasywna zdolnosc startowa" or "Umiejetnosc startowa klasy"
        local detail="Wystarczy dowolna ranga. Jesli jej brakuje, sprawdz ksiege zaklec i zasady serwera."
        if id==5019 then
            sub="Atak rozdzka / Wands"
            detail="W ksiedze zaklec sprawdz Shoot dla rozdzek (#5019). Strzal z luku, kuszy lub broni palnej ma inne ID."
        elseif id==2764 then
            sub="Rzut bronia / Thrown"
            detail="Sprawdz Throw w ksiedze zaklec oraz umiejetnosc Thrown. Dostepnosc broni miotanej na starcie zalezy od serwera."
        elseif passive then
            detail="Postac otrzymuje te zdolnosc automatycznie. Jesli jej brakuje, sprawdz ksiege zaklec i zasady serwera."
            if id==59879 or id==59921 then
                detail=detail.."\nSprawdzam pasywny czar w ksiedze postaci. Stan choroby na celu nie wplywa na wynik."
            end
        end
        if evidence[id] then detail=detail.."\nPotwierdzenie - "..evidence[id] end
        local row={kind="Startowa",id=id,level=lv,title=title,icon=icon,sub=sub,detail=detail,
            status=status,color=color,depth=0,prio=1,missing=learned==false and lv<=u.level,
            ids=table.concat(ranks," "),search=title.." "..base.." "..table.concat(ranks," ")}
        keep(initial,row)
        if row.missing then
            missingStart[id]=row
            if id==20154 then missingStart[21084]=row end
            keep(missing,row) out.start=out.start+1
        end
    end
    -- Trainer requirements can refer to an earlier rank of a different spell.
    local satisfied,names,suffix={},{},{}
    for _,course in ipairs(db.courses) do
        if has(course[3],u.bit) then
            local have=false
            for i=#course[6],1,-1 do
                local step=course[6][i]
                local id=step[1]
                have=have or known(id)
                satisfied[id]=have
                names[id]=C.rankNames[id] or course[2]
                if #course[6]>1 then suffix[id]=" (ranga "..step[3]..")" end
            end
            satisfied[course[1]]=have or known(course[1])
            -- The first rank may be a quest reward, absent from trainer records.
            if not names[course[1]] then names[course[1]]=course[2] end
        end
    end
    local function requirement(id)
        return (spellInfo(id) or names[id] or "")..(suffix[id] or "").." #"..id
    end
    local function rideOK(step)
        return (step[4]==0 or riding(step[4])) and (step[5]==0 or known(step[5]) or riding(150))
    end
    for _,course in ipairs(db.courses) do
        local root,base,mask,gate,portal,steps=unpack(course)
        if has(mask,u.bit) then
            local current=known(root) and 1 or 0
            local currID=current>0 and root
            local best,available
            local ids={tostring(root)}
            for _,step in ipairs(steps) do
                keep(ids,tostring(step[1]))
                if known(step[1]) and current<=step[3] then current,currID=step[3],step[1] end
                if step[2]<=u.level then
                    best=step
                    if rideOK(step) then available=step end
                end
            end
            local choice=available and current<available[3] and available or best or steps[1]
            if gate==0 or known(gate) or (gate==root and current>0) then
                local id,lv,rank,ride,prereq=unpack(choice)
                local future=not best and lv
                local blocked=not rideOK(choice) and current<rank
                local missingBase=current==0 and byID[root] and byID[root].missing and id~=root
                local ok=current>=rank
                local state=ok
                if not ok and not haveSpells then state=nil end
                local status,color=missingStatus(state,future)
                local title,icon=spellName(id,base)
                local sub=portal==1 and "Trener portali" or "Trener klasowy"
                local detail,dependencies={},{}
                local giver
                if portal==2 then
                    local info=C.riding[id]
                    local list=C.ridingTrainers(id,u)
                    sub="Trener Riding  /  "..info[1].."  /  "..(list[1] or "?")
                    giver=table.concat(list,"\n")
                    keep(detail,"Riding / "..info[2]..". Cena podstawowa "..info[1]..", reputacja daje znizke.")
                    if not ok then
                        keep(detail,C.ridingHints[u.class] and C.ridingHints[u.class][id])
                        if id==54197 then
                            keep(detail,"Od poziomu 68 zastepuje je Tome of Cold Weather Flight #49177. Kupuje go postac, ktora zna juz Cold Weather Flying (Hira Snowdawn, Dalaran, 1000 g), i wysyla poczta.")
                        end
                    end
                end
                local linked=missingStart[root]
                if root==53341 or root==53343 then
                    keep(detail,"Sprawdz Runeforging po zadaniu The Emblazoned Runeblade #12619. To jedna z dwoch poczatkowych run.")
                end
                if root==674 and u.class=="ROGUE" then
                    keep(detail,"W 3.3.5a lotrzyk zna Dual Wield od poziomu 1. Poziom 10 dotyczy oferty trenera.")
                end
                local nextRank,need,needRank
                for _,step in ipairs(steps) do
                    -- A quest can grant a higher rank before the trainer
                    -- offers it (Swift Flight Form at level 70).
                    local questRow=byID[step[1]]
                    if questRow and questRow.missing then linked=questRow end
                    if step[3]>current and step[3]<=rank then
                        nextRank=nextRank or step[3]
                        local req=step[6]
                        if req>0 and not satisfied[req] and not known(req) then
                            if not need then need,needRank=req,step[3] end
                            keep(dependencies,"Wymagana umiejetnosc dla rangi "..step[3].." / "..requirement(req))
                        end
                    end
                end
                local ranked=(#steps>1 or rank>1)
                if ranked and (haveSpells or ok) then
                    if current>rank then
                        sub="Znana ranga "..current.."  /  u trenera do rangi "..rank
                    else
                        sub=sub.."  /  ranga "..current.." / "..rank
                    end
                    local list={}
                    for _,z in ipairs(steps) do
                        if z[3]>current and z[3]<=rank and z[2]<=u.level then
                            keep(list,z[3].." (poz. "..z[2]..")")
                        end
                    end
                    if #list>0 then keep(detail,"Do nauki: "..table.concat(list,", ")) end
                end
                if currID then
                    local knownName=spellInfo(currID) or C.rankNames[currID] or (info[currID] and info[currID][2]) or base
                    keep(detail,"Znane: "..knownName.."  #"..currID)
                end
                if gate~=0 then keep(detail,"Wymaga talentu: "..(spellInfo(gate) or base)) end
                if ride~=0 or prereq~=0 then keep(detail,"Wymagany Riding: "..(ride~=0 and ride or 150)) end
                if ridingRanks[id] and not ok then
                    keep(detail,"Jesli masz juz Riding, rozwin liste umiejetnosci (K) i wpisz /klasa odswiez.")
                end
                if choice~=best and best then keep(detail,"Kolejna forma wymaga Riding "..best[4]..".") end
                for _,line in ipairs(dependencies) do keep(detail,line) end
                if blocked and not future and haveSpells then status,color="Riding","dim" end
                if missingBase and not future then
                    local quest=rewardFor[root]
                    if quest and seen(history,quest[1]) then
                        status,color="Brak podstawy","orange"
                        keep(detail,"Quest juz oddany. Sprawdz podstawowa umiejetnosc w ksiedze zaklec.")
                    else
                        status,color="Najpierw quest","dim"
                    end
                    keep(detail,byID[root].sub)
                end
                if byID[id] and byID[id]~=linked then keep(detail,byID[id].sub) end
                local lacks=state==false and not future and not blocked and not missingBase
                if lacks and current>0 then status="Nowa ranga" end
                -- A later rank may need a higher Blessing or Roots even when
                -- the trainer can already teach one or more earlier ranks.
                local partial=lacks and need and needRank>nextRank
                if partial then
                    local ready=nextRank==needRank-1 and "ranga "..nextRank or "rangi "..nextRank.."-"..(needRank-1)
                    sub="Teraz "..ready.."  /  dodatkowy wymog od rangi "..needRank
                elseif lacks and need then
                    status="Warunek nauki"
                    sub="Najpierw "..requirement(need)
                    if byID[need] and byID[need].missing then
                        keep(detail,byID[need].title.." / "..byID[need].sub)
                    end
                end
                if evidence[id] then keep(detail,"Potwierdzenie - "..evidence[id]) end
                local row={kind="Trener",id=id,level=lv,title=title,icon=icon,sub=sub,detail=table.concat(detail,"\n"),
                   color=color,status=status,depth=0,prio=5,missing=lacks,giver=giver,ids=table.concat(ids," "),search=(giver and "riding jezdziectwo " or "")..base.." "..title.." "..table.concat(ids," ").." "..sub}
                if giver then row.search=row.search.." "..giver end
                if armorNames[id] then row.search=row.search.." "..table.concat(armorNames[id]," ") end
                if partial then row.search=row.search.." "..table.concat(dependencies," ") end
                keep(training,row)
                if lacks and linked then
                    -- Keep a single alert, including the path to the top trainer rank.
                    local trainerHint=sub.."  #"..id
                    if linked.level>lv and linked.id~=id then
                        trainerHint=trainerHint.." / "..title.." (poz. "..lv..")"
                    end
                    linked.detail=linked.detail.."\n"..trainerHint
                    if #detail>0 then linked.detail=linked.detail.."\n"..table.concat(detail,"\n") end
                    linked.search=linked.search.." "..row.search
                    linked.ids=linked.ids.." "..row.ids
                elseif lacks then
                    keep(missing,row) out.trainer=out.trainer+1
                end
            end
        end
    end
    out.questRows=questRows
    -- One missing ability can also appear in the trainer's list. The total
    -- is unique, but the trainer subtotal includes every missing course.
    out.abilities=#missing-out.quests
    out.atTrainer=0
    for _,row in ipairs(training) do
        if row.missing then out.atTrainer=out.atTrainer+1 end
    end
    for i,page in ipairs(out.pages) do
        if i~=1 then
            table.sort(page,function(a,b)
                if a.level~=b.level then return a.level<b.level end
                local x,y=a.chainStep or a.chestID or a.setStep,b.chainStep or b.chestID or b.setStep
                if x or y then return (x or 0)<(y or 0) end
                if a.depth~=b.depth then return a.depth<b.depth end
                if a.title~=b.title then return a.title<b.title end
                return a.id<b.id
            end)
        else table.sort(page,less) end
    end
    -- Series are only needed on screen, and this runs on every quest log event.
    out.needChains=function()
        out.needChains=nil
        C.buildChains(out,db,{history=history,log=log,pending=pending,chosen=chosen,routes=routes,
            idx=idx,givers=givers,info=info})
    end
    -- Proficiencies have a separate total. Throw and Shoot are class attacks.
    out.pages[7],out.weapons=C.weaponPage(u,known,slotNames)
    return out
end

function C.counts(o)
    local q=o.haveHistory and not o.pending and not o.unknownQuestGate and o.quests or "?"
    if not o.haveSpells then return q,"?","?" end
    return q,o.abilities,o.atTrainer
end
