local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Ataraxia Voxlblade EsP",
    Icon = 0, 
    LoadingTitle = "Ataraxia Voxlblade EsP",
    LoadingSubtitle = "Made by Ataraxia",
    ShowText = "Rayfield", 
    Theme = "Default", 
    ToggleUIKeybind = "K", 
    DisableRayfieldPrompts = true, -- Suppresses default prompt overlay
    DisableBuildWarnings = false, 
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "AtaraxiaConfig", 
        FileName = "Big Hub"
    },
    Discord = {
        Enabled = false, 
        Invite = "noinvitelink", 
        RememberJoins = true 
    },
    KeySystem = false, 
    KeySettings = {
        Title = "Untitled",
        Subtitle = "Key System",
        Note = "No method of obtaining the key is provided", 
        FileName = "Key", 
        SaveKey = true, 
        GrabKeyFromSite = false, 
        Key = {"Hello"} 
    }
})

-- Locals & Constants
local plr = game.Players.LocalPlayer
local espBool, hpBool = false, false 
getgenv().BeeDungeonEsp = false 
getgenv().SelectedModifierFilter = "All" -- NEW: Global tracker state variable for dropdown filtering

-- Customization Variables
local espDistance = 500 -- Default search range for Mob ESP set to 500 studs
local espSize = 10 -- Text size for Mob ESP

local camera = workspace.CurrentCamera
local runSer = game:GetService("RunService")
local userInputSer = game:GetService("UserInputService")
local lightingSer = game:GetService("Lighting")

-- Player Feature States
local infJumpActive = false
local loopWSActive = false
local targetWalkSpeed = 16
local antiLagActive = false


-- =========================================================
-- Low-spec Part Conversion Handler
local function cleanPart(v)
    if antiLagActive then
        if v:IsA("BasePart") and not v:IsA("MeshPart") then
            v.Material = Enum.Material.Plastic
            v.Reflectance = 0
        elseif v:IsA("Decal") or v:IsA("Texture") then
            v:Destroy()
        end
    end
end

-- Mob ESP Drawing Engine (Uses Core 2D Drawing API)
local function espDraw(model)
    local text = Drawing.new("Text")
    text.Visible = false
    text.Transparency = 1
    text.Center = true
    text.Color = Color3.fromRGB(255, 255, 255)
    text.Outline = true
    text.OutlineColor = Color3.fromRGB(0, 0, 0)
    text.Size = espSize
    text.Font = Drawing.Fonts.Monospace

    local render
    local removeConnection

    render = runSer.RenderStepped:Connect(function()
        local s, e = pcall(function()
            if not model or not model.Parent then
                text:Remove()
                if render then render:Disconnect() end
                if removeConnection then removeConnection:Disconnect() end
                return
            end

            local plrChar = plr.Character
            if not plrChar then text.Visible = false return end

            local plrHRP = plrChar:FindFirstChild("HumanoidRootPart")
            if not plrHRP then text.Visible = false return end

            local targetPart = model:IsA("BasePart") and model or (model:FindFirstChild("HumanoidRootPart") or model:PrimaryPart() or model:FindFirstChildWhichIsA("BasePart"))
            if not targetPart then text.Visible = false return end
            
            local modelPos = targetPart.Position
            local vector, onScreen = camera:WorldToViewportPoint(modelPos)
            if not onScreen or not espBool then text.Visible = false return end

            if (modelPos - plrHRP.Position).Magnitude > espDistance then text.Visible = false return end

            -- Detect status flags inside the mob
            local magical = model:FindFirstChild("MagicalL")
            local bloody = model:FindFirstChild("BloodyL")
            local corrupt = model:FindFirstChild("CorruptL")
            local legendary = model:FindFirstChild("LegendaryL")

            local hasMagical = magical and magical.Enabled
            local hasBloody = bloody and bloody.Enabled
            local hasCorrupt = corrupt and corrupt.Enabled
            local hasLegendary = legendary and legendary.Enabled

            -- NEW: Dropdown Modifier filtering validation logic rules
            local currentFilter = getgenv().SelectedModifierFilter
            if currentFilter ~= "All" then
                if currentFilter == "Magical" and not hasMagical then text.Visible = false return end
                if currentFilter == "Bloody" and not hasBloody then text.Visible = false return end
                if currentFilter == "Corrupt" and not hasCorrupt then text.Visible = false return end
                if currentFilter == "Legendary" and not hasLegendary then text.Visible = false return end
            end

            text.Text = string.gsub(model.Name, "%d+", "")
            text.Visible = true

            if hpBool then
                local maxHP = model:GetAttribute("MAXHP") or 100
                local hp = model:GetAttribute("HP") or 100
                text.Text = text.Text .. " [" .. tostring(math.floor(hp)) .. "/" .. tostring(math.floor(maxHP)) .. "]"
            end

            text.Text = text.Text .. " - " .. tostring(math.floor((plrHRP.Position - modelPos).Magnitude)) .. "m"

            if hasMagical then text.Text = text.Text .. "\n" .. "[Magical]" end
            if hasBloody then text.Text = text.Text .. "\n" .. "[Bloody]" end
            if hasCorrupt then text.Text = text.Text .. "\n" .. "[Corrupt]" end
            if hasLegendary then text.Text = text.Text .. "\n" .. "[Legendary]" end

            text.Position = Vector2.new(vector.X, vector.Y)
            text.Size = espSize
        end)
    end)

    removeConnection = workspace.NPCS.ChildRemoved:Connect(function(v)
        if v == model then
            pcall(function()
                text:Remove()
                if render then render:Disconnect() end
                if removeConnection then removeConnection:Disconnect() end
            end)
        end
    end)
