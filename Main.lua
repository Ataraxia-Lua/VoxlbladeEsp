local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Ataraxia's Voxlblade EsP",
    Icon = 0, 
    LoadingTitle = "Ataraxia's Voxlblade EsP",
    LoadingSubtitle = "Made by Ataraxia.Lua",
    ShowText = "Rayfield", 
    Theme = "Default", 
    ToggleUIKeybind = "K", 
    DisableRayfieldPrompts = true, 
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
getgenv().SelectedModifierFilter = "All" 
getgenv().SelectedMobTarget = "All Mobs" 

-- Customization Variables
local espDistance = 500 
local espSize = 10 

local camera = workspace.CurrentCamera
local runSer = game:GetService("RunService")

-- Mob ESP Drawing Engine (Left identical to avoid breaking your current setup)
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

            -- Clean string matching for Targeted Mob List tracking
            local mobCleanName = string.gsub(model.Name, "%d+", "")
            if getgenv().SelectedMobTarget ~= "All Mobs" and mobCleanName ~= getgenv().SelectedMobTarget then
                text.Visible = false
                return
            end

            -- Detect status flags inside the mob
            local magical = model:FindFirstChild("MagicalL")
            local bloody = model:FindFirstChild("BloodyL")
            local corrupt = model:FindFirstChild("CorruptL")
            local legendary = model:FindFirstChild("LegendaryL")

            local hasMagical = magical and magical.Enabled
            local hasBloody = bloody and bloody.Enabled
            local hasCorrupt = corrupt and corrupt.Enabled
            local hasLegendary = legendary and legendary.Enabled

            -- Dropdown Modifier filtering validation logic rules
            local currentFilter = getgenv().SelectedModifierFilter
            if currentFilter ~= "All" then
                if currentFilter == "Corrupt" and not hasCorrupt then text.Visible = false return end
                if currentFilter == "Bloodied" and not hasBloody then text.Visible = false return end 
                if currentFilter == "Legendary" and not hasLegendary then text.Visible = false return end
                if currentFilter == "Magical" and not hasMagical then text.Visible = false return end
            end

            text.Text = mobCleanName
            text.Visible = true

            if hpBool then
                local maxHP = model:GetAttribute("MAXHP") or 100
                local hp = model:GetAttribute("HP") or 100
                text.Text = text.Text .. " [" .. tostring(math.floor(hp)) .. "/" .. tostring(math.floor(maxHP)) .. "]"
            end

            text.Text = text.Text .. " - " .. tostring(math.floor((plrHRP.Position - modelPos).Magnitude)) .. "m"

            if hasMagical then text.Text = text.Text .. "\n" .. "[Magical]" end
            if hasBloody then text.Text = text.Text .. "\n" .. "[Bloodied]" end 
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

-- ─── CUSTOMIZATION TAB
local CustomizationTab = Window:CreateTab("Customization", nil)

-- 1. Filter by Nearby Mob Type Dropdown (Moved to top of Customization)
local MobTargetDropdown
MobTargetDropdown = CustomizationTab:CreateDropdown({
    Name = "Filter by Nearby Mob Type",
    Options = {"All Mobs"},
    CurrentOption = {"All Mobs"},
    MultipleOptions = false,
    Flag = "MobListDropdown",
    Callback = function(Option)
        getgenv().SelectedMobTarget = Option[1] or Option
    end,
})

-- 2. Track Specific Modifiers Dropdown (Positioned directly below the Mob filter)
local ModifierDropdown = CustomizationTab:CreateDropdown({
    Name = "Track Specific Modifiers",
    Options = {"All", "Corrupt", "Bloodied", "Legendary", "Magical"},
    CurrentOption = {"All"},
    MultipleOptions = false,
    Flag = "ModifierFilterDropdown",
    Callback = function(Option)
        getgenv().SelectedModifierFilter = Option[1] or Option
    end,
})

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

-- Background scanner updating the Nearby Mobs dropdown choices safely
task.spawn(function()
    while true do
        task.wait(1.5) 
        pcall(function()
            local currentList = {"All Mobs"}
            local registeredNames = {}
            local plrChar = plr.Character
            local plrHRP = plrChar and plrChar:FindFirstChild("HumanoidRootPart")

            if plrHRP and workspace:FindFirstChild("NPCS") then
                for _, mob in ipairs(workspace.NPCS:GetChildren()) do
                    local primaryPart = mob:IsA("BasePart") and mob or (mob:FindFirstChild("HumanoidRootPart") or mob:PrimaryPart())
                    if primaryPart then
                        local dist = (plrHRP.Position - primaryPart.Position).Magnitude
                        if dist <= espDistance then
                            local rawName = string.gsub(mob.Name, "%d+", "")
                            if not registeredNames[rawName] and rawName ~= "" then
                                registeredNames[rawName] = true
                                table.insert(currentList, rawName)
                            end
                        end
                    end
                end
            end
            MobTargetDropdown:Refresh(currentList)
        end)
    end
end)

-- Setup initial NPCs and manage future spawns cleanly
if workspace:FindFirstChild("NPCS") then
    for _, v in ipairs(workspace.NPCS:GetChildren()) do
        espDraw(v)
    end

    workspace.NPCS.ChildAdded:Connect(function(v)
        espDraw(v)
    end)
end
