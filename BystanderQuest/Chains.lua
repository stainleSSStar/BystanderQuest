-- Quest series for the "Zadania" and "Pozostale" tabs: ordered steps, where a
-- series starts and ends, and whether it is meant for this character at all.
local C=BystanderQuest
local raceNames={
    {"Human",1},{"Dwarf",4},{"Night Elf",8},{"Gnome",64},{"Draenei",1024},
    {"Orc",2},{"Undead",16},{"Tauren",32},{"Troll",128},{"Blood Elf",512},
}
local ALLIANCE=5 -- the first five entries
-- Races that can be this class in 3.3.5a.
local classRaces={WARRIOR=1279, PALADIN=1541, HUNTER=1710, ROGUE=735, PRIEST=1693,
    DEATHKNIGHT=1791, SHAMAN=1186, MAGE=1745, WARLOCK=595, DRUID=40}
-- Spare copies of quest items have no link to the series in the server data.
local helperOf={[1641]=1642,[1645]=1646,[1789]=1783,[1790]=1786,[1462]=1521,[1463]=1518}
local helperAfter={[1789]=1779,[1790]=1781}
-- Series named after something better known than their first quest.
local seriesNames={[8921]="Dungeon Set 2 (T0.5)",[24549]="Shadowmourne",[24914]="Shadowmourne: skrzynia Sealed Chest",
    [9250]="Atiesh, Greatstaff of the Guardian",[13622]="Val'anyr, Hammer of Ancient Kings",
    [12593]="Strefa startowa rycerza smierci",[14100]="Totemy szamana (Earth, Fire, Water, Air)",
    [14111]="Totemy szamana (Earth, Fire, Water, Air)"}
for _,id in ipairs({24553,24564,24594,24595,24596,24598}) do seriesNames[id]="Quel'Delar" end
for id,rank in pairs(C.ridingQuest) do seriesNames[id]=rank==33388 and "Nauka jazdy (Riding)" or "Nauka latania (Riding)" end
-- Required quests that belong to no class and are not in Data.lua.
local outside={
    [8315]="The Calling #8315  /  Geologist Larksbane, Silithus",
    [10124]="Forward Base: Reaver's Fall #10124  /  Sergeant Shatterskull, Hellfire Peninsula",
    [10143]="Expedition Point #10143  /  Sergeant Altumus, Hellfire Peninsula",
    [13086]="The Last Line Of Defense #13086  /  Siegemaster Fezzik, Icecrown",
    [24535]="Thalorien Dawnseeker #24535  /  Halduron Brightwing, Isle of Quel'Danas",
    [24563]="Thalorien Dawnseeker #24563  /  Halduron Brightwing, Isle of Quel'Danas",
}

local function has(mask,bit) return mask==0 or mask%(2*bit)>=bit end
local function common(a,b)
    if a==0 then return b elseif b==0 then return a end
    local m=0
    for _,r in ipairs(raceNames) do if has(a,r[2]) and has(b,r[2]) then m=m+r[2] end end
    return m>0 and m or nil
