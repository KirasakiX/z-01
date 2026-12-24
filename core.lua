local DEFAULT_CONFIG = {
	SCRIPT_NAME = "Z-01 HUB",
	SCRIPT_TAG = "PREMIUM",
	VERSION = "1.0.0",
	TOGGLE_OFF_TEXT = "AUTO TICKETS : OFF",
	TOGGLE_ON_TEXT = "AUTO TICKETS : ON",
	ANTILAG_OFF_TEXT = "ANTI LAG : OFF",
	ANTILAG_ON_TEXT = "ANTI LAG : ON",
	VISION_OFF_TEXT = "CLEAR VISION : OFF",
	VISION_ON_TEXT = "CLEAR VISION : ON",
	ESP_OFF_TEXT = "ESP PLAYER / NEXTBOT : OFF",
	ESP_ON_TEXT = "ESP PLAYER / NEXTBOT : ON",
	DISCORD_BTN_TEXT = "DISCORD",
	DISCORD_INVITE = "https://discord.gg",

	DEFAULT_AUTO_TICKETS = false,
	DEFAULT_ANTI_LAG = false,
	DEFAULT_CLEAR_VISION = false,
	DEFAULT_ESP = false,

	UI_NAME = "AutoTicketsUI",
	BASE_FOLDER_NAME = "Z01_SafeZone",
	ESP_TAG_NAME = "Z01_ESP_Tag",
	ESP_HL_NAME = "Z01_ESP_Highlight",

	BASE_Y = 950,
	BASE_COUNT = 6,
	BASE_RING_RADIUS = 140,
	BASE_SIZE = Vector3.new(24, 2.5, 24),
	BASE_TWEEN_SPEED = 120,
	CHAR_OFFSET_Y = 4.2,

	TICKET_SAFE_MIN_DIST = 45,
	FARM_DANGER_RADIUS = 38,
	TARGET_COOLDOWN_SEC = 8.0,

	TICKET_MAX_WAIT = 0.32,
	TICKET_STEP_WAIT = 0.025,
	TICKET_HOLD_PULSE = 0.06,

	ELF_SPAWN_DELAY = 0.45,
	ELF_TWEEN_SPEED = 720,
	ELF_MAX_TRY_SECONDS = 4.5,

	IDLE_CHECK_WAIT = 0.05,
	STATS_UPDATE_INTERVAL = 0.5,
	ANTI_AFK_INTERVAL = 1200,
}

local CONFIG = {}
local userCfg = (getgenv and type(getgenv().Z01_Config) == "table") and getgenv().Z01_Config or {}
for k, v in pairs(DEFAULT_CONFIG) do
	if userCfg[k] ~= nil then
		CONFIG[k] = userCfg[k]
	else
		CONFIG[k] = v
	end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local VirtualInputManager = nil
pcall(function()
	VirtualInputManager = game:GetService("VirtualInputManager")
end)

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function clearESP()
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj.Name == CONFIG.ESP_TAG_NAME or obj.Name == CONFIG.ESP_HL_NAME then
			pcall(function() obj:Destroy() end)
		end
	end
end

for _, oldName in ipairs({ "AutoTicketsUI", CONFIG.UI_NAME }) do
	local g = PlayerGui:FindFirstChild(oldName)
	if g then g:Destroy() end
end
for _, oldFolder in ipairs({ "VelaSkyBases", "VelaUndergroundBase", "VelaSquareBase", CONFIG.BASE_FOLDER_NAME }) do
	local f = Workspace:FindFirstChild(oldFolder) or (Workspace.CurrentCamera and Workspace.CurrentCamera:FindFirstChild(oldFolder))
	if f then f:Destroy() end
end
clearESP()

if getgenv then
	if getgenv().VelaAntiAfkConn then
		pcall(function() getgenv().VelaAntiAfkConn:Disconnect() end)
		getgenv().VelaAntiAfkConn = nil
	end
	if getgenv().Z01_ESP_Conn then
		pcall(function() getgenv().Z01_ESP_Conn:Disconnect() end)
		getgenv().Z01_ESP_Conn = nil
	end
	getgenv().VelaAntiAfkConn = LocalPlayer.Idled:Connect(function()
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end)
else
	LocalPlayer.Idled:Connect(function()
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end)
end

local C_BG = Color3.fromRGB(11, 15, 24)
local C_PANEL = Color3.fromRGB(19, 25, 38)
local C_PANEL_DARK = Color3.fromRGB(15, 20, 31)

local C_GOLD = Color3.fromRGB(255, 214, 96)
local C_GOLD_FILL = Color3.fromRGB(82, 62, 18)

local C_ICE = Color3.fromRGB(130, 232, 255)
local C_ICE_FILL = Color3.fromRGB(24, 62, 82)

local C_GRAY_STATUS = Color3.fromRGB(132, 142, 158)
local C_DISCORD_BG = Color3.fromRGB(88, 101, 242)
local C_DISCORD_BORDER = Color3.fromRGB(210, 222, 255)
local C_SNOW = Color3.fromRGB(245, 250, 255)
local C_SUB = Color3.fromRGB(145, 165, 192)

