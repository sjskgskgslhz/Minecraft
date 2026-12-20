--[[
    Example.lua
    Full showcase of the MinecraftUI library (every element type).

    How to run (executor, client-side LocalScript):
      1. Put MinecraftUI.lua next to this file in your executor workspace
         (for example: workspace/MinecraftUI.lua and workspace/Example.lua).
      2. Execute:  loadstring(readfile("Example.lua"))()

    If MinecraftUI.lua is not in the workspace, the loader below downloads it
    from the public GitHub raw URL. You can also run this whole demo directly
    from GitHub:
      loadstring(game:HttpGet("https://raw.githubusercontent.com/sjskgskgslhz/Minecraft/refs/heads/main/Example.lua"))()
]]

--==============================================================================
-- 1. Load the library
--==============================================================================

local LIB_URL = "https://raw.githubusercontent.com/sjskgskgslhz/Minecraft/refs/heads/main/MinecraftUI.lua"
local LIB_PATHS = {
	"MinecraftUI.lua",
	"roblox-ui/MinecraftUI.lua",
	"Minecraft/MinecraftUI.lua",
}

local function compile(source, chunkName)
	if type(loadstring) ~= "function" then
		return nil, "loadstring is not available in this environment"
	end
	local fn, err = loadstring(source, chunkName or "MinecraftUI")
	if not fn then
		return nil, err
	end
	local ok, res = pcall(fn)
	if not ok then
		return nil, res
	end
	if type(res) ~= "table" then
		return nil, "MinecraftUI.lua did not return a library table"
	end
	return res
end

local Library, lastErr

if type(readfile) == "function" then
	for _, path in ipairs(LIB_PATHS) do
		local ok, src = pcall(readfile, path)
		if ok and type(src) == "string" and #src > 0 then
			local res, err = compile(src, path)
			if res then
				Library = res
				break
			end
			lastErr = err
		end
	end
end

if not Library then
	local ok, src = pcall(function()
		return game:HttpGet(LIB_URL)
	end)
	if ok and type(src) == "string" and #src > 0 then
		local res, err = compile(src, "MinecraftUI.lua (HttpGet)")
		if res then
			Library = res
		else
			lastErr = err
		end
	elseif ok then
		lastErr = lastErr or "HttpGet returned no data"
	else
		lastErr = lastErr or src
	end
end

if not Library then
	error("[Example] Could not load MinecraftUI.lua. Download MinecraftUI.lua into your executor workspace. Details: " .. tostring(lastErr))
end

--==============================================================================
-- 2. Shared helpers for the demo
--==============================================================================

local ui = {}
local Window

local function fmtColor(c)
	return string.format(
		"#%02X%02X%02X",
		math.floor(c.R * 255 + 0.5),
		math.floor(c.G * 255 + 0.5),
		math.floor(c.B * 255 + 0.5)
	)
end

local function joinList(list)
	if type(list) ~= "table" or #list == 0 then
		return "None"
	end
	return table.concat(list, ", ")
end

local function keyName(key)
	return key and key.Name or "None"
end

local function toast(title, content, kind, icon, duration)
	Window:Notify({
		Title = title,
		Content = content,
		Type = kind or "info",
		Icon = icon,
		Duration = duration or 4,
	})
end

--==============================================================================
-- 3. Create the window
--==============================================================================

Window = Library:CreateWindow({
	Title = "MINECRAFT HUB",
	Subtitle = "v1.0 - Executor Edition",
	Icon = "iso_grass_block",
	Width = 760,
	Height = 480,
	ToggleKey = Enum.KeyCode.RightShift,
})

--==============================================================================
-- 4. TAB: Main - paragraphs, buttons, notifications, toggles, sliders
--==============================================================================

local MainTab = Window:CreateTab({
	Name = "Main",
	Icon = "iso_grass_block",
	Title = "MAIN",
	Description = "Dashboard and quick actions",
	Tooltip = "Main dashboard",
})

MainTab:CreateSection("OVERVIEW")

