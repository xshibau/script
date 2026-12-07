--[[
    ====================================================================================
    SYSTEM OS UI LIBRARY (LUAU) - VERSION 2.5 PRO
    Designed for: PC & Mobile (Universal Touch/Mouse & Drag Support)
    Architecture: Modular API Connection (loadstring compatible)
    Features:
      - Animated System Boot Loading Screen (Progress Bar, Status Text, Blur/Fade)
      - Floating On-Screen Toggle Button (Draggable, Always-Accessible without Keyboard)
      - System Settings Theme (Clean Dark Glassmorphism, Neon Accents, Sidebar Navigation)
      - Full Components: Tab, Section, Toggle, Button, Slider, Dropdown, MultiDropdown, Textbox
      - Built-in Notification System & Smooth TweenService Animations
    ====================================================================================
]]

local Library = {}
Library.__index = Library

-- // SERVICES //
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- // THEME CONFIGURATION (SYSTEM SETTINGS OS STYLE) //
local Theme = {
    Background      = Color3.fromRGB(16, 17, 22),
    Sidebar         = Color3.fromRGB(22, 24, 31),
    Header          = Color3.fromRGB(20, 22, 28),
    Card            = Color3.fromRGB(28, 30, 39),
    CardHover       = Color3.fromRGB(35, 38, 49),
    Accent          = Color3.fromRGB(0, 145, 255),     -- System Blue
    AccentDark      = Color3.fromRGB(0, 100, 190),
    TextPrimary     = Color3.fromRGB(245, 247, 250),
    TextSecondary   = Color3.fromRGB(155, 162, 178),
    TextMuted       = Color3.fromRGB(100, 106, 120),
    Border          = Color3.fromRGB(45, 49, 62),
    Success         = Color3.fromRGB(46, 204, 113),
    Warning         = Color3.fromRGB(241, 196, 15),
    Danger          = Color3.fromRGB(231, 76, 60),
    ToggleOff       = Color3.fromRGB(52, 56, 70),
    FontBold        = Enum.Font.GothamBold,
    FontSemiBold    = Enum.Font.GothamSemibold,
    FontRegular     = Enum.Font.Gotham,
}

-- // UTILITY FUNCTIONS //
local function Create(className, properties, children)
    local instance = Instance.new(className)
    for prop, val in pairs(properties or {}) do
        if prop ~= "Parent" then
            instance[prop] = val
        end
    end
    for _, child in pairs(children or {}) do
        child.Parent = instance
    end
    if properties and properties.Parent then
        instance.Parent = properties.Parent
    end
    return instance
end

local function Tween(instance, info, properties)
    local tweenInfo = typeof(info) == "TweenInfo" and info or TweenInfo.new(info, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local tween = TweenService:Create(instance, tweenInfo, properties)
    tween:Play()
    return tween
end

local function AddCorner(parent, radius)
    return Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
        Parent = parent
    })
end

local function AddStroke(parent, color, thickness, transparency)
    return Create("UIStroke", {
        Color = color or Theme.Border,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent
    })
end

local function AddPadding(parent, top, bottom, left, right)
    return Create("UIPadding", {
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        Parent = parent
    })
end

-- // UNIVERSAL DRAG FUNCTION (MOBILE + PC TOUCH/MOUSE) //
local function MakeDraggable(dragHandle, targetFrame, onClickCallback)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    local moved = false

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = targetFrame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved and onClickCallback then
                        onClickCallback()
                    end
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
            if delta.Magnitude > 5 then
                moved = true
            end
            targetFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- // GET SAFE GUI PARENT //
local function GetGuiParent()
    local success, gui = pcall(function()
        if gethui then
            return gethui()
        elseif syn and syn.protect_gui then
            local sg = Instance.new("ScreenGui")
            syn.protect_gui(sg)
            sg.Parent = CoreGui
            return sg
        else
            return CoreGui
        end
    end)
    if success and gui then
        return gui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- // MAIN WINDOW CREATION //