local function colorToHex(c)
	return string.format("#%02X%02X%02X", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

local HOME_POS = UDim2.new(0, 16, 0, 82)
local EXPANDED_SIZE = UDim2.new(0, 296, 0, 242)
local COLLAPSED_SIZE = UDim2.new(0, 276, 0, 42)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = CONFIG.UI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.AutoLocalize = false
ScreenGui.DisplayOrder = 999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local Card = Instance.new("Frame")
Card.Name = "MainCard"
Card.AnchorPoint = Vector2.new(0, 0)
Card.Position = UDim2.new(0, -340, 0, HOME_POS.Y.Offset)
Card.Size = EXPANDED_SIZE
Card.BackgroundColor3 = C_BG
Card.BackgroundTransparency = 0.04
Card.BorderSizePixel = 0
Card.ClipsDescendants = true
Card.ZIndex = 10
Card.Parent = ScreenGui

local CardCorner = Instance.new("UICorner")
CardCorner.CornerRadius = UDim.new(0, 14)
CardCorner.Parent = Card

local CardStroke = Instance.new("UIStroke")
CardStroke.Thickness = 1.5
CardStroke.Transparency = 0.15
CardStroke.Color = C_ICE
CardStroke.Parent = Card

local Rail = Instance.new("Frame")
Rail.Size = UDim2.new(0, 4, 1, -14)
Rail.Position = UDim2.new(0, 9, 0, 7)
Rail.BackgroundColor3 = C_ICE
Rail.BorderSizePixel = 0
Rail.ZIndex = 12
Rail.Parent = Card
Instance.new("UICorner", Rail).CornerRadius = UDim.new(1, 0)

local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Position = UDim2.new(0, 19, 0, 6)
Header.Size = UDim2.new(1, -26, 0, 30)
Header.BackgroundTransparency = 1
Header.ZIndex = 12
Header.Parent = Card

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Position = UDim2.new(0, 0, 0, 0)
TitleLbl.Size = UDim2.new(0, 78, 1, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = CONFIG.SCRIPT_NAME
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.TextSize = 14.5
TitleLbl.TextColor3 = C_SNOW
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 13
TitleLbl.Parent = Header

local TagPill = Instance.new("Frame")
TagPill.Name = "PremiumPill"
TagPill.Position = UDim2.new(0, 80, 0.5, -9)
TagPill.Size = UDim2.new(0, 56, 0, 18)
TagPill.BackgroundColor3 = C_GOLD_FILL
TagPill.BorderSizePixel = 0
TagPill.ZIndex = 13
TagPill.Parent = Header
Instance.new("UICorner", TagPill).CornerRadius = UDim.new(0, 6)

local TagStroke = Instance.new("UIStroke")
TagStroke.Color = C_GOLD
TagStroke.Thickness = 1
TagStroke.Transparency = 0.25
TagStroke.Parent = TagPill

local TagText = Instance.new("TextLabel")
TagText.Size = UDim2.new(1, 0, 1, 0)
TagText.BackgroundTransparency = 1
TagText.Text = CONFIG.SCRIPT_TAG
TagText.Font = Enum.Font.GothamBlack
TagText.TextSize = 8.5
TagText.TextColor3 = C_GOLD
TagText.ZIndex = 14
TagText.Parent = TagPill

local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeBtn"
MinBtn.AnchorPoint = Vector2.new(1, 0.5)
MinBtn.Position = UDim2.new(1, 0, 0.5, 0)
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.BackgroundColor3 = C_PANEL
MinBtn.Text = "—"
MinBtn.Font = Enum.Font.GothamBlack
MinBtn.TextSize = 14
MinBtn.TextColor3 = C_SNOW
MinBtn.AutoButtonColor = false
MinBtn.Active = true
MinBtn.ZIndex = 16
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 7)

local MinBtnStroke = Instance.new("UIStroke")
MinBtnStroke.Color = C_ICE
MinBtnStroke.Thickness = 1.1
MinBtnStroke.Transparency = 0.25
MinBtnStroke.Parent = MinBtn

local TopDiscordBtn = Instance.new("TextButton")
TopDiscordBtn.Name = "TopDiscordBtn"
TopDiscordBtn.AnchorPoint = Vector2.new(1, 0.5)
TopDiscordBtn.Position = UDim2.new(1, -32, 0.5, 0)
TopDiscordBtn.Size = UDim2.new(0, 76, 0, 24)
TopDiscordBtn.BackgroundColor3 = C_DISCORD_BG
TopDiscordBtn.Text = CONFIG.DISCORD_BTN_TEXT
TopDiscordBtn.Font = Enum.Font.GothamBlack
TopDiscordBtn.TextSize = 10.5
TopDiscordBtn.TextColor3 = C_SNOW
TopDiscordBtn.AutoButtonColor = false
TopDiscordBtn.Active = true
TopDiscordBtn.ZIndex = 15
TopDiscordBtn.Parent = Header
Instance.new("UICorner", TopDiscordBtn).CornerRadius = UDim.new(0, 7)

local TopDiscordStroke = Instance.new("UIStroke")
TopDiscordStroke.Color = C_DISCORD_BORDER
TopDiscordStroke.Thickness = 1.4
TopDiscordStroke.Transparency = 0.05
TopDiscordStroke.Parent = TopDiscordBtn

local TopDiscordScale = Instance.new("UIScale")
TopDiscordScale.Parent = TopDiscordBtn

local Badge = Instance.new("Frame")
Badge.AnchorPoint = Vector2.new(1, 0.5)
Badge.Position = UDim2.new(1, -32, 0.5, 0)
Badge.Size = UDim2.new(0, 78, 0, 20)
Badge.BackgroundColor3 = C_PANEL_DARK
Badge.BorderSizePixel = 0
Badge.Visible = false
Badge.ClipsDescendants = true
Badge.ZIndex = 15
Badge.Parent = Header
Instance.new("UICorner", Badge).CornerRadius = UDim.new(1, 0)

local BadgeStroke = Instance.new("UIStroke")
BadgeStroke.Color = C_GRAY_STATUS
BadgeStroke.Thickness = 1
BadgeStroke.Transparency = 0.25
BadgeStroke.Parent = Badge

local Dot = Instance.new("Frame")
Dot.Size = UDim2.new(0, 5, 0, 5)
Dot.Position = UDim2.new(0, 6, 0.5, -2.5)
Dot.BackgroundColor3 = C_GRAY_STATUS
Dot.BorderSizePixel = 0
Dot.ZIndex = 16
Dot.Parent = Badge
Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

local BadgeText = Instance.new("TextLabel")
BadgeText.Size = UDim2.new(1, -15, 1, 0)
BadgeText.Position = UDim2.new(0, 13, 0, 0)
BadgeText.BackgroundTransparency = 1
BadgeText.Text = "INACTIVE"
BadgeText.Font = Enum.Font.GothamBold
BadgeText.TextSize = 8
BadgeText.TextScaled = true
BadgeText.TextColor3 = C_GRAY_STATUS
BadgeText.TextXAlignment = Enum.TextXAlignment.Left
BadgeText.ZIndex = 16
BadgeText.Parent = Badge

local BadgeTextConstraint = Instance.new("UITextSizeConstraint")
BadgeTextConstraint.MinTextSize = 6
BadgeTextConstraint.MaxTextSize = 8.5
BadgeTextConstraint.Parent = BadgeText

local BodyFrame = Instance.new("Frame")
BodyFrame.Name = "BodyFrame"
BodyFrame.Position = UDim2.new(0, 19, 0, 40)
BodyFrame.Size = UDim2.new(1, -26, 1, -46)
BodyFrame.BackgroundTransparency = 1
BodyFrame.ZIndex = 12
BodyFrame.Parent = Card

local MetaRow = Instance.new("Frame")
MetaRow.Size = UDim2.new(1, 0, 0, 16)
MetaRow.Position = UDim2.new(0, 0, 0, 0)
MetaRow.BackgroundTransparency = 1
MetaRow.ZIndex = 12
MetaRow.Parent = BodyFrame

local MetaLbl = Instance.new("TextLabel")
MetaLbl.Size = UDim2.new(1, 0, 1, 0)
MetaLbl.Position = UDim2.new(0, 0, 0, 0)
MetaLbl.BackgroundTransparency = 1
MetaLbl.RichText = true
MetaLbl.Text = string.format('FPS --  •  PING --ms  •  <font color="%s">INACTIVE</font>', colorToHex(C_GRAY_STATUS))
MetaLbl.Font = Enum.Font.GothamBold
MetaLbl.TextSize = 10
MetaLbl.TextColor3 = C_SUB
MetaLbl.TextXAlignment = Enum.TextXAlignment.Left
MetaLbl.ZIndex = 12
MetaLbl.Parent = MetaRow

local StatsRow = Instance.new("Frame")
StatsRow.Name = "StatsRow"
StatsRow.Position = UDim2.new(0, 0, 0, 18)
StatsRow.Size = UDim2.new(1, 0, 0, 42)
StatsRow.BackgroundTransparency = 1
StatsRow.ZIndex = 12
StatsRow.Parent = BodyFrame

local StatsGrid = Instance.new("UIGridLayout")
StatsGrid.CellSize = UDim2.new(0.318, 0, 1, 0)
StatsGrid.CellPadding = UDim2.new(0.023, 0, 0, 0)
StatsGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
StatsGrid.SortOrder = Enum.SortOrder.LayoutOrder
StatsGrid.Parent = StatsRow

local function createStatCard(order, titleText, valueColor)
	local box = Instance.new("Frame")
	box.LayoutOrder = order
	box.BackgroundColor3 = C_PANEL_DARK
	box.BorderSizePixel = 0
	box.ZIndex = 13
	box.Parent = StatsRow
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 9)

	local stroke = Instance.new("UIStroke")
	stroke.Color = valueColor
	stroke.Thickness = 1
	stroke.Transparency = 0.65
	stroke.Parent = box

	local topLbl = Instance.new("TextLabel")
	topLbl.Size = UDim2.new(1, -4, 0, 13)
	topLbl.Position = UDim2.new(0, 2, 0, 4)
	topLbl.BackgroundTransparency = 1
	topLbl.Text = titleText
	topLbl.Font = Enum.Font.GothamBold
	topLbl.TextSize = 8.5
	topLbl.TextColor3 = C_SUB
	topLbl.ZIndex = 14
	topLbl.Parent = box

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(1, -4, 0, 18)
	valLbl.Position = UDim2.new(0, 2, 0, 19)
	valLbl.BackgroundTransparency = 1
	valLbl.Text = "--"
	valLbl.Font = Enum.Font.GothamBlack
	valLbl.TextSize = 13
	valLbl.TextScaled = true
	valLbl.TextColor3 = valueColor
	valLbl.ZIndex = 14
	valLbl.Parent = box

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = 9
	constraint.MaxTextSize = 14
	constraint.Parent = valLbl

	return valLbl
