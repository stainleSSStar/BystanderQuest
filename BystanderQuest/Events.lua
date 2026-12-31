local ADDON,ns=...
local C=BystanderQuest
local frame=CreateFrame("Frame")
local history,lastRequest,received,waiting,problem
local lastLog,sections,pending,requested={},{},{},{}
local lastTotal,lastHidden,hiddenChange,requestedChange
local lastCollapsed,hiddenSlots={},{}
local reportRequested,manualSnapshot=false,false
local retry=false
local started,announced=false,false
local tasks={}
local function tick(self)
    local now=GetTime()
    local nextKey
    for k,item in pairs(tasks) do
        if now>=item[1] then nextKey=k break end
    end
    if nextKey then
        local fn=tasks[nextKey][2]
        tasks[nextKey]=nil
        fn()
    end
    if not next(tasks) then self:SetScript("OnUpdate",nil) end
end
local function defer(k,dt,fn)
    if not tasks[k] then tasks[k]={GetTime()+dt,fn} end
    frame:SetScript("OnUpdate",tick)
end
C.defer=defer
function C.say(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffff2a2aBystander|r|cffffb02eQuest|r  "..msg)
end
local function summary(note)
    local o=C.result
    if not o then return end
    local q,s,t=C.counts(o)
    local w=o.weapons
    local weapons="Bron "..w.learned.."/"..w.total.." (braki "..w.missing
        ..(w.future>0 and ", pozniej "..w.future or "")..(w.unknown>0 and ", nieznane "..w.unknown or "")..")"
    C.say((note and note.."  /  " or "").."Do sprawdzenia / zadania |cffffcb83"..q.."|r, skille |cffffcb83"..s..
        "|r (w tym u trenera |cffffcb83"..t.."|r). Z questow "..(o.haveSpells and o.skills or "?")..
        ", startowe "..(o.haveSpells and o.start or "?")..". "..weapons..".  |cff8bcaff/klasa bron|r")
end
local function announce()
    if not started or not C.result or (announced and not reportRequested) then return end
    -- An older response can arrive while a newer log change still needs
    -- confirmation. Keep the explicit report until then or until failure.
    if reportRequested and C.result.pending and not problem and tasks.refresh then return end
    local show=reportRequested or not ClassQuestsPLChar.quiet
    reportRequested=false
    announced=true
    if show then summary(problem) end
end
function C.statusText()
    if waiting then return "Pobieram historie zadan..." end
    if problem then return problem end
    if next(pending) or hiddenChange then return "Czekam na potwierdzenie zmiany w dzienniku" end
    if C.result and not C.result.haveSpells then return "Brak pelnych danych z ksiegi zaklec" end
    if lastHidden==-1 then return "Rozwin zwiniete dzialy dziennika" end
    if lastHidden and lastHidden>0 then return "Ukryte wpisy: "..lastHidden.."   /   Rozwin dziennik" end
    if received then return "Historia pobrana   /   W dzienniku: "..(C.result and C.result.current or 0) end
    return "Oczekuje na historie"
end
local function visible() return C.window and C.window:IsShown() end
local function refreshLater()
    local dt=math.max(1,math.max(lastRequest or -62,received or -62)+61-GetTime())
    defer("refresh",dt,function() C.refresh(false,true) end)
end
-- Preserve the identity of a fully observed set across one or more
-- hidden turn-ins. Never guess which of several quests was abandoned.
local function hiddenLoss(remaining)
    local change={remaining=remaining}
    if hiddenChange and hiddenChange.remaining==lastHidden then
        change.ids=hiddenChange.ids
    else
        local n=0
        for _ in pairs(hiddenSlots) do n=n+1 end
        if n==lastHidden then change.ids=hiddenSlots end
    end
    return change
end
local function restoreHidden(change,snapshot)
    if not change or not change.ids or change.remaining~=lastHidden or lastHidden<=0 then return end
    -- Some headers may have reopened during the request. Count only the
    -- still-hidden rows. IDs outside the class index occupy slots too,
    -- but only tracked IDs participate in the pending/report logic.
    local n=0
    for id,header in pairs(change.ids) do
        if not snapshot[id] and not lastLog[id] then
            if not lastCollapsed[header] or (C.result.tracked[id] and not pending[id]) then return end
            n=n+1
        end
    end
    -- More positive confirmations than slots removed. Give the log one
    -- refresh to catch up, without guessing which entries are still active.
    if n>0 and n<lastHidden and not change.deferred then
        change.deferred=true
        return true
    end
    if n~=lastHidden then return end
    for id,header in pairs(change.ids) do
        if not snapshot[id] and not lastLog[id] then lastLog[id],sections[id]="Zwiniete",header end
    end
end
-- Compare snapshots even for manual or spellbook scans. A vanished quest
-- may also have been abandoned. Check only IDs actually in either log.
function C.rebuild(onlyChanges)
    local log,headers,collapsed,total,hidden=C.logIndex()
    -- A header can stay collapsed across a turn-in. The second return of
    -- GetNumQuestLogEntries includes hidden quests but does not name them.
    local loss
    if lastHidden and lastHidden>0 and hidden>=0 and hidden<lastHidden then
        -- Turning in a hidden quest and accepting a visible one can leave
        -- the total unchanged. Expanding a section must not trigger a query.
        local prior=hiddenLoss(hidden)
        local revealed=0
        for id,header in pairs(headers) do
            -- A new quest accepted under the reopened header was never
            -- part of the old hidden total.
            if lastCollapsed[header] and (not prior.ids or prior.ids[id]==header) then
                revealed=revealed+1
            end
        end
        if lastHidden-hidden>revealed or (lastTotal and total and total<lastTotal) then loss=prior end
    end
    local changed=hidden~=lastHidden
    if loss then
        hiddenChange=loss
        -- A request sent before this loss can confirm a positive turn-in,
        -- but its negative answers no longer resolve the remaining IDs.
        if hiddenChange.ids then
            for id in pairs(hiddenChange.ids) do requested[id]=nil end
        end
        refreshLater()
    elseif changed and hiddenChange then
        if hidden<0 or hidden>lastHidden then hiddenChange.ids=nil end
        hiddenChange.remaining=hidden
    end
    lastTotal,lastHidden,lastCollapsed=total,hidden,collapsed
    if C.result then
        local tracked=C.result.tracked
        for id in pairs(lastLog) do
            if not log[id] then
                local header=sections[id]
                local done=history and history[id]
                if header and collapsed[header] and hidden~=0 and not loss
                    and (not done or (tracked[id] and tracked[id][5]=="rep")) then
                    log[id],headers[id]="Zwiniete",header
                elseif tracked[id] and not done then
                    pending[id]=true
                    refreshLater()
                end
            end
            if tracked[id] and lastLog[id]~=log[id] then changed=true end
        end
        for id in pairs(log) do
            if tracked[id] then
                pending[id],requested[id]=nil,nil
                if lastLog[id]~=log[id] then changed=true end
            end
        end
    end
    -- A completion can reach the history before the log total drops.
    -- Keep its previously observed slot separate from active quests until
    -- the count changes. A repeatable already in history is not proof.
    local slots={}
    if hidden>0 then
        for id,state in pairs(log) do
            if state=="Zwiniete" and not (history and history[id]) then slots[id]=headers[id] end
        end
        if not loss then
            for id,header in pairs(hiddenSlots) do
                if collapsed[header] and not log[id] and history and history[id] then slots[id]=header end
            end
        end
    end
    hiddenSlots=slots
    lastLog,sections=log,headers
    if onlyChanges and not changed and C.result then return end
    C.result=C.audit(history,log,pending)
    if C.result and hiddenChange then C.result.pending=true end
    if visible() then C.render() end
end
local function noAnswer()
    if not waiting then return end
    waiting=false
    tasks.timeout=nil
    problem=history and "Brak odpowiedzi / poprzednia historia" or "Brak odpowiedzi / historia nieznana"
    C.rebuild() announce()
    if not visible() then return end
    if not retry then
        retry=true
        refreshLater()
        C.say("Brak historii z serwera. Ponowie zapytanie po uplywie limitu.")
    else
        C.say("Serwer nie zwrocil historii. Uzyj przycisku Odswiez za minute.")
    end
end
function C.refresh(manual,dirty)
    if manual then retry=false C.rebuild() end
    if not QueryQuestsCompleted or not GetQuestsCompleted then
        problem="Klient nie udostepnia historii zadan"
        C.render() announce() return
    end
    if waiting then
        if dirty then refreshLater() end
        if manual then C.say("Czekam na odpowiedz serwera.") end
        return
    end
    local now=GetTime()
    local since=math.max(lastRequest or -62,received or -62)
    if now-since<61 then
        if dirty or manual or (problem and visible() and not retry) then
            defer("refresh",61-(now-since),function() C.refresh(manual,true) end)
        end
        if manual then
            C.say("Sprawdzono skille i dziennik. Odswieze historie za "..math.ceil(61-(now-since)).." s.")
        end
        C.render()
        return
    end
    tasks.refresh=nil
    waiting=true lastRequest=now problem=nil
    -- An explicit, idle refresh may resync a character after a server reset.
    -- Never use it to settle a disappearance that happened in flight.
    manualSnapshot=manual and not next(pending) and not hiddenChange
    requested={}
    requestedChange=hiddenChange
    for id in pairs(pending) do requested[id]=true end
    C.render()
    defer("timeout",12,noAnswer)
    if not pcall(QueryQuestsCompleted) then noAnswer() end
end
local function answer()
    if not GetQuestsCompleted then return end
    local completed={}
    local ok,result=pcall(GetQuestsCompleted,completed)
    if not ok then noAnswer() return end
    if type(result)=="table" then completed=result
    elseif not next(completed) then noAnswer() return end
    -- Keep our own snapshot. Some clients reuse the table or use string keys.
    local snapshot={}
    for k,v in pairs(completed) do
        local id=tonumber(k)
        if not id or id<1 or id~=math.floor(id) then noAnswer() return end
        if v==true or v==1 or v=="1" or v=="TRUE" or v=="true" then
            snapshot[id]=true
        elseif v~=false and v~=0 and v~="0" then
            noAnswer() return
        end
    end
    if not next(snapshot) and history and next(history) then noAnswer() return end
    -- The API can already expose a removal before QUEST_LOG_UPDATE.
    -- Compare it with the old history before applying this reply.
    if started and C.result then C.rebuild(true) end
    -- A late partial response must not erase confirmed, non-repeatable
    -- class quests or decide whether a more recent disappearance was a turn-in.
    -- Leave the current request and its timeout intact for a complete answer.
    local resync=waiting and manualSnapshot and not next(pending) and not hiddenChange
    if history and C.result and not resync then
        for id,v in pairs(C.result.tracked) do
            if (v[5]=="main" or v[5]=="lead") and history[id] and not snapshot[id]
                and not lastLog[id] and completed[id]==nil and completed[tostring(id)]==nil then
                return
            end
        end
    end
    local deferred=requestedChange==hiddenChange and restoreHidden(hiddenChange,snapshot)
    history=snapshot
    received=GetTime() waiting=false problem=nil retry=false
    tasks.timeout,tasks.refresh=nil,nil
    for id in pairs(pending) do
        if history[id] or (requested[id] and not (deferred and hiddenChange.ids[id])) then pending[id]=nil end
    end
    requested={}
    if requestedChange==hiddenChange and not deferred then hiddenChange=nil end
    requestedChange=nil
    if next(pending) or hiddenChange then refreshLater() end
    if started then C.rebuild() announce() end
end
local function checkChanges()
    if C.result then C.rebuild(true) end
end
local function report()
    C.rebuild()
    if not C.result then C.say("Nie rozpoznano klasy lub rasy postaci.") return end
    local queued=reportRequested
    reportRequested=true
    C.refresh(false,C.result.pending)
    -- A live request will print once, after its response or timeout.
    -- During cooldown mark the snapshot rather than implying it is new.
    if reportRequested and not waiting then
        if C.result.pending and tasks.refresh then
            if not queued then C.say("Wyswietle raport po potwierdzeniu zmian w dzienniku.") end
            return
        end
        reportRequested=false
        announced=true
        summary(problem or "Ostatni odczyt")
    end
end
local function begin()
    if started then return end
    if type(ClassQuestsPLChar)~="table" then ClassQuestsPLChar={} end
    ns.Metal.UseTheme(ClassQuestsPLChar)
    local angle=tonumber(ClassQuestsPLChar.angle)
    if not angle or angle~=angle or math.abs(angle)>2*math.pi then angle=3.82 end
    ClassQuestsPLChar.angle=angle
    started=true
    -- The saved variable kept its old name, so with both addons loaded the game hands us the old data and saves it for us too.
    if IsAddOnLoaded and IsAddOnLoaded("ClassQuestsPL") then
        C.say("Dane z ClassQuestsPL sa juz tutaj. Zaloguj tak kazda postac, a potem usun folder ClassQuestsPL.")
    end
    C.minimap()
    defer("load",1.3,function()
        C.rebuild()
        if history then announce() else C.refresh(false) end
    end)
end
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","QUEST_QUERY_COMPLETE","QUEST_LOG_UPDATE",
                       "QUEST_ACCEPTED","QUEST_WATCH_UPDATE","UNIT_QUEST_LOG_CHANGED","QUEST_COMPLETE","QUEST_FINISHED",
                       "COMPANION_UPDATE","SPELLS_CHANGED","LEARNED_SPELL_IN_TAB","PLAYER_LEVEL_UP","ACTIVE_TALENT_GROUP_CHANGED","PLAYER_TALENT_UPDATE",
                       "SKILL_LINES_CHANGED","UNIT_INVENTORY_CHANGED"}) do
    frame:RegisterEvent(event)
