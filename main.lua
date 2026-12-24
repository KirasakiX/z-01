local CONFIG = {
	SCRIPT_NAME = "Z-01 HUB",
	SCRIPT_TAG = "PREMIUM",
	TOGGLE_OFF_TEXT = "AUTO TICKETS : OFF",
	TOGGLE_ON_TEXT = "AUTO TICKETS : ON",
	ANTILAG_OFF_TEXT = "ANTI LAG : OFF",
	ANTILAG_ON_TEXT = "ANTI LAG : ON",
	VISION_OFF_TEXT = "CLEAR VISION : OFF",
	VISION_ON_TEXT = "CLEAR VISION : ON",
	ESP_OFF_TEXT = "ESP PLAYER / NEXTBOT : OFF",
	ESP_ON_TEXT = "ESP PLAYER / NEXTBOT : ON",
	DISCORD_BTN_TEXT = "JOIN DISCORD • COPY & OPEN",
	DISCORD_INVITE = "https://discord.gg",

	UI_NAME = "AutoTicketsUI",
	BASE_FOLDER_NAME = "Z01_SafeZone",
	ESP_TAG_NAME = "Z01_ESP_Tag",
	ESP_HL_NAME = "Z01_ESP_Highlight",

	-- Cấu hình 6 Base nhỏ xếp thành hình tròn ở trên cao
	BASE_Y = 950,
	BASE_COUNT = 6,
	BASE_RING_RADIUS = 140,
	BASE_SIZE = Vector3.new(24, 2.5, 24),
	BASE_ORBIT_SPEED = 0.22, -- Tốc độ bay vòng tròn mượt, điềm đạm (rad/s)
	CHAR_OFFSET_Y = 4.2,

	-- Chỉ né Ticket nếu có Nextbot ở gần (không né Elf)
	TICKET_SAFE_MIN_DIST = 45,
	FARM_DANGER_RADIUS = 38,
	TARGET_COOLDOWN_SEC = 8.0,

	TICKET_MAX_WAIT = 0.32,
	TICKET_STEP_WAIT = 0.025,
	TICKET_HOLD_PULSE = 0.06,

	ELF_SPAWN_DELAY = 0.45,
	ELF_TWEEN_SPEED = 420,
	ELF_MAX_TRY_SECONDS = 4.5,

	IDLE_CHECK_WAIT = 0.05,
	STATS_UPDATE_INTERVAL = 1.0,
	ANTI_AFK_INTERVAL = 1200,
}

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

-- Palette: Robot Cyan + Christmas Frost
local C_BG = Color3.fromRGB(10, 15, 24)
local C_PANEL = Color3.fromRGB(17, 25, 39)
local C_PANEL_DARK = Color3.fromRGB(13, 19, 31)

local C_GOLD = Color3.fromRGB(255, 212, 92)
local C_GOLD_BG_ON = Color3.fromRGB(255, 212, 92)
local C_GOLD_TEXT_ON = Color3.fromRGB(22, 18, 8)

local C_FROST = Color3.fromRGB(112, 224, 255)
local C_FROST_BG_ON = Color3.fromRGB(112, 224, 255)
local C_FROST_TEXT_ON = Color3.fromRGB(8, 20, 32)

local C_DISCORD = Color3.fromRGB(36, 48, 78)
local C_DISCORD_ACCENT = Color3.fromRGB(112, 224, 255)
local C_SNOW = Color3.fromRGB(242, 250, 255)
local C_SUB = Color3.fromRGB(145, 169, 196)

local EXPANDED_SIZE = UDim2.new(0, 304, 0, 356)
local COLLAPSED_SIZE = UDim2.new(0, 316, 0, 44)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = CONFIG.UI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.AutoLocalize = false
ScreenGui.DisplayOrder = 999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- Card chính chứa header + stats + vùng cuộn nút chức năng
local Card = Instance.new("Frame")
Card.Name = "MainCard"
Card.AnchorPoint = Vector2.new(0, 0)
Card.Position = UDim2.new(0, -360, 0, 78)
Card.Size = EXPANDED_SIZE
Card.BackgroundColor3 = C_BG
Card.BackgroundTransparency = 0.04
Card.BorderSizePixel = 0
Card.ClipsDescendants = true
Card.ZIndex = 10
Card.Parent = ScreenGui

local CardCorner = Instance.new("UICorner")
CardCorner.CornerRadius = UDim.new(0, 15)
CardCorner.Parent = Card

local CardStroke = Instance.new("UIStroke")
CardStroke.Thickness = 1.6
CardStroke.Transparency = 0.12
CardStroke.Color = C_FROST
CardStroke.Parent = Card

local Rail = Instance.new("Frame")
Rail.Size = UDim2.new(0, 4, 1, -18)
Rail.Position = UDim2.new(0, 10, 0, 9)
Rail.BackgroundColor3 = C_FROST
Rail.BorderSizePixel = 0
Rail.ZIndex = 11
Rail.Parent = Card
Instance.new("UICorner", Rail).CornerRadius = UDim.new(1, 0)

local TitleHolder = Instance.new("Frame")
TitleHolder.Position = UDim2.new(0, 22, 0, 9)
TitleHolder.Size = UDim2.new(0, 168, 0, 26)
TitleHolder.BackgroundTransparency = 1
TitleHolder.ZIndex = 11
TitleHolder.Parent = Card

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0, 84, 1, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = CONFIG.SCRIPT_NAME
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.TextSize = 16
TitleLbl.TextColor3 = C_SNOW
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 12
TitleLbl.Parent = TitleHolder

local TitleGrad = Instance.new("UIGradient")
TitleGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C_SNOW),
	ColorSequenceKeypoint.new(1, C_FROST),
})
TitleGrad.Parent = TitleLbl

