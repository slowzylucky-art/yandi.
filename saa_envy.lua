--[[
    Dosya: Zyphrot (Novu) V3 
    Güncelleme: V1 Aimbot sistemi gönderilen "Silence.vs Aimbot" mantığıyla değiştirildi.
    - Aimbot V1 hızı, UI'deki Normal/Carry hıza bağlandı.
    - Dıştaki task.spawn kaldırıldı, Executor Crash korumaları uygulandı.
--]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer
while not Player do
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    Player = Players.LocalPlayer
end

local camera = workspace.CurrentCamera or workspace:WaitForChild("Camera")

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local s = isMobile and 0.65 or 1

if not getgenv then
    getgenv = function() return _G end
end

local uiLocked = false
local draggableEnabled = true

-- PLAY MODE SİSTEMİ
local playMode = "Normal"
local MobileButtonsUI = {}
local UILabels = {}

local function updatePlayModeUI()
    if playMode == "AutoPlay" then
        if MobileButtonsUI["AutoWalkEnabled"] then MobileButtonsUI["AutoWalkEnabled"].Text = "AUTO\nPLAY L" end
        if MobileButtonsUI["AutoRightEnabled"] then MobileButtonsUI["AutoRightEnabled"].Text = "AUTO\nPLAY R" end
        if UILabels["AutoLeft"] then UILabels["AutoLeft"].Text = "Auto Play L" end
        if UILabels["AutoRight"] then UILabels["AutoRight"].Text = "Auto Play R" end
    else
        if MobileButtonsUI["AutoWalkEnabled"] then MobileButtonsUI["AutoWalkEnabled"].Text = "AUTO\nLEFT" end
        if MobileButtonsUI["AutoRightEnabled"] then MobileButtonsUI["AutoRightEnabled"].Text = "AUTO\nRIGHT" end
        if UILabels["AutoLeft"] then UILabels["AutoLeft"].Text = "Auto Left" end
        if UILabels["AutoRight"] then UILabels["AutoRight"].Text = "Auto Right" end
    end
end

-- AIMBOT MODE
local aimbotMode = "V1"

local function MakeDraggable(frame)
    local dragging, dragInput, dragStart, startPos
    local function update(input)
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
    frame.InputBegan:Connect(function(input)
        if uiLocked or not draggableEnabled then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging and not uiLocked and draggableEnabled then update(input) end
    end)
end

local ConfigFileName = "Zyphrot_Hub_Config_V3.json"

local Enabled = {
    CarrySpeed = false,
    LaggerMode = false,
    LaggerCarry = false,
    AutoSwitchSpeed = false,
    SafeMode = false,
    DropBR = false,
    AntiRagdoll = false,
    SpeedWhileStealing = false,
    AutoSteal = false,
    Unwalk = false,
    Optimizer = false,
    Galaxy = false,
    SpamBat = false,
    BatAimbot = false,
    GalaxySkyBright = false,
    AutoWalkEnabled = false,
    AutoRightEnabled = false,
    InfJump = false,
    ESP = false,
    Stats = false,
    SpeedMeter = false,
    AutoSwing = true,
    AutoTP = false,
    LockUI = false,
    Draggable = true,
    AimbotV1 = true,
    AimbotV2 = false,
    IntroSong = true 
}

local Values = {
    NormalSpeed = 60,
    CarrySpeed = 30,
    LaggerSpeed = 15,
    LaggerCarrySpeed = 24.5,
    AutoTPHeight = 20,
    FOV = 105.8,
}

local KEYBINDS = {
    CARRY_TOGGLE = Enum.KeyCode.C,
    LAGGER_TOGGLE = Enum.KeyCode.LeftShift,
    BATAIMBOT = Enum.KeyCode.X,
    AUTOLEFT = Enum.KeyCode.Z,
    AUTORIGHT = Enum.KeyCode.C,
    INFJUMP = Enum.KeyCode.F8,
    DROP_BRAINROT = Enum.KeyCode.H,
    TP_FLOOR = Enum.KeyCode.T,
    INSTA_RESET = Enum.KeyCode.R,
    AUTO_TP = Enum.KeyCode.T
}

local CurrentThemeIndex = 1
local isRainbow = false

local VisualSetters = {}
local MobileButtonSetters = {}
local SliderSetters = {}
local KeyButtons = {}
local waitingForKeybind = nil
local infJumpMode = "manual"

local speedMode = false
local laggerToggled = false
local laggerPhase = 0

local configLoaded = false
pcall(function()
    if readfile and isfile and isfile(ConfigFileName) then
        local data = HttpService:JSONDecode(readfile(ConfigFileName))
        if data then
            for k, v in pairs(data) do if Enabled[k] ~= nil then Enabled[k] = v end end
            for k, v in pairs(data) do if Values[k] ~= nil then Values[k] = v end end
            if data.KEY_CARRY_TOGGLE then KEYBINDS.CARRY_TOGGLE = Enum.KeyCode[data.KEY_CARRY_TOGGLE] end
            if data.KEY_LAGGER_TOGGLE then KEYBINDS.LAGGER_TOGGLE = Enum.KeyCode[data.KEY_LAGGER_TOGGLE] end
            if data.KEY_AUTO_TP then KEYBINDS.AUTO_TP = Enum.KeyCode[data.KEY_AUTO_TP] end
            if data.KEY_BATAIMBOT then KEYBINDS.BATAIMBOT = Enum.KeyCode[data.KEY_BATAIMBOT] end
            if data.KEY_AUTOLEFT then KEYBINDS.AUTOLEFT = Enum.KeyCode[data.KEY_AUTOLEFT] end
            if data.KEY_AUTORIGHT then KEYBINDS.AUTORIGHT = Enum.KeyCode[data.KEY_AUTORIGHT] end
            if data.CurrentThemeIndex then CurrentThemeIndex = data.CurrentThemeIndex end
            if data.isRainbow ~= nil then isRainbow = data.isRainbow end
            if data.infJumpMode then infJumpMode = data.infJumpMode end
            if data.playMode then playMode = data.playMode end
            
            uiLocked = Enabled.LockUI
            draggableEnabled = Enabled.Draggable ~= false
            if data.AimbotV1 ~= nil then Enabled.AimbotV1 = data.AimbotV1 end
            if data.AimbotV2 ~= nil then Enabled.AimbotV2 = data.AimbotV2 end
            if data.SafeMode ~= nil then Enabled.SafeMode = data.SafeMode end
            if Enabled.AimbotV1 then aimbotMode = "V1" elseif Enabled.AimbotV2 then aimbotMode = "V2" end

            if Enabled.LaggerCarry then
                laggerToggled = true
                laggerPhase = 2
            elseif Enabled.LaggerMode then
                laggerToggled = true
                laggerPhase = 1
            elseif Enabled.CarrySpeed then
                speedMode = true
            end

            configLoaded = true
        end
    end
end)

local function SaveConfig()
    local data = {}
    for k, v in pairs(Enabled) do data[k] = v end
    for k, v in pairs(Values) do data[k] = v end
    data.KEY_CARRY_TOGGLE = KEYBINDS.CARRY_TOGGLE.Name
    data.KEY_LAGGER_TOGGLE = KEYBINDS.LAGGER_TOGGLE.Name
    data.KEY_AUTO_TP = KEYBINDS.AUTO_TP.Name
    data.KEY_BATAIMBOT = KEYBINDS.BATAIMBOT.Name
    data.KEY_AUTOLEFT = KEYBINDS.AUTOLEFT.Name
    data.KEY_AUTORIGHT = KEYBINDS.AUTORIGHT.Name
    data.CurrentThemeIndex = CurrentThemeIndex
    data.isRainbow = isRainbow
    data.AimbotV1 = Enabled.AimbotV1
    data.AimbotV2 = Enabled.AimbotV2
    data.SafeMode = Enabled.SafeMode
    data.infJumpMode = infJumpMode
    data.playMode = playMode
    
    local success = false
    if writefile then
        pcall(function() writefile(ConfigFileName, HttpService:JSONEncode(data)) success = true end)
    end
    return success
end

-- ============================================================
-- ORTAK TETİKLEYİCİ (Mobile Button & Keybind Eşitlemesi)
-- ============================================================
local function triggerFeature(key, state, logic)
    Enabled[key] = state
    if VisualSetters[key] then VisualSetters[key](state, true) end
    if MobileButtonSetters[key] then MobileButtonSetters[key](state) end
    if logic then logic(state) end
    SaveConfig()
end

-- ============================================================
-- INTRO SİSTEMİ 
-- ============================================================
local introFinished = false
local introFinishedConnection = nil

local function runNovuIntro()
    if not Enabled.IntroSong then 
        introFinished = true
        if introFinishedConnection then introFinishedConnection() end
        return 
    end

    local TextService = game:GetService("TextService")
    local playerGui = Player:WaitForChild("PlayerGui")

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "UraniumIntro"
    screenGui.IgnoreGuiInset = true
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = playerGui

    local introSkipped = false
    local skipConnection = nil
    local introSound = nil
    local skipButton = nil

    local SOUND_ID = 99806916812608
    local SKIP_SECONDS = 10

    local MOR_ANA = Color3.fromRGB(155, 0, 255)
    local MOR_ACIK = Color3.fromRGB(200, 80, 255)
    local MOR_KOYU = Color3.fromRGB(90, 0, 160)
    local MOR_PARLAK = Color3.fromRGB(180, 50, 255)

    local blur = Instance.new("BlurEffect")
    blur.Size = 0
    blur.Parent = Lighting

    local overlay = Instance.new("Frame")
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.3
    overlay.BorderSizePixel = 0
    overlay.ZIndex = 1
    overlay.Parent = screenGui

    local darkOverlay = Instance.new("Frame")
    darkOverlay.Size = UDim2.fromScale(1, 1)
    darkOverlay.BackgroundColor3 = Color3.fromRGB(5, 5, 10)
    darkOverlay.BackgroundTransparency = 0.5
    darkOverlay.BorderSizePixel = 0
    darkOverlay.ZIndex = 1
    darkOverlay.Parent = screenGui

    local vignette = Instance.new("ImageLabel")
    vignette.Size = UDim2.fromScale(1, 1)
    vignette.BackgroundTransparency = 1
    vignette.Image = "rbxassetid://195611797"
    vignette.ImageColor3 = Color3.fromRGB(0, 0, 0)
    vignette.ImageTransparency = 0.35
    vignette.ZIndex = 2
    vignette.Parent = screenGui

    local container = Instance.new("Frame")
    container.Size = UDim2.new(0, 850, 0, 130)
    container.AnchorPoint = Vector2.new(0.5, 0.5)
    container.Position = UDim2.new(0.5, 0, 0.5, 0)
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.ClipsDescendants = false
    container.ZIndex = 5
    container.Parent = screenGui

    local mainLabel = Instance.new("TextLabel")
    mainLabel.Size = UDim2.new(1, 0, 1, 0)
    mainLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    mainLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
    mainLabel.BackgroundTransparency = 1
    mainLabel.Text = "NOVU HUB"
    mainLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    mainLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    mainLabel.TextStrokeTransparency = 0
    mainLabel.Font = Enum.Font.GothamBlack
    mainLabel.TextSize = 88
    mainLabel.TextXAlignment = Enum.TextXAlignment.Center
    mainLabel.TextTransparency = 1
    mainLabel.ZIndex = 5
    mainLabel.Parent = container

    local leftLabel = Instance.new("TextLabel")
    leftLabel.Size = UDim2.new(0, 400, 1, 0)
    leftLabel.AnchorPoint = Vector2.new(1, 0.5)
    leftLabel.Position = UDim2.new(0.5, -10, 0.5, 0)
    leftLabel.BackgroundTransparency = 1
    leftLabel.Text = "NOVU"
    leftLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    leftLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    leftLabel.TextStrokeTransparency = 0
    leftLabel.Font = Enum.Font.GothamBlack
    leftLabel.TextSize = 88
    leftLabel.TextXAlignment = Enum.TextXAlignment.Right
    leftLabel.TextTransparency = 1
    leftLabel.ZIndex = 5
    leftLabel.Visible = true
    leftLabel.Parent = container

    local rightLabel = Instance.new("TextLabel")
    rightLabel.Size = UDim2.new(0, 200, 1, 0)
    rightLabel.AnchorPoint = Vector2.new(0, 0.5)
    rightLabel.Position = UDim2.new(0.5, -10, 0.5, 0)
    rightLabel.BackgroundTransparency = 1
    rightLabel.Text = "HUB"
    rightLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    rightLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    rightLabel.TextStrokeTransparency = 0
    rightLabel.Font = Enum.Font.GothamBlack
    rightLabel.TextSize = 88
    rightLabel.TextXAlignment = Enum.TextXAlignment.Left
    rightLabel.TextTransparency = 1
    rightLabel.ZIndex = 5
    rightLabel.Visible = true
    rightLabel.Parent = container

    local lightBeam = Instance.new("Frame")
    lightBeam.Size = UDim2.new(0, 0, 1.1, 0)
    lightBeam.AnchorPoint = Vector2.new(0, 0.5)
    lightBeam.Position = UDim2.new(0, -20, 0.5, 0)
    lightBeam.BackgroundColor3 = MOR_ANA
    lightBeam.BackgroundTransparency = 0.5
    lightBeam.BorderSizePixel = 0
    lightBeam.ZIndex = 6
    lightBeam.Parent = container

    local beamGlow = Instance.new("Frame")
    beamGlow.Size = UDim2.new(0, 0, 1.3, 0)
    beamGlow.AnchorPoint = Vector2.new(0, 0.5)
    beamGlow.Position = UDim2.new(0, -20, 0.5, 0)
    beamGlow.BackgroundColor3 = MOR_ACIK
    beamGlow.BackgroundTransparency = 0.7
    beamGlow.BorderSizePixel = 0
    beamGlow.ZIndex = 5
    beamGlow.Parent = container

    local beamSparkles = Instance.new("Frame")
    beamSparkles.Size = UDim2.new(0, 0, 1, 0)
    beamSparkles.AnchorPoint = Vector2.new(0, 0.5)
    beamSparkles.Position = UDim2.new(0, -20, 0.5, 0)
    beamSparkles.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    beamSparkles.BackgroundTransparency = 0.8
    beamSparkles.BorderSizePixel = 0
    beamSparkles.ZIndex = 7
    beamSparkles.Parent = container

    local subLabel = Instance.new("TextLabel")
    subLabel.Size = UDim2.new(1, 0, 0, 40)
    subLabel.AnchorPoint = Vector2.new(0.5, 0)
    subLabel.Position = UDim2.new(0.5, 0, 0.5, 70)
    subLabel.BackgroundTransparency = 1
    subLabel.Text = "THE ONE THAT MOGS ALL. . ."
    subLabel.TextColor3 = MOR_ANA
    subLabel.Font = Enum.Font.GothamBold
    subLabel.TextSize = 14
    subLabel.TextXAlignment = Enum.TextXAlignment.Center
    subLabel.TextTransparency = 1
    subLabel.ZIndex = 5
    subLabel.Parent = screenGui

    local subLabel2 = Instance.new("TextLabel")
    subLabel2.Size = UDim2.new(1, 0, 0, 25)
    subLabel2.AnchorPoint = Vector2.new(0.5, 0)
    subLabel2.Position = UDim2.new(0.5, 0, 0.5, 105)
    subLabel2.BackgroundTransparency = 1
    subLabel2.Text = "TAP THE SCREEN TO SKIP INTRO"
    subLabel2.TextColor3 = Color3.fromRGB(100, 100, 100)
    subLabel2.Font = Enum.Font.Gotham
    subLabel2.TextSize = 11
    subLabel2.TextXAlignment = Enum.TextXAlignment.Center
    subLabel2.TextTransparency = 1
    subLabel2.ZIndex = 5
    subLabel2.Parent = screenGui

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 0, 0, 2)
    accentBar.AnchorPoint = Vector2.new(0.5, 0)
    accentBar.Position = UDim2.new(0.5, 0, 0.5, 62)
    accentBar.BackgroundColor3 = MOR_ANA
    accentBar.BackgroundTransparency = 0
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 5
    accentBar.Parent = screenGui

    local flashFrame = Instance.new("Frame")
    flashFrame.Size = UDim2.fromScale(1, 1)
    flashFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    flashFrame.BackgroundTransparency = 1
    flashFrame.BorderSizePixel = 0
    flashFrame.ZIndex = 10
    flashFrame.Parent = screenGui

    local glitchContainer = Instance.new("Frame")
    glitchContainer.Size = UDim2.new(1, 0, 1, 0)
    glitchContainer.BackgroundTransparency = 1
    glitchContainer.ZIndex = 6
    glitchContainer.Parent = screenGui

    local dripContainer = Instance.new("Frame")
    dripContainer.Size = UDim2.new(1, 0, 1, 0)
    dripContainer.BackgroundTransparency = 1
    dripContainer.ZIndex = 7
    dripContainer.Parent = screenGui

    skipButton = Instance.new("TextButton", screenGui)
    skipButton.Size = UDim2.new(0, 80, 0, 32)
    skipButton.Position = UDim2.new(1, -100, 1, -50)
    skipButton.AnchorPoint = Vector2.new(1, 1)
    skipButton.BackgroundColor3 = Color3.fromRGB(20, 0, 40)
    skipButton.BackgroundTransparency = 0.3
    skipButton.Text = "SKIP"
    skipButton.TextColor3 = MOR_ANA
    skipButton.TextSize = 14
    skipButton.Font = Enum.Font.GothamBold
    skipButton.ZIndex = 20
    Instance.new("UICorner", skipButton).CornerRadius = UDim.new(0, 8)
    local skipStroke = Instance.new("UIStroke", skipButton)
    skipStroke.Color = MOR_ANA
    skipStroke.Thickness = 1.5
    skipStroke.Transparency = 0.5
    
    skipButton.MouseButton1Click:Connect(function()
        skipIntro()
    end)

    local function doFlash(color, alpha, duration)
        flashFrame.BackgroundColor3 = color or Color3.new(1,1,1)
        flashFrame.BackgroundTransparency = 1 - (alpha or 0.85)
        task.delay(duration or 0.06, function()
            if not introSkipped then
                TweenService:Create(flashFrame, TweenInfo.new(0.1, Enum.EasingStyle.Quad), {BackgroundTransparency = 1}):Play()
            else
                flashFrame.BackgroundTransparency = 1
            end
        end)
    end

    local function runLightBeam()
        lightBeam.Size = UDim2.new(0, 45, 1.1, 0)
        beamGlow.Size = UDim2.new(0, 65, 1.3, 0)
        beamSparkles.Size = UDim2.new(0, 45, 1, 0)

        lightBeam.BackgroundTransparency = 0.35
        beamGlow.BackgroundTransparency = 0.55
        beamSparkles.BackgroundTransparency = 0.75

        local beamTween = TweenService:Create(lightBeam, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
            Position = UDim2.new(1, 20, 0.5, 0)
        })
        beamTween:Play()

        local glowTween = TweenService:Create(beamGlow, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
            Position = UDim2.new(1, 20, 0.5, 0)
        })
        glowTween:Play()

        local sparkleTween = TweenService:Create(beamSparkles, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
            Position = UDim2.new(1, 20, 0.5, 0)
        })
        sparkleTween:Play()

        local pulseCount = 0
        local pulseConnection
        pulseConnection = RunService.Heartbeat:Connect(function()
            if introSkipped then
                if pulseConnection then pulseConnection:Disconnect() end
                return
            end
            pulseCount = pulseCount + 1
            if pulseCount % 3 == 0 then
                local pulseIntensity = 0.3 + math.sin(pulseCount * 0.5) * 0.15
                lightBeam.BackgroundTransparency = 0.3 - (pulseIntensity * 0.2)
                beamGlow.BackgroundTransparency = 0.5 - (pulseIntensity * 0.1)
                beamSparkles.BackgroundTransparency = 0.7 - (pulseIntensity * 0.15)
            end
        end)

        beamTween.Completed:Wait()

        if pulseConnection then pulseConnection:Disconnect() end

        TweenService:Create(lightBeam, TweenInfo.new(0.25), {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 1.1, 0)
        }):Play()
        TweenService:Create(beamGlow, TweenInfo.new(0.25), {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 1.3, 0)
        }):Play()
        TweenService:Create(beamSparkles, TweenInfo.new(0.25), {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 1, 0)
        }):Play()
    end

    local function changeToPurple()
        task.wait(0.2)
        TweenService:Create(mainLabel, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {
            TextColor3 = MOR_ANA
        }):Play()
    end

    local glitchChars = {"!", "#", "%", "/", "[", "]", "░", "▒", "▓", "—", "=", "*", "^", "~", "¦", "¤"}

    local function glitchText(lbl, original)
        if introSkipped then return end
        for i = 1, 4 do
            if introSkipped then break end
            local s = ""
            for c in original:gmatch(".") do
                s = s .. (math.random() < 0.35 and glitchChars[math.random(#glitchChars)] or c)
            end
            lbl.Text = s
            task.wait(0.03)
        end
        if not introSkipped then
            lbl.Text = original
        end
    end

    local function addGlitchBar()
        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, 0, 0, math.random(2, 12))
        bar.Position = UDim2.new(0, 0, math.random(10, 90)/100, 0)
        bar.BackgroundColor3 = MOR_ANA
        bar.BackgroundTransparency = math.random(45, 70) / 100
        bar.BorderSizePixel = 0
        bar.ZIndex = 6
        bar.Parent = glitchContainer
        task.delay(0.1, function()
            if bar then
                TweenService:Create(bar, TweenInfo.new(0.1), {BackgroundTransparency = 1}):Play()
                task.delay(0.1, function() bar:Destroy() end)
            end
        end)
    end

    local function shakeScreen(intensity, duration)
        if introSkipped then return end
        local baseLeft = UDim2.new(0.5, -8, 0.5, 0)
        local baseRight = UDim2.new(0.5, 8, 0.5, 0)
        local startTime = tick()

        while tick() - startTime < duration and not introSkipped do
            local currentIntensity = intensity * (1 - ((tick() - startTime) / duration))
            local ox = math.random(-math.floor(currentIntensity), math.floor(currentIntensity))
            local oy = math.random(-math.floor(currentIntensity * 0.5), math.floor(currentIntensity * 0.5))
            leftLabel.Position = UDim2.new(0.5, -8 + ox, 0.5, oy)
            rightLabel.Position = UDim2.new(0.5, 8 + ox, 0.5, oy)
            task.wait(0.02)
        end

        if not introSkipped then
            TweenService:Create(leftLabel, TweenInfo.new(0.05), {Position = baseLeft}):Play()
            TweenService:Create(rightLabel, TweenInfo.new(0.05), {Position = baseRight}):Play()
        end
    end

    local function setupAudio()
        introSound = Instance.new("Sound")
        introSound.SoundId = "rbxassetid://" .. SOUND_ID
        introSound.Volume = 0.25
        introSound.PlayOnRemove = false
        introSound.Parent = screenGui
        introSound.Loaded:Wait()
        introSound:Play()
        introSound.TimePosition = SKIP_SECONDS
        return introSound
    end

    local function fadeOutAudio(duration)
        if not introSound then return end
        local startVolume = introSound.Volume
        local steps = 30
        for i = 1, steps do
            if introSkipped or not introSound then break end
            introSound.Volume = startVolume * (1 - (i / steps))
            task.wait(duration / steps)
        end
        if introSound then
            introSound.Volume = 0
            introSound:Stop()
        end
    end

    local function stopAudio()
        if introSound then
            introSound:Stop()
            introSound:Destroy()
        end
    end

    local activeDrips = 0
    local function createDrip(startX, startY, width, height, duration, delay)
        task.wait(delay)
        if introSkipped then return end
        activeDrips = activeDrips + 1

        local drip = Instance.new("Frame")
        drip.Size = UDim2.new(0, width, 0, height)
        drip.Position = UDim2.new(0.5, startX, 0.5, startY)
        drip.BackgroundColor3 = MOR_ANA
        drip.BackgroundTransparency = 0.25
        drip.BorderSizePixel = 0
        drip.ZIndex = 7
        drip.Parent = dripContainer

        local stretch = TweenService:Create(drip, TweenInfo.new(duration * 0.35), {
            Size = UDim2.new(0, width, 0, height + 22),
            BackgroundTransparency = 0.1
        })
        stretch:Play()

        task.wait(duration * 0.35)

        if introSkipped then
            drip:Destroy()
            activeDrips = activeDrips - 1
            return
        end

        local fall = TweenService:Create(drip, TweenInfo.new(duration * 0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, startX + math.random(-3, 3), 0.5, startY + 80),
            BackgroundTransparency = 1
        })
        fall:Play()

        fall.Completed:Connect(function()
            drip:Destroy()
            activeDrips = activeDrips - 1
        end)
    end

    local function startDripping()
        if introSkipped then return end
        local fullText = "NOVU HUB"
        local font = Enum.Font.GothamBlack
        local textSize = 88

        local textBoundsFull = TextService:GetTextSize(fullText, textSize, font, Vector2.new(math.huge, math.huge))
        local textHeight = textBoundsFull.Y

        local drips = {}
        local delayCounter = 0

        for i = 1, #fullText do
            local char = fullText:sub(i, i)
            local charBounds = TextService:GetTextSize(char, textSize, font, Vector2.new(math.huge, math.huge))
            local charWidth = charBounds.X

            local precedingText = fullText:sub(1, i-1)
            local precedingWidth = 0
            if i > 1 then
                precedingWidth = TextService:GetTextSize(precedingText, textSize, font, Vector2.new(math.huge, math.huge)).X
            end

            local totalTextWidth = textBoundsFull.X
            local leftEdgeOffset = -totalTextWidth / 2
            local charLeft = leftEdgeOffset + precedingWidth
            local charCenterX = charLeft + charWidth / 2

            local startY = textHeight / 2 + 3

            local rx = math.random(-2, 2)
            local ry = math.random(0, 4)

            local dripWidth = math.clamp(math.floor(charWidth * 0.35), 3, 7)
            local dripHeight = math.random(4, 7)
            local duration = 0.5 + math.random() * 0.2
            local delay = delayCounter * 0.07

            table.insert(drips, {
                startX = charCenterX + rx,
                startY = startY + ry,
                width = dripWidth,
                height = dripHeight,
                duration = duration,
                delay = delay
            })
            delayCounter = delayCounter + 1
        end

        for _, d in ipairs(drips) do
            if introSkipped then break end
            createDrip(d.startX, d.startY, d.width, d.height, d.duration, d.delay)
        end
    end

    local function skipIntro()
        if introSkipped then return end
        introSkipped = true

        stopAudio()
        if skipConnection then skipConnection:Disconnect() end

        doFlash(Color3.fromRGB(255, 255, 255), 0.8, 0.1)

        mainLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        mainLabel.Text = "NOVU HUB"

        local fadeInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        TweenService:Create(mainLabel, fadeInfo, {TextTransparency = 1}):Play()
        TweenService:Create(leftLabel, fadeInfo, {TextTransparency = 1}):Play()
        TweenService:Create(rightLabel, fadeInfo, {TextTransparency = 1}):Play()
        TweenService:Create(subLabel, fadeInfo, {TextTransparency = 1}):Play()
        TweenService:Create(subLabel2, fadeInfo, {TextTransparency = 1}):Play()
        TweenService:Create(accentBar, fadeInfo, {BackgroundTransparency = 1}):Play()
        TweenService:Create(overlay, fadeInfo, {BackgroundTransparency = 1}):Play()
        TweenService:Create(darkOverlay, fadeInfo, {BackgroundTransparency = 1}):Play()
        TweenService:Create(blur, TweenInfo.new(0.25), {Size = 0}):Play()

        task.wait(0.3)
        screenGui:Destroy()
        blur:Destroy()
        introFinished = true
        if introFinishedConnection then introFinishedConnection() end
    end

    local function playIntro()
        setupAudio()

        skipConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                skipIntro()
            end
        end)

        leftLabel.Position = UDim2.new(-0.9, 0, -0.6, 0)
        rightLabel.Position = UDim2.new(1.9, 0, 1.6, 0)
        leftLabel.Rotation = -30
        rightLabel.Rotation = 30
        mainLabel.TextTransparency = 1

        TweenService:Create(blur, TweenInfo.new(0.7), {Size = 18}):Play()
        TweenService:Create(overlay, TweenInfo.new(0.7), {BackgroundTransparency = 0.2}):Play()
        TweenService:Create(darkOverlay, TweenInfo.new(0.7), {BackgroundTransparency = 0.4}):Play()
        task.wait(0.35)

        if introSkipped then return end

        TweenService:Create(leftLabel, TweenInfo.new(0.45), {TextTransparency = 0}):Play()
        TweenService:Create(rightLabel, TweenInfo.new(0.45), {TextTransparency = 0}):Play()

        TweenService:Create(leftLabel, TweenInfo.new(0.55, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, -220, 0.5, -80), Rotation = -15
        }):Play()
        TweenService:Create(rightLabel, TweenInfo.new(0.55, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, 120, 0.5, 80), Rotation = 15
        }):Play()
        task.wait(0.45)

        if introSkipped then return end

        local smooth = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(leftLabel, smooth, {Position = UDim2.new(0.5, -170, 0.5, -50), Rotation = -8}):Play()
        TweenService:Create(rightLabel, smooth, {Position = UDim2.new(0.5, 80, 0.5, 50), Rotation = 8}):Play()
        task.wait(0.35)

        if introSkipped then return end

        TweenService:Create(leftLabel, smooth, {Position = UDim2.new(0.5, -120, 0.5, -25), Rotation = -4}):Play()
        TweenService:Create(rightLabel, smooth, {Position = UDim2.new(0.5, 40, 0.5, 25), Rotation = 4}):Play()
        task.wait(0.3)

        if introSkipped then return end

        TweenService:Create(leftLabel, smooth, {Position = UDim2.new(0.5, -60, 0.5, -10), Rotation = -2}):Play()
        TweenService:Create(rightLabel, smooth, {Position = UDim2.new(0.5, -10, 0.5, 10), Rotation = 2}):Play()
        task.wait(0.25)

        if introSkipped then return end

        local glitchEnd = tick() + 0.9
        while tick() < glitchEnd and not introSkipped do
            local ox = math.random(-20, 20)
            local oy = math.random(-10, 10)
            leftLabel.Position = UDim2.new(0.5, -60 + ox, 0.5, -10 + oy)
            rightLabel.Position = UDim2.new(0.5, -10 + ox, 0.5, 10 + oy)

            if math.random() < 0.35 then task.spawn(glitchText, leftLabel, "NOVU") end
            if math.random() < 0.35 then task.spawn(glitchText, rightLabel, "HUB") end
            if math.random() < 0.4 then addGlitchBar() end
            if math.random() < 0.1 then doFlash(MOR_ANA, 0.2, 0.03) end

            task.wait(0.045)
        end

        if introSkipped then return end

        leftLabel.Visible = false
        rightLabel.Visible = false
        mainLabel.TextTransparency = 0
        mainLabel.TextColor3 = Color3.fromRGB(255, 255, 255)

        doFlash(MOR_ANA, 0.5, 0.05)
        task.wait(0.08)
        if introSkipped then return end

        TweenService:Create(mainLabel, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, 0, 0.5, 0),
            TextSize = 92
        }):Play()
        task.wait(0.12)

        if introSkipped then return end

        TweenService:Create(mainLabel, TweenInfo.new(0.1), {TextSize = 88}):Play()

        doFlash(Color3.fromRGB(255, 255, 255), 0.95, 0.05)
        task.wait(0.02)
        doFlash(MOR_ANA, 0.65, 0.08)

        task.spawn(shakeScreen, 10, 0.25)

        runLightBeam()
        changeToPurple()

        TweenService:Create(accentBar, TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 420, 0, 2)
        }):Play()

        task.wait(0.18)
        if introSkipped then return end
        TweenService:Create(subLabel, TweenInfo.new(0.4), {TextTransparency = 0.05}):Play()
        TweenService:Create(subLabel2, TweenInfo.new(0.4), {TextTransparency = 0.15}):Play()
        task.wait(0.1)
        doFlash(Color3.fromRGB(255, 255, 255), 0.3, 0.04)

        TweenService:Create(subLabel, TweenInfo.new(0.2), {TextSize = 15}):Play()
        task.wait(0.2)
        TweenService:Create(subLabel, TweenInfo.new(0.2), {TextSize = 14}):Play()

        task.wait(0.65)
        if introSkipped then return end

        startDripping()

        while activeDrips > 0 and not introSkipped do
            task.wait(0.1)
        end

        if introSkipped then return end
        task.wait(0.45)

        fadeOutAudio(1.2)

        local fadeInfo = TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        TweenService:Create(mainLabel, fadeInfo, {TextTransparency = 1}):Play()
        TweenService:Create(subLabel, fadeInfo, {TextTransparency = 1}):Play()
        TweenService:Create(subLabel2, fadeInfo, {TextTransparency = 1}):Play()
        TweenService:Create(accentBar, fadeInfo, {BackgroundTransparency = 1}):Play()
        TweenService:Create(overlay, fadeInfo, {BackgroundTransparency = 1}):Play()
        TweenService:Create(darkOverlay, fadeInfo, {BackgroundTransparency = 1}):Play()
        TweenService:Create(blur, TweenInfo.new(0.85), {Size = 0}):Play()
        TweenService:Create(dripContainer, fadeInfo, {BackgroundTransparency = 1}):Play()

        task.wait(0.9)

        stopAudio()
        if skipConnection then skipConnection:Disconnect() end
        screenGui:Destroy()
        blur:Destroy()
        introFinished = true
        if introFinishedConnection then introFinishedConnection() end
    end

    playIntro()
