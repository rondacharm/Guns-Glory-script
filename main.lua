local Rayfield = loadstring(game:HttpGet('https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua'))()

-- Random Name Generator for the Window
local suffixes = {"Hack", "Cheat", "V2", "Hub", "Prime", "Hook"}
local randomSuffix = suffixes[math.random(1, #suffixes)]
local windowName = "Guns & Glory " .. randomSuffix

local Window = Rayfield:CreateWindow({
    Name = windowName,
    LoadingTitle = "Mr.Rabux Interface",
    LoadingSubtitle = "by Mr.Rabux",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "GunsAndGloryConfig",
        FileName = "MrRabuxConfig"
    },
    Discord = {
        Enabled = false,
        Invite = "noinvitelink",
        RememberJoins = true 
    },
    KeySystem = false, 
})

-- NOTIFICATION
Rayfield:Notify({
    Title = "Script Loaded",
    Content = "Welcome to " .. windowName .. ". Created by Mr.Rabux",
    Duration = 6.5,
    Image = 4483362458,
})

-- TABS
local CombatTab = Window:CreateTab("Combat", 4483362458) -- Generic Icon
local VisualsTab = Window:CreateTab("Visuals", 4483362458)
local PlayerTab = Window:CreateTab("Player", 4483362458)
local MiscTab = Window:CreateTab("Misc", 4483362458)

-- VARIABLES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local _G = {
    AimbotEnabled = false,
    AimbotFOV = 100,
    ESPEnabled = false,
    NoRecoil = false,
    InfAmmo = false,
    RapidFire = false
}

-- FUNCTIONS

-- Aimbot (Basic Camera Lock)
local function GetClosestPlayer()
    local closest = nil
    local shortestDistance = _G.AimbotFOV

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            -- Optional: Add Team Check here if game has teams
            local pos = Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
            local magnitude = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)).Magnitude

            if magnitude < shortestDistance then
                closest = player
                shortestDistance = magnitude
            end
        end
    end
    -- Also check for "Bots" folder if applicable based on game description
    if workspace:FindFirstChild("Bots") then
        for _, bot in pairs(workspace.Bots:GetChildren()) do
            if bot:FindFirstChild("HumanoidRootPart") and bot:FindFirstChild("Humanoid") and bot.Humanoid.Health > 0 then
                local pos = Camera:WorldToViewportPoint(bot.HumanoidRootPart.Position)
                local magnitude = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)).Magnitude
                if magnitude < shortestDistance then
                    closest = bot
                    shortestDistance = magnitude
                end
            end
        end
    end
    
    return closest
end

RunService.RenderStepped:Connect(function()
    if _G.AimbotEnabled then
        local target = GetClosestPlayer()
        if target then
            local targetPart = (target:IsA("Model") and target:FindFirstChild("Head")) or (target:IsA("Player") and target.Character.Head)
            if targetPart then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPart.Position)
            end
        end
    end
end)

-- COMBAT TAB

CombatTab:CreateToggle({
    Name = "Aimbot",
    CurrentValue = false,
    Flag = "Aimbot", 
    Callback = function(Value)
        _G.AimbotEnabled = Value
    end,
})

CombatTab:CreateSlider({
    Name = "Aimbot FOV",
    Range = {10, 500},
    Increment = 1,
    Suffix = "px",
    CurrentValue = 100,
    Flag = "FOV", 
    Callback = function(Value)
        _G.AimbotFOV = Value
    end,
})

CombatTab:CreateToggle({
    Name = "No Recoil",
    CurrentValue = false,
    Flag = "NoRecoil",
    Callback = function(Value)
        _G.NoRecoil = Value
        -- Hooking specific to game would go here, loop setting camera recoil to 0
    end,
})

CombatTab:CreateToggle({
    Name = "Infinite Ammo",
    CurrentValue = false,
    Flag = "InfAmmo",
    Callback = function(Value)
        _G.InfAmmo = Value
    end,
})

CombatTab:CreateToggle({
    Name = "Rapid Fire",
    CurrentValue = false,
    Flag = "RapidFire",
    Callback = function(Value)
        _G.RapidFire = Value
    end,
})

CombatTab:CreateButton({
    Name = "Kill All Bots (Loop)",
    Callback = function()
        -- Loop through workspace.Bots and set health to 0 or TP bullet
        if workspace:FindFirstChild("Bots") then
            for _, v in pairs(workspace.Bots:GetChildren()) do
                if v:FindFirstChild("Humanoid") then
                    v.Humanoid.Health = 0
                end
            end
        else
            Rayfield:Notify({Title = "Error", Content = "No Bots folder found!", Duration = 3})
        end
    end,
})

-- VISUALS TAB

