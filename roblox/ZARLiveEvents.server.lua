-- THE ZAR — live Admin Abuse event bridge (ServerScriptService > Script)
-- This is a separate Script. Do NOT replace the existing access gate.
-- Set API_KEY to your Cloudflare Worker GAME_API_KEY secret.
-- Roblox Studio: Game Settings > Security > Allow HTTP Requests.
-- Never place this secret in ReplicatedStorage, a LocalScript, or a GUI.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local API_BASE = "https://the-zar-website.pityergopotyka.workers.dev"
local API_KEY = "PASTE_THE_SAME_GAME_API_KEY_HERE"
local POLL_SECONDS = 4

local eventSignal = ReplicatedStorage:FindFirstChild("ZAR_LiveEvent")
if not eventSignal then
    eventSignal = Instance.new("RemoteEvent")
    eventSignal.Name = "ZAR_LiveEvent"
    eventSignal.Parent = ReplicatedStorage
end

local lastId = 0
local active = {}
local baselineGravity = nil
local baselineAmbient = nil
local speedOriginals = {}
local speedConnections = {}

local function announce(message, duration)
    eventSignal:FireAllClients("announcement", message, duration)
end

local function effectKey(typeName)
    local current = (active[typeName] or 0) + 1
    active[typeName] = current
    return current
end

local function runEvent(event)
    local typeName = event.event_type
    local duration = tonumber(event.duration) or 30
    local expiry = DateTime.fromIsoDate(tostring(event.expires_at or ""))
    if expiry then
        duration = math.min(duration, math.max(0, (expiry.UnixTimestampMillis - DateTime.now().UnixTimestampMillis)/1000))
    end
    if duration <= 0 then return end
    local modeNumber = tostring(typeName or ""):match("^mode_(%d%d)$")
    if modeNumber then
        local id = tonumber(modeNumber)
        if not id or id < 1 or id > 20 then return end
        -- Only server-side code may fire this BindableEvent.
        local command = game:GetService("ServerScriptService"):FindFirstChild("ZAR_WebModeCommand")
        if not command or not command:IsA("BindableEvent") then
            warn("ZAR Live Events: install the ZAR 20-mode EventServer in ServerScriptService.")
            return
        end
        command:Fire(id, math.clamp(math.floor(duration), 5, 900))
        announce("EVENT: MODE " .. tostring(id) .. " STARTED!", 4)
        return
    end

    duration = math.clamp(duration, 1, 120)

    if typeName == "announcement" then
        announce(tostring(event.message or ""):sub(1, 100), duration)
        return
    end

    local token = effectKey(typeName)
    if typeName == "low_gravity" then
        if baselineGravity == nil then baselineGravity = workspace.Gravity end
        workspace.Gravity = 70
        announce("LOW GRAVITY EVENT!", 4)
        task.delay(duration, function()
            if active[typeName] == token then
                workspace.Gravity = baselineGravity or 196.2
                baselineGravity = nil
                active[typeName] = nil
            end
        end)
    elseif typeName == "disco" then
        if baselineAmbient == nil then baselineAmbient = Lighting.Ambient end
        announce("DISCO MODE!", 4)
        task.spawn(function()
            local untilTime = os.clock() + duration
            while active[typeName] == token and os.clock() < untilTime do
                Lighting.Ambient = Color3.fromHSV(math.random(), .8, 1)
                task.wait(.36)
            end
            if active[typeName] == token then
                Lighting.Ambient = baselineAmbient or Color3.new(0, 0, 0)
                baselineAmbient = nil
                active[typeName] = nil
            end
        end)
    elseif typeName == "speed_boost" then
        announce("SPEED BOOST!", 4)
        local function boost(character)
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if humanoid and active[typeName] then
                if speedOriginals[humanoid] == nil then speedOriginals[humanoid] = humanoid.WalkSpeed end
                humanoid.WalkSpeed = math.max(humanoid.WalkSpeed, 28)
            end
        end
        -- Reuse connections across overlapping boosts so character respawns also receive the event.
        if not speedConnections.global then
            speedConnections.global = Players.PlayerAdded:Connect(function(player)
                speedConnections[player] = player.CharacterAdded:Connect(boost)
            end)
            for _, player in ipairs(Players:GetPlayers()) do
                speedConnections[player] = player.CharacterAdded:Connect(boost)
            end
        end
        for _, player in ipairs(Players:GetPlayers()) do boost(player.Character) end
        task.delay(duration, function()
            if active[typeName] ~= token then return end
            for _, connection in pairs(speedConnections) do connection:Disconnect() end
            table.clear(speedConnections)
            for humanoid, speed in pairs(speedOriginals) do
                if humanoid.Parent then humanoid.WalkSpeed = speed end
            end
            table.clear(speedOriginals)
            active[typeName] = nil
        end)
    end
end

local function poll()
    if API_KEY == "" or API_KEY == "PASTE_THE_SAME_GAME_API_KEY_HERE" then
        warn("ZAR Live Events: configure API_KEY in ServerScriptService script.")
        return
    end
    local success, response = pcall(function()
        return HttpService:RequestAsync({
            Url = API_BASE .. "/api/game/events?after=" .. tostring(lastId),
            Method = "GET",
            Headers = {Authorization = "Bearer " .. API_KEY}
        })
    end)
    if not success or not response.Success then
        warn("ZAR Live Events: unable to reach API.")
        return
    end
    local decoded, data = pcall(function() return HttpService:JSONDecode(response.Body) end)
    if not decoded or type(data) ~= "table" or data.ok ~= true or type(data.events) ~= "table" then
        warn("ZAR Live Events: unexpected API response.")
        return
    end
    for _, event in ipairs(data.events) do
        if type(event.id) == "number" and event.id > lastId then
            lastId = event.id
            local ok, err = pcall(runEvent, event)
            if not ok then warn("ZAR Live Events: event failed: " .. tostring(err)) end
        end
    end
end

-- Poll serially. HTTP failures never block the game.
task.spawn(function()
    while true do
        poll()
        task.wait(POLL_SECONDS)
    end
end)