end

-- ============================================================
-- GOD MODE SİSTEMİ
-- ============================================================
local godModeConnections = {}

local function applyGodMode(char)
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    
    if godModeConnections[char] then
        for _, conn in ipairs(godModeConnections[char]) do
            pcall(function() conn:Disconnect() end)
        end
        godModeConnections[char] = nil
    end
    
    local conns = {}
    
    local healthConn = hum:GetPropertyChangedSignal("Health"):Connect(function()
        if hum and hum.Parent and hum.Health < hum.MaxHealth then
            hum.Health = hum.MaxHealth
        end
    end)
    table.insert(conns, healthConn)
    
    local deathConn
    deathConn = hum.Died:Connect(function()
        task.wait(0.05)
        if hum and hum.Parent then
            hum.Health = hum.MaxHealth
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
        end
    end)
    table.insert(conns, deathConn)
    
    godModeConnections[char] = conns
    
    local connFolder = char:FindFirstChild("GodModeConns")
    if not connFolder then
        connFolder = Instance.new("Folder")
        connFolder.Name = "GodModeConns"
        connFolder.Parent = char
    end
    
    for _, conn in ipairs(conns) do
        conn.Parent = connFolder
    end
end

task.spawn(function()
    task.wait(2)
    local char = Player.Character
    if char then applyGodMode(char) end
    
    Player.CharacterAdded:Connect(function(newChar)
        task.wait(0.5)
        applyGodMode(newChar)
    end)
end)

-- ============================================================
-- TEXTO 3 SPEED SİSTEMİ + LAGGER
-- ============================================================
local lastMoveDir = Vector3.new(0, 0, 0)
local MOVE_KEYS = {
    [Enum.KeyCode.W]=true, [Enum.KeyCode.A]=true, [Enum.KeyCode.S]=true, [Enum.KeyCode.D]=true,
    [Enum.KeyCode.Up]=true, [Enum.KeyCode.Left]=true, [Enum.KeyCode.Down]=true, [Enum.KeyCode.Right]=true
}

local speedLabel = nil
local _autoSwitchWasSteal = false

local function isRagdollState(hum)
    if not hum then return true end
    local st = hum:GetState()
    return hum.PlatformStand or st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown
end

local function getActiveMoveSpeed()
    if laggerToggled then
        return laggerPhase == 2 and Values.LaggerCarrySpeed or Values.LaggerSpeed
    end
    return speedMode and Values.CarrySpeed or Values.NormalSpeed
end

local function getAutoPathSpeed()
    if laggerToggled then return Values.LaggerSpeed end
    return Values.NormalSpeed
end

local stopAimbotV1
local stopAimbotV2
local toggleAimbot

local function syncSpeedUI()
    Enabled.CarrySpeed = speedMode and not laggerToggled
    Enabled.LaggerMode = laggerToggled and laggerPhase == 1
    Enabled.LaggerCarry = laggerToggled and laggerPhase == 2

    if VisualSetters["CarrySpeed"] then VisualSetters["CarrySpeed"](Enabled.CarrySpeed, true) end
    if VisualSetters["LaggerMode"] then VisualSetters["LaggerMode"](Enabled.LaggerMode, true) end
    if VisualSetters["LaggerCarry"] then VisualSetters["LaggerCarry"](Enabled.LaggerCarry, true) end
    
    if MobileButtonSetters["CarrySpeed"] then MobileButtonSetters["CarrySpeed"](Enabled.CarrySpeed) end
    if MobileButtonSetters["LaggerMode"] then MobileButtonSetters["LaggerMode"](Enabled.LaggerMode) end
    if MobileButtonSetters["LaggerCarry"] then MobileButtonSetters["LaggerCarry"](Enabled.LaggerCarry) end
    
    if speedLabel then speedLabel.Text = string.format("%.1f", getActiveMoveSpeed()) end
