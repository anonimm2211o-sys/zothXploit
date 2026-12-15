--!strict
-- ZOTHX UNIVERSAL — CombatMenu
-- Silent Aim + Beam 3D + FOV Circle + Remote Scanner/Spy + Anti-Bypass
-- Delta executor (Android)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local env = getgenv and getgenv() or _G
local tabFrames = env.ZothxTabs
local COLORS = env.ZothxColors

if not tabFrames or not tabFrames.Combat then
    warn("[ZOTHX] CombatMenu: tabFrames.Combat not found.")
    return
end

local combatPage = tabFrames.Combat

----------------------------------------------------------------
-- TYPES
----------------------------------------------------------------

type RemoteInfo = {
    Name: string,
    ClassName: string,
    Path: string,
}

type CapturedCall = {
    Count: number,
    LastArgs: { any },
    LastTime: number,
}

type CombatState = {
    SilentAim: boolean,
    FOVRadius: number,
    WallCheck: boolean,
    TeamCheck: boolean,
    ShowFOV: boolean,
    ShowTracer: boolean,
    TargetPart: string,
    BeamEnabled: boolean,
    AntiBypass: boolean,
    KickBlocker: boolean,
    RemoteBlocker: boolean,
    DebugHiding: boolean,
}

----------------------------------------------------------------
-- CONSTANTS
----------------------------------------------------------------

const KICK_PATTERNS: { string } = {
    "report it to",
    "exploit",
    "cheat",
    "detected",
    "anti",
    "hack",
    "unauthorized",
}

const TARGET_PRIORITY: { string } = {
    "Head",
    "UpperTorso",
    "Torso",
    "HumanoidRootPart",
}

----------------------------------------------------------------
-- STATE
----------------------------------------------------------------

local State: CombatState = {
    SilentAim = false,
    FOVRadius = 150,
    WallCheck = true,
    TeamCheck = false,
    ShowFOV = true,
    ShowTracer = true,
    TargetPart = "Head",
    BeamEnabled = true,
    AntiBypass = true,
    KickBlocker = true,
    RemoteBlocker = true,
    DebugHiding = true,
}

-- Remote tracking
local DiscoveredRemotes: { [Instance]: RemoteInfo } = {}
local CapturedCalls: { [Instance]: CapturedCall } = {}

----------------------------------------------------------------
-- UTIL
----------------------------------------------------------------

local function matchesAny(text: string, patterns: { string }): boolean
    local lower = string.lower(text)
    for _, pattern in patterns do
        if string.find(lower, pattern, 1, true) then
            return true
        end
    end
    return false
end

local function safeCall(fn: () -> (), label: string)
    local ok, err = pcall(fn)
    if not ok then
        warn(`[ZOTHX] {label} failed: {tostring(err)}`)
    end
end

----------------------------------------------------------------
-- REMOTE SCANNER + SPY
----------------------------------------------------------------

local function scanRemotes(): number
    DiscoveredRemotes = {}
    local count = 0

    for _, descendant in game:GetDescendants() do
        local isRemote = descendant:IsA("RemoteEvent") or descendant:IsA("RemoteFunction")
        if not isRemote then continue end

        DiscoveredRemotes[descendant] = {
            Name = descendant.Name,
            ClassName = descendant.ClassName,
            Path = descendant:GetFullName(),
        }
        count += 1
    end

    return count
end

local function setupRemoteSpy()
    local oldNamecall: any
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self: any, ...: any): any
        local method = getnamecallmethod()

        if not (method == "FireServer" or method == "InvokeServer") then
            return oldNamecall(self, ...)
        end

        if checkcaller() then
            return oldNamecall(self, ...)
        end

        if not DiscoveredRemotes[self] then
            return oldNamecall(self, ...)
        end

        local record = CapturedCalls[self]
        if not record then
            record = { Count = 0, LastArgs = {}, LastTime = 0 }
            CapturedCalls[self] = record
        end
        record.Count += 1
        record.LastArgs = { ... }
        record.LastTime = os.clock()

        return oldNamecall(self, ...)
    end))
end