end
frame:SetScript("OnEvent",function(self,event,unit)
    if (event=="UNIT_QUEST_LOG_CHANGED" or event=="UNIT_INVENTORY_CHANGED") and unit~="player" then return end
    if event=="PLAYER_LOGIN" or event=="PLAYER_ENTERING_WORLD" then
        if not started then begin()
        elseif event=="PLAYER_ENTERING_WORLD" and not tasks.load then defer("world",.6,C.rebuild) end
    elseif event=="QUEST_QUERY_COMPLETE" then answer()
    elseif started and (event=="QUEST_LOG_UPDATE" or event=="QUEST_COMPLETE" or event=="UNIT_QUEST_LOG_CHANGED"
        or event=="QUEST_ACCEPTED" or event=="QUEST_WATCH_UPDATE") then
        -- Snapshot now: a quick turn-in can fall entirely between two timers.
        -- QUEST_COMPLETE only opens the reward panel, it never confirms a turn-in.
        if C.result then checkChanges() else C.rebuild() end
        if event=="QUEST_ACCEPTED" or event=="QUEST_WATCH_UPDATE" then
            defer("settled",.4,checkChanges)
        end
    elseif started and event=="QUEST_FINISHED" then defer("finished",.7,checkChanges)
    elseif started and event=="PLAYER_LEVEL_UP" then
        local level=tonumber(unit) -- first event argument is the new level
        if level and level>=1 and level<=80 and level==math.floor(level) then
            C.levelHint=math.max(level,C.levelHint or 0)
        end
        defer("skills",.6,C.rebuild)
    elseif started and (visible() or (C.result and not C.result.haveSpells)) then
        defer("skills",.6,C.rebuild)
    end
end)
local modes={braki=1, zadania=2, lista=2, skille=3, umiejetnosci=3, trener=4, inne=5, start=6,
             bron=7, bronie=7, weapons=7}