local ESPFolder = Instance.new("Folder", game.CoreGui)
ESPFolder.Name = "ESP_Folder"

local function UpdateESP()
    ESPFolder:ClearAllChildren()
    if not _G.ESPEnabled then return end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local Highlight = Instance.new("Highlight")
            Highlight.Parent = ESPFolder
            Highlight.Adornee = player.Character
            Highlight.FillColor = Color3.fromRGB(255, 0, 0)
            Highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        end
    end
end

RunService.RenderStepped:Connect(UpdateESP)

VisualsTab:CreateToggle({
    Name = "ESP (Chams)",
    CurrentValue = false,
    Flag = "ESP",
    Callback = function(Value)
        _G.ESPEnabled = Value
    end,
})

VisualsTab:CreateToggle({
    Name = "Fullbright",
    CurrentValue = false,
    Flag = "Fullbright",
    Callback = function(Value)
        if Value then
            game.Lighting.Brightness = 2
            game.Lighting.ClockTime = 14
            game.Lighting.FogEnd = 100000
            game.Lighting.GlobalShadows = false
        else
            game.Lighting.Brightness = 1
            game.Lighting.GlobalShadows = true
        end
    end,
})

VisualsTab:CreateToggle({
    Name = "Crosshair",
    CurrentValue = false,
    Flag = "Crosshair",
    Callback = function(Value)
        if Value then
            local gui = Instance.new("ScreenGui", game.CoreGui)
            gui.Name = "CustomCrosshair"
            local frame = Instance.new("Frame", gui)
            frame.Size = UDim2.new(0, 4, 0, 4)
            frame.Position = UDim2.new(0.5, -2, 0.5, -2)
            frame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        else
            if game.CoreGui:FindFirstChild("CustomCrosshair") then
                game.CoreGui.CustomCrosshair:Destroy()
            end
        end
    end,
})

-- PLAYER TAB

PlayerTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 200},
    Increment = 1,
    Suffix = "Speed",
    CurrentValue = 16,
    Flag = "WalkSpeed", 
    Callback = function(Value)
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = Value
        end
    end,
})

PlayerTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 300},
    Increment = 1,
    Suffix = "Power",
    CurrentValue = 50,
    Flag = "JumpPower", 
    Callback = function(Value)
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.JumpPower = Value
        end
    end,
})

PlayerTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Flag = "InfJump",
    Callback = function(Value)
        _G.InfJump = Value
    end,
})

game:GetService("UserInputService").JumpRequest:Connect(function()
    if _G.InfJump then
        if LocalPlayer.Character then
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
        end
    end
end)

PlayerTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Flag = "Noclip",
    Callback = function(Value)
        _G.Noclip = Value
    end,
})

RunService.Stepped:Connect(function()
    if _G.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

PlayerTab:CreateToggle({
    Name = "God Mode (Reset on Death)",
    CurrentValue = false,
    Flag = "GodMode",
    Callback = function(Value)
        if Value and LocalPlayer.Character then
            -- Simple humanoid removal method (works in some games)
            local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
            if hum then
                hum.Name = "1"
                local newHum = hum:Clone()
                newHum.Parent = LocalPlayer.Character
                newHum.Name = "Humanoid"
                wait(0.1)
                hum:Destroy()
                workspace.CurrentCamera.CameraSubject = LocalPlayer.Character
                newHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                local anim = Instance.new("Animator")
                anim.Parent = newHum
            end
        end
    end,
})

-- MISC TAB

MiscTab:CreateButton({
    Name = "FPS Boost (Remove Textures)",
    Callback = function()
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v:IsA("MeshPart") then
                v.Material = Enum.Material.SmoothPlastic
            elseif v:IsA("Texture") or v:IsA("Decal") then
                v:Destroy()
            end
        end
    end,
})

MiscTab:CreateButton({
    Name = "Unlock Third Person",
    Callback = function()
        LocalPlayer.CameraMaxZoomDistance = 1000
        LocalPlayer.CameraMinZoomDistance = 0
    end,
})

MiscTab:CreateButton({
    Name = "Teleport to Spawn",
    Callback = function()
        if workspace:FindFirstChild("SpawnLocation") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = workspace.SpawnLocation.CFrame + Vector3.new(0, 5, 0)
        end
    end,
})

MiscTab:CreateButton({
    Name = "Rejoin Server",
    Callback = function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
    end,
})

-- LOOP UPDATER (For WalkSpeed persistence)
RunService.RenderStepped:Connect(function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        if Rayfield.Flags["WalkSpeed"] and Rayfield.Flags["WalkSpeed"].CurrentValue ~= 16 then
             LocalPlayer.Character.Humanoid.WalkSpeed = Rayfield.Flags["WalkSpeed"].CurrentValue
        end
    end
end)

Rayfield:LoadConfiguration()