local TagPill = Instance.new("Frame")
TagPill.Size = UDim2.new(0, 66, 0, 18)
TagPill.Position = UDim2.new(0, 88, 0.5, -9)
TagPill.BackgroundColor3 = Color3.fromRGB(48, 39, 16)
TagPill.BorderSizePixel = 0
TagPill.ZIndex = 12
TagPill.Parent = TitleHolder
Instance.new("UICorner", TagPill).CornerRadius = UDim.new(0, 6)

local TagStroke = Instance.new("UIStroke")
TagStroke.Color = C_GOLD
TagStroke.Thickness = 1.1
TagStroke.Transparency = 0.2
TagStroke.Parent = TagPill

local TagText = Instance.new("TextLabel")
TagText.Size = UDim2.new(1, 0, 1, 0)
TagText.BackgroundTransparency = 1
TagText.Text = CONFIG.SCRIPT_TAG
TagText.Font = Enum.Font.GothamBlack
TagText.TextSize = 9.5
TagText.TextColor3 = C_GOLD
TagText.ZIndex = 13
TagText.Parent = TagPill

local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeBtn"
MinBtn.AnchorPoint = Vector2.new(1, 0)
MinBtn.Position = UDim2.new(1, -9, 0, 8)
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.BackgroundColor3 = C_PANEL
MinBtn.Text = "—"
MinBtn.Font = Enum.Font.GothamBlack
MinBtn.TextSize = 15
MinBtn.TextColor3 = C_SNOW
MinBtn.AutoButtonColor = false
MinBtn.Active = true
MinBtn.ZIndex = 15
MinBtn.Parent = Card
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 8)

local MinBtnStroke = Instance.new("UIStroke")
MinBtnStroke.Color = C_FROST
MinBtnStroke.Thickness = 1.2
MinBtnStroke.Transparency = 0.25
MinBtnStroke.Parent = MinBtn

-- Badge ON/OFF: chỉ hiện khi thu gọn, tách biệt rõ với PREMIUM và nút +
local Badge = Instance.new("Frame")
Badge.AnchorPoint = Vector2.new(1, 0.5)
Badge.Position = UDim2.new(1, -44, 0, 22)
Badge.Size = UDim2.new(0, 56, 0, 22)
Badge.BackgroundColor3 = C_PANEL
Badge.BorderSizePixel = 0
Badge.Visible = false
Badge.ZIndex = 14
Badge.Parent = Card
Instance.new("UICorner", Badge).CornerRadius = UDim.new(1, 0)

local BadgeStroke = Instance.new("UIStroke")
BadgeStroke.Color = C_FROST
BadgeStroke.Thickness = 1
BadgeStroke.Transparency = 0.35
BadgeStroke.Parent = Badge

local Dot = Instance.new("Frame")
Dot.Size = UDim2.new(0, 6, 0, 6)
Dot.Position = UDim2.new(0, 8, 0.5, -3)
Dot.BackgroundColor3 = C_FROST
Dot.BorderSizePixel = 0
Dot.ZIndex = 15
Dot.Parent = Badge
Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

local BadgeText = Instance.new("TextLabel")
BadgeText.Size = UDim2.new(1, -17, 1, 0)
BadgeText.Position = UDim2.new(0, 17, 0, 0)
BadgeText.BackgroundTransparency = 1
BadgeText.Text = "OFF"
BadgeText.Font = Enum.Font.GothamBold
BadgeText.TextSize = 10
BadgeText.TextColor3 = C_FROST
BadgeText.TextXAlignment = Enum.TextXAlignment.Left
BadgeText.ZIndex = 15
BadgeText.Parent = Badge

local BodyFrame = Instance.new("Frame")
BodyFrame.Name = "BodyFrame"
BodyFrame.Position = UDim2.new(0, 0, 0, 40)
BodyFrame.Size = UDim2.new(1, 0, 1, -40)
BodyFrame.BackgroundTransparency = 1
BodyFrame.ZIndex = 11
BodyFrame.Parent = Card

local MetaLbl = Instance.new("TextLabel")
MetaLbl.Size = UDim2.new(1, -34, 0, 16)
MetaLbl.Position = UDim2.new(0, 22, 0, 1)
MetaLbl.BackgroundTransparency = 1
MetaLbl.Text = "FPS --   •   PING --ms   •   HOLD"
MetaLbl.Font = Enum.Font.GothamBold
MetaLbl.TextSize = 11
MetaLbl.TextColor3 = C_SUB
MetaLbl.TextXAlignment = Enum.TextXAlignment.Left
MetaLbl.ZIndex = 11
MetaLbl.Parent = BodyFrame

local StatsRow = Instance.new("Frame")
StatsRow.Name = "StatsRow"
StatsRow.AnchorPoint = Vector2.new(0.5, 0)
StatsRow.Position = UDim2.new(0.5, 4, 0, 22)
StatsRow.Size = UDim2.new(1, -34, 0, 46)
StatsRow.BackgroundTransparency = 1
StatsRow.ZIndex = 11
StatsRow.Parent = BodyFrame

local StatsGrid = Instance.new("UIGridLayout")
StatsGrid.CellSize = UDim2.new(0.315, 0, 1, 0)
StatsGrid.CellPadding = UDim2.new(0.027, 0, 0, 0)
StatsGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
StatsGrid.SortOrder = Enum.SortOrder.LayoutOrder
StatsGrid.Parent = StatsRow