end

local LvValLbl = createStatCard(1, "LEVEL", C_ICE)
local TicketValLbl = createStatCard(2, "TICKETS", C_GOLD)
local GainedValLbl = createStatCard(3, "COLLECTED", C_ICE)
GainedValLbl.Text = "+0"

local ActionScroll = Instance.new("ScrollingFrame")
ActionScroll.Name = "ActionScroll"
ActionScroll.Position = UDim2.new(0, 0, 0, 66)
ActionScroll.Size = UDim2.new(1, 0, 1, -66)
ActionScroll.BackgroundTransparency = 1
ActionScroll.BorderSizePixel = 0
ActionScroll.ScrollBarThickness = 3
ActionScroll.ScrollBarImageColor3 = C_ICE
ActionScroll.ScrollingDirection = Enum.ScrollingDirection.Y
ActionScroll.ElasticBehavior = Enum.ElasticBehavior.Always
ActionScroll.CanvasSize = UDim2.new(0, 0, 0, 175)
ActionScroll.ClipsDescendants = true
ActionScroll.ZIndex = 13
ActionScroll.Parent = BodyFrame

local ActionList = Instance.new("UIListLayout")
ActionList.Padding = UDim.new(0, 6)
ActionList.HorizontalAlignment = Enum.HorizontalAlignment.Center
ActionList.SortOrder = Enum.SortOrder.LayoutOrder
ActionList.Parent = ActionScroll

local function createActionButton(name, order, height, accentColor, fillColor, defaultText)
	local b = Instance.new("TextButton")
	b.Name = name
	b.LayoutOrder = order
	b.Size = UDim2.new(1, -6, 0, height)
	b.BackgroundColor3 = C_PANEL
	b.TextColor3 = accentColor
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11.5
	b.TextScaled = true
	b.Text = defaultText
	b.AutoButtonColor = false
	b.Active = true
	b.ZIndex = 14
	b.Parent = ActionScroll

	local ts = Instance.new("UITextSizeConstraint")
	ts.MinTextSize = 9
	ts.MaxTextSize = 12.5
	ts.Parent = b

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = b
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)

	local st = Instance.new("UIStroke")
	st.Color = accentColor
	st.Thickness = 1.2
	st.Transparency = 0.25
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = b

	local scale = Instance.new("UIScale")
	scale.Parent = b

	return b, st, scale, accentColor, fillColor
end

local function paintButtonState(btn, stroke, accentColor, fillColor, isOn)
	TweenService:Create(btn, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundColor3 = isOn and fillColor or C_PANEL,
		TextColor3 = accentColor,
	}):Play()
	stroke.Color = accentColor
	stroke.Thickness = isOn and 1.6 or 1.2
end

local Btn, BtnStroke, BtnScale, BtnAccent, BtnFill = createActionButton("ToggleBtn", 1, 36, C_GOLD, C_GOLD_FILL, CONFIG.TOGGLE_OFF_TEXT)
local AntiLagBtn, AntiLagStroke, AntiLagScale, AntiLagAccent, AntiLagFill = createActionButton("AntiLagBtn", 2, 36, C_ICE, C_ICE_FILL, CONFIG.ANTILAG_OFF_TEXT)
local VisionBtn, VisionStroke, VisionScale, VisionAccent, VisionFill = createActionButton("VisionBtn", 3, 36, C_ICE, C_ICE_FILL, CONFIG.VISION_OFF_TEXT)
local EspBtn, EspStroke, EspScale, EspAccent, EspFill = createActionButton("EspBtn", 4, 36, C_ICE, C_ICE_FILL, CONFIG.ESP_OFF_TEXT)

ActionScroll.CanvasSize = UDim2.new(0, 0, 0, ActionList.AbsoluteContentSize.Y + 8)
ActionList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	ActionScroll.CanvasSize = UDim2.new(0, 0, 0, ActionList.AbsoluteContentSize.Y + 8)
end)

local function bindPressAnim(btn, scale)
	btn.MouseButton1Down:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.96 }):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end)
end
bindPressAnim(Btn, BtnScale)
bindPressAnim(AntiLagBtn, AntiLagScale)
bindPressAnim(VisionBtn, VisionScale)
bindPressAnim(EspBtn, EspScale)
bindPressAnim(TopDiscordBtn, TopDiscordScale)

local CardScale = Instance.new("UIScale")
CardScale.Scale = 0.94
CardScale.Parent = Card

TweenService:Create(Card, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = HOME_POS }):Play()
TweenService:Create(CardScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

local isMinimized = false

task.spawn(function()
	while ScreenGui and ScreenGui.Parent do
		if not isMinimized then
			TweenService:Create(TopDiscordStroke, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.02 }):Play()
			task.wait(0.8)
			TweenService:Create(TopDiscordStroke, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.45 }):Play()
			task.wait(0.8)
		else
			task.wait(0.5)
		end
	end
end)

local enabled = false
local isCollecting = false
local currentActionState = "INACTIVE"
local lastFps = 0
local lastPingMs = 0
local collectedSessionCount = 0
local lastTicketsBaseline = nil