local function isHoneypot(remote: Instance): boolean
    return DiscoveredRemotes[remote] ~= nil and CapturedCalls[remote] == nil
end

local function getCapturedCount(): number
    local count = 0
    for _ in CapturedCalls do
        count += 1
    end
    return count
end

----------------------------------------------------------------
-- ANTI-BYPASS LAYER
----------------------------------------------------------------

local function setupPropertySpoof()
    local character = LocalPlayer.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    local mt = getrawmetatable(humanoid)
    if not mt then return end

    local originalIndex = mt.__index
    if type(originalIndex) ~= "function" then return end

    mt.__index = newcclosure(function(self: any, key: string): any
        if not (State.AntiBypass and State.SilentAim) then
            return originalIndex(self, key)
        end

        local spoofed: { [string]: any } = {
            WalkSpeed = 16,
            JumpPower = 50,
            HipHeight = 2,
        }
        if spoofed[key] ~= nil then
            return spoofed[key]
        end
        return originalIndex(self, key)
    end)
end

local function setupRemoteBlocker()
    local oldNamecall: any
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self: any, ...: any): any
        local method = getnamecallmethod()
        if not (State.AntiBypass and State.RemoteBlocker and not checkcaller()) then
            return oldNamecall(self, ...)
        end

        local isFireMethod = method == "FireServer" or method == "InvokeServer"
        if not isFireMethod then
            return oldNamecall(self, ...)
        end

        if not isHoneypot(self) then
            return oldNamecall(self, ...)
        end

        return nil
    end))
end

local function setupKickBlocker()
    local oldNamecall: any
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self: any, ...: any): any
        local method = getnamecallmethod()
        if not (State.AntiBypass and State.KickBlocker and method == "Kick") then
            return oldNamecall(self, ...)
        end

        local args = { ... }
        local reason = args[1]
        if type(reason) ~= "string" then
            return oldNamecall(self, ...)
        end

        if not matchesAny(reason, KICK_PATTERNS) then
            return oldNamecall(self, ...)
        end

        return nil
    end))
end

local function setupDebugHiding()
    if not debug or not debug.info then return end

    local originalInfo = debug.info
    debug.info = newcclosure(function(...: any): any
        if not (State.AntiBypass and State.DebugHiding) then
            return originalInfo(...)
        end

        local results = { originalInfo(...) }
        for i, result in results do
            if type(result) ~= "string" then continue end
            if not string.find(result, "Zothx", 1, true) then continue end
            results[i] = "[C]"
        end
        return table.unpack(results)
    end)
end

local function setupAntiBypass()
    safeCall(scanRemotes, "scanRemotes")
    safeCall(setupRemoteSpy, "setupRemoteSpy")
    safeCall(setupPropertySpoof, "setupPropertySpoof")
    safeCall(setupRemoteBlocker, "setupRemoteBlocker")
    safeCall(setupKickBlocker, "setupKickBlocker")
    safeCall(setupDebugHiding, "setupDebugHiding")
end

----------------------------------------------------------------
-- TARGET SELECTION
----------------------------------------------------------------

local function getTargetPart(character: Model): BasePart?
    local priority = { State.TargetPart }
    for _, name in TARGET_PRIORITY do
        table.insert(priority, name)
    end

    for _, name in priority do
        local part = character:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            return part
        end
    end

    for _, descendant in character:GetDescendants() do
        if descendant:IsA("BasePart") then
            return descendant
        end
    end

    return nil
end

local function getOriginPart(): BasePart?
    local character = LocalPlayer.Character
    if not character then return nil end

    local tool = character:FindFirstChildOfClass("Tool")
    if tool then
        local handle = tool:FindFirstChild("Handle")
        if handle and handle:IsA("BasePart") then
            return handle
        end
        for _, descendant in tool:GetDescendants() do
            if descendant:IsA("BasePart") then
                return descendant
            end
        end
    end

    for _, name in { "RightHand", "Right Arm", "LeftHand", "Left Arm" } do
        local part = character:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            return part
        end
    end

    local cameraPos = Camera.CFrame.Position
    local closest: BasePart? = nil
    local closestDist = math.huge
    for _, descendant in character:GetDescendants() do
        if descendant:IsA("BasePart") then
            local dist = (descendant.Position - cameraPos).Magnitude
            if dist < closestDist then
                closestDist = dist
                closest = descendant
            end
        end
    end

    return closest