MainTab:CreateParagraph({
	Title = "Welcome to Minecraft Hub",
	Content = "This demo shows every component of MinecraftUI: buttons, toggles, sliders, dropdowns, keybinds, textboxes, color pickers, labels, paragraphs, dividers, sections, notifications, tooltips, window controls and floating buttons. Hover over items with dotted descriptions to see tooltips. Switch tabs from the sidebar on the left; when there are more tabs than fit, the sidebar scrolls.",
})

MainTab:CreateSection("QUICK ACTIONS")

MainTab:CreateButton({
	Name = "PLAY",
	Desc = "Primary action",
	Style = "primary",
	Icon = "emerald",
	Tooltip = "Launches the game with the selected profile.",
	Callback = function()
		ui.mainStatus:SetContent("PLAY was pressed. Launching the game...")
		toast("Launching", "Joining the selected server...", "success", "emerald")
	end,
})

MainTab:CreateButton({
	Name = "Quick Save",
	Desc = "Stores your current config",
	Icon = "book_normal",
	Tooltip = "Writes every option to config.json immediately.",
	Callback = function()
		ui.mainStatus:SetContent("Configuration saved to config.json.")
		toast("Saved", "Your settings were written to config.json", "info", "book_normal")
	end,
})

ui.demoBtn = MainTab:CreateButton({
	Name = "Demo Button",
	Desc = "Enabled or disabled from below",
	Icon = "clock",
	Tooltip = "Changes its text and enabled state at runtime.",
	Callback = function()
		ui.mainStatus:SetContent("Demo Button was clicked.")
		toast("Demo Button", "The enabled button fired its callback.", "info", "clock")
	end,
})

ui.lockBtn = MainTab:CreateButton({
	Name = "Disable Demo Button",
	Desc = "Toggles SetEnabled",
	Icon = "shears",
	Callback = function()
		if ui.demoBtn:GetText() == "Demo Button" then
			ui.demoBtn:SetEnabled(false)
			ui.demoBtn:SetText("Demo Button (Locked)")
			ui.lockBtn:SetText("Enable Demo Button")
			ui.mainStatus:SetContent("Demo Button is now disabled. Press the button above to enable it again.")
		else
			ui.demoBtn:SetEnabled(true)
			ui.demoBtn:SetText("Demo Button")
			ui.lockBtn:SetText("Disable Demo Button")
			ui.mainStatus:SetContent("Demo Button is enabled again.")
		end
	end,
})

MainTab:CreateButton({
	Name = "Disabled Button",
	Desc = "Disabled via options",
	Icon = "compass",
	Disabled = true,
	Callback = function()
		toast("Error", "A disabled button should never fire.", "error")
	end,
})

MainTab:CreateSection("NOTIFICATIONS")

MainTab:CreateButton({
	Name = "Success Toast",
	Desc = "Green accent",
	Icon = "emerald",
	Callback = function()
		toast("Success", "The operation completed without errors.", "success", "emerald")
	end,
})

MainTab:CreateButton({
	Name = "Info Toast",
	Desc = "Blue accent",
	Icon = "book_normal",
	Callback = function()
		toast("Information", "Here is something useful you should know.", "info", "book_normal")
	end,
})

MainTab:CreateButton({
	Name = "Warning Toast",
	Desc = "Amber accent",
	Icon = "compass",
	Callback = function()
		toast("Warning", "This action may produce unexpected results.", "warning")
	end,
})

MainTab:CreateButton({
	Name = "Error Toast",
	Desc = "Red accent",
	Icon = "fireball",
	Callback = function()
		toast("Error", "Something went wrong. Check the console for details.", "error")
	end,
})

MainTab:CreateButton({
	Name = "Sticky Toast",
	Desc = "Stays until closed",
	Icon = "book_normal",
	Callback = function()
		toast("Sticky Notification", "This toast stays on screen until you close it manually.", "info", "paper", 0)
	end,
})

MainTab:CreateSection("GENERAL")

MainTab:CreateToggle({
	Name = "Auto Join Server",
	Default = true,
	Callback = function(enabled)
		ui.mainStatus:SetContent("Auto Join Server: " .. (enabled and "enabled" or "disabled"))
	end,
})