local function refreshStatusUI()
	local status = "INACTIVE"
	if enabled then
		if isCollecting and currentActionState ~= "" then
			status = currentActionState
		else
			status = "HOLD"
		end
	end

	local fpsStr = lastFps > 0 and tostring(lastFps) or "--"
	local pingStr = lastPingMs > 0 and (tostring(lastPingMs) .. "ms") or "--ms"
	MetaLbl.Text = string.format(
		'FPS %s  •  PING %s  •  <font color="%s">%s</font>',
		fpsStr,
		pingStr,
		colorToHex(C_GRAY_STATUS),
		status
	)

	BadgeText.Text = status
	BadgeText.TextColor3 = C_GRAY_STATUS
	Dot.BackgroundColor3 = C_GRAY_STATUS
	BadgeStroke.Color = C_GRAY_STATUS
end

local lastMinTime = 0
local function toggleMinimize()
	local now = os.clock()
	if now - lastMinTime < 0.22 then return end
	lastMinTime = now

	isMinimized = not isMinimized
	MinBtn.Text = isMinimized and "+" or "—"

	if isMinimized then
		BodyFrame.Visible = false
		TopDiscordBtn.Visible = false
		TagPill.Visible = true
		Badge.Visible = true
		refreshStatusUI()
		TweenService:Create(Card, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = COLLAPSED_SIZE }):Play()
		TweenService:Create(CardCorner, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { CornerRadius = UDim.new(0, 21) }):Play()
	else
		Badge.Visible = false
		TweenService:Create(Card, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = EXPANDED_SIZE }):Play()
		TweenService:Create(CardCorner, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { CornerRadius = UDim.new(0, 14) }):Play()
		task.delay(0.11, function()
			if not isMinimized then
				TagPill.Visible = true
				TopDiscordBtn.Visible = true
				BodyFrame.Visible = true
				refreshStatusUI()
			end
		end)
	end
end

MinBtn.MouseButton1Click:Connect(toggleMinimize)

-- 1. ANTI LAG
local antiLagEnabled = false
local antiLagConn = nil

local function isProtectedTicketObject(inst)
	local fx = Workspace:FindFirstChild("Effects")
	local tickets = fx and fx:FindFirstChild("Tickets")
	return tickets and inst:IsDescendantOf(tickets)
end

local function optimizeInstance(obj)
	if not obj or not obj.Parent or isProtectedTicketObject(obj) then return end
	if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
		or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
		pcall(function() obj.Enabled = false; obj:Destroy() end)
	elseif obj:IsA("Highlight") and obj.Name ~= CONFIG.ESP_HL_NAME then
		pcall(function() obj.Enabled = false end)
	elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
		pcall(function() obj.Enabled = false end)
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		if obj.Parent and obj.Parent.Name ~= "Head" then
			pcall(function() obj.Transparency = 1 end)
		end
	elseif obj:IsA("BasePart") then
		pcall(function()
			obj.Material = Enum.Material.SmoothPlastic
			obj.Reflectance = 0
			obj.CastShadow = false
		end)
	elseif obj:IsA("MeshPart") then
		pcall(function()
			obj.Material = Enum.Material.SmoothPlastic
			obj.Reflectance = 0
			obj.CastShadow = false
			obj.TextureID = ""
		end)
	end
end

local function applyFastModeAndDeleteEffects()
	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 9e9
		Lighting.ShadowSoftness = 0
		for _, fx in ipairs(Lighting:GetChildren()) do
			if fx:IsA("BloomEffect") or fx:IsA("BlurEffect") or fx:IsA("DepthOfFieldEffect")
				or fx:IsA("SunRaysEffect") or fx:IsA("ColorCorrectionEffect") then
				fx.Enabled = false
			end
		end
	end)
	pcall(function()
		local terrain = Workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			terrain.WaterWaveSize = 0
			terrain.WaterWaveSpeed = 0
			terrain.WaterReflectance = 0
			terrain.WaterTransparency = 0
			terrain.Decoration = false
		end
	end)
	for _, desc in ipairs(Workspace:GetDescendants()) do
		optimizeInstance(desc)
	end
end

local function setAntiLagState(state)
	antiLagEnabled = state
	AntiLagBtn.Text = antiLagEnabled and CONFIG.ANTILAG_ON_TEXT or CONFIG.ANTILAG_OFF_TEXT
	paintButtonState(AntiLagBtn, AntiLagStroke, AntiLagAccent, AntiLagFill, antiLagEnabled)

	if antiLagEnabled then
		task.spawn(applyFastModeAndDeleteEffects)
		if antiLagConn then pcall(function() antiLagConn:Disconnect() end) end
		antiLagConn = Workspace.DescendantAdded:Connect(function(desc)
			if antiLagEnabled then task.defer(optimizeInstance, desc) end
		end)
	elseif antiLagConn then
		pcall(function() antiLagConn:Disconnect() end)
		antiLagConn = nil
	end
end
AntiLagBtn.MouseButton1Click:Connect(function() setAntiLagState(not antiLagEnabled) end)

-- 2. CLEAR VISION
local clearVisionEnabled = false
local visionConn = nil
local origLighting = {
	Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
	FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart,
	GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
}

local function applyClearVision()
	pcall(function()
		Lighting.Brightness = 2.5
		Lighting.ClockTime = 14
		Lighting.FogStart = 0
		Lighting.FogEnd = 9e9
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(255, 255, 255)
		Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
		for _, child in ipairs(Lighting:GetChildren()) do
			if child:IsA("Atmosphere") then
				child.Density = 0; child.Offset = 0; child.Haze = 0; child.Glare = 0
			elseif child:IsA("Clouds") then
				child.Enabled = false
			end
		end
	end)
end

local function setClearVisionState(state)
	clearVisionEnabled = state
	VisionBtn.Text = clearVisionEnabled and CONFIG.VISION_ON_TEXT or CONFIG.VISION_OFF_TEXT
	paintButtonState(VisionBtn, VisionStroke, VisionAccent, VisionFill, clearVisionEnabled)

	if clearVisionEnabled then
		applyClearVision()
		if visionConn then pcall(function() visionConn:Disconnect() end) end
		visionConn = Lighting.Changed:Connect(function()
			if clearVisionEnabled then applyClearVision() end
		end)
	else
		if visionConn then pcall(function() visionConn:Disconnect() end); visionConn = nil end
		pcall(function()
			Lighting.Brightness = origLighting.Brightness
			Lighting.ClockTime = origLighting.ClockTime
			Lighting.FogStart = origLighting.FogStart
			Lighting.FogEnd = origLighting.FogEnd
			Lighting.GlobalShadows = origLighting.GlobalShadows
			Lighting.Ambient = origLighting.Ambient
			Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
		end)
	end
end
VisionBtn.MouseButton1Click:Connect(function() setClearVisionState(not clearVisionEnabled) end)

-- 3. ESP
local function getTargetPart(model)
	return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
		or model:FindFirstChild("Torso") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
end

local function isRealPlayer(model)
	return Players:GetPlayerFromCharacter(model) ~= nil or Players:FindFirstChild(model.Name) ~= nil