end

local function toggleCarryMode(forceState)
    if forceState ~= nil then
        if forceState then
            speedMode = true
            laggerToggled = false
            laggerPhase = 0
        else
            speedMode = false
        end
    else
        if laggerToggled then
            laggerToggled = false
            laggerPhase = 0
            speedMode = true
        else
            speedMode = not speedMode
        end
    end
    syncSpeedUI()
    SaveConfig()
end

local function toggleLaggerNormal(forceState)
    if forceState ~= nil then
        if forceState then
            speedMode = false
            laggerToggled = true
            laggerPhase = 1
        else
            laggerToggled = false
            laggerPhase = 0
        end
    else
        if laggerToggled and laggerPhase == 1 then
            laggerToggled = false
            laggerPhase = 0
        else
            speedMode = false
            laggerToggled = true
            laggerPhase = 1
        end
    end
    syncSpeedUI()
    SaveConfig()
end

local function toggleLaggerCarry(forceState)
    if forceState ~= nil then
        if forceState then
            speedMode = false
            laggerToggled = true
            laggerPhase = 2
        else
            laggerToggled = false
            laggerPhase = 0
        end
    else
        if laggerToggled and laggerPhase == 2 then
            laggerToggled = false
            laggerPhase = 0
        else
            speedMode = false
            laggerToggled = true
            laggerPhase = 2
        end
    end
    syncSpeedUI()
    SaveConfig()
end

local function cycleLaggerModeKeybind()
    if not laggerToggled then
        speedMode = false
        laggerToggled = true
        laggerPhase = 2
    elseif laggerPhase == 2 then
        laggerPhase = 1
    else
        laggerPhase = 2
    end
    syncSpeedUI()
    SaveConfig()
end

local function updateAutoSwitchSpeed()
    local char = Player.Character
    if not char then return end
    
    local h = char:FindFirstChildOfClass("Humanoid")
    if not h then return end
    
    local isStealSpeed = h.WalkSpeed < 25
    
    if Enabled.SafeMode and isStealSpeed and Enabled.BatAimbot then
        triggerFeature("BatAimbot", false, function(s) toggleAimbot(s) end)
    end
    
    if not Enabled.AutoSwitchSpeed then return end
    if isStealSpeed == _autoSwitchWasSteal then return end
    _autoSwitchWasSteal = isStealSpeed
    
    if isStealSpeed then
        toggleCarryMode(true)
    else
        toggleCarryMode(false)
    end
end

task.spawn(function()
    while true do task.wait(0.1) updateAutoSwitchSpeed() end
end)

-- ============================================================
-- INFINITE JUMP
-- ============================================================
local holdInfJumpConn = nil

local function manualJumpBoost(boost)
    if not Enabled.InfJump or infJumpMode ~= "manual" then return end
    local char = Player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if root then 
        root.Velocity = Vector3.new(root.Velocity.X, boost, root.Velocity.Z) 
    end
end

local function startHoldInfJump()
    if holdInfJumpConn then holdInfJumpConn:Disconnect() end
    holdInfJumpConn = RunService.Heartbeat:Connect(function()
        if not Enabled.InfJump or infJumpMode ~= "hold" then return end
        local char = Player.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        
        local isJumpHeld = UserInputService:IsKeyDown(Enum.KeyCode.Space) or (hum.Jump == true)
        
        if isJumpHeld and root.Velocity.Y < 35 then
            root.Velocity = Vector3.new(root.Velocity.X, 55, root.Velocity.Z)
        end
        if root.Velocity.Y < -120 then
            root.Velocity = Vector3.new(root.Velocity.X, -120, root.Velocity.Z)
        end
    end)
end

local function stopHoldInfJump()
    if holdInfJumpConn then 
        holdInfJumpConn:Disconnect()
        holdInfJumpConn = nil 
    end
end

UserInputService.JumpRequest:Connect(function() manualJumpBoost(50) end)

UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Space and not UserInputService:GetFocusedTextBox() then
        task.delay(0.12, function() 
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then manualJumpBoost(50) end 
        end)
    end
end)

RunService.Heartbeat:Connect(function() 
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then manualJumpBoost(50) end 
end)

-- ============================================================
-- AIMBOT V1 (Silence.vs Mantığıyla Güncellendi)[span_3](start_span)[span_3](end_span)
-- ============================================================
-- ============================================================
-- AIMBOT V1 — Envy Mantığı (Novu Hub Entegreli)
-- ============================================================
local aimbotV1Conn = nil
local aimbotV1State = { cooldown = false }
local _envyAimbotTarget = nil

local function findBatV1()
    local char = Player.Character
    if not char then return nil end
    -- Önce elde tut
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") and (tool.Name:lower():find("bat") or tool.Name:lower():find("slap")) then
            return tool
        end
    end
    -- Sonra backpack'e bak
    local bp = Player:FindFirstChild("Backpack")
    if bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") and (tool.Name:lower():find("bat") or tool.Name:lower():find("slap")) then
                return tool
            end
        end
    end
    return nil
end

local function getClosestPlayerV1()
    local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local closest, minDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Player and plr.Character then
            local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum   = plr.Character:FindFirstChildOfClass("Humanoid")
            if tRoot and hum and hum.Health > 0 then
                local dist = (tRoot.Position - root.Position).Magnitude
                if dist < minDist then minDist = dist; closest = tRoot end
            end
        end
    end
    return closest
end

function stopAimbotV1()
    if aimbotV1Conn then aimbotV1Conn:Disconnect(); aimbotV1Conn = nil end
    aimbotV1State.cooldown = false
    _envyAimbotTarget = nil
    local char = Player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hrp then
        hrp.AssemblyLinearVelocity  = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
    if hum then hum.AutoRotate = true end
end

local function startAimbotV1()
    if aimbotV1Conn then stopAimbotV1() end

    local char = Player.Character; if not char then return end
    local hum0 = char:FindFirstChildOfClass("Humanoid")
    if hum0 then hum0.AutoRotate = false end

    aimbotV1Conn = RunService.RenderStepped:Connect(function()
        if not Enabled.BatAimbot or aimbotMode ~= "V1" then
            stopAimbotV1()
            return
        end

        local c = Player.Character; if not c then return end
        local hrp = c:FindFirstChild("HumanoidRootPart"); if not hrp then return end
        local hum = c:FindFirstChildOfClass("Humanoid"); if not hum then return end

        if Enabled.SafeMode and hum.WalkSpeed < 25 then return end

        -- Bat yoksa equip et
        if not c:FindFirstChildOfClass("Tool") then
            local bat = findBatV1()
            if bat then pcall(function() hum:EquipTool(bat) end) end
        end

        local target = getClosestPlayerV1()
        if not target then return end
        _envyAimbotTarget = target

        local targetVel = target.AssemblyLinearVelocity
        local myPos     = hrp.Position
        local targetPos = target.Position

        -- Envy tahmin formülü
        local predictPos = targetPos + targetVel * 0.14
        predictPos = predictPos + target.CFrame.LookVector * 0.3

        -- Yatay hareket — Novu Hub'ın aktif hızını kullan
        local chaseSpeed = getActiveMoveSpeed()
        local direction  = predictPos - myPos
        local flatDir    = Vector3.new(direction.X, 0, direction.Z).Unit

        -- Dikey hareket (zıplayarak kovalama)
        local desiredHeight = targetPos.Y + 3.7
        local yVel = (desiredHeight - myPos.Y) * 19.5 + targetVel.Y * 0.8
        if hum.FloorMaterial ~= Enum.Material.Air then
            yVel = math.max(yVel, 13)
        end
        yVel = math.clamp(yVel, -70, 110)

        local desiredVel = Vector3.new(flatDir.X * chaseSpeed, yVel, flatDir.Z * chaseSpeed)
        hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity:Lerp(desiredVel, 0.8)

        -- Rotasyon / bakış yönü (Envy formülü)
        local speed3      = targetVel.Magnitude
        local predictTime = math.clamp(speed3 / 150, 0.05, 0.2)
        local predictedPos2 = targetPos + targetVel * predictTime
        local toPredict = predictedPos2 - myPos
        if toPredict.Magnitude > 0.1 then
            local goalCF = CFrame.lookAt(myPos, predictedPos2)
            local diffCF = hrp.CFrame:Inverse() * goalCF
            local rx, ry, rz = diffCF:ToEulerAnglesXYZ()
            rx = math.clamp(rx, -2.5, 2.5)
            ry = math.clamp(ry, -2.5, 2.5)
            rz = math.clamp(rz, -2.5, 2.5)
            local tiltSpeed = 42
            hrp.AssemblyAngularVelocity = hrp.CFrame:VectorToWorldSpace(
                Vector3.new(rx * tiltSpeed, ry * tiltSpeed, rz * tiltSpeed)
            )
        end

        -- Vuruş menzilinde ise bat aktifleştir
        local dist = (target.Position - myPos).Magnitude
        if dist <= 12 and not aimbotV1State.cooldown then
            aimbotV1State.cooldown = true
            pcall(function()
                local bat = findBatV1()
                if bat then
                    bat:Activate()
                    local ev = bat:FindFirstChildWhichIsA("RemoteEvent")
                    if ev then ev:FireServer() end
                end
            end)
            task.delay(0.08, function() aimbotV1State.cooldown = false end)
        end
    end)
end

-- ============================================================
-- ============================================================
-- AIMBOT V2 — Finished Anti Bypass (Novu Hub Entegreli)
-- Speed: getActiveMoveSpeed() | Heartbeat | Ultra Smooth
-- ============================================================
local aimbotV2Conn = nil
local aimbotV2State = { cooldown = false }

local FAB = {
    DISTANCE  = -2.8,
    HEIGHT    = 4.75,
    V_OFFSET  = 1,
    MAX_TURN  = 28,
    VERT_SPD  = 52,
    SWING_CD  = 0.3,
    HIT_RANGE = 5,
}
local _fabLastSwing = 0

-- Anti-bat bypass: antibat/irish/cryptic GUI'larını temizle
local function quickPatchV2()
    pcall(function()
        local pg = Player:FindFirstChild("PlayerGui")
        if pg then
            for _, child in ipairs(pg:GetChildren()) do
                local n = (child.Name or ""):lower()
                if n:find("antibat") or n:find("irish") or n:find("cryptic") then
                    child:Destroy()
                end
            end
        end
        local char = Player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and not hum.AutoRotate then hum.AutoRotate = true end
        end
    end)
end

local function findBatV2()
    local char = Player.Character; if not char then return nil end
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") then
            local n = tool.Name:lower()
            if n:find("bat") or n:find("slap") then return tool end
        end
    end
    local bp = Player:FindFirstChildOfClass("Backpack")
    if bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") then
                local n = tool.Name:lower()
                if n:find("bat") or n:find("slap") then return tool end
            end
        end
    end
    return nil
end

local function ensureBatV2()
    local char = Player.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not hum then return end
    if not char:FindFirstChildOfClass("Tool") then
        local bat = findBatV2()
        if bat then pcall(function() hum:EquipTool(bat) end) end
    end
end

local function getClosestPlayerV2()
    local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local best, bestDist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player and p.Character then
            local tr  = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if tr and hum and hum.Health > 0 then
                local d = (tr.Position - hrp.Position).Magnitude
                if d < bestDist then bestDist = d; best = tr end
            end
        end
    end
    return best
end

local function swingBatV2()
    local now = tick()
    if now - _fabLastSwing < FAB.SWING_CD then return end
    _fabLastSwing = now
    local bat = findBatV2()
    if bat and bat:IsA("Tool") then
        pcall(function() bat:Activate() end)
    end
end

local function startAimbotV2()
    if aimbotV2Conn then aimbotV2Conn:Disconnect(); aimbotV2Conn = nil end
    quickPatchV2()

    aimbotV2Conn = RunService.Heartbeat:Connect(function()
        if not Enabled.BatAimbot or aimbotMode ~= "V2" then
            stopAimbotV2()
            return
        end

        local char = Player.Character; if not char then return end
        local hrp  = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
        local hum  = char:FindFirstChildOfClass("Humanoid"); if not hum then return end

        if Enabled.SafeMode and hum.WalkSpeed < 25 then return end

        -- AutoRotate bypass koruması
        if not hum.AutoRotate then hum.AutoRotate = true end

        ensureBatV2()

        local target = getClosestPlayerV2()
        if target then
            local aimPos = target.Position + Vector3.new(0, FAB.V_OFFSET, 0)
            hum.AutoRotate = false

            -- Yaw rotasyonu
            local look     = aimPos - hrp.Position
            local flatLook = Vector3.new(look.X, 0, look.Z)
            if look.Magnitude > 0.01 and flatLook.Magnitude > 0.01 then
                local targetYaw = math.deg(math.atan2(-flatLook.X, -flatLook.Z))
                local yawDelta  = (targetYaw - hrp.Orientation.Y + 180) % 360 - 180
                local yawRate   = math.clamp(yawDelta * 8, -FAB.MAX_TURN, FAB.MAX_TURN)
                hrp.AssemblyAngularVelocity = Vector3.new(0, yawRate, 0)
            else
                hrp.AssemblyAngularVelocity = Vector3.zero
            end

            -- Hareket — Novu Hub aktif hızı
            local chaseSpeed = getActiveMoveSpeed()
            local dir      = look.Unit
            local standPos = aimPos - (dir * FAB.DISTANCE) + Vector3.new(0, FAB.HEIGHT, 0)
            local moveDir  = standPos - hrp.Position
            local hDir     = Vector3.new(moveDir.X, 0, moveDir.Z)
            local hVel     = hDir.Magnitude > 0.1 and hDir.Unit * chaseSpeed or Vector3.zero
            local vVel     = Vector3.new(0, math.clamp(moveDir.Y * 3, -FAB.VERT_SPD, FAB.VERT_SPD), 0)
            hrp.AssemblyLinearVelocity = hVel + vVel

            if hDir.Magnitude > 0.5 then
                hum:Move(hDir.Unit, false)
            end

            if (hrp.Position - target.Position).Magnitude < FAB.HIT_RANGE then
                swingBatV2()
            end
        else
            hum.AutoRotate = true
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
    end)
end

function stopAimbotV2()
    if aimbotV2Conn then aimbotV2Conn:Disconnect(); aimbotV2Conn = nil end
    aimbotV2State.cooldown = false
    local c   = Player.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if hrp then
        hrp.AssemblyLinearVelocity  = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
    if hum then hum.AutoRotate = true end
end

function toggleAimbot(state)
    if state and Enabled.SafeMode then
        local char = Player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.WalkSpeed < 25 then
            triggerFeature("BatAimbot", false, function(s) end)
            return
        end
    end

    if state then
        if aimbotMode == "V1" then
            startAimbotV1()
        else
            startAimbotV2()
        end
    else
        stopAimbotV1()
        stopAimbotV2()
    end
end

local function setAimbotMode(mode)
    aimbotMode = mode
    Enabled.AimbotV1 = (mode == "V1")
    Enabled.AimbotV2 = (mode == "V2")
    if Enabled.BatAimbot then
        stopAimbotV1()
        stopAimbotV2()
        if mode == "V1" then
            startAimbotV1()
        else
            startAimbotV2()
        end
    end
    SaveConfig()
end

-- ============================================================
-- ANTI RAGDOLL
-- ============================================================
local antiRagdollMode = nil
local antiRagdollConnections = {}
local antiRagdollCached = {}
local antiRagdollIsBoosting = false
local ANTI_RAG_BOOST_SPEED = 400
local ANTI_RAG_DEFAULT_SPEED = 16

local function arCacheCharacterData()
    local char = Player.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return false end
    antiRagdollCached = { character = char, humanoid = hum, root = root }
    return true
end

local function arDisconnectAll()
    for _, conn in ipairs(antiRagdollConnections) do
        pcall(function() conn:Disconnect() end)
    end
    antiRagdollConnections = {}
end

local function arIsRagdolled()
    if not antiRagdollCached.humanoid then return false end
    local state = antiRagdollCached.humanoid:GetState()
    local ragdollStates = {
        [Enum.HumanoidStateType.Physics] = true,
        [Enum.HumanoidStateType.Ragdoll] = true,
        [Enum.HumanoidStateType.FallingDown] = true,
    }
    if ragdollStates[state] then return true end
    local endTime = Player:GetAttribute("RagdollEndTime")
    if endTime and (endTime - workspace:GetServerTimeNow()) > 0 then return true end
    return false
end

local function arForceExitRagdoll()
    if not antiRagdollCached.humanoid or not antiRagdollCached.root then return end
    pcall(function()
        Player:SetAttribute("RagdollEndTime", workspace:GetServerTimeNow())
    end)
    for _, descendant in ipairs(antiRagdollCached.character:GetDescendants()) do
        if descendant:IsA("BallSocketConstraint") or
           (descendant:IsA("Attachment") and descendant.Name:find("RagdollAttachment")) then
            descendant:Destroy()
        end
    end
    if not antiRagdollIsBoosting then
        antiRagdollIsBoosting = true
        antiRagdollCached.humanoid.WalkSpeed = ANTI_RAG_BOOST_SPEED
    end
    if antiRagdollCached.humanoid.Health > 0 then
        antiRagdollCached.humanoid:ChangeState(Enum.HumanoidStateType.Running)
    end
    antiRagdollCached.root.Anchored = false
end

local function arHeartbeatLoop()
    while antiRagdollMode == "v1" do
        task.wait()
        local currentlyRagdolled = arIsRagdolled()
        if currentlyRagdolled then
            arForceExitRagdoll()
        elseif antiRagdollIsBoosting and not currentlyRagdolled then
            antiRagdollIsBoosting = false
            if antiRagdollCached.humanoid then
                antiRagdollCached.humanoid.WalkSpeed = ANTI_RAG_DEFAULT_SPEED
            end
        end
    end
end

local function startAntiRagdoll()
    if antiRagdollMode == "v1" then return end
    if not Enabled.AntiRagdoll then return end
    if not arCacheCharacterData() then return end
    antiRagdollMode = "v1"

    local camConn = RunService.RenderStepped:Connect(function()
        local cam = workspace.CurrentCamera
        if cam and antiRagdollCached.humanoid then
            cam.CameraSubject = antiRagdollCached.humanoid
        end
    end)
    table.insert(antiRagdollConnections, camConn)

    local respawnConn = Player.CharacterAdded:Connect(function()
        antiRagdollIsBoosting = false
        task.wait(0.5)
        arCacheCharacterData()
    end)
    table.insert(antiRagdollConnections, respawnConn)

    task.spawn(arHeartbeatLoop)
end

