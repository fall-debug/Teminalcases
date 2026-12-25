--[[
    ====================================================================
    PROJECT      : FALL-DEBUG TERMINAL v2.0 (LITE & PRO PROTECTION)
    AUTHOR       : fall-debug (Packrocky Repository)
    DESCRIPTION  : Mobile-Friendly Dark Neon Command Terminal,
                   Anti-Fling/Void Shield, & Coral FPS Optimizer
    ====================================================================
]]

if getgenv().FallDebugTerminalLoaded then
    warn("[FALL-DEBUG] Terminal sudah aktif!")
    return
end
getgenv().FallDebugTerminalLoaded = true

-- // SERVICES //
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- // STATE & CONFIG //
local Config = {
    Prefix = "/",
    ProtectActive = true,
    AntiVoidActive = true,
    NoclipActive = false,
    FlyActive = false,
    ESPActive = false,
    FlySpeed = 60,
    LastSafeCFrame = nil,
    MaxAllowedVelocity = 115
}

local Connections = {}

-- // HELPER FUNCTIONS //
local function GetCharacter()
    return LocalPlayer.Character
end

local function GetHumanoid()
    local char = GetCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function GetRoot()
    local char = GetCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function FindPlayer(query)
    if not query or query == "" then return nil end
    query = query:lower()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if plr.Name:lower():sub(1, #query) == query or plr.DisplayName:lower():sub(1, #query) == query then
                return plr
            end
        end
    end
    return nil
end

-- // UI CREATION (DARK NEON THEME) //
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FallDebugTerminalV2"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Floating Toggle Button (Mobile Friendly)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Size = UDim2.new(0, 44, 0, 44)
ToggleBtn.Position = UDim2.new(0, 14, 0.45, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(12, 16, 14)
ToggleBtn.Text = ">_"
ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 136)
ToggleBtn.Font = Enum.Font.Code
ToggleBtn.TextSize = 18
ToggleBtn.AutoButtonColor = true
ToggleBtn.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 10)
ToggleCorner.Parent = ToggleBtn

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(0, 255, 136)
ToggleStroke.Thickness = 1.5
ToggleStroke.Parent = ToggleBtn

-- Main Terminal Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 340, 0, 230)
MainFrame.Position = UDim2.new(0.5, -170, 0.5, -115)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 12, 12)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(0, 255, 136)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

-- Header Bar
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 28)
Header.BackgroundColor3 = Color3.fromRGB(16, 22, 20)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 8)
HeaderCorner.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -40, 1, 0)
TitleLabel.Position = UDim2.new(0, 10, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "FALL-DEBUG // TERMINAL v2.0"
TitleLabel.TextColor3 = Color3.fromRGB(0, 255, 136)
TitleLabel.Font = Enum.Font.Code
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -28, 0, 0)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
CloseBtn.Font = Enum.Font.Code
CloseBtn.TextSize = 14
CloseBtn.Parent = Header

-- Quick Macro Bar (Tap sekali tanpa ngetik di HP)
local MacroBar = Instance.new("ScrollingFrame")
MacroBar.Size = UDim2.new(1, -16, 0, 26)
MacroBar.Position = UDim2.new(0, 8, 0, 32)
MacroBar.BackgroundTransparency = 1
MacroBar.ScrollBarThickness = 0
MacroBar.CanvasSize = UDim2.new(0, 480, 0, 0)
MacroBar.Parent = MainFrame

local MacroLayout = Instance.new("UIListLayout")
MacroLayout.FillDirection = Enum.FillDirection.Horizontal
MacroLayout.Padding = UDim.new(0, 6)
MacroLayout.Parent = MacroBar

-- Output Log Area
local LogFrame = Instance.new("ScrollingFrame")
LogFrame.Size = UDim2.new(1, -16, 1, -98)
LogFrame.Position = UDim2.new(0, 8, 0, 62)
LogFrame.BackgroundColor3 = Color3.fromRGB(6, 8, 8)
LogFrame.BorderSizePixel = 0
LogFrame.ScrollBarThickness = 3
LogFrame.ScrollBarImageColor3 = Color3.fromRGB(0, 255, 136)
LogFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
LogFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
LogFrame.Parent = MainFrame

