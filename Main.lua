local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Ataraxia's Voxlblade EsP",
    Icon = EyeDashed, 
    LoadingTitle = "Ataraxia Voxlblade EsP",
    LoadingSubtitle = "Made by Ataraxia.Lua",
    ShowText = "Ataraxia", 
    Theme = "Default", 
    ToggleUIKeybind = "K", 
    DisableRayfieldPrompts = true, 
    DisableBuildWarnings = false, 
    
    
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "AtaraxiaConfig", 
        FileName = "Big Hub",
        AutoLoad = true
    },
    Discord = {
        Enabled = true, 
        Invite = "https://discord.gg/JuTEVUJEp5", 
        RememberJoins = true 
    },
        KeySystem = false,
    KeySettings = {
        Title = "Ataraxia Verification",
        Subtitle = "Key System",
        Note = "Get your 24h key here: https://lootdest.org/s?5DtSJzhY",
        FileName = "AtaraxiaKeyFile",
        SaveKey = true,
        GrabKeyFromSite = true,
        Key = {"https://raw.githubusercontent.com/MichiVonAtaraxia/Ataraxia/refs/heads/main/key.txt"}
    }
})

local plr = game.Players.LocalPlayer
local espBool, hpBool = false, false 
getgenv().SelectedModifierFilter = "All" 
getgenv().SelectedMobTarget = "All Mobs" 

local espDistance = 500 
local espSize = 10 

local camera = workspace.CurrentCamera
local runSer = game:GetService("RunService")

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
local Stand1ESPActive = false
local Stand2ESPActive = false
local SCAN_RANGE = 5000
local activeVisuals = {}

local function clearVisualsByTarget(targetName)
    for obj, visual in pairs(activeVisuals) do
        if obj.Parent and obj.Name == targetName then
            visual:Destroy()
            activeVisuals[obj] = nil
        end
    end
end


local function createVisualText(parentObj, color)
    if activeVisuals[parentObj] then return end
    local adornPart = parentObj:IsA("BasePart") and parentObj or parentObj:FindFirstChildWhichIsA("BasePart", true)
    if not adornPart then return end

    local bbg = Instance.new("BillboardGui")
    bbg.Size = UDim2.new(0, 250, 0, 30)
    bbg.AlwaysOnTop = true
    bbg.ExtentsOffset = Vector3.new(0, 3, 0)
    bbg.MaxDistance = SCAN_RANGE
    bbg.Adornee = adornPart
    bbg.Parent = adornPart

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.TextColor3 = color
    label.TextSize = 16
    label.Font = Enum.Font.SourceSansBold
    label.BackgroundTransparency = 1
    label.TextStrokeTransparency = 0
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.Parent = bbg

    activeVisuals[parentObj] = bbg
end

task.spawn(function()
    while task.wait(0.2) do
        local mapFolder = workspace:FindFirstChild("Map")
        local character = plr.Character or game.Players.LocalPlayer.Character
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        
        if mapFolder and rootPart then
            local stand1 = mapFolder:FindFirstChild("Stand")
            if Stand1ESPActive and stand1 and stand1:FindFirstChild("Snailsman") then
                local distance = math.floor((rootPart.Position - stand1:GetPivot().Position).Magnitude)
                if distance <= SCAN_RANGE then
                    createVisualText(stand1, Color3.fromRGB(255, 255, 255))
                    local visual = activeVisuals[stand1]
                    if visual then visual.TextLabel.Text = string.format("Snailsman - %d studs away", distance) end
                else
                    clearVisualsByTarget("Stand")
                end
            else
                clearVisualsByTarget("Stand")
            end

            local stand2 = mapFolder:FindFirstChild("Stand2")
            if Stand2ESPActive and stand2 and stand2:FindFirstChild("Snailfang") then
                local distance = math.floor((rootPart.Position - stand2:GetPivot().Position).Magnitude)
                if distance <= SCAN_RANGE then
                    createVisualText(stand2, Color3.fromRGB(255, 255, 255))
                    local visual = activeVisuals[stand2]
                    if visual then visual.TextLabel.Text = string.format("Snailfang - %d studs away", distance) end
                else
                    clearVisualsByTarget("Stand2")
                end
            else
                clearVisualsByTarget("Stand2")
            end
            
            if Stand1ESPActive or Stand2ESPActive then
                pcall(function()
                    game.Players.LocalPlayer:RequestStreamAroundAsync(rootPart.Position, SCAN_RANGE)
                end)
            end
        end
    end
end)

local DungeonEndingESPActive = false
local DUNGEON_SCAN_RANGE = 5000
local activeDungeonVisuals = {}

local function clearDungeonVisuals(targetName)
    for obj, visual in pairs(activeDungeonVisuals) do
        if obj.Parent and obj.Name == targetName then
            visual:Destroy()
            activeDungeonVisuals[obj] = nil
        end
    end
end