end

local function isElfModel(model)
	if not model then return false end
	local lowerName = string.lower(tostring(model.Name))
	return model.Name == "Elf" or string.find(lowerName, "elf", 1, true) ~= nil
end

local function getScanFolders()
	local folders = {}
	local gameFolder = Workspace:FindFirstChild("Game")
	if gameFolder and gameFolder:FindFirstChild("Players") then table.insert(folders, gameFolder.Players) end
	if Workspace:FindFirstChild("Rigs") then table.insert(folders, Workspace.Rigs) end
	table.insert(folders, Workspace)
	return folders
end

local function isNextbotModel(model, folder)
	if not model or not model:IsA("Model") or model == LocalPlayer.Character then return false end
	if isRealPlayer(model) or isElfModel(model) then return false end
	local hasHum = model:FindFirstChildOfClass("Humanoid")
	local isEvadeFolder = folder and (folder.Name == "Players" or folder.Name == "Rigs")
	return (hasHum ~= nil or isEvadeFolder) and (getTargetPart(model) ~= nil)
end

local function getNearestNextbot(checkPos)
	local myChar = LocalPlayer.Character
	local minDist = math.huge
	local seen = {}
	for _, folder in ipairs(getScanFolders()) do
		for _, child in ipairs(folder:GetChildren()) do
			if child:IsA("Model") and child ~= myChar and not seen[child] then
				seen[child] = true
				if isNextbotModel(child, folder) then
					local part = getTargetPart(child)
					if part then
						local d = (part.Position - checkPos).Magnitude
						if d < minDist then minDist = d end
					end
				end
			end
		end
	end
	return minDist
end

local function applyESP(model, isPlayer, dist)
	local part = getTargetPart(model)
	if not part then return end
	local color = isPlayer and Color3.fromRGB(95, 215, 255) or Color3.fromRGB(255, 65, 65)
	local hl = model:FindFirstChild(CONFIG.ESP_HL_NAME) or Instance.new("Highlight")
	hl.Name = CONFIG.ESP_HL_NAME
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.FillTransparency = 0.65
	hl.FillColor = color
	hl.OutlineColor = color
	hl.Parent = model

	local bill = part:FindFirstChild(CONFIG.ESP_TAG_NAME)
	if not bill then
		bill = Instance.new("BillboardGui")
		bill.Name = CONFIG.ESP_TAG_NAME
		bill.Size = UDim2.new(0, 200, 0, 36)
		bill.StudsOffset = Vector3.new(0, 3.2, 0)
		bill.AlwaysOnTop = true
		bill.Parent = part
		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label"
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 12.5
		lbl.TextStrokeTransparency = 0.2
		lbl.Parent = bill
	end
	local lbl = bill:FindFirstChild("Label")
	if lbl then
		lbl.TextColor3 = color
		lbl.Text = string.format("[%s] %s (%dm)", isPlayer and "NGƯỜI CHƠI" or "NEXTBOT", model.Name, math.floor(dist))
	end
end

local espEnabled = false
local lastEspTick = 0

local function scanEntitiesESP()
	local myChar = LocalPlayer.Character
	local myRoot = myChar and getTargetPart(myChar)
	if not myRoot then return end
	local seen = {}
	for _, folder in ipairs(getScanFolders()) do
		for _, child in ipairs(folder:GetChildren()) do
			if child:IsA("Model") and child ~= myChar and not seen[child] then
				if isElfModel(child) then
					local oldHl = child:FindFirstChild(CONFIG.ESP_HL_NAME)
					if oldHl then pcall(function() oldHl:Destroy() end) end
					local p = getTargetPart(child)
					local oldTag = p and p:FindFirstChild(CONFIG.ESP_TAG_NAME)
					if oldTag then pcall(function() oldTag:Destroy() end) end
				else
					local isPlr = isRealPlayer(child)
					local isBot = isNextbotModel(child, folder)
					if isPlr or isBot then
						local part = getTargetPart(child)
						if part then
							seen[child] = true
							applyESP(child, isPlr, (part.Position - myRoot.Position).Magnitude)
						end
					end
				end
			end
		end
	end
end

local espConn = RunService.Heartbeat:Connect(function()
	if not espEnabled or tick() - lastEspTick < 0.2 then return end
	lastEspTick = tick()
	pcall(scanEntitiesESP)
end)
if getgenv then getgenv().Z01_ESP_Conn = espConn end

local function setEspState(state)
	espEnabled = state
	EspBtn.Text = espEnabled and CONFIG.ESP_ON_TEXT or CONFIG.ESP_OFF_TEXT
	paintButtonState(EspBtn, EspStroke, EspAccent, EspFill, espEnabled)
	if espEnabled then pcall(scanEntitiesESP) else clearESP() end
end
EspBtn.MouseButton1Click:Connect(function() setEspState(not espEnabled) end)

-- 4. STATS
local function parseNumericText(str)
	if str == nil then return nil end
	local s = string.gsub(tostring(str), "^%s*(.-)%s*$", "%1")
	if s == "" or s == "--" then return nil end
	local mult = 1
	local last = string.lower(string.sub(s, -1))
	if last == "k" then mult = 1e3; s = string.sub(s, 1, -2)
	elseif last == "m" then mult = 1e6; s = string.sub(s, 1, -2) end
	local clean = string.gsub(s, "[^%d%.]", "")
	local num = tonumber(clean)
	if not num then return nil end
	return math.round(num * mult)
end

local function readNumericInstance(obj)
	if not obj then return nil end
	if obj:IsA("IntValue") or obj:IsA("NumberValue") then
		return math.round(obj.Value)
	elseif obj:IsA("TextLabel") or obj:IsA("TextButton") then
		return parseNumericText(obj.Text)
	end
	return nil
end

local function findAmountLabel(root)
	if not root then return nil end
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("TextLabel") and (d.Name == "Amount" or string.find(string.lower(d.Name), "ticket", 1, true)) then
			if parseNumericText(d.Text) ~= nil then
				return d
			end
		end
	end
	return nil
end