local function createStatCard(order, titleText, valueColor)
	local box = Instance.new("Frame")
	box.LayoutOrder = order
	box.BackgroundColor3 = C_PANEL_DARK
	box.BorderSizePixel = 0
	box.ZIndex = 12
	box.Parent = StatsRow
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)

	local stroke = Instance.new("UIStroke")
	stroke.Color = valueColor
	stroke.Thickness = 1
	stroke.Transparency = 0.6
	stroke.Parent = box

	local topLbl = Instance.new("TextLabel")
	topLbl.Size = UDim2.new(1, -6, 0, 14)
	topLbl.Position = UDim2.new(0, 3, 0, 5)
	topLbl.BackgroundTransparency = 1
	topLbl.Text = titleText
	topLbl.Font = Enum.Font.GothamBold
	topLbl.TextSize = 9
	topLbl.TextColor3 = C_SUB
	topLbl.ZIndex = 13
	topLbl.Parent = box

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(1, -6, 0, 20)
	valLbl.Position = UDim2.new(0, 3, 0, 20)
	valLbl.BackgroundTransparency = 1
	valLbl.Text = "--"
	valLbl.Font = Enum.Font.GothamBlack
	valLbl.TextSize = 14
	valLbl.TextScaled = true
	valLbl.TextColor3 = valueColor
	valLbl.ZIndex = 13
	valLbl.Parent = box

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = 10
	constraint.MaxTextSize = 15
	constraint.Parent = valLbl

	return valLbl
end

local LvValLbl = createStatCard(1, "LEVEL", C_FROST)
local TicketValLbl = createStatCard(2, "TICKETS", C_GOLD)
local GainedValLbl = createStatCard(3, "COLLECTED", C_FROST)
GainedValLbl.Text = "+0"

-- Khung cuộn dọc tách riêng cho các nút chức năng (lướt mượt trên cả PC & mobile)
local ActionScroll = Instance.new("ScrollingFrame")
ActionScroll.Name = "ActionScroll"
ActionScroll.AnchorPoint = Vector2.new(0.5, 0)
ActionScroll.Position = UDim2.new(0.5, 4, 0, 76)
ActionScroll.Size = UDim2.new(1, -34, 0, 174)
ActionScroll.BackgroundColor3 = C_PANEL_DARK
ActionScroll.BackgroundTransparency = 0.35
ActionScroll.BorderSizePixel = 0
ActionScroll.ScrollBarThickness = 4
ActionScroll.ScrollBarImageColor3 = C_FROST
ActionScroll.ScrollingDirection = Enum.ScrollingDirection.Y
ActionScroll.ElasticBehavior = Enum.ElasticBehavior.Always
ActionScroll.CanvasSize = UDim2.new(0, 0, 0, 220)
ActionScroll.ClipsDescendants = true
ActionScroll.Active = true
ActionScroll.ZIndex = 12
ActionScroll.Parent = BodyFrame
Instance.new("UICorner", ActionScroll).CornerRadius = UDim.new(0, 12)

local ActionPad = Instance.new("UIPadding")
ActionPad.PaddingTop = UDim.new(0, 8)
ActionPad.PaddingBottom = UDim.new(0, 8)
ActionPad.PaddingLeft = UDim.new(0, 8)
ActionPad.PaddingRight = UDim.new(0, 10)
ActionPad.Parent = ActionScroll

local ActionList = Instance.new("UIListLayout")
ActionList.Padding = UDim.new(0, 8)
ActionList.HorizontalAlignment = Enum.HorizontalAlignment.Center
ActionList.SortOrder = Enum.SortOrder.LayoutOrder
ActionList.Parent = ActionScroll

local function syncScrollCanvas()
	ActionScroll.CanvasSize = UDim2.new(0, 0, 0, ActionList.AbsoluteContentSize.Y + 18)
end
ActionList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncScrollCanvas)

local function createActionButton(name, order, height, accentColor, defaultText)
	local b = Instance.new("TextButton")
	b.Name = name
	b.LayoutOrder = order
	b.Size = UDim2.new(1, 0, 0, height)
	b.BackgroundColor3 = C_PANEL
	b.TextColor3 = accentColor
	b.Font = Enum.Font.GothamBlack
	b.TextSize = 12
	b.TextScaled = true
	b.Text = defaultText
	b.AutoButtonColor = false
	b.Active = true
	b.ZIndex = 13
	b.Parent = ActionScroll

	local ts = Instance.new("UITextSizeConstraint")
	ts.MinTextSize = 9
	ts.MaxTextSize = 13
	ts.Parent = b

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = b
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)

	local st = Instance.new("UIStroke")
	st.Color = accentColor
	st.Thickness = 1.4
	st.Transparency = 0.1
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = b

	return b, st
end

local function applyToggleStyle(btn, stroke, isOn, isGold)
	local accent = isGold and C_GOLD or C_FROST
	local onBg = isGold and C_GOLD_BG_ON or C_FROST_BG_ON
	local onText = isGold and C_GOLD_TEXT_ON or C_FROST_TEXT_ON

	if isOn then
		btn.BackgroundColor3 = onBg
		btn.TextColor3 = onText
		stroke.Color = accent
		stroke.Thickness = 1.6
	else
		btn.BackgroundColor3 = C_PANEL
		btn.TextColor3 = accent
		stroke.Color = accent
		stroke.Thickness = 1.3
	end
end

local Btn, BtnStroke = createActionButton("ToggleBtn", 1, 44, C_GOLD, CONFIG.TOGGLE_OFF_TEXT)
local AntiLagBtn, AntiLagStroke = createActionButton("AntiLagBtn", 2, 44, C_FROST, CONFIG.ANTILAG_OFF_TEXT)
local VisionBtn, VisionStroke = createActionButton("VisionBtn", 3, 44, C_FROST, CONFIG.VISION_OFF_TEXT)
local EspBtn, EspStroke = createActionButton("EspBtn", 4, 44, C_FROST, CONFIG.ESP_OFF_TEXT)
syncScrollCanvas()

