--[[
    MinecraftUI
    A Minecraft-styled UI library for Roblox executors.

    Features:
      * Sidebar tabs with isometric Minecraft block icons (unlimited tabs,
        scrolls automatically when the list is taller than the sidebar)
      * Pixel typography rendered from an embedded Minecrafter bitmap font
      * Buttons, Toggles, Sliders, Dropdowns (single / multi), Keybinds,
        Textboxes, ColorPickers (HSV), Paragraphs, Labels, Dividers, Sections
      * Floating buttons on the screen: pixel-font text or library icon,
        configurable position / size / style, optional dragging and callbacks
      * Animated window: drag, minimize / restore, close, toggle key
      * Stacked notifications with progress + slide animations
      * All assets are embedded (base64) and written to workspace on load,
        then loaded through getcustomasset. No internet required.

    Quick start:
        local Ui = loadstring(readfile("MinecraftUI.lua"))()
        local Window = Ui:CreateWindow({ Title = "MINECRAFT HUB" })
        local Tab = Window:CreateTab({ Name = "Main", Icon = "iso_grass_block" })
        local Section = Tab:CreateSection("Buttons")
        Section:CreateButton({ Name = "Click me", Callback = function() end })
        Window:Notify({ Title = "Ready", Content = "UI loaded", Type = "success" })

    See Example.lua for a complete showcase of every element.
]]

local Library = {}

--==============================================================================
-- Services & small utilities
--==============================================================================

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

local function clamp(v, lo, hi)
	if v < lo then return lo end
	if v > hi then return hi end
	return v
end

local function round(v)
	return math.floor(v + 0.5)
end

local function safeFont(name, fallback)
	local ok, res = pcall(function()
		return Enum.Font[name]
	end)
	if ok and res then return res end
	return fallback
end

local FontSans = safeFont("BuilderSans", Enum.Font.Gotham)
local FontSansMedium = safeFont("BuilderSansMedium", FontSans)
local FontSansBold = safeFont("BuilderSansBold", Enum.Font.GothamBold)
local FontArcade = Enum.Font.Arcade

local function fire(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[MinecraftUI] callback error: " .. tostring(err))
	end
end

--==============================================================================
-- Theme
--==============================================================================

local Theme = {
	Bg = Color3.fromRGB(26, 26, 26),
	TitleBar = Color3.fromRGB(18, 18, 18),
	Sidebar = Color3.fromRGB(31, 31, 31),
	TabActive = Color3.fromRGB(46, 46, 46),
	TabHover = Color3.fromRGB(38, 38, 38),
	Panel = Color3.fromRGB(35, 35, 35),
	Row = Color3.fromRGB(40, 40, 40),
	RowHover = Color3.fromRGB(52, 52, 52),
	RowPress = Color3.fromRGB(33, 33, 33),
	Field = Color3.fromRGB(22, 22, 22),
	Notif = Color3.fromRGB(31, 31, 31),
	OptionHover = Color3.fromRGB(57, 57, 57),
	Text = Color3.fromRGB(242, 242, 242),
	TextMuted = Color3.fromRGB(163, 163, 163),
	TextDim = Color3.fromRGB(115, 115, 115),
	TextDark = Color3.fromRGB(24, 24, 24),
	Stroke = Color3.fromRGB(72, 72, 72),
	Border = Color3.fromRGB(10, 10, 10),
	Accent = Color3.fromRGB(60, 133, 39),
	AccentHover = Color3.fromRGB(74, 154, 50),
	AccentPress = Color3.fromRGB(48, 110, 32),
	AccentLight = Color3.fromRGB(146, 214, 110),
	SwitchOff = Color3.fromRGB(48, 48, 48),
	Info = Color3.fromRGB(88, 145, 214),
	Warning = Color3.fromRGB(224, 168, 46),
	Danger = Color3.fromRGB(196, 54, 54),
}

--==============================================================================
-- Embedded assets
--==============================================================================

local FONT_B64 = [==[iVBORw0KGgoAAAANSUhEUgAAAQAAAABDCAYAAABzydsQAAAEPUlEQVR42u2dW3YcMQgFvf9NO/+OPRJwASHV/crpMD3depR4TfL1hRB6W98LYfOuzc4aWa0ny3dZnmm1lpXr22q3+u7dZ8uaz/8GbfV32LxpMx0A6o3daaecTwCAzbZNdCFnnrCfwAEAAAA2YgB4Tniry77jUXgAYAmDI2F0ZNw+XQMA2AAAY2gCAAAANgUAsGwmKyh2AWDJASgAYHHtvbkRAIDNUwCwxv9ZAPCAiRwANgDAeNJZS9KRZGHmhvW+hyWUAQDYAIBLAbAzfgAAm+sBYNkQmQBQg8ySZ2gBAN1w2EQ2hmXxRzLsiqqCOmvvhZYSeJ78CULuTLe6EzDaCLS7sdUhQHTcou+L0DMAsD4vAEAoGQDqmP0WAOzkHQAAQmgG5afZdNhluoCKE2r3vtHEljoBFk2wTVk/HTmTZYlgSnkKAAAAAAAA2gd8OgCs5TgAAABaAfBzkv/6c3V9V7ngVXYTAbAD1tXnpl/zhvKmHMB0D6DzhAIAAAAANALAUgYCAABg4jXv/AAAZ8yu3gQnNaBkAkA9vspxVG7EnffLyCEBgO/9331HsvYTAJC1EZQAyARY5BRVjGfmurB4ReQAGk9YAAAAAMAgANyUA3ilDJgRR5+0Lo4AQPSk6rZ5sQoAALTvfSoAPuW4JAC4oX35lIaPaCNQxDVWAqA6+WUpiWW8d+f8ZIUKAGBgKzAAWI8HAAAAAKARAJXzAAAAAELXHFIIIQCAEHoNBIwEQmiGq1JdY47cJ+szU3sismymJlYzu0R375ux92QhBgDo+X/abumuBAAAQGLvGVDL5Ho+AwDmN1d1AyBr7wEAMQB2xucFAPyWvDq1jTaSfVfYAYACAOy6gbvvFwlLXvIAqhYoAAAAxwHg9RBgBUAAAABaAPDXovS8o8UeAMRjdvX6y4ztrcnHTABExzcNAFXXqwBg6bl+AQDqrP0EAHjvVwmAYzyADgB443kAwL+yBAAAAABIAMBNOQDKgI6XjmysSAOIJWyw2njyA9Y47nSbF6sAACCwITsA4D3dFeNwm05xxS39G9nJPSUAIsm9yPjKAaBIxFnuYw0LAMA9AFBvWADgLH0BAAAAAPIAkDkPCCGkzZAryJgdO55m15Fkitwn6zNTkqIAAAAAgGIAnFQWBQAAYBwAIomlVbyq/AwAOBgA0YmtqilnXlPAEwDM/pk1AAAAVwNgNyPuyaJ7qkIAAAAcdc3byQUA7viZ9fMAUMTCyo2Y1TCxC8KbAfDXqazIHwGARwCQ5RV0NEx47VTPV3G9CgCWsQQAAAAAfPMrSwDQXAbMiKMVLrHKxQYAAAAAJACgYnNWfsfKLc6M3yMby+NBecIGq03EE622AQDJALB4Ct7QpTpU8DzfiQDwnu6ReUIHAcB72gKA+MKP1tN37xN5NwAAAACAOAYGAAgVwAwhBAAQQreDgJFACCGEftE/9c9W+qBmCncAAAAASUVORK5CYII=]==]

local FONT_META = [==[32|6;33|1,1,8,11|1,-11,10;34|10,1,8,11|1,-11,10;35|19,1,8,11|1,-11,10;36|28,1,8,11|1,-11,10;37|37,1,8,11|1,-11,10;38|46,1,8,11|1,-11,10;39|55,1,8,11|1,-11,10;40|64,1,8,11|1,-11,10;41|73,1,8,11|1,-11,10;42|82,1,8,11|1,-11,10;43|91,1,8,11|1,-11,10;44|100,1,8,11|1,-11,10;45|109,1,8,11|1,-11,10;46|118,1,8,11|1,-11,10;47|127,1,8,11|1,-11,10;48|136,1,9,14|0,-14,10.66;49|146,1,7,14|0,-14,8.12;50|154,1,9,14|0,-14,10.5;51|164,1,9,14|0,-14,10.7;52|174,1,9,14|0,-14,10.52;53|184,1,9,14|0,-14,10.5;54|194,1,9,14|0,-14,10.6;55|204,1,9,14|0,-14,10.5;56|214,1,9,14|0,-14,10.7;57|224,1,9,14|1,-14,10.98;58|234,1,8,11|1,-11,10;59|243,1,8,11|1,-11,10;60|1,16,8,11|1,-11,10;61|10,16,8,11|1,-11,10;62|19,16,8,11|1,-11,10;63|28,16,8,11|1,-11,10;64|37,16,8,11|1,-11,10;65|46,16,9,14|0,-14,10.56;66|56,16,9,14|0,-14,10.66;67|66,16,9,14|0,-14,10.48;68|76,16,9,14|0,-14,10.64;69|86,16,9,14|0,-14,10.48;70|96,16,9,14|0,-14,10.48;71|106,16,9,14|0,-14,10.58;72|116,16,11,14|0,-14,11.96;73|128,16,5,14|0,-14,5.9;74|134,16,9,14|0,-14,10.58;75|144,16,9,14|0,-14,10.7;76|154,16,9,14|0,-14,10.44;77|164,16,13,14|0,-14,14.72;78|178,16,11,14|0,-14,11.98;79|190,16,9,14|0,-14,10.66;80|200,16,9,14|0,-14,10.68;81|210,16,9,17|0,-14,10.66;82|220,16,9,14|0,-14,10.68;83|230,16,9,14|0,-14,10.48;84|240,16,9,14|0,-14,10.6;85|1,34,9,14|0,-14,10.7;86|11,34,11,14|1,-14,12.92;87|23,34,17,14|1,-14,19.44;88|41,34,12,14|0,-14,13.28;89|54,34,12,14|0,-14,13.28;90|67,34,9,14|0,-14,10.5;91|77,34,8,11|1,-11,10;92|86,34,8,11|1,-11,10;93|95,34,8,11|1,-11,10;94|104,34,8,11|1,-11,10;95|113,34,8,11|1,-11,10;96|122,34,8,11|1,-11,10;97|131,34,9,14|0,-14,10.56;98|141,34,9,14|0,-14,10.66;99|151,34,9,14|0,-14,10.48;100|161,34,9,14|0,-14,10.64;101|171,34,9,14|0,-14,10.48;102|181,34,9,14|0,-14,10.48;103|191,34,9,14|0,-14,10.58;104|201,34,11,14|0,-14,11.96;105|213,34,5,14|0,-14,5.9;106|219,34,9,14|0,-14,10.58;107|229,34,9,14|0,-14,10.7;108|239,34,9,14|0,-14,10.44;109|1,49,13,14|0,-14,14.72;110|15,49,11,14|0,-14,11.98;111|27,49,9,14|0,-14,10.66;112|37,49,9,14|0,-14,10.68;113|47,49,9,17|0,-14,10.66;114|57,49,9,14|0,-14,10.68;115|67,49,9,14|0,-14,10.48;116|77,49,9,14|0,-14,10.6;117|87,49,9,14|0,-14,10.7;118|97,49,11,14|1,-14,12.92;119|109,49,17,14|1,-14,19.44;120|127,49,12,14|0,-14,13.28;121|140,49,12,14|0,-14,13.28;122|153,49,9,14|0,-14,10.5;123|163,49,8,11|1,-11,10;124|172,49,8,11|1,-11,10;125|181,49,8,11|1,-11,10;126|190,49,8,11|1,-11,10]==]

local ICON_B64 = [==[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]==]

local ICON_META = [==[apple_golden=171,1,16,16;arrow=154,18,16,16;blaze_powder=69,18,16,16;bone=171,18,16,16;book_normal=137,1,16,16;bow_standby=18,18,16,16;check=226,18,12,9;chevron_down=209,18,10,6;chevron_right=220,18,5,9;clock=154,1,16,16;close=188,18,9,9;compass=1,1,16,16;diamond=18,1,16,16;diamond_pickaxe=52,1,16,16;diamond_sword=35,1,16,16;dot=74,35,8,8;emerald=222,1,16,16;ender_eye=69,1,16,16;ender_pearl=35,18,16,16;fireball=52,18,16,16;fireworks=86,1,16,16;flint_and_steel=120,1,16,16;gold_ingot=239,1,16,16;info=25,35,11,11;iron_sword=1,18,16,16;iso_bookshelf=116,35,32,32;iso_crafting_table=149,35,32,32;iso_diamond_block=182,35,32,32;iso_furnace=1,68,32,32;iso_grass_block=83,35,32,32;iso_tnt=215,35,32,32;map_filled=103,1,16,16;minimize=198,18,10,2;minus=49,35,11,10;nether_star=188,1,16,16;paper=120,18,16,16;plus=37,35,11,10;potion_bottle_drinkable=205,1,16,16;restore=61,35,12,11;search=239,18,11,11;shears=137,18,16,16;skull_steve=103,18,16,16;sliders=1,35,11,11;spider_eye=86,18,16,16;warning=13,35,11,10]==]

local GLYPHS = {}
for entry in string.gmatch(FONT_META, "[^;]+") do
	local code, rest = string.match(entry, "^(%d+)|(.*)$")
	if code then
		local c = tonumber(code)
		if string.find(rest, "|", 1, true) then
			local rect, metrics = string.match(rest, "^([^|]+)|(.+)$")
			local tx, ty, tw, th = string.match(rect or "", "(%d+),(%d+),(%d+),(%d+)")
			local ox, oy, adv = string.match(metrics or "", "(-?%d+),(-?%d+),([%d%.]+)")
			if tx and ox and adv then
				GLYPHS[c] = {
					x = tonumber(tx), y = tonumber(ty), w = tonumber(tw), h = tonumber(th),
					ox = tonumber(ox), oy = tonumber(oy), adv = tonumber(adv),
				}
			end
		else
			GLYPHS[c] = { w = 0, adv = tonumber(rest) or 6 }
		end
	end
end

local ICONS = {}
for part in string.gmatch(ICON_META, "[^;]+") do
	local name, x, y, w, h = string.match(part, "^([^=]+)=(%d+),(%d+),(%d+),(%d+)$")
	if name then
		ICONS[name] = { x = tonumber(x), y = tonumber(y), w = tonumber(w), h = tonumber(h) }
	end
end

local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_MAP = {}
for i = 1, #B64_CHARS do
	B64_MAP[string.byte(B64_CHARS, i)] = i - 1
end

local function base64Decode(s)
	local out = {}
	local acc, nbits = 0, 0
	for i = 1, #s do
		local v = B64_MAP[string.byte(s, i)]
		if v then
			acc = acc * 64 + v
			nbits = nbits + 6
			if nbits >= 8 then
				nbits = nbits - 8
				local pow = 2 ^ nbits
				out[#out + 1] = string.char(math.floor(acc / pow) % 256)
				acc = acc % pow
			end
		end
	end
	return table.concat(out)
end

local FontAtlas = nil
local IconAtlas = nil
local function initAssets()
	if FontAtlas and IconAtlas then return true end
	if AssetsAttempted then return FontAtlas ~= nil and IconAtlas ~= nil end
	AssetsAttempted = true
	if type(getcustomasset) ~= "function" or type(writefile) ~= "function" then
		return false
	end
	local ok = pcall(function()
		pcall(function()
			if type(makefolder) == "function" then
				local exists = false
				if type(isfolder) == "function" then
					exists = isfolder("MinecraftUI") == true
				end
				if not exists then
					makefolder("MinecraftUI")
				end
			end
		end)
		writefile("MinecraftUI/font.png", base64Decode(FONT_B64))
		writefile("MinecraftUI/icons.png", base64Decode(ICON_B64))
		FontAtlas = getcustomasset("MinecraftUI/font.png")
		IconAtlas = getcustomasset("MinecraftUI/icons.png")
	end)
	if not ok or type(FontAtlas) ~= "string" or type(IconAtlas) ~= "string" or FontAtlas == "" or IconAtlas == "" then
		FontAtlas = nil
		IconAtlas = nil
		return false
	end
	return true
end

--==============================================================================
-- Instance helpers
--==============================================================================

local function new(className, props, parent)
	local inst = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			if k ~= "Parent" then
				inst[k] = v
			end
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(parent, radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius or 4) }, parent)
end