local LogLayout = Instance.new("UIListLayout")
LogLayout.Padding = UDim.new(0, 2)
LogLayout.Parent = LogFrame

-- Input Box
local InputBox = Instance.new("TextBox")
InputBox.Size = UDim2.new(1, -16, 0, 26)
InputBox.Position = UDim2.new(0, 8, 1, -32)
InputBox.BackgroundColor3 = Color3.fromRGB(16, 22, 20)
InputBox.Text = ""
InputBox.PlaceholderText = "Ketik /cmds atau command (contoh: /fly)..."
InputBox.PlaceholderColor3 = Color3.fromRGB(100, 130, 115)
InputBox.TextColor3 = Color3.fromRGB(235, 255, 245)
InputBox.Font = Enum.Font.Code
InputBox.TextSize = 12
InputBox.TextXAlignment = Enum.TextXAlignment.Left
InputBox.ClearTextOnFocus = false
InputBox.Parent = MainFrame

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 5)
InputCorner.Parent = InputBox

local InputPad = Instance.new("UIPadding")
InputPad.PaddingLeft = UDim.new(0, 8)
InputPad.Parent = InputBox

-- // LOGGING FUNCTION //
local function PrintLog(msg, color)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -6, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Text = "> " .. tostring(msg)
    lbl.TextColor3 = color or Color3.fromRGB(200, 240, 220)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextWrapped = true
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.Parent = LogFrame

    if #LogFrame:GetChildren() > 45 then
        for _, child in ipairs(LogFrame:GetChildren()) do
            if child:IsA("TextLabel") then
                child:Destroy()
                break
            end
        end
    end
    LogFrame.CanvasPosition = Vector2.new(0, 99999)
end

-- // DRAG SYSTEM (TOUCH & MOUSE) //
local function MakeDraggable(dragHandle, targetFrame)
    local dragging, dragInput, dragStart, startPos
    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            targetFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

MakeDraggable(Header, MainFrame)
MakeDraggable(ToggleBtn, ToggleBtn)

ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)
CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

