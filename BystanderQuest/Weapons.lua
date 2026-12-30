-- WotLK 3.3.5a. SkillLineAbility / SkillRaceClassInfo and AzerothCore
-- trainer_spell / creature_default_trainer. Sources in Instrukcja.txt.
local C=BystanderQuest
local key=C.spellKey
local classes={WARRIOR=1,PALADIN=2,HUNTER=4,ROGUE=8,PRIEST=16,DEATHKNIGHT=32,
               SHAMAN=64,MAGE=128,WARLOCK=256,DRUID=1024}
-- Spell, skill line, allowed classes, English name, Polish name, short skill name.
-- Thrown uses the class mask from SkillRaceClassInfo. Throw (#2764) is an attack.
local types={
    {196,44,111,"One-Handed Axes","Topory jednoreczne","Axes"},
    {197,172,103,"Two-Handed Axes","Topory dwureczne"},
    {198,54,1147,"One-Handed Maces","Bulawy jednoreczne","Maces"},
    {199,160,1123,"Two-Handed Maces","Bulawy dwureczne"},
    {200,229,1063,"Polearms","Bron drzewcowa"},
    {201,43,431,"One-Handed Swords","Miecze jednoreczne","Swords"},
    {202,55,39,"Two-Handed Swords","Miecze dwureczne"},
    {227,136,1493,"Staves","Kostury"},
    {264,45,13,"Bows","Luki"},
    {266,46,13,"Guns","Bron palna"},
    {1180,173,1501,"Daggers","Sztylety"},
    {2567,176,13,"Thrown","Bron miotana"},
    {5011,226,13,"Crossbows","Kusze"},
    {15590,473,1101,"Fist Weapons","Bron piesciowa"},
}
-- Only spawned weapon masters. Two NPCs share the same trainer in Quel'Thalas.
local masters={
    Alliance={
        {"Woo Ping","Stormwind 64, 69",200,201,202,227,1180,5011},
        {"Buliwyf Stonehand","Ironforge 61, 90",196,197,198,199,266,15590},
        {"Bixi Wobblebonk","Ironforge 62, 90",1180,2567,5011},
        {"Ilyenia Moonfire","Darnassus 58, 47",227,264,1180,2567,15590},
        {"Handiir","The Exodar 53, 86",198,199,201,202,1180,5011},
    },
    Horde={
        {"Sayoc","Orgrimmar 82, 20",196,197,264,1180,2567,15590},
        {"Hanashi","Orgrimmar 82, 20",196,197,227,264,2567},
        {"Ansekhwa","Thunder Bluff 41, 63",198,199,227,266},
        {"Archibald","Undercity 57, 33",200,201,202,1180,5011},
        {"Ileda","Silvermoon City 91, 39",200,201,202,264,1180,2567},
        {"Duelist Larenis","Eversong Woods 48, 46",200,201,202,264,1180,2567},
    },
}
local teachers={}
for faction,list in pairs(masters) do
    local map={}
    for _,npc in ipairs(list) do
        local text=npc[1].." / "..npc[2]
        for j=3,#npc do
            local id=npc[j]
            map[id]=map[id] and (map[id].."\n"..text) or text
        end
    end
    teachers[faction]=map
end

local function label(s)
    return (key(s):gsub("%-"," "))
end

-- Read only visible skill lines. Never expand or change the player's UI.
local function skillLines(byName)
    local ranks={}
    if not GetNumSkillLines or not GetSkillLineInfo then return ranks,nil end
    local visible=false
    local unarmed=label(GetSpellInfo(203) or "Unarmed")
    for i=1,(GetNumSkillLines() or 0) do
        local raw,header,_,rank,_,_,cap=GetSkillLineInfo(i)
        if (not header or header==0) and raw and raw~="" then
            local name=label(raw)
            local id=byName[name]
            rank,cap=tonumber(rank),tonumber(cap)
            if rank and (rank>0 or (rank==0 and cap and cap>0)) then
                if id then
                    visible=true
                    ranks[id]=tostring(rank)..(cap and cap>0 and "/"..cap or "")
                elseif name=="unarmed" or name==unarmed then
                    visible=true
                    ranks.unarmed=tostring(rank)..(cap and cap>0 and "/"..cap or "")
                end
            end
        end
    end
    return ranks,visible
end

local function equipped(byName)
    local found={}
    if GetInventoryItemLink and GetItemInfo then
        for slot=16,18 do
            local link=GetInventoryItemLink("player",slot)
            if link then
                local _,_,_,_,_,_,subtype=GetItemInfo(link)
                local id=byName[label(subtype)]
                if id then found[id]=true end
            end
        end
    end
    return found
end

function C.weaponPage(u,known,slotNames)
    local page,byName={},{}
    local count={learned=0,missing=0,future=0,unknown=0}
    local bit=classes[u.class]
    local trainers=teachers[u.faction] or {}
    for _,w in ipairs(types) do
        if w[3] % (2*bit)>=bit then
            local id,line,_,title,pl,short=unpack(w)
            local name,_,icon=GetSpellInfo(id)
            name=C.plain(name)
            local giver=trainers[id] or ""
            local alias=title:gsub("One%-Handed","1H"):gsub("Two%-Handed","2H")
            local row={kind="Bron",id=id,ids=tostring(line),level=id==200 and 20 or 1,
                title=title,icon=icon,pl=pl,giver=giver,missing=false,
                search=table.concat({title,pl,name or "",alias,giver}," ")}
            byName[label(title)]=id
            if short then byName[label(short)]=id end
            if name and name~="" then byName[label(name)]=id end
            page[#page+1]=row
        end
    end
    local ranks,visible=skillLines(byName)
    local gear=equipped(byName)
    local named={}
    for name in pairs(slotNames) do
        local id=byName[label(name)]
        if id then named[id]=true end
    end
    for _,row in ipairs(page) do
        local id=row.id
        local spell=known(id)
        local rank=ranks[id]
        local source=rank and "lista umiejetnosci" or (spell or named[id]) and "ksiega zaklec"
            or gear[id] and "zalozona bron"
        local fist
        if id==15590 and not source then
            -- Not in the spellbook, and the skill list only has Unarmed.
            fist=C.fistWeapons()
            if fist then source="opis broni w grze" end
        end
        local cost=id==200 and "1 g" or "10 s"
        local first=row.giver:match("^[^\n]+") or "Mistrz broni"
        local detail={row.pl.." / ID bieglosci #"..row.ids,"Koszt podstawowy - "..cost}
        local ticked=id==15590 and not source and C.tick(row)
        if source or ticked then
            count.learned=count.learned+1
            row.status,row.color,row.prio="Znana","green",4
            row.sub=row.pl
            if id==15590 then rank=ranks.unarmed end
            if rank then
                row.sub=row.sub.." / "..(id==15590 and "Unarmed " or "Bieglosc ")..rank
            end
            if source then detail[#detail+1]="Potwierdzenie - "..source end
        elseif u.level<row.level then
            count.future=count.future+1
            row.status,row.color,row.prio="Od poz. "..row.level,"dim",3
            row.sub=first
            row.subIsTrainer=true
        elseif id==15590 and fist==false or id~=15590 and (visible==true or (visible~=false and spell==false)) then
            count.missing=count.missing+1
            row.status,row.color,row.prio="Brakuje","orange",1
            row.missing=true
            row.sub=first
            row.subIsTrainer=true
        else
            count.unknown=count.unknown+1
            row.status,row.color,row.prio="Nieznany","dim",2
            row.sub=id~=15590 and visible==false and "Rozwin Weapon Skills (K) i wpisz /klasa odswiez."
                or "Zapytaj mistrza broni i zaznacz pole, jesli to znasz."
        end
        if id==15590 then
            detail[#detail+1]="Fist Weapons uzywa bieglosci Unarmed. Samo Unarmed nie potwierdza nauki."
            detail[#detail+1]=row.detail
        end
        row.detail=table.concat(detail,"\n")
    end
    table.sort(page,function(a,b)
        if a.prio~=b.prio then return a.prio<b.prio end
        return a.title<b.title
    end)
    count.total=#page
    return page,count
end