-- Card Discord tách riêng nằm hẳn ở dưới cuối UI (ngoài khung nút chức năng)
local DiscordCard = Instance.new("Frame")
DiscordCard.Name = "DiscordFooter"
DiscordCard.AnchorPoint = Vector2.new(0, 0)
DiscordCard.Position = UDim2.new(0, -360, 0, 78 + EXPANDED_SIZE.Offset + 8)
DiscordCard.Size = UDim2.new(0, 304, 0, 44)
DiscordCard.BackgroundColor3 = C_DISCORD
DiscordCard.BackgroundTransparency = 0.05
DiscordCard.BorderSizePixel = 0
DiscordCard.ZIndex = 10
DiscordCard.Parent = ScreenGui
Instance.new("UICorner", DiscordCard).CornerRadius = UDim.new(0, 13)

local DiscordCardStroke = Instance.new("UIStroke")
DiscordCardStroke.Color = C_DISCORD_ACCENT
DiscordCardStroke.Thickness = 1.4
DiscordCardStroke.Transparency = 0.2
DiscordCardStroke.Parent = DiscordCard

local DiscordBtn = Instance.new("TextButton")
DiscordBtn.Name = "DiscordBtn"
DiscordBtn.Size = UDim2.new(1, 0, 1, 0)
DiscordBtn.BackgroundTransparency = 1
DiscordBtn.Text = CONFIG.DISCORD_BTN_TEXT
DiscordBtn.Font = Enum.Font.GothamBlack
DiscordBtn.TextSize = 11.5
DiscordBtn.TextColor3 = C_SNOW
DiscordBtn.AutoButtonColor = false
DiscordBtn.Active = true
DiscordBtn.ZIndex = 12
DiscordBtn.Parent = DiscordCard

local function syncDiscordPosition()
	local cardBottomY = Card.Position.Y.Offset + Card.Size.Y.Offset
	DiscordCard.Position = UDim2.new(0, Card.Position.X.Offset, 0, cardBottomY + 8)
	DiscordCard.Size = UDim2.new(0, Card.Size.X.Offset, 0, 44)
end

TweenService:Create(
	Card,
	TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	{ Position = UDim2.new(0, 16, 0, 78) }
):Play()

task.spawn(function()
	local endTime = os.clock() + 0.7
	while ScreenGui and ScreenGui.Parent and os.clock() < endTime do
		syncDiscordPosition()
		RunService.RenderStepped:Wait()
	end
	syncDiscordPosition()
end)

local isMinimized = false
local lastMinTime = 0
local function toggleMinimize()
	local now = os.clock()
	if now - lastMinTime < 0.25 then return end
	lastMinTime = now

	isMinimized = not isMinimized
	MinBtn.Text = isMinimized and "+" or "—"

	if isMinimized then
		BodyFrame.Visible = false
		TagPill.Visible = true
		Badge.Visible = true
		TweenService:Create(
			Card,
			TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = COLLAPSED_SIZE }
		):Play()
		TweenService:Create(
			CardCorner,
			TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ CornerRadius = UDim.new(0, 22) }
		):Play()
	else
		Badge.Visible = false
		TweenService:Create(
			Card,
			TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = EXPANDED_SIZE }
		):Play()
		TweenService:Create(
			CardCorner,
			TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ CornerRadius = UDim.new(0, 15) }
		):Play()
		task.delay(0.12, function()
			if not isMinimized then
				TagPill.Visible = true
				BodyFrame.Visible = true
			end
		end)
	end

	task.spawn(function()
		local endTime = os.clock() + 0.35
		while ScreenGui and ScreenGui.Parent and os.clock() < endTime do
			syncDiscordPosition()
			RunService.RenderStepped:Wait()
		end
		syncDiscordPosition()
	end)
end

MinBtn.MouseButton1Click:Connect(toggleMinimize)

-- ============================================================================
-- 1. HỆ THỐNG ANTI LAG
-- ============================================================================
local antiLagEnabled = false
local antiLagConn = nil

local function isProtectedTicketObject(inst)
	local fx = Workspace:FindFirstChild("Effects")
	local tickets = fx and fx:FindFirstChild("Tickets")
	if tickets and inst:IsDescendantOf(tickets) then
		return true
	end
	return false
end

local function optimizeInstance(obj)
	if not obj or not obj.Parent then return end
	if isProtectedTicketObject(obj) then return end

	if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
		or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
		pcall(function()
			obj.Enabled = false
			obj:Destroy()
		end)
	elseif obj:IsA("Highlight") and obj.Name ~= CONFIG.ESP_HL_NAME then
		pcall(function()
			obj.Enabled = false
		end)
	elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
		pcall(function()
			obj.Enabled = false
		end)
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		if obj.Parent and obj.Parent.Name ~= "Head" then
			pcall(function()
				obj.Transparency = 1
			end)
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

local function toggleAntiLag()
	antiLagEnabled = not antiLagEnabled
	AntiLagBtn.Text = antiLagEnabled and CONFIG.ANTILAG_ON_TEXT or CONFIG.ANTILAG_OFF_TEXT
	applyToggleStyle(AntiLagBtn, AntiLagStroke, antiLagEnabled, false)

	if antiLagEnabled then
		task.spawn(applyFastModeAndDeleteEffects)
		if antiLagConn then
			pcall(function() antiLagConn:Disconnect() end)
		end
		antiLagConn = Workspace.DescendantAdded:Connect(function(desc)
			if antiLagEnabled then
				task.defer(optimizeInstance, desc)
			end
		end)
	else
		if antiLagConn then
			pcall(function() antiLagConn:Disconnect() end)
			antiLagConn = nil
		end
	end
