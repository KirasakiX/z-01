-- ==================== Z-01 HUB v1.65 (FINAL FIX) ====================
-- Fix: UTF-8 encoding, Status bar update, New Year Event logic

local Z01 = {CONFIG={}, Services={}, Helpers={}, Colors={}, UI={}, State={}}

-- ==================== BLOCK 1: CONFIG & SERVICES ====================
do
    local function resolveBG(val, fileName)
        if type(val) ~= "string" and type(val) ~= "number" then return "" end
        local s = tostring(val):match("^%s*(.-)%s*$")
        if s == "" then return "" end
        if s:find("rbxassetid://", 1, true) or s:find("rbxasset://", 1, true) then return s end
        if s:find("^https?://") then
            if type(writefile) ~= "function" or type(getcustomasset) ~= "function" then return "" end
            local targetFile = (type(fileName) == "string") and fileName:match("^%s*(.-)%s*$") or "z01_bg.png"
            if targetFile == "" then targetFile = "z01_bg.png" end
            local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (type(http) == "table" and type(http.request) == "function" and http.request)
            local body = nil
            if req then
                local ok, res = pcall(req, {Url=s, Method="GET", Headers={["User-Agent"]="Roblox/WinInet"}})
                if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" and #res.Body > 0 then body = res.Body end
            end
            if not body then pcall(function() body = game:HttpGet(s) end) end
            if not body or #body == 0 then return "" end
            if not pcall(writefile, targetFile, body) then return "" end
            local okAsset, asset = pcall(getcustomasset, targetFile)
            if okAsset and type(asset) == "string" and asset ~= "" then return asset end
            return ""
        end
        local digits = s:match("%d+")
        return digits and ("rbxassetid://" .. digits) or ""
    end

    local OVERRIDE = (type(getgenv) == "function" and type(getgenv()) == "table" and getgenv().Z01_CONFIG_OVERRIDE) or {}
    if type(OVERRIDE) ~= "table" then OVERRIDE = {} end

    Z01.CONFIG = {
        SCRIPT_NAME = "Z-01 HUB", SCRIPT_TAG = "PREMIUM", SCRIPT_VERSION = "v1.65",
        TOGGLE_OFF_TEXT = "AUTO TICKETS : OFF", TOGGLE_ON_TEXT = "AUTO TICKETS : ON",
        ANTILAG_OFF_TEXT = "ANTI LAG : OFF", ANTILAG_ON_TEXT = "ANTI LAG : ON",
        VISION_OFF_TEXT = "CLEAR VISION : OFF", VISION_ON_TEXT = "CLEAR VISION : ON",
        ESP_OFF_TEXT = "ESP PLAYER / NEXTBOT : OFF", ESP_ON_TEXT = "ESP PLAYER / NEXTBOT : ON",
        TIMER_OFF_TEXT = "TIMER : OFF", TIMER_ON_TEXT = "TIMER : ON",
        HOP_BTN_TEXT = "Hop Server", DISCORD_BTN_TEXT = "DISCORD",
        DISCORD_INVITE = "https://discord.gg/jGYuauywVy",
        BG_IMAGE_ID = resolveBG(OVERRIDE.BG_IMAGE_ID or OVERRIDE.UI_IMAGE_ID or OVERRIDE.BG_ID or "", OVERRIDE.BG_IMAGE_FILE),
        BG_IMAGE_TRANSPARENCY = tonumber(OVERRIDE.BG_IMAGE_TRANSPARENCY) or 0.35,
        RAIL_COLOR_OVERRIDE = OVERRIDE.RAIL_COLOR or OVERRIDE.BAR_COLOR or OVERRIDE.RAIL_COLOR3,
        UI_NAME = "AutoTicketsUI", BASE_FOLDER_NAME = "Z01_SafeZone",
        ESP_TAG_NAME = "Z01_ESP_Tag", ESP_HL_NAME = "Z01_ESP_Highlight",
        BASE_Y = 950, BASE_COUNT = 6, BASE_RING_RADIUS = 140,
        BASE_SIZE = Vector3.new(24, 2.5, 24), BASE_TWEEN_SPEED = 120,
        CHAR_OFFSET_Y = 4.2, TARGET_WALKSPEED = 30,
        TICKET_SAFE_MIN_DIST = 45, FARM_DANGER_RADIUS = 38,
        TARGET_COOLDOWN_SEC = 4.0, TICKET_MAX_WAIT = 2.2,
        TICKET_STEP_WAIT = 0.02, TICKET_HOLD_PULSE = 0.02,
        TICKET_TELE_OFFSET_Y = 0.4, RETURN_BASE_AFTER_TICKET = false,
        BALL_COOLDOWN_SEC = 2.5, GIFT_SPAM_DURATION = 3.0,
        CAM_LOCK_ENABLED = true, CAM_LOCK_LERP = 0.36, CAM_HEIGHT_OFFSET = 1.6,
        ELF_SPAWN_DELAY = 0.45, ELF_TWEEN_SPEED = 720,
        ELF_MAX_TRY_SECONDS = 4.5, ELF_WASD_PULSE_HOLD = 0.05,
        ELF_WASD_PULSE_GAP = 0.02, ELF_JUMP_INTERVAL = 0.22,
        ELF_CROUCH_HOLD = 0.08, ROUND_DURATION = 180,
        AUTO_RESPAWN = true, RESPAWN_CHECK_INTERVAL = 0.25,
        RESPAWN_COOLDOWN = 0.6, IDLE_CHECK_WAIT = 0.03,
        STATS_UPDATE_INTERVAL = 0.5, ANTI_AFK_INTERVAL = 1200,
        NEW_YEAR_TELE_Y = 100,
    }

    Z01.Services = {
        Players = game:GetService("Players"),
        RunService = game:GetService("RunService"),
        Stats = game:GetService("Stats"),
        HttpService = game:GetService("HttpService"),
        TeleportService = game:GetService("TeleportService"),
        VirtualUser = game:GetService("VirtualUser"),
        TweenService = game:GetService("TweenService"),
        Lighting = game:GetService("Lighting"),
        Workspace = game:GetService("Workspace"),
        ReplicatedStorage = game:GetService("ReplicatedStorage"),
        CoreGui = game:GetService("CoreGui"),
    }

    local function safeGetGuiParent()
        if type(gethui) == "function" then
            local ok, res = pcall(gethui)
            if ok and res then return res end
        end
        local okCore, core = pcall(function() return Z01.Services.CoreGui end)
        if okCore and core then return core end
        return Z01.Services.Players.LocalPlayer and Z01.Services.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
    end

    local VirtualInputManager = nil
    pcall(function() VirtualInputManager = game:GetService("VirtualInputManager") end)

    Z01.Services.VirtualInputManager = VirtualInputManager
    Z01.Services.LocalPlayer = Z01.Services.Players.LocalPlayer
    Z01.Services.PlayerGui = Z01.Services.LocalPlayer:WaitForChild("PlayerGui")
    Z01.Services.safeGetGuiParent = safeGetGuiParent

    local function z01_toColor3(val, fallback)
        if typeof and typeof(val) == "Color3" then return val end
        if type(val) == "table" then
            local r = tonumber(val.R or val.r or val[1]) or 130
            local g = tonumber(val.G or val.g or val[2]) or 232
            local b = tonumber(val.B or val.b or val[3]) or 255
            if r <= 1 and g <= 1 and b <= 1 then return Color3.new(r, g, b) end
            return Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
        end
        if type(val) == "string" then
            local hex = val:gsub("#", "")
            if #hex == 6 and hex:match("^%x+$") then
                return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
            end
        end
        return fallback
    end

    local function colorToHex(c)
        return string.format("#%02X%02X%02X", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
    end

    Z01.Helpers = {z01_toColor3 = z01_toColor3, colorToHex = colorToHex}

    Z01.Colors = {
        C_BG = Color3.fromRGB(11, 15, 24), C_PANEL = Color3.fromRGB(19, 25, 38),
        C_PANEL_DARK = Color3.fromRGB(15, 20, 31), C_GOLD = Color3.fromRGB(255, 214, 96),
        C_GOLD_FILL = Color3.fromRGB(82, 62, 18), C_ICE = Color3.fromRGB(130, 232, 255),
        C_ICE_FILL = Color3.fromRGB(24, 62, 82), C_GRAY_STATUS = Color3.fromRGB(235, 238, 245),
        C_DISCORD_BG = Color3.fromRGB(78, 92, 204), C_DISCORD_BORDER = Color3.fromRGB(138, 154, 230),
        C_SNOW = Color3.fromRGB(245, 250, 255), C_SUB = Color3.fromRGB(255, 255, 255),
        C_VER = Color3.fromRGB(112, 128, 152),
        C_RAIL = z01_toColor3(Z01.CONFIG.RAIL_COLOR_OVERRIDE, Color3.fromRGB(130, 232, 255)),
    }
end

-- ==================== BLOCK 2: UI CREATION ====================
do
    local CONFIG = Z01.CONFIG
    local Services = Z01.Services
    local Colors = Z01.Colors
    local Helpers = Z01.Helpers
    local PlayerGui = Services.PlayerGui
    local TweenService = Services.TweenService

    local function clearESP()
        for _, obj in ipairs(Services.Workspace:GetDescendants()) do
            if obj.Name == CONFIG.ESP_TAG_NAME or obj.Name == CONFIG.ESP_HL_NAME then
                pcall(function() obj:Destroy() end)
            end
        end
    end

    for _, oldName in ipairs({"AutoTicketsUI", CONFIG.UI_NAME}) do
        local g = PlayerGui:FindFirstChild(oldName)
        if g then pcall(function() g:Destroy() end) end
    end

    pcall(function()
        for _, container in ipairs({Services.safeGetGuiParent(), Services.CoreGui, PlayerGui}) do
            if container then
                for _, oldName in ipairs({"Z01_AutoRespawnUI", "EvadeMiniTimer"}) do
                    local oldGui = container:FindFirstChild(oldName)
                    if oldGui then pcall(function() oldGui:Destroy() end) end
                end
            end
        end
    end)

    for _, oldFolder in ipairs({"VelaSkyBases", "VelaUndergroundBase", "VelaSquareBase", CONFIG.BASE_FOLDER_NAME}) do
        local f = Services.Workspace:FindFirstChild(oldFolder) or (Services.Workspace.CurrentCamera and Services.Workspace.CurrentCamera:FindFirstChild(oldFolder))
        if f then pcall(function() f:Destroy() end) end
    end
    clearESP()

    local genv = (type(getgenv) == "function" and type(getgenv()) == "table") and getgenv() or nil
    Z01.genv = genv

    if genv then
        for _, key in ipairs({"VelaAntiAfkConn", "Z01_ESP_Conn", "Z01_Speed_Conn", "Z01_CamLock_Conn"}) do
            if genv[key] then pcall(function() genv[key]:Disconnect() end); genv[key] = nil end
        end
        if genv.Z01_AutoRespawnThread then pcall(function() task.cancel(genv.Z01_AutoRespawnThread) end); genv.Z01_AutoRespawnThread = nil end
        genv.VelaAntiAfkConn = Services.LocalPlayer.Idled:Connect(function()
            pcall(function() Services.VirtualUser:CaptureController(); Services.VirtualUser:ClickButton2(Vector2.new()) end)
        end)
    else
        Services.LocalPlayer.Idled:Connect(function()
            pcall(function() Services.VirtualUser:CaptureController(); Services.VirtualUser:ClickButton2(Vector2.new()) end)
        end)
    end

    local HOME_POS = UDim2.new(0, 16, 0, 82)
    local EXPANDED_SIZE = UDim2.new(0, 296, 0, 314)
    local COLLAPSED_SIZE = UDim2.new(0, 286, 0, 42)

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = CONFIG.UI_NAME; ScreenGui.ResetOnSpawn = false; ScreenGui.IgnoreGuiInset = true
    ScreenGui.AutoLocalize = false; ScreenGui.DisplayOrder = 999; ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = PlayerGui

    local Card = Instance.new("Frame"); Card.Name = "MainCard"; Card.AnchorPoint = Vector2.new(0, 0)
    Card.Position = UDim2.new(0, -340, 0, HOME_POS.Y.Offset); Card.Size = EXPANDED_SIZE
    Card.BackgroundColor3 = Colors.C_BG; Card.BackgroundTransparency = CONFIG.BG_IMAGE_ID ~= "" and 0.25 or 0.04
    Card.BorderSizePixel = 0; Card.ClipsDescendants = true; Card.ZIndex = 10; Card.Parent = ScreenGui

    local CardCorner = Instance.new("UICorner"); CardCorner.CornerRadius = UDim.new(0, 14); CardCorner.Parent = Card
    local CardStroke = Instance.new("UIStroke"); CardStroke.Thickness = 1.5; CardStroke.Transparency = 0.15; CardStroke.Color = Colors.C_RAIL; CardStroke.Parent = Card

    local CardBgImage = Instance.new("ImageLabel"); CardBgImage.Name = "CustomBackground"
    CardBgImage.Size = UDim2.new(1, 0, 1, 0); CardBgImage.BackgroundTransparency = 1; CardBgImage.Image = CONFIG.BG_IMAGE_ID
    CardBgImage.ImageTransparency = CONFIG.BG_IMAGE_TRANSPARENCY; CardBgImage.ScaleType = Enum.ScaleType.Crop
    CardBgImage.Visible = CONFIG.BG_IMAGE_ID ~= ""; CardBgImage.ZIndex = 11; CardBgImage.Parent = Card
    Instance.new("UICorner", CardBgImage).CornerRadius = UDim.new(0, 14)

    local Rail = Instance.new("Frame"); Rail.Name = "LeftRail"; Rail.Size = UDim2.new(0, 4, 1, -14)
    Rail.Position = UDim2.new(0, 9, 0, 7); Rail.BackgroundColor3 = Colors.C_RAIL; Rail.BorderSizePixel = 0; Rail.ZIndex = 14; Rail.Parent = Card
    Instance.new("UICorner", Rail).CornerRadius = UDim.new(1, 0)

    local HeaderBg = Instance.new("Frame"); HeaderBg.Name = "HubTitleBackground"
    HeaderBg.Position = UDim2.new(0, 16, 0, 4); HeaderBg.Size = UDim2.new(1, -20, 0, 34)
    HeaderBg.BackgroundColor3 = Colors.C_BG; HeaderBg.BackgroundTransparency = 0; HeaderBg.BorderSizePixel = 0; HeaderBg.ZIndex = 13; HeaderBg.Parent = Card
    Instance.new("UICorner", HeaderBg).CornerRadius = UDim.new(0, 10)

    local Header = Instance.new("Frame"); Header.Name = "Header"
    Header.Position = UDim2.new(0, 19, 0, 6); Header.Size = UDim2.new(1, -26, 0, 30)
    Header.BackgroundTransparency = 1; Header.ZIndex = 14; Header.Parent = Card

    local HeaderLeft = Instance.new("Frame"); HeaderLeft.Name = "HeaderLeft"
    HeaderLeft.Position = UDim2.new(0, 0, 0, 0); HeaderLeft.Size = UDim2.new(1, -116, 1, 0)
    HeaderLeft.BackgroundTransparency = 1; HeaderLeft.ClipsDescendants = true; HeaderLeft.ZIndex = 14; HeaderLeft.Parent = Header
    local HeaderLeftLayout = Instance.new("UIListLayout"); HeaderLeftLayout.FillDirection = Enum.FillDirection.Horizontal
    HeaderLeftLayout.VerticalAlignment = Enum.VerticalAlignment.Center; HeaderLeftLayout.SortOrder = Enum.SortOrder.LayoutOrder
    HeaderLeftLayout.Padding = UDim.new(0, 5); HeaderLeftLayout.Parent = HeaderLeft

    local TitleLbl = Instance.new("TextLabel"); TitleLbl.Name = "TitleLbl"; TitleLbl.LayoutOrder = 1
    TitleLbl.AutomaticSize = Enum.AutomaticSize.X; TitleLbl.Size = UDim2.new(0, 0, 1, 0); TitleLbl.BackgroundTransparency = 1
    TitleLbl.Text = CONFIG.SCRIPT_NAME; TitleLbl.Font = Enum.Font.GothamBlack; TitleLbl.TextSize = 14
    TitleLbl.TextColor3 = Colors.C_SNOW; TitleLbl.TextXAlignment = Enum.TextXAlignment.Left; TitleLbl.ZIndex = 15; TitleLbl.Parent = HeaderLeft

    local VersionLbl = Instance.new("TextLabel"); VersionLbl.Name = "VersionLbl"; VersionLbl.LayoutOrder = 2
    VersionLbl.AutomaticSize = Enum.AutomaticSize.X; VersionLbl.Size = UDim2.new(0, 0, 1, 0); VersionLbl.BackgroundTransparency = 1
    VersionLbl.Text = CONFIG.SCRIPT_VERSION; VersionLbl.Font = Enum.Font.GothamMedium; VersionLbl.TextSize = 9.5
    VersionLbl.TextColor3 = Colors.C_VER; VersionLbl.TextXAlignment = Enum.TextXAlignment.Left; VersionLbl.ZIndex = 15; VersionLbl.Parent = HeaderLeft

    local TagPill = Instance.new("Frame"); TagPill.Name = "PremiumPill"; TagPill.LayoutOrder = 3
    TagPill.Size = UDim2.new(0, 50, 0, 18); TagPill.BackgroundColor3 = Colors.C_GOLD_FILL; TagPill.BorderSizePixel = 0; TagPill.ZIndex = 15; TagPill.Parent = HeaderLeft
    Instance.new("UICorner", TagPill).CornerRadius = UDim.new(0, 6)
    local TagStroke = Instance.new("UIStroke"); TagStroke.Color = Colors.C_GOLD; TagStroke.Thickness = 1; TagStroke.Transparency = 0.25; TagStroke.Parent = TagPill
    local TagText = Instance.new("TextLabel"); TagText.Size = UDim2.new(1, 0, 1, 0); TagText.BackgroundTransparency = 1
    TagText.Text = CONFIG.SCRIPT_TAG; TagText.Font = Enum.Font.GothamBold; TagText.TextSize = 8; TagText.TextColor3 = Colors.C_GOLD; TagText.ZIndex = 16; TagText.Parent = TagPill

    local HeaderRight = Instance.new("Frame"); HeaderRight.Name = "HeaderRight"; HeaderRight.AnchorPoint = Vector2.new(1, 0.5)
    HeaderRight.Position = UDim2.new(1, 0, 0.5, 0); HeaderRight.Size = UDim2.new(0, 112, 1, 0)
    HeaderRight.BackgroundTransparency = 1; HeaderRight.ZIndex = 16; HeaderRight.Parent = Header
    local HeaderRightLayout = Instance.new("UIListLayout"); HeaderRightLayout.FillDirection = Enum.FillDirection.Horizontal
    HeaderRightLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right; HeaderRightLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    HeaderRightLayout.SortOrder = Enum.SortOrder.LayoutOrder; HeaderRightLayout.Padding = UDim.new(0, 6); HeaderRightLayout.Parent = HeaderRight

    local TopDiscordBtn = Instance.new("TextButton"); TopDiscordBtn.Name = "TopDiscordBtn"; TopDiscordBtn.LayoutOrder = 1
    TopDiscordBtn.Size = UDim2.new(0, 68, 0, 24); TopDiscordBtn.BackgroundColor3 = Colors.C_DISCORD_BG; TopDiscordBtn.Text = CONFIG.DISCORD_BTN_TEXT
    TopDiscordBtn.Font = Enum.Font.GothamMedium; TopDiscordBtn.TextSize = 10; TopDiscordBtn.TextColor3 = Colors.C_SNOW
    TopDiscordBtn.AutoButtonColor = false; TopDiscordBtn.Active = true; TopDiscordBtn.ZIndex = 16; TopDiscordBtn.Parent = HeaderRight
    Instance.new("UICorner", TopDiscordBtn).CornerRadius = UDim.new(0, 7)
    local TopDiscordStroke = Instance.new("UIStroke"); TopDiscordStroke.Color = Colors.C_DISCORD_BORDER; TopDiscordStroke.Thickness = 1; TopDiscordStroke.Transparency = 0.35; TopDiscordStroke.Parent = TopDiscordBtn
    local TopDiscordScale = Instance.new("UIScale"); TopDiscordScale.Parent = TopDiscordBtn

    local Badge = Instance.new("Frame"); Badge.Name = "StatusBadge"; Badge.LayoutOrder = 2
    Badge.Size = UDim2.new(0, 78, 0, 22); Badge.BackgroundColor3 = Colors.C_PANEL_DARK; Badge.BorderSizePixel = 0
    Badge.Visible = false; Badge.ClipsDescendants = true; Badge.ZIndex = 16; Badge.Parent = HeaderRight
    Instance.new("UICorner", Badge).CornerRadius = UDim.new(1, 0)
    local BadgeStroke = Instance.new("UIStroke"); BadgeStroke.Color = Colors.C_GRAY_STATUS; BadgeStroke.Thickness = 1; BadgeStroke.Transparency = 0.25; BadgeStroke.Parent = Badge
    local Dot = Instance.new("Frame"); Dot.Size = UDim2.new(0, 5, 0, 5); Dot.Position = UDim2.new(0, 7, 0.5, -2.5)
    Dot.BackgroundColor3 = Colors.C_GRAY_STATUS; Dot.BorderSizePixel = 0; Dot.ZIndex = 17; Dot.Parent = Badge
    Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)
    local BadgeText = Instance.new("TextLabel"); BadgeText.Size = UDim2.new(1, -18, 1, 0); BadgeText.Position = UDim2.new(0, 15, 0, 0)
    BadgeText.BackgroundTransparency = 1; BadgeText.Text = "INACTIVE"; BadgeText.Font = Enum.Font.GothamBold
    BadgeText.TextSize = 8; BadgeText.TextScaled = true; BadgeText.TextColor3 = Colors.C_GRAY_STATUS
    BadgeText.TextXAlignment = Enum.TextXAlignment.Left; BadgeText.ZIndex = 17; BadgeText.Parent = Badge
    local BadgeTextConstraint = Instance.new("UITextSizeConstraint"); BadgeTextConstraint.MinTextSize = 6; BadgeTextConstraint.MaxTextSize = 8.5; BadgeTextConstraint.Parent = BadgeText

    local MinBtn = Instance.new("TextButton"); MinBtn.Name = "MinimizeBtn"; MinBtn.LayoutOrder = 3
    MinBtn.Size = UDim2.new(0, 26, 0, 26); MinBtn.BackgroundColor3 = Colors.C_PANEL
    MinBtn.Text = "\u{2014}"  -- FIX: Unicode em dash
    MinBtn.Font = Enum.Font.GothamBold; MinBtn.TextSize = 14; MinBtn.TextColor3 = Colors.C_SNOW
    MinBtn.AutoButtonColor = false; MinBtn.Active = true; MinBtn.ZIndex = 17; MinBtn.Parent = HeaderRight
    Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 7)
    local MinBtnStroke = Instance.new("UIStroke"); MinBtnStroke.Color = Colors.C_RAIL; MinBtnStroke.Thickness = 1.1; MinBtnStroke.Transparency = 0.25; MinBtnStroke.Parent = MinBtn

    local BodyFrame = Instance.new("Frame"); BodyFrame.Name = "BodyFrame"
    BodyFrame.Position = UDim2.new(0, 19, 0, 40); BodyFrame.Size = UDim2.new(1, -26, 1, -46)
    BodyFrame.BackgroundTransparency = 1; BodyFrame.ZIndex = 12; BodyFrame.Parent = Card

    local MetaRow = Instance.new("Frame"); MetaRow.Size = UDim2.new(1, 0, 0, 16); MetaRow.BackgroundTransparency = 1; MetaRow.ZIndex = 12; MetaRow.Parent = BodyFrame
    local MetaLbl = Instance.new("TextLabel"); MetaLbl.Size = UDim2.new(1, 0, 1, 0); MetaLbl.BackgroundTransparency = 1; MetaLbl.RichText = true
    MetaLbl.Text = string.format('FPS --  \u{2022}  PING --ms  \u{2022}  <font color="%s">INACTIVE</font>', Helpers.colorToHex(Colors.C_GRAY_STATUS))  -- FIX: Unicode bullet
    MetaLbl.Font = Enum.Font.GothamBold; MetaLbl.TextSize = 10; MetaLbl.TextColor3 = Colors.C_SUB; MetaLbl.TextXAlignment = Enum.TextXAlignment.Left; MetaLbl.ZIndex = 12; MetaLbl.Parent = MetaRow

    local StatsRow = Instance.new("Frame"); StatsRow.Name = "StatsRow"; StatsRow.Position = UDim2.new(0, 0, 0, 18)
    StatsRow.Size = UDim2.new(1, 0, 0, 42); StatsRow.BackgroundTransparency = 1; StatsRow.ZIndex = 12; StatsRow.Parent = BodyFrame
    local StatsGrid = Instance.new("UIGridLayout"); StatsGrid.CellSize = UDim2.new(0.318, 0, 1, 0); StatsGrid.CellPadding = UDim2.new(0.023, 0, 0, 0)
    StatsGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center; StatsGrid.SortOrder = Enum.SortOrder.LayoutOrder; StatsGrid.Parent = StatsRow

    local function createStatCard(order, titleText, valueColor)
        local box = Instance.new("Frame"); box.LayoutOrder = order; box.BackgroundColor3 = Colors.C_PANEL_DARK
        box.BackgroundTransparency = CONFIG.BG_IMAGE_ID ~= "" and 0.25 or 0; box.BorderSizePixel = 0; box.ZIndex = 13; box.Parent = StatsRow
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 9)
        local stroke = Instance.new("UIStroke"); stroke.Color = valueColor; stroke.Thickness = 1; stroke.Transparency = 0.65; stroke.Parent = box
        local topLbl = Instance.new("TextLabel"); topLbl.Size = UDim2.new(1, -4, 0, 13); topLbl.Position = UDim2.new(0, 2, 0, 4)
        topLbl.BackgroundTransparency = 1; topLbl.Text = titleText; topLbl.Font = Enum.Font.GothamBold; topLbl.TextSize = 8.5; topLbl.TextColor3 = Colors.C_SUB; topLbl.ZIndex = 14; topLbl.Parent = box
        local valLbl = Instance.new("TextLabel"); valLbl.Size = UDim2.new(1, -4, 0, 18); valLbl.Position = UDim2.new(0, 2, 0, 19)
        valLbl.BackgroundTransparency = 1; valLbl.Text = "--"; valLbl.Font = Enum.Font.GothamBlack; valLbl.TextSize = 13; valLbl.TextScaled = true; valLbl.TextColor3 = valueColor; valLbl.ZIndex = 14; valLbl.Parent = box
        local constraint = Instance.new("UITextSizeConstraint"); constraint.MinTextSize = 9; constraint.MaxTextSize = 14; constraint.Parent = valLbl
        return valLbl
    end

    local LvValLbl = createStatCard(1, "LEVEL", Colors.C_ICE)
    local TicketValLbl = createStatCard(2, "TICKETS", Colors.C_GOLD)
    local GainedValLbl = createStatCard(3, "COLLECTED", Colors.C_ICE); GainedValLbl.Text = "+0"

    local ActionScroll = Instance.new("ScrollingFrame"); ActionScroll.Name = "ActionScroll"
    ActionScroll.Position = UDim2.new(0, 0, 0, 66); ActionScroll.Size = UDim2.new(1, 0, 1, -66); ActionScroll.BackgroundTransparency = 1
    ActionScroll.BorderSizePixel = 0; ActionScroll.ScrollBarThickness = 3; ActionScroll.ScrollBarImageColor3 = Colors.C_RAIL
    ActionScroll.ScrollingDirection = Enum.ScrollingDirection.Y; ActionScroll.ElasticBehavior = Enum.ElasticBehavior.Always
    ActionScroll.CanvasSize = UDim2.new(0, 0, 0, 260); ActionScroll.ClipsDescendants = true; ActionScroll.ZIndex = 13; ActionScroll.Parent = BodyFrame
    local ActionList = Instance.new("UIListLayout"); ActionList.Padding = UDim.new(0, 6); ActionList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    ActionList.SortOrder = Enum.SortOrder.LayoutOrder; ActionList.Parent = ActionScroll

    local function createActionButton(name, order, height, accentColor, fillColor, defaultText)
        local b = Instance.new("TextButton"); b.Name = name; b.LayoutOrder = order; b.Size = UDim2.new(1, -6, 0, height)
        b.BackgroundColor3 = Colors.C_PANEL; b.BackgroundTransparency = CONFIG.BG_IMAGE_ID ~= "" and 0.22 or 0; b.TextColor3 = accentColor
        b.Font = Enum.Font.GothamBold; b.TextSize = 11.5; b.TextScaled = true; b.Text = defaultText; b.AutoButtonColor = false; b.Active = true; b.ZIndex = 14; b.Parent = ActionScroll
        local ts = Instance.new("UITextSizeConstraint"); ts.MinTextSize = 9; ts.MaxTextSize = 12.5; ts.Parent = b
        local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10); pad.Parent = b
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
        local st = Instance.new("UIStroke"); st.Color = accentColor; st.Thickness = 1.2; st.Transparency = 0.25; st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; st.Parent = b
        local scale = Instance.new("UIScale"); scale.Parent = b
        return b, st, scale, accentColor, fillColor
    end

    local function paintButtonState(btn, stroke, accentColor, fillColor, isOn)
        TweenService:Create(btn, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = isOn and fillColor or Colors.C_PANEL, TextColor3 = accentColor,
        }):Play()
        stroke.Color = accentColor; stroke.Thickness = isOn and 1.6 or 1.2
    end

    local Btn, BtnStroke, BtnScale, BtnAccent, BtnFill = createActionButton("ToggleBtn", 1, 36, Colors.C_GOLD, Colors.C_GOLD_FILL, CONFIG.TOGGLE_OFF_TEXT)
    local AntiLagBtn, AntiLagStroke, AntiLagScale, AntiLagAccent, AntiLagFill = createActionButton("AntiLagBtn", 2, 36, Colors.C_ICE, Colors.C_ICE_FILL, CONFIG.ANTILAG_OFF_TEXT)
    local VisionBtn, VisionStroke, VisionScale, VisionAccent, VisionFill = createActionButton("VisionBtn", 3, 36, Colors.C_ICE, Colors.C_ICE_FILL, CONFIG.VISION_OFF_TEXT)
    local EspBtn, EspStroke, EspScale, EspAccent, EspFill = createActionButton("EspBtn", 4, 36, Colors.C_ICE, Colors.C_ICE_FILL, CONFIG.ESP_OFF_TEXT)
    local TimerBtn, TimerStroke, TimerScale, TimerAccent, TimerFill = createActionButton("TimerBtn", 5, 36, Colors.C_ICE, Colors.C_ICE_FILL, CONFIG.TIMER_OFF_TEXT)
    local HopServerBtn, HopServerStroke, HopServerScale, HopServerAccent, HopServerFill = createActionButton("HopServerBtn", 6, 36, Colors.C_ICE, Colors.C_ICE_FILL, CONFIG.HOP_BTN_TEXT)

    ActionScroll.CanvasSize = UDim2.new(0, 0, 0, ActionList.AbsoluteContentSize.Y + 8)
    ActionList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        ActionScroll.CanvasSize = UDim2.new(0, 0, 0, ActionList.AbsoluteContentSize.Y + 8)
    end)

    local function bindPressAnim(btn, scale)
        btn.MouseButton1Down:Connect(function() TweenService:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale=0.96}):Play() end)
        btn.MouseButton1Up:Connect(function() TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale=1}):Play() end)
        btn.MouseLeave:Connect(function() TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale=1}):Play() end)
    end

    bindPressAnim(Btn, BtnScale); bindPressAnim(AntiLagBtn, AntiLagScale); bindPressAnim(VisionBtn, VisionScale)
    bindPressAnim(EspBtn, EspScale); bindPressAnim(TimerBtn, TimerScale); bindPressAnim(HopServerBtn, HopServerScale); bindPressAnim(TopDiscordBtn, TopDiscordScale)

    local CardScale = Instance.new("UIScale"); CardScale.Scale = 0.94; CardScale.Parent = Card
    TweenService:Create(Card, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position=HOME_POS}):Play()
    TweenService:Create(CardScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale=1}):Play()

    Z01.UI = {
        ScreenGui=ScreenGui, Card=Card, CardCorner=CardCorner, CardStroke=CardStroke,
        HeaderRight=HeaderRight, HeaderLeft=HeaderLeft, TopDiscordBtn=TopDiscordBtn,
        Badge=Badge, BadgeStroke=BadgeStroke, Dot=Dot, BadgeText=BadgeText,
        MinBtn=MinBtn, BodyFrame=BodyFrame, MetaLbl=MetaLbl,
        LvValLbl=LvValLbl, TicketValLbl=TicketValLbl, GainedValLbl=GainedValLbl,
        Btn=Btn, BtnStroke=BtnStroke, BtnScale=BtnScale, BtnAccent=BtnAccent, BtnFill=BtnFill,
        AntiLagBtn=AntiLagBtn, AntiLagStroke=AntiLagStroke, AntiLagScale=AntiLagScale, AntiLagAccent=AntiLagAccent, AntiLagFill=AntiLagFill,
        VisionBtn=VisionBtn, VisionStroke=VisionStroke, VisionScale=VisionScale, VisionAccent=VisionAccent, VisionFill=VisionFill,
        EspBtn=EspBtn, EspStroke=EspStroke, EspScale=EspScale, EspAccent=EspAccent, EspFill=EspFill,
        TimerBtn=TimerBtn, TimerStroke=TimerStroke, TimerScale=TimerScale, TimerAccent=TimerAccent, TimerFill=TimerFill,
        HopServerBtn=HopServerBtn, HopServerStroke=HopServerStroke, HopServerScale=HopServerScale, HopServerAccent=HopServerAccent, HopServerFill=HopServerFill,
        TagPill=TagPill, clearESP=clearESP, paintButtonState=paintButtonState,
        HOME_POS=HOME_POS, EXPANDED_SIZE=EXPANDED_SIZE, COLLAPSED_SIZE=COLLAPSED_SIZE,
    }
