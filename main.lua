-- ==================== PART 1: UI & CONFIG ====================

local function resolveBackgroundAsset(val, fileName)
    if type(val) ~= "string" and type(val) ~= "number" then return "" end
    local s = tostring(val):match("^%s*(.-)%s*$")
    if s == "" then return "" end
    if s:find("rbxassetid://", 1, true) or s:find("rbxasset://", 1, true) then return s end
    if s:find("^https?://") then
        if type(writefile) ~= "function" or type(getcustomasset) ~= "function" then return "" end
        local targetFile = (type(fileName) == "string") and fileName:match("^%s*(.-)%s*$") or ""
        if targetFile == "" then return "" end
        
        local req = (type(request) == "function" and request)
            or (type(http_request) == "function" and http_request)
            or (type(http) == "table" and type(http.request) == "function" and http.request)
            or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
        local body = nil
        if req then
            local ok, res = pcall(req, { Url = s, Method = "GET", Headers = { ["User-Agent"] = "Roblox/WinInet" } })
            if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" and #res.Body > 0 then
                body = res.Body
            end
        end
        if not body then pcall(function() body = game:HttpGet(s) end) end
        if not body or #body == 0 then return "" end
        if not pcall(writefile, targetFile, body) then return "" end
        local okAsset, asset = pcall(getcustomasset, targetFile)
        if okAsset and type(asset) == "string" and asset ~= "" then return asset end
        warn("[Z01-BG] getcustomasset fail:", tostring(asset))
        return ""
    end
    local digits = s:match("%d+")
    return digits and ("rbxassetid://" .. digits) or ""
end

local OVERRIDE = (type(getgenv) == "function" and type(getgenv()) == "table" and getgenv().Z01_CONFIG_OVERRIDE) or {}
if type(OVERRIDE) ~= "table" then OVERRIDE = {} end

local RESOLVED_BG = resolveBackgroundAsset(
    OVERRIDE.BG_IMAGE_ID or OVERRIDE.UI_IMAGE_ID or OVERRIDE.BG_ID or "",
    OVERRIDE.BG_IMAGE_FILE
)

local CONFIG = {
    SCRIPT_NAME = "Z-01 HUB", SCRIPT_TAG = "PREMIUM", SCRIPT_VERSION = "v1.4",
    TOGGLE_OFF_TEXT = "AUTO TICKETS : OFF", TOGGLE_ON_TEXT = "AUTO TICKETS : ON",
    ANTILAG_OFF_TEXT = "ANTI LAG : OFF", ANTILAG_ON_TEXT = "ANTI LAG : ON",
    VISION_OFF_TEXT = "CLEAR VISION : OFF", VISION_ON_TEXT = "CLEAR VISION : ON",
    ESP_OFF_TEXT = "ESP PLAYER / NEXTBOT : OFF", ESP_ON_TEXT = "ESP PLAYER / NEXTBOT : ON",
    TIMER_OFF_TEXT = "TIMER : OFF", TIMER_ON_TEXT = "TIMER : ON",
    HOP_BTN_TEXT = "Hop Sever", DISCORD_BTN_TEXT = "DISCORD",
    DISCORD_INVITE = "https://discord.gg/jGYuauywVy",
    BG_IMAGE_ID = RESOLVED_BG,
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
    BASE_HOP_DURATION = 0.45, BALL_COOLDOWN_SEC = 2.5,
    GIFT_SPAM_DURATION = 3.0, CAM_LOCK_ENABLED = true,
    CAM_LOCK_LERP = 0.36, CAM_HEIGHT_OFFSET = 1.6,
    ELF_SPAWN_DELAY = 0.45, ELF_TWEEN_SPEED = 720,
    ELF_MAX_TRY_SECONDS = 4.5, ELF_WASD_PULSE_HOLD = 0.05,
    ELF_WASD_PULSE_GAP = 0.02, ELF_JUMP_INTERVAL = 0.22,
    ELF_CROUCH_HOLD = 0.08, ROUND_DURATION = 180,
    AUTO_RESPAWN = true, RESPAWN_CHECK_INTERVAL = 0.25,
    RESPAWN_COOLDOWN = 0.6, IDLE_CHECK_WAIT = 0.03,
    STATS_UPDATE_INTERVAL = 0.5, ANTI_AFK_INTERVAL = 1200,
}