end

AntiLagBtn.MouseButton1Click:Connect(toggleAntiLag)

-- ============================================================================
-- 2. HỆ THỐNG CLEAR VISION
-- ============================================================================
local clearVisionEnabled = false
local visionConn = nil
local origLighting = {
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	FogEnd = Lighting.FogEnd,
	FogStart = Lighting.FogStart,
	GlobalShadows = Lighting.GlobalShadows,
	Ambient = Lighting.Ambient,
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
				child.Density = 0
				child.Offset = 0
				child.Haze = 0
				child.Glare = 0
			elseif child:IsA("Clouds") then
				child.Enabled = false
			end
		end
	end)
end

local function toggleClearVision()
	clearVisionEnabled = not clearVisionEnabled
	VisionBtn.Text = clearVisionEnabled and CONFIG.VISION_ON_TEXT or CONFIG.VISION_OFF_TEXT
	applyToggleStyle(VisionBtn, VisionStroke, clearVisionEnabled, false)

	if clearVisionEnabled then
		applyClearVision()
		if visionConn then
			pcall(function() visionConn:Disconnect() end)
		end
		visionConn = Lighting.Changed:Connect(function()
			if clearVisionEnabled then
				applyClearVision()
			end
		end)
	else
		if visionConn then
			pcall(function() visionConn:Disconnect() end)
			visionConn = nil
		end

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

VisionBtn.MouseButton1Click:Connect(toggleClearVision)

-- ============================================================================
-- 3. HỆ THỐNG ESP PLAYER / NEXTBOT (LOẠI TRỪ ELF EVENT)
-- ============================================================================
local function getTargetPart(model)
	return model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("Head")
		or model:FindFirstChild("Torso")
		or model.PrimaryPart
		or model:FindFirstChildWhichIsA("BasePart")
end

local function isRealPlayer(model)
	if Players:GetPlayerFromCharacter(model) then
		return true
	end
	if Players:FindFirstChild(model.Name) then
		return true
	end
	return false
end

local function isElfModel(model)
	if not model then return false end
	local lowerName = string.lower(tostring(model.Name))
	if model.Name == "Elf" or string.find(lowerName, "elf", 1, true) then
		return true
	end
	return false
end

local function getScanFolders()
	local folders = {}
	local gameFolder = Workspace:FindFirstChild("Game")
	if gameFolder and gameFolder:FindFirstChild("Players") then
		table.insert(folders, gameFolder.Players)
	end
	if Workspace:FindFirstChild("Rigs") then
		table.insert(folders, Workspace.Rigs)
	end
	table.insert(folders, Workspace)
	return folders
end

local function isNextbotModel(model, folder)
	if not model or not model:IsA("Model") then return false end
	if model == LocalPlayer.Character then return false end
	if isRealPlayer(model) then return false end
	if isElfModel(model) then return false end

	local hasHum = model:FindFirstChildOfClass("Humanoid")
	local isEvadeFolder = (folder and (folder.Name == "Players" or folder.Name == "Rigs"))
	return (hasHum ~= nil or isEvadeFolder) and (getTargetPart(model) ~= nil)
end

local function getNearestNextbot(checkPos)
	local myChar = LocalPlayer.Character
	local minDist = math.huge
	local nearestPart = nil
	local seen = {}

	for _, folder in ipairs(getScanFolders()) do
		for _, child in ipairs(folder:GetChildren()) do
			if child:IsA("Model") and child ~= myChar and not seen[child] then
				seen[child] = true
				if isNextbotModel(child, folder) then
					local part = getTargetPart(child)
					if part then
						local dist = (part.Position - checkPos).Magnitude
						if dist < minDist then
							minDist = dist
							nearestPart = part
						end
					end
				end
			end
		end
	end

	return minDist, nearestPart
end

local function applyESP(model, isPlayer, dist)
	local part = getTargetPart(model)
	if not part then return end

	local color = isPlayer and Color3.fromRGB(95, 215, 255) or Color3.fromRGB(255, 65, 65)
	local roleText = isPlayer and "NGƯỜI CHƠI" or "NEXTBOT"

	local hl = model:FindFirstChild(CONFIG.ESP_HL_NAME)
	if not hl then
		hl = Instance.new("Highlight")
		hl.Name = CONFIG.ESP_HL_NAME
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillTransparency = 0.65
		hl.OutlineTransparency = 0
		hl.Parent = model
	end
	hl.FillColor = color
	hl.OutlineColor = color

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
		lbl.Text = string.format("[%s] %s (%dm)", roleText, model.Name, math.floor(dist))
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
					continue
				end

				local isPlr = isRealPlayer(child)
				local isBot = isNextbotModel(child, folder)
				if isPlr or isBot then
					local part = getTargetPart(child)
					if part then
						seen[child] = true
						local dist = (part.Position - myRoot.Position).Magnitude
						applyESP(child, isPlr, dist)
					end
				end
			end
		end
	end
end

local espConn = RunService.Heartbeat:Connect(function()
	if not espEnabled then return end
	if tick() - lastEspTick < 0.2 then return end
	lastEspTick = tick()
	pcall(scanEntitiesESP)
end)

if getgenv then
	getgenv().Z01_ESP_Conn = espConn
end

local function toggleESP()
	espEnabled = not espEnabled
	EspBtn.Text = espEnabled and CONFIG.ESP_ON_TEXT or CONFIG.ESP_OFF_TEXT
	applyToggleStyle(EspBtn, EspStroke, espEnabled, false)

	if espEnabled then
		pcall(scanEntitiesESP)
	else
		clearESP()
	end