end
-- Names of the races of this class that a quest accepts, nil when there are none.
local function raceText(mask,class)
    local side,all={{},{}},{0,0}
    for i,r in ipairs(raceNames) do
        if has(classRaces[class],r[2]) then
            local s=i<=ALLIANCE and 1 or 2
            all[s]=all[s]+1
            if has(mask,r[2]) then side[s][#side[s]+1]=r[1] end
        end
    end
    local a,h=#side[1],#side[2]
    if a+h==0 then return nil end
    if a==all[1] and h==all[2] then return "wszystkie rasy" end
    local out={}
    for s,name in ipairs({"Przymierze","Horda"}) do
        if #side[s]==all[s] and all[s]>1 then out[#out+1]=name
        elseif #side[s]>0 then out[#out+1]=table.concat(side[s],", ") end
    end
    return table.concat(out,", ")
end
C.raceText=raceText

local function endOf(v) return C.questEnd[v[1]] or C.introEnd[v[1]] end
local function oneLine(s) return s and (s:gsub("\n"," lub ")) end

-- Every link between two quests of the same list, as from -> to.
local function eachLink(v,fn)
    for _,p in ipairs(v[6]) do fn(math.abs(p),v[1]) end
    if v[11]>0 then fn(v[1],v[11]) end
    if C.introPrev[v[1]] then fn(C.introPrev[v[1]],v[1]) end
    if helperOf[v[1]] then fn(v[1],helperOf[v[1]]) end
    if helperAfter[v[1]] then fn(helperAfter[v[1]],v[1]) end
end

local function split(list)
    local byID,parent={},{}
    for _,v in ipairs(list) do byID[v[1]]=v parent[v[1]]=v[1] end
    local function root(id)
        while parent[id]~=id do id=parent[id] end
        return id
    end
    local function join(a,b)
        if byID[a] and byID[b] then
            a,b=root(a),root(b)
            if a<b then parent[b]=a else parent[a]=b end
        end
    end
    local group={}
    for _,v in ipairs(list) do
        eachLink(v,join)
        -- Mutually exclusive quests belong to one series.
        if v[7]>0 then
            if group[v[7]] then join(group[v[7]],v[1]) else group[v[7]]=v[1] end
        end
    end
    local out,index={},{}
    for _,v in ipairs(list) do
        local r=root(v[1])
        if not index[r] then index[r]={} out[#out+1]=index[r] end
        table.insert(index[r],v)
    end
    return out
end

-- Previous quests first, and one branch to its end before the next one.
local function sorted(list)
    local byID,after,wait,seen={},{},{},{}
    for _,v in ipairs(list) do byID[v[1]],after[v[1]],wait[v[1]]=v,{},0 end
    for _,v in ipairs(list) do
        eachLink(v,function(a,b)
            local k=a.."-"..b
            if a~=b and byID[a] and byID[b] and not seen[k] then
                seen[k]=true
                table.insert(after[a],b)
                wait[b]=wait[b]+1
            end
        end)
    end
    local function rank(v) return C.dungeonSet[v[1]] or v[13] or 0 end
    local function before(a,b)
        if not b then return true end
        a,b=byID[a],byID[b]
        if rank(a)~=rank(b) then return rank(a)<rank(b) end
        local x,y=a[5]=="rep" and 0 or 1,b[5]=="rep" and 0 or 1
        if x~=y then return x<y end
        if a[2]~=b[2] then return a[2]<b[2] end
        return a[1]<b[1]
    end
    local out,used={},{}
    while #out<#list do
        local pick
        for i=#out,1,-1 do
            for _,id in ipairs(after[out[i][1]]) do
                if not used[id] and wait[id]<=0 and before(id,pick) then pick=id end
            end
            if pick then break end
        end
        if not pick then
            local loose -- the smallest one left, in case the data has a loop
            for _,v in ipairs(list) do
                local id=v[1]
                if not used[id] then
                    -- A helper without a previous quest is not where a series starts.
                    local helper,best=v[5]=="rep",pick and byID[pick][5]=="rep"
                    if wait[id]<=0 and (not pick or helper==best and before(id,pick) or best and not helper) then pick=id end
                    if before(id,loose) then loose=id end
                end
            end
            pick=pick or loose
        end
        used[pick]=true
        out[#out+1]=byID[pick]
        for _,id in ipairs(after[pick]) do wait[id]=wait[id]-1 end
    end
    return out
end

local todoStatus={["Brak wpisu"]=true,["Do wyboru"]=true,["Sprawdz wariant"]=true}

-- x: history, log, pending, chosen, routes, idx, givers and info from C.audit.
function C.buildChains(o,db,x)
    local u=o.unit
    local list={mine={},other={},old={}}
    local function place(v)
        local id,rt=v[1],v[10]
        if x.log[id] or x.pending[id] then return "mine" end
        if v[5]=="old" then return "old" end
        if not has(v[3],u.bit) then return x.chosen[id] and "mine" or "other" end
        -- Another way to the same reward. Routes open to this race stay with
        -- the player's own series, as an alternative.
        if rt[1] and x.routes[rt[1]]~=rt[2] and not has(rt[3],u.bit) then return "other" end
        return "mine"
    end
    -- An introduction the server insists on belongs to the series it opens. This
    -- covers the three Brutal Armor referrals, open to the whole Horde.
    local opens={}
    for id,lead in pairs(C.introPrev) do
        if x.chosen[id] and x.idx[lead] then opens[lead]=true end
    end
    for _,v in ipairs(db.quests) do
        local w=opens[v[1]] and "mine" or place(v)
        -- The other faction's copy of Dungeon Set 2 differs only in a few givers.
        local copy=w=="other" and C.dungeonSet[v[1]]
        if not copy and raceText(v[3],u.class) then table.insert(list[w],v) end
    end

    local function plainRow(v,status,color)
        local giver=x.givers(v)
        local done=x.history and x.history[v[1]] and x.history[v[1]]~=0
        if done then status,color="Oddane","green" end
        return {kind="Quest",id=v[1],level=v[2],title=v[4],sub=giver:match("^[^\n]+"),status=status,color=color,
            done=done or nil,detail="",giver=giver,depth=0,prio=9,missing=false,search=v[4].." "..giver.." "..v[1]}
    end
    local function audience(v)
        local mask=v[3]
        if opens[v[1]] and not has(mask,u.bit) then return 690 end
        if v[10][1] then mask=common(mask,v[10][3]) or v[10][3] end
        return mask
    end
    local function row(v,w)
        local r=o.questRows[v[1]]
        if r then return r end
        if v[5]=="context" or not v[9] then
            if x.log[v[1]] then return plainRow(v,x.log[v[1]],"blue") end
            return plainRow(v,x.history and "Brak wpisu" or "Bez danych","dim")
        end
        return plainRow(v,w=="old" and "Niedostepne" or "Nie dla ciebie","dim")
    end

    -- Ordinary quests that open a class quest are shown as its first steps.
    local function addContext(quests)
        local inside,extra={},{}
        for _,v in ipairs(quests) do inside[v[1]]=true end
        local function walk(v)
            for _,p in ipairs(v[6]) do
                local prev=x.idx[p]
                if p>0 and prev and not prev[9] and not inside[p] and has(prev[3],u.bit) then
                    inside[p]=true
                    extra[#extra+1]=prev
                    walk(prev)
                end
            end
        end
        for _,v in ipairs(quests) do if x.chosen[v[1]] then walk(v) end end
        -- Context entries stop at field 8. Give the sorter a complete one.
        for _,v in ipairs(extra) do
            quests[#quests+1]={v[1],v[2],v[3],v[4],v[5],v[6],0,v[8],nil,{},0,0}
        end
    end

    local chains={}
    local function build(quests,w,name,noOrder)
        if w=="mine" then addContext(quests) end
        if not noOrder then quests=sorted(quests) end
        local chain={kind="Seria",steps={},id=0,where=w,open=false}
        local rows,count,main={},{},false
        for _,v in ipairs(quests) do
            rows[v[1]]=row(v,w)
            local own=w~="mine" or x.chosen[v[1]]
            if own and v[5]=="main" then main=true end
        end
        -- The numbered path: required steps, or optional ones if nothing is required.
        local wanted=main and "main" or w=="old" and "old" or "extra"
        local path,onPath={},{}
        for _,v in ipairs(quests) do
            if v[5]==wanted and v[9] and (w~="mine" or x.chosen[v[1]]) then
                path[#path+1]=v
                onPath[v[1]]=#path
            end
        end
        if #path==0 then
            for _,v in ipairs(quests) do path[#path+1]=v onPath[v[1]]=#path end
        end
        chain.main=main and w=="mine"
        chain.level=path[1][2]
        for _,v in ipairs(path) do chain.level=math.min(chain.level,v[2]) end

        -- Who it is for.
        local mask=0
        for _,v in ipairs(path) do
            local m=audience(v)
            local both=common(mask,m)
            if not both then mask=nil break end
            mask=both
        end
        chain.races=mask and raceText(mask,u.class) or "rozne rasy, sprawdz kroki"

        -- Progress.
        local done,doneLast,active,todo,future,blocked,waiting=0,nil,nil,nil,nil,nil,false
        for _,v in ipairs(quests) do
            local r=rows[v[1]]
            if r.active and not active then active=v end
            if x.pending[v[1]] then waiting=true end
        end
        for _,v in ipairs(path) do
            local r=rows[v[1]]
            if r.done or r.status=="Etap minal" then done=done+1 doneLast=v
            elseif not r.active then
                if todoStatus[r.status] then todo=todo or v
                elseif r.level>u.level then
                    if not future or r.level<future then future=r.level end
                else blocked=blocked or v end
            end
        end
        -- Some introductions are not optional: the server wants them handed in first.
        local required={}
        if w=="mine" and x.history then
            for _,v in ipairs(path) do
                local lead=C.introPrev[v[1]]
                local r,ready=lead and rows[lead],true
                if r and (r.status=="Wprowadzenie" or r.status=="Inna sciezka") and not rows[v[1]].done and r.level<=u.level then
                    for _,p in ipairs(x.idx[lead][6]) do
                        if not (x.history[p] and x.history[p]~=0) then ready=false end
                    end
                    if ready then
                        required[lead]=true
                    end
                end
            end
        end
        -- The next step is the first open one in the order shown.
        if next(required) then
            for _,v in ipairs(quests) do
                if required[v[1]] or v==todo then todo=v break end
            end
        end
        -- Ordinary quests in front of the first class quest come first.
        if w=="mine" and x.history and not todo and blocked then
            for _,v in ipairs(quests) do
                if not v[9] and rows[v[1]].status=="Brak wpisu" and v[2]<=u.level then todo=v break end
            end
        end
        chain.done,chain.total=done,#path
        local first,last=path[1],path[#path]
        local start
        for _,v in ipairs(quests) do
            if not start and v[5]~="rep" and (w~="mine" or not v[9] or x.chosen[v[1]]) then start=v end
        end
        start=start or quests[1]
        local group,status,color,sub,twin,twinName
        local function at(prefix,v)
            local text=prefix..rows[v[1]].title
            return text.."  /  "..rows[v[1]].giver:match("^[^\n]+")
        end
        local begin="Start: "..x.givers(first):match("^[^\n]+")..(x.givers(first):find("\n") and "  i inni" or "")
        if w=="old" then
            group,status,color="old","Niedostepne","dim"
            sub="Nie szukaj tych zadan. W 3.3.5a nie da sie ich rozpoczac."
            if done==#path then status,color="Ukonczone","green" end
        elseif w=="other" then
            group,status,color="other","Nie dla ciebie","dim"
            sub="Tylko: "..chain.races
            for _,v in ipairs(path) do
                local rt=v[10]
                for _,z in ipairs(db.quests) do
                    if rt[1] and z[10][1]==rt[1] and z[10][2]==x.routes[rt[1]] and z[5]=="main" then twin=twin or z end
                end
            end
            if twin then
                twinName=twin[4]
                for _,c in ipairs(chains) do
                    for _,s in ipairs(c.steps) do if c.where=="mine" and s.id==twin[1] then twinName=c.title end end
                end
                sub="Droga dla: "..chain.races..".  Twoja: "..twinName
            end
            if done==#path then status,color="Ukonczone","green" end
        elseif active then
            local r=rows[active[1]]
            group,status,color="now",r.status,r.color
            sub="Teraz: "..r.title.."  /  oddaj: "..(oneLine(endOf(active)) or "?")
        elseif waiting then
            group,status,color="now","Czekam na dane","dim"
            sub=begin
        elseif not x.history then
            group,status,color="unknown","Bez danych","dim"
            sub=begin
        elseif done==#path then
            group,status,color="done","Ukonczone","green"
            sub="Koniec: "..rows[last[1]].title..(endOf(last) and "  /  "..oneLine(endOf(last)) or "")
        elseif todo then
            group="now"
            if chain.main then status,color=done>0 and "Niedokonczone" or "Do zrobienia","orange"
            else status,color="Mozesz zrobic","blue" end
            sub=done>0 and at("Dalej: ",todo) or begin
            if done==0 and required[todo[1]] then sub="Start: "..rows[todo[1]].giver:match("^[^\n]+") end
            -- An ordinary quest can stand before the first class quest.
            if done==0 and not start[9] and not rows[start[1]].done then
                sub="Start: "..rows[start[1]].giver:match("^[^\n]+")
            end
        elseif blocked and not (future and done==0 and rows[first[1]].level>u.level) then
            local r=rows[blocked[1]]
            group,status,color="now",r.status,"dim"
            if r.status=="Wprowadzenie" then status,color="Mozesz zrobic","blue"
            elseif r.status=="Dalszy etap" then
                group=chain.main and "now" or "later"
                status="Wymaga wczesniejszych"
            elseif r.status:find("^Riding") then group="later" end
            sub=(r.status=="Wprowadzenie" or r.status=="Powtarzalne" or r.status:find("^Riding")) and begin or r.sub or begin
            for _,p in ipairs(blocked[6]) do
                if outside[p] and not (x.history[p] and x.history[p]~=0) then sub="Najpierw: "..outside[p] end
            end
        else
            group,status,color="later","Od poz. "..(future or chain.level),"dim"
            sub=done>0 and "Ciag dalszy na poziomie "..(future or chain.level) or begin
        end
        chain.group,chain.status,chain.color,chain.sub=group,status,color,sub

        -- Name.
        for _,v in ipairs(quests) do name=name or seriesNames[v[1]] end
        if not name then
            name=first[4]
            if #path>1 and last[4]~=first[4] then name=name.." -> "..last[4] end
        end
        chain.title=name
        chain.key=w..quests[1][1].."/"..first[1]
        chain.tag="zadan "..#path
        if w=="mine" then chain.tag="oddane "..done.." z "..#path end

        -- Ends: numbered steps with no later numbered step behind them.
        local isEnd,learn,learned={},{},{}
        for _,v in ipairs(path) do isEnd[v[1]]=true end
        for _,v in ipairs(path) do
            eachLink(v,function(a,b) if onPath[a] and onPath[b] and a~=b then isEnd[a]=nil end end)
            for _,s in ipairs(v[9] or {}) do
                if not learned[s] then learned[s]=true learn[#learn+1]=x.info[s][2] end
            end
        end
        if noOrder then isEnd={} end
        local ends=0
        for _ in pairs(isEnd) do ends=ends+1 end

        -- Steps.
        for _,v in ipairs(quests) do
            local id,r=v[1],rows[v[1]]
            local n=onPath[id]
            local step=setmetatable({step=true,sub=nil},{__index=r})
            local from,to=r.giver:match("^[^\n]+"),oneLine(endOf(v))
            step.title="     "..(n and not noOrder and n..". " or "-  ")..r.title
            step.sub="     "..from
            if to and to~=from then
                if isEnd[id] and v~=start then step.sub="     Oddaj: "..to
                else
                    local text=step.sub.."  ->  "..to
                    -- The tooltip has the full places when the row is too narrow.
                    if #text>85 then text=step.sub.."  ->  "..(to:match("^(.-)  /  ") or to) end
                    step.sub=text
                end
            end
            step.sub=step.sub:gsub("Plaguelands: The Scarlet Enclave","Scarlet Enclave")
            local mark
            if not noOrder then
                mark=(v==start and isEnd[id] and "START I KONIEC") or (v==start and "START") or (isEnd[id] and (ends>1 and "KONIEC GALEZI" or "KONIEC"))
            end
            if not mark then
                mark=not v[9] and "Zwykle zadanie" or v[5]=="lead" and "Wprowadzenie" or v[5]=="rep" and "Pomocnicze" or n and "Krok" or "Zamiennik"
                if #path==#quests and v[5]=="rep" then mark="Powtarzalne" end
            end
            step.tag=mark.."  #"..id
            if w=="other" and not r.done then step.status,step.color="Nie dla ciebie","dim"
            elseif w=="old" and not r.done then step.status,step.color="Niedostepne","dim"
            elseif w=="mine" and not r.done and not r.active and not x.pending[id] then
                local target=v[11]>0 and v[11] or helperOf[id]
                local passed=group=="done" or (target and rows[target] and (rows[target].done or rows[target].active))
                if not v[9] then
                    if passed then step.status="Niepotrzebne" end
                elseif required[id] then
                elseif not n and (passed or not x.chosen[id]) and v[5]~="main" then
                    step.status,step.color=passed and "Niepotrzebne" or v[5]=="lead" and "Zamiennik" or r.status,"dim"
                elseif not n and not x.chosen[id] then
                    step.status,step.color=passed and "Niepotrzebne" or "Zamiennik","dim"
                elseif v[5]=="extra" and todoStatus[r.status] then
                    step.status,step.color="Mozesz zrobic","blue"
                end
            end
            if required[id] or w=="mine" and step.status=="Brak wpisu" then
                step.status,step.color="Do zrobienia","orange"
            end
            chain.missing=chain.missing or r.missing
            chain.steps[#chain.steps+1]=step
            -- The same facts on the flat lists and in search results.
            local note="Dla kogo / "..(raceText(audience(v),u.class) or "inna klasa")
            if w=="mine" then note=note.." / takze ty" elseif w=="other" then note=note.." / nie dla ciebie" end
            if to then note=note.."\nOddaj / "..to end
            if #path>1 and not noOrder then
                note="Seria / "..name..(n and " / krok "..n.." z "..#path or "").."\n"..note
            end
            r.detail=note..(r.detail~="" and "\n"..r.detail or "")
            -- Search results show the same wording, the raw status stays as it was.
            if step.status~=r.status then r.shown,r.shownColor=step.status,step.color end
        end

        -- Tooltip of the header.
        local d={}
        local function add(t) d[#d+1]=t end
        add("Dla kogo / "..chain.races)
        if group=="old" then
            add("Zadania usuniete z gry albo bez startu w 3.3.5a. Niczego nie pominales.")
        elseif group=="other" then
            if twin then add("Ta sama nagroda, ale droga innej rasy. Twoja seria / "..twinName..".")
            else add("Twoja postac nie dostanie tych zadan. Niczego nie pominales.") end
        elseif group=="unknown" then add("Serwer nie przeslal jeszcze historii. Nie wiadomo, co jest oddane.")
        elseif group=="done" then add("Masz to za soba.")
        elseif group=="later" then add("Niczego nie pominales. Ta seria dopiero na ciebie czeka.")
        elseif chain.main then add("To seria twojej postaci. Zostalo do oddania: "..(#path-done)..".")
        else add("Mozesz to zrobic, ale nie musisz. Nie liczy sie do brakow.") end
        if #learn>0 then add("Nagroda, umiejetnosci / "..table.concat(learn,", ")) end
        if noOrder then add("Osobne zadania. Kolejnosc jest dowolna.")
        else
            add("START / "..rows[start[1]].title.." #"..start[1].."\n"..rows[start[1]].giver)
            local n=0
            for _,v in ipairs(path) do
                if isEnd[v[1]] then
                    n=n+1
                    if n<=4 then add("KONIEC / "..v[4].." #"..v[1]..(endOf(v) and "\n"..endOf(v) or "")) end
                end
            end
            if n>4 then add("Konczy sie w "..n.." miejscach. Rozwin serie, aby zobaczyc wszystkie.") end
        end
        chain.detail=table.concat(d,"\n")
        return chain
    end

    -- Single exchanges and hand-ins are grouped by place, so that a dozen
    -- one-quest "series" do not bury the real ones.
    local function zone(v)
        local place=v[8][1] and v[8][1][2] or ""
        place=place:gsub("%s+%-?%d+, %-?%d+$","")
        return place~="" and place or "rozne miejsca"
    end
    for _,w in ipairs({"mine","other","old"}) do
        local loose,order={},{}
        for _,quests in ipairs(split(list[w])) do
            local main=false
            for _,v in ipairs(quests) do
                if v[5]=="main" then main=true end
            end
            local name
            if not main and w=="other" then name="Opcjonalne zadania i wprowadzenia innych ras"
            elseif not main and w=="old" and #quests==1 then name="Pojedyncze zadania archiwalne"
            elseif not main and #quests==1 and not x.log[quests[1][1]] then name="Osobne zadania / "..zone(quests[1]) end
            if name then
                if not loose[name] then loose[name]={} order[#order+1]=name end
                for _,v in ipairs(quests) do table.insert(loose[name],v) end
            else
                chains[#chains+1]=build(quests,w)
            end
        end
        for _,name in ipairs(order) do
            local quests=loose[name]
            table.sort(quests,function(a,b)
                if a[2]~=b[2] then return a[2]<b[2] end
                return a[1]<b[1]
            end)
            if #quests==1 then chains[#chains+1]=build(quests,w)
            else chains[#chains+1]=build(quests,w,name,true) end
        end
    end
    table.sort(chains,function(a,b)
        if a.level~=b.level then return a.level<b.level end
        if a.title~=b.title then return a.title<b.title end
        return a.key<b.key
    end)

    -- Sections of both tabs.
    local function section(key,title,note,closed) return {kind="Dzial",key=key,title=title,sub=note,closed=closed,items={}} end
    local own={
        section("now2","DO ZROBIENIA TERAZ","Zadania twojej rasy i klasy, ktore zostaly do zrobienia"),
        section("later2","CZEKA NA CIEBIE POZNIEJ","Niczego nie pominales. Brakuje ci poziomu albo Riding"),
        section("unknown2","BRAK DANYCH","Serwer nie przeslal jeszcze historii zadan"),
        section("done2","UKONCZONE","Tego juz nie szukaj"),
    }
    local rest={
        section("now5","DLA CIEBIE / MOZESZ ZROBIC TERAZ","Opcjonalne. Nie licza sie do brakow"),
        section("later5","DLA CIEBIE / POZNIEJ","Opcjonalne, na wyzszy poziom albo po innych zadaniach"),
        section("unknown5","DLA CIEBIE / BRAK DANYCH","Serwer nie przeslal jeszcze historii zadan"),
        section("done5","DLA CIEBIE / UKONCZONE","Tego juz nie szukaj"),
        section("items5","DLA CIEBIE / KSIEGI, WIERZCHOWCE I DODATKI","Opcjonalne zrodla spoza zadan i trenerow"),
        section("other5","NIE DLA CIEBIE / INNE RASY","Zadania innych ras. Niczego tu nie pominales",true),
        section("old5","NIEDOSTEPNE W 3.3.5a","Zadania archiwalne. Nie szukaj ich w grze",true),
    }
    local slot={now=1,later=2,unknown=3,done=4,other=6,old=7}
    for _,c in ipairs(chains) do
        -- Anything counted as missing stays in "Zadania".
        local t=(c.main or c.missing) and own or rest
        table.insert(t[slot[c.group]].items,c)
    end
    for _,r in ipairs(o.pages[5]) do
        if r.kind~="Quest" then table.insert(rest[5].items,r) end
    end
    -- Quests of other races are searchable in "Pozostale".
    o.foreign={}
    for _,c in ipairs(chains) do
        if c.where=="other" then
            for _,s in ipairs(c.steps) do
                if not o.questRows[s.id] then o.foreign[#o.foreign+1]=getmetatable(s).__index end
            end
        end
    end
    o.chains=chains
    o.tree={[2]=own,[5]=rest}
    o.optional=#rest[1].items
end

-- The visible lines of a tab for the current expanded and collapsed state.
C.open,C.closed={},{}
function C.treeLines(o,page,only)
    local out={}
    for _,s in ipairs(o.tree[page]) do
        local items=s.items
        if only then
            items={}
            for _,c in ipairs(s.items) do if c.missing then items[#items+1]=c end end
        end
        if #items>0 then
            local closed=C.closed[s.key]
            if closed==nil then closed=s.closed end
            out[#out+1]={kind="Dzial",key=s.key,title=s.title.."  ("..#items..")",sub=s.sub,isClosed=closed or false,
                level="",status="",color="dim",tag=closed and "kliknij, aby rozwinac" or "",id=0}
            if not closed then
                for _,c in ipairs(items) do
                    out[#out+1]=c
                    if c.steps and C.open[c.key] then
                        for _,step in ipairs(c.steps) do
                            if not only or step.missing then out[#out+1]=step end
                        end
                    end
                end
            end
        end
    end
    return out
end
function C.toggle(v)
    if v.kind=="Dzial" then C.closed[v.key]=not v.isClosed
    else C.open[v.key]=not C.open[v.key] or nil end
end