-- Services & Utilities
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local function safeGetGuiParent()
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and res then return res end
    end
    local okCore, core = pcall(function() return CoreGui end)
    if okCore and core then return core end
    return Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

local VirtualInputManager = nil
pcall(function() VirtualInputManager = game:GetService("VirtualInputManager") end)

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function clearESP()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == CONFIG.ESP_TAG_NAME or obj.Name == CONFIG.ESP_HL_NAME then
            pcall(function() obj:Destroy() end)
        end
    end
end

-- Cleanup old UI
for _, oldName in ipairs({ "AutoTicketsUI", CONFIG.UI_NAME }) do
    local g = PlayerGui:FindFirstChild(oldName)
    if g then pcall(function() g:Destroy() end) end
end
pcall(function()
    for _, container in ipairs({ safeGetGuiParent(), CoreGui, PlayerGui }) do
        if container then
            for _, oldName in ipairs({ "Z01_AutoRespawnUI", "EvadeMiniTimer" }) do
                local oldGui = container:FindFirstChild(oldName)
                if oldGui then pcall(function() oldGui:Destroy() end) end
            end
        end
    end
end)
for _, oldFolder in ipairs({ "VelaSkyBases", "VelaUndergroundBase", "VelaSquareBase", CONFIG.BASE_FOLDER_NAME }) do
    local f = Workspace:FindFirstChild(oldFolder) or (Workspace.CurrentCamera and Workspace.CurrentCamera:FindFirstChild(oldFolder))
    if f then pcall(function() f:Destroy() end) end
end
clearESP()

-- Anti-AFK Setup
local genv = (type(getgenv) == "function" and type(getgenv()) == "table") and getgenv() or nil
if genv then
    for _, key in ipairs({ "VelaAntiAfkConn", "Z01_ESP_Conn", "Z01_Speed_Conn", "Z01_CamLock_Conn" }) do
        if genv[key] then pcall(function() genv[key]:Disconnect() end); genv[key] = nil end
    end
    if genv.Z01_AutoRespawnThread then pcall(function() task.cancel(genv.Z01_AutoRespawnThread) end); genv.Z01_AutoRespawnThread = nil end
    genv.VelaAntiAfkConn = LocalPlayer.Idled:Connect(function()
        pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
    end)
else
    LocalPlayer.Idled:Connect(function()
        pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
    end)
end

-- Color & UI Helpers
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

local C_BG = Color3.fromRGB(11, 15, 24)
local C_PANEL = Color3.fromRGB(19, 25, 38)
local C_PANEL_DARK = Color3.fromRGB(15, 20, 31)
local C_GOLD = Color3.fromRGB(255, 214, 96)
local C_GOLD_FILL = Color3.fromRGB(82, 62, 18)
local C_ICE = Color3.fromRGB(130, 232, 255)
local C_ICE_FILL = Color3.fromRGB(24, 62, 82)
local C_GRAY_STATUS = Color3.fromRGB(235, 238, 245)
local C_DISCORD_BG = Color3.fromRGB(78, 92, 204)
local C_DISCORD_BORDER = Color3.fromRGB(138, 154, 230)
local C_SNOW = Color3.fromRGB(245, 250, 255)
local C_SUB = Color3.fromRGB(255, 255, 255)
local C_VER = Color3.fromRGB(112, 128, 152)
local C_RAIL = z01_toColor3(CONFIG and CONFIG.RAIL_COLOR_OVERRIDE, C_ICE)