MainTab:CreateToggle({
	Name = "Discord Rich Presence",
	Default = false,
	Callback = function(enabled)
		ui.mainStatus:SetContent("Discord Rich Presence: " .. (enabled and "enabled" or "disabled"))
	end,
})

MainTab:CreateSlider({
	Name = "Walk Speed",
	Min = 8,
	Max = 40,
	Default = 16,
	Step = 1,
	Decimals = 0,
	Suffix = " studs/s",
	Callback = function(value)
		ui.mainStatus:SetContent(string.format("Walk Speed set to %d studs/s.", value))
	end,
})

MainTab:CreateSlider({
	Name = "Camera Sensitivity",
	Min = 0.1,
	Max = 2,
	Default = 1,
	Step = 0.05,
	Decimals = 2,
	Suffix = "x",
	Callback = function(value)
		ui.mainStatus:SetContent(string.format("Camera Sensitivity set to %.2fx.", value))
	end,
})

MainTab:CreateSection("STATUS")

ui.mainStatus = MainTab:CreateParagraph({
	Title = "Last action",
	Content = "Nothing happened yet. Press a button, flip a toggle or drag a slider.",
})

--==============================================================================
-- 5. TAB: Combat - toggles, slider, dropdowns, keybind, color picker
--==============================================================================

local CombatTab = Window:CreateTab({
	Name = "Combat",
	Icon = "iso_diamond_block",
	Title = "COMBAT",
	Description = "Aim assist, auto clicker and targeting",
	Tooltip = "Combat modules",
})

CombatTab:CreateSection("COMBAT MODULES")

CombatTab:CreateToggle({
	Name = "Kill Aura",
	Default = false,
	Callback = function(enabled)
		ui.combatPartnerLabel:SetText("Kill Aura: " .. (enabled and "ON" or "OFF"))
		ui.combatStatus:SetContent("Kill Aura " .. (enabled and "enabled." or "disabled."))
	end,
})

CombatTab:CreateToggle({
	Name = "Auto Clicker",
	Default = true,
	Callback = function(enabled)
		ui.combatStatus:SetContent("Auto Clicker " .. (enabled and "enabled." or "disabled."))
	end,
})

CombatTab:CreateSlider({
	Name = "Click Delay",
	Min = 0,
	Max = 500,
	Default = 120,
	Step = 10,
	Decimals = 0,
	Suffix = " ms",
	Callback = function(value)
		ui.combatStatus:SetContent(string.format("Click Delay set to %d ms.", value))
	end,
})

CombatTab:CreateDropdown({
	Name = "Target Priority",
	Options = { "Nearest", "Lowest Health", "Random", "Crosshair" },
	Default = "Nearest",
	Callback = function(value)
		ui.combatStatus:SetContent("Target Priority: " .. tostring(value))
	end,
})

CombatTab:CreateDropdown({
	Name = "Weapons Used",
	Multi = true,
	Options = { "Sword", "Axe", "Fists", "Bow", "Potion" },
	Default = { "Sword", "Axe" },
	Callback = function(values)
		ui.combatStatus:SetContent("Weapons Used: " .. joinList(values))
		toast("Weapons Updated", "Selected: " .. joinList(values), "info", "diamond_sword")
	end,
})

CombatTab:CreateKeybind({
	Name = "Aim Assist Key",
	Default = Enum.KeyCode.Q,
	Callback = function(key)
		ui.combatPartnerLabel:SetText("Aim Assist Key: " .. keyName(key))
		ui.combatStatus:SetContent("Aim Assist Key bound to " .. keyName(key) .. ".")
	end,
})

CombatTab:CreateSection("APPEARANCE")

CombatTab:CreateColorPicker({
	Name = "Tracer Color",
	Default = Color3.fromRGB(146, 214, 110),
	Callback = function(color)
		ui.combatStatus:SetContent("Tracer Color set to " .. fmtColor(color) .. ".")
	end,
})

CombatTab:CreateColorPicker({
	Name = "Team Color",
	Default = Color3.fromRGB(79, 168, 216),
	Callback = function(color)
		ui.combatStatus:SetContent("Team Color set to " .. fmtColor(color) .. ".")
	end,
})

CombatTab:CreateDivider()