end

local function isVisible(targetPart: BasePart): boolean
    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin).Unit * 1000

    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { LocalPlayer.Character, Camera }
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true

    local result = Workspace:Raycast(origin, direction, params)
    if not result then return false end
    return result.Instance:IsDescendantOf(targetPart.Parent)
end

local function getClosestTarget(): BasePart?
    local closestDist = State.FOVRadius
    local closestPart: BasePart? = nil
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local seen: { [Model]: boolean } = {}

    for _, descendant in Workspace:GetDescendants() do
        if not descendant:IsA("Model") then continue end
        if seen[descendant] then continue end
        seen[descendant] = true

        local humanoid = descendant:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then continue end
        if descendant == LocalPlayer.Character then continue end

        local targetPart = getTargetPart(descendant)
        if not targetPart then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
        if not onScreen then continue end

        local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
        if dist >= closestDist then continue end

        if State.WallCheck and not isVisible(targetPart) then continue end

        closestDist = dist
        closestPart = targetPart
    end

    return closestPart
end

----------------------------------------------------------------
-- SILENT AIM HOOK
----------------------------------------------------------------

local RAYCAST_VALIDATORS: { [string]: (Instance) -> boolean } = {
    Raycast = function(self) return self == Workspace end,
    FindPartOnRayWithIgnoreList = function() return true end,
}

local function isRaycastMethod(self: Instance, method: string): boolean
    local validator = RAYCAST_VALIDATORS[method]
    if not validator then return false end
    return validator(self)
end

local oldNamecall: any
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self: any, ...: any): any
    local method = getnamecallmethod()

    if not State.SilentAim then return oldNamecall(self, ...) end
    if checkcaller() then return oldNamecall(self, ...) end
    if not isRaycastMethod(self, method) then return oldNamecall(self, ...) end

    local target = getClosestTarget()
    if not target then return oldNamecall(self, ...) end

    local args = { ... }
    local origin = args[1]
    local direction = args[2]
    if not (origin and direction) then return oldNamecall(self, ...) end
    if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then return oldNamecall(self, ...) end

    local originalMagnitude = direction.Magnitude
    args[2] = (target.Position - origin).Unit * originalMagnitude
    return oldNamecall(self, table.unpack(args))
end))

----------------------------------------------------------------
-- BEAM 3D
----------------------------------------------------------------

local beamFolder = Instance.new("Folder")
beamFolder.Name = "ZothxBeamFolder"
beamFolder.Parent = Workspace

local function makeBeamPart(name: string): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Transparency = 1
    part.Size = Vector3.new(0.1, 0.1, 0.1)
    part.Parent = beamFolder
    return part
end

local BeamPartA = makeBeamPart("ZothxBeamOrigin")
local BeamPartB = makeBeamPart("ZothxBeamTarget")

local AttachmentA = Instance.new("Attachment")
AttachmentA.Parent = BeamPartA
local AttachmentB = Instance.new("Attachment")
AttachmentB.Parent = BeamPartB

local Beam = Instance.new("Beam")
Beam.Name = "ZothxBeam"
Beam.Attachment0 = AttachmentA
Beam.Attachment1 = AttachmentB
Beam.Color = ColorSequence.new(Color3.fromRGB(255, 77, 83))
Beam.Transparency = NumberSequence.new(0.2)
Beam.Width0 = 0.2
Beam.Width1 = 0.2
Beam.FaceCamera = true
Beam.Enabled = false
Beam.Parent = beamFolder

----------------------------------------------------------------
-- 2D DRAWING FALLBACK
----------------------------------------------------------------

local FOVCircle = nil
local TracerLine = nil