local function colorToHex(c)
    return string.format("#%02X%02X%02X", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

local HOME_POS = UDim2.new(0, 16, 0, 82)
local EXPANDED_SIZE = UDim2.new(0, 296, 0, 314)
local COLLAPSED_SIZE = UDim2.new(0, 286, 0, 42)

-- Main UI Creation
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = CONFIG.UI_NAME; ScreenGui.ResetOnSpawn = false; ScreenGui.IgnoreGuiInset = true
ScreenGui.AutoLocalize = false; ScreenGui.DisplayOrder = 999; ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local Card = Instance.new("Frame"); Card.Name = "MainCard"; Card.AnchorPoint = Vector2.new(0, 0)
Card.Position = UDim2.new(0, -340, 0, HOME_POS.Y.Offset); Card.Size = EXPANDED_SIZE
Card.BackgroundColor3 = C_BG; Card.BackgroundTransparency = CONFIG.BG_IMAGE_ID ~= "" and 0.25 or 0.04
Card.BorderSizePixel = 0; Card.ClipsDescendants = true; Card.ZIndex = 10; Card.Parent = ScreenGui

local CardCorner = Instance.new("UICorner"); CardCorner.CornerRadius = UDim.new(0, 14); CardCorner.Parent = Card
local CardStroke = Instance.new("UIStroke"); CardStroke.Thickness = 1.5; CardStroke.Transparency = 0.15; CardStroke.Color = C_RAIL; CardStroke.Parent = Card

local CardBgImage = Instance.new("ImageLabel"); CardBgImage.Name = "CustomBackground"
CardBgImage.Size = UDim2.new(1, 0, 1, 0); CardBgImage.BackgroundTransparency = 1; CardBgImage.Image = CONFIG.BG_IMAGE_ID
CardBgImage.ImageTransparency = CONFIG.BG_IMAGE_TRANSPARENCY; CardBgImage.ScaleType = Enum.ScaleType.Crop
CardBgImage.Visible = CONFIG.BG_IMAGE_ID ~= ""; CardBgImage.ZIndex = 11; CardBgImage.Parent = Card
Instance.new("UICorner", CardBgImage).CornerRadius = UDim.new(0, 14)

local Rail = Instance.new("Frame"); Rail.Name = "LeftRail"; Rail.Size = UDim2.new(0, 4, 1, -14)
Rail.Position = UDim2.new(0, 9, 0, 7); Rail.BackgroundColor3 = C_RAIL; Rail.BorderSizePixel = 0; Rail.ZIndex = 14; Rail.Parent = Card
Instance.new("UICorner", Rail).CornerRadius = UDim.new(1, 0)

local HeaderBg = Instance.new("Frame"); HeaderBg.Name = "HubTitleBackground"
HeaderBg.Position = UDim2.new(0, 16, 0, 4); HeaderBg.Size = UDim2.new(1, -20, 0, 34)
HeaderBg.BackgroundColor3 = C_BG; HeaderBg.BackgroundTransparency = 0; HeaderBg.BorderSizePixel = 0; HeaderBg.ZIndex = 13; HeaderBg.Parent = Card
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
TitleLbl.TextColor3 = C_SNOW; TitleLbl.TextXAlignment = Enum.TextXAlignment.Left; TitleLbl.ZIndex = 15; TitleLbl.Parent = HeaderLeft

local VersionLbl = Instance.new("TextLabel"); VersionLbl.Name = "VersionLbl"; VersionLbl.LayoutOrder = 2
VersionLbl.AutomaticSize = Enum.AutomaticSize.X; VersionLbl.Size = UDim2.new(0, 0, 1, 0); VersionLbl.BackgroundTransparency = 1
VersionLbl.Text = CONFIG.SCRIPT_VERSION; VersionLbl.Font = Enum.Font.GothamMedium; VersionLbl.TextSize = 9.5
VersionLbl.TextColor3 = C_VER; VersionLbl.TextXAlignment = Enum.TextXAlignment.Left; VersionLbl.ZIndex = 15; VersionLbl.Parent = HeaderLeft

local TagPill = Instance.new("Frame"); TagPill.Name = "PremiumPill"; TagPill.LayoutOrder = 3
TagPill.Size = UDim2.new(0, 50, 0, 18); TagPill.BackgroundColor3 = C_GOLD_FILL; TagPill.BorderSizePixel = 0; TagPill.ZIndex = 15; TagPill.Parent = HeaderLeft
Instance.new("UICorner", TagPill).CornerRadius = UDim.new(0, 6)
local TagStroke = Instance.new("UIStroke"); TagStroke.Color = C_GOLD; TagStroke.Thickness = 1; TagStroke.Transparency = 0.25; TagStroke.Parent = TagPill
local TagText = Instance.new("TextLabel"); TagText.Size = UDim2.new(1, 0, 1, 0); TagText.BackgroundTransparency = 1
TagText.Text = CONFIG.SCRIPT_TAG; TagText.Font = Enum.Font.GothamBold; TagText.TextSize = 8; TagText.TextColor3 = C_GOLD; TagText.ZIndex = 16; TagText.Parent = TagPill

local HeaderRight = Instance.new("Frame"); HeaderRight.Name = "HeaderRight"; HeaderRight.AnchorPoint = Vector2.new(1, 0.5)
HeaderRight.Position = UDim2.new(1, 0, 0.5, 0); HeaderRight.Size = UDim2.new(0, 112, 1, 0)
HeaderRight.BackgroundTransparency = 1; HeaderRight.ZIndex = 16; HeaderRight.Parent = Header
local HeaderRightLayout = Instance.new("UIListLayout"); HeaderRightLayout.FillDirection = Enum.FillDirection.Horizontal
HeaderRightLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right; HeaderRightLayout.VerticalAlignment = Enum.VerticalAlignment.Center
HeaderRightLayout.SortOrder = Enum.SortOrder.LayoutOrder; HeaderRightLayout.Padding = UDim.new(0, 6); HeaderRightLayout.Parent = HeaderRight

local TopDiscordBtn = Instance.new("TextButton"); TopDiscordBtn.Name = "TopDiscordBtn"; TopDiscordBtn.LayoutOrder = 1
TopDiscordBtn.Size = UDim2.new(0, 68, 0, 24); TopDiscordBtn.BackgroundColor3 = C_DISCORD_BG; TopDiscordBtn.Text = CONFIG.DISCORD_BTN_TEXT
TopDiscordBtn.Font = Enum.Font.GothamMedium; TopDiscordBtn.TextSize = 10; TopDiscordBtn.TextColor3 = C_SNOW
TopDiscordBtn.AutoButtonColor = false; TopDiscordBtn.Active = true; TopDiscordBtn.ZIndex = 16; TopDiscordBtn.Parent = HeaderRight
Instance.new("UICorner", TopDiscordBtn).CornerRadius = UDim.new(0, 7)
local TopDiscordStroke = Instance.new("UIStroke"); TopDiscordStroke.Color = C_DISCORD_BORDER; TopDiscordStroke.Thickness = 1; TopDiscordStroke.Transparency = 0.35; TopDiscordStroke.Parent = TopDiscordBtn
local TopDiscordScale = Instance.new("UIScale"); TopDiscordScale.Parent = TopDiscordBtn

local Badge = Instance.new("Frame"); Badge.Name = "StatusBadge"; Badge.LayoutOrder = 2
Badge.Size = UDim2.new(0, 78, 0, 22); Badge.BackgroundColor3 = C_PANEL_DARK; Badge.BorderSizePixel = 0
Badge.Visible = false; Badge.ClipsDescendants = true; Badge.ZIndex = 16; Badge.Parent = HeaderRight
Instance.new("UICorner", Badge).CornerRadius = UDim.new(1, 0)
local BadgeStroke = Instance.new("UIStroke"); BadgeStroke.Color = C_GRAY_STATUS; BadgeStroke.Thickness = 1; BadgeStroke.Transparency = 0.25; BadgeStroke.Parent = Badge
local Dot = Instance.new("Frame"); Dot.Size = UDim2.new(0, 5, 0, 5); Dot.Position = UDim2.new(0, 7, 0.5, -2.5)
Dot.BackgroundColor3 = C_GRAY_STATUS; Dot.BorderSizePixel = 0; Dot.ZIndex = 17; Dot.Parent = Badge
Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)
local BadgeText = Instance.new("TextLabel"); BadgeText.Size = UDim2.new(1, -18, 1, 0); BadgeText.Position = UDim2.new(0, 15, 0, 0)
BadgeText.BackgroundTransparency = 1; BadgeText.Text = "INACTIVE"; BadgeText.Font = Enum.Font.GothamBold
BadgeText.TextSize = 8; BadgeText.TextScaled = true; BadgeText.TextColor3 = C_GRAY_STATUS
BadgeText.TextXAlignment = Enum.TextXAlignment.Left; BadgeText.ZIndex = 17; BadgeText.Parent = Badge
local BadgeTextConstraint = Instance.new("UITextSizeConstraint"); BadgeTextConstraint.MinTextSize = 6; BadgeTextConstraint.MaxTextSize = 8.5; BadgeTextConstraint.Parent = BadgeText

