-- THE ZAR — notification HUD for website-triggered live events
-- Place in StarterPlayer > StarterPlayerScripts as a LocalScript.
-- This displays messages only; all gameplay effects happen on the server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local signal = ReplicatedStorage:WaitForChild("ZAR_LiveEvent")
local gui = Instance.new("ScreenGui")
gui.Name = "ZAR_WebsiteEvents"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 5000
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(.5,0)
label.Position = UDim2.fromScale(.5,.08)
label.Size = UDim2.new(.8,0,0,54)
label.BackgroundColor3 = Color3.fromRGB(20,20,25)
label.BackgroundTransparency = .12
label.BorderSizePixel = 0
label.Font = Enum.Font.GothamBold
label.TextSize = 23
label.TextScaled = true
label.TextWrapped = true
label.TextColor3 = Color3.fromRGB(255,230,232)
label.Visible = false
label.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0,9)
corner.Parent = label
local token = 0
signal.OnClientEvent:Connect(function(_, message, duration)
    token += 1
    local current = token
    label.Text = tostring(message or "THE ZAR EVENT"):sub(1, 100)
    label.Visible = true
    task.delay(math.clamp(tonumber(duration) or 4, 1, 12),function()
        if token == current then label.Visible = false end
    end)
end)
