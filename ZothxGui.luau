local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local OWNER_USERNAME = "Pirgi_98"

local COLORS = {
    background = Color3.fromRGB(7, 9, 13),
    panel = Color3.fromRGB(14, 17, 23),
    panelLight = Color3.fromRGB(21, 25, 33),
    panelDeep = Color3.fromRGB(10, 12, 17),
    accent = Color3.fromRGB(224, 48, 57),
    accentBright = Color3.fromRGB(255, 77, 83),
    text = Color3.fromRGB(238, 240, 244),
    muted = Color3.fromRGB(133, 142, 154),
    line = Color3.fromRGB(54, 62, 73),
}

local TAB_NAMES = {"Dashboard", "Combat", "Visual", "Exploit", "Bypass", "Setting", "Credit", "Music"}

local SONGS = {
    {name = "Anak Kampung", id = "rbxassetid://126810420971446", category = "TRACK"},
    {name = "Jarang Pulang", id = "rbxassetid://126140812807879", category = "TRACK"},
    {name = "Nilailah Aku", id = "rbxassetid://128990882073597", category = "TRACK"},
    {name = "DJ Dinda Jangan Marah", id = "rbxassetid://1268055643255293", category = "DJ / REMIX"},
    {name = "Mixtap Plakt", id = "rbxassetid://122687131024953", category = "DJ / REMIX"},
    {name = "DJ Bara Bere", id = "rbxassetid://83530950856393", category = "DJ / REMIX"},
}

local oldGui = playerGui:FindFirstChild("ZothxGui")
if oldGui then oldGui:Destroy() end

local function make(className, parent, properties)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return make("UICorner", parent, {CornerRadius = UDim.new(0, radius)})
end

local function stroke(parent, color, thickness, transparency)
    return make("UIStroke", parent, {
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

local function gradient(parent, first, second, rotation)
    return make("UIGradient", parent, {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, first),
            ColorSequenceKeypoint.new(1, second),
        }),
        Rotation = rotation or 90,
    })
end

local function tween(object, duration, properties, style, direction)
    local info = TweenInfo.new(
        duration,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    )
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
end

----------------------------------------------------------------
-- ROOT
----------------------------------------------------------------

local gui = make("ScreenGui", playerGui, {
    Name = "ZothxGui",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

----------------------------------------------------------------
-- 3D INTRO VIEWPORT
----------------------------------------------------------------

local loading = make("Frame", gui, {
    Name = "Loading",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = COLORS.background,
    BorderSizePixel = 0,
    ZIndex = 50,
})

local backgroundGlow = make("Frame", loading, {
    Name = "AtmosphereGlow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.78, 0.48),
    Size = UDim2.fromScale(0.7, 0.9),
    BackgroundColor3 = Color3.fromRGB(75, 12, 20),
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
    ZIndex = 50,
})
corner(backgroundGlow, 999)
make("UIGradient", backgroundGlow, {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.12),
        NumberSequenceKeypoint.new(1, 1),
    }),
    Rotation = 90,
})

local viewport = make("ViewportFrame", loading, {
    Name = "Avatar3D",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.fromScale(1.3, -0.08),
    Size = UDim2.fromScale(0.72, 1.08),
    BackgroundTransparency = 1,
    Ambient = Color3.fromRGB(145, 145, 155),
    LightColor = Color3.fromRGB(255, 220, 220),
    LightDirection = Vector3.new(-0.4, -1, -0.6),
    ZIndex = 52,
})

local world = make("WorldModel", viewport, {Name = "AvatarWorld"})
local camera = make("Camera", viewport, {Name = "AvatarCamera"})
viewport.CurrentCamera = camera

local avatarModel

local function createEyeGlow(head, offsetX)
    local glow = make("Part", head, {
        Name = offsetX < 0 and "ZothxEyeGlowLeft" or "ZothxEyeGlowRight",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(0.11, 0.075, 0.035),
        CFrame = head.CFrame * CFrame.new(offsetX, 0.075, -0.505),
        Anchored = false,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        Massless = true,
        Material = Enum.Material.Neon,
        Color = COLORS.accentBright,
    })
    local weld = make("WeldConstraint", glow, {
        Part0 = head,
        Part1 = glow,
    })
    make("PointLight", glow, {
        Color = COLORS.accentBright,
        Brightness = 0.8,
        Range = 3,
    })
    return glow
end