local MinBtn = Instance.new("TextButton"); MinBtn.Name = "MinimizeBtn"; MinBtn.LayoutOrder = 3
MinBtn.Size = UDim2.new(0, 26, 0, 26); MinBtn.BackgroundColor3 = C_PANEL; MinBtn.Text = "—"; MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14; MinBtn.TextColor3 = C_SNOW; MinBtn.AutoButtonColor = false; MinBtn.Active = true; MinBtn.ZIndex = 17; MinBtn.Parent = HeaderRight
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 7)
local MinBtnStroke = Instance.new("UIStroke"); MinBtnStroke.Color = C_RAIL; MinBtnStroke.Thickness = 1.1; MinBtnStroke.Transparency = 0.25; MinBtnStroke.Parent = MinBtn

local BodyFrame = Instance.new("Frame"); BodyFrame.Name = "BodyFrame"
BodyFrame.Position = UDim2.new(0, 19, 0, 40); BodyFrame.Size = UDim2.new(1, -26, 1, -46)
BodyFrame.BackgroundTransparency = 1; BodyFrame.ZIndex = 12; BodyFrame.Parent = Card

local MetaRow = Instance.new("Frame"); MetaRow.Size = UDim2.new(1, 0, 0, 16); MetaRow.BackgroundTransparency = 1; MetaRow.ZIndex = 12; MetaRow.Parent = BodyFrame
local MetaLbl = Instance.new("TextLabel"); MetaLbl.Size = UDim2.new(1, 0, 1, 0); MetaLbl.BackgroundTransparency = 1; MetaLbl.RichText = true
MetaLbl.Text = string.format('FPS --  •  PING --ms  •  <font color="%s">INACTIVE</font>', colorToHex(C_GRAY_STATUS))
MetaLbl.Font = Enum.Font.GothamBold; MetaLbl.TextSize = 10; MetaLbl.TextColor3 = C_SUB; MetaLbl.TextXAlignment = Enum.TextXAlignment.Left; MetaLbl.ZIndex = 12; MetaLbl.Parent = MetaRow