local function stopAntiRagdoll()
    antiRagdollMode = nil
    if antiRagdollIsBoosting and antiRagdollCached.humanoid then
        antiRagdollCached.humanoid.WalkSpeed = ANTI_RAG_DEFAULT_SPEED
    end
    antiRagdollIsBoosting = false
    arDisconnectAll()
    antiRagdollCached = {}
end

local function toggleAntiRagdoll(state)
    Enabled.AntiRagdoll = state
    if state then
        startAntiRagdoll()
    else
        stopAntiRagdoll()
    end
    SaveConfig()
end

-- ============================================================
-- DİĞER FONKSİYONLAR
-- ============================================================
local Connections = {}
local dropActive = false
local DROP_ASCEND_DURATION = 0.2
local DROP_ASCEND_SPEED = 150

local function runDrop()
    if dropActive then return end
    local char = Player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    dropActive = true
    local t0 = tick()
    local dc
    dc = RunService.Heartbeat:Connect(function()
        local r = char and char:FindFirstChild("HumanoidRootPart")
        if not r then dc:Disconnect(); dropActive = false; return end
        
        if tick() - t0 >= DROP_ASCEND_DURATION then
            dc:Disconnect()
            local rp = RaycastParams.new()
            rp.FilterDescendantsInstances = {char}
            rp.FilterType = Enum.RaycastFilterType.Exclude
            local rr = workspace:Raycast(r.Position, Vector3.new(0, -2000, 0), rp)
            
            if rr then 
                local hum2 = char:FindFirstChildOfClass("Humanoid")
                local off = (hum2 and hum2.HipHeight or 2) + (r.Size.Y / 2)
                r.CFrame = CFrame.new(r.Position.X, rr.Position.Y + off, r.Position.Z)
                r.AssemblyLinearVelocity = Vector3.new(0, 0, 0) 
            end
            dropActive = false
            return 
        end
        r.AssemblyLinearVelocity = Vector3.new(r.AssemblyLinearVelocity.X, DROP_ASCEND_SPEED, r.AssemblyLinearVelocity.Z)
    end)
end

local autoTPEnabled = false

local function doAutoTPDown(force)
    local char = Player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum2 = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum2 then return end
    if not force then
        if hum2.FloorMaterial ~= Enum.Material.Air then return end
        if not (hrp.Position.Y >= Values.AutoTPHeight) then return end
    end
    hrp.CFrame = CFrame.new(hrp.Position.X, -7.00, hrp.Position.Z) * CFrame.Angles(0, select(2, hrp.CFrame:ToEulerAnglesYXZ()), 0)
    hrp.AssemblyLinearVelocity = Vector3.zero
end

local function startAutoTP()
    autoTPEnabled = true
    task.spawn(function()
        while autoTPEnabled do 
            task.wait(0.1) 
            pcall(function() doAutoTPDown(false) end) 
        end
    end)
end

local function stopAutoTP()
    autoTPEnabled = false
end

local function runTPFloor() pcall(function() doAutoTPDown(true) end) end

local function setupSpeedIndicator(char)
    local head = char:FindFirstChild("Head")
    if not head then 
        head = char:WaitForChild("Head", 5)
        if not head then return end
    end
    
    local existing = head:FindFirstChild("ZyphrotSpeedBB")
    if existing then existing:Destroy() end
    
    local bb = Instance.new("BillboardGui")
    bb.Name = "ZyphrotSpeedBB"
    bb.Adornee = head
    bb.Size = UDim2.new(0, 140, 0, 40)
    bb.StudsOffset = Vector3.new(0, 4.5, 0)
    bb.AlwaysOnTop = true
    bb.MaxDistance = 80
    bb.Parent = head
    
    local discordLabel = Instance.new("TextLabel", bb)
    discordLabel.Size = UDim2.new(1, 0, 0.5, 0)
    discordLabel.BackgroundTransparency = 1
    discordLabel.Text = "discord.gg/novuhub"
    discordLabel.TextColor3 = Color3.fromRGB(170, 0, 255)
    discordLabel.Font = Enum.Font.GothamBold
    discordLabel.TextScaled = true
    discordLabel.TextStrokeTransparency = 0
    discordLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    
    speedLabel = Instance.new("TextLabel", bb)
    speedLabel.Size = UDim2.new(1, 0, 0.5, 0)
    speedLabel.Position = UDim2.new(0, 0, 0.5, 0)
    speedLabel.BackgroundTransparency = 1
    speedLabel.Text = string.format("%.1f", getActiveMoveSpeed())
    speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    speedLabel.Font = Enum.Font.GothamBold
    speedLabel.TextScaled = true
    speedLabel.TextStrokeTransparency = 0
    speedLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    
    local function updateSpeedDisplay()
        if not speedLabel then return end
        local currentSpeed = getActiveMoveSpeed()
        speedLabel.Text = string.format("%.1f", currentSpeed)
    end
    
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not speedLabel or not speedLabel.Parent then 
            if conn then conn:Disconnect() end 
            return 
        end
        updateSpeedDisplay()
    end)
end

-- ============================================
-- TEXTO 3 CORE MOVEMENT + LAGGER DESTEĞİ
-- ============================================
RunService.Heartbeat:Connect(function()
    local char = Player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then return end
    
    if isRagdollState(hum) then 
        lastMoveDir = Vector3.new(0, 0, 0)
        return 
    end
    
    local v1Active = (Enabled.BatAimbot and aimbotMode == "V1")
    local v2Active = (Enabled.BatAimbot and aimbotMode == "V2")
    
    if not v1Active and not v2Active and not autoLeftEnabled and not autoRightEnabled then
        
        local md = hum.MoveDirection
        local currentSpeed = getActiveMoveSpeed()
        
        if md.Magnitude > 0 then
            lastMoveDir = md
            hrp.Velocity = Vector3.new(
                md.X * currentSpeed, 
                hrp.Velocity.Y, 
                md.Z * currentSpeed
            )
        elseif Enabled.AntiRagdoll and lastMoveDir.Magnitude > 0 then
            local anyHeld = false
            for key in pairs(MOVE_KEYS) do 
                if UserInputService:IsKeyDown(key) then 
                    anyHeld = true
                    break 
                end 
            end
            if anyHeld then 
                hrp.Velocity = Vector3.new(
                    lastMoveDir.X * currentSpeed, 
                    hrp.Velocity.Y, 
                    lastMoveDir.Z * currentSpeed
                ) 
            end
        end
    end
end)

local AP_L1, AP_L2 = Vector3.new(-476.47, -6.28, 92.73), Vector3.new(-483.12, -4.95, 94.81)
local AP_R1, AP_R2 = Vector3.new(-476.16, -6.52, 25.62), Vector3.new(-483.06, -5.03, 25.48)

local RIGHT_PATH = {
    Vector3.new(-472.56, -6.60, 7.78),
    Vector3.new(-470.81, -7.00, 49.99),
    Vector3.new(-470.62, -7.00, 69.13),
    Vector3.new(-470.37, -7.00, 93.93),
    Vector3.new(-472.72, -7.00, 101.29),
    Vector3.new(-473.45, -7.00, 100.05),
    Vector3.new(-483.25, -5.53, 95.78),
}

local LEFT_PATH = {
    Vector3.new(-471.75, -5.77, 110.12),
    Vector3.new(-471.50, -6.00, 90.00),
    Vector3.new(-471.20, -6.30, 70.00),
    Vector3.new(-470.90, -6.60, 50.00),
    Vector3.new(-470.60, -6.90, 30.00),
    Vector3.new(-470.30, -7.00, 20.00),
    Vector3.new(-483.20, -5.46, 24.32),
}

local alConn, arConn = nil, nil
local alPhase, arPhase = 1, 1
local wpIndex = 1
local isReturningPath = false
local isPausedPath = false

local autoLeftSetVisual = nil
local autoRightSetVisual = nil
local autoLeftEnabled = false
local autoRightEnabled = false

local function stopAutoLeft()
    if alConn then alConn:Disconnect(); alConn = nil end
    alPhase = 1
    wpIndex = 1
    local char = Player.Character
    if char then 
        local h = char:FindFirstChildOfClass("Humanoid")
        if h then h:Move(Vector3.zero, false) end
    end
    if autoLeftSetVisual then autoLeftSetVisual(false) end
    if MobileButtonSetters.AutoWalkEnabled then MobileButtonSetters.AutoWalkEnabled(false) end
end

local function stopAutoRight()
    if arConn then arConn:Disconnect(); arConn = nil end
    arPhase = 1
    wpIndex = 1
    local char = Player.Character
    if char then 
        local h = char:FindFirstChildOfClass("Humanoid")
        if h then h:Move(Vector3.zero, false) end
    end
    if autoRightSetVisual then autoRightSetVisual(false) end
    if MobileButtonSetters.AutoRightEnabled then MobileButtonSetters.AutoRightEnabled(false) end
end

local function startAutoLeft()
    if alConn then alConn:Disconnect() end
    alPhase = 1
    wpIndex = 1
    isReturningPath = false
    isPausedPath = false
    
    alConn = RunService.Heartbeat:Connect(function()
        if not autoLeftEnabled then return end
        local char = Player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end
        
        local spd = getAutoPathSpeed()
        
        if playMode == "AutoPlay" then
            if isPausedPath then return end
            local tool = char:FindFirstChildOfClass("Tool")
            local hasBrainrot = tool and (tool.Name:lower():find("brain") or tool.Name:lower():find("rot"))
            
            if hasBrainrot then
                if not isReturningPath then
                    isReturningPath = true
                    wpIndex = #LEFT_PATH - 1
                end
            end
            
            local targetPos = LEFT_PATH[wpIndex]
            if not targetPos then return end
            
            local directionVector = (targetPos - hrp.Position) * Vector3.new(1, 0, 1)
            local distance = directionVector.Magnitude
            
            if distance > 0 then
                local moveDirection = directionVector.Unit
                pcall(function() hum:Move(moveDirection) end)
                
                local speedValue = isReturningPath and 29 or 60
                local velocity = Vector3.new(moveDirection.X * speedValue, hrp.AssemblyLinearVelocity.Y, moveDirection.Z * speedValue)
                hrp.AssemblyLinearVelocity = velocity
            end
            
            if distance < 3.0 then
                if not isReturningPath then
                    wpIndex = wpIndex + 1
                    if wpIndex > #LEFT_PATH then
                        isPausedPath = true
                        pcall(function() hum:Move(Vector3.new(0, 0, 0)) end)
                        task.spawn(function()
                            task.wait(0.3)
                            isReturningPath = true
                            wpIndex = #LEFT_PATH - 1
                            isPausedPath = false
                        end)
                    end
                else
                    wpIndex = wpIndex - 1
                    if wpIndex < 1 then
                        isPausedPath = true
                        pcall(function() hum:Move(Vector3.new(0, 0, 0)) end)
                        task.spawn(function()
                            task.wait(0.2)
                            isReturningPath = false
                            wpIndex = 1
                            isPausedPath = false
                        end)
                    end
                end
            end
        else
            if alPhase == 1 then
                local tgt = Vector3.new(AP_L1.X, hrp.Position.Y, AP_L1.Z)
                if (tgt - hrp.Position).Magnitude < 1 then
                    alPhase = 2
                    local d = AP_L2 - hrp.Position
                    local mv = Vector3.new(d.X, 0, d.Z).Unit
                    hum:Move(mv, false)
                    hrp.Velocity = Vector3.new(mv.X * spd, hrp.Velocity.Y, mv.Z * spd)
                    return
                end
                local d = AP_L1 - hrp.Position
                local mv = Vector3.new(d.X, 0, d.Z).Unit
                hum:Move(mv, false)
                hrp.Velocity = Vector3.new(mv.X * spd, hrp.Velocity.Y, mv.Z * spd)
            elseif alPhase == 2 then
                local tgt = Vector3.new(AP_L2.X, hrp.Position.Y, AP_L2.Z)
                if (tgt - hrp.Position).Magnitude < 1 then
                    hum:Move(Vector3.zero, false)
                    hrp.Velocity = Vector3.zero
                    autoLeftEnabled = false
                    if alConn then alConn:Disconnect(); alConn = nil end
                    alPhase = 1
                    if autoLeftSetVisual then autoLeftSetVisual(false) end
                    if MobileButtonSetters.AutoWalkEnabled then MobileButtonSetters.AutoWalkEnabled(false) end
                    return
                end
                local d = AP_L2 - hrp.Position
                local mv = Vector3.new(d.X, 0, d.Z).Unit
                hum:Move(mv, false)
                hrp.Velocity = Vector3.new(mv.X * spd, hrp.Velocity.Y, mv.Z * spd)
            end
        end
    end)
end

local function startAutoRight()
    if arConn then arConn:Disconnect() end
    arPhase = 1
    wpIndex = 1
    isReturningPath = false
    isPausedPath = false
    
    arConn = RunService.Heartbeat:Connect(function()
        if not autoRightEnabled then return end
        local char = Player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end
        
        local spd = getAutoPathSpeed()
        
        if playMode == "AutoPlay" then
            if isPausedPath then return end
            local tool = char:FindFirstChildOfClass("Tool")
            local hasBrainrot = tool and (tool.Name:lower():find("brain") or tool.Name:lower():find("rot"))
            
            if hasBrainrot then
                if not isReturningPath then
                    isReturningPath = true
                    wpIndex = #RIGHT_PATH - 1
                end
            end
            
            local targetPos = RIGHT_PATH[wpIndex]
            if not targetPos then return end
            
            local directionVector = (targetPos - hrp.Position) * Vector3.new(1, 0, 1)
            local distance = directionVector.Magnitude
            
            if distance > 0 then
                local moveDirection = directionVector.Unit
                pcall(function() hum:Move(moveDirection) end)
                
                local speedValue = isReturningPath and 29 or 60
                local velocity = Vector3.new(moveDirection.X * speedValue, hrp.AssemblyLinearVelocity.Y, moveDirection.Z * speedValue)
                hrp.AssemblyLinearVelocity = velocity
            end
            
            if distance < 3.0 then
                if not isReturningPath then
                    wpIndex = wpIndex + 1
                    if wpIndex > #RIGHT_PATH then
                        isPausedPath = true
                        pcall(function() hum:Move(Vector3.new(0, 0, 0)) end)
                        task.spawn(function()
                            task.wait(0.3)
                            isReturningPath = true
                            wpIndex = #RIGHT_PATH - 1
                            isPausedPath = false
                        end)
                    end
                else
                    wpIndex = wpIndex - 1
                    if wpIndex < 1 then
                        isPausedPath = true
                        pcall(function() hum:Move(Vector3.new(0, 0, 0)) end)
                        task.spawn(function()
                            task.wait(0.2)
                            isReturningPath = false
                            wpIndex = 1
                            isPausedPath = false
                        end)
                    end
                end
            end
        else
            if arPhase == 1 then
                local tgt = Vector3.new(AP_R1.X, hrp.Position.Y, AP_R1.Z)
                if (tgt - hrp.Position).Magnitude < 1 then
                    arPhase = 2
                    local d = AP_R2 - hrp.Position
                    local mv = Vector3.new(d.X, 0, d.Z).Unit
                    hum:Move(mv, false)
                    hrp.Velocity = Vector3.new(mv.X * spd, hrp.Velocity.Y, mv.Z * spd)
                    return
                end
                local d = AP_R1 - hrp.Position
                local mv = Vector3.new(d.X, 0, d.Z).Unit
                hum:Move(mv, false)
                hrp.Velocity = Vector3.new(mv.X * spd, hrp.Velocity.Y, mv.Z * spd)
            elseif arPhase == 2 then
                local tgt = Vector3.new(AP_R2.X, hrp.Position.Y, AP_R2.Z)
                if (tgt - hrp.Position).Magnitude < 1 then
                    hum:Move(Vector3.zero, false)
                    hrp.Velocity = Vector3.zero
                    autoRightEnabled = false
                    if arConn then arConn:Disconnect(); arConn = nil end
                    arPhase = 1
                    if autoRightSetVisual then autoRightSetVisual(false) end
                    if MobileButtonSetters.AutoRightEnabled then MobileButtonSetters.AutoRightEnabled(false) end
                    return
                end
                local d = AP_R2 - hrp.Position
                local mv = Vector3.new(d.X, 0, d.Z).Unit
                hum:Move(mv, false)
                hrp.Velocity = Vector3.new(mv.X * spd, hrp.Velocity.Y, mv.Z * spd)
            end
        end
    end)
end

local savedAnimations = {}
local function startUnwalk()
    local c = Player.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if hum then for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end end
    local anim = c and c:FindFirstChild("Animate")
    if anim then savedAnimations.Animate = anim:Clone() anim:Destroy() end
end
local function stopUnwalk()
    local c = Player.Character
    if c and savedAnimations.Animate then savedAnimations.Animate:Clone().Parent = c savedAnimations.Animate = nil end
end

local function hookFOV()
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = Values.FOV end
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hookFOV)

-- ============================================
-- PLAYER ESP
-- ============================================
local espEnabled = false
local espObjects = {}
local espConns = {}

local function getHum(plr)
    local c = plr.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function isTargetValid(plr)
    if plr == Player then return false end
    local c = plr.Character
    if not c then return false end
    local hum = c:FindFirstChildOfClass("Humanoid")
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return false end
    if hum.Health <= 0 then return false end
    if c:FindFirstChildOfClass("ForceField") then return false end
    return true
end

local function removeESP(plr)
    local data = espObjects[plr]
    if data then
        if data.Group then data.Group:Destroy() end
        if data.Tracer and type(data.Tracer) == "table" and data.Tracer.Remove then 
            pcall(function() data.Tracer:Remove() end) 
        end
    end
    espObjects[plr] = nil
end

