
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer

local Window = Rayfield:CreateWindow({
    Name = "RBA27 Hub",
    LoadingTitle = "RBA27 Hub",
    LoadingSubtitle = "Made by Scripterreviews",
    ConfigurationSaving = {
        Enabled = false
    },
    KeySystem = false
})

local HomeTab = Window:CreateTab("Home", 4483362458)
local MainTab = Window:CreateTab("Main", 4483362458)
local VisualsTab = Window:CreateTab("Visuals", 4483362458)

local function Notify(message)
    Rayfield:Notify({
        Title = "RBA27 Hub",
        Content = message,
        Duration = 3
    })
end

HomeTab:CreateSection("Welcome")
HomeTab:CreateLabel("Welcome to RBA27 Hub!")
HomeTab:CreateLabel("Subscribe to scripterreviews on youtube.")
HomeTab:CreateSection("Discord")
HomeTab:CreateLabel("Join our Discord for updates, support, and suggestions.")
HomeTab:CreateButton({
    Name = "Join Discord",
    Callback = function()
        if setclipboard then
            setclipboard("https://discord.gg/P5Kw39wUma")
            Notify("Discord invite copied to clipboard!")
        else
            Notify("Discord: discord.gg/P5Kw39wUma")
        end
    end
})

HomeTab:CreateSection("Credits")
HomeTab:CreateLabel("Made by ScripterReviews")
HomeTab:CreateLabel("Suggestions? Join the Discord!")

local function GetCharacter()
    return Player.Character
end

local function GetRoot()
    local character = GetCharacter()
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function GetHumanoid()
    local character = GetCharacter()
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function PressKey(key, duration)
    VirtualInputManager:SendKeyEvent(true, key, false, game)
    task.wait(duration or 0.08)
    VirtualInputManager:SendKeyEvent(false, key, false, game)
end

local AutoGreenEnabled = false
local HoldingE = false
local ShotReleased = false

local function IsF32Green()
    local success, result = pcall(function()
        local meter = Player.PlayerGui.NBA_HUD.Canvas.World.Meter
        local segment = meter:FindFirstChild("F32")

        if not segment then
            return false
        end

        local color = segment.BackgroundColor3

        return color.G > 0.80
            and color.R < 0.70
            and color.B > 0.30
            and segment.BackgroundTransparency < 0.30
    end)

    return success and result
end

local function ReleaseShot()
    if not HoldingE or ShotReleased then
        return
    end

    ShotReleased = true
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
end

MainTab:CreateToggle({
    Name = "Auto Green",
    CurrentValue = false,
    Flag = "AutoGreen",
    Callback = function(Value)
        AutoGreenEnabled = Value

        if not Value and HoldingE then
            ReleaseShot()
        end

        Notify(Value and "Auto Green Enabled" or "Auto Green Disabled")
    end
})

UserInputService.InputBegan:Connect(function(Input, Processed)
    if Input.KeyCode ~= Enum.KeyCode.E then return end
    if Processed then return end
    if not AutoGreenEnabled or HoldingE then return end

    HoldingE = true
    ShotReleased = false

    task.spawn(function()
        local startTime = os.clock()
        local sawNotGreen = false

        while AutoGreenEnabled and HoldingE and not ShotReleased do
            local green = IsF32Green()

            if not green then
                sawNotGreen = true
            elseif sawNotGreen then
                ReleaseShot()
                break
            end

            if os.clock() - startTime >= 5 then
                ReleaseShot()
                break
            end

            RunService.RenderStepped:Wait()
        end
    end)
end)

UserInputService.InputEnded:Connect(function(Input)
    if Input.KeyCode == Enum.KeyCode.E then
        HoldingE = false
    end
end)

local AutoContestEnabled = false
local ContestRange = 16
local ContestCooldown = false

