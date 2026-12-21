local players=game:GetService("Players")
local studio=game:GetService("RunService"):IsStudio()
local http=game:GetService("HttpService")
local Actors=require(game.ReplicatedStorage.Actors)
local Schedule=require(game:GetService("StarterPlayer").StarterPlayerScripts.Schedule)
local style=require(game.ReplicatedStorage.Attire)
local ledger=require(script.Parent.Ledger)
local remote=game.ReplicatedStorage.CharacterSheet
local store
if game.GameId~=0 and not game.ServerStorage:FindFirstChild("SessionOnly") then
    store=game:GetService("DataStoreService"):GetDataStore(if studio then "DiscipleStudio_v1" else "DiscipleLive_v1")
end
local options=Instance.new("DataStoreGetOptions")
options.UseCache=false

local function send(p,s)
    if s.leaving or p.Parent~=players then return end
    local a=s.account
    remote:FireClient(p,s.status,if a then {look=a.look,points=a.points,practice=a.practice,
        herbs=a.herbs,completed=a.completed} else nil)
end
local function wear(p,a)
    local ch=p.Character
    if not ch or a.look=="" then return end
    for _,name in {"Head","Torso","Left Arm","Right Arm","Right Leg","Left Leg"} do
        if not ch:FindFirstChild(name) then return end
    end
    style.dress(ch,a.look,false)
end

local function flush(p,s)
    if s.busy or s.blocked or not s.dirty or not s.key then return end
    s.busy=true
    while s.dirty do
        if not s.pending then
            s.pending=ledger.snapshot(s.account,http:GenerateGUID(false))
            s.generation=s.dirty
        end
        local result=ledger.commit(store,s.key,p.UserId,style,s.account.revision,s.pending)
        if result~="Saved" then
            s.blocked=result~="Retrying"
            s.status=result
            break
        end
        s.account.revision=s.pending.revision
        s.pending=nil
        if s.generation==s.dirty then s.dirty=nil end
        s.status=if s.dirty then "Saving" else "Saved"
        if not s.leaving then break end
    end
    s.busy=false
    send(p,s)
end

return function(accounts,lots)
    local sessions={}
    local clock=Schedule.session(lots or {})
    local closing,serial=false,0
    local function join(p)
        if closing or p.Parent~=players or sessions[p] then return end
        local s={status="Loading"}
        sessions[p]=s
        local a,reason
        if not store or p.UserId<=0 then
            a={points=0,practice=0,completed=0,herbs=0,look=""}
            s.status="Session only"
        else
            s.key="player_"..p.UserId
            for i=1,3 do
                a,reason=ledger.read(store,s.key,style,options)
                if a or reason~="Unavailable" or s.leaving then break end
                if i<3 then task.wait(i*2) end
            end
            s.status=reason or (if a.revision then "Saved" else "New")
        end
        if s.leaving then return end
        s.account=a
        accounts[p]=a
        send(p,s)
        if not a then return end
        s.spawn=p.CharacterAdded:Connect(function() wear(p,a) end)
        s.loaded=p.CharacterAppearanceLoaded:Connect(function() wear(p,a) end)
        wear(p,a)
    end
    local function changed(p)
        local s=sessions[p]
        if not s or not s.account or s.blocked or s.leaving then return end
        if s.key then
            s.dirty=(s.dirty or 0)+1
            if not s.pending then s.status="Saving" end
            if not s.timer then
                s.timer=task.delay(2,function()
                    s.timer=nil
                    if not s.leaving then flush(p,s) end
                end)
            end
        end
        send(p,s)
    end
    remote.OnServerEvent:Connect(function(p,code)
        local s=sessions[p]
        if not s or s.leaving then return end
        local now=os.clock()
        if code==nil then
            if now>=(s.readAt or 0) then s.readAt=now+1 send(p,s) end
            return
        end
        if s.blocked or not s.account or not style.valid(code) or now<(s.nextAt or 0) then return end
        s.nextAt=now+1
        if code==s.account.look then send(p,s) return end
        s.account.look=code
        changed(p)
        wear(p,s.account)
    end)
    local function leave(p)
        local s=sessions[p]
        if not s or s.leaving then return end
        s.leaving=true
        accounts[p]=nil
        -- Retire before the first yielding save. Never serialize combat state.
        if s.actor then
            Actors.depart(clock,workspace:GetServerTimeNow(),s.actor)
            s.actor=nil
        end
        if s.timer then task.cancel(s.timer) end
        if s.loaded then s.loaded:Disconnect() s.spawn:Disconnect() end
        while s.busy do task.wait(.1) end
        for i=1,3 do
            if not s.dirty or s.blocked then break end
            flush(p,s)
            if s.dirty and i<3 then task.wait(i*2) end
        end
        if s.dirty then warn("Character save incomplete",s.status) end
        sessions[p]=nil
    end
    players.PlayerRemoving:Connect(leave)
    players.PlayerAdded:Connect(join)
    for _,p in players:GetPlayers() do task.spawn(join,p) end
    game:BindToClose(function()
        closing=true
        for p in sessions do task.spawn(leave,p) end
        while next(sessions) do task.wait(.1) end
        clock:stop(workspace:GetServerTimeNow())
    end)
    task.spawn(function()
        while task.wait(30) and not closing do
            for p,s in sessions do
                if s.dirty and not s.leaving and not s.blocked then task.spawn(flush,p,s) end
            end
        end
    end)
    return changed,function(p)
        local s=sessions[p]
        if closing or not s or s.leaving or s.blocked or not s.account or p.Parent~=players then return end
        -- Allocate on first server duty, never from a client character code.
        if not s.actor then
            serial+=1
            s.actor=Actors.new("player:"..serial,Actors.Mortal,serial,nil,Schedule)
        end
        local life=s.actor
        local now=workspace:GetServerTimeNow()
        clock:advance(now)
        Actors.expireSearch(life,now)
        if life.dead or life.departed or life.target then return nil,life end
        return s.account,life
    end,clock
end