local function getEvadeStats()
	local lvlText = "--"
	local ticketNum = nil

	pcall(function()
		local hp = PlayerGui:FindFirstChild("HomePage")
		local bottom = hp and hp:FindFirstChild("Root") and hp.Root:FindFirstChild("Bottom")
		local lvlObj = bottom and bottom:FindFirstChild("Level") and bottom.Level:FindFirstChild("Level")
		local nLvl = readNumericInstance(lvlObj)
		if nLvl ~= nil then lvlText = tostring(nLvl) end

		local tObj = bottom and bottom:FindFirstChild("Left")
			and bottom.Left:FindFirstChild("Tickets")
			and bottom.Left.Tickets:FindFirstChild("Pill")
			and bottom.Left.Tickets.Pill:FindFirstChild("Body")
			and bottom.Left.Tickets.Pill.Body:FindFirstChild("Amount")
		if not tObj then
			tObj = findAmountLabel(hp)
		end
		ticketNum = readNumericInstance(tObj)
	end)

	if lvlText == "--" then
		pcall(function()
			local ls = LocalPlayer:FindFirstChild("leaderstats")
			local lv = ls and (ls:FindFirstChild("Level") or ls:FindFirstChild("Lv") or ls:FindFirstChild("LVL"))
			local n = readNumericInstance(lv)
			if n ~= nil then lvlText = tostring(n) end
		end)
	end

	if ticketNum == nil then
		pcall(function()
			local ls = LocalPlayer:FindFirstChild("leaderstats")
			local tk = ls and (ls:FindFirstChild("Tickets") or ls:FindFirstChild("Tokens") or ls:FindFirstChild("Points"))
			ticketNum = readNumericInstance(tk)
		end)
	end

	if ticketNum == nil then
		pcall(function()
			for _, attrName in ipairs({ "Tickets", "tickets", "Tokens", "EventTickets" }) do
				local v = LocalPlayer:GetAttribute(attrName)
				local n = parseNumericText(v)
				if n ~= nil then ticketNum = n; break end
			end
		end)
	end

	return lvlText, ticketNum
end

task.spawn(function()
	while ScreenGui and ScreenGui.Parent do
		local lvlStr, curTickets = getEvadeStats()
		LvValLbl.Text = lvlStr
		if curTickets ~= nil then
			if lastTicketsBaseline == nil then
				lastTicketsBaseline = curTickets
			elseif curTickets > lastTicketsBaseline then
				collectedSessionCount += (curTickets - lastTicketsBaseline)
				lastTicketsBaseline = curTickets
			elseif curTickets < lastTicketsBaseline then
				lastTicketsBaseline = curTickets
			end
			TicketValLbl.Text = tostring(curTickets)
		end
		GainedValLbl.Text = "+" .. tostring(collectedSessionCount)
		refreshStatusUI()
		task.wait(CONFIG.STATS_UPDATE_INTERVAL)
	end
end)

-- 5. 6 BASE + BAY VÒNG TRÒN LIỀN MẠCH
local basePositions = {}
local baseParts = {}
local currentBaseIndex = 1
local activeBaseTween = nil
local activeElfTween = nil

local function ensureCircleBases()
	local parentContainer = Workspace.CurrentCamera or Workspace
	local folder = parentContainer:FindFirstChild(CONFIG.BASE_FOLDER_NAME)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = CONFIG.BASE_FOLDER_NAME
		folder.Parent = parentContainer
	end
	basePositions = {}
	baseParts = {}
	for i = 1, CONFIG.BASE_COUNT do
		local angle = ((i - 1) / CONFIG.BASE_COUNT) * math.pi * 2
		local pos = Vector3.new(math.cos(angle) * CONFIG.BASE_RING_RADIUS, CONFIG.BASE_Y, math.sin(angle) * CONFIG.BASE_RING_RADIUS)
		basePositions[i] = pos
		local part = folder:FindFirstChild("Z01_Platform_" .. i) or Instance.new("Part")
		part.Name = "Z01_Platform_" .. i
		part.Size = CONFIG.BASE_SIZE
		part.Anchored = true
		part.CanCollide = true
		part.Transparency = 0.25
		part.Material = Enum.Material.SmoothPlastic
		part.Color = Color3.fromRGB(24, 34, 48)
		part.Position = pos
		part.Parent = folder
		baseParts[i] = part
	end
end
ensureCircleBases()

local function getBaseSpot(idx)
	ensureCircleBases()
	local p = basePositions[idx] or basePositions[1]
	return p + Vector3.new(0, CONFIG.BASE_SIZE.Y * 0.5 + CONFIG.CHAR_OFFSET_Y, 0)
end

local function cancelBaseTween()
	if activeBaseTween then
		pcall(function() activeBaseTween:Cancel() end)
		activeBaseTween = nil
	end
end

local cycleToken = 0
local lastToggleTime = 0

local elfFirstSeenTime = setmetatable({}, { __mode = "k" })
local deferredTickets = setmetatable({}, { __mode = "k" })

task.spawn(function()
	while ScreenGui and ScreenGui.Parent do
		task.wait(CONFIG.ANTI_AFK_INTERVAL)
		if enabled then
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end
end)

task.spawn(function()
	local pingItem = nil
	while ScreenGui and ScreenGui.Parent do
		local fps = math.clamp(math.round(1 / math.max(RunService.Heartbeat:Wait(), 1 / 240)), 1, 240)
		local pingMs = 0
		pcall(function()
			if not pingItem then
				local net = Stats:FindFirstChild("Network")
				local srv = net and net:FindFirstChild("ServerStatsItem")
				pingItem = srv and srv:FindFirstChild("Data Ping")
			end
			if pingItem then pingMs = math.round(pingItem:GetValue()) end
		end)
		lastFps = fps
		lastPingMs = pingMs
		refreshStatusUI()
		task.wait(0.25)
	end
end)

local function getRoot()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function telePos(pos)
	cancelBaseTween()
	local root = getRoot()
	if not root then return end
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = CFrame.new(pos)
end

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
	local pos = touchPart and touchPart.Position or (obj:IsA("Model") and obj:GetPivot().Position or nil)
	return pos, touchPart, prompt, clickDet
end

local function triggerCollect(root, targetObj, mainPart, prompt, clickDet)
	if root and type(firetouchinterest) == "function" then
		if mainPart and mainPart.Parent then
			pcall(function() firetouchinterest(root, mainPart, 0); firetouchinterest(root, mainPart, 1) end)
		end
		if targetObj and targetObj.Parent then
			for _, part in ipairs(targetObj:GetDescendants()) do
				if part:IsA("BasePart") then
					pcall(function() firetouchinterest(root, part, 0); firetouchinterest(root, part, 1) end)
				end
			end
		end
	end
	if prompt and prompt.Parent and type(fireproximityprompt) == "function" then
		pcall(function() fireproximityprompt(prompt) end)
	end
	if clickDet and clickDet.Parent and type(fireclickdetector) == "function" then
		pcall(function() fireclickdetector(clickDet) end)
	end
end

local function getTicketFolder()
	local fx = Workspace:FindFirstChild("Effects")
	return fx and fx:FindFirstChild("Tickets")
end

local function pickSafeTicket(folder)
	if not folder then return nil end
	local now = os.clock()
	local safeFresh, safeDeferred = {}, {}
	for _, child in ipairs(folder:GetChildren()) do
		local pos = getCollectibleData(child)
		if child and child.Parent == folder and pos then
			if getNearestNextbot(pos) >= CONFIG.TICKET_SAFE_MIN_DIST then
				local deferUntil = deferredTickets[child]
				if not deferUntil or now >= deferUntil then
					deferredTickets[child] = nil
					table.insert(safeFresh, child)
				else
					table.insert(safeDeferred, child)
				end
			end
		end
	end
	if #safeFresh > 0 then return safeFresh[math.random(1, #safeFresh)] end
	if #safeDeferred > 0 then return safeDeferred[math.random(1, #safeDeferred)] end
	return nil
end