local function IsOpponentShooting(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false end

    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then return false end

    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        local animation = track.Animation

        if animation then
            local name = animation.Name:lower()

            if name:find("shoot") or name:find("shot") then
                return true
            end
        end
    end

    return false
end

MainTab:CreateToggle({
    Name = "Auto Contest",
    CurrentValue = false,
    Flag = "AutoContest",
    Callback = function(Value)
        AutoContestEnabled = Value
        Notify(Value and "Auto Contest Enabled" or "Auto Contest Disabled")
    end
})

MainTab:CreateSlider({
    Name = "Contest Range",
    Range = {5, 30},
    Increment = 1,
    Suffix = " Studs",
    CurrentValue = 16,
    Flag = "ContestRange",
    Callback = function(Value)
        ContestRange = Value
    end
})

task.spawn(function()
    while task.wait(0.05) do
        if not AutoContestEnabled or ContestCooldown then
            continue
        end

        local myRoot = GetRoot()
        if not myRoot then
            continue
        end

        for _, opponent in ipairs(Players:GetPlayers()) do
            if opponent ~= Player and opponent.Character then
                local opponentRoot = opponent.Character:FindFirstChild("HumanoidRootPart")
                local humanoid = opponent.Character:FindFirstChildOfClass("Humanoid")

                if opponentRoot and humanoid and humanoid.Health > 0 then
                    local distance = (myRoot.Position - opponentRoot.Position).Magnitude

                    if distance <= ContestRange and IsOpponentShooting(opponent.Character) then
                        ContestCooldown = true
                        PressKey(Enum.KeyCode.Q, 0.15)
                        task.wait(0.5)
                        ContestCooldown = false
                        break
                    end
                end
            end
        end
    end
end)

local AutoSprintEnabled = false
local SprintHeld = false

local MovementKeys = {
    [Enum.KeyCode.W] = true,
    [Enum.KeyCode.A] = true,
    [Enum.KeyCode.S] = true,
    [Enum.KeyCode.D] = true
}

local HeldMovementKeys = {}

local function UpdateSprint()
    local MovingKeyHeld = false

    for key, held in pairs(HeldMovementKeys) do
        if held and MovementKeys[key] then
            MovingKeyHeld = true
            break
        end
    end

    if AutoSprintEnabled and MovingKeyHeld and not SprintHeld then
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
        SprintHeld = true
    elseif (not AutoSprintEnabled or not MovingKeyHeld) and SprintHeld then
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
        SprintHeld = false
    end
end

MainTab:CreateToggle({
    Name = "Auto Sprint",
    CurrentValue = false,
    Flag = "AutoSprint",
    Callback = function(Value)
        AutoSprintEnabled = Value
        UpdateSprint()
        Notify(Value and "Auto Sprint Enabled" or "Auto Sprint Disabled")
    end
})

UserInputService.InputBegan:Connect(function(Input)
    if MovementKeys[Input.KeyCode] then
        HeldMovementKeys[Input.KeyCode] = true
        UpdateSprint()
    end
end)

UserInputService.InputEnded:Connect(function(Input)
    if MovementKeys[Input.KeyCode] then
        HeldMovementKeys[Input.KeyCode] = nil
        UpdateSprint()
    end
end)

UserInputService.WindowFocusReleased:Connect(function()
    table.clear(HeldMovementKeys)
    UpdateSprint()
end)

local BallESPEnabled = false
local BallHighlights = {}

local function IsBallObject(object)
    local name = object.Name:lower()

    if not name:find("ball") then
        return false
    end

    if object:IsA("Model") then
        return true
    end

    if object:IsA("BasePart") then
        local parent = object.Parent

        while parent and parent ~= Workspace do
            if parent:IsA("Model") and parent.Name:lower():find("ball") then
                return false
            end

            parent = parent.Parent
        end

        return true
    end

    return false
end

local function AddBallHighlight(object)
    if BallHighlights[object] then
        return
    end

    local highlight = Instance.new("Highlight")
    highlight.Name = "RBA27BallHighlight"
    highlight.Adornee = object
    highlight.FillColor = Color3.fromRGB(0, 255, 0)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.35
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = object

    BallHighlights[object] = highlight
end

local function RemoveBallHighlights()
    for object, highlight in pairs(BallHighlights) do
        if highlight then
            highlight:Destroy()
        end

        BallHighlights[object] = nil
    end
end

local function UpdateBallESP()
    if not BallESPEnabled then
        return
    end

    for _, object in ipairs(Workspace:GetDescendants()) do
        if IsBallObject(object) then
            AddBallHighlight(object)
        end
    end

    for object, highlight in pairs(BallHighlights) do
        if not object.Parent then
            highlight:Destroy()
            BallHighlights[object] = nil
        end
    end
end

VisualsTab:CreateToggle({
    Name = "Ball ESP",
    CurrentValue = false,
    Flag = "BallESP",
    Callback = function(Value)
        BallESPEnabled = Value

        if Value then
            UpdateBallESP()
            Notify("Ball ESP Enabled")
        else
            RemoveBallHighlights()
            Notify("Ball ESP Disabled")
        end
    end
})

task.spawn(function()
    while task.wait(0.5) do
        if BallESPEnabled then
            UpdateBallESP()
        end
    end
end)

Rayfield:LoadConfiguration()