end

-- ==================== BLOCK 3: UI STATE, TIMER, HOP ====================
do
    local CONFIG = Z01.CONFIG
    local Services = Z01.Services
    local UI = Z01.UI
    local Colors = Z01.Colors
    local Helpers = Z01.Helpers
    local PlayerGui = Services.PlayerGui
    local TweenService = Services.TweenService
    local HttpService = Services.HttpService
    local TeleportService = Services.TeleportService

    local isMinimized = false
    local enabled = false
    local isCollecting = false
    local currentActionState = "INACTIVE"
    local lastFps = 0
    local lastPingMs = 0
    local collectedSessionCount = 0
    local lastTicketsBaseline = nil
    local isNewYearEvent = false
    local newYearCountdown = 0
    local serverPlayerCount = 0

    -- FIX: refreshStatusUI luôn ưu tiên currentActionState khi đang farm
    local function refreshStatusUI()
        local status = "INACTIVE"
        if enabled then
            if isCollecting and currentActionState ~= "" and currentActionState ~= "HOLD" then
                status = currentActionState
            elseif currentActionState == "AUTO NEW YEAR EVENT" then
                status = "AUTO NEW YEAR EVENT"
            else
                status = "HOLD"
            end
        end
        local fpsStr = lastFps > 0 and tostring(lastFps) or "--"
        local pingStr = lastPingMs > 0 and (tostring(lastPingMs) .. "ms") or "--ms"
        local statusColor = Colors.C_GRAY_STATUS
        if status == "AUTO NEW YEAR EVENT" then statusColor = Colors.C_GOLD
        elseif status == "FARM TICKET" or status == "COLLECT ELF" or status == "HOLD" then statusColor = Colors.C_ICE
        end
        UI.MetaLbl.Text = string.format('FPS %s  \u{2022}  PING %s  \u{2022}  <font color="%s">%s</font>', fpsStr, pingStr, Helpers.colorToHex(statusColor), status)
        UI.BadgeText.Text = status; UI.BadgeText.TextColor3 = statusColor
        UI.Dot.BackgroundColor3 = statusColor; UI.BadgeStroke.Color = statusColor
    end

    local minimizeToken = 0
    local lastMinTime = 0

    local function applyHeaderLayoutState(minimized)
        if minimized then
            UI.BodyFrame.Visible = false; UI.TopDiscordBtn.Visible = false; UI.TagPill.Visible = false; UI.Badge.Visible = true
            UI.HeaderRight.Size = UDim2.new(0, 112, 1, 0); UI.HeaderLeft.Size = UDim2.new(1, -118, 1, 0)
        else
            UI.Badge.Visible = false; UI.TagPill.Visible = true; UI.TopDiscordBtn.Visible = true
            UI.HeaderRight.Size = UDim2.new(0, 102, 1, 0); UI.HeaderLeft.Size = UDim2.new(1, -108, 1, 0)
        end
        refreshStatusUI()
    end

    local function toggleMinimize()
        local now = os.clock()
        if now - lastMinTime < 0.22 then return end
        lastMinTime = now; minimizeToken += 1; local token = minimizeToken
        isMinimized = not isMinimized; UI.MinBtn.Text = isMinimized and "+" or "\u{2014}"
        if isMinimized then
            applyHeaderLayoutState(true)
            TweenService:Create(UI.Card, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size=UI.COLLAPSED_SIZE}):Play()
            TweenService:Create(UI.CardCorner, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {CornerRadius=UDim.new(0, 21)}):Play()
        else
            UI.Badge.Visible = false
            TweenService:Create(UI.Card, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size=UI.EXPANDED_SIZE}):Play()
            TweenService:Create(UI.CardCorner, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {CornerRadius=UDim.new(0, 14)}):Play()
            task.delay(0.11, function()
                if minimizeToken == token and not isMinimized then applyHeaderLayoutState(false); UI.BodyFrame.Visible = true end
            end)
        end
    end

    applyHeaderLayoutState(false)
    UI.MinBtn.MouseButton1Click:Connect(toggleMinimize)

    -- Timer
    local timerEnabled = false
    local timerScreenGui = nil
    local timerStroke = nil
    local timerLabel = nil
    local roundEndTime = 0
    local wasInLobby = false

    local function formatTimerSeconds(sec)
        sec = math.max(0, math.floor(sec))
        local m = math.floor(sec / 60); local s = sec % 60
        return string.format("%d:%02d", m, s)
    end

    local function getNewYearCountdown()
        local gameHud = PlayerGui:FindFirstChild("GameHud")
        if gameHud then
            for _, desc in ipairs(gameHud:GetDescendants()) do
                if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                    local txt = desc.Text or ""
                    if txt:find("NEW YEAR IN", 1, true) then
                        local timeTxt = txt:match("(%d+:%d+)")
                        if timeTxt then
                            local m, s = timeTxt:match("(%d+):(%d+)")
                            if m and s then return tonumber(m) * 60 + tonumber(s), txt end
                        end
                    end
                end
            end
        end
        return nil, nil
    end

    local function getLobbyTimer()
        local gameHud = PlayerGui:FindFirstChild("GameHud")
        if gameHud and gameHud:FindFirstChild("Round") then
            local rt = gameHud.Round:FindFirstChild("RoundTimer")
            if rt and rt:FindFirstChild("RoundTimer") and rt.RoundTimer:FindFirstChild("Timer") then
                local txt = rt.RoundTimer.Timer.Text
                if txt ~= "" and txt ~= "0:00" then return txt end
            end
        end
        local menu = PlayerGui:FindFirstChild("Menu")
        if menu and menu:FindFirstChild("IntermissionTimer") then
            local inter = menu.IntermissionTimer:FindFirstChild("RoundTimer")
            if inter and inter:FindFirstChild("Timer") then
                local txt = inter.Timer.Text
                if txt ~= "" and txt ~= "0:00" then return txt end
            end
        end
        return nil
    end

    local function ensureTimerGui()
        if timerScreenGui and timerScreenGui.Parent then return end
        local parentGui = Services.safeGetGuiParent()
        if not parentGui then return end
        local gui = Instance.new("ScreenGui"); gui.Name = "EvadeMiniTimer"; gui.ResetOnSpawn = false
        local okParent = pcall(function() gui.Parent = parentGui end)
        if not okParent or not gui.Parent then gui.Parent = PlayerGui end
        local frame = Instance.new("Frame"); frame.Size = UDim2.new(0, 155, 0, 36); frame.Position = UDim2.new(0.5, -77, 0.05, 0)
        frame.BackgroundColor3 = Color3.fromRGB(20, 24, 32); frame.BackgroundTransparency = 0.2; frame.BorderSizePixel = 0
        frame.Active = true; frame.Draggable = true; frame.Parent = gui
        local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 8); corner.Parent = frame
        local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(110, 210, 255); stroke.Thickness = 1.5; stroke.Parent = frame
        local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 14; lbl.TextColor3 = Color3.fromRGB(240, 245, 250); lbl.Text = "Loading..."; lbl.Parent = frame
        timerScreenGui = gui; timerStroke = stroke; timerLabel = lbl
    end

    local function setTimerEnabled(state)
        timerEnabled = state
        UI.TimerBtn.Text = timerEnabled and CONFIG.TIMER_ON_TEXT or CONFIG.TIMER_OFF_TEXT
        UI.paintButtonState(UI.TimerBtn, UI.TimerStroke, UI.TimerAccent, UI.TimerFill, timerEnabled)
        if timerEnabled then ensureTimerGui(); if timerScreenGui then timerScreenGui.Enabled = true end
        elseif timerScreenGui then timerScreenGui.Enabled = false end
    end

    UI.TimerBtn.MouseButton1Click:Connect(function() setTimerEnabled(not timerEnabled) end)

    task.spawn(function()
        while UI.ScreenGui and UI.ScreenGui.Parent do
            if timerEnabled then
                ensureTimerGui()
                if timerLabel and timerStroke then
                    local nySec, nyTxt = getNewYearCountdown()
                    if nySec then
                        isNewYearEvent = false; newYearCountdown = nySec
                        timerStroke.Color = Color3.fromRGB(255, 200, 90)
                        timerLabel.Text = "NEW YEAR: " .. formatTimerSeconds(nySec)
                    else
                        local lobbyTxt = getLobbyTimer()
                        if lobbyTxt then
                            wasInLobby = true; roundEndTime = 0
                            timerStroke.Color = Color3.fromRGB(255, 200, 90)
                            timerLabel.Text = "LOBBY: " .. lobbyTxt
                        else
                            if wasInLobby then wasInLobby = false; roundEndTime = tick() + CONFIG.ROUND_DURATION end
                            if roundEndTime > 0 then
                                local remain = roundEndTime - tick()
                                if remain > 0 then
                                    timerStroke.Color = Color3.fromRGB(110, 210, 255)
                                    timerLabel.Text = "IN-GAME: " .. formatTimerSeconds(remain)
                                else
                                    timerStroke.Color = Color3.fromRGB(150, 160, 175); timerLabel.Text = "ROUND END"
                                end
                            else
                                timerStroke.Color = Color3.fromRGB(150, 160, 175); timerLabel.Text = "WAIT NEXT ROUND"
                            end
                        end
                    end
                end
            end
            task.wait(0.2)
        end
    end)

    -- Player count
    local function getServerPlayerCount()
        local count = 0
        for _, player in ipairs(Services.Players:GetPlayers()) do
            if player.Character then count += 1 end
        end
        return count
    end

    task.spawn(function()
        while UI.ScreenGui and UI.ScreenGui.Parent do
            serverPlayerCount = getServerPlayerCount()
            task.wait(2)
        end
    end)

    -- Hop Server
    local isHopping = false
    local function hopServer3Plus()
        if isHopping then return end
        isHopping = true; UI.HopServerBtn.Text = "Hopping..."
        UI.paintButtonState(UI.HopServerBtn, UI.HopServerStroke, UI.HopServerAccent, UI.HopServerFill, true)
        local placeId = game.PlaceId; local currentJob = game.JobId
        local VISITED_FILE = "vng_visited_jobs.json"; local CACHE_FILE = "vng_server_cache_v3.json"; local EXPIRE_SEC = 1800
        local function log(msg) warn("[VNG-HOP] " .. tostring(msg)) end
        local function readJson(fileName)
            if type(isfile) == "function" and type(readfile) == "function" then
                local okExists, exists = pcall(isfile, fileName)
                if okExists and exists then
                    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(fileName)) end)
                    if ok and type(data) == "table" then return data end
                end
            end
            return nil
        end
        local function writeJson(fileName, tbl)
            if type(writefile) == "function" then pcall(function() writefile(fileName, HttpService:JSONEncode(tbl)) end) end
        end
        local function loadVisited()
            local data = readJson(VISITED_FILE) or {}; local now = os.time(); local clean = {}
            for id, ts in pairs(data) do if type(ts) == "number" and (now - ts) < EXPIRE_SEC then clean[id] = ts end end
            return clean
        end
        local function httpGetRaw(url)
            local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (type(http) == "table" and type(http.request) == "function" and http.request)
            if req then
                local ok, res = pcall(function() return req({Url=url, Method="GET", Headers={["Accept"]="application/json", ["User-Agent"]="Roblox/WinInet"}}) end)
                if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" and #res.Body > 10 then return res.Body, 200
                elseif ok and type(res) == "table" then return nil, res.StatusCode or 0 end
            end
            local okH, body = pcall(function() return game:HttpGet(url) end)
            if okH and type(body) == "string" and #body > 10 then return body, 200 end
            return nil, 0
        end
        local function fetchFresh3PlusServers()
            local g = "g" .. "a" .. "m" .. "e" .. "s" .. "."
            local path = "/v1/games/" .. tostring(placeId) .. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100"
            local endpoints = {"https://" .. g .. "roproxy.com" .. path, "https://" .. g .. "roblox.com" .. path}
            for i, url in ipairs(endpoints) do
                local raw, code = httpGetRaw(url)
                if raw then
                    local ok, parsed = pcall(function() return HttpService:JSONDecode(raw) end)
                    if ok and type(parsed) == "table" and type(parsed.data) == "table" then
                        local ids = {}
                        for _, srv in ipairs(parsed.data) do
                            local id = tostring(srv.id or ""); local playing = tonumber(srv.playing) or 0
                            local maxP = tonumber(srv.maxPlayers) or 0; local fps = tonumber(srv.fps) or 60
                            if id ~= "" and playing >= 3 and playing < maxP and fps >= 15 then table.insert(ids, id) end
                        end
                        if #ids > 0 then log("Tai thanh cong " .. tostring(#ids) .. " server (>=3 nguoi) tu nguon #" .. tostring(i)); return ids end
                    end
                else log("Nguon #" .. tostring(i) .. " loi (Code: " .. tostring(code) .. ")") end
            end
            return nil
        end

        local visited = loadVisited()
        if currentJob and currentJob ~= "" then visited[currentJob] = os.time(); writeJson(VISITED_FILE, visited) end
        local cache = readJson(CACHE_FILE); local pool = {}
        if cache and cache.placeId == placeId and type(cache.list) == "table" and (os.time() - (cache.time or 0)) < 180 then
            for _, id in ipairs(cache.list) do if id ~= currentJob and not visited[id] then table.insert(pool, id) end end
        end
        if #pool == 0 then
            log("Dang tai danh sach server moi (>=3 player)...")
            local freshList = fetchFresh3PlusServers()
            if freshList then
                writeJson(CACHE_FILE, {placeId=placeId, time=os.time(), list=freshList})
                for _, id in ipairs(freshList) do if id ~= currentJob and not visited[id] then table.insert(pool, id) end end
            elseif cache and cache.placeId == placeId and type(cache.list) == "table" then
                log("API dang ban, dung tam danh sach server cu...")
                for _, id in ipairs(cache.list) do if id ~= currentJob and not visited[id] then table.insert(pool, id) end end
            end
        else log("Lay nhanh " .. tostring(#pool) .. " server tu cache") end

        if #pool == 0 then
            log("Da hop het danh sach, xoa lich su cu de quet lai..."); visited = {}
            if currentJob ~= "" then visited[currentJob] = os.time() end
            writeJson(VISITED_FILE, visited); isHopping = false; UI.HopServerBtn.Text = CONFIG.HOP_BTN_TEXT
            UI.paintButtonState(UI.HopServerBtn, UI.HopServerStroke, UI.HopServerAccent, UI.HopServerFill, false); return
        end

        local topSlice = math.min(#pool, 15); local pickIdx = math.random(1, topSlice)
        local ordered = {pool[pickIdx]}
        for i = 1, #pool do if i ~= pickIdx then table.insert(ordered, pool[i]) end end
        for idx, targetJob in ipairs(ordered) do
            visited[targetJob] = os.time(); writeJson(VISITED_FILE, visited)
            log("Hop server #" .. tostring(idx) .. " (>=3 player): " .. targetJob)
            pcall(function() TeleportService:TeleportToPlaceInstance(placeId, targetJob, Services.LocalPlayer) end)
            task.wait(3.5)
            if game.JobId ~= currentJob then break end
        end
        isHopping = false; UI.HopServerBtn.Text = CONFIG.HOP_BTN_TEXT
        UI.paintButtonState(UI.HopServerBtn, UI.HopServerStroke, UI.HopServerAccent, UI.HopServerFill, false)
    end

    UI.HopServerBtn.MouseButton1Click:Connect(function() task.spawn(hopServer3Plus) end)

    Z01.State = {
        enabled=enabled, isCollecting=isCollecting, currentActionState=currentActionState,
        lastFps=lastFps, lastPingMs=lastPingMs, collectedSessionCount=collectedSessionCount,
        lastTicketsBaseline=lastTicketsBaseline, isNewYearEvent=isNewYearEvent,
        newYearCountdown=newYearCountdown, serverPlayerCount=serverPlayerCount,
        refreshStatusUI=refreshStatusUI,
    }
end

-- ==================== BLOCK 4: ANTI-LAG, VISION, ESP ====================
do
    local CONFIG = Z01.CONFIG
    local Services = Z01.Services
    local UI = Z01.UI
    local genv = Z01.genv

    local function enforceMinWalkSpeed()
        local char = Services.LocalPlayer.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.WalkSpeed < CONFIG.TARGET_WALKSPEED then hum.WalkSpeed = CONFIG.TARGET_WALKSPEED end
    end

    local speedConn = Services.RunService.Heartbeat:Connect(enforceMinWalkSpeed)
    if genv then genv.Z01_Speed_Conn = speedConn end
    Z01.Helpers.enforceMinWalkSpeed = enforceMinWalkSpeed

    local antiLagEnabled = false; local antiLagConn = nil
    local function isProtectedTicketObject(inst)
        local fx = Services.Workspace:FindFirstChild("Effects"); local tickets = fx and fx:FindFirstChild("Tickets")
        return tickets and inst:IsDescendantOf(tickets)
    end
    local function optimizeInstance(obj)
        if not obj or not obj.Parent or isProtectedTicketObject(obj) then return end
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
            pcall(function() obj.Enabled = false; obj:Destroy() end)
        elseif obj:IsA("Highlight") and obj.Name ~= CONFIG.ESP_HL_NAME then
            pcall(function() obj.Enabled = false end)
        elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
            pcall(function() obj.Enabled = false end)
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            if obj.Parent and obj.Parent.Name ~= "Head" then pcall(function() obj.Transparency = 1 end) end
        elseif obj:IsA("BasePart") then
            pcall(function() obj.Material = Enum.Material.SmoothPlastic; obj.Reflectance = 0; obj.CastShadow = false end)
        elseif obj:IsA("MeshPart") then
            pcall(function() obj.Material = Enum.Material.SmoothPlastic; obj.Reflectance = 0; obj.CastShadow = false; obj.TextureID = "" end)
        end
    end
    local function applyFastModeAndDeleteEffects()
        pcall(function()
            Services.Lighting.GlobalShadows = false; Services.Lighting.FogEnd = 9e9; Services.Lighting.ShadowSoftness = 0
            for _, fx in ipairs(Services.Lighting:GetChildren()) do
                if fx:IsA("BloomEffect") or fx:IsA("BlurEffect") or fx:IsA("DepthOfFieldEffect") or fx:IsA("SunRaysEffect") or fx:IsA("ColorCorrectionEffect") then fx.Enabled = false end
            end
        end)
        pcall(function()
            local terrain = Services.Workspace:FindFirstChildOfClass("Terrain")
            if terrain then terrain.WaterWaveSize = 0; terrain.WaterWaveSpeed = 0; terrain.WaterReflectance = 0; terrain.WaterTransparency = 0; terrain.Decoration = false end
        end)
        for _, desc in ipairs(Services.Workspace:GetDescendants()) do optimizeInstance(desc) end
    end

    UI.AntiLagBtn.MouseButton1Click:Connect(function()
        antiLagEnabled = not antiLagEnabled
        UI.AntiLagBtn.Text = antiLagEnabled and CONFIG.ANTILAG_ON_TEXT or CONFIG.ANTILAG_OFF_TEXT
        UI.paintButtonState(UI.AntiLagBtn, UI.AntiLagStroke, UI.AntiLagAccent, UI.AntiLagFill, antiLagEnabled)
        if antiLagEnabled then
            task.spawn(applyFastModeAndDeleteEffects)
            if antiLagConn then pcall(function() antiLagConn:Disconnect() end) end
            antiLagConn = Services.Workspace.DescendantAdded:Connect(function(desc) if antiLagEnabled then task.defer(optimizeInstance, desc) end end)
        elseif antiLagConn then pcall(function() antiLagConn:Disconnect() end); antiLagConn = nil end
    end)

    local clearVisionEnabled = false; local visionConn = nil
    local origLighting = {
        Brightness=Services.Lighting.Brightness, ClockTime=Services.Lighting.ClockTime,
        FogEnd=Services.Lighting.FogEnd, FogStart=Services.Lighting.FogStart,
        GlobalShadows=Services.Lighting.GlobalShadows, Ambient=Services.Lighting.Ambient,
        OutdoorAmbient=Services.Lighting.OutdoorAmbient,
    }
    local function applyClearVision()
        pcall(function()
            Services.Lighting.Brightness = 2.5; Services.Lighting.ClockTime = 14; Services.Lighting.FogStart = 0; Services.Lighting.FogEnd = 9e9; Services.Lighting.GlobalShadows = false
            Services.Lighting.Ambient = Color3.fromRGB(255, 255, 255); Services.Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
            for _, child in ipairs(Services.Lighting:GetChildren()) do
                if child:IsA("Atmosphere") then child.Density = 0; child.Offset = 0; child.Haze = 0; child.Glare = 0
                elseif child:IsA("Clouds") then child.Enabled = false end
            end
        end)
    end

    UI.VisionBtn.MouseButton1Click:Connect(function()
        clearVisionEnabled = not clearVisionEnabled
        UI.VisionBtn.Text = clearVisionEnabled and CONFIG.VISION_ON_TEXT or CONFIG.VISION_OFF_TEXT
        UI.paintButtonState(UI.VisionBtn, UI.VisionStroke, UI.VisionAccent, UI.VisionFill, clearVisionEnabled)
        if clearVisionEnabled then
            applyClearVision()
            if visionConn then pcall(function() visionConn:Disconnect() end) end
            visionConn = Services.Lighting.Changed:Connect(function() if clearVisionEnabled then applyClearVision() end end)
        else
            if visionConn then pcall(function() visionConn:Disconnect() end); visionConn = nil end
            pcall(function()
                Services.Lighting.Brightness = origLighting.Brightness; Services.Lighting.ClockTime = origLighting.ClockTime
                Services.Lighting.FogStart = origLighting.FogStart; Services.Lighting.FogEnd = origLighting.FogEnd
                Services.Lighting.GlobalShadows = origLighting.GlobalShadows
                Services.Lighting.Ambient = origLighting.Ambient; Services.Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
            end)
        end
    end)

    -- ESP
    local function getTargetPart(model)
        return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head") or model:FindFirstChild("Torso") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    end
    local function isRealPlayer(model) return Services.Players:GetPlayerFromCharacter(model) ~= nil or Services.Players:FindFirstChild(model.Name) ~= nil end
    local function isElfModel(model)
        if not model then return false end
        local lowerName = string.lower(tostring(model.Name))
        return model.Name == "Elf" or string.find(lowerName, "elf", 1, true) ~= nil
    end
    local function getScanFolders()
        local folders = {}
        local gameFolder = Services.Workspace:FindFirstChild("Game")
        if gameFolder and gameFolder:FindFirstChild("Players") then table.insert(folders, gameFolder.Players) end
        if Services.Workspace:FindFirstChild("Rigs") then table.insert(folders, Services.Workspace.Rigs) end
        table.insert(folders, Services.Workspace)
        return folders
    end
    local function isNextbotModel(model, folder)
        if not model or not model:IsA("Model") or model == Services.LocalPlayer.Character then return false end
        if isRealPlayer(model) or isElfModel(model) then return false end
        local hasHum = model:FindFirstChildOfClass("Humanoid")
        local isEvadeFolder = folder and (folder.Name == "Players" or folder.Name == "Rigs")
        return (hasHum ~= nil or isEvadeFolder) and (getTargetPart(model) ~= nil)
    end
    local function getNearestNextbot(checkPos)
        local myChar = Services.LocalPlayer.Character; local minDist = math.huge; local seen = {}
        for _, folder in ipairs(getScanFolders()) do
            for _, child in ipairs(folder:GetChildren()) do
                if child:IsA("Model") and child ~= myChar and not seen[child] then
                    seen[child] = true
                    if isNextbotModel(child, folder) then
                        local part = getTargetPart(child)
                        if part then local d = (part.Position - checkPos).Magnitude; if d < minDist then minDist = d end end
                    end
                end
            end
        end
        return minDist
    end
    local function applyESP(model, isPlayer, dist)
        local part = getTargetPart(model); if not part then return end
        local color = isPlayer and Color3.fromRGB(95, 215, 255) or Color3.fromRGB(255, 65, 65)
        local hl = model:FindFirstChild(CONFIG.ESP_HL_NAME) or Instance.new("Highlight")
        hl.Name = CONFIG.ESP_HL_NAME; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.FillTransparency = 0.65
        hl.FillColor = color; hl.OutlineColor = color; hl.Parent = model
        local bill = part:FindFirstChild(CONFIG.ESP_TAG_NAME)
        if not bill then
            bill = Instance.new("BillboardGui"); bill.Name = CONFIG.ESP_TAG_NAME; bill.Size = UDim2.new(0, 200, 0, 36)
            bill.StudsOffset = Vector3.new(0, 3.2, 0); bill.AlwaysOnTop = true; bill.Parent = part
            local lbl = Instance.new("TextLabel"); lbl.Name = "Label"; lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.GothamBlack; lbl.TextSize = 12.5; lbl.TextStrokeTransparency = 0.2; lbl.Parent = bill
        end
        local lbl = bill:FindFirstChild("Label")
        if lbl then
            lbl.TextColor3 = color
            lbl.Text = string.format("[%s] %s (%dm)", isPlayer and "NGUOI CHOI" or "NEXTBOT", model.Name, math.floor(dist))
        end
    end

    local espEnabled = false; local lastEspTick = 0
    local function scanEntitiesESP()
        local myChar = Services.LocalPlayer.Character; local myRoot = myChar and getTargetPart(myChar); if not myRoot then return end
        local seen = {}
        for _, folder in ipairs(getScanFolders()) do
            for _, child in ipairs(folder:GetChildren()) do
                if child:IsA("Model") and child ~= myChar and not seen[child] then
                    if isElfModel(child) then
                        local oldHl = child:FindFirstChild(CONFIG.ESP_HL_NAME); if oldHl then pcall(function() oldHl:Destroy() end) end
                        local p = getTargetPart(child); local oldTag = p and p:FindFirstChild(CONFIG.ESP_TAG_NAME); if oldTag then pcall(function() oldTag:Destroy() end) end
                    else
                        local isPlr = isRealPlayer(child); local isBot = isNextbotModel(child, folder)
                        if isPlr or isBot then
                            local part = getTargetPart(child)
                            if part then seen[child] = true; applyESP(child, isPlr, (part.Position - myRoot.Position).Magnitude) end
                        end
                    end
                end
            end
        end
    end

    local espConn = Services.RunService.Heartbeat:Connect(function()
        if not espEnabled or tick() - lastEspTick < 0.2 then return end
        lastEspTick = tick(); pcall(scanEntitiesESP)
    end)
    if genv then genv.Z01_ESP_Conn = espConn end

    UI.EspBtn.MouseButton1Click:Connect(function()
        espEnabled = not espEnabled
        UI.EspBtn.Text = espEnabled and CONFIG.ESP_ON_TEXT or CONFIG.ESP_OFF_TEXT
        UI.paintButtonState(UI.EspBtn, UI.EspStroke, UI.EspAccent, UI.EspFill, espEnabled)
        if espEnabled then pcall(scanEntitiesESP) else UI.clearESP() end
    end)

    Z01.Helpers.getTargetPart = getTargetPart
    Z01.Helpers.isRealPlayer = isRealPlayer
    Z01.Helpers.isElfModel = isElfModel
    Z01.Helpers.getScanFolders = getScanFolders
    Z01.Helpers.isNextbotModel = isNextbotModel
    Z01.Helpers.getNearestNextbot = getNearestNextbot
end

-- ==================== BLOCK 5: STATS, FARMING, NEW YEAR ====================
do
    local CONFIG = Z01.CONFIG
    local Services = Z01.Services
    local UI = Z01.UI
    local genv = Z01.genv
    local Helpers = Z01.Helpers
    local TweenService = Services.TweenService
    local VirtualUser = Services.VirtualUser
    local VirtualInputManager = Services.VirtualInputManager

    -- Stats
    local function parseNumericText(str)
        if str == nil then return nil end
        local s = string.gsub(tostring(str), "^%s*(.-)%s*$", "%1")
        if s == "" or s == "--" then return nil end
        local mult = 1; local last = string.lower(string.sub(s, -1))
        if last == "k" then mult = 1e3; s = string.sub(s, 1, -2)
        elseif last == "m" then mult = 1e6; s = string.sub(s, 1, -2) end
        local clean = string.gsub(s, "[^%d%.]", ""); local num = tonumber(clean)
        return num and math.round(num * mult) or nil
    end
    local function readNumericInstance(obj)
        if not obj then return nil end
        if obj:IsA("IntValue") or obj:IsA("NumberValue") then return math.round(obj.Value)
        elseif obj:IsA("TextLabel") or obj:IsA("TextButton") then return parseNumericText(obj.Text) end
        return nil
    end
    local function findAmountLabel(root)
        if not root then return nil end
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("TextLabel") and (d.Name == "Amount" or string.find(string.lower(d.Name), "ticket", 1, true)) then
                if parseNumericText(d.Text) ~= nil then return d end
            end
        end
        return nil
    end
    local function getEvadeStats()
        local lvlText = "--"; local ticketNum = nil
        pcall(function()
            local hp = Services.PlayerGui:FindFirstChild("HomePage"); local bottom = hp and hp:FindFirstChild("Root") and hp.Root:FindFirstChild("Bottom")
            local lvlObj = bottom and bottom:FindFirstChild("Level") and bottom.Level:FindFirstChild("Level")
            local nLvl = readNumericInstance(lvlObj); if nLvl ~= nil then lvlText = tostring(nLvl) end
            local tObj = bottom and bottom:FindFirstChild("Left") and bottom.Left:FindFirstChild("Tickets") and bottom.Left.Tickets:FindFirstChild("Pill") and bottom.Left.Tickets.Pill:FindFirstChild("Body") and bottom.Left.Tickets.Pill.Body:FindFirstChild("Amount")
            if not tObj then tObj = findAmountLabel(hp) end
            ticketNum = readNumericInstance(tObj)
        end)
        if lvlText == "--" then
            pcall(function()
                local ls = Services.LocalPlayer:FindFirstChild("leaderstats"); local lv = ls and (ls:FindFirstChild("Level") or ls:FindFirstChild("Lv") or ls:FindFirstChild("LVL"))
                local n = readNumericInstance(lv); if n ~= nil then lvlText = tostring(n) end
            end)
        end
        if ticketNum == nil then
            pcall(function()
                local ls = Services.LocalPlayer:FindFirstChild("leaderstats"); local tk = ls and (ls:FindFirstChild("Tickets") or ls:FindFirstChild("Tokens") or ls:FindFirstChild("Points"))
                ticketNum = readNumericInstance(tk)
            end)
        end
        if ticketNum == nil then
            pcall(function()
                for _, attrName in ipairs({"Tickets", "tickets", "Tokens", "EventTickets"}) do
                    local n = parseNumericText(Services.LocalPlayer:GetAttribute(attrName)); if n ~= nil then ticketNum = n; break end
                end
            end)
        end
        return lvlText, ticketNum
    end

    task.spawn(function()
        while UI.ScreenGui and UI.ScreenGui.Parent do
            local lvlStr, curTickets = getEvadeStats(); UI.LvValLbl.Text = lvlStr
            if curTickets ~= nil then
                if Z01.State.lastTicketsBaseline == nil then Z01.State.lastTicketsBaseline = curTickets
                elseif curTickets > Z01.State.lastTicketsBaseline then Z01.State.collectedSessionCount += (curTickets - Z01.State.lastTicketsBaseline); Z01.State.lastTicketsBaseline = curTickets
                elseif curTickets < Z01.State.lastTicketsBaseline then Z01.State.lastTicketsBaseline = curTickets end
                UI.TicketValLbl.Text = tostring(curTickets)
            end
            UI.GainedValLbl.Text = "+" .. tostring(Z01.State.collectedSessionCount); Z01.State.refreshStatusUI(); task.wait(CONFIG.STATS_UPDATE_INTERVAL)
        end
    end)

    task.spawn(function()
        local pingItem = nil
        while UI.ScreenGui and UI.ScreenGui.Parent do
            local fps = math.clamp(math.round(1 / math.max(Services.RunService.Heartbeat:Wait(), 1 / 240)), 1, 240); local pingMs = 0
            pcall(function()
                if not pingItem then
                    local net = Services.Stats:FindFirstChild("Network"); local srv = net and net:FindFirstChild("ServerStatsItem")
                    pingItem = srv and srv:FindFirstChild("Data Ping")
                end
                if pingItem then pingMs = math.round(pingItem:GetValue()) end
            end)
            Z01.State.lastFps = fps; Z01.State.lastPingMs = pingMs; Z01.State.refreshStatusUI(); task.wait(0.25)
        end
    end)

    task.spawn(function()
        while UI.ScreenGui and UI.ScreenGui.Parent do
            task.wait(CONFIG.ANTI_AFK_INTERVAL)
            if Z01.State.enabled then pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end) end
        end
    end)

    -- Farming
    local basePositions = {}; local currentBaseIndex = 1; local activeBaseTween = nil; local activeElfTween = nil
    local cycleToken = 0; local lastToggleTime = 0
    local elfFirstSeenTime = setmetatable({}, {__mode="k"})
    local deferredTickets = setmetatable({}, {__mode="k"})
    local ticketRetryCooldown = setmetatable({}, {__mode="k"})
    local lastBallKickTime = 0; local camLockTargetObj = nil; local camLockFallbackPos = nil
    local WASD_KEYS = {Enum.KeyCode.A, Enum.KeyCode.W, Enum.KeyCode.S, Enum.KeyCode.D}; local activeWasdKeys = {}
    local teleportedToMap = false

    local function setCameraLockTarget(obj, fallbackPos) camLockTargetObj = obj; camLockFallbackPos = fallbackPos end
    local function clearCameraLockTarget() camLockTargetObj = nil; camLockFallbackPos = nil end

    local function getCollectibleData(obj)
        if not obj or not obj.Parent then return nil, nil, nil, nil end
        local touchPart, prompt, clickDet = nil, nil, nil
        if obj:IsA("BasePart") then touchPart = obj
        elseif obj:IsA("Model") then touchPart = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso") or obj:FindFirstChild("UpperTorso") or obj.PrimaryPart end
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("ProximityPrompt") then prompt = d
            elseif d:IsA("ClickDetector") then clickDet = d
            elseif d:IsA("TouchTransmitter") and d.Parent and d.Parent:IsA("BasePart") then touchPart = d.Parent
            elseif not touchPart and d:IsA("BasePart") then touchPart = d end
        end
        local pos = nil
        if touchPart and touchPart.Parent then pos = touchPart.Position
        elseif obj:IsA("Model") then pos = obj:GetPivot().Position
        elseif obj:IsA("Attachment") and obj.Parent and obj.Parent:IsA("BasePart") then touchPart = obj.Parent; pos = obj.WorldPosition end
        return pos, touchPart, prompt, clickDet
    end

    local function getRawTicketsFolder() local fx = Services.Workspace:FindFirstChild("Effects"); return fx and fx:FindFirstChild("Tickets") end
    local function getTicketVisualFolder() local tickets = getRawTicketsFolder(); if tickets then return tickets:FindFirstChild("Visual") or tickets end; return nil end

    local function isGiftObject(obj)
        if not obj then return false end
        local name = string.lower(tostring(obj.Name))
        if name == "gift" or name:find("gift") then return true end
        local cur = obj.Parent; local rawTickets = getRawTicketsFolder()
        while cur and cur ~= rawTickets and cur ~= Services.Workspace do
            if string.lower(tostring(cur.Name)):find("gift") then return true end; cur = cur.Parent
        end
        return false
    end

    local function isTicketGone(ticket, folder)
        if not ticket or not ticket.Parent then return true end
        local rawTickets = getRawTicketsFolder(); local visual = getTicketVisualFolder()
        if folder and not ticket:IsDescendantOf(folder) then
            if (not visual or not ticket:IsDescendantOf(visual)) and (not rawTickets or not ticket:IsDescendantOf(rawTickets)) then return true end
        end
        local pos, mainPart, prompt, clickDet = getCollectibleData(ticket); if not pos then return true end
        local hasInteract = (prompt ~= nil) or (clickDet ~= nil) or (ticket:FindFirstChildWhichIsA("TouchTransmitter", true) ~= nil)
        if ticket:IsA("BasePart") and ticket.Transparency >= 0.99 and not hasInteract then return true end
        if mainPart and mainPart.Transparency >= 0.99 and not hasInteract then return true end
        return false
    end

    local camLockConn = Services.RunService.RenderStepped:Connect(function(dt)
        if not CONFIG.CAM_LOCK_ENABLED or not Z01.State.enabled or not Z01.State.isCollecting then return end
        local cam = Services.Workspace.CurrentCamera; local char = Services.LocalPlayer.Character; local root = char and char:FindFirstChild("HumanoidRootPart")
        if not cam or not root then return end
        local aimPos = nil
        if camLockTargetObj and camLockTargetObj.Parent then aimPos = getCollectibleData(camLockTargetObj) end
        if not aimPos then aimPos = camLockFallbackPos end
        if not aimPos then return end
        local focusPos = aimPos + Vector3.new(0, CONFIG.CAM_HEIGHT_OFFSET, 0)
        local desiredCF = CFrame.lookAt(cam.CFrame.Position, focusPos)
        local alpha = math.clamp(dt * (CONFIG.CAM_LOCK_LERP * 28), 0.15, 0.92)
        cam.CameraType = Enum.CameraType.Custom; cam.CFrame = cam.CFrame:Lerp(desiredCF, alpha)
    end)
    if genv then genv.Z01_CamLock_Conn = camLockConn end

    local function ensureCircleBases()
        local parentContainer = Services.Workspace.CurrentCamera or Services.Workspace
        local folder = parentContainer:FindFirstChild(CONFIG.BASE_FOLDER_NAME)
        if not folder then folder = Instance.new("Folder"); folder.Name = CONFIG.BASE_FOLDER_NAME; folder.Parent = parentContainer end
        basePositions = {}
        for i = 1, CONFIG.BASE_COUNT do
            local angle = ((i - 1) / CONFIG.BASE_COUNT) * math.pi * 2
            local pos = Vector3.new(math.cos(angle) * CONFIG.BASE_RING_RADIUS, CONFIG.BASE_Y, math.sin(angle) * CONFIG.BASE_RING_RADIUS)
            basePositions[i] = pos
            local part = folder:FindFirstChild("Z01_Platform_" .. i) or Instance.new("Part")
            part.Name = "Z01_Platform_" .. i; part.Size = CONFIG.BASE_SIZE; part.Anchored = true; part.CanCollide = true; part.Transparency = 0.25
            part.Material = Enum.Material.SmoothPlastic; part.Color = Color3.fromRGB(24, 34, 48); part.Position = pos; part.Parent = folder
        end
    end
    ensureCircleBases()

    local function getBaseSpot(idx)
        ensureCircleBases(); local p = basePositions[idx] or basePositions[1]
        return p + Vector3.new(0, CONFIG.BASE_SIZE.Y * 0.5 + CONFIG.CHAR_OFFSET_Y, 0)
    end
    local function cancelBaseTween() if activeBaseTween then pcall(function() activeBaseTween:Cancel() end); activeBaseTween = nil end end
    local function cancelElfTween() if activeElfTween then pcall(function() activeElfTween:Cancel() end); activeElfTween = nil end end
    local function getRoot() local char = Services.LocalPlayer.Character; return char and char:FindFirstChild("HumanoidRootPart") end
    local function telePos(pos)
        cancelBaseTween(); local root = getRoot(); if not root then return end
        root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero; root.CFrame = CFrame.new(pos)
    end
    local function triggerCollect(root, targetObj, mainPart, prompt, clickDet)
        if root and type(firetouchinterest) == "function" then
            if mainPart and mainPart.Parent then pcall(function() firetouchinterest(root, mainPart, 0); firetouchinterest(root, mainPart, 1) end) end
            if targetObj and targetObj.Parent then
                for _, part in ipairs(targetObj:GetDescendants()) do
                    if part:IsA("BasePart") then pcall(function() firetouchinterest(root, part, 0); firetouchinterest(root, part, 1) end) end
                end
            end
        end
        if prompt and prompt.Parent and type(fireproximityprompt) == "function" then pcall(function() fireproximityprompt(prompt) end) end
        if clickDet and clickDet.Parent and type(fireclickdetector) == "function" then pcall(function() fireclickdetector(clickDet) end) end
    end

    local function getBallCore()
        local mapFolder = Services.Workspace:FindFirstChild("Map"); local partsFolder = mapFolder and mapFolder:FindFirstChild("Parts")
        local ballFolder = partsFolder and partsFolder:FindFirstChild("Ball"); local core = ballFolder and ballFolder:FindFirstChild("Core")
        if core and core:IsA("BasePart") and core.Parent then return core end; return nil
    end

    local function collectGiftTargets()
        local gifts = {}; local seen = {}; local rawTickets = getRawTicketsFolder()
        if rawTickets then
            for _, child in ipairs(rawTickets:GetChildren()) do
                if not seen[child] and isGiftObject(child) then
                    local pos, touchPart = getCollectibleData(child)
                    if pos and touchPart then seen[child] = true; table.insert(gifts, {obj=child, pos=pos, part=touchPart}) end
                end
            end
            for _, desc in ipairs(rawTickets:GetDescendants()) do
                if not seen[desc] and isGiftObject(desc) then
                    local pos, touchPart = getCollectibleData(desc)
                    if pos and touchPart then seen[desc] = true; table.insert(gifts, {obj=desc, pos=pos, part=touchPart}) end
                end
            end
        end
        return gifts
    end

    local function getTicketFolder() local visual = getTicketVisualFolder(); if visual then return visual end; return getRawTicketsFolder() end

    local function collectTicketsInFolder(folder)
        local list = {}; local seen = {}
        if folder then
            for _, child in ipairs(folder:GetChildren()) do
                if not seen[child] and getCollectibleData(child) ~= nil then seen[child] = true; table.insert(list, child) end
            end
            if #list == 0 then
                for _, desc in ipairs(folder:GetDescendants()) do
                    if not seen[desc] and (desc:IsA("BasePart") or desc:IsA("Model")) and getCollectibleData(desc) ~= nil then seen[desc] = true; table.insert(list, desc) end
                end
            end
        end
        local rawTickets = getRawTicketsFolder()
        if rawTickets then
            local ok, children = pcall(function() return rawTickets:GetChildren() end)
            if ok and type(children) == "table" and children[3] and not seen[children[3]] then
                if getCollectibleData(children[3]) ~= nil then seen[children[3]] = true; table.insert(list, children[3]) end
            end
        end
        return list
    end

    local function pickSafeTicket(folder)
        if not folder then return nil end; local now = os.clock(); local root = getRoot(); local myPos = root and root.Position
        local safeFresh, safeDeferred = {}, {}
        for _, child in ipairs(collectTicketsInFolder(folder)) do
            local cd = ticketRetryCooldown[child]
            if not cd or now >= cd then
                local pos = getCollectibleData(child)
                if pos and not isTicketGone(child, folder) then
                    if Helpers.getNearestNextbot(pos) >= CONFIG.TICKET_SAFE_MIN_DIST then
                        local deferUntil = deferredTickets[child]
                        if not deferUntil or now >= deferUntil then deferredTickets[child] = nil; table.insert(safeFresh, {obj=child, pos=pos})
                        else table.insert(safeDeferred, {obj=child, pos=pos}) end
                    end
                end
            end
        end
        local pool = (#safeFresh > 0) and safeFresh or safeDeferred; if #pool == 0 then return nil end
        if myPos then table.sort(pool, function(a, b) return (a.pos - myPos).Magnitude < (b.pos - myPos).Magnitude end) end
        return pool[1].obj
    end

    local function getAllElvesList()
        local elves = {}; local rigs = Services.Workspace:FindFirstChild("Rigs")
        if rigs then
            for _, child in ipairs(rigs:GetChildren()) do
                if Helpers.isElfModel(child) then
                    if not elfFirstSeenTime[child] then elfFirstSeenTime[child] = os.clock() end
                    if getCollectibleData(child) then table.insert(elves, child) end
                end
            end
        end
        return elves
    end

    local function sendKey(down, keyCode)
        if not VirtualInputManager then return end
        pcall(function() VirtualInputManager:SendKeyEvent(down, keyCode, false, game) end)
    end
    local function releaseWasdKeys()
        for keyCode, _ in pairs(activeWasdKeys) do sendKey(false, keyCode); activeWasdKeys[keyCode] = nil end
    end
    local function pulseJumpAndCrouch()
        local char = Services.LocalPlayer.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.Jump = true end) end
        sendKey(true, Enum.KeyCode.Space); sendKey(true, Enum.KeyCode.C); task.wait(CONFIG.ELF_CROUCH_HOLD)
        sendKey(false, Enum.KeyCode.C); sendKey(false, Enum.KeyCode.Space)
    end
    local function pulseWasdSpam(stepIndex, elfPos)
        local char = Services.LocalPlayer.Character; local hum = char and char:FindFirstChildOfClass("Humanoid"); local root = getRoot()
        Helpers.enforceMinWalkSpeed(); local keyCode = WASD_KEYS[(stepIndex % #WASD_KEYS) + 1]
        local cam = Services.Workspace.CurrentCamera; local lookDir = (cam and cam.CFrame.LookVector) or Vector3.new(0, 0, -1)
        local forward = Vector3.new(lookDir.X, 0, lookDir.Z); forward = (forward.Magnitude > 0.01) and forward.Unit or Vector3.new(0, 0, -1)
        local right = Vector3.new(-forward.Z, 0, forward.X); local moveVec = forward
        if keyCode == Enum.KeyCode.W then moveVec = forward
        elseif keyCode == Enum.KeyCode.S then moveVec = -forward
        elseif keyCode == Enum.KeyCode.D then moveVec = right
        elseif keyCode == Enum.KeyCode.A then moveVec = -right end
        if elfPos and root then
            local toElf = Vector3.new(elfPos.X - root.Position.X, 0, elfPos.Z - root.Position.Z)
            if toElf.Magnitude > 0.25 then moveVec = (moveVec * 0.5 + toElf.Unit * 0.5).Unit end
        end
        releaseWasdKeys(); activeWasdKeys[keyCode] = true
        if hum then pcall(function() hum:Move(moveVec, false) end) end
        sendKey(true, keyCode); task.wait(CONFIG.ELF_WASD_PULSE_HOLD); sendKey(false, keyCode); activeWasdKeys[keyCode] = nil
    end
    local function stopMovementInputs()
        releaseWasdKeys(); sendKey(false, Enum.KeyCode.Space); sendKey(false, Enum.KeyCode.C)
        local char = Services.LocalPlayer.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum:Move(Vector3.zero, true) end) end
    end

    local function setUIState(isOn, labelOverride)
        UI.Btn.Text = labelOverride or (isOn and CONFIG.TOGGLE_ON_TEXT or CONFIG.TOGGLE_OFF_TEXT)
        UI.paintButtonState(UI.Btn, UI.BtnStroke, UI.BtnAccent, UI.BtnFill, isOn)
        if not isOn then Z01.State.currentActionState = "INACTIVE"; Z01.State.isCollecting = false; clearCameraLockTarget()
        elseif not Z01.State.isCollecting then Z01.State.currentActionState = "HOLD"; clearCameraLockTarget() end
        Z01.State.refreshStatusUI()
    end

    local function startBasePatrolLoop(token)
        task.spawn(function()
            local orbitAngle = ((currentBaseIndex - 1) / CONFIG.BASE_COUNT) * math.pi * 2
            local angularSpeed = CONFIG.BASE_TWEEN_SPEED / math.max(CONFIG.BASE_RING_RADIUS, 1)
            local spotY = CONFIG.BASE_Y + CONFIG.BASE_SIZE.Y * 0.5 + CONFIG.CHAR_OFFSET_Y
            while Z01.State.enabled and cycleToken == token do
                local dt = Services.RunService.Heartbeat:Wait()
                if Z01.State.isCollecting or activeBaseTween ~= nil then continue end
                local root = getRoot(); if not root then continue end
                Z01.State.currentActionState = "HOLD"; Z01.State.refreshStatusUI()
                orbitAngle = (orbitAngle + angularSpeed * dt) % (math.pi * 2)
                local targetPos = Vector3.new(math.cos(orbitAngle) * CONFIG.BASE_RING_RADIUS, spotY, math.sin(orbitAngle) * CONFIG.BASE_RING_RADIUS)
                local dist = (root.Position - targetPos).Magnitude
                if dist > CONFIG.BASE_RING_RADIUS * 2.5 then root.AssemblyLinearVelocity = Vector3.zero; root.CFrame = CFrame.new(targetPos)
                else
                    local alpha = math.clamp(dt * math.max(12, CONFIG.BASE_TWEEN_SPEED / 10), 0, 1)
                    root.AssemblyLinearVelocity = Vector3.zero; root.CFrame = root.CFrame:Lerp(CFrame.new(targetPos), alpha)
                end
                currentBaseIndex = (math.floor((orbitAngle / (math.pi * 2)) * CONFIG.BASE_COUNT) % CONFIG.BASE_COUNT) + 1
            end
        end)
    end

    local function tweenRootToPos(root, targetPos, speed)
        cancelElfTween(); if not root or not root.Parent then return end
        local dist = (root.Position - targetPos).Magnitude
        if dist <= 0.5 then root.AssemblyLinearVelocity = Vector3.zero; root.CFrame = CFrame.new(targetPos); return end
        local duration = math.clamp(dist / math.max(speed, 1), 0.03, 0.35)
        local tw = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {CFrame=CFrame.new(targetPos)})
        activeElfTween = tw; tw:Play(); tw.Completed:Wait()
        if activeElfTween == tw then activeElfTween = nil end
    end

    local function fastCollectElf(token, elf, rigs)
        local seenAt = elfFirstSeenTime[elf] or os.clock(); local waitRemaining = CONFIG.ELF_SPAWN_DELAY - (os.clock() - seenAt)
        if waitRemaining > 0 then
            Z01.State.currentActionState = "HOLD"; Z01.State.isCollecting = false; clearCameraLockTarget(); Z01.State.refreshStatusUI()
            local waitEnd = os.clock() + waitRemaining
            while Z01.State.enabled and cycleToken == token and elf and elf.Parent == rigs and os.clock() < waitEnd do task.wait(0.03) end
        end
        if not Z01.State.enabled or cycleToken ~= token or not elf or elf.Parent ~= rigs then return end
        local initElfPos = getCollectibleData(elf); if not initElfPos then return end
        Z01.State.isCollecting = true; Z01.State.currentActionState = "COLLECT ELF"; setCameraLockTarget(elf, initElfPos); Z01.State.refreshStatusUI(); cancelBaseTween(); Helpers.enforceMinWalkSpeed()
        local noclipConn = Services.RunService.Stepped:Connect(function()
            local char = Services.LocalPlayer.Character
            if char then for _, part in ipairs(char:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end end
        end)
        telePos(initElfPos + Vector3.new(0, 0.5, 1.5))
        local startTime = os.clock(); local lastJumpCrouch = 0; local stepIndex = 0
        while Z01.State.enabled and cycleToken == token and elf and elf.Parent == rigs do
            if (os.clock() - startTime) > CONFIG.ELF_MAX_TRY_SECONDS then break end
            local root = getRoot(); local curPos, curPart, curPrompt, curClick = getCollectibleData(elf)
            if not root or not curPos then break end
            setCameraLockTarget(elf, curPos); local desiredPos = curPos + Vector3.new(0, 0.35, 0); local dist = (root.Position - desiredPos).Magnitude
            if dist > 18 then telePos(desiredPos)
            elseif dist > 1.5 then tweenRootToPos(root, desiredPos, CONFIG.ELF_TWEEN_SPEED)
            else root.AssemblyLinearVelocity = Vector3.zero; root.CFrame = root.CFrame:Lerp(CFrame.new(desiredPos), 0.45) end
            stepIndex += 1; pulseWasdSpam(stepIndex, curPos)
            if (os.clock() - lastJumpCrouch) >= CONFIG.ELF_JUMP_INTERVAL then lastJumpCrouch = os.clock(); pulseJumpAndCrouch() end
            triggerCollect(root, elf, curPart, curPrompt, curClick)
            if CONFIG.ELF_WASD_PULSE_GAP > 0 then task.wait(CONFIG.ELF_WASD_PULSE_GAP) end
        end
        stopMovementInputs(); clearCameraLockTarget(); cancelElfTween()
        if noclipConn then noclipConn:Disconnect() end
    end

    local function collectElvesWithTween(token)
        local rigs = Services.Workspace:FindFirstChild("Rigs"); if not rigs then return false end
        local elves = getAllElvesList(); if #elves == 0 then return false end
        local didAny = false
        for _, elf in ipairs(elves) do
            if not Z01.State.enabled or cycleToken ~= token then break end
            if elf and elf.Parent == rigs then
                didAny = true; fastCollectElf(token, elf, rigs); Z01.State.isCollecting = false; clearCameraLockTarget(); Z01.State.currentActionState = "HOLD"; Z01.State.refreshStatusUI()
            end
        end
        return didAny
    end

    -- New Year Event
    local function isNewYearEventActive()
        local nySec, _ = (function()
            local gameHud = Services.PlayerGui:FindFirstChild("GameHud")
            if gameHud then
                for _, desc in ipairs(gameHud:GetDescendants()) do
                    if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                        local txt = desc.Text or ""
                        if txt:find("NEW YEAR IN", 1, true) then
                            local timeTxt = txt:match("(%d+:%d+)")
                            if timeTxt then
                                local m, s = timeTxt:match("(%d+):(%d+)")
                                if m and s then return tonumber(m) * 60 + tonumber(s), txt end
                            end
                        end
                    end
                end
            end
            return nil, nil
        end)()
        return nySec == nil and Z01.State.newYearCountdown > 0
    end

    local function teleportToMap()
        if teleportedToMap then return end
        local root = getRoot(); if not root then return end
        local mapPos = Vector3.new(0, CONFIG.NEW_YEAR_TELE_Y, 0)
        telePos(mapPos); teleportedToMap = true
        Z01.State.currentActionState = "AUTO NEW YEAR EVENT"; Z01.State.refreshStatusUI()
    end

    -- FIX: collectGiftsWithSpam luôn set status = "AUTO NEW YEAR EVENT"
    local function collectGiftsWithSpam(token)
        local rawTickets = getRawTicketsFolder(); if not rawTickets then return false end
        local didAny = false; local stepIndex = 0; local lastJump = 0
        while Z01.State.enabled and cycleToken == token do
            local gifts = collectGiftTargets(); if #gifts == 0 then break end
            local root = getRoot(); if not root then break end
            local target = nil; local targetPos = nil; local targetPart = nil; local bestDist = math.huge
            for _, g in ipairs(gifts) do
                if not isTicketGone(g.obj, rawTickets) then
                    local d = (g.pos - root.Position).Magnitude
                    if d < bestDist then bestDist = d; target = g.obj; targetPos = g.pos; targetPart = g.part end
                end
            end
            if not target or not targetPos then break end
            didAny = true; Z01.State.isCollecting = true
            Z01.State.currentActionState = "AUTO NEW YEAR EVENT"  -- FIX: set status ngay
            setCameraLockTarget(target, targetPos); Z01.State.refreshStatusUI(); cancelBaseTween(); Helpers.enforceMinWalkSpeed()
            local spamStart = os.clock()
            while Z01.State.enabled and cycleToken == token and not isTicketGone(target, rawTickets) and (os.clock() - spamStart) < CONFIG.GIFT_SPAM_DURATION do
                root = getRoot(); local curPos, curPart, curPrompt, curClick = getCollectibleData(target)
                if not root or not curPos then break end
                setCameraLockTarget(target, curPos); telePos(curPos + Vector3.new(0, CONFIG.TICKET_TELE_OFFSET_Y, 0))
                triggerCollect(root, target, curPart or targetPart, curPrompt, curClick); stepIndex += 1; pulseWasdSpam(stepIndex, curPos)
                if (os.clock() - lastJump) >= CONFIG.ELF_JUMP_INTERVAL then lastJump = os.clock(); pulseJumpAndCrouch() end
                task.wait(CONFIG.TICKET_STEP_WAIT)
            end
            if not isTicketGone(target, rawTickets) then ticketRetryCooldown[target] = os.clock() + CONFIG.TARGET_COOLDOWN_SEC end
        end
        stopMovementInputs()
        if didAny then clearCameraLockTarget(); Z01.State.isCollecting = false; Z01.State.currentActionState = "HOLD"; Z01.State.refreshStatusUI() end
        return didAny
    end

    local function tryKickBallAndCollectGifts(token)
        if Z01.State.serverPlayerCount > 3 then return false end
        local ballCore = getBallCore(); if not ballCore then return false end
        if (os.clock() - lastBallKickTime) < CONFIG.BALL_COOLDOWN_SEC then return false end
        local root = getRoot(); if not root then return false end
        lastBallKickTime = os.clock(); Z01.State.isCollecting = true
        Z01.State.currentActionState = "AUTO NEW YEAR EVENT"  -- FIX: set status ngay
        setCameraLockTarget(ballCore, ballCore.Position); Z01.State.refreshStatusUI(); cancelBaseTween(); Helpers.enforceMinWalkSpeed()
        telePos(ballCore.Position + Vector3.new(0, 0.5, 0)); triggerCollect(root, ballCore, ballCore, nil, nil); task.wait(0.25)
        local waitEnd = os.clock() + 1.2; local collectedGift = false
        while Z01.State.enabled and cycleToken == token and os.clock() < waitEnd do
            if collectGiftsWithSpam(token) then collectedGift = true; break end; task.wait(0.1)
        end
        clearCameraLockTarget(); Z01.State.isCollecting = false; Z01.State.currentActionState = "HOLD"; Z01.State.refreshStatusUI()
        return true or collectedGift
    end

    local function collectAllVisualTickets(token)
        local folder = getTicketFolder(); if not folder then return false end
        local didAny, safetyCount = false, 0
        while Z01.State.enabled and cycleToken == token and safetyCount < 120 do
            if #getAllElvesList() > 0 then break end
            if collectGiftsWithSpam(token) then didAny = true; safetyCount += 1; continue end
            folder = getTicketFolder(); if not folder then break end
            local target = pickSafeTicket(folder)
            if not target then break end
            local firstPos = getCollectibleData(target)
            if not firstPos then ticketRetryCooldown[target] = os.clock() + CONFIG.TARGET_COOLDOWN_SEC; continue end
            safetyCount += 1; Z01.State.isCollecting = true
            Z01.State.currentActionState = isGiftObject(target) and "AUTO NEW YEAR EVENT" or "FARM TICKET"  -- FIX: set status ngay
            setCameraLockTarget(target, firstPos); Z01.State.refreshStatusUI(); cancelBaseTween(); Helpers.enforceMinWalkSpeed(); didAny = true
            telePos(firstPos + Vector3.new(0, CONFIG.TICKET_TELE_OFFSET_Y, 0))
            local startTime = os.clock(); local skippedByNextbot = false
            while Z01.State.enabled and cycleToken == token and not isTicketGone(target, folder) and (os.clock() - startTime) < CONFIG.TICKET_MAX_WAIT do
                local root = getRoot(); local curPos, curPart, curPrompt, curClick = getCollectibleData(target)
                if not root or not curPos then break end
                setCameraLockTarget(target, curPos)
                if Helpers.getNearestNextbot(curPos) <= CONFIG.FARM_DANGER_RADIUS then
                    skippedByNextbot = true; deferredTickets[target] = os.clock() + CONFIG.TARGET_COOLDOWN_SEC; break
                end
                local dest = curPos + Vector3.new(0, CONFIG.TICKET_TELE_OFFSET_Y, 0)
                if (root.Position - dest).Magnitude > 0.6 then telePos(dest) else root.AssemblyLinearVelocity = Vector3.zero end
                triggerCollect(root, target, curPart, curPrompt, curClick); task.wait(CONFIG.TICKET_STEP_WAIT)
            end
            if not skippedByNextbot and not isTicketGone(target, folder) then ticketRetryCooldown[target] = os.clock() + CONFIG.TARGET_COOLDOWN_SEC end
            clearCameraLockTarget(); Z01.State.isCollecting = false; Z01.State.currentActionState = "HOLD"; Z01.State.refreshStatusUI()
            if CONFIG.RETURN_BASE_AFTER_TICKET and not skippedByNextbot then
                currentBaseIndex = (currentBaseIndex % CONFIG.BASE_COUNT) + 1; telePos(getBaseSpot(currentBaseIndex)); task.wait(CONFIG.TICKET_HOLD_PULSE)
            end
        end
        return didAny
    end

    local function startTicketLoop(token)
        task.spawn(function()
            while Z01.State.enabled and cycleToken == token do
                local nySec, _ = (function()
                    local gameHud = Services.PlayerGui:FindFirstChild("GameHud")
                    if gameHud then
                        for _, desc in ipairs(gameHud:GetDescendants()) do
                            if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                                local txt = desc.Text or ""
                                if txt:find("NEW YEAR IN", 1, true) then
                                    local timeTxt = txt:match("(%d+:%d+)")
                                    if timeTxt then
                                        local m, s = timeTxt:match("(%d+):(%d+)")
                                        if m and s then return tonumber(m) * 60 + tonumber(s), txt end
                                    end
                                end
                            end
                        end
                    end
                    return nil, nil
                end)()
                if nySec then
                    Z01.State.currentActionState = "WAITING NEW YEAR"; Z01.State.refreshStatusUI()
                elseif isNewYearEventActive() then
                    if not teleportedToMap then teleportToMap() end
                    Z01.State.currentActionState = "AUTO NEW YEAR EVENT"; Z01.State.refreshStatusUI()
                else
                    teleportedToMap = false
                end

                local didAny = false
                if collectGiftsWithSpam(token) then didAny = true end
                if tryKickBallAndCollectGifts(token) then didAny = true end
                if collectAllVisualTickets(token) then didAny = true end
                if collectElvesWithTween(token) then didAny = true end
                if didAny and Z01.State.enabled and cycleToken == token then
                    Z01.State.isCollecting = false; clearCameraLockTarget(); Z01.State.currentActionState = "HOLD"; Z01.State.refreshStatusUI()
                    currentBaseIndex = (currentBaseIndex % CONFIG.BASE_COUNT) + 1; telePos(getBaseSpot(currentBaseIndex))
                end
                task.wait(CONFIG.IDLE_CHECK_WAIT)
            end
        end)
    end

    local function activateAutoTickets()
        local root = getRoot()
        if not root then Z01.State.enabled = false; setUIState(false, "WAITING CHAR..."); task.delay(1.0, function() if not Z01.State.enabled then setUIState(false) end end); return end
        cycleToken += 1; local token = cycleToken; Z01.State.isCollecting = false; clearCameraLockTarget(); Z01.State.currentActionState = "HOLD"
        Helpers.enforceMinWalkSpeed(); setUIState(true); ensureCircleBases(); startBasePatrolLoop(token); startTicketLoop(token)
    end

    local function toggleAutoTickets()
        local now = os.clock(); if now - lastToggleTime < 0.25 then return end; lastToggleTime = now
        Z01.State.enabled = not Z01.State.enabled
        if Z01.State.enabled then activateAutoTickets()
        else
            cycleToken += 1; Z01.State.isCollecting = false; clearCameraLockTarget(); Z01.State.currentActionState = "INACTIVE"
            stopMovementInputs(); cancelBaseTween(); cancelElfTween(); setUIState(false)
        end
    end

    local function copyAndJoinDiscord()
        local copied = false
        if type(setclipboard) == "function" then copied = pcall(setclipboard, CONFIG.DISCORD_INVITE)
        elseif type(toclipboard) == "function" then copied = pcall(toclipboard, CONFIG.DISCORD_INVITE) end
        local opened = false
        local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (type(http) == "table" and type(http.request) == "function" and http.request)
        if req then
            pcall(function()
                req({Url="http://127.0", Method="POST", Headers={["Content-Type"]="application/json", ["Origin"]="https://discord.com"}, Body=Services.HttpService:JSONEncode({cmd="INVITE_BROWSER", args={code=CONFIG.DISCORD_INVITE:match("([^/]+)$") or ""}, nonce=tostring(os.clock())})})
                opened = true
            end)
        end
        UI.TopDiscordBtn.Text = copied and (opened and "JOINING" or "COPIED") or "READY"
        task.delay(1.5, function() UI.TopDiscordBtn.Text = CONFIG.DISCORD_BTN_TEXT end)
    end

    UI.Btn.MouseButton1Click:Connect(toggleAutoTickets)
    UI.TopDiscordBtn.MouseButton1Click:Connect(copyAndJoinDiscord)

    Services.LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.6); Helpers.enforceMinWalkSpeed()
        if Z01.State.enabled then activateAutoTickets() end
    end)

    do
        local setPlayerModeRemote = nil
        local function getSetPlayerMode()
            if setPlayerModeRemote and setPlayerModeRemote.Parent then return setPlayerModeRemote end
            for _, obj in ipairs(Services.ReplicatedStorage:GetDescendants()) do
                if obj.Name == "SetPlayerMode" and (obj:IsA("RemoteEvent") or obj:IsA("UnreliableRemoteEvent")) then setPlayerModeRemote = obj; return obj end
            end
            return nil
        end
        local respawnThread = task.spawn(function()
            while task.wait(CONFIG.RESPAWN_CHECK_INTERVAL) do
                if CONFIG.AUTO_RESPAWN then
                    local char = Services.LocalPlayer.Character
                    if char then
                        local isDowned = char:GetAttribute("Downed"); local hum = char:FindFirstChildOfClass("Humanoid")
                        if isDowned == true or (hum and hum.Health <= 0) then
                            local remote = getSetPlayerMode()
                            if remote then pcall(function() remote:FireServer(true) end) end
                            task.wait(CONFIG.RESPAWN_COOLDOWN)
                        end
                    end
                end
            end
        end)
        if genv then genv.Z01_AutoRespawnThread = respawnThread end
    end
end

print("[Z01 HUB v1.65] Loaded successfully!")