end

EspBtn.MouseButton1Click:Connect(toggleESP)

-- ============================================================================
-- 4. THỐNG KÊ LEVEL & TICKETS
-- ============================================================================
local function extractNumber(str)
	if not str then return 0 end
	local clean = string.gsub(tostring(str), "[^%d]", "")
	return tonumber(clean) or 0
end

local function getEvadeStats()
	local lvlText = "--"
	local ticketNum = nil

	pcall(function()
		local hp = PlayerGui:FindFirstChild("HomePage")
		local root = hp and hp:FindFirstChild("Root")
		local bottom = root and root:FindFirstChild("Bottom")

		local lvlObj = bottom and bottom:FindFirstChild("Level") and bottom.Level:FindFirstChild("Level")
		if lvlObj and lvlObj:IsA("TextLabel") then
			lvlText = tostring(extractNumber(lvlObj.Text))
		end

		local left = bottom and bottom:FindFirstChild("Left")
		local tObj = left
			and left:FindFirstChild("Tickets")
			and left.Tickets:FindFirstChild("Pill")
			and left.Tickets.Pill:FindFirstChild("Body")
			and left.Tickets.Pill.Body:FindFirstChild("Amount")
		if tObj and tObj:IsA("TextLabel") then
			ticketNum = extractNumber(tObj.Text)
		end
	end)

	return lvlText, ticketNum
end

local startTickets = nil

task.spawn(function()
	while ScreenGui and ScreenGui.Parent do
		local lvlStr, curTickets = getEvadeStats()
		LvValLbl.Text = lvlStr
		if curTickets ~= nil then
			if startTickets == nil then
				startTickets = curTickets
			end
			local gained = math.max(0, curTickets - startTickets)
			TicketValLbl.Text = tostring(curTickets)
			GainedValLbl.Text = "+" .. tostring(gained)
		end
		task.wait(CONFIG.STATS_UPDATE_INTERVAL)
	end
end)

-- ============================================================================
-- 5. HỆ THỐNG 6 BASE NHỎ XẾP HÌNH TRÒN TRÊN CAO + BAY LIÊN MẠCH CHILL
-- ============================================================================
local basePositions = {}
local baseParts = {}
local orbitAngle = 0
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
		local pos = Vector3.new(
			math.cos(angle) * CONFIG.BASE_RING_RADIUS,
			CONFIG.BASE_Y,
			math.sin(angle) * CONFIG.BASE_RING_RADIUS
		)
		basePositions[i] = pos

		local partName = "Z01_Platform_" .. tostring(i)
		local part = folder:FindFirstChild(partName)
		if not part then
			part = Instance.new("Part")
			part.Name = partName
			part.Size = CONFIG.BASE_SIZE
			part.Anchored = true
			part.CanCollide = true
			part.Transparency = 0.25
			part.Material = Enum.Material.SmoothPlastic
			part.Color = Color3.fromRGB(22, 38, 56)
			part.Parent = folder
		end
		part.Position = pos
		baseParts[i] = part
	end
end

ensureCircleBases()

local function getOrbitSpot(angle)
	local bob = math.sin(angle * 3) * 1.4
	local pos = Vector3.new(
		math.cos(angle) * CONFIG.BASE_RING_RADIUS,
		CONFIG.BASE_Y + CONFIG.BASE_SIZE.Y * 0.5 + CONFIG.CHAR_OFFSET_Y + bob,
		math.sin(angle) * CONFIG.BASE_RING_RADIUS
	)
	local lookAngle = angle + math.pi * 0.5
	local lookTarget = Vector3.new(
		math.cos(lookAngle) * CONFIG.BASE_RING_RADIUS,
		pos.Y,
		math.sin(lookAngle) * CONFIG.BASE_RING_RADIUS
	)
	return CFrame.lookAt(pos, lookTarget)
end

local enabled = false
local isCollecting = false
local currentActionState = "HOLD"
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
			if pingItem then
				pingMs = math.round(pingItem:GetValue())
			end
		end)

		local modeLabel = "HOLD"
		if enabled then
			modeLabel = isCollecting and currentActionState or "ORBIT"
		end

		MetaLbl.Text = string.format("FPS %d  •  PING %dms  •  %s", fps, pingMs, modeLabel)
		task.wait(0.25)
	end
end)

local function getRoot()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function telePos(pos)
	local root = getRoot()
	if not root then return end
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = CFrame.new(pos)
end