if Drawing then
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Color = Color3.fromRGB(255, 77, 83)
    FOVCircle.Thickness = 1
    FOVCircle.NumSides = 64
    FOVCircle.Filled = false
    FOVCircle.Transparency = 0.7
    FOVCircle.Visible = false

    TracerLine = Drawing.new("Line")
    TracerLine.Color = Color3.fromRGB(255, 77, 83)
    TracerLine.Thickness = 2
    TracerLine.Transparency = 1
    TracerLine.Visible = false
end

----------------------------------------------------------------
-- RENDER LOOP
----------------------------------------------------------------

RunService.RenderStepped:Connect(function()
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    if FOVCircle then
        FOVCircle.Visible = State.SilentAim and State.ShowFOV
        if FOVCircle.Visible then
            FOVCircle.Position = screenCenter
            FOVCircle.Radius = State.FOVRadius
        end
    end

    local target = if State.SilentAim then getClosestTarget() else nil

    if not (State.BeamEnabled and target and State.ShowTracer) then
        Beam.Enabled = false
        if TracerLine then TracerLine.Visible = false end
        return
    end

    local originPart = getOriginPart()
    if originPart then
        BeamPartA.CFrame = CFrame.new(originPart.Position)
        BeamPartB.CFrame = CFrame.new(target.Position)
        Beam.Enabled = true
        if TracerLine then TracerLine.Visible = false end
        return
    end

    Beam.Enabled = false
    if not TracerLine then return end

    local screenPos, onScreen = Camera:WorldToViewportPoint(target.Position)
    if not onScreen then
        TracerLine.Visible = false
        return
    end
    TracerLine.Visible = true
    TracerLine.From = screenCenter
    TracerLine.To = Vector2.new(screenPos.X, screenPos.Y)
end)

----------------------------------------------------------------
-- UI
----------------------------------------------------------------

