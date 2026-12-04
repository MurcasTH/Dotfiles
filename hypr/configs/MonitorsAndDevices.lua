-----------------
--- Variables ---
-----------------

local preferredScale = 1.0
local debugModeInactive = true

local tabletName = "wacom-intuos-m-pen"

local savedTabletRegion = nil
local tabletRegionActive = false

-- First match found becomes the "MAIN" monitor
local tabletMonitorPriority = {
	"DP-1",
	"eDP-1",
}
-----------------
--- Functions ---
-----------------

local function getLogicalMonitorSize(monitor)
	local width = monitor.width
	local height = monitor.height

	if monitor.transform % 2 == 1 then
		width, height = height, width
	end

	return width / monitor.scale, height / monitor.scale
end

local function configureMonitors()
	local nextMonitorOffsetWidth = 0

	for _, monitor in ipairs(hl.get_monitors()) do
		-- Format String for monitor position e.g. "2560x0"
		local positionString = string.format("%dx0", math.floor(nextMonitorOffsetWidth + 0.5))
		if not debugModeInactive then
			-- Debug prints (doesn't show unless debugModeInactive is fasle)
			print("========== APPLYING MONITOR ==========")
			print("Monitor:", monitor.name)
			print("Current scale:", monitor.scale)
			print("Requested scale:", preferredScale)
			print("Current Position:", string.format("%dx%d", monitor.position.x, monitor.position.y))
			print("Requested Position", positionString)
		end

		hl.monitor({
			output = monitor.name,
			mode = "preferred",
			position = positionString,
			scale = preferredScale,
		})

		local width = monitor.width
		if monitor.transform % 2 == 1 then
			width = monitor.height
		end

		nextMonitorOffsetWidth = nextMonitorOffsetWidth + width / preferredScale
	end
end

local function getTabletMonitor()
	local monitors = hl.get_monitors()

	for _, preferredName in ipairs(tabletMonitorPriority) do
		for _, monitor in ipairs(monitors) do
			if monitor.name == preferredName then
				return monitor
			end
		end
	end
	-- Fallback for an unfamiliar display setup
	return monitors[1]
end

local function applyTabletRegion()
	if not savedTabletRegion then
		return
	end

	hl.device({
		name = tabletName,
		output = savedTabletRegion.output,
		relative_input = false,
		transform = 0,
		left_handed = false,
		active_area_position = { 0, 0 },
		active_area_size = { 0, 0 },
		absolute_region_position = false,
		region_position = {
			savedTabletRegion.x,
			savedTabletRegion.y,
		},
		region_size = {
			savedTabletRegion.width,
			savedTabletRegion.height,
		},
	})

	tabletRegionActive = true
end

local function configureDevices()
	local monitor = getTabletMonitor()

	if not monitor then
		return
	end

	hl.device({
		name = tabletName,
		output = monitor.name,
		relative_input = false,
		transform = 0,
		left_handed = false,
		active_area_position = { 0, 0 },
		active_area_size = { 0, 0 },
		absolute_region_position = false,
		region_position = { 0, 0 },
		region_size = { 0, 0 },
	})

	tabletRegionActive = false
end

-- Called by the selected script through 'hyprctl eval'.
function wacomSetRegion(x, y, width, height)
	for _, monitor in ipairs(hl.get_monitors()) do
		local monitorWidth, monitorHeight = getLogicalMonitorSize(monitor)

		local localX = x - monitor.position.x
		local localY = y - monitor.position.y

		if
			width > 0
			and height > 0
			and localX >= 0
			and localY >= 0
			and localX + width <= monitorWidth
			and localY + height <= monitorHeight
		then
			savedTabletRegion = {
				output = monitor.name,
				x = localX,
				y = localY,
				width = width,
				height = height,
			}

			applyTabletRegion()
		end
	end
	error("Select a tablet region entirely within one monitor.")
end

local function selectTabletRegion()
	hl.exec_cmd('bash "$HOME/.config/hypr/tablet-select-area.sh"')
end

local function toggleTabletRegion()
	if tabletRegionActive then
		configureDevices()
	elseif savedTabletRegion then
		-- Check that the saved region still fits a connected monitor.
		for _, monitor in ipairs(hl.get_monitors()) do
			if monitor.name == savedTabletRegion.output then
				local width, height = getLogicalMonitorSize(monitor)

				if
					savedTabletRegion.x + savedTabletRegion.width <= width
					and savedTabletRegion.y + savedTabletRegion.height <= height
				then
					applyTabletRegion()
					return
				end
			end
		end

		-- The previous display is disconnected or its dimensions changed.
		selectTabletRegion()
	else
		-- First use: select a region before toggling to it.
		selectTabletRegion()
	end
end

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

-- debug mode
hl.config({
	debug = {
		disable_logs = debugModeInactive,
	},
})

hl.on("config.reloaded", function()
	configureMonitors()
	configureDevices()
end)

hl.on("hyprland.start", function()
	configureMonitors()
	configureDevices()
end)

hl.on("monitor.added", function()
	configureMonitors()
	configureDevices()
end)

hl.on("monitor.removed", function()
	configureMonitors()
	configureDevices()
end)

----------------------
---- TABELT MODES ----
----------------------

hl.bind("SUPER + CTRL + T", selectTabletRegion)
hl.bind("SUPER + SHIFT + T", toggleTabletRegion)