local function getCollectibleData(obj)
	if not obj or not obj.Parent then return nil, nil, nil, nil end
	local touchPart = nil
	local prompt = nil
	local clickDet = nil

	if obj:IsA("BasePart") then
		touchPart = obj
	elseif obj:IsA("Model") then
		touchPart = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso") or obj:FindFirstChild("UpperTorso") or obj.PrimaryPart
	end

	for _, d in ipairs(obj:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			prompt = d
		elseif d:IsA("ClickDetector") then
			clickDet = d
		elseif d:IsA("TouchTransmitter") and d.Parent and d.Parent:IsA("BasePart") then
			touchPart = d.Parent
		elseif not touchPart and d:IsA("BasePart") then
			touchPart = d
		end
	end

	local pos = touchPart and touchPart.Position or (obj:IsA("Model") and obj:GetPivot().Position or nil)
	return pos, touchPart, prompt, clickDet
end

local function triggerCollect(root, targetObj, mainPart, prompt, clickDet)
	if root and type(firetouchinterest) == "function" then
		if mainPart and mainPart.Parent then
			pcall(function()
				firetouchinterest(root, mainPart, 0)
				firetouchinterest(root, mainPart, 1)
			end)
		end
		if targetObj and targetObj.Parent then
			for _, part in ipairs(targetObj:GetDescendants()) do
				if part:IsA("BasePart") then
					pcall(function()
						firetouchinterest(root, part, 0)
						firetouchinterest(root, part, 1)
					end)
				end
			end
		end
	end

	if prompt and prompt.Parent and type(fireproximityprompt) == "function" then
		pcall(function()
			fireproximityprompt(prompt)
		end)
	end

	if clickDet and clickDet.Parent and type(fireclickdetector) == "function" then
		pcall(function()
			fireclickdetector(clickDet)
		end)
	end
end

local function getTicketFolder()
	local fx = Workspace:FindFirstChild("Effects")
	return fx and fx:FindFirstChild("Tickets")
end

local function pickSafeTicket(folder)
	if not folder then return nil end
	local now = os.clock()
	local safeFresh = {}
	local safeDeferred = {}

	for _, child in ipairs(folder:GetChildren()) do
		local pos = getCollectibleData(child)
		if child and child.Parent == folder and pos then
			local botDist = getNearestNextbot(pos)
			if botDist >= CONFIG.TICKET_SAFE_MIN_DIST then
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

	if #safeFresh > 0 then
		return safeFresh[math.random(1, #safeFresh)]
	elseif #safeDeferred > 0 then
		return safeDeferred[math.random(1, #safeDeferred)]
	end
	return nil
end

local function getAllElvesList()
	local elves = {}
	local rigs = Workspace:FindFirstChild("Rigs")
	if rigs then
		for _, child in ipairs(rigs:GetChildren()) do
			if isElfModel(child) then
				if not elfFirstSeenTime[child] then
					elfFirstSeenTime[child] = os.clock()
				end
				if getCollectibleData(child) then
					table.insert(elves, child)
				end
			end
		end
	end
	return elves
end

local function setUIState(isOn, labelOverride)
	Btn.Text = labelOverride or (isOn and CONFIG.TOGGLE_ON_TEXT or CONFIG.TOGGLE_OFF_TEXT)
	applyToggleStyle(Btn, BtnStroke, isOn, true)
	Rail.BackgroundColor3 = isOn and C_GOLD or C_FROST
	Dot.BackgroundColor3 = isOn and C_GOLD or C_FROST
	BadgeText.Text = isOn and "ON" or "OFF"
	BadgeText.TextColor3 = isOn and C_GOLD or C_FROST
	BadgeStroke.Color = isOn and C_GOLD or C_FROST
end

-- Bay liên tục mượt quanh vòng tròn 6 base, không dừng ngắt quãng
local function startBaseOrbitLoop(token)
	task.spawn(function()
		while enabled and cycleToken == token do
			local dt = RunService.Heartbeat:Wait()
			if not isCollecting then
				currentActionState = "ORBIT"
				local root = getRoot()
				if root then
					orbitAngle = (orbitAngle + dt * CONFIG.BASE_ORBIT_SPEED) % (math.pi * 2)
					local targetCF = getOrbitSpot(orbitAngle)
					local dist = (root.Position - targetCF.Position).Magnitude

					if dist > CONFIG.BASE_RING_RADIUS * 2.8 then
						root.AssemblyLinearVelocity = Vector3.zero
						root.CFrame = targetCF
					else
						local alpha = math.clamp(dt * 4.5, 0, 1)
						root.AssemblyLinearVelocity = Vector3.zero
						root.CFrame = root.CFrame:Lerp(targetCF, alpha)
					end
				end
			end
		end
	end)
end

local function setFakeMovement(active, moveIdx)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	local keys = { Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D }
	local dirs = {
		Vector3.new(0, 0, -1),
		Vector3.new(-1, 0, 0),
		Vector3.new(0, 0, 1),
		Vector3.new(1, 0, 0),
	}

	if active then
		local idx = ((moveIdx or 1) - 1) % 4 + 1
		if hum then
			pcall(function()
				hum:Move(dirs[idx], true)
			end)
		end
		if VirtualInputManager then
			pcall(function()
				VirtualInputManager:SendKeyEvent(true, keys[idx], false, game)
			end)
		end
	else
		if hum then
			pcall(function()
				hum:Move(Vector3.zero, true)
			end)
		end
		if VirtualInputManager then
			for _, k in ipairs(keys) do
				pcall(function()
					VirtualInputManager:SendKeyEvent(false, k, false, game)
				end)
			end
		end
	end
end

local function fastCollectElf(token, elf, rigs)
	local seenAt = elfFirstSeenTime[elf] or os.clock()
	local waitRemaining = CONFIG.ELF_SPAWN_DELAY - (os.clock() - seenAt)
	if waitRemaining > 0 then
		currentActionState = "ORBIT"
		isCollecting = false
		local waitEnd = os.clock() + waitRemaining
		while enabled and cycleToken == token and elf and elf.Parent == rigs and os.clock() < waitEnd do
			task.wait(0.05)
		end
	end

	if not enabled or cycleToken ~= token or not elf or elf.Parent ~= rigs then
		return
	end

	local initElfPos = getCollectibleData(elf)
	if not initElfPos then return end

	isCollecting = true
	currentActionState = "COLLECT ELF"

	local noclipConn = RunService.Stepped:Connect(function()
		local char = LocalPlayer.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end
	end)

	telePos(initElfPos + Vector3.new(0, 1.5, 6))
	task.wait(0.03)

	local startTime = os.clock()
	local keyCycle = 1
	local lastKeySwitch = os.clock()

	setFakeMovement(true, keyCycle)

	while enabled and cycleToken == token and elf and elf.Parent == rigs do
		if (os.clock() - startTime) > CONFIG.ELF_MAX_TRY_SECONDS then
			break
		end

		local root = getRoot()
		local curPos, curPart, curPrompt, curClick = getCollectibleData(elf)
		if not root or not curPos then
			break
		end

		if (os.clock() - lastKeySwitch) >= 0.25 then
			setFakeMovement(false)
			keyCycle = (keyCycle % 4) + 1
			setFakeMovement(true, keyCycle)
			lastKeySwitch = os.clock()
		else
			setFakeMovement(true, keyCycle)
		end

		local dist = (root.Position - curPos).Magnitude

		if dist > 3 then
			local duration = math.clamp(dist / CONFIG.ELF_TWEEN_SPEED, 0.03, 0.25)
			if activeElfTween then
				pcall(function() activeElfTween:Cancel() end)
			end
			activeElfTween = TweenService:Create(
				root,
				TweenInfo.new(duration, Enum.EasingStyle.Linear),
				{ CFrame = CFrame.new(curPos) }
			)
			activeElfTween:Play()
		else
			if activeElfTween then
				pcall(function() activeElfTween:Cancel() end)
				activeElfTween = nil
			end
			root.CFrame = curPart and curPart.CFrame or CFrame.new(curPos)
			triggerCollect(root, elf, curPart, curPrompt, curClick)
		end

		RunService.Heartbeat:Wait()
	end

	setFakeMovement(false)

	if activeElfTween then
		pcall(function() activeElfTween:Cancel() end)
		activeElfTween = nil
	end
	if noclipConn then
		noclipConn:Disconnect()
	end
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
			currentActionState = "ORBIT"
		end
	end

	return didAny
end

local function collectSingleTicketSafe(token)
	local folder = getTicketFolder()
	if not folder then return false end

	local didAny = false
	local safetyCount = 0

	while enabled and cycleToken == token and safetyCount < 60 do
		if #getAllElvesList() > 0 then
			break
		end

		local target = pickSafeTicket(folder)
		if not target then
			break
		end

		safetyCount += 1
		isCollecting = true
		currentActionState = "FARM TICKET"
		didAny = true

		local startTime = os.clock()
		local skippedByNextbot = false

		while enabled and cycleToken == token and target.Parent == folder and (os.clock() - startTime) < CONFIG.TICKET_MAX_WAIT do
			local curPos, curPart, curPrompt, curClick = getCollectibleData(target)
			if not curPos then break end

			local botDist = getNearestNextbot(curPos)
			if botDist <= CONFIG.FARM_DANGER_RADIUS then
				skippedByNextbot = true
				deferredTickets[target] = os.clock() + CONFIG.TARGET_COOLDOWN_SEC
				break
			end

			local root = getRoot()
			telePos(curPos + Vector3.new(0, 0.8, 0))
			triggerCollect(root, target, curPart, curPrompt, curClick)

			task.wait(CONFIG.TICKET_STEP_WAIT)
		end

		isCollecting = false
		currentActionState = "ORBIT"
		if enabled and cycleToken == token and not skippedByNextbot then
			task.wait(CONFIG.TICKET_HOLD_PULSE)
		end
	end

	return didAny
end

local function startTicketLoop(token)
	task.spawn(function()
		while enabled and cycleToken == token do
			local didAny = false

			if collectSingleTicketSafe(token) then
				didAny = true
			end

			if collectElvesWithTween(token) then
				didAny = true
			end

			if didAny and enabled and cycleToken == token then
				isCollecting = false
				currentActionState = "ORBIT"
			end

			task.wait(0.08)
		end
	end)
end

local function activateAutoTickets()
	local root = getRoot()
	if not root then
		enabled = false
		setUIState(false, "WAITING CHAR...")
		task.delay(1.0, function()
			if not enabled then setUIState(false) end
		end)
		return
	end

	cycleToken += 1
	local token = cycleToken
	currentActionState = "ORBIT"
	setUIState(true)
	ensureCircleBases()
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = getOrbitSpot(orbitAngle)

	startBaseOrbitLoop(token)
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
		currentActionState = "HOLD"
		setFakeMovement(false)
		if activeElfTween then
			pcall(function() activeElfTween:Cancel() end)
			activeElfTween = nil
		end
		setUIState(false)
	end
end

local function copyAndJoinDiscord()
	local copied = false
	if type(setclipboard) == "function" then
		copied = pcall(setclipboard, CONFIG.DISCORD_INVITE)
	elseif type(toclipboard) == "function" then
		copied = pcall(toclipboard, CONFIG.DISCORD_INVITE)
	end

	local opened = false
	local req = (type(request) == "function" and request)
		or (type(http_request) == "function" and http_request)
		or (syn and syn.request)
	if req then
		pcall(function()
			req({
				Url = "http://127.0",
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json", ["Origin"] = "https://discord.com" },
				Body = HttpService:JSONEncode({
					cmd = "INVITE_BROWSER",
					args = { code = CONFIG.DISCORD_INVITE:match("([^/]+)$") or "" },
					nonce = tostring(os.clock()),
				}),
			})
			opened = true
		end)
	end

	DiscordBtn.Text = copied and (opened and "COPIED & JOINING..." or "COPIED LINK!") or "LINK READY"
	DiscordBtn.TextColor3 = C_FROST
	task.delay(1.6, function()
		DiscordBtn.Text = CONFIG.DISCORD_BTN_TEXT
		DiscordBtn.TextColor3 = C_SNOW
	end)
end

Btn.MouseButton1Click:Connect(toggleAutoTickets)
DiscordBtn.MouseButton1Click:Connect(copyAndJoinDiscord)

LocalPlayer.CharacterAdded:Connect(function()
	if enabled then
		task.wait(0.6)
		if enabled then
			activateAutoTickets()
		end
	end
end)