local function createESP(plr)
    if not isTargetValid(plr) then return end
    if espObjects[plr] then return end
    
    local char = plr.Character
    local root = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if not root or not head then return end
    
    local group = Instance.new("Folder")
    group.Name = "NovuESP"
    group.Parent = char
    
    local box = Instance.new("BoxHandleAdornment")
    box.Name = "Box"
    box.Adornee = root
    box.Size = Vector3.new(4, 6, 2)
    box.Color3 = Color3.fromRGB(155, 0, 255)
    box.Transparency = 0.7
    box.ZIndex = 10
    box.AlwaysOnTop = true
    box.Parent = group
    
    local boxGlow = Instance.new("BoxHandleAdornment")
    boxGlow.Name = "BoxGlow"
    boxGlow.Adornee = root
    boxGlow.Size = Vector3.new(4.4, 6.4, 2.4)
    boxGlow.Color3 = Color3.fromRGB(155, 0, 255)
    boxGlow.Transparency = 0.3
    boxGlow.ZIndex = 9
    boxGlow.AlwaysOnTop = true
    boxGlow.Parent = group
    
    local bb = Instance.new("BillboardGui")
    bb.Name = "NameTag"
    bb.Adornee = head
    bb.Size = UDim2.new(0, 200, 0, 45)
    bb.StudsOffset = Vector3.new(0, 4.2, 0)
    bb.AlwaysOnTop = true
    bb.Parent = group
    
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = plr.DisplayName
    lbl.TextColor3 = Color3.fromRGB(155, 0, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextScaled = true
    lbl.TextStrokeTransparency = 0.3
    lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    lbl.Parent = bb
    
    local healthBB = Instance.new("BillboardGui")
    healthBB.Name = "HealthBar"
    healthBB.Adornee = head
    healthBB.Size = UDim2.new(0, 50, 0, 6)
    healthBB.StudsOffset = Vector3.new(0, 2.2, 0)
    healthBB.AlwaysOnTop = true
    healthBB.Parent = group
    
    local healthBg = Instance.new("Frame")
    healthBg.Size = UDim2.new(1, 0, 1, 0)
    healthBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    healthBg.BorderSizePixel = 0
    healthBg.Parent = healthBB
    
    local healthFill = Instance.new("Frame")
    healthFill.Size = UDim2.new(1, 0, 1, 0)
    healthFill.BackgroundColor3 = Color3.fromRGB(155, 0, 255)
    healthFill.BorderSizePixel = 0
    healthFill.Parent = healthBg
    
    local tracer = nil
    pcall(function()
        tracer = Drawing.new("Line")
        tracer.Visible = true
        tracer.Color = Color3.new(155/255, 0, 1)
        tracer.Thickness = 2
        tracer.Transparency = 0.5
        tracer.ZIndex = 5
    end)
    
    local data = {
        Group = group,
        Box = box,
        BoxGlow = boxGlow,
        NameTag = bb,
        HealthBar = healthBB,
        HealthFill = healthFill,
        Tracer = tracer,
        Root = root,
        Head = head,
        Player = plr
    }
    espObjects[plr] = data
end

local function updateESP()
    if not espEnabled then return end
    local lc = Player.Character
    if not lc then return end
    local lr = lc:FindFirstChild("HumanoidRootPart")
    if not lr then return end
    local lp2, lv = camera:WorldToViewportPoint(lr.Position)
    if not lv then return end
    
    for plr, data in pairs(espObjects) do
        if not isTargetValid(plr) then
            removeESP(plr)
        else
            local hum = getHum(plr)
            if hum and data.HealthFill then
                local h = hum.Health / hum.MaxHealth
                data.HealthFill.Size = UDim2.new(h, 0, 1, 0)
                data.HealthFill.BackgroundColor3 = Color3.fromRGB(
                    155 + (1 - h) * 60,
                    0,
                    255 - (1 - h) * 100
                )
            end
            
            if data.Root and data.Tracer then
                local ep, ev = camera:WorldToViewportPoint(data.Root.Position)
                if ev and lv then
                    pcall(function()
                        data.Tracer.From = Vector2.new(lp2.X, lp2.Y)
                        data.Tracer.To = Vector2.new(ep.X, ep.Y)
                        data.Tracer.Visible = true
                    end)
                else
                    pcall(function() data.Tracer.Visible = false end)
                end
            end
        end
    end
end

local function enableESP()
    espEnabled = true
    Enabled.ESP = true
    SaveConfig()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Player then pcall(function() createESP(plr) end) end
    end
    for _, conn in ipairs(espConns) do if conn and conn.Connected then conn:Disconnect() end end
    espConns = {}
    table.insert(espConns, Players.PlayerAdded:Connect(function(plr)
        if plr == Player then return end
        plr.CharacterAdded:Connect(function()
            task.wait(0.1)
            if espEnabled then pcall(function() createESP(plr) end) end
        end)
    end))
    table.insert(espConns, Players.PlayerRemoving:Connect(removeESP))
    table.insert(espConns, RunService.RenderStepped:Connect(function()
        if espEnabled then updateESP() end
    end))
end

local function disableESP()
    espEnabled = false
    Enabled.ESP = false
    SaveConfig()
    for plr in pairs(espObjects) do removeESP(plr) end
    espObjects = {}
    for _, conn in ipairs(espConns) do if conn and conn.Connected then conn:Disconnect() end end
    espConns = {}
end

-- ============================================
-- GUI OLUŞTURMA & TEMA SİSTEMİ
-- ============================================
local Themes = {
    ["Novu Dark Purple"] = { P = Color3.fromRGB(155, 0, 255), L = Color3.fromRGB(200, 80, 255), D = Color3.fromRGB(90, 0, 160) },
    ["Crimson Red"] = { P = Color3.fromRGB(220, 20, 60), L = Color3.fromRGB(255, 60, 90), D = Color3.fromRGB(150, 15, 40) },
    ["Cyberpunk Yellow"] = { P = Color3.fromRGB(255, 215, 0), L = Color3.fromRGB(255, 235, 100), D = Color3.fromRGB(180, 150, 0) },
    ["Neon Green"] = { P = Color3.fromRGB(50, 255, 50), L = Color3.fromRGB(100, 255, 100), D = Color3.fromRGB(20, 180, 20) },
    ["Rainbow Mode"] = { P = Color3.fromRGB(255, 255, 255), L = Color3.fromRGB(255, 255, 255), D = Color3.fromRGB(255, 255, 255) }
}
local ThemeNames = {"Novu Dark Purple", "Crimson Red", "Cyberpunk Yellow", "Neon Green", "Rainbow Mode"}

local C = {
    bg = Color3.fromRGB(0, 0, 0), 
    sidebar = Color3.fromRGB(8, 2, 12), 
    primary = Themes["Novu Dark Purple"].P, 
    primaryLight = Themes["Novu Dark Purple"].L,
    primaryDark = Themes["Novu Dark Purple"].D,
    text = Color3.fromRGB(255, 255, 255), 
    textMuted = Color3.fromRGB(150, 100, 200),
    elementBg = Color3.fromRGB(12, 5, 20), 
    border = Color3.fromRGB(110, 0, 200), 
    success = Color3.fromRGB(40, 200, 100)
}

local ThemeUpdateFuncs = {}
local function UpdateThemeColors(p, l, d)
    C.primary = p; C.primaryLight = l; C.primaryDark = d
    for _, func in ipairs(ThemeUpdateFuncs) do func(p, l, d) end
end

RunService.RenderStepped:Connect(function()
    if isRainbow then
        local hue = tick() % 5 / 5
        local rgb = Color3.fromHSV(hue, 1, 1)
        local light = Color3.fromHSV(hue, 0.6, 1)
        local dark = Color3.fromHSV(hue, 1, 0.5)
        UpdateThemeColors(rgb, light, dark)
    end
end)

local guiParent
pcall(function() guiParent = (gethui and gethui()) or CoreGui end)
if not guiParent then
    guiParent = Player:WaitForChild("PlayerGui")
end

local sg = Instance.new("ScreenGui")
sg.Name = "ZyphrotHub_V3"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true 
sg.Parent = guiParent
sg.Enabled = false

local function playSound(id, vol)
    pcall(function()
        local sound = Instance.new("Sound", SoundService)
        sound.SoundId = id sound.Volume = vol or 0.3 sound:Play()
        game:GetService("Debris"):AddItem(sound, 1)
    end)
end

local guiVisible = true

local function attachRipple(btn, targetFrame)
    targetFrame = targetFrame or btn
    targetFrame.ClipsDescendants = true
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            task.spawn(function()
                local ripple = Instance.new("Frame", targetFrame)
                ripple.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ripple.AnchorPoint = Vector2.new(0.5, 0.5)
                ripple.Size = UDim2.new(0, 0, 0, 0)
                
                local x = input.Position.X - targetFrame.AbsolutePosition.X
                local y = input.Position.Y - targetFrame.AbsolutePosition.Y
                ripple.Position = UDim2.new(0, x, 0, y)
                ripple.ZIndex = targetFrame.ZIndex + 1
                ripple.BackgroundTransparency = 0.6
                Instance.new("UICorner", ripple).CornerRadius = UDim.new(1, 0)
                
                local maxSize = math.max(targetFrame.AbsoluteSize.X, targetFrame.AbsoluteSize.Y) * 2
                local t = TweenService:Create(ripple, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.new(0, maxSize, 0, maxSize),
                    BackgroundTransparency = 1
                })
                t:Play()
                task.wait(0.4)
                ripple:Destroy()
            end)
        end
    end)
end

local toggleMenuBtn = Instance.new("TextButton", sg)
toggleMenuBtn.Size = UDim2.new(0, 45, 0, 45)
toggleMenuBtn.Position = UDim2.new(1, -65, 0, 15) 
toggleMenuBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
toggleMenuBtn.BackgroundTransparency = 0.3
toggleMenuBtn.Text = "NB"
toggleMenuBtn.TextColor3 = C.primary
toggleMenuBtn.Font = Enum.Font.GothamBlack
toggleMenuBtn.TextSize = 18
toggleMenuBtn.ZIndex = 10 
Instance.new("UICorner", toggleMenuBtn).CornerRadius = UDim.new(0, 8)
attachRipple(toggleMenuBtn)

local toggleStroke = Instance.new("UIStroke", toggleMenuBtn)
toggleStroke.Thickness = 2
toggleStroke.Color = C.primary
local toggleGradient = Instance.new("UIGradient", toggleStroke)
toggleGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C.primaryLight),
    ColorSequenceKeypoint.new(0.5, C.border),
    ColorSequenceKeypoint.new(1, C.primaryDark)
})

table.insert(ThemeUpdateFuncs, function(p, l, d)
    if toggleMenuBtn.Parent then
        toggleMenuBtn.TextColor3 = p
        toggleGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, l),
            ColorSequenceKeypoint.new(0.5, C.border),
            ColorSequenceKeypoint.new(1, d)
        })
    end
end)

local btnStrokes = {}
local btnGlows = {}

if isMobile then
    local btnW = 60
    local btnH = 55
    local gap  = 8
    local rightMargin = 12

    local function flashMobBtn(btn)
        if not btn then return end
        local stroke = btnStrokes[btn]
        local glow = btnGlows[btn]
        
        TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundColor3 = Color3.fromRGB(110, 0, 200), TextColor3 = Color3.fromRGB(255, 255, 255) }):Play()
        if stroke then TweenService:Create(stroke, TweenInfo.new(0.1), { Color = Color3.fromRGB(200, 80, 255) }):Play() end
        if glow then TweenService:Create(glow, TweenInfo.new(0.1), { ImageTransparency = 0.2 }):Play() end
        
        task.delay(0.3, function()
            TweenService:Create(btn, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(0, 0, 0), TextColor3 = Color3.fromRGB(255, 255, 255) }):Play()
            if stroke then TweenService:Create(stroke, TweenInfo.new(0.2), { Color = Color3.fromRGB(30, 30, 30) }):Play() end
            if glow then TweenService:Create(glow, TweenInfo.new(0.2), { ImageTransparency = 1 }):Play() end
        end)
    end

    local function createMobBtn(text, key, col, row, isAction)
        local btn = Instance.new("TextButton", sg)
        btn.Size    = UDim2.new(0, btnW, 0, btnH)
        btn.AnchorPoint = Vector2.new(1, 0.5)
        local xOffset = -(rightMargin + (1 - col) * (btnW + gap))
        local totalHeight = (4 * btnH) + (3 * gap)
        local startYOffset = -(totalHeight / 2) + (btnH / 2)
        local yOffset = startYOffset + (row * (btnH + gap))
        
        btn.Position = UDim2.new(1, xOffset, 0.5, yOffset)
        btn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        btn.BackgroundTransparency = 0
        btn.Text    = text
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font    = Enum.Font.GothamBold
        btn.TextSize = 11
        btn.AutoButtonColor = false
        btn.ZIndex  = 10
        btn.TextWrapped = true
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
        
        local stroke = Instance.new("UIStroke", btn)
        stroke.Color = Color3.fromRGB(30, 30, 30)
        stroke.Thickness = 1.5
        stroke.Transparency = 0.5
        btnStrokes[btn] = stroke

        local glow = Instance.new("ImageLabel", btn)
        glow.AnchorPoint = Vector2.new(0.5, 0.5)
        glow.Position = UDim2.new(0.5, 0, 0.5, 0)
        glow.Size = UDim2.new(1, 0, 1, 0)
        glow.BackgroundTransparency = 1
        glow.Image = "rbxassetid://1316045217" 
        glow.ImageColor3 = Color3.fromRGB(155, 0, 255)
        glow.ImageTransparency = 1
        glow.ZIndex = 9 
        glow.ScaleType = Enum.ScaleType.Stretch
        Instance.new("UICorner", glow).CornerRadius = UDim.new(0, 12)
        btnGlows[btn] = glow

        local function setOn(isActive)
            if isActive then
                TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(110, 0, 200), TextColor3 = Color3.fromRGB(255, 255, 255) }):Play()
                if btnStrokes[btn] then TweenService:Create(btnStrokes[btn], TweenInfo.new(0.15), { Color = Color3.fromRGB(200, 80, 255) }):Play() end
                if btnGlows[btn] then TweenService:Create(btnGlows[btn], TweenInfo.new(0.15), { ImageTransparency = 0.2 }):Play() end
            else
                TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(0, 0, 0), TextColor3 = Color3.fromRGB(255, 255, 255) }):Play()
                if btnStrokes[btn] then TweenService:Create(btnStrokes[btn], TweenInfo.new(0.15), { Color = Color3.fromRGB(30, 30, 30) }):Play() end
                if btnGlows[btn] then TweenService:Create(btnGlows[btn], TweenInfo.new(0.15), { ImageTransparency = 1 }):Play() end
            end
        end
        
        MobileButtonSetters[key] = setOn
        MobileButtonsUI[key] = btn
        if not isAction then 
            if key == "AutoWalkEnabled" then autoLeftSetVisual = setOn end
            if key == "AutoRightEnabled" then autoRightSetVisual = setOn end
        end

        local dragStart, startPos, dragging, hasDragged = nil, nil, false, false
        btn.InputBegan:Connect(function(input)
            if uiLocked or not draggableEnabled then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                hasDragged = false
                dragStart = input.Position
                startPos = btn.Position
            end
        end)

        btn.InputChanged:Connect(function(input)
            if dragging and not uiLocked and draggableEnabled and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                if delta.Magnitude > 3 then
                    hasDragged = true
                    btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                end
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        btn.Activated:Connect(function()
            if hasDragged then return end
            playSound("rbxassetid://6895079813", 0.4)
            if isAction then
                if key == "DropBR" then runDrop()
                elseif key == "TPDown" then runTPFloor()
                end
                flashMobBtn(btn)
            else
                local newState = not Enabled[key]
                if key == "BatAimbot" then 
                    triggerFeature("BatAimbot", newState, function(s) toggleAimbot(s) end)
                elseif key == "CarrySpeed" then 
                    toggleCarryMode(newState)
                elseif key == "LaggerCarry" then 
                    toggleLaggerCarry(newState)
                elseif key == "LaggerMode" then 
                    toggleLaggerNormal(newState)
                else
                    triggerFeature(key, newState, function(s)
                        if key == "AutoWalkEnabled" then
                            autoLeftEnabled = s
                            if s then 
                                if autoRightEnabled then 
                                    autoRightEnabled = false; stopAutoRight()
                                    if autoRightSetVisual then autoRightSetVisual(false) end
                                    if MobileButtonSetters.AutoRightEnabled then MobileButtonSetters.AutoRightEnabled(false) end
                                end
                                startAutoLeft() 
                            else 
                                stopAutoLeft() 
                            end
                        elseif key == "AutoRightEnabled" then
                            autoRightEnabled = s
                            if s then 
                                if autoLeftEnabled then 
                                    autoLeftEnabled = false; stopAutoLeft()
                                    if autoLeftSetVisual then autoLeftSetVisual(false) end
                                    if MobileButtonSetters.AutoWalkEnabled then MobileButtonSetters.AutoWalkEnabled(false) end
                                end
                                startAutoRight() 
                            else 
                                stopAutoRight() 
                            end
                        elseif key == "ESP" then if s then enableESP() else disableESP() end
                        elseif key == "AntiRagdoll" then toggleAntiRagdoll(s)
                        end
                    end)
                end
            end
        end)
        return btn
    end

    createMobBtn("DROP\nBR", "DropBR", 0, 0, true)
    createMobBtn("AUTO\nLEFT", "AutoWalkEnabled", 1, 0, false)
    createMobBtn("BAT\nAIMBOT", "BatAimbot", 0, 1, false)
    createMobBtn("AUTO\nRIGHT", "AutoRightEnabled", 1, 1, false)
    createMobBtn("TP\nDOWN", "TPDown", 0, 2, true)
    createMobBtn("CARRY\nSPD", "CarrySpeed", 1, 2, false)
    createMobBtn("LAGGER\nCARRY", "LaggerCarry", 0, 3, false)
    createMobBtn("LAGGER\nMODE", "LaggerMode", 1, 3, false)
end

-- ============================================================
-- MAIN GUI WINDOW
-- ============================================================
local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0, 450 * s, 0, 550 * s)
main.Position = UDim2.new(0.5, -225 * s, 0.5, -275 * s)
main.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
main.BackgroundTransparency = 0.25
main.BorderSizePixel = 0
main.Active = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8 * s)

MakeDraggable(main)

-- ============================================================
-- ANIME ARKAPLAN GÖRSELİ
-- ============================================================
local mainBgImage = Instance.new("ImageLabel", main)
mainBgImage.Name = "AnimeBackground"
mainBgImage.Size = UDim2.new(1, 0, 1, 0)
mainBgImage.Position = UDim2.new(0, 0, 0, 0)
mainBgImage.BackgroundTransparency = 1
mainBgImage.Image = "rbxassetid://102436784770327"
mainBgImage.ImageTransparency = 0
mainBgImage.ZIndex = 0
mainBgImage.ScaleType = Enum.ScaleType.Crop
mainBgImage.ImageColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", mainBgImage).CornerRadius = UDim.new(0, 8 * s)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Thickness = 2
mainStroke.Color = C.primary
mainStroke.Transparency = 0.5
local mainGradient = Instance.new("UIGradient", mainStroke)
mainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C.primaryLight),
    ColorSequenceKeypoint.new(0.5, C.border),
    ColorSequenceKeypoint.new(1, C.primaryDark)
})

table.insert(ThemeUpdateFuncs, function(p, l, d)
    if mainGradient.Parent then
        mainGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, l),
            ColorSequenceKeypoint.new(0.5, C.border),
            ColorSequenceKeypoint.new(1, d)
        })
    end
end)

task.spawn(function()
    while main and main.Parent do
        TweenService:Create(mainStroke, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Thickness = 3 }):Play()
        task.wait(1.5)
        TweenService:Create(mainStroke, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Thickness = 2 }):Play()
        task.wait(1.5)
    end
end)