CombatTab:CreateParagraph({
	Content = "Tip: click a dropdown or color picker header to expand or collapse it. Single dropdowns close automatically after you pick an option, while multi-select dropdowns stay open so you can check several values.",
})

CombatTab:CreateSection("STATUS")

ui.combatPartnerLabel = CombatTab:CreateLabel({
	Text = "Aim Assist Key: Q",
	Icon = "diamond_sword",
})

ui.combatStatus = CombatTab:CreateParagraph({
	Title = "Combat status",
	Content = "No combat action yet.",
})

--==============================================================================
-- 6. TAB: Visuals - labels, dividers, toggles, sliders, dropdowns, pickers
--==============================================================================

local VisualsTab = Window:CreateTab({
	Name = "Visuals",
	Icon = "iso_bookshelf",
	Title = "VISUALS",
	Description = "World, ESP and HUD customization",
	Tooltip = "Visual customization",
})

VisualsTab:CreateSection("WORLD")

VisualsTab:CreateToggle({
	Name = "Fullbright",
	Default = true,
	Callback = function(enabled)
		ui.visualsStatus:SetContent("Fullbright " .. (enabled and "enabled." or "disabled."))
	end,
})

VisualsTab:CreateToggle({
	Name = "No Fog",
	Default = false,
	Callback = function(enabled)
		ui.visualsStatus:SetContent("No Fog " .. (enabled and "enabled." or "disabled."))
	end,
})

VisualsTab:CreateToggle({
	Name = "X-Ray",
	Default = false,
	Callback = function(enabled)
		ui.visualsStatus:SetContent("X-Ray " .. (enabled and "enabled." or "disabled."))
	end,
})

VisualsTab:CreateSlider({
	Name = "Field of View",
	Min = 70,
	Max = 120,
	Default = 90,
	Step = 1,
	Decimals = 0,
	Suffix = " deg",
	Callback = function(value)
		ui.visualsStatus:SetContent(string.format("Field of View set to %d degrees.", value))
	end,
})

VisualsTab:CreateSlider({
	Name = "Render Distance",
	Min = 2,
	Max = 16,
	Default = 8,
	Step = 1,
	Decimals = 0,
	Suffix = " chunks",
	Callback = function(value)
		ui.visualsStatus:SetContent(string.format("Render Distance set to %d chunks.", value))
	end,
})

VisualsTab:CreateSection("ESP & TRACERS")

VisualsTab:CreateDropdown({
	Name = "ESP Style",
	Options = { "Box", "Corner", "Glow" },
	Default = "Box",
	Callback = function(value)
		ui.visualsStatus:SetContent("ESP Style: " .. tostring(value))
	end,
})

VisualsTab:CreateDropdown({
	Name = "Show For",
	Multi = true,
	Options = { "Players", "Mobs", "Items", "Chests", "Tracers" },
	Default = { "Players", "Items" },
	Callback = function(values)
		ui.visualsStatus:SetContent("ESP Show For: " .. joinList(values))
	end,
})

VisualsTab:CreateToggle({
	Name = "Show Health Bar",
	Default = true,
	Callback = function(enabled)
		ui.visualsStatus:SetContent("Health Bar " .. (enabled and "enabled." or "disabled."))
	end,
})

VisualsTab:CreateToggle({
	Name = "Show Distance",
	Default = true,
	Callback = function(enabled)
		ui.visualsStatus:SetContent("Distance label " .. (enabled and "enabled." or "disabled."))
	end,
})

VisualsTab:CreateSlider({
	Name = "Tracer Width",
	Min = 1,
	Max = 6,
	Default = 2,
	Step = 0.5,
	Decimals = 1,
	Suffix = " px",
	Callback = function(value)
		ui.visualsStatus:SetContent(string.format("Tracer Width set to %.1f px.", value))
	end,
})

VisualsTab:CreateColorPicker({
	Name = "Tracer Color",
	Default = Color3.fromRGB(146, 214, 110),
	Callback = function(color)
		ui.visualsStatus:SetContent("Tracer Color set to " .. fmtColor(color) .. ".")
	end,
})