end

-- Structural Checking Filter for Bee Dungeon Part
local function isBeeDungeonPart(instance)
    if not instance:IsA("BasePart") then return false end
    if instance.Name == "BeeEspSignpost" then return false end
    if instance:FindFirstAncestorOfClass("Model") and instance:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("Humanoid") then
        return false
    end
    local name = string.lower(instance.Name)
    return string.find(name, "end") or string.find(name, "exit") or string.find(name, "finish")
end

-- Generic Pure White Highlight Creator
local function applyObjectEsp(part, highlightName)
    local highlight = part:FindFirstChild(highlightName)
    if not highlight then
        highlight = Instance.new("Highlight")
        highlight.Name = highlightName
        highlight.FillColor = Color3.fromRGB(255, 255, 255) 
        highlight.FillTransparency = 0.5
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255) 
        highlight.OutlineTransparency = 0
        highlight.Adornee = part
        highlight.Parent = part
    end
end

-- Generic Pure White Highlight Destroyer
local function removeObjectEsp(part, highlightName)
    if part:FindFirstChild(highlightName) then
        part[highlightName]:Destroy()
    end
end

-- Infinite Background Thread Loop for Bee Dungeon Interception
task.spawn(function()
    while task.wait(0.4) do
        local plrChar = plr.Character
        local plrHRP = plrChar and plrChar:FindFirstChild("HumanoidRootPart")

        if plrHRP then
            local descendants = workspace:GetDescendants()

            for _, desc in pairs(descendants) do
                if desc:IsA("BasePart") and isBeeDungeonPart(desc) then
                    local distance = (desc.Position - plrHRP.Position).Magnitude
                    if getgenv().BeeDungeonEsp and distance <= 1000 then
                        applyObjectEsp(desc, "BeeDungeonHighlight")
                    else
                        removeObjectEsp(desc, "BeeDungeonHighlight")
                    end
                end
            end
        else
            for _, desc in pairs(workspace:GetDescendants()) do
                if desc:IsA("BasePart") then
                    removeObjectEsp(desc, "BeeDungeonHighlight")
                end
            end
        end
    end
end)

-- Character Action Event Loops
userInputSer.JumpRequest:Connect(function()
    if infJumpActive and plr.Character then
        local hum = plr.Character:FindFirstChildWhichIsA("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

local function setupHumanoidSpeed(humanoid)
    humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if loopWSActive and humanoid.WalkSpeed ~= targetWalkSpeed then
            humanoid.WalkSpeed = targetWalkSpeed
        end
    end)
end

plr.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid", 5)
    if hum then setupHumanoidSpeed(hum) end
end)

if plr.Character and plr.Character:FindFirstChildWhichIsA("Humanoid") then
    setupHumanoidSpeed(plr.Character:FindFirstChildWhichIsA("Humanoid"))
end

runSer.RenderStepped:Connect(function()
    if loopWSActive and plr.Character then
        local hum = plr.Character:FindFirstChildWhichIsA("Humanoid")
        if hum and hum.WalkSpeed ~= targetWalkSpeed then hum.WalkSpeed = targetWalkSpeed end
    end
end)