local function getAllElvesList()
	local elves = {}
	local rigs = Workspace:FindFirstChild("Rigs")
	if rigs then
		for _, child in ipairs(rigs:GetChildren()) do
			if isElfModel(child) then
				if not elfFirstSeenTime[child] then elfFirstSeenTime[child] = os.clock() end
				if getCollectibleData(child) then table.insert(elves, child) end
			end
		end
	end
	return elves
end

local function setUIState(isOn, labelOverride)
	Btn.Text = labelOverride or (isOn and CONFIG.TOGGLE_ON_TEXT or CONFIG.TOGGLE_OFF_TEXT)
	paintButtonState(Btn, BtnStroke, BtnAccent, BtnFill, isOn)
	if not isOn then
		currentActionState = "INACTIVE"
		isCollecting = false
	elseif not isCollecting then
		currentActionState = "HOLD"
	end
	refreshStatusUI()
end

local function startBasePatrolLoop(token)
	task.spawn(function()
		local orbitAngle = nil
		local angularSpeed = CONFIG.BASE_TWEEN_SPEED / math.max(CONFIG.BASE_RING_RADIUS, 1)
		local spotY = CONFIG.BASE_Y + CONFIG.BASE_SIZE.Y * 0.5 + CONFIG.CHAR_OFFSET_Y

		while enabled and cycleToken == token do
			local dt = RunService.Heartbeat:Wait()
			if isCollecting then
				orbitAngle = nil
				continue
			end

			local root = getRoot()
			if not root then
				orbitAngle = nil
				continue
			end

			currentActionState = "HOLD"
			refreshStatusUI()

			if orbitAngle == nil then
				local rel = root.Position - Vector3.new(0, spotY, 0)
				local horiz = Vector3.new(rel.X, 0, rel.Z)
				orbitAngle = (horiz.Magnitude > 1) and math.atan2(horiz.Z, horiz.X) or 0
			end

			orbitAngle = (orbitAngle + angularSpeed * dt) % (math.pi * 2)
			local targetPos = Vector3.new(
				math.cos(orbitAngle) * CONFIG.BASE_RING_RADIUS,
				spotY,
				math.sin(orbitAngle) * CONFIG.BASE_RING_RADIUS
			)

			local dist = (root.Position - targetPos).Magnitude
			if dist > CONFIG.BASE_RING_RADIUS * 2.5 then
				root.AssemblyLinearVelocity = Vector3.zero
				root.CFrame = CFrame.new(targetPos)
			else
				local alpha = math.clamp(dt * math.max(12, CONFIG.BASE_TWEEN_SPEED / 10), 0, 1)
				root.AssemblyLinearVelocity = Vector3.zero
				root.CFrame = root.CFrame:Lerp(CFrame.new(targetPos), alpha)
			end
			currentBaseIndex = (math.floor((orbitAngle / (math.pi * 2)) * CONFIG.BASE_COUNT) % CONFIG.BASE_COUNT) + 1
		end
	end)
end

local function setFakeMovement(active, moveIdx)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local keys = { Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D }
	local dirs = { Vector3.new(0, 0, -1), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(1, 0, 0) }
	if active then
		local idx = ((moveIdx or 1) - 1) % 4 + 1
		if hum then pcall(function() hum:Move(dirs[idx], true) end) end
		if VirtualInputManager then pcall(function() VirtualInputManager:SendKeyEvent(true, keys[idx], false, game) end) end
	else
		if hum then pcall(function() hum:Move(Vector3.zero, true) end) end
		if VirtualInputManager then
			for _, k in ipairs(keys) do pcall(function() VirtualInputManager:SendKeyEvent(false, k, false, game) end) end
		end
	end
end

local function fastCollectElf(token, elf, rigs)
	local seenAt = elfFirstSeenTime[elf] or os.clock()
	local waitRemaining = CONFIG.ELF_SPAWN_DELAY - (os.clock() - seenAt)
	if waitRemaining > 0 then
		currentActionState = "HOLD"
		isCollecting = false
		refreshStatusUI()
		local waitEnd = os.clock() + waitRemaining
		while enabled and cycleToken == token and elf and elf.Parent == rigs and os.clock() < waitEnd do
			task.wait(0.03)
		end
	end
	if not enabled or cycleToken ~= token or not elf or elf.Parent ~= rigs then return end
	local initElfPos = getCollectibleData(elf)
	if not initElfPos then return end

	isCollecting = true
	currentActionState = "COLLECT ELF"
	refreshStatusUI()
	cancelBaseTween()

	local noclipConn = RunService.Stepped:Connect(function()
		local char = LocalPlayer.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then part.CanCollide = false end
			end
		end
	end)

	telePos(initElfPos + Vector3.new(0, 0.5, 0))

	local startTime = os.clock()
	local keyCycle = 1
	local lastKeySwitch = os.clock()
	local spamOffsets = {
		Vector3.new(0, 0.3, 0),
		Vector3.new(2.2, 0.4, 0),
		Vector3.new(-2.2, 0.4, 0),
		Vector3.new(0, 0.4, 2.2),
		Vector3.new(0, 0.4, -2.2),
	}
	local spamIdx = 1
	setFakeMovement(true, keyCycle)

	while enabled and cycleToken == token and elf and elf.Parent == rigs do
		if (os.clock() - startTime) > CONFIG.ELF_MAX_TRY_SECONDS then break end
		local root = getRoot()
		local curPos, curPart, curPrompt, curClick = getCollectibleData(elf)
		if not root or not curPos then break end

		if (os.clock() - lastKeySwitch) >= 0.08 then
			setFakeMovement(false)
			keyCycle = (keyCycle % 4) + 1
			setFakeMovement(true, keyCycle)
			lastKeySwitch = os.clock()
		end

		local offset = spamOffsets[spamIdx]
		spamIdx = (spamIdx % #spamOffsets) + 1
		local anchorPos = curPos + offset

		local dist = (root.Position - curPos).Magnitude
		if dist > 4.5 then
			local duration = math.clamp(dist / CONFIG.ELF_TWEEN_SPEED, 0.015, 0.12)
			if activeElfTween then pcall(function() activeElfTween:Cancel() end) end
			activeElfTween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(anchorPos) })
			activeElfTween:Play()
		else
			if activeElfTween then pcall(function() activeElfTween:Cancel() end); activeElfTween = nil end
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = root.CFrame:Lerp(CFrame.new(anchorPos), 0.75)
			triggerCollect(root, elf, curPart, curPrompt, curClick)
		end

		RunService.Heartbeat:Wait()
	end

	setFakeMovement(false)
	if activeElfTween then pcall(function() activeElfTween:Cancel() end); activeElfTween = nil end
	if noclipConn then noclipConn:Disconnect() end
end

local function collectElvesWithTween(token)
	local rigs = Workspace:FindFirstChild("Rigs")
	if not rigs then return false end
	local elves = getAllElvesList()
	if #elves == 0 then return false end
	local didAny = false
	for _, elf in ipairs(elves) do
		if not enabled or cycleToken ~= token then break end
		if elf and elf.Parent == rigs then
			didAny = true
			fastCollectElf(token, elf, rigs)
			isCollecting = false
			currentActionState = "HOLD"
			refreshStatusUI()
		end
	end
	return didAny