toggleMenuBtn.MouseButton1Click:Connect(function()
    guiVisible = not guiVisible
    main.Visible = guiVisible
    playSound("rbxassetid://6895079813", 0.4)
end)

-- ============================================================
-- SIDEBAR
-- ============================================================
local sidebar = Instance.new("Frame", main)
sidebar.Size = UDim2.new(0, 160 * s, 1, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
sidebar.BackgroundTransparency = 0.3
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 2
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 8 * s)

local logoTitle = Instance.new("TextLabel", sidebar)
logoTitle.Size = UDim2.new(1, 0, 0, 40 * s)
logoTitle.BackgroundTransparency = 1
logoTitle.Text = "NOVU"
logoTitle.TextColor3 = Color3.new(1, 1, 1) 
logoTitle.Font = Enum.Font.GothamBlack
logoTitle.TextSize = 22 * s
logoTitle.ZIndex = 2

local titleGrad = Instance.new("UIGradient", logoTitle)
titleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C.primaryLight),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, C.primaryDark)
})

local titleUnderline = Instance.new("Frame", sidebar)
titleUnderline.Size = UDim2.new(0.7, 0, 0, 2 * s)
titleUnderline.Position = UDim2.new(0.15, 0, 0, 42 * s)
titleUnderline.BackgroundColor3 = C.primary
titleUnderline.BorderSizePixel = 0
titleUnderline.ZIndex = 2

task.spawn(function()
    while titleUnderline and titleUnderline.Parent do
        TweenService:Create(titleUnderline, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Size = UDim2.new(0.8, 0, 0, 2 * s) }):Play()
        task.wait(1)
        TweenService:Create(titleUnderline, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Size = UDim2.new(0.6, 0, 0, 2 * s) }):Play()
        task.wait(1)
    end
end)

local discordLabelSide = Instance.new("TextLabel", sidebar)
discordLabelSide.Size = UDim2.new(1, 0, 0, 20 * s)
discordLabelSide.Position = UDim2.new(0, 0, 0, 46 * s)
discordLabelSide.BackgroundTransparency = 1
discordLabelSide.Text = "discord.gg/novuhub"
discordLabelSide.TextColor3 = C.primary
discordLabelSide.Font = Enum.Font.GothamMedium
discordLabelSide.TextSize = 10 * s
discordLabelSide.ZIndex = 2

local userInfoFrame = Instance.new("Frame", sidebar)
userInfoFrame.Size = UDim2.new(1, 0, 0, 60 * s)
userInfoFrame.Position = UDim2.new(0, 0, 1, -60 * s)
userInfoFrame.BackgroundTransparency = 1
userInfoFrame.ZIndex = 2

local userAvatar = Instance.new("ImageLabel", userInfoFrame)
userAvatar.Size = UDim2.new(0, 32 * s, 0, 32 * s)
userAvatar.Position = UDim2.new(0, 12 * s, 0.5, -16 * s)
userAvatar.BackgroundColor3 = C.elementBg
userAvatar.BackgroundTransparency = 0.5
userAvatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. Player.UserId .. "&w=150&h=150"
userAvatar.ZIndex = 2
Instance.new("UICorner", userAvatar).CornerRadius = UDim.new(1, 0)

local avatarStroke = Instance.new("UIStroke", userAvatar)
avatarStroke.Color = C.primary
avatarStroke.Thickness = 1.5
avatarStroke.Transparency = 0.5
table.insert(ThemeUpdateFuncs, function(p, l, d) if avatarStroke.Parent then avatarStroke.Color = p end end)

local welcomeLabel = Instance.new("TextLabel", userInfoFrame)
welcomeLabel.Size = UDim2.new(1, -55 * s, 0, 12 * s)
welcomeLabel.Position = UDim2.new(0, 52 * s, 0.5, -20 * s)
welcomeLabel.BackgroundTransparency = 1
welcomeLabel.Text = "Welcome,"
welcomeLabel.TextColor3 = C.primaryLight
welcomeLabel.Font = Enum.Font.GothamMedium
welcomeLabel.TextSize = 9 * s
welcomeLabel.TextXAlignment = Enum.TextXAlignment.Left
welcomeLabel.ZIndex = 2
table.insert(ThemeUpdateFuncs, function(p, l, d) if welcomeLabel.Parent then welcomeLabel.TextColor3 = l end end)

task.spawn(function()
    while sg.Parent do
        local hour = tonumber(os.date("%H"))
        local newGreeting = ""
        if hour >= 5 and hour < 12 then newGreeting = "Good Morning,"
        elseif hour >= 12 and hour < 17 then newGreeting = "Good Afternoon,"
        elseif hour >= 17 and hour < 21 then newGreeting = "Good Evening,"
        else newGreeting = "Good Night," end
        if welcomeLabel.Text ~= newGreeting then welcomeLabel.Text = newGreeting end
        task.wait(10)
    end
end)

local userName = Instance.new("TextLabel", userInfoFrame)
userName.Size = UDim2.new(1, -55 * s, 0, 15 * s)
userName.Position = UDim2.new(0, 52 * s, 0.5, -6 * s)
userName.BackgroundTransparency = 1
userName.Text = Player.Name
userName.TextColor3 = C.text
userName.Font = Enum.Font.GothamBold
userName.TextSize = 11 * s
userName.TextXAlignment = Enum.TextXAlignment.Left
userName.TextTruncate = Enum.TextTruncate.AtEnd
userName.ZIndex = 2

local userRole = Instance.new("TextLabel", userInfoFrame)
userRole.Size = UDim2.new(1, -55 * s, 0, 15 * s)
userRole.Position = UDim2.new(0, 52 * s, 0.5, 6 * s)
userRole.BackgroundTransparency = 1
userRole.Text = "Premium"
userRole.TextColor3 = C.textMuted
userRole.Font = Enum.Font.GothamMedium
userRole.TextSize = 10 * s
userRole.TextXAlignment = Enum.TextXAlignment.Left
userRole.ZIndex = 2

local pingFpsLbl = Instance.new("TextLabel", sidebar)
pingFpsLbl.Size = UDim2.new(1, 0, 0, 20 * s)
pingFpsLbl.Position = UDim2.new(0, 0, 1, -85 * s)
pingFpsLbl.BackgroundTransparency = 1
pingFpsLbl.Text = "-- ms | -- fps"
pingFpsLbl.TextColor3 = C.textMuted
pingFpsLbl.Font = Enum.Font.GothamMedium
pingFpsLbl.TextSize = 10 * s
pingFpsLbl.TextXAlignment = Enum.TextXAlignment.Center
pingFpsLbl.ZIndex = 2

task.spawn(function()
    local frames = 0
    local t0 = tick()
    while pingFpsLbl and pingFpsLbl.Parent do
        frames = frames + 1
        local now = tick()
        if now - t0 >= 0.5 then
            local fps = math.floor(frames / (now - t0) + 0.5)
            local ok, ms = pcall(function() return Player:GetNetworkPing() * 1000 end)
            pingFpsLbl.Text = (ok and math.floor(ms + 0.5) or "--") .. " ms | " .. fps .. " fps"
            frames = 0
            t0 = now
        end
        task.wait()
    end
end)

task.spawn(function()
    local r = 0
    while sg.Parent do
        r = (r + 1.5) % 360
        mainGradient.Rotation = r
        toggleGradient.Rotation = -r
        if titleGrad then titleGrad.Rotation = r end
        task.wait(0.02)
    end
end)

local tabContainer = Instance.new("Frame", sidebar)
tabContainer.Size = UDim2.new(1, 0, 1, -150 * s) 
tabContainer.Position = UDim2.new(0, 0, 0, 70 * s) 
tabContainer.BackgroundTransparency = 1
tabContainer.ZIndex = 2

local contentArea = Instance.new("Frame", main)
contentArea.Size = UDim2.new(1, -160 * s, 1, 0)
contentArea.Position = UDim2.new(0, 160 * s, 0, 0)
contentArea.BackgroundTransparency = 1
contentArea.ClipsDescendants = true
contentArea.ZIndex = 2

local pages = {}
local tabButtons = {}
local activeTab = nil

local function switchTab(tabName)
    if activeTab == tabName then return end
    activeTab = tabName
    for name, page in pairs(pages) do 
        if name == tabName then
            page.Visible = true
            page.Position = UDim2.new(0, 40 * s, 0, 10 * s) 
            TweenService:Create(page, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(0, 10 * s, 0, 10 * s)}):Play()
        else
            page.Visible = false
        end
    end
    for name, btn in pairs(tabButtons) do
        if name == tabName then
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.2, TextColor3 = C.text}):Play()
        else
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.4, TextColor3 = C.textMuted}):Play()
        end
    end
    playSound("rbxassetid://6895079813", 0.2)
end

local function createTab(name)
    local btn = Instance.new("TextButton", tabContainer)
    btn.Size = UDim2.new(1, -20 * s, 0, 40 * s)
    btn.Position = UDim2.new(0, 10 * s, 0, #tabContainer:GetChildren() * (50 * s))
    btn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    btn.BackgroundTransparency = 0.4
    btn.Text = "   " .. name
    btn.TextColor3 = C.textMuted
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14 * s
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.ZIndex = 2
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6 * s)
    Instance.new("UIStroke", btn).Color = C.primary
    Instance.new("UIStroke", btn).Transparency = 0.5
    attachRipple(btn)
    
    local page = Instance.new("ScrollingFrame", contentArea)
    page.Size = UDim2.new(1, -20 * s, 1, -20 * s)
    page.Position = UDim2.new(0, 10 * s, 0, 10 * s)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 4 * s
    page.ScrollBarImageColor3 = C.primary
    page.Visible = false
    page.ZIndex = 2
    
    local layout = Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 8 * s)
    
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + (20 * s))
    end)
    
    btn.MouseButton1Click:Connect(function() switchTab(name) end)
    tabButtons[name] = btn
    pages[name] = page
    return page
end

-- ============================================================
-- GÜNCELLENMİŞ UI ELEMANLARI
-- ============================================================

local function createToggle(page, labelText, enabledKey, callback)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, -10 * s, 0, 50 * s)
    row.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    row.BackgroundTransparency = 0.2
    row.ZIndex = 2
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6 * s)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = C.primary
    stroke.Transparency = 0.4
    stroke.Thickness = 1.5
    
    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.Position = UDim2.new(0, 15 * s, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = C.text
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 14 * s
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 2
    
    local rightOffset = -15 * s
    local defaultOn = Enabled[enabledKey]
    
    local toggleBg = Instance.new("Frame", row)
    toggleBg.Size = UDim2.new(0, 44 * s, 0, 24 * s)
    toggleBg.Position = UDim2.new(1, rightOffset - (44 * s), 0.5, -12 * s)
    toggleBg.BackgroundColor3 = defaultOn and C.primary or Color3.fromRGB(40, 0, 80)
    toggleBg.ZIndex = 2
    Instance.new("UICorner", toggleBg).CornerRadius = UDim.new(1, 0)
    
    local toggleCircle = Instance.new("Frame", toggleBg)
    toggleCircle.Size = UDim2.new(0, 18 * s, 0, 18 * s)
    toggleCircle.Position = defaultOn and UDim2.new(1, -21 * s, 0.5, -9 * s) or UDim2.new(0, 3 * s, 0.5, -9 * s)
    toggleCircle.BackgroundColor3 = Color3.new(1, 1, 1)
    toggleCircle.ZIndex = 2
    Instance.new("UICorner", toggleCircle).CornerRadius = UDim.new(1, 0)
    
    local clickBtn = Instance.new("TextButton", row)
    clickBtn.Size = UDim2.new(1, 0, 1, 0)
    clickBtn.BackgroundTransparency = 1
    clickBtn.Text = ""
    clickBtn.ZIndex = 3
    attachRipple(clickBtn, row)
    
    local isOn = defaultOn
    table.insert(ThemeUpdateFuncs, function(p, l, d)
        if toggleBg.Parent and isOn then toggleBg.BackgroundColor3 = p end
    end)
    
    local function setVisual(state, skipCallback)
        isOn = state
        TweenService:Create(toggleBg, TweenInfo.new(0.2), {BackgroundColor3 = isOn and C.primary or Color3.fromRGB(40, 0, 80)}):Play()
        TweenService:Create(toggleCircle, TweenInfo.new(0.2, Enum.EasingStyle.Back), {Position = isOn and UDim2.new(1, -21 * s, 0.5, -9 * s) or UDim2.new(0, 3 * s, 0.5, -9 * s)}):Play()
        if not skipCallback then callback(isOn) end
    end
    VisualSetters[enabledKey] = setVisual
    
    clickBtn.MouseButton1Click:Connect(function()
        isOn = not isOn
        triggerFeature(enabledKey, isOn, callback)
        playSound("rbxassetid://6895079813", 0.4)
    end)
    return setVisual
end

local function createSlider(page, labelText, minVal, maxVal, valueKey, isFloat, callback)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, -10 * s, 0, 65 * s)
    row.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    row.BackgroundTransparency = 0.2
    row.ZIndex = 2
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6 * s)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = C.primary
    stroke.Transparency = 0.4
    stroke.Thickness = 1.5
    
    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0.6, 0, 0, 20 * s)
    label.Position = UDim2.new(0, 15 * s, 0, 10 * s)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = C.text
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 14 * s
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 2
    
    local defaultVal = Values[valueKey]
    
    local valueBox = Instance.new("TextBox", row)
    valueBox.Size = UDim2.new(0, 50 * s, 0, 24 * s)
    valueBox.Position = UDim2.new(1, -65 * s, 0, 8 * s)
    valueBox.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    valueBox.BackgroundTransparency = 0.3
    valueBox.Text = tostring(defaultVal)
    valueBox.TextColor3 = C.primary
    valueBox.Font = Enum.Font.GothamBold
    valueBox.TextSize = 13 * s
    valueBox.ClearTextOnFocus = false
    valueBox.ZIndex = 3
    Instance.new("UICorner", valueBox).CornerRadius = UDim.new(0, 4 * s)
    local stroke2 = Instance.new("UIStroke", valueBox)
    stroke2.Color = C.primary
    stroke2.Transparency = 0.5
    
    local sliderBg = Instance.new("Frame", row)
    sliderBg.Size = UDim2.new(1, -30 * s, 0, 6 * s)
    sliderBg.Position = UDim2.new(0, 15 * s, 0, 45 * s)
    sliderBg.BackgroundColor3 = Color3.fromRGB(40, 0, 80)
    sliderBg.ZIndex = 2
    Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(1, 0)
    
    local pct = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
    
    local sliderFill = Instance.new("Frame", sliderBg)
    sliderFill.Size = UDim2.new(pct, 0, 1, 0)
    sliderFill.BackgroundColor3 = C.primary
    sliderFill.ZIndex = 2
    Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)
    
    local thumb = Instance.new("Frame", sliderBg)
    thumb.Size = UDim2.new(0, 14 * s, 0, 14 * s)
    thumb.Position = UDim2.new(pct, -7 * s, 0.5, -7 * s)
    thumb.BackgroundColor3 = Color3.new(1, 1, 1)
    thumb.ZIndex = 3
    Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)
    
    local dragBtn = Instance.new("TextButton", sliderBg)
    dragBtn.Size = UDim2.new(1, 0, 3, 0)
    dragBtn.Position = UDim2.new(0, 0, -1, 0)
    dragBtn.BackgroundTransparency = 1
    dragBtn.Text = ""
    dragBtn.ZIndex = 4
    
    table.insert(ThemeUpdateFuncs, function(p, l, d)
        if valueBox.Parent then valueBox.TextColor3 = p end
        if sliderFill.Parent then sliderFill.BackgroundColor3 = p end
    end)
    
    local dragging = false
    local function update(rel, skipCall)
        rel = math.clamp(rel, 0, 1)
        sliderFill.Size = UDim2.new(rel, 0, 1, 0)
        thumb.Position = UDim2.new(rel, -7 * s, 0.5, -7 * s)
        local val = minVal + (maxVal - minVal) * rel
        if not isFloat then val = math.floor(val) else val = math.floor(val * 100) / 100 end
        valueBox.Text = tostring(val)
        Values[valueKey] = val
        if not skipCall then callback(val) end
        SaveConfig()
    end
    
    dragBtn.MouseButton1Down:Connect(function() dragging = true end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            update((i.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X)
        end
    end)
    
    valueBox.FocusLost:Connect(function()
        local n = tonumber(valueBox.Text)
        if n then
            n = math.clamp(n, minVal, maxVal)
            if not isFloat then n = math.floor(n) else n = math.floor(n * 100) / 100 end
            valueBox.Text = tostring(n)
            local r = (n - minVal) / (maxVal - minVal)
            sliderFill.Size = UDim2.new(r, 0, 1, 0)
            thumb.Position = UDim2.new(r, -7 * s, 0.5, -7 * s)
            Values[valueKey] = n
            callback(n)
            SaveConfig()
        else
            valueBox.Text = tostring(Values[valueKey])
        end
    end)
    
    local function setVisualVal(v)
        local rel = math.clamp((v - minVal) / (maxVal - minVal), 0, 1)
        sliderFill.Size = UDim2.new(rel, 0, 1, 0)
        thumb.Position = UDim2.new(rel, -7 * s, 0.5, -7 * s)
        valueBox.Text = tostring(v)
    end
    SliderSetters[valueKey] = setVisualVal
end

local function createButton(page, text, bgCol, callback)
    local btn = Instance.new("TextButton", page)
    btn.Size = UDim2.new(1, -10 * s, 0, 44 * s)
    btn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    btn.BackgroundTransparency = 0.2
    btn.Text = text
    btn.TextColor3 = C.text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14 * s
    btn.ZIndex = 2
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6 * s)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = C.primary
    stroke.Transparency = 0.4
    stroke.Thickness = 1.5
    attachRipple(btn)
    
    btn.MouseButton1Click:Connect(function()
        playSound("rbxassetid://6895079813", 0.4)
        callback(btn)
    end)
    return btn
end