local StatsRow = Instance.new("Frame"); StatsRow.Name = "StatsRow"; StatsRow.Position = UDim2.new(0, 0, 0, 18)
StatsRow.Size = UDim2.new(1, 0, 0, 42); StatsRow.BackgroundTransparency = 1; StatsRow.ZIndex = 12; StatsRow.Parent = BodyFrame
local StatsGrid = Instance.new("UIGridLayout"); StatsGrid.CellSize = UDim2.new(0.318, 0, 1, 0); StatsGrid.CellPadding = UDim2.new(0.023, 0, 0, 0)
StatsGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center; StatsGrid.SortOrder = Enum.SortOrder.LayoutOrder; StatsGrid.Parent = StatsRow

local function createStatCard(order, titleText, valueColor)
    local box = Instance.new("Frame"); box.LayoutOrder = order; box.BackgroundColor3 = C_PANEL_DARK
    box.BackgroundTransparency = CONFIG.BG_IMAGE_ID ~= "" and 0.25 or 0; box.BorderSizePixel = 0; box.ZIndex = 13; box.Parent = StatsRow
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 9)
    local stroke = Instance.new("UIStroke"); stroke.Color = valueColor; stroke.Thickness = 1; stroke.Transparency = 0.65; stroke.Parent = box
    local topLbl = Instance.new("TextLabel"); topLbl.Size = UDim2.new(1, -4, 0, 13); topLbl.Position = UDim2.new(0, 2, 0, 4)
    topLbl.BackgroundTransparency = 1; topLbl.Text = titleText; topLbl.Font = Enum.Font.GothamBold; topLbl.TextSize = 8.5; topLbl.TextColor3 = C_SUB; topLbl.ZIndex = 14; topLbl.Parent = box
    local valLbl = Instance.new("TextLabel"); valLbl.Size = UDim2.new(1, -4, 0, 18); valLbl.Position = UDim2.new(0, 2, 0, 19)
    valLbl.BackgroundTransparency = 1; valLbl.Text = "--"; valLbl.Font = Enum.Font.GothamBlack; valLbl.TextSize = 13; valLbl.TextScaled = true; valLbl.TextColor3 = valueColor; valLbl.ZIndex = 14; valLbl.Parent = box
    local constraint = Instance.new("UITextSizeConstraint"); constraint.MinTextSize = 9; constraint.MaxTextSize = 14; constraint.Parent = valLbl
    return valLbl