local function stroke(parent, color, thickness, transparency)
	return new("UIStroke", {
		Color = color or Theme.Stroke,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function tween(inst, time, props, style, dir)
	local info = TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
	local t = TweenService:Create(inst, info, props)
	t:Play()
	return t
end

local function cancel(t)
	if t then
		pcall(function()
			t:Cancel()
		end)
	end
end

local function packResample(inst)
	pcall(function()
		inst.ResampleMode = Enum.ResamplerMode.Pixelated
	end)
end

local function textLabel(parent, props)
	local base = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		RichText = false,
		Font = FontSans,
		TextSize = 14,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.None,
	}
	if props then
		for k, v in pairs(props) do
			base[k] = v
		end
	end
	return new("TextLabel", base, parent)
end

local function isClickInput(input)
	local t = input.UserInputType
	return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
end

local function pointerPos(input)
	if input and input.UserInputType == Enum.UserInputType.Touch then
		return input.Position
	end
	return UserInputService:GetMouseLocation()
end

local function pointInGui(point, gui)
	local p = gui.AbsolutePosition
	local s = gui.AbsoluteSize
	return point.X >= p.X and point.X <= p.X + s.X and point.Y >= p.Y and point.Y <= p.Y + s.Y
end

--==============================================================================
-- Icons
--==============================================================================

local function iconImage(parent, name, scale, color)
	scale = scale or 1
	local def = ICONS[name] or ICONS["iso_grass_block"] or { x = 0, y = 0, w = 16, h = 16 }
	local img = new("ImageLabel", {
		Name = "Icon_" .. tostring(name),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = IconAtlas or "",
		ImageRectOffset = Vector2.new(def.x, def.y),
		ImageRectSize = Vector2.new(def.w, def.h),
		Size = UDim2.fromOffset(def.w * scale, def.h * scale),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageColor3 = color or Color3.new(1, 1, 1),
		ImageTransparency = IconAtlas and 0 or 1,
	}, parent)
	packResample(img)
	return img
end

local function setIcon(img, name, scale, color)
	scale = scale or 1
	local def = ICONS[name] or ICONS["iso_grass_block"] or { x = 0, y = 0, w = 16, h = 16 }
	img.Image = IconAtlas or ""
	img.ImageRectOffset = Vector2.new(def.x, def.y)
	img.ImageRectSize = Vector2.new(def.w, def.h)
	img.Size = UDim2.fromOffset(def.w * scale, def.h * scale)
	img.ImageColor3 = color or img.ImageColor3
	img.ImageTransparency = IconAtlas and img.ImageTransparency or 1
end

--==============================================================================
-- Pixel typography
--==============================================================================

local PixelText = {}
PixelText.__index = PixelText

local function measureText(text, size, font)
	local w = 0
	pcall(function()
		local v = TextService:GetTextSize(text, size, font, Vector2.new(10000, 10000))
		w = v.X
	end)
	if w <= 0 then
		w = #text * size * 0.58
	end
	return w
end

local function pixelFallbackNeeded(text)
	if not FontAtlas then return true end
	for i = 1, #text do
		local b = string.byte(text, i)
		if b >= 128 or not GLYPHS[b] then
			return true
		end
	end
	return false
end

function PixelText.new(parent, text, opts)
	opts = opts or {}
	local self = setmetatable({}, PixelText)
	self.scale = opts.Scale or 1
	self.color = opts.Color or Theme.Text
	self.text = ""
	self.labels = {}
	self.fallback = nil
	self.width = 0
	self.frame = new("Frame", {
		Name = "PixelText",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(1, 14 * self.scale),
	}, parent)
	self:Set(text or "", self.color, self.scale)
	return self
end

function PixelText:GetWidth()
	return self.width
end

function PixelText:Set(text, color, scale)
	text = tostring(text or "")
	self.text = text
	color = color or self.color or Theme.Text
	scale = scale or self.scale or 1
	self.color = color
	self.scale = scale

	local clean = string.gsub(string.gsub(text, "[\r\n]+", " "), "\t", " ")

	if pixelFallbackNeeded(clean) then
		for i = 1, #self.labels do
			self.labels[i].Visible = false
		end
		local fb = self.fallback
		if not fb then
			fb = textLabel(self.frame, {
				Name = "Fallback",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				TextSize = 16,
				TextColor3 = color,
			})
			self.fallback = fb
		end
		local hasNonAscii = string.find(clean, "[\128-\255]") ~= nil
		local font = hasNonAscii and FontSansMedium or FontArcade
		local ts = 15 * scale + 1
		local w = measureText(clean, ts, font) + 2
		fb.Visible = true
		fb.Font = font
		fb.TextSize = ts
		fb.TextColor3 = color
		fb.Text = clean
		fb.Size = UDim2.new(0, w, 1, 0)
		self.width = math.ceil(w)
		self.frame.Size = UDim2.fromOffset(self.width, 18 * scale)
		return
	end

	if self.fallback then
		self.fallback.Visible = false
	end

	local labels = self.labels
	local idx = 0
	local pen = 0
	for i = 1, #clean do
		local cp = string.byte(clean, i)
		local g = GLYPHS[cp]
		if g then
			if g.w and g.w > 0 then
				idx = idx + 1
				local lbl = labels[idx]
				if not lbl then
					lbl = new("ImageLabel", {
						Name = "G" .. tostring(idx),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Image = FontAtlas,
						AnchorPoint = Vector2.new(0, 0),
					}, self.frame)
					packResample(lbl)
					labels[idx] = lbl
				end
				lbl.Visible = true
				lbl.Image = FontAtlas
				lbl.ImageRectOffset = Vector2.new(g.x, g.y)
				lbl.ImageRectSize = Vector2.new(g.w, g.h)
				lbl.ImageColor3 = color
				lbl.Position = UDim2.fromOffset(
					math.floor((pen + g.ox) * scale + 0.5),
					math.floor((14 + g.oy) * scale + 0.5)
				)
				lbl.Size = UDim2.fromOffset(g.w * scale, g.h * scale)
			end
			pen = pen + g.adv
		end
	end
	for i = idx + 1, #labels do
		labels[i].Visible = false
	end
	self.width = math.max(1, math.ceil(pen * scale))
	self.frame.Size = UDim2.fromOffset(self.width, 14 * scale)
end

local function newPixelText(parent, text, color, scale)
	return PixelText.new(parent, text, { Color = color, Scale = scale or 1 })
end

--==============================================================================
-- Row helpers (every element lives on a tab's ScrollingFrame)
--==============================================================================

local function nextOrder(tab)
	tab._order = tab._order + 1
	return tab._order
end

local function newRow(tab, height, name, bg)
	local row = new("TextButton", {
		Name = name or "Row",
		AutoButtonColor = false,
		Selectable = false,
		Text = "",
		Size = UDim2.new(1, -28, 0, height),
		BackgroundColor3 = bg or Theme.Row,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(tab),
		ClipsDescendants = false,
	}, tab._page)
	corner(row, 4)
	return row
end

local function makeHover(row, normalColor, hoverColor, pressColor, isEnabled)
	local bgTween
	local function apply(color, time)
		cancel(bgTween)
		bgTween = tween(row, time or 0.12, { BackgroundColor3 = color })
	end
	row.MouseEnter:Connect(function()
		if isEnabled and not isEnabled() then return end
		apply(hoverColor)
	end)
	row.MouseLeave:Connect(function()
		if isEnabled and not isEnabled() then return end
		apply(normalColor)
	end)
	row.InputBegan:Connect(function(input)
		if not isClickInput(input) then return end
		if isEnabled and not isEnabled() then return end
		apply(pressColor or hoverColor, 0.06)
	end)
	row.InputEnded:Connect(function(input)
		if not isClickInput(input) then return end
		if isEnabled and not isEnabled() then return end
		apply(hoverColor, 0.14)
	end)
	return {
		apply = function(color, time) apply(color, time) end,
		reset = function() apply(normalColor, 0.1) end,
	}
end

local function makeFlash(row)
	local flash = new("Frame", {
		Name = "Flash",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, row)
	corner(flash, 4)
	local flashTween
	return function()
		cancel(flashTween)
		flash.BackgroundTransparency = 0.82
		flashTween = tween(flash, 0.32, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end
end
--==============================================================================
-- Element: Button
--==============================================================================

local function createButton(tab, opts)
	opts = opts or {}
	local rw = tab._rowWidth
	local primary = opts.Style == "primary"
	local baseColor = primary and Theme.Accent or Theme.Row
	local hoverColor = primary and Theme.AccentHover or Theme.RowHover
	local pressColor = primary and Theme.AccentPress or Theme.RowPress

	local row = newRow(tab, 38, "Button", baseColor)
	local flash = makeFlash(row)

	local enabled = opts.Disabled ~= true
	local iconImg = nil
	if opts.Icon then
		iconImg = iconImage(row, opts.Icon, 1, nil)
		iconImg.AnchorPoint = Vector2.new(0, 0.5)
		iconImg.Position = UDim2.fromOffset(10, 19)
	end

	local label = newPixelText(row, opts.Name or "Button", Theme.Text, 1)
	label.frame.AnchorPoint = Vector2.new(0, 0.5)
	label.frame.Position = UDim2.fromOffset(opts.Icon and 34 or 12, 19)

	local desc = nil
	if opts.Desc then
		desc = textLabel(row, {
			Name = "Desc",
			Text = tostring(opts.Desc),
			Font = FontSans,
			TextSize = 13,
			TextColor3 = primary and Theme.Text or Theme.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.new(0, rw * 0.45, 0, 18),
		})
	end

	local hover = makeHover(row, baseColor, hoverColor, pressColor, function()
		return enabled
	end)

	local function applyEnabled()
		if enabled then
			row.BackgroundTransparency = 0
			label:Set(label.text, Theme.Text, 1)
			if desc then desc.TextTransparency = primary and 0 or 0.25 end
			if iconImg then iconImg.ImageTransparency = IconAtlas and 0 or 1 end
			hover.reset()
		else
			row.BackgroundTransparency = 0.5
			label:Set(label.text, Theme.TextDim, 1)
			if desc then desc.TextTransparency = 0.6 end
			if iconImg then iconImg.ImageTransparency = 0.6 end
		end
	end
	applyEnabled()
	tab._window:_attachTooltip(row, opts.Tooltip or opts.Tip)

	row.Activated:Connect(function()
		if not enabled then return end
		flash()
		fire(opts.Callback)
	end)

	local obj = {}
	function obj:SetEnabled(value)
		enabled = value and true or false
		applyEnabled()
	end
	function obj:SetText(text)
		label:Set(text, enabled and Theme.Text or Theme.TextDim, 1)
	end
	function obj:GetText()
		return label.text
	end
	function obj:Destroy()
		row:Destroy()
	end
	return obj
end

--==============================================================================
-- Element: Toggle
--==============================================================================

local function createToggle(tab, opts)
	opts = opts or {}
	local rw = tab._rowWidth
	local row = newRow(tab, 36, "Toggle", Theme.Row)
	makeHover(row, Theme.Row, Theme.RowHover, Theme.RowPress)

	textLabel(row, {
		Name = "Label",
		Text = tostring(opts.Name or "Toggle"),
		Font = FontSansMedium,
		TextSize = 14,
		TextColor3 = Theme.Text,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(12, 18),
		Size = UDim2.new(0, rw - 88, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local track = new("Frame", {
		Name = "Switch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(38, 20),
		BackgroundColor3 = Theme.SwitchOff,
		BorderSizePixel = 0,
	}, row)
	corner(track, 10)
	local trackStroke = stroke(track, Theme.Stroke, 1)

	local knob = new("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.fromRGB(242, 242, 242),
		BorderSizePixel = 0,
	}, track)
	corner(knob, 7)

	local state = opts.Default == true
	local knobTween, trackTween, strokeTween

	local function render(animate)
		local pos = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		local col = state and Theme.Accent or Theme.SwitchOff
		local scol = state and Theme.AccentHover or Theme.Stroke
		if animate then
			cancel(knobTween); cancel(trackTween); cancel(strokeTween)
			knobTween = tween(knob, 0.22, { Position = pos }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			trackTween = tween(track, 0.16, { BackgroundColor3 = col })
			strokeTween = tween(trackStroke, 0.16, { Color = scol })
		else
			knob.Position = pos
			track.BackgroundColor3 = col
			trackStroke.Color = scol
		end
	end
	render(false)
	tab._window:_attachTooltip(row, opts.Tooltip or opts.Tip)

	row.Activated:Connect(function()
		state = not state
		render(true)
		fire(opts.Callback, state)
	end)

	local obj = {}
	function obj:Set(value)
		value = value and true or false
		if value == state then return end
		state = value
		render(true)
	end
	function obj:Get()
		return state
	end
	function obj:Destroy()
		row:Destroy()
	end
	return obj
end

--==============================================================================
-- Element: Slider
--==============================================================================

local function createSlider(tab, opts)
	opts = opts or {}
	local rw = tab._rowWidth
	local minV = tonumber(opts.Min) or 0
	local maxV = tonumber(opts.Max) or 100
	if maxV < minV then
		minV, maxV = maxV, minV
	end
	local decimals = tonumber(opts.Decimals) or 0
	local step = tonumber(opts.Step)
	local suffix = tostring(opts.Suffix or "")

	local function quantize(raw)
		raw = clamp(raw, minV, maxV)
		if step and step > 0 then
			raw = minV + math.floor((raw - minV) / step + 0.5) * step
		end
		local mult = 10 ^ decimals
		raw = math.floor(raw * mult + 0.5) / mult
		return clamp(raw, minV, maxV)
	end

	local function format(value)
		if decimals > 0 then
			return string.format("%." .. tostring(decimals) .. "f", value) .. suffix
		end
		return tostring(math.floor(value + 0.5)) .. suffix
	end

	local value = quantize(tonumber(opts.Default) or minV)
	local row = newRow(tab, 48, "Slider", Theme.Row)
	makeHover(row, Theme.Row, Theme.RowHover, Theme.RowPress)

	textLabel(row, {
		Name = "Label",
		Text = tostring(opts.Name or "Slider"),
		Font = FontSansMedium,
		TextSize = 14,
		TextColor3 = Theme.Text,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(12, 16),
		Size = UDim2.new(0, rw - 110, 0, 18),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local valueLabel = textLabel(row, {
		Name = "Value",
		Text = format(value),
		Font = FontSansMedium,
		TextSize = 13,
		TextColor3 = Theme.AccentLight,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0, 16),
		Size = UDim2.new(0, 100, 0, 18),
	})

	local bar = new("Frame", {
		Name = "Bar",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0, 34),
		Size = UDim2.new(1, -24, 0, 6),
		BackgroundColor3 = Color3.fromRGB(17, 17, 17),
		BorderSizePixel = 0,
	}, row)
	corner(bar, 3)

	local fill = new("Frame", {
		Name = "Fill",
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
	}, bar)
	corner(fill, 3)

	local knob = new("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.fromRGB(242, 242, 242),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, bar)
	corner(knob, 3)
	stroke(knob, Color3.fromRGB(14, 14, 14), 1)

	local fillTween, knobTween
	local function render(animate)
		local frac = (maxV > minV) and ((value - minV) / (maxV - minV)) or 0
		frac = clamp(frac, 0, 1)
		if animate then
			cancel(fillTween); cancel(knobTween)
			fillTween = tween(fill, 0.16, { Size = UDim2.new(frac, 0, 1, 0) })
			knobTween = tween(knob, 0.16, { Position = UDim2.new(frac, 0, 0.5, 0) })
		else
			fill.Size = UDim2.new(frac, 0, 1, 0)
			knob.Position = UDim2.new(frac, 0, 0.5, 0)
		end
		valueLabel.Text = format(value)
	end
	render(false)
	tab._window:_attachTooltip(row, opts.Tooltip or opts.Tip)

	local dragging = false
	local function setFromPointer(pos, animate)
		local ax = bar.AbsolutePosition.X
		local aw = bar.AbsoluteSize.X
		if aw <= 0 then return end
		local frac = clamp((pos.X - ax) / aw, 0, 1)
		local nv = quantize(minV + (maxV - minV) * frac)
		if nv ~= value then
			value = nv
			render(animate)
			fire(opts.Callback, value)
		end
	end

	row.InputBegan:Connect(function(input)
		if not isClickInput(input) then return end
		dragging = true
		setFromPointer(pointerPos(input), false)
	end)

	local window = tab._window
	window:_track(UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
			setFromPointer(pointerPos(input), false)
		end
	end))
	window:_track(UserInputService.InputEnded:Connect(function(input)
		if not dragging then return end
		if isClickInput(input) then
			dragging = false
		end
	end))
	row.InputEnded:Connect(function(input)
		if isClickInput(input) then
			dragging = false
		end
	end)

	local obj = {}
	function obj:Set(nv)
		nv = quantize(tonumber(nv) or value)
		if nv == value then return end
		value = nv
		render(true)
	end
	function obj:Get()
		return value
	end
	function obj:Destroy()
		row:Destroy()
	end
	return obj
end

--==============================================================================
-- Element: Dropdown (single & multi)
--==============================================================================

local function createDropdown(tab, opts)
	opts = opts or {}
	local rw = tab._rowWidth
	local multi = opts.Multi == true
	local maxH = tonumber(opts.MaxHeight) or 176
	local options = {}

	if type(opts.Options) == "table" then
		local dict = #opts.Options == 0
		if dict then
			for k, v in pairs(opts.Options) do
				if v then options[#options + 1] = tostring(k) end
			end
			table.sort(options)
		else
			for _, v in ipairs(opts.Options) do
				options[#options + 1] = tostring(v)
			end
		end
	end

	local selected = nil
	local selectedSet = {}
	if multi then
		local def = opts.Default
		if type(def) == "table" then
			for _, v in ipairs(def) do selectedSet[tostring(v)] = true end
		elseif def ~= nil then
			selectedSet[tostring(def)] = true
		end
	else
		if opts.Default ~= nil then selected = tostring(opts.Default) end
	end

	local wrapper = new("Frame", {
		Name = "Dropdown",
		Size = UDim2.new(1, -28, 0, 36),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		LayoutOrder = nextOrder(tab),
	}, tab._page)

	local header = new("TextButton", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = Theme.Row,
		AutoButtonColor = false,
		Selectable = false,
		Text = "",
		BorderSizePixel = 0,
	}, wrapper)
	corner(header, 4)
	makeHover(header, Theme.Row, Theme.RowHover, Theme.RowPress)
	tab._window:_attachTooltip(header, opts.Tooltip or opts.Tip)

	textLabel(header, {
		Name = "Label",
		Text = tostring(opts.Name or "Dropdown"),
		Font = FontSansMedium,
		TextSize = 14,
		TextColor3 = Theme.Text,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(12, 18),
		Size = UDim2.new(0, rw - 258, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local valueLabel = textLabel(header, {
		Name = "Value",
		Text = "None",
		Font = FontSans,
		TextSize = 13,
		TextColor3 = Theme.TextDim,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -34, 0.5, 0),
		Size = UDim2.new(0, 200, 1, 0),
	})

	local chevron = iconImage(header, "chevron_down", 2, Theme.TextMuted)
	chevron.Name = "Chevron"
	chevron.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Position = UDim2.new(1, -10, 0.5, 0)
	chevron.Size = UDim2.fromOffset(20, 12)

	local listClip = new("Frame", {
		Name = "ListClip",
		Position = UDim2.new(0, 0, 0, 40),
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
	}, wrapper)

	local count = #options
	local listCount = math.max(1, count)
	local contentH = 8 + listCount * 28 + (listCount + 1) * 2
	local clipH = math.min(contentH, maxH)

	local list = new("ScrollingFrame", {
		Name = "List",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, clipH),
		BackgroundColor3 = Theme.Field,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, contentH),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollingEnabled = contentH > clipH,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.Accent,
		ScrollBarImageTransparency = 0.15,
		ClipsDescendants = true,
	}, listClip)
	corner(list, 4)
	stroke(list, Theme.Stroke, 1)

	new("UIListLayout", {
		Padding = UDim.new(0, 2),
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	}, list)

	new("Frame", {
		Name = "TopPad",
		Size = UDim2.new(1, -12, 0, 4),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 0,
	}, list)

	local optionRows = {}
	local dropOpen, dropClose
	local isOpen = false
	local listTweens = {}
	local chevronTween
	local closeToken = 0

	local function getMultiList()
		local out = {}
		for _, v in ipairs(options) do
			if selectedSet[v] then out[#out + 1] = v end
		end
		return out
	end

	local function updateValueLabel()
		if multi then
			local listValues = getMultiList()
			if #listValues == 0 then
				valueLabel.Text = "None"
				valueLabel.TextColor3 = Theme.TextDim
			else
				valueLabel.Text = table.concat(listValues, ", ")
				valueLabel.TextColor3 = Theme.Text
			end
		else
			if selected ~= nil then
				valueLabel.Text = selected
				valueLabel.TextColor3 = Theme.Text
			else
				valueLabel.Text = "None"
				valueLabel.TextColor3 = Theme.TextDim
			end
		end
	end

	local function isSelected(value)
		if multi then
			return selectedSet[value] == true
		end
		return selected == value
	end

	if count == 0 then
		textLabel(list, {
			Name = "Empty",
			Text = "No options",
			TextSize = 13,
			TextColor3 = Theme.TextDim,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.new(1, -12, 0, 28),
			LayoutOrder = 1,
		})
	else
		for i, value in ipairs(options) do
			local item = new("TextButton", {
				Name = "Option_" .. tostring(i),
				AutoButtonColor = false,
				Selectable = false,
				Text = "",
				Size = UDim2.new(1, -12, 0, 28),
				BackgroundColor3 = Theme.OptionHover,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = i,
			}, list)
			corner(item, 3)

			local bar = new("Frame", {
				Name = "Bar",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromOffset(2, 14),
				Size = UDim2.fromOffset(3, 16),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
				Visible = false,
			}, item)
			corner(bar, 2)

			local checkBox, checkIcon = nil, nil
			local textX = 12
			if multi then
				textX = 28
				checkBox = new("Frame", {
					Name = "CheckBox",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.fromOffset(6, 14),
					Size = UDim2.fromOffset(16, 16),
					BackgroundColor3 = Theme.Field,
					BorderSizePixel = 0,
				}, item)
				corner(checkBox, 3)
				stroke(checkBox, Theme.Stroke, 1)
				checkIcon = iconImage(checkBox, "check", 1, Theme.AccentLight)
				checkIcon.AnchorPoint = Vector2.new(0.5, 0.5)
				checkIcon.Position = UDim2.fromScale(0.5, 0.5)
				checkIcon.Visible = false
			end

			local optLabel = textLabel(item, {
				Name = "Text",
				Text = value,
				TextSize = 14,
				TextColor3 = Theme.Text,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromOffset(textX, 14),
				Size = UDim2.new(1, -(textX + 10), 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})

			local hoverTween
			local function refresh(selectedState)
				optLabel.TextColor3 = selectedState and Theme.AccentLight or Theme.Text
				bar.Visible = (not multi) and selectedState
				if multi then
					checkIcon.Visible = selectedState
					checkBox.BackgroundColor3 = selectedState and Theme.Accent or Theme.Field
				end
			end
			refresh(isSelected(value))

			item.MouseEnter:Connect(function()
				cancel(hoverTween)
				hoverTween = tween(item, 0.1, { BackgroundTransparency = 0 })
			end)
			item.MouseLeave:Connect(function()
				cancel(hoverTween)
				hoverTween = tween(item, 0.12, { BackgroundTransparency = 1 })
			end)

			local function activate()
				if multi then
					if selectedSet[value] then
						selectedSet[value] = nil
					else
						selectedSet[value] = true
					end
					for _, entry in ipairs(optionRows) do
						entry.refresh(isSelected(entry.value))
					end
					updateValueLabel()
					fire(opts.Callback, getMultiList())
				else
					selected = value
					for _, entry in ipairs(optionRows) do
						entry.refresh(isSelected(entry.value))
					end
					updateValueLabel()
					if opts.KeepOpen ~= true then
						dropClose()
					end
					fire(opts.Callback, selected)
				end
			end

			item.Activated:Connect(activate)
			optionRows[#optionRows + 1] = { row = item, value = value, refresh = refresh }
		end
	end

	local bottomPad = new("Frame", {
		Name = "BottomPad",
		Size = UDim2.new(1, -12, 0, 4),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = math.max(1, count) + 1,
	}, list)

	local function cancelListTweens()
		for _, t in ipairs(listTweens) do cancel(t) end
		listTweens = {}
	end

	dropOpen = function()
		if isOpen then return end
		isOpen = true
		closeToken = closeToken + 1
		cancelListTweens()
		listClip.Visible = true
		local t1 = tween(listClip, 0.2, { Size = UDim2.new(1, 0, 0, clipH) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local t2 = tween(wrapper, 0.2, { Size = UDim2.new(1, -28, 0, 40 + clipH) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		listTweens = { t1, t2 }
		cancel(chevronTween)
		chevronTween = tween(chevron, 0.2, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end

	dropClose = function()
		if not isOpen then return end
		isOpen = false
		closeToken = closeToken + 1
		local token = closeToken
		cancelListTweens()
		local t1 = tween(listClip, 0.16, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local t2 = tween(wrapper, 0.16, { Size = UDim2.new(1, -28, 0, 36) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		listTweens = { t1, t2 }
		cancel(chevronTween)
		chevronTween = tween(chevron, 0.16, { Rotation = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.18, function()
			if not isOpen and closeToken == token then
				listClip.Visible = false
			end
		end)
	end

	header.Activated:Connect(function()
		if isOpen then
			dropClose()
		else
			dropOpen()
		end
	end)

	updateValueLabel()

	local obj = {}
	function obj:Set(value)
		if multi then
			selectedSet = {}
			if type(value) == "table" then
				for _, v in ipairs(value) do selectedSet[tostring(v)] = true end
			elseif value ~= nil then
				selectedSet[tostring(value)] = true
			end
			for _, entry in ipairs(optionRows) do
				entry.refresh(isSelected(entry.value))
			end
		else
			selected = value ~= nil and tostring(value) or nil
			for _, entry in ipairs(optionRows) do
				entry.refresh(isSelected(entry.value))
			end
		end
		updateValueLabel()
	end
	function obj:Get()
		if multi then
			return getMultiList()
		end
		return selected
	end
	function obj:Open()
		dropOpen()
	end
	function obj:Close()
		dropClose()
	end
	function obj:Destroy()
		cancelListTweens()
		wrapper:Destroy()
	end
	return obj
end

--==============================================================================
-- Element: Textbox
--==============================================================================

local function createTextbox(tab, opts)
	opts = opts or {}
	local rw = tab._rowWidth
	local row = newRow(tab, 40, "Textbox", Theme.Row)
	makeHover(row, Theme.Row, Theme.RowHover, Theme.RowPress)
	tab._window:_attachTooltip(row, opts.Tooltip or opts.Tip)

	textLabel(row, {
		Name = "Label",
		Text = tostring(opts.Name or "Textbox"),
		Font = FontSansMedium,
		TextSize = 14,
		TextColor3 = Theme.Text,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(12, 20),
		Size = UDim2.new(0, rw - 264, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local field = new("Frame", {
		Name = "Field",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(220, 28),
		BackgroundColor3 = Theme.Field,
		BorderSizePixel = 0,
	}, row)
	corner(field, 4)
	local fieldStroke = stroke(field, Theme.Stroke, 1)

	local box = new("TextBox", {
		Name = "Input",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		RichText = false,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 1, 0),
		Font = FontSans,
		TextSize = 14,
		TextColor3 = Theme.Text,
		PlaceholderText = tostring(opts.Placeholder or ""),
		PlaceholderColor3 = Theme.TextDim,
		Text = tostring(opts.Default or ""),
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClipsDescendants = true,
	}, field)

	local last = box.Text

	local function submit()
		local text = box.Text
		if opts.Numeric then
			text = string.gsub(text, "[^%d%.%-]", "")
			box.Text = text
		end
		if text ~= last then
			last = text
			fire(opts.Callback, text)
		end
	end

	box.Focused:Connect(function()
		tween(fieldStroke, 0.14, { Color = Theme.Accent, Thickness = 1.4 })
	end)
	box.FocusLost:Connect(function()
		tween(fieldStroke, 0.14, { Color = Theme.Stroke, Thickness = 1 })
		submit()
	end)
	box.ReturnPressed:Connect(function()
		if not opts.MultiLine then
			box:ReleaseFocus()
		end
	end)

	local obj = {}
	function obj:Set(text)
		text = tostring(text or "")
		box.Text = text
		last = text
	end
	function obj:Get()
		return box.Text
	end
	function obj:Destroy()
		row:Destroy()
	end
	return obj
end

--==============================================================================
-- Element: Keybind
--==============================================================================

local function createKeybind(tab, opts)
	opts = opts or {}
	local rw = tab._rowWidth
	local row = newRow(tab, 36, "Keybind", Theme.Row)
	makeHover(row, Theme.Row, Theme.RowHover, Theme.RowPress)
	tab._window:_attachTooltip(row, opts.Tooltip or opts.Tip)

	textLabel(row, {
		Name = "Label",
		Text = tostring(opts.Name or "Keybind"),
		Font = FontSansMedium,
		TextSize = 14,
		TextColor3 = Theme.Text,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(12, 18),
		Size = UDim2.new(0, rw - 140, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local keyBox = new("Frame", {
		Name = "Key",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(104, 24),
		BackgroundColor3 = Theme.Field,
		BorderSizePixel = 0,
	}, row)
	corner(keyBox, 4)
	local keyStroke = stroke(keyBox, Theme.Stroke, 1)

	local keyLabel = textLabel(keyBox, {
		Name = "KeyLabel",
		Text = "None",
		Font = FontSansMedium,
		TextSize = 12,
		TextColor3 = Theme.TextDim,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(1, -8, 1, 0),
		Position = UDim2.fromOffset(4, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local key = opts.Default
	if key == false then key = nil end
	local listening = false

	local function render()
		if listening then
			keyLabel.Text = "Press a key..."
			keyLabel.TextColor3 = Theme.AccentLight
			keyStroke.Color = Theme.Accent
			keyBox.BackgroundColor3 = Color3.fromRGB(30, 38, 28)
		else
			keyLabel.Text = key and key.Name or "None"
			keyLabel.TextColor3 = key and Theme.Text or Theme.TextDim
			keyStroke.Color = Theme.Stroke
			keyBox.BackgroundColor3 = Theme.Field
		end
	end
	render()

	row.Activated:Connect(function()
		listening = not listening
		render()
	end)

	local conn = UserInputService.InputBegan:Connect(function(input)
		if not listening then return end
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local kc = input.KeyCode
		if kc == Enum.KeyCode.Escape then
			listening = false
			render()
			return
		end
		if kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete then
			key = nil
			listening = false
			render()
			fire(opts.Callback, nil)
			return
		end
		key = kc
		listening = false
		render()
		fire(opts.Callback, key)
	end)
	tab._window:_track(conn)

	local obj = {}
	function obj:Set(keyCode)
		key = keyCode
		listening = false
		render()
	end
	function obj:Get()
		return key
	end
	function obj:Destroy()
		pcall(function()
			conn:Disconnect()
		end)
		row:Destroy()
	end
	return obj
end

--==============================================================================
-- Element: Label / Divider / Paragraph
--==============================================================================

local function createLabel(tab, opts)
	if type(opts) == "string" then
		opts = { Text = opts }
	end
	opts = opts or {}
	local rw = tab._rowWidth
	local row = newRow(tab, 32, "Label", opts.Background or Theme.Row)
	tab._window:_attachTooltip(row, opts.Tooltip or opts.Tip)
	local x = 12
	local iconImg = nil
	if opts.Icon then
		iconImg = iconImage(row, opts.Icon, 1, nil)
		iconImg.AnchorPoint = Vector2.new(0, 0.5)
		iconImg.Position = UDim2.fromOffset(10, 16)
		x = 32
	end
	local label = textLabel(row, {
		Name = "Text",
		Text = tostring(opts.Text or ""),
		Font = opts.Bold and FontSansBold or FontSans,
		TextSize = tonumber(opts.TextSize) or 14,
		TextColor3 = opts.Color or Theme.Text,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(x, 16),
		Size = UDim2.new(0, rw - x - 12, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local obj = {}
	function obj:SetText(text)
		label.Text = tostring(text or "")
	end
	function obj:Destroy()
		row:Destroy()
	end
	return obj
end

local function createDivider(tab)
	local holder = new("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, -28, 0, 13),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(tab),
	}, tab._page)
	local line = new("Frame", {
		Name = "Line",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromRGB(58, 58, 58),
		BorderSizePixel = 0,
	}, holder)
	local obj = {}
	function obj:Destroy()
		holder:Destroy()
	end
	return obj
end

local function measureWrapped(text, size, font, width)
	local h = 0
	pcall(function()
		local v = TextService:GetTextSize(text, size, font, Vector2.new(width, 10000))
		h = v.Y
	end)
	if h <= 0 then
		local charsPerLine = math.max(1, math.floor(width / math.max(1, size * 0.55)))
		local lines = math.ceil(math.max(1, #text) / charsPerLine)
		h = lines * math.ceil(size * 1.4)
	end
	return math.ceil(h)
end

local function createParagraph(tab, opts)
	if type(opts) == "string" then
		opts = { Content = opts }
	end
	opts = opts or {}
	local rw = tab._rowWidth
	local textWidth = rw - 24
	local bodySize = tonumber(opts.TextSize) or 13

	local row = new("Frame", {
		Name = "Paragraph",
		Size = UDim2.new(1, -28, 0, 40),
		BackgroundColor3 = opts.Background or Theme.Row,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(tab),
	}, tab._page)
	corner(row, 4)
	tab._window:_attachTooltip(row, opts.Tooltip or opts.Tip)

	local titleLabel = nil
	local titleText = opts.Title
	local bodyLabel = textLabel(row, {
		Name = "Content",
		Text = "",
		Font = FontSans,
		TextSize = bodySize,
		TextColor3 = opts.Color or Theme.TextMuted,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.new(1, -24, 0, 20),
	})

	local function layout()
		local y = 10
		if titleText and titleText ~= "" then
			if not titleLabel then
				titleLabel = textLabel(row, {
					Name = "Title",
					Font = FontSansBold,
					TextSize = 14,
					TextColor3 = Theme.Text,
					AnchorPoint = Vector2.new(0, 0),
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(1, -24, 0, 18),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
			end
			titleLabel.Visible = true
			titleLabel.Text = titleText
			titleLabel.Position = UDim2.fromOffset(12, y)
			y = y + 20
		elseif titleLabel then
			titleLabel.Visible = false
		end
		local body = bodyLabel.Text or ""
		local h = measureWrapped(body, bodySize, FontSans, textWidth)
		bodyLabel.Position = UDim2.fromOffset(12, y)
		bodyLabel.Size = UDim2.new(1, -24, 0, h + 2)
		row.Size = UDim2.new(1, -28, 0, y + h + 12)
	end

	bodyLabel.Text = tostring(opts.Content or opts.Text or "")
	layout()

	local obj = {}
	function obj:SetContent(text)
		bodyLabel.Text = tostring(text or "")
		layout()
	end
	function obj:SetText(text)
		bodyLabel.Text = tostring(text or "")
		layout()
	end
	function obj:SetTitle(text)
		titleText = text
		layout()
	end
	function obj:Destroy()
		row:Destroy()
	end
	return obj
end
--==============================================================================
-- Element: ColorPicker (HSV)
--==============================================================================

local PICKER_PRESETS = {
	Color3.fromRGB(60, 133, 39),   -- minecraft green
	Color3.fromRGB(146, 214, 110), -- lime
	Color3.fromRGB(79, 168, 216),  -- diamond
	Color3.fromRGB(88, 145, 214),  -- azure
	Color3.fromRGB(142, 79, 216),  -- purple
	Color3.fromRGB(216, 79, 142),  -- pink
	Color3.fromRGB(196, 54, 54),   -- red
	Color3.fromRGB(224, 110, 46),  -- orange
	Color3.fromRGB(224, 168, 46),  -- gold
	Color3.fromRGB(245, 230, 99),  -- yellow
	Color3.fromRGB(87, 199, 184),  -- cyan
	Color3.fromRGB(122, 90, 58),   -- brown
	Color3.fromRGB(242, 242, 242), -- white
	Color3.fromRGB(180, 180, 180), -- silver
	Color3.fromRGB(112, 112, 112), -- gray
	Color3.fromRGB(42, 42, 42),    -- charcoal
	Color3.fromRGB(17, 17, 17),    -- black
	Color3.fromRGB(46, 125, 50),   -- dark green
	Color3.fromRGB(30, 58, 138),   -- dark blue
	Color3.fromRGB(90, 30, 30),    -- maroon
}

local function createColorPicker(tab, opts)
	opts = opts or {}
	local rw = tab._rowWidth
	local PANEL_H = 108
	local color = opts.Default or Theme.Accent
	local h, s, v = color:ToHSV()

	local wrapper = new("Frame", {
		Name = "ColorPicker",
		Size = UDim2.new(1, -28, 0, 36),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		LayoutOrder = nextOrder(tab),
	}, tab._page)

	local header = new("TextButton", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = Theme.Row,
		AutoButtonColor = false,
		Selectable = false,
		Text = "",
		BorderSizePixel = 0,
	}, wrapper)
	corner(header, 4)
	makeHover(header, Theme.Row, Theme.RowHover, Theme.RowPress)
	tab._window:_attachTooltip(header, opts.Tooltip or opts.Tip)

	textLabel(header, {
		Name = "Label",
		Text = tostring(opts.Name or "Color"),
		Font = FontSansMedium,
		TextSize = 14,
		TextColor3 = Theme.Text,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(12, 18),
		Size = UDim2.new(0, rw - 108, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local swatch = new("Frame", {
		Name = "Swatch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -34, 0.5, 0),
		Size = UDim2.fromOffset(44, 22),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
	}, header)
	corner(swatch, 4)
	stroke(swatch, Theme.Border, 1)

	local chevron = iconImage(header, "chevron_down", 2, Theme.TextMuted)
	chevron.Name = "Chevron"
	chevron.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Position = UDim2.new(1, -10, 0.5, 0)
	chevron.Size = UDim2.fromOffset(20, 12)

	local listClip = new("Frame", {
		Name = "PanelClip",
		Position = UDim2.new(0, 0, 0, 40),
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
	}, wrapper)

	local panel = new("Frame", {
		Name = "Panel",
		Size = UDim2.new(1, 0, 0, PANEL_H),
		BackgroundColor3 = Theme.Field,
		BorderSizePixel = 0,
	}, listClip)
	corner(panel, 4)
	stroke(panel, Theme.Stroke, 1)

	-- Saturation / Value square -------------------------------------------------
	local sv = new("TextButton", {
		Name = "SV",
		AutoButtonColor = false,
		Selectable = false,
		Text = "",
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(150, 92),
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		BorderSizePixel = 0,
	}, panel)
	corner(sv, 2)

	local whiteOverlay = new("Frame", {
		Name = "White",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, sv)
	new("UIGradient", {
		Rotation = 0,
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, whiteOverlay)

	local blackOverlay = new("Frame", {
		Name = "Black",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
	}, sv)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.new(0, 0, 0)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
	}, blackOverlay)

	local cursor = new("Frame", {
		Name = "Cursor",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(s, 1 - v),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, sv)
	corner(cursor, 2)
	stroke(cursor, Color3.new(0, 0, 0), 1.5)

	-- Hue bar --------------------------------------------------------------------
	local hue = new("TextButton", {
		Name = "Hue",
		AutoButtonColor = false,
		Selectable = false,
		Text = "",
		Position = UDim2.fromOffset(166, 8),
		Size = UDim2.fromOffset(16, 92),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, panel)
	corner(hue, 3)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
			ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
			ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
			ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
			ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
			ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
		}),
	}, hue)

	local hueMarker = new("Frame", {
		Name = "HueMarker",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, h),
		Size = UDim2.fromOffset(24, 4),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, hue)
	corner(hueMarker, 2)
	stroke(hueMarker, Color3.new(0, 0, 0), 1)

	-- Hex + RGB inputs -----------------------------------------------------------
	local function styledBox(x, y, w, hgt, text)
		local box = new("TextBox", {
			Name = "Box",
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, hgt),
			BackgroundColor3 = Theme.Row,
			BorderSizePixel = 0,
			RichText = false,
			ClearTextOnFocus = false,
			Font = FontSansMedium,
			TextSize = 12,
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			Text = text or "",
		}, panel)
		corner(box, 3)
		local st = stroke(box, Theme.Stroke, 1)
		box.Focused:Connect(function()
			tween(st, 0.12, { Color = Theme.Accent })
		end)
		box.FocusLost:Connect(function()
			tween(st, 0.12, { Color = Theme.Stroke })
		end)
		return box
	end

	local hexBox = styledBox(194, 10, 100, 28, "#FFFFFF")

	local rgbBoxes = {}
	local captions = { "R", "G", "B" }
	for i = 1, 3 do
		local x = 194 + (i - 1) * 38
		textLabel(panel, {
			Name = "Cap" .. captions[i],
			Text = captions[i],
			Font = FontSansMedium,
			TextSize = 11,
			TextColor3 = Theme.TextDim,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromOffset(x, 42),
			Size = UDim2.fromOffset(34, 12),
		})
		rgbBoxes[i] = styledBox(x, 56, 34, 24, "0")
	end

	-- Presets --------------------------------------------------------------------
	local setFromRGB
	for i = 1, #PICKER_PRESETS do
		local col = PICKER_PRESETS[i]
		local colIndex = (i - 1) % 10
		local rowIndex = math.floor((i - 1) / 10)
		local sw = new("TextButton", {
			Name = "Preset" .. tostring(i),
			AutoButtonColor = false,
			Selectable = false,
			Text = "",
			Position = UDim2.fromOffset(322 + colIndex * 22, 10 + rowIndex * 22),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = col,
			BorderSizePixel = 0,
		}, panel)
		corner(sw, 3)
		local swStroke = stroke(sw, Theme.Border, 1)
		sw.MouseEnter:Connect(function()
			tween(swStroke, 0.1, { Color = Color3.fromRGB(255, 255, 255) })
		end)
		sw.MouseLeave:Connect(function()
			tween(swStroke, 0.1, { Color = Theme.Border })
		end)
		sw.Activated:Connect(function()
			setFromRGB(col, true)
		end)
	end

	local preview = new("Frame", {
		Name = "Preview",
		Position = UDim2.fromOffset(322, 60),
		Size = UDim2.fromOffset(220, 24),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
	}, panel)
	corner(preview, 3)
	stroke(preview, Theme.Border, 1)

	local function syncVisuals()
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		cursor.Position = UDim2.fromScale(clamp(s, 0, 1), clamp(1 - v, 0, 1))
		hueMarker.Position = UDim2.fromScale(0.5, clamp(h, 0, 1))
		swatch.BackgroundColor3 = color
		preview.BackgroundColor3 = color
		local r, g, b = round(color.R * 255), round(color.G * 255), round(color.B * 255)
		local focused = UserInputService:GetFocusedTextBox()
		if focused ~= hexBox then
			hexBox.Text = string.format("#%02X%02X%02X", r, g, b)
		end
		local vals = { r, g, b }
		for i = 1, 3 do
			if focused ~= rgbBoxes[i] then
				rgbBoxes[i].Text = tostring(vals[i])
			end
		end
	end

	setFromRGB = function(c, fireCallback)
		color = c
		local hh, ss, vv = c:ToHSV()
		if ss > 0.0001 then
			h = hh
		end
		s = ss
		v = vv
		syncVisuals()
		if fireCallback then
			fire(opts.Callback, color)
		end
	end

	-- Dragging -------------------------------------------------------------------
	local dragMode = nil
	local function updateFromPointer(mode, pos)
		if mode == "sv" then
			local ax, ay = sv.AbsolutePosition.X, sv.AbsolutePosition.Y
			local aw, ah = sv.AbsoluteSize.X, sv.AbsoluteSize.Y
			if aw <= 0 or ah <= 0 then return end
			s = clamp((pos.X - ax) / aw, 0, 1)
			v = 1 - clamp((pos.Y - ay) / ah, 0, 1)
		else
			local ay, ah = hue.AbsolutePosition.Y, hue.AbsoluteSize.Y
			if ah <= 0 then return end
			h = clamp((pos.Y - ay) / ah, 0, 1)
		end
		color = Color3.fromHSV(h, s, v)
		syncVisuals()
		fire(opts.Callback, color)
	end

	sv.InputBegan:Connect(function(input)
		if not isClickInput(input) then return end
		dragMode = "sv"
		updateFromPointer("sv", pointerPos(input))
	end)
	hue.InputBegan:Connect(function(input)
		if not isClickInput(input) then return end
		dragMode = "hue"
		updateFromPointer("hue", pointerPos(input))
	end)

	local window = tab._window
	window:_track(UserInputService.InputChanged:Connect(function(input)
		if not dragMode then return end
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
			updateFromPointer(dragMode, pointerPos(input))
		end
	end))
	window:_track(UserInputService.InputEnded:Connect(function(input)
		if dragMode and isClickInput(input) then
			dragMode = nil
		end
	end))

	-- Text inputs ----------------------------------------------------------------
	local function submitHex()
		local text = hexBox.Text
		local m = string.match(text, "^%s*#?(%x%x%x%x%x%x)%s*$")
		if m then
			local n = tonumber(m, 16)
			local r = math.floor(n / 65536) % 256
			local g = math.floor(n / 256) % 256
			local b = n % 256
			setFromRGB(Color3.fromRGB(r, g, b), true)
		else
			syncVisuals()
		end
	end
	hexBox.FocusLost:Connect(submitHex)

	local function submitRGB()
		local r = clamp(round(tonumber(rgbBoxes[1].Text) or round(color.R * 255)), 0, 255)
		local g = clamp(round(tonumber(rgbBoxes[2].Text) or round(color.G * 255)), 0, 255)
		local b = clamp(round(tonumber(rgbBoxes[3].Text) or round(color.B * 255)), 0, 255)
		setFromRGB(Color3.fromRGB(r, g, b), true)
	end
	for i = 1, 3 do
		rgbBoxes[i].FocusLost:Connect(submitRGB)
	end

	-- Open / close ---------------------------------------------------------------
	local isOpen = false
	local listTweens = {}
	local chevronTween
	local closeToken = 0

	local function cancelListTweens()
		for _, t in ipairs(listTweens) do cancel(t) end
		listTweens = {}
	end

	local function pickerOpen()
		if isOpen then return end
		isOpen = true
		closeToken = closeToken + 1
		cancelListTweens()
		listClip.Visible = true
		local t1 = tween(listClip, 0.22, { Size = UDim2.new(1, 0, 0, PANEL_H) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local t2 = tween(wrapper, 0.22, { Size = UDim2.new(1, -28, 0, 40 + PANEL_H) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		listTweens = { t1, t2 }
		cancel(chevronTween)
		chevronTween = tween(chevron, 0.2, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end

	local function pickerClose()
		if not isOpen then return end
		isOpen = false
		closeToken = closeToken + 1
		local token = closeToken
		cancelListTweens()
		local t1 = tween(listClip, 0.16, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local t2 = tween(wrapper, 0.16, { Size = UDim2.new(1, -28, 0, 36) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		listTweens = { t1, t2 }
		cancel(chevronTween)
		chevronTween = tween(chevron, 0.16, { Rotation = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.18, function()
			if not isOpen and closeToken == token then
				listClip.Visible = false
			end
		end)
	end

	header.Activated:Connect(function()
		if isOpen then
			pickerClose()
		else
			pickerOpen()
		end
	end)

	syncVisuals()

	local obj = {}
	function obj:Set(c)
		setFromRGB(c, false)
	end
	function obj:Get()
		return color
	end
	function obj:Open()
		pickerOpen()
	end
	function obj:Close()
		pickerClose()
	end
	function obj:Destroy()
		cancelListTweens()
		wrapper:Destroy()
	end
	return obj
end
--==============================================================================
-- Tab & Section objects
--==============================================================================

local Tab = {}
Tab.__index = Tab

local Section = {}
Section.__index = Section

function Tab:CreateSection(title, tip)
	local header = new("Frame", {
		Name = "Section",
		Size = UDim2.new(1, -28, 0, 40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(self),
		ClipsDescendants = false,
	}, self._page)
	local bar = new("Frame", {
		Name = "Bar",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(2, 25),
		Size = UDim2.fromOffset(4, 15),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
	}, header)
	corner(bar, 2)
	local label = newPixelText(header, tostring(title or "Section"), Theme.Text, 1)
	label.frame.AnchorPoint = Vector2.new(0, 0.5)
	label.frame.Position = UDim2.fromOffset(14, 25)
	self._window:_attachTooltip(header, tip)
	return setmetatable({ _tab = self, _header = header, _items = {} }, Section)
end

function Tab:CreateButton(opts) return createButton(self, opts) end
function Tab:CreateToggle(opts) return createToggle(self, opts) end
function Tab:CreateSlider(opts) return createSlider(self, opts) end
function Tab:CreateDropdown(opts) return createDropdown(self, opts) end
function Tab:CreateTextbox(opts) return createTextbox(self, opts) end
function Tab:CreateKeybind(opts) return createKeybind(self, opts) end
function Tab:CreateColorPicker(opts) return createColorPicker(self, opts) end
function Tab:CreateParagraph(opts) return createParagraph(self, opts) end
function Tab:CreateLabel(opts) return createLabel(self, opts) end
function Tab:CreateDivider() return createDivider(self) end

function Section:_add(obj)
	obj._section = self
	self._items[#self._items + 1] = obj
	return obj
end

function Section:CreateButton(opts) return self:_add(createButton(self._tab, opts)) end
function Section:CreateToggle(opts) return self:_add(createToggle(self._tab, opts)) end
function Section:CreateSlider(opts) return self:_add(createSlider(self._tab, opts)) end
function Section:CreateDropdown(opts) return self:_add(createDropdown(self._tab, opts)) end
function Section:CreateTextbox(opts) return self:_add(createTextbox(self._tab, opts)) end
function Section:CreateKeybind(opts) return self:_add(createKeybind(self._tab, opts)) end
function Section:CreateColorPicker(opts) return self:_add(createColorPicker(self._tab, opts)) end
function Section:CreateParagraph(opts) return self:_add(createParagraph(self._tab, opts)) end
function Section:CreateLabel(opts) return self:_add(createLabel(self._tab, opts)) end
function Section:CreateDivider() return self:_add(createDivider(self._tab)) end
function Section:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	for i = #self._items, 1, -1 do
		local obj = self._items[i]
		if type(obj) == "table" and type(obj.Destroy) == "function" then
			pcall(obj.Destroy, obj)
		end
	end
	self._items = {}
	if self._header then
		self._header:Destroy()
	end
end

--==============================================================================
-- GUI parent
--==============================================================================

local function resolveParent()
	if type(gethui) == "function" then
		local ok, res = pcall(gethui)
		if ok and res then
			return res
		end
	end
	local ok, cg = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and cg then
		return cg
	end
	return game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end

--==============================================================================
-- Window
--==============================================================================

function Library:CreateWindow(options)
	options = options or {}
	if type(options.Theme) == "table" then
		for k, v in pairs(options.Theme) do
			Theme[k] = v
		end
	end

	initAssets()

	local parent = resolveParent()
	local old = parent:FindFirstChild("MinecraftUI")
	if old and old:IsA("ScreenGui") then
		pcall(function()
			old:Destroy()
		end)
	end

	local W = tonumber(options.Width) or 760
	local H = tonumber(options.Height) or 480
	local TITLE_H = 44
	local SIDEBAR_W = 176
	local HEADER_H = 58
	local ROW_W = W - SIDEBAR_W - 28

	local window = {}
	window._conns = {}
	window._tabs = {}
	window._rowWidth = ROW_W
	window._title = tostring(options.Title or "MINECRAFT UI")
	window._visible = true

	function window:_track(conn)
		if conn then
			self._conns[#self._conns + 1] = conn
		end
		return conn
	end

	local gui = new("ScreenGui", {
		Name = "MinecraftUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 9999,
		Enabled = true,
	}, parent)
	window._gui = gui

	local root = new("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(400, 300),
		Size = UDim2.fromOffset(W, H),
		BackgroundColor3 = Theme.Bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui)
	corner(root, 6)
	stroke(root, Theme.Border, 1)
	local uiScale = new("UIScale", { Scale = 1 }, root)
	window._root = root

	--==========================================================================
	-- Responsive screen metrics
	--==========================================================================

	local function viewport()
		local ok, vs = pcall(function()
			local cam = workspace.CurrentCamera
			return cam and cam.ViewportSize
		end)
		if ok and vs and vs.X > 0 and vs.Y > 0 then
			return vs
		end
		local gs = gui.AbsoluteSize
		if gs and gs.X > 0 and gs.Y > 0 then
			return gs
		end
		return Vector2.new(800, 600)
	end

	local function screenMargin(vp)
		return math.min(12, vp.X * 0.03, vp.Y * 0.03)
	end

	-- Scale the whole design down just enough to fit the current viewport.
	local function fitScale(vp)
		local m = screenMargin(vp)
		local aw = math.max(1, vp.X - m * 2)
		local ah = math.max(1, vp.Y - m * 2)
		local s = math.min(1, aw / W, ah / H)
		if s <= 0 then s = 0.01 end
		return s
	end

	local function clampInside(x, y, absW, absH, vp)
		local m = screenMargin(vp)
		local maxX = math.max(m, vp.X - absW - m)
		local maxY = math.max(m, vp.Y - absH - m)
		return clamp(x, m, maxX), clamp(y, m, maxY)
	end

	--==========================================================================
	-- Title bar
	--==========================================================================

	local titlebar = new("TextButton", {
		Name = "TitleBar",
		AutoButtonColor = false,
		Selectable = false,
		Text = "",
		Size = UDim2.new(1, 0, 0, TITLE_H),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Theme.TitleBar,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, root)

	new("Frame", {
		Name = "TitleLine",
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Border,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, titlebar)

	local titleIcon = iconImage(titlebar, options.Icon or "iso_grass_block", 1, nil)
	titleIcon.AnchorPoint = Vector2.new(0, 0.5)
	titleIcon.Position = UDim2.fromOffset(10, TITLE_H / 2)
	titleIcon.ZIndex = 2

	local titlePx = newPixelText(titlebar, window._title, Theme.Text, 1)
	titlePx.frame.AnchorPoint = Vector2.new(0, 0.5)
	titlePx.frame.Position = UDim2.fromOffset(50, TITLE_H / 2)
	titlePx.frame.ZIndex = 2

	local subtitle = textLabel(titlebar, {
		Name = "Subtitle",
		Text = tostring(options.Subtitle or ""),
		Font = FontSans,
		TextSize = 12,
		TextColor3 = Theme.TextDim,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(50 + titlePx:GetWidth() + 10, TITLE_H / 2 + 1),
		Size = UDim2.new(0, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 2,
	})
	subtitle.Visible = options.Subtitle ~= nil and tostring(options.Subtitle) ~= ""

	local function titleButton(iconName, rightOffset, hoverBg)
		local btn = new("TextButton", {
			Name = "Btn_" .. iconName,
			AutoButtonColor = false,
			Selectable = false,
			Text = "",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, rightOffset, 0.5, 0),
			Size = UDim2.fromOffset(30, 28),
			BackgroundColor3 = hoverBg,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, titlebar)
		corner(btn, 4)
		local ic = iconImage(btn, iconName, 2, Theme.TextMuted)
		ic.AnchorPoint = Vector2.new(0.5, 0.5)
		ic.Position = UDim2.fromScale(0.5, 0.5)
		ic.ZIndex = 6
		local bgTween, colTween
		btn.MouseEnter:Connect(function()
			cancel(bgTween); cancel(colTween)
			bgTween = tween(btn, 0.12, { BackgroundTransparency = 0 })
			colTween = tween(ic, 0.12, { ImageColor3 = Theme.Text })
		end)
		btn.MouseLeave:Connect(function()
			cancel(bgTween); cancel(colTween)
			bgTween = tween(btn, 0.12, { BackgroundTransparency = 1 })
			colTween = tween(ic, 0.12, { ImageColor3 = Theme.TextMuted })
		end)
		return btn, ic
	end

	local closeBtn, closeIcon = titleButton("close", -8, Theme.Danger)
	local minBtn, minIcon = titleButton("minimize", -42, Color3.fromRGB(48, 48, 48))

	--==========================================================================
	-- Sidebar
	--==========================================================================

	local sidebar = new("Frame", {
		Name = "Sidebar",
		Position = UDim2.fromOffset(0, TITLE_H),
		Size = UDim2.new(0, SIDEBAR_W, 1, -TITLE_H),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
	}, root)

	new("Frame", {
		Name = "SideLine",
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = Theme.Border,
		BorderSizePixel = 0,
	}, sidebar)

	local FOOTER_H = 34
	local tabsScroll = new("ScrollingFrame", {
		Name = "Tabs",
		Position = UDim2.fromOffset(0, 8),
		Size = UDim2.new(1, 0, 1, -(8 + FOOTER_H)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollingEnabled = true,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		Active = true,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromRGB(78, 78, 78),
		ScrollBarImageTransparency = 0.35,
		ClipsDescendants = true,
	}, sidebar)
	local tabsLayout = new("UIListLayout", {
		Padding = UDim.new(0, 4),
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	}, tabsScroll)

	-- Keep the scrollable canvas in sync with every tab added to the sidebar.
	-- AbsoluteContentSize includes the ancestor UIScale, while CanvasSize is
	-- expressed in local (unscaled) offset units, so divide it back out.
	local function updateTabsCanvas()
		local scale = uiScale.Scale
		if type(scale) ~= "number" or scale <= 0 then
			scale = 1
		end
		local contentH = (tabsLayout.AbsoluteContentSize.Y or 0) / scale
		tabsScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(0, math.ceil(contentH + 8)))
	end
	window:_track(tabsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateTabsCanvas))
	updateTabsCanvas()

	local footer = new("Frame", {
		Name = "Footer",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, FOOTER_H),
		BackgroundColor3 = Theme.Sidebar,
		BorderSizePixel = 0,
	}, sidebar)
	new("Frame", {
		Name = "FooterLine",
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromRGB(44, 44, 44),
		BorderSizePixel = 0,
	}, footer)
	local footerLabel = textLabel(footer, {
		Name = "Hint",
		Text = "",
		Font = FontSans,
		TextSize = 12,
		TextColor3 = Theme.TextDim,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.fromOffset(8, 1),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	--==========================================================================
	-- Content area
	--==========================================================================

	local content = new("Frame", {
		Name = "Content",
		Position = UDim2.fromOffset(SIDEBAR_W, TITLE_H),
		Size = UDim2.new(1, -SIDEBAR_W, 1, -TITLE_H),
		BackgroundColor3 = Theme.Bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, root)

	local header = new("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, HEADER_H),
		BackgroundColor3 = Theme.Bg,
		BorderSizePixel = 0,
	}, content)

	local headerTitlePx = PixelText.new(header, "", { Scale = 2, Color = Theme.Text })
	headerTitlePx.frame.AnchorPoint = Vector2.new(0, 0.5)
	headerTitlePx.frame.Position = UDim2.fromOffset(18, HEADER_H / 2 + 1)

	local headerDesc = textLabel(header, {
		Name = "HeaderDesc",
		Text = "",
		Font = FontSans,
		TextSize = 13,
		TextColor3 = Theme.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -18, 0.5, 1),
		Size = UDim2.new(0, 260, 0, 18),
	})

	new("Frame", {
		Name = "HeaderLine",
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Color3.fromRGB(44, 44, 44),
		BorderSizePixel = 0,
	}, header)

	--==========================================================================
	-- Tabs
	--==========================================================================

	function window:SelectTab(tab)
		if not tab or self._activeTab == tab then return end
		local prev = self._activeTab
		if prev then
			cancel(prev._slideTween)
			prev._page.Visible = false
			prev._page.Position = UDim2.new(0, 0, 0, HEADER_H)
			prev:_setActive(false, true)
		end
		self._activeTab = tab
		tab:_setActive(true, true)
		tab._page.Visible = true
		tab._page.Position = UDim2.new(0, 16, 0, HEADER_H)
		cancel(tab._slideTween)
		tab._slideTween = tween(tab._page, 0.2, { Position = UDim2.new(0, 0, 0, HEADER_H) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		headerTitlePx:Set(tab._title, Theme.Text, 2)
		headerDesc.Text = tab._desc or ""
	end

	local pageCanvasUpdates = {}

	function window:CreateTab(opts)
		if type(opts) == "string" then
			opts = { Name = opts }
		end
		opts = opts or {}
		local name = tostring(opts.Name or ("Tab " .. tostring(#self._tabs + 1)))
		local tab = setmetatable({
			_window = self,
			_name = name,
			_title = tostring(opts.Title or string.upper(name)),
			_desc = tostring(opts.Description or opts.Desc or ""),
			_order = 0,
			_rowWidth = ROW_W,
			_isActive = false,
		}, Tab)

		local btn = new("TextButton", {
			Name = "Tab_" .. name,
			AutoButtonColor = false,
			Selectable = false,
			Text = "",
			Size = UDim2.new(1, -16, 0, 44),
			BackgroundColor3 = Theme.TabHover,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = #self._tabs + 1,
		}, tabsScroll)
		corner(btn, 4)

		local bar = new("Frame", {
			Name = "ActiveBar",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.fromOffset(3, 0),
			BackgroundColor3 = Theme.Accent,
			BorderSizePixel = 0,
			Visible = false,
		}, btn)
		corner(bar, 2)

		local icon = iconImage(btn, opts.Icon or "iso_grass_block", 1, nil)
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.fromOffset(10, 22)

		local label = textLabel(btn, {
			Name = "Label",
			Text = name,
			Font = FontSansMedium,
			TextSize = 15,
			TextColor3 = Color3.fromRGB(178, 178, 178),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromOffset(50, 22),
			Size = UDim2.new(0, SIDEBAR_W - 50 - 12, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})

		local page = new("ScrollingFrame", {
			Name = "Page_" .. name,
			Position = UDim2.new(0, 0, 0, HEADER_H),
			Size = UDim2.new(1, 0, 1, -HEADER_H),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.None,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollingEnabled = true,
			ElasticBehavior = Enum.ElasticBehavior.Never,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Accent,
			ScrollBarImageTransparency = 0.15,
			ClipsDescendants = true,
			Visible = false,
		}, content)
		local pageLayout = new("UIListLayout", {
			Padding = UDim.new(0, 6),
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}, page)
		new("Frame", {
			Name = "TopPad",
			Size = UDim2.new(1, -28, 0, 4),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = -1000000,
		}, page)
		new("Frame", {
			Name = "BottomPad",
			Size = UDim2.new(1, -28, 0, 10),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1000000,
		}, page)

		-- Manual canvas sizing is reliable with UIListLayout + UIScale on every
		-- client version (AutomaticCanvasSize can under-measure content when
		-- the window is scaled, which makes the page bounce back before the end).
		local function updatePageCanvas()
			local scale = uiScale.Scale
			if type(scale) ~= "number" or scale <= 0 then
				scale = 1
			end
			local contentH = (pageLayout.AbsoluteContentSize.Y or 0) / scale
			page.CanvasSize = UDim2.new(0, 0, 0, math.max(0, math.ceil(contentH + 4)))
		end
		pageCanvasUpdates[#pageCanvasUpdates + 1] = updatePageCanvas
		window:_track(pageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updatePageCanvas))
		updatePageCanvas()

		tab._page = page
		tab._button = btn
		self:_attachTooltip(btn, opts.Tooltip or opts.Tip)

		local hovered = false
		local bgTween, iconTween, labelTween, barTween

		local function renderBg(animate)
			local color, transp
			if tab._isActive then
				color = hovered and Color3.fromRGB(56, 56, 56) or Theme.TabActive
				transp = 0
			else
				color = Theme.TabHover
				transp = hovered and 0 or 1
			end
			cancel(bgTween)
			if animate then
				bgTween = tween(btn, 0.14, { BackgroundColor3 = color, BackgroundTransparency = transp })
			else
				btn.BackgroundColor3 = color
				btn.BackgroundTransparency = transp
			end
		end

		local function applyLook(animate)
			cancel(iconTween); cancel(labelTween)
			local icol = tab._isActive and 0 or 0.35
			if not IconAtlas then icol = 1 end
			local lcol = tab._isActive and Theme.Text or Color3.fromRGB(178, 178, 178)
			if animate then
				iconTween = tween(icon, 0.16, { ImageTransparency = icol })
				labelTween = tween(label, 0.16, { TextColor3 = lcol })
			else
				icon.ImageTransparency = icol
				label.TextColor3 = lcol
			end
			cancel(barTween)
			if tab._isActive then
				bar.Visible = true
				if animate then
					bar.Size = UDim2.fromOffset(3, 0)
					barTween = tween(bar, 0.24, { Size = UDim2.fromOffset(3, 22) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				else
					bar.Size = UDim2.fromOffset(3, 22)
				end
			else
				if animate then
					barTween = tween(bar, 0.14, { Size = UDim2.fromOffset(3, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
					barTween.Completed:Connect(function()
						if not tab._isActive then
							bar.Visible = false
						end
					end)
				else
					bar.Visible = false
					bar.Size = UDim2.fromOffset(3, 0)
				end
			end
		end

		function tab:_setActive(state, animate)
			tab._isActive = state and true or false
			renderBg(animate)
			applyLook(animate)
		end

		btn.MouseEnter:Connect(function()
			hovered = true
			renderBg(true)
		end)
		btn.MouseLeave:Connect(function()
			hovered = false
			renderBg(true)
		end)
		btn.Activated:Connect(function()
			window:SelectTab(tab)
		end)

		tab:_setActive(false, false)
		self._tabs[#self._tabs + 1] = tab
		if not self._activeTab then
			self:SelectTab(tab)
		end
		return tab
	end

	--==========================================================================
	-- Notifications
	--==========================================================================

	local notifContainer = new("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -14, 1, -14),
		Size = UDim2.new(0, 316, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 20,
	}, gui)
	new("UIListLayout", {
		Padding = UDim.new(0, 8),
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
	}, notifContainer)
	local notifScale = new("UIScale", { Scale = 1 }, notifContainer)

	-- Up to 4 notifications (4*74 + 3*8 = 320 px high, 316 px wide).
	local function updateNotifScale(vp)
		local aw = vp.X - 28
		local ah = vp.Y - 28
		local s = math.min(1, aw / 316, ah / 320)
		if s <= 0 then s = 0.01 end
		notifScale.Scale = s
	end
	updateNotifScale(viewport())

	local notifOrder = 0
	local activeNotifs = {}

	local function pruneNotifs()
		local live = {}
		for _, entry in ipairs(activeNotifs) do
			if entry.slot and entry.slot.Parent then
				live[#live + 1] = entry
			end
		end
		activeNotifs = live
	end

	function window:Notify(opts)
		if type(opts) == "string" then
			opts = { Content = opts }
		end
		opts = opts or {}

		local ntype = string.lower(tostring(opts.Type or "info"))
		local accent = Theme.Info
		local iconName = "book_normal"
		local defaultTitle = "Info"
		if ntype == "success" then
			accent = Theme.Accent
			iconName = "emerald"
			defaultTitle = "Success"
		elseif ntype == "warning" then
			accent = Theme.Warning
			iconName = "warning"
			defaultTitle = "Warning"
		elseif ntype == "error" then
			accent = Theme.Danger
			iconName = "fireball"
			defaultTitle = "Error"
		end
		if opts.Icon then
			iconName = tostring(opts.Icon)
		end
		local customGlyph = iconName == "warning" or iconName == "info" or iconName == "close"
			or iconName == "check" or iconName == "sliders" or iconName == "search" or iconName == "plus"
		local duration = tonumber(opts.Duration) or 4
		local sticky = duration <= 0
		updateNotifScale(viewport())

		notifOrder = notifOrder + 1
		local slot = new("Frame", {
			Name = "Notification",
			Size = UDim2.new(0, 316, 0, 74),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = notifOrder,
			ClipsDescendants = false,
		}, notifContainer)

		local card = new("Frame", {
			Name = "Card",
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 64, 0, 0),
			BackgroundColor3 = Theme.Notif,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		}, slot)
		corner(card, 5)
		stroke(card, Theme.Border, 1)

		new("Frame", {
			Name = "Accent",
			Size = UDim2.new(0, 4, 1, 0),
			BackgroundColor3 = accent,
			BorderSizePixel = 0,
		}, card)

		local ic = iconImage(card, iconName, customGlyph and 2 or 1, customGlyph and accent or nil)
		ic.AnchorPoint = Vector2.new(0.5, 0.5)
		ic.Position = UDim2.fromOffset(24, 24)
		ic.ZIndex = 2

		local titlePx = newPixelText(card, tostring(opts.Title or defaultTitle), Theme.Text, 1)
		titlePx.frame.AnchorPoint = Vector2.new(0, 0.5)
		titlePx.frame.Position = UDim2.fromOffset(44, 19)
		titlePx.frame.ZIndex = 2

		textLabel(card, {
			Name = "Content",
			Text = tostring(opts.Content or opts.Text or ""),
			Font = FontSans,
			TextSize = 13,
			TextColor3 = Theme.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			Position = UDim2.fromOffset(44, 29),
			Size = UDim2.new(0, 262, 0, 38),
			ClipsDescendants = true,
			ZIndex = 2,
		})

		local progress = new("Frame", {
			Name = "Progress",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 4, 1, 0),
			Size = UDim2.new(1, -4, 0, 2),
			BackgroundColor3 = accent,
			BorderSizePixel = 0,
		}, card)

		local closeN = new("TextButton", {
			Name = "Close",
			AutoButtonColor = false,
			Selectable = false,
			Text = "",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -4, 0, 4),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = Color3.fromRGB(196, 54, 54),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, card)
		corner(closeN, 4)
		local closeNI = iconImage(closeN, "close", 1, Theme.TextMuted)
		closeNI.AnchorPoint = Vector2.new(0.5, 0.5)
		closeNI.Position = UDim2.fromScale(0.5, 0.5)
		closeNI.ZIndex = 4
		local nbTween, ncTween
		closeN.MouseEnter:Connect(function()
			cancel(nbTween); cancel(ncTween)
			nbTween = tween(closeN, 0.1, { BackgroundTransparency = 0 })
			ncTween = tween(closeNI, 0.1, { ImageColor3 = Color3.new(1, 1, 1) })
		end)
		closeN.MouseLeave:Connect(function()
			cancel(nbTween); cancel(ncTween)
			nbTween = tween(closeN, 0.1, { BackgroundTransparency = 1 })
			ncTween = tween(closeNI, 0.1, { ImageColor3 = Theme.TextMuted })
		end)

		local closing = false
		local slideTween, progressTween, slotTween

		local function dismiss()
			if closing then return end
			closing = true
			cancel(slideTween)
			cancel(progressTween)
			cancel(slotTween)
			slotTween = tween(slot, 0.2, { Size = UDim2.new(0, 316, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
			tween(card, 0.2, { Position = UDim2.new(0, 64, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			slotTween.Completed:Connect(function()
				slot:Destroy()
			end)
		end

		slideTween = tween(card, 0.28, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		if not sticky then
			progressTween = tween(progress, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
			task.delay(duration, dismiss)
		end
		closeN.Activated:Connect(dismiss)

		pruneNotifs()
		while #activeNotifs >= 4 do
			local oldest = table.remove(activeNotifs, 1)
			if oldest and oldest.dismiss then
				oldest.dismiss()
			end
		end
		activeNotifs[#activeNotifs + 1] = { slot = slot, dismiss = dismiss }

		return {
			Dismiss = dismiss,
			Frame = card,
		}
	end

	--==========================================================================
	-- Minimize / restore / drag
	--==========================================================================

	--==========================================================================
	-- Tooltips (floating, follow the mouse, clamped to the viewport)
	--==========================================================================

	local tooltipFrame = new("Frame", {
		Name = "Tooltip",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(120, 26),
		BackgroundColor3 = Theme.Field,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 100,
		Active = false,
	}, gui)
	corner(tooltipFrame, 4)
	stroke(tooltipFrame, Theme.Stroke, 1)

	local tooltipLabel = textLabel(tooltipFrame, {
		Name = "Text",
		Font = FontSansMedium,
		TextSize = 12,
		TextColor3 = Theme.Text,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		ZIndex = 101,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local tooltipOwner = nil

	local function placeTooltip()
		local m = UserInputService:GetMouseLocation()
		local vp = viewport()
		local maxW = math.max(20, vp.X - 12)
		if tooltipFrame.Size.X.Offset > maxW then
			tooltipFrame.Size = UDim2.fromOffset(maxW, 26)
		end
		local w = tooltipFrame.Size.X.Offset
		local x = clamp(m.X + 14, 6, math.max(6, vp.X - w - 6))
		local y = clamp(m.Y - 10, 30, vp.Y - 6)
		tooltipFrame.Position = UDim2.fromOffset(x, y)
	end

	local function hideTooltip(owner)
		if owner and tooltipOwner ~= owner then return end
		tooltipOwner = nil
		tooltipFrame.Visible = false
	end

	function window:_attachTooltip(target, text)
		if not target or (type(text) ~= "string" and type(text) ~= "function") then return end
		local function show()
			if not window._visible or not gui.Enabled then return end
			local txt = type(text) == "function" and text() or text
			if type(txt) ~= "string" or txt == "" then return end
			local vp = viewport()
			local tw = math.ceil(measureText(txt, 12, FontSansMedium)) + 20
			tw = math.max(20, math.min(math.max(40, tw), vp.X - 12))
			tooltipOwner = target
			tooltipLabel.Text = txt
			tooltipFrame.Size = UDim2.fromOffset(tw, 26)
			tooltipFrame.Visible = true
			placeTooltip()
		end
		target.MouseEnter:Connect(show)
		target.MouseLeave:Connect(function()
			hideTooltip(target)
		end)
		target.InputBegan:Connect(function(input)
			if isClickInput(input) then
				hideTooltip(target)
			end
		end)
	end

	window:_track(UserInputService.InputChanged:Connect(function(input)
		if tooltipOwner and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			placeTooltip()
		end
	end))

	window:_attachTooltip(closeBtn, "Close")
	window:_attachTooltip(minBtn, function()
		return window._minimized and "Restore" or "Minimize"
	end)

	--==========================================================================
	-- Floating buttons
	--==========================================================================

	-- Screen-space action buttons (text in the pixel title font, a library
	-- icon, or both). Each button owns its styling, optional dragging, and
	-- callbacks, and stays clamped inside the viewport when the screen resizes.
	local floatingButtons = {}
	local floatingCount = 0

	function window:CreateFloatingButton(opts)
		if type(opts) == "string" then
			opts = { Text = opts }
		end
		opts = opts or {}

		local function toUDim2(value)
			if value == nil then return nil end
			if type(value) == "number" then
				return UDim2.fromOffset(value, value)
			end
			local okXY, x, y = pcall(function()
				return value.X, value.Y
			end)
			if okXY then
				if type(x) == "number" and type(y) == "number" then
					return UDim2.fromOffset(x, y)
				end
				if (type(x) == "table" or type(x) == "userdata")
					and (type(y) == "table" or type(y) == "userdata") then
					local okDim, xs, xo, ys, yo = pcall(function()
						return x.Scale, x.Offset, y.Scale, y.Offset
					end)
					if okDim and type(xs) == "number" and type(xo) == "number"
						and type(ys) == "number" and type(yo) == "number" then
						return value
					end
				end
			end
			if type(value) == "table" then
				if type(value[1]) == "number" and type(value[2]) == "number" then
					return UDim2.fromOffset(value[1], value[2])
				end
				if type(value.x) == "number" and type(value.y) == "number" then
					return UDim2.fromOffset(value.x, value.y)
				end
			end
			return nil
		end

		local function toVector2(value)
			if value == nil then return nil end
			local okXY, x, y = pcall(function()
				return value.X, value.Y
			end)
			if okXY and type(x) == "number" and type(y) == "number" then
				return Vector2.new(x, y)
			end
			if type(value) == "table" then
				if type(value[1]) == "number" and type(value[2]) == "number" then
					return Vector2.new(value[1], value[2])
				end
				if type(value.x) == "number" and type(value.y) == "number" then
					return Vector2.new(value.x, value.y)
				end
			end
			return nil
		end

		floatingCount = floatingCount + 1

		local text = opts.Text
		if text == nil then text = opts.Name end
		if text ~= nil and text ~= false then text = tostring(text) else text = nil end
		local icon = opts.Icon
		if icon ~= nil and icon ~= false and icon ~= "" then icon = tostring(icon) else icon = nil end
		if (not text or text == "") and not icon then
			text = "BUTTON"
		end

		local position = toUDim2(opts.Position) or UDim2.fromOffset(24, 96)
		local anchorPoint = toVector2(opts.AnchorPoint) or Vector2.new(0, 0)

		local fixedW, fixedH = nil, nil
		if opts.Size ~= nil and opts.Size ~= "auto" then
			local sizeValue = toUDim2(opts.Size)
			if sizeValue then
				fixedW, fixedH = sizeValue.X, sizeValue.Y
			end
		end
		if opts.Width ~= nil then
			local w = tonumber(opts.Width)
			if w then fixedW = UDim.new(0, math.max(1, w)) end
		end
		if opts.Height ~= nil then
			local h = tonumber(opts.Height)
			if h then fixedH = UDim.new(0, math.max(1, h)) end
		end

		local padX = math.max(0, tonumber(opts.PaddingX or opts.Padding) or 12)
		local padY = math.max(0, tonumber(opts.PaddingY or opts.Padding) or 12)
		local gap = math.max(0, tonumber(opts.Gap or opts.Spacing) or 8)
		local textScaleOpt = tonumber(opts.TextScale or opts.FontScale)
		if textScaleOpt and textScaleOpt <= 0 then textScaleOpt = nil end
		local iconScaleOpt = tonumber(opts.IconScale)
		if iconScaleOpt and iconScaleOpt <= 0 then iconScaleOpt = nil end

		local marginOpt = tonumber(opts.EdgeMargin or opts.Margin)
		local baseTransparency = clamp(tonumber(opts.BackgroundTransparency or opts.Transparency) or 0, 0, 1)
		local enabled = not (opts.Disabled == true or opts.Enabled == false)
		local visible = opts.Visible ~= false
		local draggable = true
		if opts.Draggable ~= nil then
			draggable = opts.Draggable and true or false
		elseif opts.Movable ~= nil then
			draggable = opts.Movable and true or false
		end

		-- Style palette: "default" (dark card), "primary" (green accent) or
		-- "danger" (red). Custom colors override the chosen preset.
		local styleName = string.lower(tostring(opts.Style or opts.Variant or "default"))
		local baseColor, hoverColor, pressColor
		if styleName == "primary" or styleName == "accent" or styleName == "success" then
			baseColor = Theme.Accent
			hoverColor = Theme.AccentHover
			pressColor = Theme.AccentPress
		elseif styleName == "danger" or styleName == "error" then
			baseColor = Theme.Danger
			hoverColor = Theme.Danger:Lerp(Color3.new(1, 1, 1), 0.14)
			pressColor = Theme.Danger:Lerp(Color3.new(0, 0, 0), 0.24)
		else
			baseColor = Theme.Row
			hoverColor = Theme.RowHover
			pressColor = Theme.RowPress
		end
		local customBg = opts.BackgroundColor or opts.Color
		if customBg then
			baseColor = customBg
			hoverColor = customBg:Lerp(Color3.new(1, 1, 1), 0.12)
			pressColor = customBg:Lerp(Color3.new(0, 0, 0), 0.18)
		end
		hoverColor = opts.HoverColor or opts.HoverBackgroundColor or hoverColor
		pressColor = opts.PressColor or opts.PressedColor or pressColor
		local textColor = opts.TextColor or Theme.Text
		local iconColor = opts.IconColor
		local borderColor = opts.BorderColor or opts.StrokeColor or Theme.Border
		local radius = math.max(0, tonumber(opts.CornerRadius or opts.Radius) or 6)

		local callback = opts.Callback or opts.OnClick or opts.OnPressed
		local rightClickCallback = opts.OnRightClick or opts.OnSecondaryClick or opts.RightClick
		local dragStartCb = opts.OnDragStart
		local movedCb = opts.OnMoved or opts.OnMove
		local dragEndCb = opts.OnDragEnd
		local tooltipText = opts.Tooltip or opts.Tip

		local instanceName = opts.Id or opts.InstanceName
		if instanceName == nil or tostring(instanceName) == "" then
			instanceName = "FloatingButton_" .. tostring(floatingCount)
		end

		local frame = new("TextButton", {
			Name = tostring(instanceName),
			AutoButtonColor = false,
			Selectable = false,
			Text = "",
			AnchorPoint = anchorPoint,
			Position = position,
			Size = UDim2.fromOffset(48, 48),
			BackgroundColor3 = baseColor,
			BackgroundTransparency = baseTransparency,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = visible,
			ZIndex = 60,
		}, gui)
		corner(frame, radius)
		local strokeObj = stroke(frame, borderColor, 1)

		local flash = new("Frame", {
			Name = "Flash",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, frame)
		corner(flash, radius)

		local textObj = nil
		local iconObj = nil
		local iconBaseTransparency = IconAtlas and 0 or 1
		local hovered = false
		local pressed = false
		local dragState = nil
		local suppressClick = false
		local destroyed = false
		local conns = {}
		local bgTween, flashTween = nil, nil

		local obj = { Frame = frame }

		local function edgeMargin(vp)
			if marginOpt ~= nil then
				return math.max(0, marginOpt)
			end
			return screenMargin(vp)
		end

		local function currentTextColor()
			return enabled and textColor or Theme.TextDim
		end

		local function boxPosition()
			local vp = viewport()
			local sz = frame.Size
			local w = sz.X.Scale * vp.X + sz.X.Offset
			local h = sz.Y.Scale * vp.Y + sz.Y.Offset
			local pos = frame.Position
			local ap = frame.AnchorPoint
			local x = pos.X.Scale * vp.X + pos.X.Offset - ap.X * w
			local y = pos.Y.Scale * vp.Y + pos.Y.Offset - ap.Y * h
			return x, y, w, h, vp
		end

		local function applyLook(animate, time)
			if destroyed then return end
			local color = baseColor
			if enabled then
				if pressed then
					color = pressColor
				elseif hovered then
					color = hoverColor
				end
			end
			local transparency = baseTransparency
			if not enabled then
				transparency = clamp(baseTransparency + 0.48, 0, 1)
			end
			cancel(bgTween)
			if animate then
				bgTween = tween(frame, time or 0.12, {
					BackgroundColor3 = color,
					BackgroundTransparency = transparency,
				})
			else
				frame.BackgroundColor3 = color
				frame.BackgroundTransparency = transparency
			end
			strokeObj.Transparency = enabled and 0 or 0.55
		end

		local function flashClick()
			cancel(flashTween)
			flash.BackgroundTransparency = 0.82
			flashTween = tween(flash, 0.32, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end

		local function layout()
			if destroyed then return end
			local vp = viewport()
			local hasText = type(text) == "string" and #text > 0
			local hasIcon = type(icon) == "string" and #icon > 0

			local baseW, baseH = 0, 0
			if hasText then
				if not textObj then
					textObj = newPixelText(frame, "", currentTextColor(), 1)
					textObj.frame.Name = "Label"
					textObj.frame.AnchorPoint = Vector2.new(0, 0.5)
					textObj.frame.ZIndex = 2
				end
				textObj.frame.Visible = true
				textObj:Set(text, currentTextColor(), 1)
				baseW = math.max(1, textObj:GetWidth())
				baseH = math.max(1, textObj.frame.Size.Y.Offset)
			elseif textObj then
				textObj.frame.Visible = false
			end

			local idef = nil
			if hasIcon then
				idef = ICONS[icon] or ICONS["iso_grass_block"] or { x = 0, y = 0, w = 16, h = 16 }
			end

			local ts = textScaleOpt or 2
			local is = iconScaleOpt or (idef and (idef.w >= 24 and 1 or 2)) or 1
			local fixedWidth = fixedW and math.max(1, fixedW.Scale * vp.X + fixedW.Offset) or nil
			local fixedHeight = fixedH and math.max(1, fixedH.Scale * vp.Y + fixedH.Offset) or nil
			local availW = fixedWidth and math.max(1, fixedWidth - padX * 2) or nil
			local availH = fixedHeight and math.max(1, fixedHeight - padY * 2) or nil

			if hasText and hasIcon then
				local function contentAt(tScale, iScale)
					local iw, ih = idef.w * iScale, idef.h * iScale
					local tw, th = baseW * tScale, baseH * tScale
					return iw + gap + tw, math.max(ih, th)
				end
				if not textScaleOpt and not iconScaleOpt then
					local naturalW, naturalH = contentAt(ts, is)
					local fit = math.huge
					if availW then fit = math.min(fit, availW / naturalW) end
					if availH then fit = math.min(fit, availH / naturalH) end
					if fit < math.huge then
						fit = clamp(fit, 0.25, 4)
						ts = clamp(ts * fit, 0.5, 4)
						is = clamp(is * fit, 0.25, 4)
					end
				elseif textScaleOpt and not iconScaleOpt then
					local maxH = availH and (availH / idef.h) or math.huge
					local maxW = availW and ((availW - baseW * ts - gap) / idef.w) or math.huge
					local fit = math.min(maxH, maxW)
					if fit < math.huge then
						is = clamp(fit, 0.25, 4)
					end
				elseif iconScaleOpt and not textScaleOpt then
					local maxH = availH and (availH / baseH) or math.huge
					local maxW = availW and ((availW - idef.w * is - gap) / baseW) or math.huge
					local fit = math.min(maxH, maxW)
					if fit < math.huge then
						ts = clamp(fit, 0.5, 4)
					end
				end
			elseif hasText then
				if not textScaleOpt then
					local fit = math.huge
					if availW then fit = math.min(fit, availW / baseW) end
					if availH then fit = math.min(fit, availH / baseH) end
					if fit < math.huge then
						ts = clamp(fit, 0.5, 4)
					end
				end
			elseif hasIcon then
				if not iconScaleOpt then
					local fit = math.huge
					if availW then fit = math.min(fit, availW / idef.w) end
					if availH then fit = math.min(fit, availH / idef.h) end
					if fit < math.huge then
						is = clamp(fit, 0.25, 4)
					end
				end
			end

			local iconW, iconH = 0, 0
			if hasIcon then
				if not iconObj then
					iconObj = iconImage(frame, icon, 1, iconColor)
					iconObj.Name = "Icon"
					iconObj.ZIndex = 2
				end
				iconObj.Visible = true
				setIcon(iconObj, icon, is, iconColor)
				iconObj.AnchorPoint = Vector2.new(0.5, 0.5)
				iconObj.ImageTransparency = enabled and iconBaseTransparency or math.min(1, iconBaseTransparency + 0.55)
				iconW, iconH = idef.w * is, idef.h * is
			elseif iconObj then
				iconObj.Visible = false
			end

			local textW, textH = 0, 0
			if hasText then
				textObj:Set(text, currentTextColor(), ts)
				textObj.frame.Visible = true
				textW = math.max(1, textObj.frame.Size.X.Offset)
				textH = math.max(1, textObj.frame.Size.Y.Offset)
			end

			local contentW = iconW + (hasText and hasIcon and gap or 0) + textW
			local contentH = math.max(iconH, textH)
			local bw = fixedWidth or math.max(1, contentW + padX * 2)
			local bh = fixedHeight or math.max(1, contentH + padY * 2)
			local xDim = fixedW or UDim.new(0, bw)
			local yDim = fixedH or UDim.new(0, bh)
			frame.Size = UDim2.new(xDim.Scale, xDim.Offset, yDim.Scale, yDim.Offset)

			local startX = (bw - contentW) / 2
			local midY = bh / 2
			if hasIcon and iconObj then
				iconObj.Position = UDim2.fromOffset(startX + iconW / 2, midY)
			end
			if hasText and textObj then
				local tx = startX + (hasIcon and (iconW + gap) or 0)
				textObj.frame.AnchorPoint = Vector2.new(0, 0.5)
				textObj.frame.Position = UDim2.fromOffset(tx, midY)
			end
		end

		local function clampToViewport()
			if destroyed then return end
			local x, y, w, h, vp = boxPosition()
			local m = edgeMargin(vp)
			local maxX = math.max(m, vp.X - w - m)
			local maxY = math.max(m, vp.Y - h - m)
			local nx = clamp(x, m, maxX)
			local ny = clamp(y, m, maxY)
			if nx ~= x or ny ~= y then
				frame.AnchorPoint = Vector2.new(0, 0)
				frame.Position = UDim2.fromOffset(nx, ny)
			end
		end

		local function reflow()
			if destroyed then return end
			layout()
			clampToViewport()
		end
		local entry = { reflow = reflow }
		floatingButtons[#floatingButtons + 1] = entry

		local function stopDragState(fireEnd)
			local st = dragState
			if not st then
				pressed = false
				return
			end
			dragState = nil
			pressed = false
			if st.started and fireEnd ~= false then
				fire(dragEndCb, obj, frame.Position)
			end
		end

		local function releaseInput(input)
			local st = dragState
			if not st then
				if pressed then
					pressed = false
					if enabled then applyLook(true, 0.14) end
				end
				return
			end
			if input then
				local t = input.UserInputType
				if st.kind == "touch" then
					if t ~= Enum.UserInputType.Touch then return end
					if st.touchId ~= nil and input.TouchId ~= st.touchId then return end
				elseif st.kind == "mouse" then
					if t ~= Enum.UserInputType.MouseButton1 then return end
				end
			end
			local wasStarted = st.started
			dragState = nil
			pressed = false
			if enabled then applyLook(true, 0.14) end
			if wasStarted then
				fire(dragEndCb, obj, frame.Position)
			end
		end

		local function bind(signal, fn)
			local c = signal:Connect(fn)
			conns[#conns + 1] = c
			window:_track(c)
			return c
		end

		bind(frame.MouseEnter, function()
			hovered = true
			if enabled then applyLook(true, 0.12) end
		end)
		bind(frame.MouseLeave, function()
			hovered = false
			if enabled then applyLook(true, 0.12) end
		end)

		bind(frame.InputBegan, function(input)
			if not enabled or not isClickInput(input) then return end
			suppressClick = false
			pressed = true
			applyLook(true, 0.05)
			local m = pointerPos(input)
			local x0, y0 = boxPosition()
			dragState = {
				kind = input.UserInputType == Enum.UserInputType.Touch and "touch" or "mouse",
				touchId = input.UserInputType == Enum.UserInputType.Touch and input.TouchId or nil,
				canDrag = draggable and m ~= nil,
				started = false,
				startX = m and m.X or 0,
				startY = m and m.Y or 0,
				topLeftX = x0,
				topLeftY = y0,
			}
		end)

		bind(frame.InputEnded, releaseInput)
		bind(UserInputService.InputEnded, releaseInput)

		bind(UserInputService.InputChanged, function(input)
			local st = dragState
			if not st or not st.canDrag or not enabled or not draggable then return end
			local t = input.UserInputType
			if st.kind == "touch" then
				if t ~= Enum.UserInputType.Touch then return end
				if st.touchId ~= nil and input.TouchId ~= st.touchId then return end
			elseif st.kind == "mouse" then
				if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.MouseButton1 then return end
			else
				return
			end
			local m = pointerPos(input)
			if not m then return end
			local dx = m.X - st.startX
			local dy = m.Y - st.startY
			if not st.started then
				if (dx * dx + dy * dy) < 16 then return end
				st.started = true
				suppressClick = true
				frame.AnchorPoint = Vector2.new(0, 0)
				frame.Position = UDim2.fromOffset(st.topLeftX, st.topLeftY)
				fire(dragStartCb, obj, frame.Position)
				if destroyed or not dragState or not dragState.started then return end
			end
			local vp = viewport()
			local sz = frame.Size
			local bw = sz.X.Scale * vp.X + sz.X.Offset
			local bh = sz.Y.Scale * vp.Y + sz.Y.Offset
			local mrg = edgeMargin(vp)
			local nx = clamp(st.topLeftX + dx, mrg, math.max(mrg, vp.X - bw - mrg))
			local ny = clamp(st.topLeftY + dy, mrg, math.max(mrg, vp.Y - bh - mrg))
			frame.Position = UDim2.fromOffset(nx, ny)
			fire(movedCb, obj, frame.Position)
		end)

		bind(frame.Activated, function()
			if not enabled or destroyed then return end
			if suppressClick then
				suppressClick = false
				return
			end
			flashClick()
			fire(callback, obj)
		end)

		bind(frame.MouseButton2Click, function()
			if not enabled or destroyed or type(rightClickCallback) ~= "function" then return end
			flashClick()
			fire(rightClickCallback, obj)
		end)

		window:_attachTooltip(frame, tooltipText)

		function obj:SetText(value)
			if destroyed then return end
			if value == nil or value == false then
				text = nil
			else
				text = tostring(value)
			end
			reflow()
		end
		function obj:GetText()
			return text or ""
		end
		function obj:SetIcon(name)
			if destroyed then return end
			if name == nil or name == false or name == "" then
				icon = nil
			else
				icon = tostring(name)
			end
			reflow()
		end
		function obj:GetIcon()
			return icon
		end
		function obj:SetPosition(value, y)
			if destroyed then return end
			if type(value) == "number" and type(y) == "number" then
				value = UDim2.fromOffset(value, y)
			end
			local pos = toUDim2(value)
			if pos then
				frame.Position = pos
				clampToViewport()
			end
		end
		function obj:GetPosition()
			return frame.Position
		end
		function obj:GetAbsolutePosition()
			local x, y = boxPosition()
			return Vector2.new(x, y)
		end
		function obj:SetSize(value, height)
			if destroyed then return end
			if value == nil or value == "auto" then
				fixedW, fixedH = nil, nil
			elseif type(value) == "number" and type(height) == "number" then
				fixedW = UDim.new(0, math.max(1, value))
				fixedH = UDim.new(0, math.max(1, height))
			else
				local sizeValue = toUDim2(value)
				if sizeValue then
					fixedW, fixedH = sizeValue.X, sizeValue.Y
				end
			end
			reflow()
		end
		function obj:GetSize()
			return frame.Size
		end
		function obj:SetEnabled(value)
			if destroyed then return end
			value = value and true or false
			if enabled == value then return end
			enabled = value
			if not enabled then
				stopDragState(true)
				pressed = false
				suppressClick = false
			end
			applyLook(false)
			reflow()
		end
		function obj:GetEnabled()
			return enabled
		end
		function obj:SetVisible(value)
			if destroyed then return end
			visible = value and true or false
			frame.Visible = visible
			if not visible then
				hideTooltip(frame)
				stopDragState(false)
				pressed = false
				if enabled then applyLook(false) end
			end
		end
		function obj:GetVisible()
			return visible
		end
		function obj:SetDraggable(value)
			if destroyed then return end
			draggable = value and true or false
			if not draggable and dragState then
				dragState.canDrag = false
				if dragState.started then
					dragState.started = false
					fire(dragEndCb, obj, frame.Position)
				end
			end
		end
		obj.SetMovable = obj.SetDraggable
		function obj:GetDraggable()
			return draggable
		end
		obj.GetMovable = obj.GetDraggable
		function obj:SetCallback(fn)
			callback = fn
		end
		function obj:SetRightClickCallback(fn)
			rightClickCallback = fn
		end
		function obj:IsDragging()
			return dragState ~= nil and dragState.started == true
		end
		function obj:Flash()
			if not destroyed then flashClick() end
		end
		function obj:Destroy()
			if destroyed then return end
			destroyed = true
			stopDragState(false)
			hideTooltip(frame)
			for _, c in ipairs(conns) do
				pcall(function()
					c:Disconnect()
				end)
			end
			conns = {}
			pcall(function()
				frame:Destroy()
			end)
			for i = #floatingButtons, 1, -1 do
				if floatingButtons[i] == entry then
					table.remove(floatingButtons, i)
					break
				end
			end
		end

		reflow()
		applyLook(false)
		return obj
	end

	function window:AddFloatingButton(opts)
		return self:CreateFloatingButton(opts)
	end

	local winScale = 1
	local moved = false
	local minimized = false

	local function refreshCanvasSizes()
		pcall(updateTabsCanvas)
		for i = #pageCanvasUpdates, 1, -1 do
			local update = pageCanvasUpdates[i]
			if type(update) == "function" then
				pcall(update)
			end
		end
	end

	local function applyScale(animateIntro)
		local vp = viewport()
		local target = fitScale(vp)
		winScale = target
		if animateIntro then
			uiScale.Scale = target * 0.92
			local introTween = tween(uiScale, 0.26, { Scale = target }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			if introTween and introTween.Completed then
				introTween.Completed:Connect(refreshCanvasSizes)
			end
		else
			uiScale.Scale = target
		end
		updateNotifScale(vp)
		refreshCanvasSizes()
		-- Re-measure once more after the renderer applies the new UIScale so
		-- the canvases never end up shorter than the real content.
		task.defer(refreshCanvasSizes)
		for i = #floatingButtons, 1, -1 do
			local entry = floatingButtons[i]
			if entry and entry.reflow then
				pcall(entry.reflow)
			end
		end
		if not moved then
			root.Position = UDim2.fromOffset(vp.X / 2, vp.Y / 2)
		else
			local sz = root.Size
			local absW = sz.X.Offset * target
			local absH = sz.Y.Offset * target
			local cx = root.Position.X.Offset
			local cy = root.Position.Y.Offset
			local tlX, tlY = clampInside(cx - absW / 2, cy - absH / 2, absW, absH, vp)
			root.Position = UDim2.fromOffset(tlX + absW / 2, tlY + absH / 2)
		end
		if tooltipOwner and tooltipFrame.Visible then
			placeTooltip()
		end
	end

	applyScale(true)
	local cam = workspace.CurrentCamera
	if cam then
		window:_track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			applyScale(false)
		end))
	end

	local minSizeTween, minPosTween

	local dragging = false
	local dragKind = nil
	local dragTouchId = nil
	local lastPointer = nil
	local buttonPressed = false

	local function markButtonPressed(input)
		if isClickInput(input) then
			buttonPressed = true
		end
	end
	closeBtn.InputBegan:Connect(markButtonPressed)
	minBtn.InputBegan:Connect(markButtonPressed)

	local function stopDragging(input)
		if not dragging then return end
		if input then
			if dragKind == "touch" then
				if input.UserInputType ~= Enum.UserInputType.Touch then return end
				-- A second finger must not cancel or redirect the active drag.
				if dragTouchId ~= nil and input.TouchId ~= dragTouchId then return end
			elseif dragKind == "mouse" then
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
			end
		end
		dragging = false
		dragKind = nil
		dragTouchId = nil
		lastPointer = nil
	end

	titlebar.InputBegan:Connect(function(input)
		if not isClickInput(input) or dragging then return end
		local m = pointerPos(input)
		if not m then return end
		if buttonPressed or pointInGui(m, closeBtn) or pointInGui(m, minBtn) then return end

		-- Kill any minimize/restore tween so it cannot fight the drag.
		cancel(minSizeTween)
		cancel(minPosTween)

		dragging = true
		dragKind = input.UserInputType == Enum.UserInputType.Touch and "touch" or "mouse"
		dragTouchId = dragKind == "touch" and input.TouchId or nil
		lastPointer = Vector2.new(m.X, m.Y)
	end)

	titlebar.InputEnded:Connect(function(input)
		stopDragging(input)
	end)

	-- Apply an incremental pointer delta to the current window position.
	-- Positions are kept in root.Position offsets (GUI space), never mixed with
	-- AbsolutePosition, so GUI insets cannot push the window away.
	local function moveBy(dx, dy)
		if not dragging or not dx or not dy then return end
		if dx ~= dx or dy ~= dy then return end
		if dx == 0 and dy == 0 then return end

		local vp = viewport()
		-- Reject absurd deltas from broken input events.
		if math.abs(dx) > 100000 or math.abs(dy) > 100000 then return end

		local size = root.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then return end
		local mrg = screenMargin(vp)

		-- Window centre in Position offsets; convert to top-left for clamping.
		local curX = root.Position.X.Offset
		local curY = root.Position.Y.Offset
		local nx = curX - size.X / 2 + dx
		local ny = curY - size.Y / 2 + dy

		if minimized then
			-- Collapsed window: horizontal movement only, same row.
			local maxX = math.max(mrg, vp.X - size.X - mrg)
			nx = clamp(nx, mrg, maxX)
			ny = curY - size.Y / 2
		else
			nx, ny = clampInside(nx, ny, size.X, size.Y, vp)
		end

		moved = true
		root.Position = UDim2.fromOffset(nx + size.X / 2, ny + size.Y / 2)
	end

	window:_track(UserInputService.InputChanged:Connect(function(input)
		if not dragging or not dragKind then return end
		local t = input.UserInputType
		if dragKind == "touch" then
			-- Ignore mouse movement while a touch drag is active, otherwise
			-- mobile clients mix coordinate spaces and the window jumps away.
			if t ~= Enum.UserInputType.Touch then return end
			if dragTouchId ~= nil and input.TouchId ~= dragTouchId then return end
		elseif dragKind == "mouse" then
			if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.MouseButton1 then return end
		else
			return
		end

		local dx, dy
		local m = pointerPos(input)
		local delta = input.Delta
		local hasDelta = delta and type(delta.X) == "number" and type(delta.Y) == "number"

		if dragKind == "touch" and hasDelta then
			-- Touch Delta is already a relative delta and not tied to any
			-- coordinate space, so use it directly when the client provides it.
			dx = delta.X
			dy = delta.Y
			if m then
				lastPointer = Vector2.new(m.X, m.Y)
			elseif lastPointer then
				lastPointer = Vector2.new(lastPointer.X + delta.X, lastPointer.Y + delta.Y)
			end
		elseif m and lastPointer then
			dx = m.X - lastPointer.X
			dy = m.Y - lastPointer.Y
			lastPointer = Vector2.new(m.X, m.Y)
		end
		moveBy(dx, dy)
	end))

	window:_track(UserInputService.InputEnded:Connect(function(input)
		if isClickInput(input) then
			buttonPressed = false
			stopDragging(input)
		end
	end))

	function window:Minimize(state)
		if state == nil then
			state = not minimized
		end
		if state == minimized then return end
		minimized = state
		hideTooltip()
		cancel(minSizeTween)
		cancel(minPosTween)

		local vp = viewport()
		local absPos = root.AbsolutePosition
		local tlX, tlY = absPos.X, absPos.Y
		local targetW, targetH, targetIcon, targetTip

		if minimized then
			targetW = math.min(W, math.max(244, 50 + titlePx:GetWidth() + 84))
			targetH = TITLE_H
			targetIcon = "restore"
			targetTip = "Minimize"
			sidebar.Visible = false
			content.Visible = false
			subtitle.Visible = false
		else
			targetW, targetH = W, H
			targetIcon = "minimize"
			targetTip = "Restore"
			sidebar.Visible = true
			content.Visible = true
			subtitle.Visible = options.Subtitle ~= nil and tostring(options.Subtitle) ~= ""
		end

		local absW, absH = targetW * winScale, targetH * winScale
		tlX, tlY = clampInside(tlX, tlY, absW, absH, vp)
		local targetCenter = UDim2.fromOffset(tlX + absW / 2, tlY + absH / 2)
		local info = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		minSizeTween = TweenService:Create(root, info, { Size = UDim2.fromOffset(targetW, targetH) })
		minPosTween = TweenService:Create(root, info, { Position = targetCenter })
		minSizeTween:Play()
		minPosTween:Play()

		setIcon(minIcon, targetIcon, 2, Theme.TextMuted)
		if not IconAtlas then
			minIcon.ImageTransparency = 1
		end
		window._minimized = minimized
	end

	closeBtn.Activated:Connect(function()
		window:Destroy()
	end)
	minBtn.Activated:Connect(function()
		window:Minimize()
	end)

	--==========================================================================
	-- Visibility & toggle key
	--==========================================================================

	local toggleKey = options.ToggleKey
	if toggleKey == nil then
		toggleKey = Enum.KeyCode.RightShift
	elseif toggleKey == false then
		toggleKey = nil
	end
	window._toggleKey = toggleKey
	footerLabel.Text = "Toggle UI: " .. (toggleKey and toggleKey.Name or "Disabled")

	function window:SetVisible(v)
		v = v and true or false
		self._visible = v
		gui.Enabled = v
		if not v then
			hideTooltip()
		end
	end
	function window:Toggle()
		self:SetVisible(not self._visible)
	end

	window:_track(UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local k = window._toggleKey
		if k and input.KeyCode == k then
			if UserInputService:GetFocusedTextBox() ~= nil then return end
			window:SetVisible(not window._visible)
		end
	end))

	function window:Destroy()
		for _, c in ipairs(self._conns) do
			pcall(function()
				c:Disconnect()
			end)
		end
		self._conns = {}
		pcall(function()
			gui:Destroy()
		end)
		self._visible = false
	end

	return window
end

Library.Version = "1.0.0"
Library.Theme = Theme

return Library
