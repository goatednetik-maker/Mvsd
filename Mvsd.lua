--[[ 
    Kamara Hub - Murderers VS Sheriffs DUELS
    No Cooldown Guns + Hitbox & ESP
    Made by Netik
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local localPlayer = Players.LocalPlayer

-- Configuration
_G.HeadSize          = 5
_G.HitboxEnabled     = false
_G.HitboxTransparency = 0.7   -- New: 1 = fully invisible
_G.ESPEnabled        = false
_G.CooldownValue     = 0
_G.WalkSpeed         = 16
_G.AutoExecute       = false

-- Rayfield UI
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local window = Rayfield:CreateWindow({
    LoadingTitle = "Kamara Hub",
    Name = "Kamara Hub",
    LoadingSubtitle = "Made by Netik",
    Theme = "Amethyst",
    KeySystem = false,
    Discord = {
        Enabled = true,
        RememberJoins = true,
        Invite = "https://discord.gg/7bEEk5ZhTs"
    },
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "KamaraHub",
        FileName = "Config"
    }
})

-- Main Tab
local mainTab = window:CreateTab("Main", "user")

mainTab:CreateDivider("Hitbox & ESP Controls")

local hitboxSlider = mainTab:CreateSlider({
    Name = "Hitbox Size",
    CurrentValue = _G.HeadSize,
    Range = {1, 100},
    Increment = 1,
    Suffix = "studs",
    Flag = "HitboxSize",
    Callback = function(value)
        _G.HeadSize = value
    end
})

local hitboxTransSlider = mainTab:CreateSlider({
    Name = "Hitbox Transparency",
    CurrentValue = _G.HitboxTransparency,
    Range = {0, 1},
    Increment = 0.05,
    Suffix = "",
    Flag = "HitboxTransparency",
    Callback = function(value)
        _G.HitboxTransparency = value
    end
})

local hitboxToggle = mainTab:CreateToggle({
    Name = "Enable Hitbox Modification",
    CurrentValue = _G.HitboxEnabled,
    Flag = "HitboxEnabled",
    Callback = function(enabled)
        _G.HitboxEnabled = enabled
    end
})

local espToggle = mainTab:CreateToggle({
    Name = "Enable ESP",
    CurrentValue = _G.ESPEnabled,
    Flag = "ESPEnabled",
    Callback = function(enabled)
        _G.ESPEnabled = enabled
    end
})

mainTab:CreateButton({
    Name = "Reset Hitbox to Default",
    Callback = function()
        hitboxSlider:Set(5)
        hitboxTransSlider:Set(0.7)
        hitboxToggle:Set(false)
    end
})

-- Tool Cooldown Controls (includes the no-cooldown script logic)
mainTab:CreateDivider("Tool Cooldown Controls")

local cooldownSlider = mainTab:CreateSlider({
    Name = "Gun Cooldown",
    CurrentValue = _G.CooldownValue,
    Range = {0, 2.5},
    Increment = 0.05,
    Suffix = "s",
    Flag = "CooldownValue",
    Callback = function(value)
        _G.CooldownValue = value
        -- Apply to all tools
        local backpack = localPlayer:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") then
                    tool:SetAttribute("Cooldown", value)
                end
            end
        end
        if localPlayer.Character then
            for _, tool in ipairs(localPlayer.Character:GetChildren()) do
                if tool:IsA("Tool") then
                    tool:SetAttribute("Cooldown", value)
                end
            end
        end
    end
})

-- No Cooldown Auto-Apply Function (from your first script)
local function applyNoCooldown()
    pcall(function()
        local backpack = localPlayer:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") then
                    tool:SetAttribute("Cooldown", _G.CooldownValue)
                end
            end
        end
        if localPlayer.Character then
            for _, tool in ipairs(localPlayer.Character:GetChildren()) do
                if tool:IsA("Tool") then
                    tool:SetAttribute("Cooldown", _G.CooldownValue)
                end
            end
        end
    end)
end

-- Auto apply on tool/character changes
localPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid")
    applyNoCooldown()
    char.ChildAdded:Connect(applyNoCooldown)
    char.ChildRemoved:Connect(applyNoCooldown)
end)

if localPlayer:FindFirstChild("Backpack") then
    localPlayer.Backpack.ChildAdded:Connect(applyNoCooldown)
    localPlayer.Backpack.ChildRemoved:Connect(applyNoCooldown)
end

applyNoCooldown()  -- Initial call

-- Movement Controls
mainTab:CreateDivider("Movement Controls")

local walkSpeedSlider = mainTab:CreateSlider({
    Name = "WalkSpeed",
    CurrentValue = _G.WalkSpeed,
    Range = {16, 250},
    Increment = 1,
    Suffix = "studs/s",
    Flag = "WalkSpeed",
    Callback = function(value)
        _G.WalkSpeed = value
        if localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid") then
            localPlayer.Character.Humanoid.WalkSpeed = value
        end
    end
})

-- ESP & Hitbox Update Loop
local function updateHitboxes()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = player.Character.HumanoidRootPart
            if _G.HitboxEnabled then
                hrp.Size = Vector3.new(_G.HeadSize, _G.HeadSize, _G.HeadSize)
                hrp.Transparency = _G.HitboxTransparency
                hrp.BrickColor = BrickColor.new("Really blue")
                hrp.Material = Enum.Material.Neon
                hrp.CanCollide = false
            else
                hrp.Size = Vector3.new(2, 2, 1)
                hrp.Transparency = 0
                hrp.Material = Enum.Material.SmoothPlastic
                hrp.CanCollide = true
            end
        end
    end

    -- ESP
    if _G.ESPEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer and player.Character then
                if not player.Character:FindFirstChild("Highlight") then
                    local highlight = Instance.new("Highlight")
                    highlight.Adornee = player.Character
                    highlight.FillTransparency = 1
                    highlight.OutlineColor = Color3.fromRGB(0, 0, 255)
                    highlight.OutlineTransparency = 0
                    highlight.Parent = player.Character  -- Better to parent to character
                end
            end
        end
    else
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Character then
                local hl = player.Character:FindFirstChild("Highlight")
                if hl then hl:Destroy() end
            end
        end
    end
end

RunService.RenderStepped:Connect(updateHitboxes)

-- WalkSpeed on respawn
localPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid").WalkSpeed = _G.WalkSpeed
end)

-- Auto Execute (optional)
mainTab:CreateDivider("Auto Execute")
local autoExecToggle = mainTab:CreateToggle({
    Name = "Auto Execute on Rejoin",
    CurrentValue = _G.AutoExecute,
    Flag = "AutoExecute",
    Callback = function(enabled)
        _G.AutoExecute = enabled
        -- You can add queue_on_teleport here if you want
    end
})

print("Kamara Hub loaded successfully! Enjoy :)")