function Library:CreateWindow(config)
    config = config or {}
    local TitleText = config.Title or "SYSTEM SETTINGS OS"
    local SubTitleText = config.Subtitle or "Control Panel • v2.5"
    local AccentColor = config.AccentColor or Theme.Accent
    local LoadingEnabled = (config.LoadingScreen ~= false)
    local ToggleIconId = config.ToggleIcon or "rbxassetid://7072717857" -- Gear/System icon fallback

    Theme.Accent = AccentColor

    -- Cleanup old instance if re-executed
    local ParentContainer = GetGuiParent()
    local OldGui = ParentContainer:FindFirstChild("SystemOS_UILibrary")
    if OldGui then
        OldGui:Destroy()
    end

    local ScreenGui = Create("ScreenGui", {
        Name = "SystemOS_UILibrary",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    })

    if ParentContainer:IsA("ScreenGui") then
        ScreenGui.Parent = ParentContainer.Parent
        ParentContainer:Destroy()
    else
        ScreenGui.Parent = ParentContainer
    end

    -- // NOTIFICATION HOLDER //
    local NotifHolder = Create("Frame", {
        Name = "Notifications",
        Size = UDim2.new(0, 300, 1, -40),
        Position = UDim2.new(1, -320, 0, 20),
        BackgroundTransparency = 1,
        ZIndex = 100,
        Parent = ScreenGui
    }, {
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            Padding = UDim.new(0, 10)
        })
    })

    local WindowObj = {
        Tabs = {},
        ActiveTab = nil,
        IsOpen = true
    }

    function WindowObj:Notify(opts)
        opts = opts or {}
        local nTitle = opts.Title or "System Notice"
        local nText = opts.Content or "Operation completed."
        local nDuration = opts.Duration or 3.5

        local NotifFrame = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 68),
            BackgroundColor3 = Theme.Card,
            BackgroundTransparency = 0.05,
            ClipsDescendants = true,
            Parent = NotifHolder
        })
        AddCorner(NotifFrame, 10)
        AddStroke(NotifFrame, Theme.Border, 1)

        local AccentBar = Create("Frame", {
            Size = UDim2.new(0, 4, 1, -16),
            Position = UDim2.new(0, 8, 0, 8),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Parent = NotifFrame
        })
        AddCorner(AccentBar, 4)

        Create("TextLabel", {
            Size = UDim2.new(1, -28, 0, 20),
            Position = UDim2.new(0, 20, 0, 10),
            BackgroundTransparency = 1,
            Text = nTitle,
            Font = Theme.FontBold,
            TextSize = 14,
            TextColor3 = Theme.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = NotifFrame
        })

        Create("TextLabel", {
            Size = UDim2.new(1, -28, 0, 30),
            Position = UDim2.new(0, 20, 0, 30),
            BackgroundTransparency = 1,
            Text = nText,
            Font = Theme.FontRegular,
            TextSize = 12,
            TextColor3 = Theme.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = NotifFrame
        })

        NotifFrame.Position = UDim2.new(1, 50, 0, 0)
        Tween(NotifFrame, 0.35, {Position = UDim2.new(0, 0, 0, 0)})

        task.delay(nDuration, function()
            if NotifFrame and NotifFrame.Parent then
                local outTween = Tween(NotifFrame, 0.3, {BackgroundTransparency = 1})
                Tween(NotifFrame, 0.3, {Size = UDim2.new(1, 0, 0, 0)})
                outTween.Completed:Wait()
                NotifFrame:Destroy()
            end
        end)
    end

    -- // RESPONSIVE SIZING FOR PC & MOBILE //
    local ViewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    local MainWidth = IsMobile and math.clamp(ViewportSize.X * 0.88, 460, 680) or 700
    local MainHeight = IsMobile and math.clamp(ViewportSize.Y * 0.82, 310, 440) or 460

    -- // MAIN SYSTEM WINDOW //
    local MainFrame = Create("Frame", {
        Name = "MainWindow",
        Size = UDim2.new(0, MainWidth, 0, MainHeight),
        Position = UDim2.new(0.5, -MainWidth / 2, 0.5, -MainHeight / 2),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        Visible = not LoadingEnabled,
        ClipsDescendants = true,
        Parent = ScreenGui
    })
    AddCorner(MainFrame, 14)
    AddStroke(MainFrame, Theme.Border, 1.5)

    -- Subtle Shadow
    Create("ImageLabel", {
        Name = "Shadow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(1, 40, 1, 40),
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = 0.45,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        ZIndex = 0,
        Parent = MainFrame
    })

    -- // TOP SYSTEM HEADER BAR //
    local TopBar = Create("Frame", {
        Name = "TopBar",
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundColor3 = Theme.Header,
        BorderSizePixel = 0,
        Parent = MainFrame
    })
    AddStroke(TopBar, Theme.Border, 1)

    -- Window Traffic Dots (System OS Aesthetic)
    local DotsHolder = Create("Frame", {
        Size = UDim2.new(0, 60, 0, 20),
        Position = UDim2.new(0, 16, 0.5, -10),
        BackgroundTransparency = 1,
        Parent = TopBar
    })
    local dotColors = {Color3.fromRGB(255, 95, 86), Color3.fromRGB(255, 189, 46), Color3.fromRGB(39, 201, 63)}
    for i, col in ipairs(dotColors) do
        local dot = Create("Frame", {
            Size = UDim2.new(0, 11, 0, 11),
            Position = UDim2.new(0, (i - 1) * 18, 0.5, -5),
            BackgroundColor3 = col,
            Parent = DotsHolder
        })
        AddCorner(dot, 10)
    end

    -- System Title & Subtitle
    Create("TextLabel", {
        Size = UDim2.new(0, 300, 0, 20),
        Position = UDim2.new(0, 84, 0, 8),
        BackgroundTransparency = 1,
        Text = TitleText,
        Font = Theme.FontBold,
        TextSize = 15,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = TopBar
    })

    Create("TextLabel", {
        Size = UDim2.new(0, 300, 0, 16),
        Position = UDim2.new(0, 84, 0, 28),
        BackgroundTransparency = 1,
        Text = SubTitleText,
        Font = Theme.FontRegular,
        TextSize = 11,
        TextColor3 = Theme.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = TopBar
    })

    -- Minimize / Hide Button in TopBar
    local HideBtn = Create("TextButton", {
        Size = UDim2.new(0, 32, 0, 32),
        Position = UDim2.new(1, -44, 0.5, -16),
        BackgroundColor3 = Theme.Card,
        Text = "—",
        Font = Theme.FontBold,
        TextSize = 14,
        TextColor3 = Theme.TextPrimary,
        AutoButtonColor = false,
        Parent = TopBar
    })
    AddCorner(HideBtn, 8)
    AddStroke(HideBtn, Theme.Border, 1)

    MakeDraggable(TopBar, MainFrame)

    -- // LEFT SIDEBAR (SYSTEM SETTINGS NAVIGATION) //
    local SidebarWidth = IsMobile and 155 or 185
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, SidebarWidth, 1, -52),
        Position = UDim2.new(0, 0, 0, 52),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
        Parent = MainFrame
    })
    AddStroke(Sidebar, Theme.Border, 1)

    -- User Profile Card inside Sidebar
    local ProfileCard = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 54),
        Position = UDim2.new(0, 10, 0, 12),
        BackgroundColor3 = Theme.Card,
        Parent = Sidebar
    })
    AddCorner(ProfileCard, 10)
    AddStroke(ProfileCard, Theme.Border, 1)

    local AvatarImg = Create("ImageLabel", {
        Size = UDim2.new(0, 36, 0, 36),
        Position = UDim2.new(0, 9, 0.5, -18),
        BackgroundColor3 = Theme.Background,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150",
        Parent = ProfileCard
    })
    AddCorner(AvatarImg, 18)
    AddStroke(AvatarImg, Theme.Accent, 1.5)

    Create("TextLabel", {
        Size = UDim2.new(1, -54, 0, 18),
        Position = UDim2.new(0, 52, 0, 9),
        BackgroundTransparency = 1,
        Text = LocalPlayer.DisplayName,
        Font = Theme.FontBold,
        TextSize = 12,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = ProfileCard
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -54, 0, 15),
        Position = UDim2.new(0, 52, 0, 28),
        BackgroundTransparency = 1,
        Text = "System Administrator",
        Font = Theme.FontRegular,
        TextSize = 10,
        TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = ProfileCard
    })

    -- Tab List Container
    local TabContainer = Create("ScrollingFrame", {
        Name = "TabList",
        Size = UDim2.new(1, -16, 1, -84),
        Position = UDim2.new(0, 8, 0, 76),
        BackgroundTransparency = 1,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Sidebar
    }, {
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6)
        })
    })

    -- // RIGHT CONTENT CONTAINER //
    local ContentArea = Create("Frame", {
        Name = "ContentArea",
        Size = UDim2.new(1, -SidebarWidth, 1, -52),
        Position = UDim2.new(0, SidebarWidth, 0, 52),
        BackgroundTransparency = 1,
        Parent = MainFrame
    })

    -- // FLOATING ON-SCREEN TOGGLE BUTTON (NO KEYBOARD NEEDED) //
    local FloatingToggle = Create("Frame", {
        Name = "FloatingToggle",
        Size = UDim2.new(0, 52, 0, 52),
        Position = UDim2.new(0, 20, 0.5, -26),
        BackgroundColor3 = Theme.Sidebar,
        Visible = not LoadingEnabled,
        ZIndex = 50,
        Parent = ScreenGui
    })
    AddCorner(FloatingToggle, 26)
    local ToggleStroke = AddStroke(FloatingToggle, Theme.Accent, 2)

    local ToggleBtnIcon = Create("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "⚙️",
        TextSize = 24,
        Font = Theme.FontBold,
        TextColor3 = Theme.TextPrimary,
        Parent = FloatingToggle
    })

    local StatusDot = Create("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(1, -12, 1, -12),
        BackgroundColor3 = Theme.Success,
        Parent = FloatingToggle
    })
    AddCorner(StatusDot, 6)
    AddStroke(StatusDot, Theme.Sidebar, 2)

    local function ToggleUIState()
        WindowObj.IsOpen = not WindowObj.IsOpen
        if WindowObj.IsOpen then
            MainFrame.Visible = true
            MainFrame.Size = UDim2.new(0, MainWidth * 0.92, 0, MainHeight * 0.92)
            Tween(MainFrame, 0.25, {Size = UDim2.new(0, MainWidth, 0, MainHeight)})
            Tween(StatusDot, 0.2, {BackgroundColor3 = Theme.Success})
            Tween(ToggleStroke, 0.2, {Color = Theme.Accent})
        else
            local closeTween = Tween(MainFrame, 0.2, {Size = UDim2.new(0, MainWidth * 0.92, 0, MainHeight * 0.92)})
            Tween(StatusDot, 0.2, {BackgroundColor3 = Theme.Danger})
            Tween(ToggleStroke, 0.2, {Color = Theme.Border})
            closeTween.Completed:Connect(function()
                if not WindowObj.IsOpen then
                    MainFrame.Visible = false
                end
            end)
        end
    end

    MakeDraggable(ToggleBtnIcon, FloatingToggle, ToggleUIState)
    HideBtn.MouseButton1Click:Connect(ToggleUIState)

    -- // SYSTEM BOOT LOADING SCREEN //
    if LoadingEnabled then
        local LoaderFrame = Create("Frame", {
            Name = "SystemBootLoader",
            Size = UDim2.new(0, 420, 0, 230),
            Position = UDim2.new(0.5, -210, 0.5, -115),
            BackgroundColor3 = Theme.Background,
            ZIndex = 200,
            Parent = ScreenGui
        })
        AddCorner(LoaderFrame, 16)
        AddStroke(LoaderFrame, Theme.Accent, 1.5)

        local BootIcon = Create("TextLabel", {
            Size = UDim2.new(0, 56, 0, 56),
            Position = UDim2.new(0.5, -28, 0, 26),
            BackgroundColor3 = Theme.Card,
            Text = "⚙️",
            TextSize = 28,
            Parent = LoaderFrame
        })
        AddCorner(BootIcon, 14)
        AddStroke(BootIcon, Theme.Border, 1)

        Create("TextLabel", {
            Size = UDim2.new(1, -40, 0, 24),
            Position = UDim2.new(0, 20, 0, 94),
            BackgroundTransparency = 1,
            Text = TitleText,
            Font = Theme.FontBold,
            TextSize = 18,
            TextColor3 = Theme.TextPrimary,
            Parent = LoaderFrame
        })

        local StatusLabel = Create("TextLabel", {
            Size = UDim2.new(1, -40, 0, 18),
            Position = UDim2.new(0, 20, 0, 122),
            BackgroundTransparency = 1,
            Text = "Initializing System Kernel...",
            Font = Theme.FontRegular,
            TextSize = 12,
            TextColor3 = Theme.TextSecondary,
            Parent = LoaderFrame
        })

        local ProgressBg = Create("Frame", {
            Size = UDim2.new(1, -60, 0, 8),
            Position = UDim2.new(0, 30, 0, 160),
            BackgroundColor3 = Theme.Card,
            ClipsDescendants = true,
            Parent = LoaderFrame
        })
        AddCorner(ProgressBg, 4)

        local ProgressFill = Create("Frame", {
            Size = UDim2.new(0, 0, 1, 0),
            BackgroundColor3 = Theme.Accent,
            Parent = ProgressBg
        })
        AddCorner(ProgressFill, 4)

        local PercentLabel = Create("TextLabel", {
            Size = UDim2.new(1, -60, 0, 18),
            Position = UDim2.new(0, 30, 0, 176),
            BackgroundTransparency = 1,
            Text = "0%",
            Font = Theme.FontSemiBold,
            TextSize = 11,
            TextColor3 = Theme.Accent,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = LoaderFrame
        })

        task.spawn(function()
            local bootSteps = {
                {pct = 0.25, text = "Loading UI Modules & Themes..."},
                {pct = 0.55, text = "Configuring Touch & PC Input Drivers..."},
                {pct = 0.85, text = "Mounting System Control Panels..."},
                {pct = 1.00, text = "System Ready."}
            }

            for _, step in ipairs(bootSteps) do
                StatusLabel.Text = step.text
                PercentLabel.Text = math.floor(step.pct * 100) .. "%"
                Tween(ProgressFill, 0.35, {Size = UDim2.new(step.pct, 0, 1, 0)})
                task.wait(0.4)
            end

            task.wait(0.25)
            Tween(LoaderFrame, 0.3, {BackgroundTransparency = 1})
            for _, v in ipairs(LoaderFrame:GetDescendants()) do
                if v:IsA("TextLabel") then
                    Tween(v, 0.25, {TextTransparency = 1, BackgroundTransparency = 1})
                elseif v:IsA("Frame") then
                    Tween(v, 0.25, {BackgroundTransparency = 1})
                elseif v:IsA("UIStroke") then
                    Tween(v, 0.25, {Transparency = 1})
                end
            end
            task.wait(0.3)
            LoaderFrame:Destroy()

            MainFrame.Visible = true
            FloatingToggle.Visible = true
            MainFrame.Size = UDim2.new(0, MainWidth * 0.9, 0, MainHeight * 0.9)
            Tween(MainFrame, 0.3, {Size = UDim2.new(0, MainWidth, 0, MainHeight)})
        end)
    end

    -- // TAB CREATION METHOD //
    function WindowObj:Tab(tabName, iconText)
        tabName = tabName or "General"
        iconText = iconText or "⚡"

        local TabBtn = Create("TextButton", {
            Name = tabName .. "_Btn",
            Size = UDim2.new(1, 0, 0, 38),
            BackgroundColor3 = Theme.Card,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Parent = TabContainer
        })
        AddCorner(TabBtn, 8)

        local ActiveIndicator = Create("Frame", {
            Size = UDim2.new(0, 3, 0, 20),
            Position = UDim2.new(0, 4, 0.5, -10),
            BackgroundColor3 = Theme.Accent,
            Visible = false,
            Parent = TabBtn
        })
        AddCorner(ActiveIndicator, 2)

        local IconLbl = Create("TextLabel", {
            Size = UDim2.new(0, 24, 0, 24),
            Position = UDim2.new(0, 12, 0.5, -12),
            BackgroundTransparency = 1,
            Text = iconText,
            TextSize = 15,
            Font = Theme.FontRegular,
            TextColor3 = Theme.TextSecondary,
            Parent = TabBtn
        })

        local TitleLbl = Create("TextLabel", {
            Size = UDim2.new(1, -44, 1, 0),
            Position = UDim2.new(0, 40, 0, 0),
            BackgroundTransparency = 1,
            Text = tabName,
            Font = Theme.FontSemiBold,
            TextSize = 13,
            TextColor3 = Theme.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = TabBtn
        })

        local TabPage = Create("ScrollingFrame", {
            Name = tabName .. "_Page",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            Parent = ContentArea
        }, {
            Create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 10)
            })
        })
        AddPadding(TabPage, 14, 18, 16, 16)

        local TabObj = {
            Button = TabBtn,
            Page = TabPage,
            Indicator = ActiveIndicator,
            Title = TitleLbl,
            Icon = IconLbl
        }

        local function SelectTab()
            for _, t in ipairs(WindowObj.Tabs) do
                t.Page.Visible = false
                t.Indicator.Visible = false
                Tween(t.Button, 0.2, {BackgroundTransparency = 1})
                Tween(t.Title, 0.2, {TextColor3 = Theme.TextSecondary})
                Tween(t.Icon, 0.2, {TextColor3 = Theme.TextSecondary})
            end
            TabPage.Visible = true
            ActiveIndicator.Visible = true
            Tween(TabBtn, 0.2, {BackgroundTransparency = 0, BackgroundColor3 = Theme.Card})
            Tween(TitleLbl, 0.2, {TextColor3 = Theme.TextPrimary})
            Tween(IconLbl, 0.2, {TextColor3 = Theme.Accent})
            WindowObj.ActiveTab = TabObj
        end

        TabBtn.MouseButton1Click:Connect(SelectTab)
        table.insert(WindowObj.Tabs, TabObj)

        if #WindowObj.Tabs == 1 then
            SelectTab()
        end

        -- // ==========================================
        -- // UI ELEMENTS INSIDE TAB
        -- // ==========================================

        -- 1. SECTION HEADER
        function TabObj:Section(sectionTitle)
            local SecFrame = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                Parent = TabPage
            })

            Create("TextLabel", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = string.upper(sectionTitle or "SECTION"),
                Font = Theme.FontBold,
                TextSize = 11,
                TextColor3 = Theme.Accent,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = SecFrame
            })

            Create("Frame", {
                Size = UDim2.new(1, 0, 0, 1),
                Position = UDim2.new(0, 0, 1, -2),
                BackgroundColor3 = Theme.Border,
                BorderSizePixel = 0,
                Parent = SecFrame
            })
        end

        -- 2. TOGGLE SWITCH (IOS / SYSTEM SETTINGS STYLE)
        function TabObj:Toggle(opts)
            opts = opts or {}
            local tName = opts.Name or "Toggle Option"
            local tDesc = opts.Description
            local state = opts.Default or false
            local callback = opts.Callback or function() end

            local height = tDesc and 56 or 44
            local Card = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, height),
                BackgroundColor3 = Theme.Card,
                Text = "",
                AutoButtonColor = false,
                Parent = TabPage
            })
            AddCorner(Card, 10)
            AddStroke(Card, Theme.Border, 1)

            Create("TextLabel", {
                Size = UDim2.new(1, -74, 0, 20),
                Position = UDim2.new(0, 14, 0, tDesc and 8 or 12),
                BackgroundTransparency = 1,
                Text = tName,
                Font = Theme.FontSemiBold,
                TextSize = 13,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Card
            })

            if tDesc then
                Create("TextLabel", {
                    Size = UDim2.new(1, -74, 0, 16),
                    Position = UDim2.new(0, 14, 0, 30),
                    BackgroundTransparency = 1,
                    Text = tDesc,
                    Font = Theme.FontRegular,
                    TextSize = 11,
                    TextColor3 = Theme.TextSecondary,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Card
                })
            end

            local SwitchBg = Create("Frame", {
                Size = UDim2.new(0, 44, 0, 24),
                Position = UDim2.new(1, -58, 0.5, -12),
                BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff,
                Parent = Card
            })
            AddCorner(SwitchBg, 12)

            local Knob = Create("Frame", {
                Size = UDim2.new(0, 18, 0, 18),
                Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Parent = SwitchBg
            })
            AddCorner(Knob, 9)

            local ToggleController = {}
            function ToggleController:Set(newState)
                state = newState
                Tween(SwitchBg, 0.2, {BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff})
                Tween(Knob, 0.2, {Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)})
                task.spawn(callback, state)
            end

            Card.MouseButton1Click:Connect(function()
                ToggleController:Set(not state)
            end)

            if state then
                task.spawn(callback, state)
            end

            return ToggleController
        end

        -- 3. BUTTON
        function TabObj:Button(opts)
            opts = opts or {}
            local bName = opts.Name or "Action Button"
            local bDesc = opts.Description
            local callback = opts.Callback or function() end

            local height = bDesc and 56 or 44
            local Card = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, height),
                BackgroundColor3 = Theme.Card,
                Text = "",
                AutoButtonColor = false,
                Parent = TabPage
            })
            AddCorner(Card, 10)
            AddStroke(Card, Theme.Border, 1)

            Create("TextLabel", {
                Size = UDim2.new(1, -80, 0, 20),
                Position = UDim2.new(0, 14, 0, bDesc and 8 or 12),
                BackgroundTransparency = 1,
                Text = bName,
                Font = Theme.FontSemiBold,
                TextSize = 13,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Card
            })

            if bDesc then
                Create("TextLabel", {
                    Size = UDim2.new(1, -80, 0, 16),
                    Position = UDim2.new(0, 14, 0, 30),
                    BackgroundTransparency = 1,
                    Text = bDesc,
                    Font = Theme.FontRegular,
                    TextSize = 11,
                    TextColor3 = Theme.TextSecondary,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Card
                })
            end

            local Badge = Create("Frame", {
                Size = UDim2.new(0, 58, 0, 24),
                Position = UDim2.new(1, -70, 0.5, -12),
                BackgroundColor3 = Theme.Accent,
                Parent = Card
            })
            AddCorner(Badge, 6)

            Create("TextLabel", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = "RUN",
                Font = Theme.FontBold,
                TextSize = 11,
                TextColor3 = Color3.fromRGB(255, 255, 255),
                Parent = Badge
            })

            Card.MouseButton1Click:Connect(function()
                Tween(Card, 0.1, {BackgroundColor3 = Theme.CardHover})
                Tween(Badge, 0.1, {BackgroundColor3 = Theme.AccentDark})
                task.delay(0.15, function()
                    Tween(Card, 0.15, {BackgroundColor3 = Theme.Card})
                    Tween(Badge, 0.15, {BackgroundColor3 = Theme.Accent})
                end)
                task.spawn(callback)
            end)
        end

        -- 4. SLIDER (PC & MOBILE TOUCH COMPATIBLE)
        function TabObj:Slider(opts)
            opts = opts or {}
            local sName = opts.Name or "Slider"
            local min = opts.Min or 0
            local max = opts.Max or 100
            local default = math.clamp(opts.Default or min, min, max)
            local increment = opts.Increment or 1
            local suffix = opts.Suffix or ""
            local callback = opts.Callback or function() end

            local Card = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 62),
                BackgroundColor3 = Theme.Card,
                Parent = TabPage
            })
            AddCorner(Card, 10)
            AddStroke(Card, Theme.Border, 1)

            Create("TextLabel", {
                Size = UDim2.new(1, -90, 0, 20),
                Position = UDim2.new(0, 14, 0, 10),
                BackgroundTransparency = 1,
                Text = sName,
                Font = Theme.FontSemiBold,
                TextSize = 13,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Card
            })

            local ValueLbl = Create("TextLabel", {
                Size = UDim2.new(0, 75, 0, 20),
                Position = UDim2.new(1, -89, 0, 10),
                BackgroundTransparency = 1,
                Text = tostring(default) .. suffix,
                Font = Theme.FontBold,
                TextSize = 13,
                TextColor3 = Theme.Accent,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = Card
            })

            local Track = Create("TextButton", {
                Size = UDim2.new(1, -28, 0, 8),
                Position = UDim2.new(0, 14, 0, 40),
                BackgroundColor3 = Theme.ToggleOff,
                Text = "",
                AutoButtonColor = false,
                Parent = Card
            })
            AddCorner(Track, 4)

            local initPercent = (default - min) / (max - min)
            local Fill = Create("Frame", {
                Size = UDim2.new(initPercent, 0, 1, 0),
                BackgroundColor3 = Theme.Accent,
                Parent = Track
            })
            AddCorner(Fill, 4)

            local Thumb = Create("Frame", {
                Size = UDim2.new(0, 16, 0, 16),
                Position = UDim2.new(initPercent, -8, 0.5, -8),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Parent = Track
            })
            AddCorner(Thumb, 8)
            AddStroke(Thumb, Theme.Accent, 2)

            local SliderCtrl = {}
            local dragging = false

            local function RoundValue(val)
                local mult = 1 / increment
                return math.floor(val * mult + 0.5) / mult
            end

            function SliderCtrl:Set(val)
                val = math.clamp(RoundValue(val), min, max)
                local pct = (val - min) / (max - min)
                ValueLbl.Text = tostring(val) .. suffix
                Fill.Size = UDim2.new(pct, 0, 1, 0)
                Thumb.Position = UDim2.new(pct, -8, 0.5, -8)
                task.spawn(callback, val)
            end

            local function UpdateFromInput(input)
                local relX = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
                local rawVal = min + (max - min) * relX
                SliderCtrl:Set(rawVal)
            end

            Track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    UpdateFromInput(input)
                end
            end)

            UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    UpdateFromInput(input)
                end
            end)

            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)

            task.spawn(callback, default)
            return SliderCtrl
        end

        -- 5. DROPDOWN (SINGLE SELECT)
        function TabObj:Dropdown(opts)
            opts = opts or {}
            local dName = opts.Name or "Dropdown"
            local items = opts.Options or {}
            local selected = opts.Default or items[1] or "None"
            local callback = opts.Callback or function() end
            local opened = false

            local Card = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 44),
                BackgroundColor3 = Theme.Card,
                ClipsDescendants = true,
                Parent = TabPage
            })
            AddCorner(Card, 10)
            AddStroke(Card, Theme.Border, 1)

            local HeaderBtn = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 44),
                BackgroundTransparency = 1,
                Text = "",
                Parent = Card
            })

            Create("TextLabel", {
                Size = UDim2.new(0.5, 0, 1, 0),
                Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1,
                Text = dName,
                Font = Theme.FontSemiBold,
                TextSize = 13,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = HeaderBtn
            })

            local SelectedLbl = Create("TextLabel", {
                Size = UDim2.new(0.5, -38, 1, 0),
                Position = UDim2.new(0.5, 0, 0, 0),
                BackgroundTransparency = 1,
                Text = tostring(selected),
                Font = Theme.FontRegular,
                TextSize = 12,
                TextColor3 = Theme.Accent,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = HeaderBtn
            })

            local ArrowLbl = Create("TextLabel", {
                Size = UDim2.new(0, 20, 1, 0),
                Position = UDim2.new(1, -28, 0, 0),
                BackgroundTransparency = 1,
                Text = "▼",
                Font = Theme.FontBold,
                TextSize = 10,
                TextColor3 = Theme.TextSecondary,
                Parent = HeaderBtn
            })

            local OptionList = Create("Frame", {
                Size = UDim2.new(1, -20, 0, 0),
                Position = UDim2.new(0, 10, 0, 48),
                BackgroundTransparency = 1,
                Parent = Card
            }, {
                Create("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 4)
                })
            })

            local DropCtrl = {}

            local function RefreshItems(newList)
                items = newList or items
                for _, child in ipairs(OptionList:GetChildren()) do
                    if child:IsA("TextButton") then
                        child:Destroy()
                    end
                end

                for _, opt in ipairs(items) do
                    local OptBtn = Create("TextButton", {
                        Size = UDim2.new(1, 0, 0, 32),
                        BackgroundColor3 = (opt == selected) and Theme.Accent or Theme.Background,
                        Text = "  " .. tostring(opt),
                        Font = Theme.FontSemiBold,
                        TextSize = 12,
                        TextColor3 = (opt == selected) and Color3.fromRGB(255, 255, 255) or Theme.TextSecondary,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        AutoButtonColor = false,
                        Parent = OptionList
                    })
                    AddCorner(OptBtn, 6)

                    OptBtn.MouseButton1Click:Connect(function()
                        selected = opt
                        SelectedLbl.Text = tostring(selected)
                        RefreshItems(items)
                        opened = false
                        Tween(Card, 0.2, {Size = UDim2.new(1, 0, 0, 44)})
                        ArrowLbl.Text = "▼"
                        task.spawn(callback, selected)
                    end)
                end
            end

            RefreshItems(items)

            HeaderBtn.MouseButton1Click:Connect(function()
                opened = not opened
                local totalHeight = 54 + (#items * 36)
                Tween(Card, 0.25, {Size = UDim2.new(1, 0, 0, opened and totalHeight or 44)})
                ArrowLbl.Text = opened and "▲" or "▼"
            end)

            function DropCtrl:Refresh(newItems, defaultOpt)
                if defaultOpt then
                    selected = defaultOpt
                    SelectedLbl.Text = tostring(selected)
                end
                RefreshItems(newItems)
            end

            task.spawn(callback, selected)
            return DropCtrl
        end

        -- 6. MULTI-DROPDOWN (MULTIPLE SELECTION)
        function TabObj:MultiDropdown(opts)
            opts = opts or {}
            local mdName = opts.Name or "Multi Dropdown"
            local items = opts.Options or {}
            local selectedTable = {}
            if opts.Default then
                for _, v in ipairs(opts.Default) do
                    selectedTable[v] = true
                end
            end
            local callback = opts.Callback or function() end
            local opened = false

            local function GetSelectedArray()
                local arr = {}
                for _, item in ipairs(items) do
                    if selectedTable[item] then
                        table.insert(arr, item)
                    end
                end
                return arr
            end

            local function GetDisplayString()
                local arr = GetSelectedArray()
                if #arr == 0 then return "None" end
                if #arr <= 2 then return table.concat(arr, ", ") end
                return #arr .. " Selected"
            end

            local Card = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 44),
                BackgroundColor3 = Theme.Card,
                ClipsDescendants = true,
                Parent = TabPage
            })
            AddCorner(Card, 10)
            AddStroke(Card, Theme.Border, 1)

            local HeaderBtn = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 44),
                BackgroundTransparency = 1,
                Text = "",
                Parent = Card
            })

            Create("TextLabel", {
                Size = UDim2.new(0.5, 0, 1, 0),
                Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1,
                Text = mdName,
                Font = Theme.FontSemiBold,
                TextSize = 13,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = HeaderBtn
            })

            local SelectedLbl = Create("TextLabel", {
                Size = UDim2.new(0.5, -38, 1, 0),
                Position = UDim2.new(0.5, 0, 0, 0),
                BackgroundTransparency = 1,
                Text = GetDisplayString(),
                Font = Theme.FontRegular,
                TextSize = 12,
                TextColor3 = Theme.Accent,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = HeaderBtn
            })

            local ArrowLbl = Create("TextLabel", {
                Size = UDim2.new(0, 20, 1, 0),
                Position = UDim2.new(1, -28, 0, 0),
                BackgroundTransparency = 1,
                Text = "▼",
                Font = Theme.FontBold,
                TextSize = 10,
                TextColor3 = Theme.TextSecondary,
                Parent = HeaderBtn
            })

            local OptionList = Create("Frame", {
                Size = UDim2.new(1, -20, 0, 0),
                Position = UDim2.new(0, 10, 0, 48),
                BackgroundTransparency = 1,
                Parent = Card
            }, {
                Create("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 4)
                })
            })

            local function BuildOptions()
                for _, child in ipairs(OptionList:GetChildren()) do
                    if child:IsA("TextButton") then
                        child:Destroy()
                    end
                end

                for _, opt in ipairs(items) do
                    local isSel = selectedTable[opt] == true
                    local OptBtn = Create("TextButton", {
                        Size = UDim2.new(1, 0, 0, 32),
                        BackgroundColor3 = isSel and Theme.AccentDark or Theme.Background,
                        Text = (isSel and "  ✓  " or "  ○  ") .. tostring(opt),
                        Font = Theme.FontSemiBold,
                        TextSize = 12,
                        TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Theme.TextSecondary,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        AutoButtonColor = false,
                        Parent = OptionList
                    })
                    AddCorner(OptBtn, 6)

                    OptBtn.MouseButton1Click:Connect(function()
                        selectedTable[opt] = not selectedTable[opt]
                        SelectedLbl.Text = GetDisplayString()
                        BuildOptions()
                        task.spawn(callback, GetSelectedArray())
                    end)
                end
            end

            BuildOptions()

            HeaderBtn.MouseButton1Click:Connect(function()
                opened = not opened
                local totalHeight = 54 + (#items * 36)
                Tween(Card, 0.25, {Size = UDim2.new(1, 0, 0, opened and totalHeight or 44)})
                ArrowLbl.Text = opened and "▲" or "▼"
            end)

            task.spawn(callback, GetSelectedArray())
        end

        -- 7. TEXTBOX INPUT
        function TabObj:Textbox(opts)
            opts = opts or {}
            local tbName = opts.Name or "Input Field"
            local placeholder = opts.Placeholder or "Enter value..."
            local clearOnFocus = opts.ClearOnFocus or false
            local callback = opts.Callback or function() end

            local Card = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 48),
                BackgroundColor3 = Theme.Card,
                Parent = TabPage
            })
            AddCorner(Card, 10)
            AddStroke(Card, Theme.Border, 1)

            Create("TextLabel", {
                Size = UDim2.new(0.45, 0, 1, 0),
                Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1,
                Text = tbName,
                Font = Theme.FontSemiBold,
                TextSize = 13,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Card
            })

            local BoxContainer = Create("Frame", {
                Size = UDim2.new(0.5, -14, 0, 30),
                Position = UDim2.new(0.5, 0, 0.5, -15),
                BackgroundColor3 = Theme.Background,
                Parent = Card
            })
            AddCorner(BoxContainer, 6)
            local BoxStroke = AddStroke(BoxContainer, Theme.Border, 1)

            local InputBox = Create("TextBox", {
                Size = UDim2.new(1, -16, 1, 0),
                Position = UDim2.new(0, 8, 0, 0),
                BackgroundTransparency = 1,
                Text = opts.Default or "",
                PlaceholderText = placeholder,
                PlaceholderColor3 = Theme.TextMuted,
                Font = Theme.FontRegular,
                TextSize = 12,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = clearOnFocus,
                Parent = BoxContainer
            })

            InputBox.Focused:Connect(function()
                Tween(BoxStroke, 0.2, {Color = Theme.Accent})
            end)

            InputBox.FocusLost:Connect(function(enterPressed)
                Tween(BoxStroke, 0.2, {Color = Theme.Border})
                task.spawn(callback, InputBox.Text, enterPressed)
            end)
        end

        return TabObj
    end

    return WindowObj
end

return Library


--[[
    ====================================================================================
    CÁCH KẾT NỐI API QUA LINK RAW (VÍ DỤ SỬ DỤNG CHO SCRIPT CỦA MÀY)
    Upload toàn bộ code phía trên lên GitHub Raw / Pastebin rồi gọi như sau:
    ====================================================================================

    
    
