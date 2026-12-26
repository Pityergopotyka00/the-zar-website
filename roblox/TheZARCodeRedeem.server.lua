-- THE ZAR access gate. ServerScriptService only.
-- Configure the same GAME_API_KEY as your Cloudflare Worker secret.
-- Keep this key in a server Script; never put it in a LocalScript or GUI.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local API_BASE = "https://the-zar-website.pityergopotyka.workers.dev"
local API_KEY = "PASTE_THE_SAME_GAME_API_KEY_HERE"
local CONFIG_INTERVAL = 20
local claims = DataStoreService:GetDataStore("ZAR_AccessClaims_v1")
local mode = "closed" -- Fail closed until valid configuration is fetched.
local configured = false
local rememberMode = "session"
local sessionAuthorized = {}
local busy = {}
local lastAttempt = {}
Players.CharacterAutoLoads = false

local remote = ReplicatedStorage:FindFirstChild("ZAR_Access") or Instance.new("RemoteFunction")
remote.Name = "ZAR_Access"
remote.Parent = ReplicatedStorage

local function request(path, method, body)
    if API_KEY == "" or API_KEY == "PASTE_THE_SAME_GAME_API_KEY_HERE" then
        return nil, "Configure GAME_API_KEY in the server script."
    end
    local ok, response = pcall(function()
        return HttpService:RequestAsync({
            Url = API_BASE .. path, Method = method,
            Headers = {["Authorization"] = "Bearer " .. API_KEY, ["Content-Type"] = "application/json"},
            Body = body and HttpService:JSONEncode(body) or nil,
        })
    end)
    if not ok or not response.Success then
        return nil, "The access service is unavailable."
    end
    local decoded, data = pcall(function() return HttpService:JSONDecode(response.Body) end)
    if not decoded or type(data) ~= "table" then return nil, "Invalid access service response." end
    return data
end

local function isAuthorized(player)
    return sessionAuthorized[player.UserId] == true
end

local function admit(player)
    if player.Parent ~= Players then return end
    player:SetAttribute("ZAR_Authorized", true)
    if not player.Character then player:LoadCharacter() end
end

local function hold(player)
    if player.Parent ~= Players then return end
    player:SetAttribute("ZAR_Authorized", false)
    if player.Character then player.Character:Destroy() end
end

local function apply(player)
    if player.Parent ~= Players then return end
    if not configured then
        hold(player)
    elseif mode == "closed" then
        player:Kick("THE ZAR is currently closed.")
    elseif mode == "open" or isAuthorized(player) then
        admit(player)
    else
        hold(player)
    end
end

local function loadClaim(player)
    if rememberMode ~= "account" then return end
    local ok, saved = pcall(function() return claims:GetAsync(tostring(player.UserId)) end)
    if ok and saved == true then
        sessionAuthorized[player.UserId] = true
    elseif not ok then
        warn("THE ZAR: DataStore claim lookup failed for " .. player.UserId)
    end
end

Players.PlayerAdded:Connect(function(player)
    player:SetAttribute("ZAR_Authorized", false)
    loadClaim(player)
    apply(player)
end)
Players.PlayerRemoving:Connect(function(player)
    sessionAuthorized[player.UserId] = nil
    busy[player.UserId] = nil
    lastAttempt[player.UserId] = nil
end)

remote.OnServerInvoke = function(player, action, code)
    if action == "status" then
        return {ok = configured, mode = mode, authorized = mode == "open" or isAuthorized(player)}
    end
    if action ~= "redeem" or mode ~= "code" then
        return {ok = false, message = "Code redemption is not currently available."}
    end
    if isAuthorized(player) then return {ok = true, message = "Already authorized."} end
    if busy[player.UserId] then return {ok = false, message = "Please wait."} end
    if os.clock() - (lastAttempt[player.UserId] or -100) < 3 then
        return {ok = false, message = "Please wait a moment before trying again."}
    end
    if type(code) ~= "string" then return {ok = false, message = "Enter a code."} end
    code = code:match("^%s*(.-)%s*$")
    if #code < 1 or #code > 40 then return {ok = false, message = "Invalid code."} end
    busy[player.UserId] = true
    lastAttempt[player.UserId] = os.clock()
    local result, err = request("/api/game/redeem", "POST", {code = code})
    if not result or result.ok ~= true then
        busy[player.UserId] = nil
        return {ok = false, message = result and result.message or err or "Code rejected."}
    end
    if rememberMode == "account" then
        local ok = pcall(function() claims:SetAsync(tostring(player.UserId), true) end)
        if not ok then
            -- Do not deny a successfully consumed code if persistence temporarily fails.
            warn("THE ZAR: code consumed but permanent claim save failed for " .. player.UserId)
        end
    end
    if player.Parent ~= Players then
        busy[player.UserId] = nil
        return {ok = false, message = "Player left the server."}
    end
    sessionAuthorized[player.UserId] = true
    busy[player.UserId] = nil
    apply(player)
    return {ok = true, message = "Access granted.", reward = result.reward}
end

local function refreshConfig()
    local data, err = request("/api/game/config", "GET")
    if not data or not ({open=true, closed=true, code=true})[data.access_mode] then
        warn("THE ZAR: access config refresh failed: " .. tostring(err))
        return
    end
    local oldMode = mode
    local oldRememberMode = rememberMode
    local wasConfigured = configured
    mode = data.access_mode
    rememberMode = data.remember_mode == "account" and "account" or "session"
    configured = true
    if not wasConfigured or oldMode ~= mode or oldRememberMode ~= rememberMode then
        for _, player in ipairs(Players:GetPlayers()) do
            task.spawn(function()
                loadClaim(player)
                apply(player)
            end)
        end
    end
end

refreshConfig()
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(function() loadClaim(player); apply(player) end)
end
task.spawn(function()
    while true do
        task.wait(CONFIG_INTERVAL)
        refreshConfig()
    end
end)