end

local LvValLbl = createStatCard(1, "LEVEL", C_ICE)
local TicketValLbl = createStatCard(2, "TICKETS", C_GOLD)
local GainedValLbl = createStatCard(3, "COLLECTED", C_ICE); GainedValLbl.Text = "+0"

local ActionScroll = Instance.new("ScrollingFrame"); ActionScroll.Name = "ActionScroll"
ActionScroll.Position = UDim2.new(0, 0, 0, 66); ActionScroll.Size = UDim2.new(1, 0, 1, -66); ActionScroll.BackgroundTransparency = 1
ActionScroll.BorderSizePixel = 0; ActionScroll.ScrollBarThickness = 3; ActionScroll.ScrollBarImageColor3 = C_RAIL
ActionScroll.ScrollingDirection = Enum.ScrollingDirection.Y; ActionScroll.ElasticBehavior = Enum.ElasticBehavior.Always
ActionScroll.CanvasSize = UDim2.new(0, 0, 0, 260); ActionScroll.ClipsDescendants = true; ActionScroll.ZIndex = 13; ActionScroll.Parent = BodyFrame
local ActionList = Instance.new("UIListLayout"); ActionList.Padding = UDim.new(0, 6); ActionList.HorizontalAlignment = Enum.HorizontalAlignment.Center
ActionList.SortOrder = Enum.SortOrder.LayoutOrder; ActionList.Parent = ActionScroll

local function createActionButton(name, order, height, accentColor, fillColor, defaultText)
    local b = Instance.new("TextButton"); b.Name = name; b.LayoutOrder = order; b.Size = UDim2.new(1, -6, 0, height)
    b.BackgroundColor3 = C_PANEL; b.BackgroundTransparency = CONFIG.BG_IMAGE_ID ~= "" and 0.22 or 0; b.TextColor3 = accentColor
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
        BackgroundColor3 = isOn and fillColor or C_PANEL, TextColor3 = accentColor,
    }):Play()
    stroke.Color = accentColor; stroke.Thickness = isOn and 1.6 or 1.2
end

local Btn, BtnStroke, BtnScale, BtnAccent, BtnFill = createActionButton("ToggleBtn", 1, 36, C_GOLD, C_GOLD_FILL, CONFIG.TOGGLE_OFF_TEXT)
local AntiLagBtn, AntiLagStroke, AntiLagScale, AntiLagAccent, AntiLagFill = createActionButton("AntiLagBtn", 2, 36, C_ICE, C_ICE_FILL, CONFIG.ANTILAG_OFF_TEXT)
local VisionBtn, VisionStroke, VisionScale, VisionAccent, VisionFill = createActionButton("VisionBtn", 3, 36, C_ICE, C_ICE_FILL, CONFIG.VISION_OFF_TEXT)
local EspBtn, EspStroke, EspScale, EspAccent, EspFill = createActionButton("EspBtn", 4, 36, C_ICE, C_ICE_FILL, CONFIG.ESP_OFF_TEXT)
local TimerBtn, TimerStroke, TimerScale, TimerAccent, TimerFill = createActionButton("TimerBtn", 5, 36, C_ICE, C_ICE_FILL, CONFIG.TIMER_OFF_TEXT)
local HopServerBtn, HopServerStroke, HopServerScale, HopServerAccent, HopServerFill = createActionButton("HopServerBtn", 6, 36, C_ICE, C_ICE_FILL, CONFIG.HOP_BTN_TEXT)

ActionScroll.CanvasSize = UDim2.new(0, 0, 0, ActionList.AbsoluteContentSize.Y + 8)
ActionList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ActionScroll.CanvasSize = UDim2.new(0, 0, 0, ActionList.AbsoluteContentSize.Y + 8)
end)