local function createKeybindRow(page, labelText, keybindKey)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, -10 * s, 0, 50 * s)
    row.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    row.BackgroundTransparency = 0.2
    row.ZIndex = 2
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6 * s)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = C.primary
    stroke.Transparency = 0.4
    stroke.Thickness = 1.5
    
    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.Position = UDim2.new(0, 15 * s, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = C.text
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 14 * s
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 2
    
    local keyBtn = Instance.new("TextButton", row)
    keyBtn.Size = UDim2.new(0, 70 * s, 0, 30 * s)
    keyBtn.Position = UDim2.new(1, -85 * s, 0.5, -15 * s)
    keyBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    keyBtn.BackgroundTransparency = 0.3
    keyBtn.Text = KEYBINDS[keybindKey] and KEYBINDS[keybindKey].Name or "..."
    keyBtn.TextColor3 = C.primary
    keyBtn.Font = Enum.Font.GothamBold
    keyBtn.TextSize = 12 * s
    keyBtn.ZIndex = 3
    Instance.new("UICorner", keyBtn).CornerRadius = UDim.new(0, 6 * s)
    local stroke2 = Instance.new("UIStroke", keyBtn)
    stroke2.Color = C.primary
    stroke2.Transparency = 0.5
    KeyButtons[keybindKey] = keyBtn
    
    keyBtn.MouseButton1Click:Connect(function()
        waitingForKeybind = keybindKey
        keyBtn.Text = "..."
        playSound("rbxassetid://6895079813", 0.4)
    end)
    return label
end

-- ============================================
-- JUMP MODE SEÇİCİ
-- ============================================
local function createJumpModeButtons(page)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, -10 * s, 0, 50 * s)
    row.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    row.BackgroundTransparency = 0.2
    row.ZIndex = 2
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6 * s)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = C.primary
    stroke.Transparency = 0.4
    
    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.Position = UDim2.new(0, 15 * s, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = "Jump Mode"
    label.TextColor3 = C.text
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 14 * s
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 2
    
    local manualBtn = Instance.new("TextButton", row)
    manualBtn.Size = UDim2.new(0, 60 * s, 0, 28 * s)
    manualBtn.Position = UDim2.new(1, -130 * s, 0.5, -14 * s)
    manualBtn.BackgroundColor3 = (infJumpMode == "manual") and C.primary or Color3.fromRGB(40, 0, 80)
    manualBtn.BorderSizePixel = 0
    manualBtn.Text = "Manual"
    manualBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    manualBtn.Font = Enum.Font.GothamBold
    manualBtn.TextSize = 10 * s
    manualBtn.AutoButtonColor = false
    manualBtn.ZIndex = 12
    Instance.new("UICorner", manualBtn).CornerRadius = UDim.new(0, 5)
    attachRipple(manualBtn)
    
    local holdBtn = Instance.new("TextButton", row)
    holdBtn.Size = UDim2.new(0, 56 * s, 0, 28 * s)
    holdBtn.Position = UDim2.new(1, -65 * s, 0.5, -14 * s)
    holdBtn.BackgroundColor3 = (infJumpMode == "hold") and C.primary or Color3.fromRGB(40, 0, 80)
    holdBtn.BorderSizePixel = 0
    holdBtn.Text = "Hold"
    holdBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    holdBtn.Font = Enum.Font.GothamBold
    holdBtn.TextSize = 10 * s
    holdBtn.AutoButtonColor = false
    holdBtn.ZIndex = 12
    Instance.new("UICorner", holdBtn).CornerRadius = UDim.new(0, 5)
    attachRipple(holdBtn)
    
    manualBtn.MouseButton1Click:Connect(function()
        infJumpMode = "manual"
        manualBtn.BackgroundColor3 = C.primary
        holdBtn.BackgroundColor3 = Color3.fromRGB(40, 0, 80)
        stopHoldInfJump()
        SaveConfig()
    end)
    
    holdBtn.MouseButton1Click:Connect(function()
        infJumpMode = "hold"
        holdBtn.BackgroundColor3 = C.primary
        manualBtn.BackgroundColor3 = Color3.fromRGB(40, 0, 80)
        if Enabled.InfJump then startHoldInfJump() end
        SaveConfig()
    end)
end

-- ============================================
-- AIMBOT MODE SEÇİCİ
-- ============================================
local function createAimbotModeSelector(page)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, -10 * s, 0, 50 * s)
    row.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    row.BackgroundTransparency = 0.2
    row.ZIndex = 2
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6 * s)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = C.primary
    stroke.Transparency = 0.4
    
    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.Position = UDim2.new(0, 15 * s, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = "Aimbot Mode"
    label.TextColor3 = C.text
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 14 * s
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 2
    
    local v1Btn = Instance.new("TextButton", row)
    v1Btn.Size = UDim2.new(0, 60 * s, 0, 28 * s)
    v1Btn.Position = UDim2.new(1, -130 * s, 0.5, -14 * s)
    v1Btn.BackgroundColor3 = (aimbotMode == "V1") and C.primary or Color3.fromRGB(40, 0, 80)
    v1Btn.BorderSizePixel = 0
    v1Btn.Text = "V1"
    v1Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    v1Btn.Font = Enum.Font.GothamBold
    v1Btn.TextSize = 12 * s
    v1Btn.AutoButtonColor = false
    v1Btn.ZIndex = 12
    Instance.new("UICorner", v1Btn).CornerRadius = UDim.new(0, 5)
    attachRipple(v1Btn)
    
    local v2Btn = Instance.new("TextButton", row)
    v2Btn.Size = UDim2.new(0, 60 * s, 0, 28 * s)
    v2Btn.Position = UDim2.new(1, -65 * s, 0.5, -14 * s)
    v2Btn.BackgroundColor3 = (aimbotMode == "V2") and C.primary or Color3.fromRGB(40, 0, 80)
    v2Btn.BorderSizePixel = 0
    v2Btn.Text = "V2"
    v2Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    v2Btn.Font = Enum.Font.GothamBold
    v2Btn.TextSize = 12 * s
    v2Btn.AutoButtonColor = false
    v2Btn.ZIndex = 12
    Instance.new("UICorner", v2Btn).CornerRadius = UDim.new(0, 5)
    attachRipple(v2Btn)
    
    v1Btn.MouseButton1Click:Connect(function()
        setAimbotMode("V1")
        v1Btn.BackgroundColor3 = C.primary
        v2Btn.BackgroundColor3 = Color3.fromRGB(40, 0, 80)
        SaveConfig()
    end)
    
    v2Btn.MouseButton1Click:Connect(function()
        setAimbotMode("V2")
        v2Btn.BackgroundColor3 = C.primary
        v1Btn.BackgroundColor3 = Color3.fromRGB(40, 0, 80)
        SaveConfig()
    end)
end

-- ============================================
-- PLAY MODE SEÇİCİ
-- ============================================
local function createPlayModeSelector(page)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, -10 * s, 0, 50 * s)
    row.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    row.BackgroundTransparency = 0.2
    row.ZIndex = 2
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6 * s)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = C.primary
    stroke.Transparency = 0.4
    
    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.Position = UDim2.new(0, 15 * s, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = "AUTO"
    label.TextColor3 = C.text
    label.Font = Enum.Font.GothamBlack
    label.TextSize = 14 * s
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 2
    
    local normalBtn = Instance.new("TextButton", row)
    normalBtn.Size = UDim2.new(0, 60 * s, 0, 28 * s)
    normalBtn.Position = UDim2.new(1, -130 * s, 0.5, -14 * s)
    normalBtn.BackgroundColor3 = (playMode == "Normal") and C.primary or Color3.fromRGB(40, 0, 80)
    normalBtn.BorderSizePixel = 0
    normalBtn.Text = "Normal"
    normalBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    normalBtn.Font = Enum.Font.GothamBold
    normalBtn.TextSize = 10 * s
    normalBtn.AutoButtonColor = false
    normalBtn.ZIndex = 12
    Instance.new("UICorner", normalBtn).CornerRadius = UDim.new(0, 5)
    attachRipple(normalBtn)
    
    local autoPlayBtn = Instance.new("TextButton", row)
    autoPlayBtn.Size = UDim2.new(0, 60 * s, 0, 28 * s)
    autoPlayBtn.Position = UDim2.new(1, -65 * s, 0.5, -14 * s)
    autoPlayBtn.BackgroundColor3 = (playMode == "AutoPlay") and C.primary or Color3.fromRGB(40, 0, 80)
    autoPlayBtn.BorderSizePixel = 0
    autoPlayBtn.Text = "Auto Play"
    autoPlayBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    autoPlayBtn.Font = Enum.Font.GothamBold
    autoPlayBtn.TextSize = 10 * s
    autoPlayBtn.AutoButtonColor = false
    autoPlayBtn.ZIndex = 12
    Instance.new("UICorner", autoPlayBtn).CornerRadius = UDim.new(0, 5)
    attachRipple(autoPlayBtn)
    
    normalBtn.MouseButton1Click:Connect(function()
        playMode = "Normal"
        normalBtn.BackgroundColor3 = C.primary
        autoPlayBtn.BackgroundColor3 = Color3.fromRGB(40, 0, 80)
        updatePlayModeUI()
        SaveConfig()
    end)
    
    autoPlayBtn.MouseButton1Click:Connect(function()
        playMode = "AutoPlay"
        autoPlayBtn.BackgroundColor3 = C.primary
        normalBtn.BackgroundColor3 = Color3.fromRGB(40, 0, 80)
        updatePlayModeUI()
        SaveConfig()
    end)
end

-- ============================================
-- SETUP TABS & MENUS
-- ============================================
local pageMovement  = createTab("Movement")
local pageCombat    = createTab("Combat")
local pageAuto      = createTab("Automation")
local pageVisuals   = createTab("Visuals") 
local pageKeybinds  = createTab("Keybinds")
local pageSettings  = createTab("Settings")

switchTab("Movement")

-- MOVEMENT TAB
createSlider(pageMovement, "Normal Speed", 1, 500, "NormalSpeed", false, function(v) 
    Values.NormalSpeed = v 
    SaveConfig()
    if speedLabel then speedLabel.Text = string.format("%.1f", getActiveMoveSpeed()) end
end)

createSlider(pageMovement, "Carry Speed", 1, 500, "CarrySpeed", false, function(v) 
    Values.CarrySpeed = v 
    SaveConfig()
    if speedLabel then speedLabel.Text = string.format("%.1f", getActiveMoveSpeed()) end
end)

createSlider(pageMovement, "Lagger Speed", 1, 500, "LaggerSpeed", false, function(v) 
    Values.LaggerSpeed = v 
    SaveConfig()
    if speedLabel then speedLabel.Text = string.format("%.1f", getActiveMoveSpeed()) end
end)

createSlider(pageMovement, "Lagger Carry Speed", 1, 500, "LaggerCarrySpeed", false, function(v) 
    Values.LaggerCarrySpeed = v 
    SaveConfig()
    if speedLabel then speedLabel.Text = string.format("%.1f", getActiveMoveSpeed()) end
end)

createToggle(pageMovement, "Auto Switch Speed", "AutoSwitchSpeed", function(state) 
    Enabled.AutoSwitchSpeed = state 
    SaveConfig()
end)

-- COMBAT TAB
createToggle(pageCombat, "Bat Aimbot", "BatAimbot", function(state) toggleAimbot(state) end)
createAimbotModeSelector(pageCombat)

-- AUTOMATION TAB
createToggle(pageAuto, "Safe Mode", "SafeMode", function(state) 
    Enabled.SafeMode = state 
    SaveConfig()
end)

createToggle(pageAuto, "Auto TP Down", "AutoTP", function(state) 
    if state then startAutoTP() else stopAutoTP() end 
    SaveConfig()
end)

createSlider(pageAuto, "TP Down Height", 0, 50, "AutoTPHeight", false, function(v) Values.AutoTPHeight = v SaveConfig() end)

createToggle(pageAuto, "Infinite Jump", "InfJump", function(state) 
    Enabled.InfJump = state
    if state and infJumpMode == "hold" then startHoldInfJump() elseif not state then stopHoldInfJump() end 
    SaveConfig()
end)

createJumpModeButtons(pageAuto)

createToggle(pageAuto, "Anti Ragdoll", "AntiRagdoll", function(state) toggleAntiRagdoll(state) end)

createToggle(pageAuto, "Unwalk Animations", "Unwalk", function(state) 
    if state then startUnwalk() else stopUnwalk() end 
    SaveConfig()
end)

createPlayModeSelector(pageAuto)


-- ============================================
-- VISUALS TAB (ESP ve AÇILIR ANİMASYON MENÜSÜ)
-- ============================================
createToggle(pageVisuals, "Player ESP", "ESP", function(state) 
    if state then enableESP() else disableESP() end
end)

-- ============================================================
-- ANİMASYON PAKETLERİ (Yeni Sistem - message_12)
-- ============================================================
local ANIM_PACKS = {
    ["Adidas Sports"] = {
        WalkAnim=18537392113, RunAnim=18537384940, JumpAnim=18537380791,
        FallAnim=18537367238, SwimIdle=18537387180, Swim=18537389531,
        Animation1=18537376492, Animation2=18537371272, ClimbAnim=18537363391,
    },
    ["Adidas Community"] = {
        WalkAnim=122150855457006, RunAnim=82598234841035, JumpAnim=75290611992385,
        FallAnim=98600215928904, SwimIdle=109346520324160, Swim=133308483266208,
        Animation1=122257458498464, Animation2=102357151005774, ClimbAnim=88763136693023,
    },
    ["Adidas Aura"] = {
        WalkAnim=83842218823011, RunAnim=118320322718866, JumpAnim=109996626521204,
        FallAnim=95603166884636, SwimIdle=94922130551805, Swim=134530128383903,
        Animation1=110211186840347, Animation2=114191137265065, ClimbAnim=97824616490448,
    },
    ["Wicked Popular"] = {
        WalkAnim=92072849924640, RunAnim=72301599441680, JumpAnim=104325245285198,
        FallAnim=121152442762481, Animation1=118832222982049, ClimbAnim=131326830509784,
        SwimIdle=113199415118199, Swim=99384245425157, Animation2=76049494037641,
    },
    Elder = {
        WalkAnim=10921111375, RunAnim=10921104374, JumpAnim=10921107367,
        FallAnim=10921105765, SwimIdle=10921110146, Swim=10921108971,
        ClimbAnim=10921100400, Animation1=10921101664, Animation2=10921102574,
    },
    Zombie = {
        WalkAnim=10921355261, RunAnim=616163682, JumpAnim=10921351278,
        FallAnim=10921350320, SwimIdle=10921353442, Swim=10921352344,
        Animation1=10921344533, Animation2=10921345304, ClimbAnim=10921343576,
    },
    Mage = {
        WalkAnim=10921152678, RunAnim=10921148209, JumpAnim=10921149743,
        FallAnim=10921148939, SwimIdle=10921151661, Swim=10921150788,
        ClimbAnim=10921143404, Animation1=10921144709, Animation2=10921145797,
    },
    ["Catwalk Glam"] = {
        WalkAnim=109168724482748, RunAnim=81024476153754, JumpAnim=116936326516985,
        FallAnim=92294537340807, SwimIdle=98854111361360, Swim=134591743181628,
        ClimbAnim=119377220967554, Animation1=133806214992291, Animation2=94970088341563,
    },
    Astronaut = {
        WalkAnim=10921046031, RunAnim=10921039308, JumpAnim=10921042494,
        FallAnim=10921040576, SwimIdle=10921045006, Swim=10921044000,
        ClimbAnim=10921032124, Animation1=10921034824, Animation2=10921036806,
    },
    ['Wicked "Dancing Through Life"'] = {
        WalkAnim=73718308412641, RunAnim=135515454877967, JumpAnim=78508480717326,
        FallAnim=78147885297412, SwimIdle=129183123083281, Swim=110657013921774,
        ClimbAnim=129447497744818, Animation1=92849173543269, Animation2=132238900951109,
    },
    Werewolf = {
        WalkAnim=10921342074, RunAnim=10921336997, JumpAnim=nil,
        FallAnim=10921337907, SwimIdle=10921341319, Swim=10921340419,
        ClimbAnim=10921329322, Animation1=10921330408, Animation2=10921333667,
    },
    Superhero = {
        WalkAnim=10921298616, RunAnim=10921291831, JumpAnim=10921294559,
        FallAnim=10921293373, SwimIdle=10921297391, Swim=10921295495,
        ClimbAnim=10921286911, Animation1=10921288909, Animation2=10921290167,
    },
    Toy = {
        WalkAnim=10921312010, RunAnim=10921306285, JumpAnim=10921308158,
        FallAnim=10921307241, SwimIdle=10921310341, Swim=10921309319,
        ClimbAnim=10921300839, Animation1=10921301576, Animation2=nil,
    },
    ["No Boundaries"] = {
        WalkAnim=18747074203, RunAnim=18747070484, JumpAnim=18747069148,
        FallAnim=18747062535, SwimIdle=18747071682, Swim=18747073181,
        ClimbAnim=18747060903, Animation1=18747067405, Animation2=18747063918,
    },
    NFL = {
        WalkAnim=110358958299415, RunAnim=117333533048078, JumpAnim=119846112151352,
        FallAnim=129773241321032, SwimIdle=79090109939093, Swim=132697394189921,
        ClimbAnim=134630013742019, Animation1=92080889861410, Animation2=74451233229259,
    },
    ["Amazon Unboxed"] = {
        WalkAnim=90478085024465, RunAnim=134824450619865, JumpAnim=121454505477205,
        FallAnim=94788218468396, SwimIdle=129126268464847, Swim=105962919001086,
        ClimbAnim=121145883950231, Animation1=98281136301627, Animation2=nil,
    },
    Vampire = {
        WalkAnim=10921326949, RunAnim=10921320299, JumpAnim=10921322186,
        FallAnim=10921321317, SwimIdle=10921325443, Swim=10921324408,
        ClimbAnim=10921314188, Animation1=10921315373, Animation2=nil,
    },
    Ninja = {
        RunAnim=656118852, WalkAnim=656121766, JumpAnim=656117878, FallAnim=656115606,
        Swim=656119721, SwimIdle=656121397, ClimbAnim=656114359,
        Animation1=656117400, Animation2=656118341,
    },
    Robot = {
        RunAnim=616091570, WalkAnim=616095330, JumpAnim=616090535, FallAnim=616087089,
        Swim=616092998, SwimIdle=616094091, ClimbAnim=616086039,
        Animation1=616088211, Animation2=616089559,
    },
    Levitation = {
        RunAnim=616010382, WalkAnim=616013216, JumpAnim=616008936, FallAnim=616005863,
        Swim=616011509, SwimIdle=616012453, ClimbAnim=616003713,
        Animation1=616006778, Animation2=616008087,
    },
    Stylish = {
        RunAnim=616140816, WalkAnim=616146177, JumpAnim=616139451, FallAnim=616134815,
        Swim=616143378, SwimIdle=616144772, ClimbAnim=616133594,
        Animation1=616136790, Animation2=616138447,
    },
    Bubbly = {
        RunAnim=910025107, WalkAnim=910034870, JumpAnim=910016857, FallAnim=910001910,
        Swim=910028158, SwimIdle=910030921, ClimbAnim=909997997,
        Animation1=910004836, Animation2=910009958,
    },
    Cartoon = {
        RunAnim=742638842, WalkAnim=742640026, JumpAnim=742637942, FallAnim=742637151,
        Swim=742639220, SwimIdle=742639812, ClimbAnim=742636889,
        Animation1=742637544, Animation2=742638445,
    },
}

-- Animasyon yardımcıları
local _animApplying = false
local _lastAnimPack = ""

local function _waitForAnimate(char)
    for _ = 1, 40 do
        local a = char:FindFirstChild("Animate")
        if a and a:FindFirstChild("idle") and a:FindFirstChild("run") and a:FindFirstChild("walk") then return a end
        task.wait(0.1)
    end
    return nil
end

local function _setAnimObj(obj, id)
    if obj and id then obj.AnimationId = "rbxassetid://" .. tostring(id) end
end

local function _stopTracks(hum)
    if not hum then return end
    for _, t in ipairs(hum:GetPlayingAnimationTracks()) do pcall(function() t:Stop(0) end) end
end

local function _ensureAnim(folder, name)
    if not folder then return nil end
    local a = folder:FindFirstChild(name)
    if not a then a = Instance.new("Animation"); a.Name = name; a.Parent = folder end
    return a
end

local function _pickVal(pack, ...)
    for i = 1, select("#", ...) do
        local v = pack[select(i, ...)]
        if v ~= nil then return v end
    end
    return nil
end

local function changeAnimation(packName)
    if _animApplying then return end
    _animApplying = true

    local pack = ANIM_PACKS[packName]
    if not pack then _animApplying = false; return end

    local char = Player.Character or Player.CharacterAdded:Wait()
    local animate = _waitForAnimate(char)
    if not animate then _animApplying = false; return end

    local hum = char:FindFirstChildOfClass("Humanoid")
    _stopTracks(hum)

    local runObj      = _ensureAnim(animate:FindFirstChild("run"),      "RunAnim")
    local walkObj     = _ensureAnim(animate:FindFirstChild("walk"),     "WalkAnim")
    local jumpObj     = _ensureAnim(animate:FindFirstChild("jump"),     "JumpAnim")
    local fallObj     = _ensureAnim(animate:FindFirstChild("fall"),     "FallAnim")
    local climbObj    = _ensureAnim(animate:FindFirstChild("climb"),    "ClimbAnim")
    local swimObj     = _ensureAnim(animate:FindFirstChild("swim"),     "Swim")
    local swimIdleObj = _ensureAnim(animate:FindFirstChild("swimidle"), "SwimIdle")
    local idleFolder  = animate:FindFirstChild("idle")

    _setAnimObj(walkObj,     _pickVal(pack, "WalkAnim", "Walk"))
    _setAnimObj(runObj,      _pickVal(pack, "RunAnim",  "Run"))
    _setAnimObj(jumpObj,     _pickVal(pack, "JumpAnim", "Jump"))
    _setAnimObj(fallObj,     _pickVal(pack, "FallAnim", "Fall"))
    _setAnimObj(climbObj,    _pickVal(pack, "ClimbAnim","Climb"))
    _setAnimObj(swimObj,     _pickVal(pack, "Swim"))
    _setAnimObj(swimIdleObj, _pickVal(pack, "SwimIdle") or _pickVal(pack, "Swim"))

    if idleFolder then
        local a1 = _pickVal(pack, "Animation1")
        local a2 = _pickVal(pack, "Animation2")
        if a1 or a2 then
            local id1 = a1 or a2; local id2 = a2 or a1 or id1
            _setAnimObj(_ensureAnim(idleFolder, "Animation1"), id1)
            _setAnimObj(_ensureAnim(idleFolder, "Animation2"), id2)
        end
    end

    animate.Disabled = true
    task.wait(0.06)
    animate.Disabled = false
    if hum then
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.Landed)
            task.wait(0.03)
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end)
    end

    _lastAnimPack = packName
    pcall(function() Player:SetAttribute("AnimPack_Last", packName) end)
    _animApplying = false