VisualsTab:CreateColorPicker({
	Name = "Box Color",
	Default = Color3.fromRGB(79, 168, 216),
	Callback = function(color)
		ui.visualsStatus:SetContent("Box Color set to " .. fmtColor(color) .. ".")
	end,
})

VisualsTab:CreateSection("HUD")

VisualsTab:CreateLabel({
	Text = "HUD Overlay: Active",
	Icon = "map_filled",
})

VisualsTab:CreateLabel({
	Text = "FPS: 240   |   Ping: 32 ms   |   Server: eu-central-1",
})

VisualsTab:CreateDivider()

VisualsTab:CreateSection("STATUS")

ui.visualsStatus = VisualsTab:CreateParagraph({
	Title = "Visuals status",
	Content = "Defaults loaded.",
})

--==============================================================================
-- 7. TAB: Settings - textboxes, keybinds, sliders, dropdowns, buttons
--==============================================================================

local SettingsTab = Window:CreateTab({
	Name = "Settings",
	Icon = "iso_crafting_table",
	Title = "SETTINGS",
	Description = "Profile, preferences and window controls",
	Tooltip = "Profile and settings",
})

SettingsTab:CreateSection("PROFILE")

ui.nameBox = SettingsTab:CreateTextbox({
	Name = "Player Name",
	Default = "Steve",
	Placeholder = "Enter username",
	Callback = function(text)
		ui.settingsStatus:SetContent("Player Name changed to \"" .. text .. "\".")
	end,
})