local function loadAvatar()
    local success, result = pcall(function()
        local userId = Players:GetUserIdFromNameAsync(OWNER_USERNAME)
        local description = Players:GetHumanoidDescriptionFromUserIdAsync(userId)
        local model = Players:CreateHumanoidModelFromDescriptionAsync(
            description,
            Enum.HumanoidRigType.R15
        )
        model.Name = "ZOTHX_OWNER_AVATAR"
        model.Parent = world

        for _, descendant in ipairs(model:GetDescendants()) do
            if descendant:IsA("BasePart") then
                descendant.Anchored = descendant.Name == "HumanoidRootPart"
                descendant.CanCollide = false
                descendant.CanTouch = false
                descendant.CanQuery = false
            end
        end

        -- Roblox avatars normally face -Z; rotate them toward the +Z camera.
        model:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))
        local head = model:FindFirstChild("Head")
        if not head then
            error("Avatar tidak memiliki Head")
        end

        -- Give the intro avatar a friendly smile while keeping the user's outfit.
        local face = head:FindFirstChildWhichIsA("Decal")
        if face then
            face.Texture = "rbxassetid://7074764"
        end

        local boundsCFrame, boundsSize = model:GetBoundingBox()
        local focus = boundsCFrame.Position + Vector3.new(0, boundsSize.Y * 0.08, 0)
        camera.CFrame = CFrame.lookAt(
            focus + Vector3.new(0, boundsSize.Y * 0.04, math.max(8.5, boundsSize.Y * 1.62)),
            focus
        )
        camera.FieldOfView = 38

        createEyeGlow(head, -0.17)
        createEyeGlow(head, 0.17)
        avatarModel = model
        return true
    end)

    if not success then
        warn("[ZOTHX] Avatar load failed:", result)
        return false
    end
    return result
end

local blackout = make("Frame", loading, {
    Name = "Blackout",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 60,
})

local title = make("TextLabel", loading, {
    Name = "IntroTitle",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.92, 0.16),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    Text = "",
    TextColor3 = COLORS.accentBright,
    TextScaled = true,
    TextTransparency = 1,
    ZIndex = 62,
})
make("UITextSizeConstraint", title, {MinTextSize = 22, MaxTextSize = 58})
stroke(title, Color3.fromRGB(30, 5, 8), 2, 0.15)

local introCaption = make("TextLabel", loading, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.59),
    Size = UDim2.fromScale(0.8, 0.04),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    Text = "INITIALIZING LOCAL SESSION",
    TextColor3 = COLORS.muted,
    TextSize = 11,
    TextTransparency = 1,
    ZIndex = 62,
})

----------------------------------------------------------------
-- MAIN MENU
----------------------------------------------------------------

local main = make("Frame", gui, {
    Name = "Main",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 10,
})

local panel, panelScale

local backdrop = make("Frame", main, {
    Name = "MenuBackdrop",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 1,
})

-- Floating reopen control stays available while the menu is hidden.
local reopenButton = make("TextButton", gui, {
    Name = "OpenZothxMenu",
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 16, 1, -16),
    Size = UDim2.fromOffset(52, 52),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBlack,
    Text = "Z",
    TextColor3 = COLORS.accentBright,
    TextSize = 22,
    Visible = false,
    ZIndex = 100,
})
corner(reopenButton, 16)
stroke(reopenButton, COLORS.accent, 1.5, 0.05)

local menuTransitioning = false

local function openMenu()
    if menuTransitioning then return end
    menuTransitioning = true
    main.Visible = true
    reopenButton.Visible = false
    panelScale.Scale = 0.92
    panel.Position = UDim2.fromScale(0.5, 0.54)
    backdrop.BackgroundTransparency = 1
    tween(backdrop, 0.24, {BackgroundTransparency = 0.38}, Enum.EasingStyle.Quad)
    local opening = tween(panel, 0.34, {Position = UDim2.fromScale(0.5, 0.5)}, Enum.EasingStyle.Back)
    tween(panelScale, 0.34, {Scale = 1}, Enum.EasingStyle.Back)
    opening.Completed:Wait()
    menuTransitioning = false
end

local function closeMenu()
    if menuTransitioning or not main.Visible then return end
    menuTransitioning = true
    tween(backdrop, 0.2, {BackgroundTransparency = 1}, Enum.EasingStyle.Quad)
    local closing = tween(panel, 0.24, {Position = UDim2.fromScale(0.5, 0.55)}, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    tween(panelScale, 0.24, {Scale = 0.93}, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    closing.Completed:Wait()
    main.Visible = false
    reopenButton.Visible = true
    reopenButton.TextTransparency = 1
    reopenButton.Size = UDim2.fromOffset(44, 44)
    tween(reopenButton, 0.28, {Size = UDim2.fromOffset(52, 52), TextTransparency = 0}, Enum.EasingStyle.Back)
    menuTransitioning = false
end

reopenButton.Activated:Connect(openMenu)

panel = make("Frame", main, {
    Name = "Panel",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.53),
    Size = UDim2.fromScale(0.9, 0.78),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(panel, 16)
panelScale = make("UIScale", panel, {Scale = 0.94})
stroke(panel, Color3.fromRGB(92, 48, 54), 1.2, 0.18)
gradient(panel, Color3.fromRGB(23, 25, 33), COLORS.panelDeep, 90)
local panelConstraint = make("UISizeConstraint", panel, {
    MinSize = Vector2.new(280, 220),
    MaxSize = Vector2.new(1100, 780),
})

local topAccent = make("Frame", panel, {
    Name = "TopAccent",
    Size = UDim2.new(1, 0, 0, 2),
    BackgroundColor3 = COLORS.accent,
    BorderSizePixel = 0,
})
gradient(topAccent, Color3.fromRGB(255, 105, 105), Color3.fromRGB(115, 20, 30), 0)

local header = make("Frame", panel, {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Color3.fromRGB(17, 19, 26),
    BorderSizePixel = 0,
})
local logo = make("TextLabel", header, {
    Position = UDim2.new(0, 18, 0, 7),
    Size = UDim2.new(0.55, 0, 0, 25),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    Text = "ZOTHX",
    TextColor3 = COLORS.text,
    TextSize = 21,
    TextXAlignment = Enum.TextXAlignment.Left,
})
local subtitle = make("TextLabel", header, {
    Position = UDim2.new(0, 19, 0, 33),
    Size = UDim2.new(0.7, 0, 0, 13),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    Text = "PERSONAL INTERFACE  /  CLIENT SESSION",
    TextColor3 = COLORS.muted,
    TextSize = 8,
    TextXAlignment = Enum.TextXAlignment.Left,
})
local status = make("TextLabel", header, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -16, 0.5, 0),
    Size = UDim2.new(0, 82, 0, 24),
    BackgroundColor3 = Color3.fromRGB(28, 37, 34),
    Font = Enum.Font.GothamBold,
    Text = "●  ONLINE",
    TextColor3 = Color3.fromRGB(124, 218, 164),
    TextSize = 9,
})
corner(status, 7)

local closeButton = make("TextButton", header, {
    Name = "HideMenuButton",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -108, 0.5, 0),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = Color3.fromRGB(65, 27, 33),
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    Text = "×",
    TextColor3 = COLORS.text,
    TextSize = 20,
})
corner(closeButton, 8)
closeButton.Activated:Connect(closeMenu)