end

local function collectSingleTicketSafe(token)
	local folder = getTicketFolder()
	if not folder then return false end
	local didAny, safetyCount = false, 0
	while enabled and cycleToken == token and safetyCount < 60 do
		if #getAllElvesList() > 0 then break end
		local target = pickSafeTicket(folder)
		if not target then break end
		safetyCount += 1
		isCollecting = true
		currentActionState = "FARM TICKET"
		refreshStatusUI()
		cancelBaseTween()
		didAny = true
		local startTime = os.clock()
		local skippedByNextbot = false
		while enabled and cycleToken == token and target.Parent == folder and (os.clock() - startTime) < CONFIG.TICKET_MAX_WAIT do
			local curPos, curPart, curPrompt, curClick = getCollectibleData(target)
			if not curPos then break end
			if getNearestNextbot(curPos) <= CONFIG.FARM_DANGER_RADIUS then
				skippedByNextbot = true
				deferredTickets[target] = os.clock() + CONFIG.TARGET_COOLDOWN_SEC
				break
			end
			telePos(curPos + Vector3.new(0, 0.8, 0))
			triggerCollect(getRoot(), target, curPart, curPrompt, curClick)
			task.wait(CONFIG.TICKET_STEP_WAIT)
		end
		isCollecting = false
		currentActionState = "HOLD"
		refreshStatusUI()
		if enabled and cycleToken == token and not skippedByNextbot then
			telePos(getBaseSpot(currentBaseIndex))
			task.wait(CONFIG.TICKET_HOLD_PULSE)
		end
	end
	return didAny
end

local function startTicketLoop(token)
	task.spawn(function()
		while enabled and cycleToken == token do
			local didAny = false
			if collectSingleTicketSafe(token) then didAny = true end
			if collectElvesWithTween(token) then didAny = true end
			if didAny and enabled and cycleToken == token then
				isCollecting = false
				currentActionState = "HOLD"
				refreshStatusUI()
				telePos(getBaseSpot(currentBaseIndex))
			end
			task.wait(CONFIG.IDLE_CHECK_WAIT)
		end
	end)
end

local function activateAutoTickets()
	local root = getRoot()
	if not root then
		enabled = false
		setUIState(false, "WAITING CHAR...")
		task.delay(1.0, function() if not enabled then setUIState(false) end end)
		return
	end
	cycleToken += 1
	local token = cycleToken
	isCollecting = false
	currentActionState = "HOLD"
	setUIState(true)
	ensureCircleBases()
	startBasePatrolLoop(token)
	startTicketLoop(token)
end

local function toggleAutoTickets()
	local now = os.clock()
	if now - lastToggleTime < 0.25 then return end
	lastToggleTime = now
	enabled = not enabled
	if enabled then
		activateAutoTickets()
	else
		cycleToken += 1
		isCollecting = false
		currentActionState = "INACTIVE"
		setFakeMovement(false)
		cancelBaseTween()
		if activeElfTween then pcall(function() activeElfTween:Cancel() end); activeElfTween = nil end
		setUIState(false)
	end
end

local function copyAndJoinDiscord()
	local copied = false
	if type(setclipboard) == "function" then copied = pcall(setclipboard, CONFIG.DISCORD_INVITE)
	elseif type(toclipboard) == "function" then copied = pcall(toclipboard, CONFIG.DISCORD_INVITE) end

	local opened = false
	local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (syn and syn.request)
	if req then
		pcall(function()
			req({
				Url = "http://127.0",
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json", ["Origin"] = "https://discord.com" },
				Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", args = { code = CONFIG.DISCORD_INVITE:match("([^/]+)$") or "" }, nonce = tostring(os.clock()) }),
			})
			opened = true
		end)
	end

	TopDiscordBtn.Text = copied and (opened and "JOINING" or "COPIED") or "READY"
	task.delay(1.5, function() TopDiscordBtn.Text = CONFIG.DISCORD_BTN_TEXT end)
end

Btn.MouseButton1Click:Connect(toggleAutoTickets)
TopDiscordBtn.MouseButton1Click:Connect(copyAndJoinDiscord)

LocalPlayer.CharacterAdded:Connect(function()
	if enabled then
		task.wait(0.6)
		if enabled then activateAutoTickets() end
	end
end)

-- Áp dụng trạng thái bật/tắt mặc định từ getgenv().Z01_Config
task.defer(function()
	if CONFIG.DEFAULT_ANTI_LAG then setAntiLagState(true) end
	if CONFIG.DEFAULT_CLEAR_VISION then setClearVisionState(true) end
	if CONFIG.DEFAULT_ESP then setEspState(true) end
	if CONFIG.DEFAULT_AUTO_TICKETS then
		enabled = true
		activateAutoTickets()
	end
end)

-- Auto Respawn chạy ngầm (không UI/Button)
do
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local CoreGui = game:GetService("CoreGui")

	local LocalPlayer = Players.LocalPlayer
	local cfg = (getgenv and type(getgenv().Z01_Config) == "table") and getgenv().Z01_Config or {}
	local respawnEnabled = (cfg.DEFAULT_AUTO_RESPAWN ~= false)
	local checkInterval = cfg.RESPAWN_CHECK_INTERVAL or 0.25
	local respawnCooldown = cfg.RESPAWN_COOLDOWN or 0.6

	pcall(function()
		local parentGui = (gethui and gethui()) or CoreGui or LocalPlayer:FindFirstChild("PlayerGui")
		local oldUi = parentGui and parentGui:FindFirstChild("Z01_AutoRespawnUI")
		if oldUi then oldUi:Destroy() end
	end)

	if getgenv then
		if getgenv().Z01_AutoRespawnThread then
			pcall(function() task.cancel(getgenv().Z01_AutoRespawnThread) end)
			getgenv().Z01_AutoRespawnThread = nil
		end
	end

	local setPlayerModeRemote = nil
	local function getSetPlayerMode()
		if setPlayerModeRemote and setPlayerModeRemote.Parent then
			return setPlayerModeRemote
		end
		for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
			if obj.Name == "SetPlayerMode" and (obj:IsA("RemoteEvent") or obj:IsA("UnreliableRemoteEvent")) then
				setPlayerModeRemote = obj
				return obj
			end
		end
		return nil
	end

	local function triggerRespawn()
		local remote = getSetPlayerMode()
		if remote then
			pcall(function()
				remote:FireServer(true)
			end)
		end
	end

	local thread = task.spawn(function()
		while task.wait(checkInterval) do
			if respawnEnabled then
				local char = LocalPlayer.Character
				if char then
					local isDowned = char:GetAttribute("Downed")
					local hum = char:FindFirstChildOfClass("Humanoid")
					if isDowned == true or (hum and hum.Health <= 0) then
						triggerRespawn()
						task.wait(respawnCooldown)
					end
				end
			end
		end
	end)

	if getgenv then
		getgenv().Z01_AutoRespawnThread = thread
	end
end