local function make(className: string, parent: Instance, props: { [string]: any }?): Instance
    local obj = Instance.new(className)
    for k, v in props or {} do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function makeToggle(parent: Instance, order: number, label: string, initialState: boolean, onChange: (boolean) -> ())
    local button = make("TextButton", parent, {
        Name = label .. "Toggle",
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = initialState and Color3.fromRGB(91, 25, 32) or COLORS.panelLight,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        Text = `  {label}: {if initialState then "ON" else "OFF"}`,
        TextColor3 = COLORS.text,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    make("UICorner", button, { CornerRadius = UDim.new(0, 8) })

    local current = initialState
    button.Activated:Connect(function()
        current = not current
        button.Text = `  {label}: {if current then "ON" else "OFF"}`
        button.BackgroundColor3 = current and Color3.fromRGB(91, 25, 32) or COLORS.panelLight
        onChange(current)
    end)

    return button
end

local container = make("Frame", combatPage, {
    Name = "CombatContainer",
    Position = UDim2.new(0, 16, 0, 52),
    Size = UDim2.new(1, -32, 1, -68),
    BackgroundTransparency = 1,
})

local scroll = make("ScrollingFrame", container, {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.accent,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
})

make("UIListLayout", scroll, {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 8),
})

makeToggle(scroll, 1, "Silent Aim", false, function(v) State.SilentAim = v end)

-- FOV slider
local fovLabel = make("TextLabel", scroll, {
    LayoutOrder = 2,
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    Text = `  FOV Radius: {State.FOVRadius}`,
    TextColor3 = COLORS.muted,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local fovSlider = make("TextButton", scroll, {
    LayoutOrder = 3,
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundColor3 = COLORS.panelDeep,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Text = "",
})
make("UICorner", fovSlider, { CornerRadius = UDim.new(0, 6) })

local fovFill = make("Frame", fovSlider, {
    Size = UDim2.new(State.FOVRadius / 500, 0, 1, 0),
    BackgroundColor3 = COLORS.accent,
    BorderSizePixel = 0,
})
make("UICorner", fovFill, { CornerRadius = UDim.new(0, 6) })

fovSlider.MouseButton1Down:Connect(function()
    local function update()
        local mouse = UserInputService:GetMouseLocation()
        local absPos = fovSlider.AbsolutePosition
        local absSize = fovSlider.AbsoluteSize
        local rel = math.clamp((mouse.X - absPos.X) / absSize.X, 0, 1)
        State.FOVRadius = math.floor(rel * 500)
        fovLabel.Text = `  FOV Radius: {State.FOVRadius}`
        fovFill.Size = UDim2.new(rel, 0, 1, 0)
    end
    update()
    local conn
    conn = UserInputService.InputChanged:Connect(function()
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            update()
        else
            conn:Disconnect()
        end
    end)
end)

makeToggle(scroll, 4, "Wall Check", true, function(v) State.WallCheck = v end)
makeToggle(scroll, 5, "Team Check", false, function(v) State.TeamCheck = v end)
makeToggle(scroll, 6, "Show FOV Circle", true, function(v) State.ShowFOV = v end)
makeToggle(scroll, 7, "Show Beam", true, function(v) State.ShowTracer = v end)

-- Target part dropdown
local partLabel = make("TextLabel", scroll, {
    LayoutOrder = 8,
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    Text = `  Target Part: {State.TargetPart}`,
    TextColor3 = COLORS.muted,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local partButton = make("TextButton", scroll, {
    LayoutOrder = 9,
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = COLORS.panelDeep,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Font = Enum.Font.GothamMedium,
    Text = "  " .. State.TargetPart,
    TextColor3 = COLORS.text,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
})
make("UICorner", partButton, { CornerRadius = UDim.new(0, 8) })

local partOptions = { "Head", "UpperTorso", "Torso", "HumanoidRootPart" }
local partIndex = 1

partButton.Activated:Connect(function()
    partIndex = partIndex % #partOptions + 1
    State.TargetPart = partOptions[partIndex]
    partButton.Text = "  " .. State.TargetPart
    partLabel.Text = `  Target Part: {State.TargetPart}`
end)

-- Divider
make("Frame", scroll, {
    LayoutOrder = 10,
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = COLORS.line,
    BorderSizePixel = 0,
})

-- Anti-bypass toggles
makeToggle(scroll, 11, "Anti-Bypass", true, function(v) State.AntiBypass = v end)
makeToggle(scroll, 12, "Kick Blocker", true, function(v) State.KickBlocker = v end)
makeToggle(scroll, 13, "Remote Blocker", true, function(v) State.RemoteBlocker = v end)
makeToggle(scroll, 14, "Debug Hiding", true, function(v) State.DebugHiding = v end)

-- Remote Scanner button
local scanBtn = make("TextButton", scroll, {
    LayoutOrder = 15,
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = COLORS.panelDeep,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Font = Enum.Font.GothamMedium,
    Text = "  Scan Remotes",
    TextColor3 = COLORS.text,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
})
make("UICorner", scanBtn, { CornerRadius = UDim.new(0, 8) })

scanBtn.Activated:Connect(function()
    local count = scanRemotes()
    scanBtn.Text = `  Scanned: {count} remotes`
end)

-- Honeypot button
local honeypotBtn = make("TextButton", scroll, {
    LayoutOrder = 16,
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = COLORS.panelDeep,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Font = Enum.Font.GothamMedium,
    Text = "  Show Honeypot Remotes",
    TextColor3 = COLORS.text,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
})
make("UICorner", honeypotBtn, { CornerRadius = UDim.new(0, 8) })

honeypotBtn.Activated:Connect(function()
    local honeypots = {}
    for remote in DiscoveredRemotes do
        if isHoneypot(remote) then
            table.insert(honeypots, DiscoveredRemotes[remote].Name)
        end
    end
    if #honeypots == 0 then
        honeypotBtn.Text = "  No honeypot detected"
        return
    end
    honeypotBtn.Text = `  Honeypot: {table.concat(honeypots, ", ")}`
end)

-- Setup anti-bypass saat module load
if State.AntiBypass then
    setupAntiBypass()
end

-- Cleanup
env.ZothxCombatCleanup = function()
    State.SilentAim = false
    Beam.Enabled = false
    if FOVCircle then FOVCircle.Visible = false end
    if TracerLine then TracerLine.Visible = false end
end

warn("[ZOTHX] CombatMenu loaded.")
