-- Riding belongs to every class: skill ranks from riding trainers and the quests
-- that lead to them. AzerothCore trainer_spell, creature_questender and
-- mail_level_reward. Prices are base prices, without the reputation discount.
local C=BystanderQuest
-- Race bit, quest, title, trainer (Apprentice and Journeyman), place, pamphlet.
local races={
    {1,14079,"Learn to Ride in Elwynn Forest","Randal Hunter","Elwynn Forest 84, 65",46875},
    {4,14083,"Learn to Ride in Dun Morogh","Ultham Ironhorn","Dun Morogh 64, 50",46877},
    {8,14085,"Learn to Ride in Darnassus","Jartsam","Darnassus 39, 16",46876},
    {64,14084,"Learn to Ride in Dun Morogh","Binjy Featherwhistle","Dun Morogh 49, 48",46878},
    {1024,14082,"Learn to Ride at the Exodar","Aalun","The Exodar 81, 53",46879},
    {2,14086,"Learn to Ride in Orgrimmar","Kildar","Orgrimmar 69, 13",46880},
    {16,14089,"Learn to Ride in Tirisfal Glades","Velma Warnam","Tirisfal Glades 60, 53",46881},
    {32,14087,"Learn to Ride in Mulgore","Kar Stormsinger","Mulgore 48, 59",46884},
    {128,14088,"Learn to Ride in Durotar","Xar'Ti","Durotar 55, 76",46883},
    {512,14081,"Learn to Ride in the Eversong Woods","Perascamin","Eversong Woods 61, 54",46882},
}
local ALLIANCE=5 -- the first five entries
local flying={
    Alliance={"Hargen Bronzewing  /  Hellfire Peninsula 54, 63","Ilsa Blusterbrew  /  Shadowmoon Valley 37, 56",
        "Maigra Keenfeather  /  Borean Tundra 59, 68"},
    Horde={"Wind Rider Jahubo  /  Hellfire Peninsula 54, 42","Olrokk  /  Shadowmoon Valley 29, 29",
        "Wind Rider Sabamba  /  Borean Tundra 42, 55"},
}
local northrend={"Hira Snowdawn  /  Dalaran 70, 45","Roxi Ramrocket  /  The Storm Peaks 41, 85","Pilot Vic  /  Sholazar Basin 50, 61"}

-- Rank: price, what it gives.
C.riding={
    [33388]={"4 g","wierzchowce naziemne +60%"},
    [33391]={"50 g","wierzchowce naziemne +100%"},
    [34090]={"250 g","latanie w Outland, +150%"},
    [34091]={"5000 g","szybkie latanie, +280%"},
    [54197]={"1000 g","latanie w Northrend"},
}
-- Trainers of a rank for this character, the closest one first.
function C.ridingTrainers(id,unit)
    local out={}
    if id==33388 or id==33391 then
        for i,r in ipairs(races) do
            if (i<=ALLIANCE)==(unit.faction=="Alliance") then
                table.insert(out,r[1]==unit.bit and 1 or #out+1,r[4].."  /  "..r[5])
            end
        end
    else
        if id~=54197 then for _,t in ipairs(flying[unit.faction] or {}) do out[#out+1]=t end end
        for _,t in ipairs(northrend) do out[#out+1]=t end
    end
    return out
end
-- Cheaper or indirect ways to a rank.
C.ridingHints={
    PALADIN={[33388]="Taniej u trenera klasowego. Nauka klasowego wierzchowca z poziomu 20 daje tez Apprentice Riding."},
    WARLOCK={[33388]="Taniej u trenera klasowego. Nauka Summon Felsteed z poziomu 20 daje tez Apprentice Riding."},
    DRUID={[34090]="Taniej u trenera klasowego. Nauka Flight Form od poziomu 60 daje tez Expert Riding."},
}

-- A riding quest leads to one rank. With that rank learned it has no purpose.
C.ridingQuest={}
for class,db in pairs(C.data) do
    -- Death knights ride from the start and get no letter at level 20.
    local knight=class=="DEATHKNIGHT"
    if not knight then
        for _,r in ipairs(races) do
            db.quests[#db.quests+1]={r[2],20,r[1],r[3],"main",{},14079,
                {{"Riding Training Pamphlet #"..r[6].." z poczty","",0}},{},{},0,0}
        end
        db.courses[#db.courses+1]={33388,"Apprentice Riding",0,0,2,{{33388,20,1,0,0,0}}}
        db.courses[#db.courses+1]={33391,"Journeyman Riding",0,0,2,{{33391,40,1,0,0,33388}}}
    end
    for _,q in ipairs({{11497,1101},{11498,690}}) do
        db.quests[#db.quests+1]={q[1],70,q[2],"Learning to Fly","main",{},11497,
            {{"Nutral","Shattrath City 64, 41",0}},{},{},0,0}
    end
    db.courses[#db.courses+1]={34090,"Expert Riding",0,0,2,{{34090,60,1,0,0,knight and 0 or 33391}}}
    db.courses[#db.courses+1]={34091,"Artisan Riding",0,0,2,{{34091,70,1,0,0,34090}}}
    db.courses[#db.courses+1]={54197,"Cold Weather Flying",0,0,2,{{54197,77,1,0,0,34090}}}
end
for _,r in ipairs(races) do
    C.ridingQuest[r[2]]=33388
    C.questEnd[r[2]]=r[4].."  /  "..r[5]
    C.questNotes[r[2]]="Pamflet #"..r[6].." przychodzi poczta po wejsciu na poziom 20. Uzyj go, aby zaczac zadanie."
        .."\nZadanie prowadzi do trenera Riding, ale nie jest warunkiem nauki. Bez pamfletu idz prosto do trenera."
        .."\nPo nauce Apprentice Riding #33388 zadanie nie liczy sie juz do brakow."
end
for id,npc in pairs({[11497]="Ilsa Blusterbrew  /  Shadowmoon Valley 37, 56",[11498]="Olrokk  /  Shadowmoon Valley 29, 29"}) do
    C.ridingQuest[id]=34090
    C.questEnd[id]=npc
    C.questNotes[id]="Zadanie prowadzi do trenera latania, ale nie jest warunkiem nauki."
        .."\nExpert Riding #34090 kupisz juz od poziomu 60. Po nauce zadanie nie liczy sie do brakow."
end
