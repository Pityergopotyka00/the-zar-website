-- THE ZAR code screen. Place in StarterPlayer > StarterPlayerScripts.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("ZAR_Access")
local gui = Instance.new("ScreenGui")
gui.Name = "ZAR_AccessScreen"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(.5,.5)
panel.Position = UDim2.fromScale(.5,.5)
panel.Size = UDim2.fromScale(1,1)
panel.BackgroundColor3 = Color3.fromRGB(9,9,9)
panel.Parent = gui
local function element(class, size, pos, text)
    local obj = Instance.new(class)
    obj.Size, obj.Position = size, pos
    obj.BackgroundTransparency = (class == "TextButton" or class == "TextBox") and 0 or 1
    obj.BackgroundColor3 = Color3.fromRGB(180,28,40)
    obj.TextColor3 = Color3.new(1,1,1)
    obj.Font = Enum.Font.GothamBold
    obj.TextScaled = true
    obj.Text = text
    obj.Parent = panel
    return obj
end
element("TextLabel", UDim2.fromScale(.7,.12), UDim2.fromScale(.15,.24), "THE ZAR // ACCESS CONTROL")
local input = element("TextBox", UDim2.fromScale(.6,.09), UDim2.fromScale(.2,.44), "")
input.PlaceholderText = "ENTER ACCESS CODE"
input.ClearTextOnFocus = false
local submit = element("TextButton", UDim2.fromScale(.6,.09), UDim2.fromScale(.2,.56), "UNLOCK ACCESS")
local status = element("TextLabel", UDim2.fromScale(.7,.08), UDim2.fromScale(.15,.70), "Checking access...")
local sending = false
submit.MouseButton1Click:Connect(function()
    if sending then return end
    sending = true
    status.Text = "Checking code..."
    local ok, data = pcall(function() return remote:InvokeServer("redeem", input.Text) end)
    status.Text = ok and data and data.message or "Connection failed. Try again."
    sending = false
end)
while gui.Parent do
    local ok, data = pcall(function() return remote:InvokeServer("status") end)
    if ok and data and data.ok then
        local needsCode = data.mode == "code" and not data.authorized
        panel.Visible = needsCode
        if data.mode == "closed" then
            panel.Visible = true
            submit.Visible = false
            input.Visible = false
            status.Text = "THE ZAR IS CLOSED"
        else
            submit.Visible = true
            input.Visible = true
        end
    else
        panel.Visible = true
        status.Text = "Connecting to access server..."
    end
    task.wait(3)
end