SLASH_BYSTANDERQUEST1="/klasa"
SLASH_BYSTANDERQUEST2="/cqpl"
SLASH_BYSTANDERQUEST3="/bquest"
SlashCmdList["BYSTANDERQUEST"]=function(msg)
    local key=string.lower(C.plain(msg or "")):match("^%s*(.-)%s*$")
    if key=="" then
        if visible() then C.window:Hide() else C.show(1) end
    elseif modes[key] then C.show(modes[key])
    elseif key=="odswiez" then C.refresh(true)
    elseif key=="raport" then report()
    elseif key=="ikona" then
        ClassQuestsPLChar.hidden=not ClassQuestsPLChar.hidden
        if C.pin then
            if ClassQuestsPLChar.hidden then C.pin:Hide() else C.pin:Show() end
        end
        C.say(ClassQuestsPLChar.hidden and "Ikona ukryta. Wpisz /klasa ikona, aby ja przywrocic." or "Ikona widoczna.")
    elseif key=="cisza" then
        ClassQuestsPLChar.quiet=not ClassQuestsPLChar.quiet
        C.say(ClassQuestsPLChar.quiet and "Raport przy logowaniu wylaczony." or "Raport przy logowaniu wlaczony.")
    else
        C.say("/klasa braki, zadania, skille, trener, inne, start, bron, raport, odswiez, ikona, cisza")
    end
end