local closeScale = make("UIScale", closeButton, {Scale = 1})
closeButton.MouseEnter:Connect(function()
    tween(closeScale, 0.12, {Scale = 1.12})
    tween(closeButton, 0.12, {BackgroundColor3 = COLORS.accent})
end)
closeButton.MouseLeave:Connect(function()
    tween(closeScale, 0.12, {Scale = 1})
    tween(closeButton, 0.12, {BackgroundColor3 = Color3.fromRGB(65, 27, 33)})
end)

local body = make("Frame", panel, {
    Name = "Body",
    Position = UDim2.new(0, 0, 0, 58),
    Size = UDim2.new(1, 0, 1, -58),
    BackgroundTransparency = 1,
})

local sidebar = make("Frame", body, {
    Name = "Sidebar",
    Size = UDim2.new(0.29, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(11, 13, 18),
    BorderSizePixel = 0,
})
local sidebarPad = make("UIPadding", sidebar, {
    PaddingTop = UDim.new(0, 13),
    PaddingLeft = UDim.new(0, 9),
    PaddingRight = UDim.new(0, 9),
})
local sidebarLayout = make("UIListLayout", sidebar, {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 7),
})

local sidebarLabel = make("TextLabel", sidebar, {
    LayoutOrder = 0,
    Size = UDim2.new(1, 0, 0, 22),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "NAVIGATION",
    TextColor3 = COLORS.muted,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local content = make("Frame", body, {
    Name = "Content",
    Position = UDim2.new(0.29, 0, 0, 0),
    Size = UDim2.new(0.71, 0, 1, 0),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
})

local tabButtons = {}
local tabFrames = {}
local selectedTab = nil
local openMusicHub

local function selectTab(tabName)
    if selectedTab == tabName then return end
    local previous = selectedTab
    selectedTab = tabName

    if previous and tabFrames[previous] then
        tabFrames[previous].Visible = false
        tabFrames[previous].Position = UDim2.fromOffset(0, 0)
    end

    local incoming = tabFrames[tabName]
    if not incoming then
        warn("[ZOTHX] Tab page not found:", tabName)
        selectedTab = previous
        return
    end
    incoming.Visible = true
    incoming.Position = UDim2.fromOffset(24, 0)
    tween(incoming, 0.32, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Quint)

    for name, button in pairs(tabButtons) do
        local active = name == tabName
        tween(button, 0.2, {
            BackgroundColor3 = active and Color3.fromRGB(91, 25, 32) or COLORS.panelLight,
            TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(176, 183, 193),
        })
        local indicator = button:FindFirstChild("ActiveIndicator")
        if indicator then
            tween(indicator, 0.24, {
                BackgroundTransparency = active and 0 or 1,
                Size = UDim2.new(0, active and 4 or 3, 0.64, 0),
            }, Enum.EasingStyle.Quint)
        end
        local scale = button:FindFirstChild("ButtonScale")
        if scale then
            tween(scale, 0.16, {Scale = active and 1.025 or 1}, Enum.EasingStyle.Back)
        end
    end
end

for index, tabName in ipairs(TAB_NAMES) do
    local button = make("TextButton", sidebar, {
        Name = tabName .. "Button",
        LayoutOrder = index,
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = COLORS.panelLight,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        Text = "   " .. string.upper(tabName),
        TextColor3 = Color3.fromRGB(176, 183, 193),
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    corner(button, 8)
    local buttonScale = make("UIScale", button, {Name = "ButtonScale", Scale = 1})
    button.MouseEnter:Connect(function()
        if selectedTab ~= tabName then
            tween(button, 0.12, {BackgroundColor3 = Color3.fromRGB(35, 39, 49)})
        end
        tween(buttonScale, 0.12, {Scale = 1.035})
    end)
    button.MouseLeave:Connect(function()
        if selectedTab ~= tabName then
            tween(button, 0.14, {BackgroundColor3 = COLORS.panelLight})
        end
        tween(buttonScale, 0.14, {Scale = selectedTab == tabName and 1.025 or 1})
    end)

    make("Frame", button, {
        Name = "ActiveIndicator",
        Position = UDim2.new(0, 0, 0.18, 0),
        Size = UDim2.new(0, 3, 0.64, 0),
        BackgroundColor3 = COLORS.accentBright,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    })
    corner(button.ActiveIndicator, 4)

    local page = make("Frame", content, {
        Name = tabName .. "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    })

    tabButtons[tabName] = button
    tabFrames[tabName] = page

    if tabName ~= "Music" then
        local pageHeading = make("TextLabel", page, {
            Name = "PageHeading",
            Position = UDim2.new(0, 16, 0, 16),
            Size = UDim2.new(1, -32, 0, 28),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            Text = string.upper(tabName),
            TextColor3 = COLORS.text,
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
        })
    end

    button.Activated:Connect(function()
        tween(buttonScale, 0.08, {Scale = 0.96}, Enum.EasingStyle.Quad)
        task.delay(0.08, function()
            if button.Parent then
                tween(buttonScale, 0.2, {Scale = selectedTab == tabName and 1.025 or 1}, Enum.EasingStyle.Back)
            end
        end)
        if tabName == "Music" then
            if openMusicHub then openMusicHub() end
        else
            selectTab(tabName)
        end
    end)
end


----------------------------------------------------------------
-- RESPONSIVE LAYOUT: compact landscape + full portrait
----------------------------------------------------------------

local function applyResponsiveLayout()
    local compact = gui.AbsoluteSize.Y < 500

    panel.Size = compact and UDim2.fromScale(0.94, 0.9) or UDim2.fromScale(0.9, 0.78)
    panelConstraint.MinSize = Vector2.new(280, 220)

    header.Size = UDim2.new(1, 0, 0, compact and 44 or 58)
    body.Position = UDim2.new(0, 0, 0, compact and 44 or 58)
    body.Size = UDim2.new(1, 0, 1, -(compact and 44 or 58))

    logo.Position = UDim2.new(0, 15, 0, compact and 2 or 7)
    logo.Size = UDim2.new(0.55, 0, 0, compact and 22 or 25)
    logo.TextSize = compact and 17 or 21
    subtitle.Position = UDim2.new(0, 16, 0, compact and 25 or 33)
    subtitle.TextSize = compact and 7 or 8
    status.Size = UDim2.new(0, compact and 72 or 82, 0, compact and 20 or 24)
    status.TextSize = compact and 8 or 9

    sidebarPad.PaddingTop = UDim.new(0, compact and 8 or 13)
    sidebarLayout.Padding = UDim.new(0, compact and 4 or 7)
    sidebarLabel.Size = UDim2.new(1, 0, 0, compact and 17 or 22)
    sidebarLabel.TextSize = compact and 8 or 9

    for _, button in pairs(tabButtons) do
        button.Size = UDim2.new(1, 0, 0, compact and 27 or 40)
        button.TextSize = compact and 8 or 10
    end
end

applyResponsiveLayout()
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyResponsiveLayout)

----------------------------------------------------------------
-- MUSIC PAGE (other pages intentionally remain empty)
----------------------------------------------------------------

local musicPage = tabFrames.Music

local musicHeading = make("TextLabel", musicPage, {
    Position = UDim2.new(0, 16, 0, 16),
    Size = UDim2.new(1, -32, 0, 26),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "MUSIC PLAYER",
    TextColor3 = COLORS.text,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local musicSubheading = make("TextLabel", musicPage, {
    Position = UDim2.new(0, 17, 0, 42),
    Size = UDim2.new(1, -34, 0, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = "Select a track for your local session.",
    TextColor3 = COLORS.muted,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local sound = make("Sound", gui, {
    Name = "ZothxMusicPlayer",
    Volume = 0.5,
})

local nowPlaying = make("TextLabel", musicPage, {
    Position = UDim2.new(0, 16, 0, 72),
    Size = UDim2.new(1, -32, 0, 42),
    BackgroundColor3 = COLORS.panelLight,
    Font = Enum.Font.GothamMedium,
    Text = "NOT PLAYING",
    TextColor3 = COLORS.muted,
    TextSize = 10,
    TextWrapped = true,
})
corner(nowPlaying, 8)
stroke(nowPlaying, COLORS.line, 1, 0.55)

local songList = make("ScrollingFrame", musicPage, {
    Name = "SongList",
    Position = UDim2.new(0, 16, 0, 126),
    Size = UDim2.new(1, -32, 1, -142),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.accent,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
})
make("UIListLayout", songList, {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 7),
})

local songButtons = {}

local function updateSongButtons()
    for name, button in pairs(songButtons) do
        local playing = sound.Playing and sound:GetAttribute("TrackName") == name
        button.Text = (playing and "Ⅱ   " or "▶   ") .. name
        button.BackgroundColor3 = playing and Color3.fromRGB(75, 25, 32) or COLORS.panelLight
    end
    if sound.Playing then
        nowPlaying.Text = "NOW PLAYING  /  " .. tostring(sound:GetAttribute("TrackName") or "UNKNOWN")
        nowPlaying.TextColor3 = COLORS.text
    else
        nowPlaying.Text = "NOT PLAYING"
        nowPlaying.TextColor3 = COLORS.muted
    end
end

for index, song in ipairs(SONGS) do
    local button = make("TextButton", songList, {
        Name = "Track" .. index,
        LayoutOrder = index,
        Size = UDim2.new(1, 0, 0, 43),
        BackgroundColor3 = COLORS.panelLight,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        Text = "▶   " .. song.name,
        TextColor3 = COLORS.text,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    corner(button, 8)
    local songScale = make("UIScale", button, {Name = "SongScale", Scale = 1})
    button.MouseEnter:Connect(function()
        tween(songScale, 0.12, {Scale = 1.02})
        tween(button, 0.12, {BackgroundColor3 = Color3.fromRGB(35, 39, 49)})
    end)
    button.MouseLeave:Connect(function()
        tween(songScale, 0.12, {Scale = 1})
        tween(button, 0.12, {BackgroundColor3 = sound:GetAttribute("TrackName") == song.name and Color3.fromRGB(75, 25, 32) or COLORS.panelLight})
    end)
    make("UIPadding", button, {PaddingLeft = UDim.new(0, 12)})
    songButtons[song.name] = button

    button.Activated:Connect(function()
        tween(songScale, 0.08, {Scale = 0.97}, Enum.EasingStyle.Quad)
        task.delay(0.08, function()
            if button.Parent then tween(songScale, 0.18, {Scale = 1}, Enum.EasingStyle.Back) end
        end)
        if sound:GetAttribute("TrackName") == song.name and sound.Playing then
            sound:Pause()
        else
            sound:Stop()
            sound.SoundId = song.id
            sound:SetAttribute("TrackName", song.name)
            sound:Play()
        end
        task.delay(0.1, updateSongButtons)
    end)
end

sound.Played:Connect(updateSongButtons)
sound.Paused:Connect(updateSongButtons)
sound.Stopped:Connect(updateSongButtons)


----------------------------------------------------------------
-- ZOTHX MUSIC HUB: SEPARATE SCREEN GUI (MAIN MENU STAYS OPEN)
----------------------------------------------------------------

local musicGui = make("ScreenGui", playerGui, {
    Name = "ZothxMusicHub",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    DisplayOrder = gui.DisplayOrder + 10,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Enabled = true,
})

local hubBackdrop = make("Frame", musicGui, {
    Name = "HubBackdrop",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(3, 5, 8),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
})

local hubPanel = make("Frame", hubBackdrop, {
    Name = "MusicWindow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.54),
    Size = UDim2.fromScale(0.94, 0.9),
    BackgroundColor3 = Color3.fromRGB(12, 15, 20),
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(hubPanel, 18)
stroke(hubPanel, Color3.fromRGB(67, 75, 87), 1, 0.18)
local hubScale = make("UIScale", hubPanel, {Scale = 0.94})

local hubHeader = make("Frame", hubPanel, {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Color3.fromRGB(17, 21, 28),
    BorderSizePixel = 0,
})
local hubLogo = make("TextLabel", hubHeader, {
    Position = UDim2.new(0, 17, 0, 7),
    Size = UDim2.new(0.65, 0, 0, 25),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    Text = "ZOTHX  /  MUSIC",
    TextColor3 = COLORS.text,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left,
})
local hubCaption = make("TextLabel", hubHeader, {
    Position = UDim2.new(0, 18, 0, 33),
    Size = UDim2.new(0.7, 0, 0, 14),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = "INDONESIAN SOUND CULTURE",
    TextColor3 = COLORS.muted,
    TextSize = 8,
    TextXAlignment = Enum.TextXAlignment.Left,
})
local backButton = make("TextButton", hubHeader, {
    Name = "BackButton",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -14, 0.5, 0),
    Size = UDim2.fromOffset(72, 30),
    BackgroundColor3 = Color3.fromRGB(43, 48, 58),
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    Text = "‹  BACK",
    TextColor3 = COLORS.text,
    TextSize = 10,
})
corner(backButton, 9)

local hubBody = make("Frame", hubPanel, {
    Name = "Body",
    Position = UDim2.new(0, 0, 0, 58),
    Size = UDim2.new(1, 0, 1, -58),
    BackgroundTransparency = 1,
})

local welcome = make("TextLabel", hubBody, {
    Position = UDim2.new(0, 17, 0, 14),
    Size = UDim2.new(1, -34, 0, 27),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    Text = "Temukan suara favoritmu.",
    TextColor3 = COLORS.text,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left,
})
local welcomeSub = make("TextLabel", hubBody, {
    Position = UDim2.new(0, 18, 0, 42),
    Size = UDim2.new(1, -36, 0, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = "DJ • Remix • Pop Indonesia • Trending",
    TextColor3 = COLORS.muted,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local searchBox = make("TextBox", hubBody, {
    Name = "SearchBox",
    Position = UDim2.new(0, 16, 0, 68),
    Size = UDim2.new(1, -32, 0, 36),
    BackgroundColor3 = Color3.fromRGB(25, 30, 38),
    BorderSizePixel = 0,
    ClearTextOnFocus = false,
    Font = Enum.Font.Gotham,
    PlaceholderText = "Cari lagu atau playlist...",
    PlaceholderColor3 = COLORS.muted,
    Text = "",
    TextColor3 = COLORS.text,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
})
corner(searchBox, 10)
stroke(searchBox, COLORS.line, 1, 0.55)
make("UIPadding", searchBox, {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 8)})

local categoryRow = make("Frame", hubBody, {
    Name = "Categories",
    Position = UDim2.new(0, 16, 0, 113),
    Size = UDim2.new(1, -32, 0, 30),
    BackgroundTransparency = 1,
})
local categoryLayout = make("UIListLayout", categoryRow, {
    FillDirection = Enum.FillDirection.Horizontal,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 7),
})
local activeCategory = "ALL"
local categoryButtons = {}
local categories = {"ALL", "DJ / REMIX"}
for index, category in ipairs(categories) do
    local chip = make("TextButton", categoryRow, {
        Name = "Category" .. index,
        LayoutOrder = index,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 28),
        BackgroundColor3 = index == 1 and Color3.fromRGB(112, 31, 39) or Color3.fromRGB(31, 36, 44),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        Text = category,
        TextColor3 = COLORS.text,
        TextSize = 8,
    })
    make("UIPadding", chip, {
        PaddingLeft = UDim.new(0, 11),
        PaddingRight = UDim.new(0, 11),
    })
    corner(chip, 9)
    categoryButtons[category] = chip
end

local featureCard = make("Frame", hubBody, {
    Name = "FeaturedCard",
    Position = UDim2.new(0, 16, 0, 153),
    Size = UDim2.new(1, -32, 0, 76),
    BackgroundColor3 = Color3.fromRGB(37, 25, 30),
    BorderSizePixel = 0,
})
corner(featureCard, 12)
gradient(featureCard, Color3.fromRGB(83, 31, 40), Color3.fromRGB(24, 25, 33), 0)
local featureEyebrow = make("TextLabel", featureCard, {
    Position = UDim2.new(0, 13, 0, 10),
    Size = UDim2.new(1, -26, 0, 14),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "ZOTHX SELECTS",
    TextColor3 = Color3.fromRGB(255, 170, 170),
    TextSize = 8,
    TextXAlignment = Enum.TextXAlignment.Left,
})
local featureTitle = make("TextLabel", featureCard, {
    Position = UDim2.new(0, 13, 0, 27),
    Size = UDim2.new(1, -26, 0, 27),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    Text = "INDO MIX  /  DJ & REMIX",
    TextColor3 = COLORS.text,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local listTitle = make("TextLabel", hubBody, {
    Position = UDim2.new(0, 17, 0, 239),
    Size = UDim2.new(1, -34, 0, 22),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "AVAILABLE TRACKS",
    TextColor3 = COLORS.text,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local hubTrackList = make("ScrollingFrame", hubBody, {
    Name = "TrackLibrary",
    Position = UDim2.new(0, 16, 0, 265),
    Size = UDim2.new(1, -32, 1, -330),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.accent,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
})
make("UIListLayout", hubTrackList, {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 7),
})

local miniPlayer = make("Frame", hubBody, {
    Name = "MiniPlayer",
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 12, 1, -10),
    Size = UDim2.new(1, -24, 0, 52),
    BackgroundColor3 = Color3.fromRGB(25, 30, 38),
    BorderSizePixel = 0,
})
corner(miniPlayer, 11)
stroke(miniPlayer, COLORS.line, 1, 0.5)
local miniTrackName = make("TextLabel", miniPlayer, {
    Position = UDim2.new(0, 12, 0, 6),
    Size = UDim2.new(1, -66, 0, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "NOT PLAYING",
    TextColor3 = COLORS.text,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
})
local miniTrackMeta = make("TextLabel", miniPlayer, {
    Position = UDim2.new(0, 12, 0, 25),
    Size = UDim2.new(1, -66, 0, 15),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = "ZOTHX MUSIC",
    TextColor3 = COLORS.muted,
    TextSize = 8,
    TextXAlignment = Enum.TextXAlignment.Left,
})
local miniPlay = make("TextButton", miniPlayer, {
    Name = "MiniPlayPause",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -9, 0.5, 0),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = COLORS.accent,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBlack,
    Text = "▶",
    TextColor3 = COLORS.text,
    TextSize = 13,
})
corner(miniPlay, 17)

local function refreshMiniPlayer()
    local trackName = sound:GetAttribute("TrackName")
    miniTrackName.Text = sound.Playing and (trackName or "UNKNOWN TRACK") or (trackName or "NOT PLAYING")
    miniTrackMeta.Text = sound.Playing and "NOW PLAYING" or "PAUSED / READY"
    miniPlay.Text = sound.Playing and "Ⅱ" or "▶"
end

local function refreshHubTracks()
    local query = string.lower(searchBox.Text)
    for _, item in ipairs(hubTrackList:GetChildren()) do
        if item:IsA("TextButton") then
            local matchesSearch = query == "" or string.find(string.lower(item:GetAttribute("TrackName") or ""), query, 1, true)
            local trackCategory = item:GetAttribute("TrackCategory")
            local matchesCategory = activeCategory == "ALL" or trackCategory == activeCategory
            item.Visible = matchesSearch and matchesCategory
        end
    end
end

local function updateCategoryStyles()
    for name, chip in pairs(categoryButtons) do
        tween(chip, 0.16, {
            BackgroundColor3 = name == activeCategory and Color3.fromRGB(112, 31, 39) or Color3.fromRGB(31, 36, 44),
        })
    end
end

for _, category in ipairs(categories) do
    categoryButtons[category].Activated:Connect(function()
        activeCategory = category
        updateCategoryStyles()
        refreshHubTracks()
    end)
end

for index, song in ipairs(SONGS) do
    local track = make("TextButton", hubTrackList, {
        Name = "HubTrack" .. index,
        LayoutOrder = index,
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = Color3.fromRGB(24, 29, 37),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        Text = "   " .. string.format("%02d", index) .. "     " .. song.name,
        TextColor3 = COLORS.text,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    track:SetAttribute("TrackName", song.name)
    track:SetAttribute("TrackCategory", song.category or "DJ / REMIX")
    corner(track, 9)
    local trackScale = make("UIScale", track, {Scale = 1})
    track.MouseEnter:Connect(function()
        tween(trackScale, 0.12, {Scale = 1.015})
        tween(track, 0.12, {BackgroundColor3 = Color3.fromRGB(39, 44, 54)})
    end)
    track.MouseLeave:Connect(function()
        tween(trackScale, 0.12, {Scale = 1})
        tween(track, 0.12, {BackgroundColor3 = Color3.fromRGB(24, 29, 37)})
    end)
    track.Activated:Connect(function()
        if sound:GetAttribute("TrackName") == song.name and sound.Playing then
            sound:Pause()
        else
            sound:Stop()
            sound.SoundId = song.id
            sound:SetAttribute("TrackName", song.name)
            sound:Play()
        end
        task.delay(0.08, function()
            refreshMiniPlayer()
            updateSongButtons()
        end)
    end)
end

searchBox:GetPropertyChangedSignal("Text"):Connect(refreshHubTracks)
miniPlay.Activated:Connect(function()
    if sound.Playing then
        sound:Pause()
    elseif sound.SoundId ~= "" then
        sound:Resume()
    end
    refreshMiniPlayer()
    updateSongButtons()
end)

sound.Played:Connect(refreshMiniPlayer)
sound.Paused:Connect(refreshMiniPlayer)
sound.Stopped:Connect(refreshMiniPlayer)

local hubOpen = false
local function closeMusicHub()
    if not hubOpen then return end
    hubOpen = false
    local closing = tween(hubScale, 0.2, {Scale = 0.95}, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    tween(hubBackdrop, 0.2, {BackgroundTransparency = 1}, Enum.EasingStyle.Quad)
    closing.Completed:Wait()
    musicGui.Enabled = false
end

openMusicHub = function()
    if hubOpen then return end
    hubOpen = true
    musicGui.Enabled = true
    hubScale.Scale = 0.94
    hubPanel.Position = UDim2.fromScale(0.5, 0.54)
    hubBackdrop.BackgroundTransparency = 1
    refreshMiniPlayer()
    updateCategoryStyles()
    refreshHubTracks()
    tween(hubBackdrop, 0.22, {BackgroundTransparency = 0.3}, Enum.EasingStyle.Quad)
    local opening = tween(hubPanel, 0.32, {Position = UDim2.fromScale(0.5, 0.5)}, Enum.EasingStyle.Back)
    tween(hubScale, 0.32, {Scale = 1}, Enum.EasingStyle.Back)
    opening.Completed:Wait()
end

backButton.Activated:Connect(closeMusicHub)
backButton.MouseEnter:Connect(function()
    tween(backButton, 0.12, {BackgroundColor3 = COLORS.accent})
end)
backButton.MouseLeave:Connect(function()
    tween(backButton, 0.12, {BackgroundColor3 = Color3.fromRGB(43, 48, 58)})
end)

local function applyHubResponsive()
    local compact = musicGui.AbsoluteSize.Y < 500
    hubPanel.Size = compact and UDim2.fromScale(0.97, 0.96) or UDim2.fromScale(0.94, 0.9)
    hubHeader.Size = UDim2.new(1, 0, 0, compact and 46 or 58)
    hubBody.Position = UDim2.new(0, 0, 0, compact and 46 or 58)
    hubBody.Size = UDim2.new(1, 0, 1, -(compact and 46 or 58))
    hubLogo.Position = UDim2.new(0, 14, 0, compact and 3 or 7)
    hubLogo.TextSize = compact and 15 or 18
    hubCaption.Visible = not compact
    backButton.Size = UDim2.fromOffset(compact and 62 or 72, compact and 26 or 30)
    welcome.Position = UDim2.new(0, 14, 0, compact and 7 or 14)
    welcome.Size = UDim2.new(1, -28, 0, compact and 22 or 27)
    welcome.TextSize = compact and 13 or 17
    welcomeSub.Visible = not compact
    searchBox.Position = UDim2.new(0, 14, 0, compact and 34 or 68)
    searchBox.Size = UDim2.new(1, -28, 0, compact and 31 or 36)
    categoryRow.Position = UDim2.new(0, 14, 0, compact and 73 or 113)
    categoryRow.Size = UDim2.new(1, -28, 0, compact and 27 or 30)
    featureCard.Visible = not compact
    listTitle.Position = UDim2.new(0, 15, 0, compact and 108 or 239)
    listTitle.Size = UDim2.new(1, -30, 0, 20)
    hubTrackList.Position = UDim2.new(0, 14, 0, compact and 132 or 265)
    hubTrackList.Size = compact and UDim2.new(1, -28, 1, -184) or UDim2.new(1, -32, 1, -330)
    miniPlayer.Size = UDim2.new(1, -24, 0, compact and 44 or 52)
end

applyHubResponsive()
musicGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyHubResponsive)

musicGui.Enabled = false
refreshMiniPlayer()

----------------------------------------------------------------

----------------------------------------------------------------
-- INTRO SEQUENCE
----------------------------------------------------------------

local function typeText(label, message, delayPerCharacter)
    label.TextTransparency = 0
    for index = 1, #message do
        label.Text = string.sub(message, 1, index)
        task.wait(delayPerCharacter)
    end
end

local function playIntro()
    main.Visible = false
    loading.Visible = true

    local avatarReady = loadAvatar()
    local introStarted = os.clock()
    local idleActive = avatarReady

    if avatarReady then
        local avatarBasePivot = avatarModel:GetPivot()
        local humanoid = avatarModel:FindFirstChildOfClass("Humanoid")
        local waveTrack

        -- Play Roblox's built-in R15 Wave emote on the viewport avatar.
        if humanoid then
            local animator = humanoid:FindFirstChildOfClass("Animator")
            if not animator then
                animator = Instance.new("Animator")
                animator.Parent = humanoid
            end

            local waveAnimation = Instance.new("Animation")
            waveAnimation.AnimationId = "rbxassetid://507770239"

            local loaded, track = pcall(function()
                return animator:LoadAnimation(waveAnimation)
            end)
            if loaded and track then
                waveTrack = track
                waveTrack.Looped = true
                waveTrack.Priority = Enum.AnimationPriority.Action
                waveTrack:Play(0.25, 1, 1)
            else
                warn("[ZOTHX] Wave emote failed to load:", track)
            end
        end

        -- Keep the gentle breathing and body sway while the emote plays.
        task.spawn(function()
            while idleActive and avatarModel and avatarModel.Parent do
                local elapsed = os.clock() - introStarted
                local breathing = math.sin(elapsed * 1.7) * 0.055
                local sway = math.sin(elapsed * 0.85) * math.rad(2.2)
                local turn = math.sin(elapsed * 0.55) * math.rad(7)
                avatarModel:PivotTo(
                    avatarBasePivot
                    * CFrame.new(0, breathing, 0)
                    * CFrame.Angles(sway, turn, math.sin(elapsed * 1.1) * math.rad(1.4))
                )

                task.wait(1 / 30)
            end
        end)

        introCaption.TextTransparency = 1
        tween(introCaption, 0.8, {TextTransparency = 0})
        tween(viewport, 1.9, {
            Position = UDim2.fromScale(0.94, -0.04),
        }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        tween(backgroundGlow, 1.8, {
            BackgroundTransparency = 0.2,
        })
        -- Keep the avatar on screen long enough for its idle animation to read.
        task.wait(3.6)
    else
        introCaption.Text = "AVATAR PREVIEW UNAVAILABLE"
        introCaption.TextTransparency = 0
        task.wait(1.4)
    end

    idleActive = false
    task.wait(0.25)

    tween(blackout, 0.42, {BackgroundTransparency = 0})
    task.wait(0.38)

    viewport.Visible = false
    backgroundGlow.Visible = false
    introCaption.Visible = false

    typeText(title, "ZOTHX IS HERE", 0.075)
    task.wait(0.9)

    tween(title, 0.35, {TextTransparency = 1})
    local fade = tween(blackout, 0.55, {BackgroundTransparency = 1})
    fade.Completed:Wait()

    loading.Visible = false
    main.Visible = true
    backdrop.BackgroundTransparency = 1
    panel.Position = UDim2.fromScale(0.5, 0.56)
    panelScale.Scale = 0.92
    panel.BackgroundTransparency = 0.12
    tween(backdrop, 0.3, {BackgroundTransparency = 0.38}, Enum.EasingStyle.Quad)
    tween(panel, 0.42, {
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 0,
    }, Enum.EasingStyle.Back)
    tween(panelScale, 0.42, {Scale = 1}, Enum.EasingStyle.Back)
    selectTab("Dashboard")
end
-- Expose ke module
local env = getgenv and getgenv() or _G
env.ZothxTabs = tabFrames
env.ZothxColors = COLORS

playIntro()