workspace.DescendantAdded:Connect(cleanPart)


-- =========================================================
-- ─── PLAYER TAB
local PlayerTab = Window:CreateTab("Player", nil)

local InfJumpToggle = PlayerTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Flag = "InfJump",
    Callback = function(Value)
        infJumpActive = Value
    end,
})

local LoopWSToggle = PlayerTab:CreateToggle({
    Name = "Loop Walkspeed",
    CurrentValue = false,
    Flag = "LoopWS",
    Callback = function(Value)
        loopWSActive = Value
        if Value and plr.Character then
            local hum = plr.Character:FindFirstChildWhichIsA("Humanoid")
            if hum then hum.WalkSpeed = targetWalkSpeed end
        end
    end,
})

local WSTextBox = PlayerTab:CreateInput({
    Name = "Loop Walkspeed Value",
    PlaceholderText = "16",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        local num = tonumber(Text)
        if num then
            targetWalkSpeed = num
            if loopWSActive and plr.Character then
                local hum = plr.Character:FindFirstChildWhichIsA("Humanoid")
                if hum then hum.WalkSpeed = num end
            end
        end
    end
})

local AntiLagButton = PlayerTab:CreateButton({
    Name = "Toggle Anti-Lag (Plastic)",
    Callback = function()
        antiLagActive = not antiLagActive
        if antiLagActive then
            pcall(function()
                for _, v in ipairs(workspace:GetDescendants()) do
                    cleanPart(v)
                end
            end)
        end
        Rayfield:Notify({
            Title = "Anti-Lag Status",
            Content = antiLagActive and "Anti-Lag optimization active! All parts are now plastic." or "Anti-Lag background updates paused.",
            Duration = 3,
            Image = 4483362458,
        })
    end,
})

-- ─── GENERAL ESP TAB
local GeneralEspTab = Window:CreateTab("General Esp", nil)

local espToggle = GeneralEspTab:CreateToggle({
    Name = "Toggle ESP",
    CurrentValue = false,
    Flag = "ToggleESP",
    Callback = function(Value) espBool = Value end,
})

local hpToggle = GeneralEspTab:CreateToggle({
    Name = "Mob HP",
    CurrentValue = false,
    Flag = "MobHP",
    Callback = function(Value) hpBool = Value end,
})

-- NEW ADDITION: Dropdown control object to isolate dynamic mob modifier targets
local ModifierDropdown = GeneralEspTab:CreateDropdown({
    Name = "Track Specific Modifiers",
    Options = {"All", "Magical", "Bloody", "Legendary", "Corrupt"},
    CurrentOption = {"All"},
    MultipleOptions = false,
    Flag = "ModifierFilterDropdown",
    Callback = function(Option)
        getgenv().SelectedModifierFilter = Option[1]
    end,
})

local BeeDungeonToggle = GeneralEspTab:CreateToggle({
    Name = "Bee Dungeon End",
    CurrentValue = false,
    Flag = "BeeDungeonEspToggle",
    Callback = function(Value)
        getgenv().BeeDungeonEsp = Value
        if Value then
            Rayfield:Notify({
                Title = "Bee Dungeon Tracker",
                Content = "ESP Active. Note: Only displays within 1000 studs.",
                Duration = 5,
                Image = 4483362458
            })
        end
    end,
})

-- ─── CUSTOMIZATION TAB
local CustomizationTab = Window:CreateTab("Customization", nil)

local ESPDistanceInput = CustomizationTab:CreateInput({
    Name = "Max ESP Distance",
    PlaceholderText = "500", 
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        local num = tonumber(Text)
        if num then
            if num > 5000 then
                espDistance = 5000
                Rayfield:Notify({
                    Title = "Value Capped",
                    Content = "Maximum range limited to 5000 studs for performance safety.",
                    Duration = 3,
                    Image = 4483362458
                })
            else
                espDistance = num
            end
        end
    end,
})

local ESPSizeInput = CustomizationTab:CreateInput({
    Name = "Text Size",
    PlaceholderText = "10",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        local num = tonumber(Text)
        if num then
            espSize = num 
        end
    end,
})

-- =======================================================
for _, v in ipairs(workspace.NPCS:GetChildren()) do
    espDraw(v)
end

workspace.NPCS.ChildAdded:Connect(function(v)
    espDraw(v)
end)