local function bindPressAnim(btn, scale)
    btn.MouseButton1Down:Connect(function() TweenService:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.96 }):Play() end)
    btn.MouseButton1Up:Connect(function() TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play() end)
    btn.MouseLeave:Connect(function() TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play() end)
end

bindPressAnim(Btn, BtnScale); bindPressAnim(AntiLagBtn, AntiLagScale); bindPressAnim(VisionBtn, VisionScale)
bindPressAnim(EspBtn, EspScale); bindPressAnim(TimerBtn, TimerScale); bindPressAnim(HopServerBtn, HopServerScale); bindPressAnim(TopDiscordBtn, TopDiscordScale)

local CardScale = Instance.new("UIScale"); CardScale.Scale = 0.94; CardScale.Parent = Card
TweenService:Create(Card, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = HOME_POS }):Play()
TweenService:Create(CardScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

-- UI State
local isMinimized = false
local enabled = false
local isCollecting = false
local currentActionState = "INACTIVE"
local lastFps = 0
local lastPingMs = 0
local collectedSessionCount = 0
local lastTicketsBaseline = nil

local function refreshStatusUI()
    local status = "INACTIVE"
    if enabled then status = (isCollecting and currentActionState ~= "") and currentActionState or "HOLD" end
    local fpsStr = lastFps > 0 and tostring(lastFps) or "--"
    local pingStr = lastPingMs > 0 and (tostring(lastPingMs) .. "ms") or "--ms"
    MetaLbl.Text = string.format('FPS %s  •  PING %s  •  <font color="%s">%s</font>', fpsStr, pingStr, colorToHex(C_GRAY_STATUS), status)
    BadgeText.Text = status; BadgeText.TextColor3 = C_GRAY_STATUS; Dot.BackgroundColor3 = C_GRAY_STATUS; BadgeStroke.Color = C_GRAY_STATUS
end

local minimizeToken = 0
local lastMinTime = 0

local function applyHeaderLayoutState(minimized)
    if minimized then
        BodyFrame.Visible = false; TopDiscordBtn.Visible = false; TagPill.Visible = false; Badge.Visible = true
        HeaderRight.Size = UDim2.new(0, 112, 1, 0); HeaderLeft.Size = UDim2.new(1, -118, 1, 0)
    else
        Badge.Visible = false; TagPill.Visible = true; TopDiscordBtn.Visible = true
        HeaderRight.Size = UDim2.new(0, 102, 1, 0); HeaderLeft.Size = UDim2.new(1, -108, 1, 0)
    end
    refreshStatusUI()
end

local function toggleMinimize()
    local now = os.clock()
    if now - lastMinTime < 0.22 then return end
    lastMinTime = now; minimizeToken += 1; local token = minimizeToken
    isMinimized = not isMinimized; MinBtn.Text = isMinimized and "+" or "—"
    if isMinimized then
        applyHeaderLayoutState(true)
        TweenService:Create(Card, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = COLLAPSED_SIZE }):Play()
        TweenService:Create(CardCorner, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { CornerRadius = UDim.new(0, 21) }):Play()
    else
        Badge.Visible = false
        TweenService:Create(Card, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = EXPANDED_SIZE }):Play()
        TweenService:Create(CardCorner, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { CornerRadius = UDim.new(0, 14) }):Play()
        task.delay(0.11, function()
            if minimizeToken == token and not isMinimized then applyHeaderLayoutState(false); BodyFrame.Visible = true end
        end)
    end
end

applyHeaderLayoutState(false)
MinBtn.MouseButton1Click:Connect(toggleMinimize)

-- Timer UI Setup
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
    local parentGui = safeGetGuiParent()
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
    TimerBtn.Text = timerEnabled and CONFIG.TIMER_ON_TEXT or CONFIG.TIMER_OFF_TEXT
    paintButtonState(TimerBtn, TimerStroke, TimerAccent, TimerFill, timerEnabled)
    if timerEnabled then
        ensureTimerGui()
        if timerScreenGui then timerScreenGui.Enabled = true end
    elseif timerScreenGui then
        timerScreenGui.Enabled = false
    end
end

TimerBtn.MouseButton1Click:Connect(function() setTimerEnabled(not timerEnabled) end)