ui.webhookBox = SettingsTab:CreateTextbox({
	Name = "Webhook URL",
	Placeholder = "https://discord.com/api/webhooks/...",
	Callback = function(text)
		ui.settingsStatus:SetContent(#text > 0 and "Webhook URL updated." or "Webhook URL cleared.")
	end,
})

ui.packetBox = SettingsTab:CreateTextbox({
	Name = "Max Packets",
	Default = "512",
	Numeric = true,
	Placeholder = "Only digits allowed",
	Callback = function(text)
		ui.settingsStatus:SetContent("Max Packets set to " .. (text ~= "" and text or "0") .. ".")
	end,
})

SettingsTab:CreateSection("PREFERENCES")

ui.zoomKeybind = SettingsTab:CreateKeybind({
	Name = "Zoom Key",
	Default = Enum.KeyCode.LeftControl,
	Callback = function(key)
		ui.settingsStatus:SetContent("Zoom Key bound to " .. keyName(key) .. ".")
	end,
})

ui.panicKeybind = SettingsTab:CreateKeybind({
	Name = "Panic Key",
	Default = Enum.KeyCode.Q,
	Callback = function(key)
		ui.settingsStatus:SetContent("Panic Key bound to " .. keyName(key) .. ".")
	end,
})

ui.durationSlider = SettingsTab:CreateSlider({
	Name = "Notification Duration",
	Min = 1,
	Max = 10,
	Default = 4,
	Step = 0.5,
	Decimals = 1,
	Suffix = " s",
	Callback = function(value)
		ui.settingsStatus:SetContent(string.format("Notification Duration set to %.1f s.", value))
	end,
})

ui.themeDropdown = SettingsTab:CreateDropdown({
	Name = "Theme Preset",
	Options = { "Minecraft Dark", "Nether Red", "End Purple" },
	Default = "Minecraft Dark",
	Callback = function(value)
		ui.settingsStatus:SetContent("Theme Preset: " .. tostring(value) .. " (demo callback).")
	end,
})

ui.servicesDropdown = SettingsTab:CreateDropdown({
	Name = "Startup Services",
	Multi = true,
	Options = { "Auto Save", "Cloud Sync", "Crash Reports", "Telemetry" },
	Default = { "Auto Save", "Crash Reports" },
	Callback = function(values)
		ui.settingsStatus:SetContent("Startup Services: " .. joinList(values))
	end,
})

ui.confirmToggle = SettingsTab:CreateToggle({
	Name = "Confirm Before Close",
	Default = false,
	Callback = function(enabled)
		ui.settingsStatus:SetContent("Confirm Before Close " .. (enabled and "enabled." or "disabled."))
	end,
})

ui.animToggle = SettingsTab:CreateToggle({
	Name = "Smooth Animations",
	Default = true,
	Callback = function(enabled)
		ui.settingsStatus:SetContent("Smooth Animations " .. (enabled and "enabled." or "disabled."))
	end,
})

ui.accentPicker = SettingsTab:CreateColorPicker({
	Name = "Profile Accent",
	Default = Color3.fromRGB(60, 133, 39),
	Callback = function(color)
		ui.settingsStatus:SetContent("Profile Accent set to " .. fmtColor(color) .. ".")
	end,
})

SettingsTab:CreateSection("WINDOW CONTROLS")

SettingsTab:CreateButton({
	Name = "APPLY SETTINGS",
	Desc = "Saves and shows a toast",
	Style = "primary",
	Icon = "emerald",
	Tooltip = "Applies your settings and shows a summary toast.",
	Callback = function()
		ui.settingsStatus:SetContent("Settings applied.")
		toast(
			"Settings Applied",
			"name=" .. ui.nameBox:Get() .. ", duration=" .. string.format("%.1f", ui.durationSlider:Get()) .. "s, theme=" .. tostring(ui.themeDropdown:Get()),
			"success",
			"emerald"
		)
	end,
})

SettingsTab:CreateButton({
	Name = "Reset Demo Values",
	Desc = "Uses Set() on several elements",
	Icon = "clock",
	Callback = function()
		ui.nameBox:Set("Steve")
		ui.webhookBox:Set("")
		ui.packetBox:Set("512")
		ui.durationSlider:Set(4)
		ui.themeDropdown:Set("Minecraft Dark")
		ui.servicesDropdown:Set({ "Auto Save", "Crash Reports" })
		ui.confirmToggle:Set(false)
		ui.zoomKeybind:Set(Enum.KeyCode.LeftControl)
		ui.accentPicker:Set(Color3.fromRGB(60, 133, 39))
		ui.settingsStatus:SetContent("Demo values were reset with Set() (callbacks stay silent).")
		toast("Reset Complete", "All demo values returned to their defaults.", "info", "clock")
	end,
})

SettingsTab:CreateButton({
	Name = "Log Current Values",
	Desc = "Uses Get() and prints to F9 console",
	Icon = "paper",
	Callback = function()
		local services = ui.servicesDropdown:Get()
		local summary = string.format(
			"name=%s | packets=%s | duration=%.1f | theme=%s | services=%s | confirm=%s | zoom=%s | panic=%s | accent=%s",
			ui.nameBox:Get(),
			ui.packetBox:Get(),
			ui.durationSlider:Get(),
			tostring(ui.themeDropdown:Get()),
			joinList(services),
			tostring(ui.confirmToggle:Get()),
			keyName(ui.zoomKeybind:Get()),
			keyName(ui.panicKeybind:Get()),
			fmtColor(ui.accentPicker:Get())
		)
		print("[Example] " .. summary)
		ui.settingsStatus:SetContent("Current values printed to the developer console (F9).")
		toast("Logged", "Current values printed to the console (F9).", "info", "paper")
	end,
})

SettingsTab:CreateButton({
	Name = "Minimize Window",
	Desc = "Collapses to the title bar",
	Icon = "map_filled",
	Tooltip = "You can also use the minus button in the title bar.",
	Callback = function()
		Window:Minimize()
	end,
})

SettingsTab:CreateButton({
	Name = "Hide Window",
	Desc = "Reopen with Right Shift",
	Icon = "ender_pearl",
	Callback = function()
		Window:SetVisible(false)
	end,
})

SettingsTab:CreateButton({
	Name = "Destroy Window",
	Desc = "Closes and frees the UI",
	Icon = "fireball",
	Callback = function()
		Window:Destroy()
	end,
})

SettingsTab:CreateSection("TOOLTIPS")

SettingsTab:CreateButton({
	Name = "Hover For Tooltip",
	Desc = "Hover and move the mouse",
	Icon = "compass",
	Tooltip = "Tooltips follow the cursor and stay inside the viewport.",
	Callback = function()
		ui.settingsStatus:SetContent("Tooltip button clicked.")
		toast("Tooltip Demo", "Every element accepts Tooltip = \"text\" (or Tip = \"text\").", "info", "compass")
	end,
})

SettingsTab:CreateLabel({
	Text = "Labels and paragraphs can have tooltips too",
	Icon = "book_normal",
	Tooltip = "This tooltip belongs to a label row.",
})

SettingsTab:CreateToggle({
	Name = "Show Advanced Tips",
	Default = true,
	Tooltip = "Toggles, sliders, textboxes and pickers all support tooltips.",
	Callback = function(enabled)
		ui.settingsStatus:SetContent("Show Advanced Tips " .. (enabled and "enabled." or "disabled."))
	end,
})

SettingsTab:CreateSection("ABOUT")

SettingsTab:CreateParagraph({
	Title = "MinecraftUI v" .. tostring(Library.Version or "1.0.0"),
	Content = "A single-file, client-side Roblox executor UI library styled after the Minecraft Launcher. All fonts and icons are embedded in MinecraftUI.lua and written to the workspace as MinecraftUI/font.png and MinecraftUI/icons.png on first launch. Source: github.com/sjskgskgslhz/Minecraft",
})

SettingsTab:CreateLabel({
	Text = "ASCII pixel headings + clean sans-serif body text.",
	Icon = "book_normal",
})

SettingsTab:CreateDivider()

SettingsTab:CreateSection("STATUS")

ui.settingsStatus = SettingsTab:CreateParagraph({
	Title = "Settings status",
	Content = "No settings changed yet.",
})

--==============================================================================
-- 8. Floating buttons - screen-space quick actions
--==============================================================================

-- Floating buttons live on the ScreenGui above the window. They can show
-- pixel-font Text (Minecrafter title font), a library Icon, or both; each one
-- has its own position, size, style, drag behavior and callbacks.

ui.floatingPlay = Window:CreateFloatingButton({
	Id = "QuickPlay",
	Text = "PLAY", -- rendered with the pixel title font
	Position = UDim2.new(1, -24, 0, 24), -- top-right corner
	AnchorPoint = Vector2.new(1, 0),
	Size = UDim2.fromOffset(132, 52),
	Style = "primary", -- green accent; "default" and "danger" also exist
	Draggable = true, -- hold and drag to reposition
	Tooltip = "Floating PLAY button - drag to move, click to open Main.",
	Callback = function(button)
		Window:SelectTab(MainTab)
		ui.mainStatus:SetContent("Floating PLAY button was clicked.")
		toast("Floating PLAY", "Pixel-font text button fired its callback.", "success", "emerald")
	end,
})

ui.floatingSettings = Window:CreateFloatingButton({
	Id = "QuickSettings",
	Icon = "compass", -- library icon, no Text => icon-only button
	Position = UDim2.fromOffset(24, 24), -- top-left corner
	Size = 56, -- square
	Style = "default",
	Draggable = false, -- stays pinned where it was created
	Tooltip = "Floating compass button (fixed). Click to open Settings; right-click for info.",
	Callback = function(button)
		Window:SelectTab(SettingsTab)
		ui.settingsStatus:SetContent("Floating compass button opened Settings.")
		toast("Floating Icon", "Library icon button fired its callback.", "info", "compass")
	end,
	OnRightClick = function(button)
		toast("Floating Icon", "Right-click callback works on floating buttons too.", "info", "compass")
	end,
})

ui.floatingInfo = Window:CreateFloatingButton({
	Id = "QuickInfo",
	Text = "INFO",
	Icon = "book_normal", -- icon + text together
	Position = UDim2.new(0, 24, 1, -24), -- bottom-left corner
	AnchorPoint = Vector2.new(0, 1),
	Style = "default",
	Draggable = true,
	Tooltip = "Floating INFO button - icon + pixel text, draggable.",
	Callback = function(button)
		ui.settingsStatus:SetContent("Floating INFO button was clicked.")
		toast("Floating INFO", "Floating buttons support Text, Icon or both, with optional dragging.", "info", "book_normal")
	end,
})

--==============================================================================
-- 9. Welcome notification
--==============================================================================

task.defer(function()
	toast("Welcome", "MinecraftUI loaded. Use the sidebar to explore, Right Shift toggles the UI.", "success", "emerald", 6)
end)
