getgenv().Z01_Config = {
	-- Thông tin Hub
	SCRIPT_NAME = "Z-01 HUB",
	SCRIPT_TAG = "PREMIUM",
	VERSION = "1.0.0",
	DISCORD_BTN_TEXT = "DISCORD",
	DISCORD_INVITE = "https://discord.gg",

	-- Text nút
	TOGGLE_OFF_TEXT = "AUTO TICKETS : OFF",
	TOGGLE_ON_TEXT = "AUTO TICKETS : ON",
	ANTILAG_OFF_TEXT = "ANTI LAG : OFF",
	ANTILAG_ON_TEXT = "ANTI LAG : ON",
	VISION_OFF_TEXT = "CLEAR VISION : OFF",
	VISION_ON_TEXT = "CLEAR VISION : ON",
	ESP_OFF_TEXT = "ESP PLAYER / NEXTBOT : OFF",
	ESP_ON_TEXT = "ESP PLAYER / NEXTBOT : ON",

	-- Bật/tắt mặc định các nút
	DEFAULT_AUTO_TICKETS = false,
	DEFAULT_ANTI_LAG = false,
	DEFAULT_CLEAR_VISION = false,
	DEFAULT_ESP = false,

	-- Tên object / folder
	UI_NAME = "AutoTicketsUI",
	BASE_FOLDER_NAME = "Z01_SafeZone",
	ESP_TAG_NAME = "Z01_ESP_Tag",
	ESP_HL_NAME = "Z01_ESP_Highlight",

	-- Bay vòng tròn / SafeZone
	BASE_Y = 950,
	BASE_COUNT = 6,
	BASE_RING_RADIUS = 140,
	BASE_SIZE = Vector3.new(24, 2.5, 24),
	BASE_TWEEN_SPEED = 120,
	CHAR_OFFSET_Y = 4.2,

	-- Farm Ticket & Elf
	TICKET_SAFE_MIN_DIST = 45,
	FARM_DANGER_RADIUS = 38,
	TARGET_COOLDOWN_SEC = 8.0,

	TICKET_MAX_WAIT = 0.32,
	TICKET_STEP_WAIT = 0.025,
	TICKET_HOLD_PULSE = 0.06,

	ELF_SPAWN_DELAY = 0.45,
	ELF_TWEEN_SPEED = 720,
	ELF_MAX_TRY_SECONDS = 4.5,

	-- Nhịp chạy / Anti-AFK
	IDLE_CHECK_WAIT = 0.05,
	STATS_UPDATE_INTERVAL = 0.5,
	ANTI_AFK_INTERVAL = 1200,

		-- Auto Respawn ngầm
	DEFAULT_AUTO_RESPAWN = true,
	RESPAWN_CHECK_INTERVAL = 0.25,
	RESPAWN_COOLDOWN = 0.6,
}

-- Dán link RAW của phần 2 (Core) vào đây để chạy 2 file riêng:
local CORE_URL = ""
if CORE_URL ~= "" then
	loadstring(game:HttpGet(CORE_URL))()
end