end

-- Respawn'da son paketi yeniden uygula
Player.CharacterAdded:Connect(function()
    task.wait(0.6)
    local saved = Player:GetAttribute("AnimPack_Last")
    if type(saved) == "string" and saved ~= "" and ANIM_PACKS[saved] then
        changeAnimation(saved)
    end
end)

-- Accordion (Açılır Menü Kanalı) Oluşturucu
local function createAccordion(page, labelText)
    local row = Instance.new("TextButton", page)
    row.Size = UDim2.new(1, -10 * s, 0, 50 * s)
    row.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    row.BackgroundTransparency = 0.2
    row.ZIndex = 2
    row.Text = ""
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6 * s)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = C.primary
    stroke.Transparency = 0.4
    stroke.Thickness = 1.5
    
    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0.8, 0, 1, 0)
    label.Position = UDim2.new(0, 15 * s, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = C.text
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 14 * s
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 2
    
    local icon = Instance.new("TextLabel", row)
    icon.Size = UDim2.new(0, 30 * s, 0, 30 * s)
    icon.Position = UDim2.new(1, -40 * s, 0.5, -15 * s)
    icon.BackgroundTransparency = 1
    icon.Text = "▶"
    icon.TextColor3 = C.primary
    icon.Font = Enum.Font.GothamBold
    icon.TextSize = 14 * s
    icon.ZIndex = 2
    
    attachRipple(row)
    return row, icon
end

local animHeader, animIcon = createAccordion(pageVisuals, "Avatar Animations")
local animButtons = {}
local isAnimOpen = false

local function createSubButton(page, text, packName)
    local container = Instance.new("Frame", page)
    container.Size = UDim2.new(1, -10 * s, 0, 38 * s)
    container.BackgroundTransparency = 1
    container.Visible = false
    table.insert(animButtons, container)

    local btn = Instance.new("TextButton", container)
    btn.Size = UDim2.new(1, -20 * s, 1, 0)
    btn.Position = UDim2.new(0, 20 * s, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    btn.BackgroundTransparency = 0.3
    btn.Text = text
    btn.TextColor3 = C.textMuted
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 12 * s
    btn.ZIndex = 2
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6 * s)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = C.primary
    stroke.Transparency = 0.6
    stroke.Thickness = 1
    attachRipple(btn)
    
    btn.MouseButton1Click:Connect(function()
        playSound("rbxassetid://6895079813", 0.4)
        changeAnimation(packName)
    end)
end

animHeader.MouseButton1Click:Connect(function()
    playSound("rbxassetid://6895079813", 0.4)
    isAnimOpen = not isAnimOpen
    animIcon.Text = isAnimOpen and "▼" or "▶"
    for _, c in ipairs(animButtons) do
        c.Visible = isAnimOpen
    end
end)

-- Adidas (en üste)
createSubButton(pageVisuals, "Adidas Sports", "Adidas Sports")
createSubButton(pageVisuals, "Adidas Community", "Adidas Community")
createSubButton(pageVisuals, "Adidas Aura", "Adidas Aura")
-- Wicked
createSubButton(pageVisuals, "Wicked Popular", "Wicked Popular")
createSubButton(pageVisuals, 'Wicked "Dancing Through Life"', 'Wicked "Dancing Through Life"')
-- Diğer markalar
createSubButton(pageVisuals, "NFL", "NFL")
createSubButton(pageVisuals, "Amazon Unboxed", "Amazon Unboxed")
createSubButton(pageVisuals, "No Boundaries", "No Boundaries")
createSubButton(pageVisuals, "Catwalk Glam", "Catwalk Glam")
-- Klasikler
createSubButton(pageVisuals, "Vampire", "Vampire")
createSubButton(pageVisuals, "Zombie", "Zombie")
createSubButton(pageVisuals, "Ninja", "Ninja")
createSubButton(pageVisuals, "Mage", "Mage")
createSubButton(pageVisuals, "Robot", "Robot")
createSubButton(pageVisuals, "Superhero", "Superhero")
createSubButton(pageVisuals, "Astronaut", "Astronaut")
createSubButton(pageVisuals, "Levitation", "Levitation")
createSubButton(pageVisuals, "Stylish", "Stylish")
createSubButton(pageVisuals, "Bubbly", "Bubbly")
createSubButton(pageVisuals, "Cartoon", "Cartoon")
createSubButton(pageVisuals, "Toy", "Toy")
createSubButton(pageVisuals, "Elder", "Elder")
createSubButton(pageVisuals, "Werewolf", "Werewolf")

-- ============================================

-- KEYBINDS TAB
local keybindList = {
    {"Carry Toggle", "CARRY_TOGGLE"},
    {"Lagger Toggle", "LAGGER_TOGGLE"},
    {"Auto TP", "AUTO_TP"},
    {"Bat Aimbot", "BATAIMBOT"},
    {"Auto Left", "AUTOLEFT"},
    {"Auto Right", "AUTORIGHT"},
    {"Infinite Jump", "INFJUMP"},
    {"Drop Brainrot", "DROP_BRAINROT"},
    {"TP Floor", "TP_FLOOR"},
    {"Insta Reset", "INSTA_RESET"}
}

for _, item in ipairs(keybindList) do
    local lbl = createKeybindRow(pageKeybinds, item[1], item[2])
    if item[2] == "AUTOLEFT" then UILabels["AutoLeft"] = lbl end
    if item[2] == "AUTORIGHT" then UILabels["AutoRight"] = lbl end
end

-- SETTINGS TAB
createToggle(pageSettings, "Intro Song", "IntroSong", function(state)
    Enabled.IntroSong = state
    SaveConfig()
end)

local themeBtn
createButton(pageSettings, "Theme: Novu Dark Purple", C.elementBg, function(btn)
    themeBtn = btn
    CurrentThemeIndex = CurrentThemeIndex + 1
    if CurrentThemeIndex > #ThemeNames then CurrentThemeIndex = 1 end
    local tName = ThemeNames[CurrentThemeIndex]
    btn.Text = "Theme: " .. tName
    if tName == "Rainbow Mode" then 
        isRainbow = true 
    else 
        isRainbow = false 
        UpdateThemeColors(Themes[tName].P, Themes[tName].L, Themes[tName].D) 
    end
    SaveConfig()
end)

createToggle(pageSettings, "Lock UI", "LockUI", function(state)
    uiLocked = state
    Enabled.LockUI = state
    SaveConfig()
end)

createToggle(pageSettings, "Draggable", "Draggable", function(state)
    draggableEnabled = state
    Enabled.Draggable = state
    SaveConfig()
end)

createButton(pageSettings, "Reset Mobile Buttons", C.primary, function(btn)
    if isMobile then
        for _, child in ipairs(sg:GetChildren()) do
            if child:IsA("TextButton") and child:FindFirstChild("UIStroke") then
                local key = child.Text:gsub("\n", " ")
                if key == "DROP BR" or key == "AUTO LEFT" or key == "BAT AIMBOT" or key == "AUTO RIGHT" or key == "TP DOWN" or key == "CARRY SPD" or key == "LAGGER CARRY" or key == "LAGGER MODE" or key == "AUTO PLAY L" or key == "AUTO PLAY R" then
                    local col, row
                    if key == "DROP BR" then col, row = 0, 0
                    elseif key == "AUTO LEFT" or key == "AUTO PLAY L" then col, row = 1, 0
                    elseif key == "BAT AIMBOT" then col, row = 0, 1
                    elseif key == "AUTO RIGHT" or key == "AUTO PLAY R" then col, row = 1, 1
                    elseif key == "TP DOWN" then col, row = 0, 2
                    elseif key == "CARRY SPD" then col, row = 1, 2
                    elseif key == "LAGGER CARRY" then col, row = 0, 3
                    elseif key == "LAGGER MODE" then col, row = 1, 3
                    end
                    
                    local btnW = 60
                    local btnH = 55
                    local gap = 8
                    local rightMargin = 12
                    local xOffset = -(rightMargin + (1 - col) * (btnW + gap))
                    local totalHeight = (4 * btnH) + (3 * gap)
                    local startYOffset = -(totalHeight / 2) + (btnH / 2)
                    local yOffset = startYOffset + (row * (btnH + gap))
                    
                    TweenService:Create(child, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
                        Position = UDim2.new(1, xOffset, 0.5, yOffset)
                    }):Play()
                end
            end
        end
        playSound("rbxassetid://6895079813", 0.4)
        btn.Text = "✓ RESET DONE"
        task.delay(1.5, function() btn.Text = "Reset Mobile Buttons" end)
    else
        btn.Text = "PC Only Feature"
        task.delay(1, function() btn.Text = "Reset Mobile Buttons" end)
    end
end)

createButton(pageSettings, "Save Configuration", C.primary, function(btn)
    local succ = SaveConfig()
    btn.Text = succ and "SAVED SUCCESSFULLY" or "SAVE FAILED"
    btn.BackgroundColor3 = succ and C.success or Color3.fromRGB(40, 200, 100)
    task.delay(1.5, function() 
        btn.Text = "Save Configuration" 
        btn.BackgroundColor3 = C.primary 
    end)
end)

local infoText = Instance.new("TextLabel", pageSettings)
infoText.Size = UDim2.new(1, -10 * s, 0, 40 * s)
infoText.BackgroundTransparency = 1
infoText.Text = "Press 'U' to toggle menu.\nLock UI disables all drag.\nDraggable enables mobile button drag."
infoText.TextColor3 = C.textMuted
infoText.Font = Enum.Font.Gotham
infoText.TextSize = 12 * s

-- ============================================
-- Script başlangıcında GUI'yi gizle, intro bitince aç
-- ============================================
sg.Enabled = false
main.Visible = false

introFinishedConnection = function()
    sg.Enabled = true
    main.Visible = true
    task.wait(0.5)
    updatePlayModeUI()
    local c = Player.Character or Player.CharacterAdded:Wait()
    task.wait(0.5)
    
    for key, btn in pairs(KeyButtons) do if btn and KEYBINDS[key] then btn.Text = KEYBINDS[key].Name end end
    
    if Player.Character then setupSpeedIndicator(Player.Character) end
    
    Player.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        setupSpeedIndicator(char)
    end)
    
    for key, setter in pairs(VisualSetters) do 
        if Enabled[key] then setter(true, false) else setter(false, true) end
    end
    
    for key, setter in pairs(MobileButtonSetters) do setter(Enabled[key] == true) end
    
    for key, setter in pairs(SliderSetters) do if Values[key] then setter(Values[key]) end end

    if themeBtn then
        local tName = ThemeNames[CurrentThemeIndex]
        if isRainbow then 
            themeBtn.Text = "Theme: Rainbow Mode" 
        else
            themeBtn.Text = "Theme: " .. tName
            UpdateThemeColors(Themes[tName].P, Themes[tName].L, Themes[tName].D)
        end
    end
    
    syncSpeedUI()
end

task.spawn(runNovuIntro)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if UserInputService:GetFocusedTextBox() then return end
    
    if waitingForKeybind and input.KeyCode ~= Enum.KeyCode.Unknown then
        local k = input.KeyCode
        KEYBINDS[waitingForKeybind] = k
        if KeyButtons[waitingForKeybind] then KeyButtons[waitingForKeybind].Text = k.Name end
        waitingForKeybind = nil
        SaveConfig()
        return
    end
    
    if input.KeyCode == Enum.KeyCode.U then
        guiVisible = not guiVisible
        main.Visible = guiVisible
        return
    end
    
    if input.KeyCode == KEYBINDS.CARRY_TOGGLE then
        toggleCarryMode()
    end
    
    if input.KeyCode == KEYBINDS.LAGGER_TOGGLE then
        cycleLaggerModeKeybind()
    end
    
    if input.KeyCode == KEYBINDS.AUTO_TP then
        triggerFeature("AutoTP", not Enabled.AutoTP, function(s) if s then startAutoTP() else stopAutoTP() end end)
    end
    
    if input.KeyCode == KEYBINDS.TP_FLOOR then runTPFloor() end
    
    if input.KeyCode == KEYBINDS.BATAIMBOT then 
        triggerFeature("BatAimbot", not Enabled.BatAimbot, function(s) toggleAimbot(s) end)
    end
    
    if input.KeyCode == KEYBINDS.AUTOLEFT then
        autoLeftEnabled = not autoLeftEnabled
        triggerFeature("AutoWalkEnabled", autoLeftEnabled, function(s) 
            if s then 
                if autoRightEnabled then 
                    autoRightEnabled = false; stopAutoRight()
                    if autoRightSetVisual then autoRightSetVisual(false) end
                    if MobileButtonSetters.AutoRightEnabled then MobileButtonSetters.AutoRightEnabled(false) end
                end
                startAutoLeft() 
            else 
                stopAutoLeft() 
            end
        end)
    end
    
    if input.KeyCode == KEYBINDS.AUTORIGHT then
        autoRightEnabled = not autoRightEnabled
        triggerFeature("AutoRightEnabled", autoRightEnabled, function(s) 
            if s then 
                if autoLeftEnabled then 
                    autoLeftEnabled = false; stopAutoLeft()
                    if autoLeftSetVisual then autoLeftSetVisual(false) end
                    if MobileButtonSetters.AutoWalkEnabled then MobileButtonSetters.AutoWalkEnabled(false) end
                end
                startAutoRight() 
            else 
                stopAutoRight() 
            end
        end)
    end
    
    if input.KeyCode == KEYBINDS.INFJUMP then 
        triggerFeature("InfJump", not Enabled.InfJump, function(s) 
            if s and infJumpMode == "hold" then startHoldInfJump() elseif not s then stopHoldInfJump() end 
        end)
    end
    
    if input.KeyCode == KEYBINDS.ESP then
        triggerFeature("ESP", not Enabled.ESP, function(s) 
            if s then enableESP() else disableESP() end 
        end)
    end
    
    if input.KeyCode == KEYBINDS.ANTIRAGDOLL then
        triggerFeature("AntiRagdoll", not Enabled.AntiRagdoll, function(s) 
            toggleAntiRagdoll(s)
        end)
    end
end)

Player.CharacterAdded:Connect(function(char)
    task.wait(1)
    setupSpeedIndicator(char)
    
    if Enabled.BatAimbot then 
        stopAimbotV1()
        stopAimbotV2()
        task.wait(0.1)
        if aimbotMode == "V1" then startAimbotV1() else startAimbotV2() end
    end
    
    if Enabled.Unwalk then startUnwalk() end
    if Enabled.AutoTP then stopAutoTP() task.wait(0.1) startAutoTP() end
    if Enabled.InfJump and infJumpMode == "hold" then startHoldInfJump() end
    if autoLeftEnabled then stopAutoLeft() task.wait(0.1) startAutoLeft() end
    if autoRightEnabled then stopAutoRight() task.wait(0.1) startAutoRight() end
    
    if Enabled.AntiRagdoll then
        task.wait(0.3)
        startAntiRagdoll()
    end
end)

if Enabled.ESP then task.wait(1) enableESP() end
if Enabled.BatAimbot then
    task.wait(1)
    if aimbotMode == "V1" then startAimbotV1() else startAimbotV2() end
end
if Enabled.AntiRagdoll then task.wait(1) startAntiRagdoll() end