-- // CORE PROTECTION ENGINE (ANTI-FLING, ANTI-VOID, NOCLIP) //
Connections.Stepped = RunService.Stepped:Connect(function()
    local myChar = GetCharacter()
    local myRoot = GetRoot()

    -- 1. Noclip
    if Config.NoclipActive and myChar then
        for _, part in ipairs(myChar:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end

    -- 2. Anti-Fling (Disable collision with other players & clamp extreme velocity)
    if Config.ProtectActive and myRoot then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                for _, part in ipairs(plr.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end

        if not Config.FlyActive and myRoot.AssemblyLinearVelocity.Magnitude > Config.MaxAllowedVelocity then
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end
    end
end)

-- Anti-Void & Safe Position Tracker
task.spawn(function()
    while task.wait(0.4) do
        local root = GetRoot()
        local hum = GetHumanoid()
        if root and hum and hum.Health > 0 then
            if root.Position.Y > workspace.FallenPartsDestroyHeight + 35 then
                if root.AssemblyLinearVelocity.Magnitude < 60 then
                    Config.LastSafeCFrame = root.CFrame
                end
            elseif Config.AntiVoidActive and Config.LastSafeCFrame then
                root.AssemblyLinearVelocity = Vector3.zero
                root.CFrame = Config.LastSafeCFrame + Vector3.new(0, 4, 0)
                PrintLog("[SHIELD] Anti-Void menyelamatkan karakter!", Color3.fromRGB(0, 255, 136))
            end
        end
    end
end)

-- // FLY SYSTEM //
local FlyBV, FlyBG
local function ToggleFly(state)
    Config.FlyActive = state
    local root = GetRoot()
    local hum = GetHumanoid()
    if not root or not hum then return end

    if state then
        hum.PlatformStand = true
        FlyBV = Instance.new("BodyVelocity")
        FlyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        FlyBV.Velocity = Vector3.zero
        FlyBV.Parent = root

        FlyBG = Instance.new("BodyGyro")
        FlyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        FlyBG.P = 9e4
        FlyBG.CFrame = root.CFrame
        FlyBG.Parent = root

        Connections.FlyLoop = RunService.RenderStepped:Connect(function()
            if not Config.FlyActive or not GetRoot() then return end
            local moveDir = hum.MoveDirection
            local camCF = Camera.CFrame
            local vertical = 0
            if moveDir.Magnitude > 0 then
                vertical = camCF.LookVector.Y * moveDir.Magnitude
            end
            FlyBV.Velocity = (moveDir + Vector3.new(0, vertical, 0)) * Config.FlySpeed
            FlyBG.CFrame = camCF
        end)
        PrintLog("Fly AKTIF (Speed: " .. Config.FlySpeed .. ")", Color3.fromRGB(0, 255, 136))
    else
        if Connections.FlyLoop then Connections.FlyLoop:Disconnect() end
        if FlyBV then FlyBV:Destroy() end
        if FlyBG then FlyBG:Destroy() end
        hum.PlatformStand = false
        PrintLog("Fly NONAKTIF", Color3.fromRGB(255, 200, 80))
    end
end

-- // CORAL FPS BOOSTER //
local function BoostFPS()
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Material = Enum.Material.SmoothPlastic
            obj.Reflectance = 0
            obj.CastShadow = false
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            obj.Transparency = 1
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") then
            obj.Enabled = false
        end
    end
    PrintLog("FPS Boost diterapkan! Efek berat dimatikan.", Color3.fromRGB(0, 255, 136))
end

-- // ESP SYSTEM //
local function ToggleESP(state)
    Config.ESPActive = state
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local existing = plr.Character:FindFirstChild("FallDebugESP")
            if state and not existing then
                local hl = Instance.new("Highlight")
                hl.Name = "FallDebugESP"
                hl.FillColor = Color3.fromRGB(0, 255, 136)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.65
                hl.Parent = plr.Character
            elseif not state and existing then
                existing:Destroy()
            end
        end
    end
    PrintLog("Player ESP: " .. (state and "ON" or "OFF"), Color3.fromRGB(0, 255, 136))
end

-- // COMMAND REGISTRY //
local Commands = {}

Commands.cmds = function()
    PrintLog("=== DAFTAR COMMAND FALL-DEBUG ===", Color3.fromRGB(0, 255, 136))
    PrintLog("/protect - Toggle Anti-Fling Shield")
    PrintLog("/antivoid - Toggle Anti-Void Rescue")
    PrintLog("/fpsboost - Optimasi FPS (HP Kentang)")
    PrintLog("/fly [speed] / /unfly - Terbang bebas")
    PrintLog("/noclip / /clip - Tembus tembok")
    PrintLog("/speed [angka] - Ubah WalkSpeed")
    PrintLog("/jump [angka] - Ubah JumpPower")
    PrintLog("/esp / /unesp - Highlight semua player")
    PrintLog("/goto [nama] - Teleport ke player")
    PrintLog("/view [nama] / /unview - Intip kamera player")
    PrintLog("/rejoin - Masuk ulang server ini")
    PrintLog("/clear - Bersihkan layar terminal")
end

Commands.protect = function()
    Config.ProtectActive = not Config.ProtectActive
    PrintLog("Anti-Fling Shield: " .. (Config.ProtectActive and "AKTIF" or "MATI"), Color3.fromRGB(0, 255, 136))
end

Commands.antivoid = function()
    Config.AntiVoidActive = not Config.AntiVoidActive
    PrintLog("Anti-Void Shield: " .. (Config.AntiVoidActive and "AKTIF" or "MATI"), Color3.fromRGB(0, 255, 136))
end

Commands.fpsboost = function()
    BoostFPS()
end

Commands.fly = function(args)
    if args and tonumber(args) then
        Config.FlySpeed = tonumber(args)
    end
    ToggleFly(true)
end

Commands.unfly = function()
    ToggleFly(false)
end

Commands.noclip = function()
    Config.NoclipActive = true
    PrintLog("Noclip AKTIF", Color3.fromRGB(0, 255, 136))
end

Commands.clip = function()
    Config.NoclipActive = false
    local char = GetCharacter()
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = true end
        end
    end
    PrintLog("Noclip NONAKTIF", Color3.fromRGB(255, 200, 80))
end

Commands.speed = function(args)
    local val = tonumber(args) or 16
    local hum = GetHumanoid()
    if hum then hum.WalkSpeed = val end
    PrintLog("WalkSpeed diubah ke: " .. val)
end

Commands.jump = function(args)
    local val = tonumber(args) or 50
    local hum = GetHumanoid()
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = val
    end
    PrintLog("JumpPower diubah ke: " .. val)
end

Commands.esp = function() ToggleESP(true) end
Commands.unesp = function() ToggleESP(false) end

Commands.goto = function(args)
    local target = FindPlayer(args)
    local myRoot = GetRoot()
    if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and myRoot then
        myRoot.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
        PrintLog("Teleport ke: " .. target.Name, Color3.fromRGB(0, 255, 136))
    else
        PrintLog("Player tidak ditemukan!", Color3.fromRGB(255, 90, 90))
    end
end

Commands.view = function(args)
    local target = FindPlayer(args)
    if target and target.Character and target.Character:FindFirstChildOfClass("Humanoid") then
        Camera.CameraSubject = target.Character:FindFirstChildOfClass("Humanoid")
        PrintLog("Mengintip kamera: " .. target.Name)
    else
        PrintLog("Player tidak ditemukan!", Color3.fromRGB(255, 90, 90))
    end
end

Commands.unview = function()
    local hum = GetHumanoid()
    if hum then Camera.CameraSubject = hum end
    PrintLog("Kamera kembali ke karakter sendiri.")
end

Commands.rejoin = function()
    PrintLog("Menghubungkan ulang ke server...", Color3.fromRGB(255, 220, 80))
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end

Commands.clear = function()
    for _, child in ipairs(LogFrame:GetChildren()) do
        if child:IsA("TextLabel") then child:Destroy() end
    end
end

-- // COMMAND PARSER //
local function ExecuteCommand(rawText)
    if not rawText or rawText == "" then return end
    local clean = rawText
    if clean:sub(1, 1) == Config.Prefix then
        clean = clean:sub(2)
    end

    local parts = string.split(clean, " ")
    local cmdName = parts[1] and parts[1]:lower() or ""
    table.remove(parts, 1)
    local argStr = table.concat(parts, " ")

    if Commands[cmdName] then
        Commands[cmdName](argStr)
    else
        PrintLog("Command tidak dikenal: /" .. cmdName .. " (Ketik /cmds)", Color3.fromRGB(255, 90, 90))
    end
end

-- // QUICK MACRO BUTTONS GENERATOR //
local Macros = {
    {label = "Shield", cmd = "/protect"},
    {label = "FPS+", cmd = "/fpsboost"},
    {label = "Fly", cmd = "/fly"},
    {label = "Unfly", cmd = "/unfly"},
    {label = "Noclip", cmd = "/noclip"},
    {label = "ESP", cmd = "/esp"},
    {label = "Cmds", cmd = "/cmds"},
    {label = "Clear", cmd = "/clear"}
}

for _, m in ipairs(Macros) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 54, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(18, 28, 24)
    btn.Text = m.label
    btn.TextColor3 = Color3.fromRGB(0, 255, 136)
    btn.Font = Enum.Font.Code
    btn.TextSize = 11
    btn.Parent = MacroBar

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 4)
    c.Parent = btn

    btn.MouseButton1Click:Connect(function()
        ExecuteCommand(m.cmd)
    end)
end

-- // INPUT & CHAT HOOKS //
InputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed and InputBox.Text ~= "" then
        local txt = InputBox.Text
        InputBox.Text = ""
        ExecuteCommand(txt)
    end
end)

LocalPlayer.Chatted:Connect(function(msg)
    if msg:sub(1, 1) == Config.Prefix then
        ExecuteCommand(msg)
    end
end)

-- // BOOT SEQUENCE //
PrintLog("FALL-DEBUG TERMINAL v2.0 siap digunakan!", Color3.fromRGB(0, 255, 136))
PrintLog("Anti-Fling & Anti-Void aktif otomatis.", Color3.fromRGB(160, 255, 200))
PrintLog("Ketik /cmds atau klik tombol macro di atas.")
