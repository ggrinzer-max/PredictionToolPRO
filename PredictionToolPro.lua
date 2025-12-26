-- PredictionToolPro Ultimate Version

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- CONFIG
local predictionTime = 2
local cloneTransparency = 0.5
local lockedPlayers = {}
local clones = {}

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PredictionToolProGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

-- MAIN FRAME
local Frame = Instance.new("Frame")
Frame.Size = UDim2.fromOffset(340, 280)
Frame.Position = UDim2.fromScale(0.05, 0.3)
Frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
Frame.BackgroundTransparency = 0.25
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

-- TITLE
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,-50,0,30)
Title.Position = UDim2.fromOffset(10,0)
Title.BackgroundTransparency = 1
Title.Text = "PredictionToolPro"
Title.TextColor3 = Color3.new(1,1,1)
Title.TextScaled = true
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Frame

-- + / - TOGGLE BUTTON (OUTSIDE FRAME)
local ToggleGUI = Instance.new("TextButton")
ToggleGUI.Size = UDim2.fromOffset(30,30)
ToggleGUI.Position = UDim2.fromScale(0.05,0.28)
ToggleGUI.Text = "-"
ToggleGUI.TextScaled = true
ToggleGUI.BackgroundTransparency = 0.5
ToggleGUI.TextColor3 = Color3.new(1,1,1)
ToggleGUI.Parent = ScreenGui

ToggleGUI.MouseButton1Click:Connect(function()
    Frame.Visible = not Frame.Visible
    ToggleGUI.Text = Frame.Visible and "-" or "+"
end)

-- USERNAME INPUT
local NameBox = Instance.new("TextBox")
NameBox.Size = UDim2.fromOffset(200,30)
NameBox.Position = UDim2.fromOffset(10,45)
NameBox.PlaceholderText = "Enter username"
NameBox.TextColor3 = Color3.new(1,1,1)
NameBox.BackgroundTransparency = 0.4
NameBox.TextScaled = true
NameBox.ClearTextOnFocus = true
NameBox.Parent = Frame

-- LOCK/UNLOCK BUTTON
local LockBtn = Instance.new("TextButton")
LockBtn.Size = UDim2.fromOffset(120,30)
LockBtn.Position = UDim2.fromOffset(220,45)
LockBtn.Text = "Lock"
LockBtn.TextScaled = true
LockBtn.BackgroundColor3 = Color3.fromRGB(0,170,0)
LockBtn.TextColor3 = Color3.new(1,1,1)
LockBtn.Parent = Frame

LockBtn.MouseButton1Click:Connect(function()
    local plr = Players:FindFirstChild(NameBox.Text)
    if not plr or not plr.Character then return end
    if lockedPlayers[plr] then
        lockedPlayers[plr] = nil
        LockBtn.Text = "Lock"
        LockBtn.BackgroundColor3 = Color3.fromRGB(0,170,0)
        if clones[plr] then clones[plr]:Destroy() clones[plr]=nil end
    else
        lockedPlayers[plr] = true
        LockBtn.Text = "Unlock"
        LockBtn.BackgroundColor3 = Color3.fromRGB(170,0,0)
    end
end)

-- SLIDER FUNCTION
local function createSlider(parent, text, yPos, min, max, initial, callback)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,-20,0,20)
    label.Position = UDim2.fromOffset(10,yPos)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1,1,1)
    label.TextScaled = true
    label.Text = text.." : "..string.format("%.2f",initial)
    label.Parent = parent

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1,-20,0,15)
    track.Position = UDim2.fromOffset(10,yPos+25)
    track.BackgroundColor3 = Color3.fromRGB(60,60,60)
    track.Parent = parent

    local handle = Instance.new("Frame")
    handle.Size = UDim2.new((initial-min)/(max-min),1,1,0)
    handle.Position = UDim2.new(0,0,0,0)
    handle.BackgroundColor3 = Color3.fromRGB(0,170,0)
    handle.Parent = track

    local dragging = false
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
    end)
    handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mouseX = input.Position.X
            local percent = math.clamp((mouseX - track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
            handle.Size = UDim2.new(percent,0,1,0)
            local value = min + (max-min)*percent
            label.Text = text.." : "..string.format("%.2f",value)
            callback(value)
        end
    end)
end

-- CREATE SLIDERS
createSlider(Frame,"Prediction Time",90,0.1,5,predictionTime,function(v) predictionTime=v end)
createSlider(Frame,"Clone Transparency",150,0,1,cloneTransparency,function(v) cloneTransparency=v end)

-- PREDICTION FUNCTION
local function predictCFrame(player)
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    return CFrame.new(hrp.Position + hrp.AssemblyLinearVelocity * predictionTime)
end

-- UPDATE CLONE WITH GLOW
local function updateClone(player)
    if not lockedPlayers[player] then return end
    if not player.Character then return end

    local cf = predictCFrame(player)
    if not cf then return end

    local clone = clones[player]
    if not clone then
        clone = player.Character:Clone()
        clone.Parent = workspace
        clones[player] = clone
        if clone:FindFirstChild("HumanoidRootPart") then
            clone.PrimaryPart = clone.HumanoidRootPart
        end

        for _, p in ipairs(clone:GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide = false
                p.Transparency = cloneTransparency

                -- Add glowing outline
                if not p:FindFirstChild("GlowOutline") then
                    local sb = Instance.new("SelectionBox")
                    sb.Name = "GlowOutline"
                    sb.Adornee = p
                    sb.LineThickness = 0.05
                    sb.Color3 = Color3.fromRGB(0,255,255)
                    sb.SurfaceTransparency = 1
                    sb.Parent = p
                end
            end
        end
    end

    if clone.PrimaryPart then
        clone:SetPrimaryPartCFrame(cf)
    end
end

-- RENDER LOOP
RunService.RenderStepped:Connect(function()
    for plr,_ in pairs(lockedPlayers) do
        updateClone(plr)
    end
end)

-- CLEANUP
Players.PlayerRemoving:Connect(function(plr)
    if clones[plr] then clones[plr]:Destroy() clones[plr]=nil end
    lockedPlayers[plr] = nil
end)