local function createDungeonVisualText(parentObj, color)
    if activeDungeonVisuals[parentObj] then return end
    local adornPart = parentObj:IsA("BasePart") and parentObj or parentObj:FindFirstChildWhichIsA("BasePart", true)
    if not adornPart then return end

    local bbg = Instance.new("BillboardGui")
    bbg.Size = UDim2.new(0, 250, 0, 30)
    bbg.AlwaysOnTop = true
    bbg.ExtentsOffset = Vector3.new(0, 0, 0)
    bbg.StudsOffset = Vector3.new(0, 4, 0)
    bbg.MaxDistance = DUNGEON_SCAN_RANGE
    bbg.Adornee = adornPart
    bbg.Parent = adornPart

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.TextColor3 = color
    label.TextSize = 16
    label.Font = Enum.Font.SourceSansBold
    label.BackgroundTransparency = 1
    label.TextStrokeTransparency = 0
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.Parent = bbg

    activeDungeonVisuals[parentObj] = bbg
end

task.spawn(function()
    while task.wait(0.2) do
        if DungeonEndingESPActive then
            local mapFolder = workspace:FindFirstChild("Map")
            local character = plr.Character or game.Players.LocalPlayer.Character
            local rootPart = character and character:FindFirstChild("HumanoidRootPart")
            
            if mapFolder and rootPart then
                local dungeonFolder = mapFolder:FindFirstChild("Dungeon")
                if dungeonFolder then
                    local targetObj = dungeonFolder:FindFirstChild("End") or dungeonFolder:FindFirstChild("Detection")
                    if targetObj and targetObj.Name == "End" and targetObj:FindFirstChild("Detection") then
                        targetObj = targetObj:FindFirstChild("Detection")
                    end

                    if targetObj then
                        local distance = math.floor((rootPart.Position - targetObj:GetPivot().Position).Magnitude)
                        if distance <= DUNGEON_SCAN_RANGE then
                            createDungeonVisualText(targetObj, Color3.fromRGB(0, 255, 150))
                            local visual = activeDungeonVisuals[targetObj]
                            if visual then
                                visual.TextLabel.Text = string.format("Bee Next Floor - %d studs away", distance)
                            end
                        else
                            clearDungeonVisuals(targetObj.Name)
                        end
                    else
                        clearDungeonVisuals("End")
                        clearDungeonVisuals("Detection")
                    end
                else
                    clearDungeonVisuals("End")
                    clearDungeonVisuals("Detection")
                end

                pcall(function()
                    game.Players.LocalPlayer:RequestStreamAroundAsync(rootPart.Position, DUNGEON_SCAN_RANGE)
                end)
            end
        else
            clearDungeonVisuals("End")
            clearDungeonVisuals("Detection")
        end
    end
end)

local GeneralEspTab = Window:CreateTab("General Esp", nil)

GeneralEspTab:CreateSection("Mob EsP")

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

GeneralEspTab:CreateSection("Snailsman & Snailfang")

local snailsmanToggle = GeneralEspTab:CreateToggle({
   Name = "Toggle Snailsman ESP",
   CurrentValue = false,
   Flag = "S1Toggle",
   Callback = function(Value)
      Stand1ESPActive = Value
      if not Value then clearVisualsByTarget("Stand") end
   end,
})

local snailfangToggle = GeneralEspTab:CreateToggle({
   Name = "Toggle Snailfang ESP",
   CurrentValue = false,
   Flag = "S2Toggle",
   Callback = function(Value)
      Stand2ESPActive = Value
      if not Value then clearVisualsByTarget("Stand2") end
   end,
})

GeneralEspTab:CreateSection("Bee Dungeon")

local beeEndToggle = GeneralEspTab:CreateToggle({
   Name = "Toggle Bee End ESP",
   CurrentValue = false,
   Flag = "DungeonExitToggle",
   Callback = function(Value)
      DungeonEndingESPActive = Value
      if not Value then 
          clearDungeonVisuals("End") 
          clearDungeonVisuals("Detection") 
      end
   end,
})

local CustomizationTab = Window:CreateTab("Customization", nil)

CustomizationTab:CreateSection("Filtering & Modifiers")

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

CustomizationTab:CreateSection("Mob EsP Customization")

local ESPDistanceInput = CustomizationTab:CreateInput({
    Name = "Max ESP Distance",
    PlaceholderText = "500", 
    RemoveTextAfterFocusLost = false,
    Flag = "MaxDistanceInput",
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
    Flag = "TextSizeInput",
    Callback = function(Text)
        local num = tonumber(Text)
        if num then
            espSize = num 
        end
    end,
})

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

local Window = Rayfield:CreateWindow({
   Name = "Miscellaneous Hub",
   LoadingTitle = "Script Suite",
   LoadingSubtitle = "Loaded",
   ConfigurationSaving = {
      Enabled = false
   },
   KeySystem = false
})

local MiscTab = Window:CreateTab("Miscellaneous", "settings")

local GeneralSection = MiscTab:CreateSection("Script Options")

local DestroyButton = MiscTab:CreateButton({
   Name = "Destroy Rayfield",
   Callback = function()
       Rayfield:Destroy()
   end,
})

if workspace:FindFirstChild("NPCS") then
    for _, v in ipairs(workspace.NPCS:GetChildren()) do
        espDraw(v)
    end

    workspace.NPCS.ChildAdded:Connect(function(v)
        espDraw(v)
    end)
end

Rayfield:LoadConfiguration()