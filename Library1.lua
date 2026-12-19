local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TeleportService = game:GetService("TeleportService")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local ContentProvider = game:GetService("ContentProvider")

local player = Players.LocalPlayer

local font = Font.fromName("Montserrat", Enum.FontWeight.Medium)
local bold = Font.fromName("Montserrat", Enum.FontWeight.Bold)

local images = {
	logo = "rbxassetid://94183500055776",
	shadow = "rbxassetid://86309156142449",
	lines = "rbxassetid://80107649129149",
	search = "rbxassetid://107141800326237",
	play = "rbxassetid://109007929392717",
	join = "rbxassetid://100520895895916",
	star = "rbxassetid://110762622674616",
	auto = "rbxassetid://95781315648008",
	logs = "rbxassetid://96730353107354",
	copy = "rbxassetid://71072066170098",
	hide = "rbxassetid://122568052481046",
}

local function grey(value)
	return Color3.fromRGB(value, value, value)
end

local white = grey(255)
local blue, darkBlue = Color3.fromRGB(170, 206, 230), Color3.fromRGB(112, 146, 172)
local green = Color3.fromRGB(126, 190, 120)
local yellow = Color3.fromRGB(222, 188, 98)
local red = Color3.fromRGB(200, 96, 90)

local blueFade = ColorSequence.new(blue, darkBlue)
local greyFade = ColorSequence.new(grey(34), grey(24))
local offFade = ColorSequence.new(grey(20))
local logoFade = ColorSequence.new(blue, Color3.fromRGB(128, 164, 190))

local quick = TweenInfo.new(0.12, Enum.EasingStyle.Quad)
local smooth = TweenInfo.new(0.22, Enum.EasingStyle.Quint)

-- changelog tags. the short ones are what older changelogs use
local tags = {
	NEW = { "Added", green },
	ADD = { "Added", green },
	ADDED = { "Added", green },
	FIX = { "Fixed", yellow },
	FIXED = { "Fixed", yellow },
	CHANGE = { "Changed", blue },
	CHANGED = { "Changed", blue },
	REMOVE = { "Removed", red },
	REMOVED = { "Removed", red },
}

local toastColors = { Success = green, Warning = yellow, Error = red }

-- game grid
local columns = 5
local tileWidth, tileHeight = 104, 107
local stepX, stepY = 108, 114
local gridHeight = 343
local poolSize = columns * (math.ceil(gridHeight / stepY) + 1)

local env = (getgenv and getgenv()) or _G
local setClipboard = setclipboard or toclipboard

local function new(class, props)
	local object = Instance.new(class)
	local parent = props.Parent
	props.Parent = nil
	if object:IsA("GuiObject") then
		object.BorderSizePixel = 0
	end
	for name, value in props do
		object[name] = value
	end
	object.Parent = parent
	return object
end

local function tween(object, info, goal)
	local running = TweenService:Create(object, info, goal)
	running:Play()
	return running
end

local function outline(parent, color)
	return new("UIStroke", {
		Parent = parent,
		Color = color or grey(44),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Miter,
	})
end

local function frame(parent, props)
	props.Parent = parent
	if not props.BackgroundColor3 then
		props.BackgroundTransparency = 1
	end
	return new("Frame", props)
end

local function label(parent, props)
	props.Parent = parent
	props.BackgroundTransparency = 1
	props.FontFace = props.FontFace or font
	props.TextSize = props.TextSize or 11
	props.TextColor3 = props.TextColor3 or white
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return new("TextLabel", props)
end

local function button(parent, props)
	props.Parent = parent
	props.AutoButtonColor = false
	props.FontFace = props.FontFace or font
	props.TextSize = props.TextSize or 11
	props.Text = props.Text or ""
	if not props.BackgroundColor3 then
		props.BackgroundTransparency = 1
	end
	return new("TextButton", props)
end

local function image(parent, props)
	props.Parent = parent
	if not props.BackgroundColor3 then
		props.BackgroundTransparency = 1
	end
	return new("ImageLabel", props)
end

local function lines(parent, transparency)
	return image(parent, {
		Name = "Lines",
		Size = UDim2.fromScale(1, 1),
		Image = images.lines,
		ImageTransparency = transparency or 0.95,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(64, 64),
		ResampleMode = Enum.ResamplerMode.Pixelated,
	})
end

local function logo(parent, props)
	props.Name = "Logo"
	props.Image = images.logo
	props.ScaleType = Enum.ScaleType.Fit
	local object = image(parent, props)
	new("UIGradient", { Parent = object, Rotation = 90, Color = logoFade })
	return object
end

local function panel(parent, title, position, size)
	local holder = frame(parent, { Name = title, Position = position, Size = size, BackgroundColor3 = grey(17) })
	outline(holder, grey(38))
	local header = frame(holder, { Name = "Header", Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = grey(26) })
	frame(header, { Name = "Edge", Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = blue })
	label(header, { Name = "Title", Text = title, FontFace = bold, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.6, 0, 1, 0) })
	return holder, header
end

-- big buttons. style is "blue", "grey" or "off"
local function paintButton(object, style)
	object.UIGradient.Color = style == "blue" and blueFade or style == "off" and offFade or greyFade
	object.UIStroke.Color = style == "blue" and darkBlue or style == "off" and grey(32) or grey(50)
	object.Label.TextColor3 = style == "blue" and grey(16) or style == "off" and grey(90) or grey(235)
end

local function bigButton(parent, text, position, size, style)
	local object = button(parent, { Name = text, Position = position, Size = size, BackgroundColor3 = grey(235) })
	new("UIGradient", { Parent = object, Rotation = 90 })
	outline(object)
	label(object, { Name = "Label", Text = text, FontFace = bold, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
	paintButton(object, style or "grey")
	object.MouseEnter:Connect(function()
		tween(object, quick, { BackgroundColor3 = white })
	end)
	object.MouseLeave:Connect(function()
		tween(object, quick, { BackgroundColor3 = grey(235) })
	end)
	return object
end

local function link(parent, text, position, size)
	local object = button(parent, {
		Name = text,
		Text = text,
		Position = position,
		Size = size,
		TextColor3 = blue,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	object.MouseEnter:Connect(function()
		object.TextColor3 = white
	end)
	object.MouseLeave:Connect(function()
		object.TextColor3 = blue
	end)
	return object
end

local function textBox(parent, placeholder, position, size)
	local holder = frame(parent, { Name = "Box", Position = position, Size = size, BackgroundColor3 = grey(10) })
	local stroke = outline(holder)
	local box = new("TextBox", {
		Parent = holder,
		Name = "Input",
		Position = UDim2.fromOffset(9, 0),
		Size = UDim2.new(1, -18, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		FontFace = font,
		PlaceholderText = placeholder,
		PlaceholderColor3 = grey(100),
		Text = "",
		TextColor3 = grey(230),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	return box, stroke, holder
end

local function searchBox(parent, placeholder, position, size)
	local box, _, holder = textBox(parent, placeholder, position, size)
	box.Position = UDim2.fromOffset(25, 0)
	box.Size = UDim2.new(1, -30, 1, 0)
	image(holder, {
		Name = "Icon",
		Image = images.search,
		ImageColor3 = grey(110),
		Position = UDim2.fromOffset(8, 6),
		Size = UDim2.fromOffset(10, 10),
	})
	return box
end

-- the row of tabs next to the search bars
local function filterBar(parent, position, size, names, onPick)
	local bar = frame(parent, { Name = "Filter", Position = position, Size = size, BackgroundColor3 = grey(10) })
	outline(bar)
	local buttons = {}
	for _, name in names do
		local tab = button(bar, { Name = name, Text = name, TextSize = 10, BackgroundColor3 = grey(34) })
		frame(tab, { Name = "Underline", Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = blue })
		tab.Activated:Connect(function()
			onPick(name)
		end)
		buttons[name] = tab
	end

	return function(picked, skip)
		local width = 1 / (skip and #names - 1 or #names)
		local x = 0
		for _, name in names do
			local tab = buttons[name]
			local active = name == picked
			tab.Visible = name ~= skip
			tab.BackgroundTransparency = active and 0 or 1
			tab.FontFace = active and bold or font
			tab.TextColor3 = active and white or grey(130)
			tab.Underline.Visible = active
			if tab.Visible then
				tab.Position = UDim2.fromScale(x, 0)
				tab.Size = UDim2.fromScale(width, 1)
				x += width
			end
		end
	end
end

local function thumbnail(id)
	return "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
end

-- games without art get a grey umbrella instead
local function setIcon(object, id)
	object.Image = id and thumbnail(id) or images.logo
	object.ImageColor3 = id and white or grey(62)
end

local function mount(gui)
	local name = {}
	for i = 1, 14 do
		name[i] = string.char(math.random(97, 122))
	end
	gui.Name = table.concat(name)

	local protect = (syn and syn.protect_gui) or protect_gui or protectgui
	if protect then
		pcall(protect, gui)
	end
	local ok = pcall(function()
		gui.Parent = gethui and gethui() or game:GetService("CoreGui")
	end)
	if not ok then
		gui.Parent = player:WaitForChild("PlayerGui")
	end
end

-- files. every call is wrapped because some executors throw instead of returning nil
local function readFile(path)
	if not (readfile and isfile) then
		return nil
	end
	local ok, text = pcall(function()
		return isfile(path) and readfile(path) or nil
	end)
	return ok and text or nil
end

local function writeFile(path, text)
	if not writefile then
		return
	end
	local folder = path:match("^(.*)[/\\]")
	pcall(function()
		if folder and makefolder and isfolder and not isfolder(folder) then
			makefolder(folder)
		end
		writefile(path, text)
	end)
end

local function removeFile(path)
	pcall(function()
		if isfile(path) then
			delfile(path)
		end
	end)
end

local function timeLeft(expires)
	if not expires then
		return "Lifetime"
	end
	local seconds = expires - os.time()
	if seconds <= 0 then
		return "Expired"
	elseif seconds > 5 * 365 * 86400 then
		return "Lifetime"
	end
	local amount, unit = math.floor(seconds / 86400), "day"
	if amount < 1 then
		amount, unit = math.max(math.floor(seconds / 3600), 1), "hour"
	end
	return string.format("%d %s%s left", amount, unit, amount == 1 and "" or "s")
end

local defaults = {
	Title = "Umbrella",
	Invite = "discord.gg/umbrella",
	ToggleKey = Enum.KeyCode.RightShift,
	KeyGlobal = "script_key",
	KeyFile = "Umbrella/key.txt",
	SaveFile = "Umbrella/loader.json",
	Games = {},
	Changelog = {},
	Intro = true,
	IntroDuration = 2.4,
}

local Loader = {}
Loader.__index = Loader

function Loader.new(config)
	config = config or {}
	for name, value in defaults do
		if config[name] == nil then
			config[name] = value
		end
	end

	local old = rawget(_G, "UmbrellaLoader")
	if type(old) == "table" and old.Destroy then
		pcall(old.Destroy, old)
	end

	local self = setmetatable({
		config = config,
		offset = Vector2.zero,
		scale = 1,
		windows = {},
		tiles = {},
		games = {},
		shown = {},
		toasts = {},
		filter = "All",
		visible = false,
		dead = false,
		locked = config.KeySystem ~= nil,
		key = config.License,
		preferences = { AutoLoad = false, CloseAfterLoad = true, RememberKey = true },
	}, Loader)

	for _, preference in config.Preferences or {} do
		self.preferences[preference.Id] = preference.Default == true
	end

	self:_ReadSave()
	for i, info in config.Games do
		local game_ = {
			info = info,
			order = i,
			id = tostring(info.PlaceId or info.Name),
			search = info.Name:lower(),
			ready = info.Status == "Working",
			here = info.PlaceId == game.PlaceId,
		}
		self.games[i] = game_
		if game_.here then
			self.selected = game_
		end
	end
	self.selected = self.selected or self.games[1]

	self.gui = new("ScreenGui", {
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 100,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
	})
	self.toastGui = new("ScreenGui", {
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 101,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local holder = frame(self.toastGui, {
		Name = "Holder",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20),
		Size = UDim2.new(0, 260, 1, -40),
	})
	new("UIListLayout", {
		Parent = holder,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	})
	self.toastHolder = holder

	self:_BuildMain()
	self:_BuildLogs()
	self:_BuildLoading()
	if self.locked then
		self:_BuildKey()
	end
	self:_BuildMenu()
	self:_BuildDrag()

	mount(self.gui)
	mount(self.toastGui)

	-- dies with the gui, nothing to clean up here
	self.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		self:_Fit()
	end)
	self:_Fit()

	self.toggle = UserInputService.InputBegan:Connect(function(input, typing)
		if not typing and input.KeyCode == config.ToggleKey then
			self:Toggle()
		end
	end)

	_G.UmbrellaLoader = self

	self:_PaintSelected()
	self:_Refresh()

	task.spawn(function()
		local list = {}
		for _, id in images do
			list[#list + 1] = id
		end
		pcall(ContentProvider.PreloadAsync, ContentProvider, list)
	end)

	task.spawn(self._Start, self)
	return self
end

function Loader:_Start()
	if self.config.Intro then
		self:_Intro(self.locked and "key" or "main")
		if self.dead then
			return
		end
	end
	if not self.locked then
		self:_Open("main")
		self:_AutoLoad()
		return
	end

	self:_Open("key")
	local saved = env[self.config.KeyGlobal]
	if type(saved) ~= "string" or saved:gsub("%s", "") == "" then
		saved = readFile(self.config.KeyFile)
	end
	if saved and not self.dead then
		self.keyInput.Text = saved:gsub("%s", "")
		self:_SubmitKey(true)
	end
end

-- favourites, hidden games and so on. keyed by place id so renaming a game keeps them
function Loader:_ReadSave()
	local save
	local text = readFile(self.config.SaveFile)
	if text then
		local ok, data = pcall(HttpService.JSONDecode, HttpService, text)
		save = ok and type(data) == "table" and data or nil
	end
	save = save or {}
	for _, name in { "favourites", "hidden", "auto", "recent" } do
		if type(save[name]) ~= "table" then
			save[name] = {}
		end
	end
	self.save = save
end

function Loader:_WriteSave()
	local ok, text = pcall(HttpService.JSONEncode, HttpService, self.save)
	if ok then
		writeFile(self.config.SaveFile, text)
	end
end

----------------------------------------------------------------- windows

function Loader:_Window(name, width, height)
	local window = frame(self.gui, {
		Name = name,
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(width, height),
		BackgroundColor3 = grey(16),
		Visible = false,
	})
	new("UIScale", { Parent = window })
	image(window, {
		Name = "Shadow",
		Position = UDim2.fromOffset(-45, -45),
		Size = UDim2.new(1, 90, 1, 90),
		Image = images.shadow,
		ImageTransparency = 0.15,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(110, 110, 146, 146),
		ZIndex = -1,
	})
	outline(window, grey(50))
	lines(window)
	frame(window, { Name = "Accent", Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = blue })

	local handle = frame(window, { Name = "Handle", Active = true, Size = UDim2.new(1, 0, 0, 40) })
	handle.InputBegan:Connect(function(input)
		self:_BeginDrag(input)
	end)

	self.windows[name] = window
	return window
end

function Loader:_Title(window)
	logo(window, { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(18, 18) })
	label(window, {
		Name = "Title",
		Text = self.config.Title,
		TextSize = 12,
		FontFace = bold,
		Position = UDim2.fromOffset(38, 2),
		Size = UDim2.fromOffset(120, 38),
	})
end

function Loader:_Place(window)
	window.Position = UDim2.new(0.5, self.offset.X, 0.5, self.offset.Y)
end

-- shrinks everything on small screens and keeps the window from ending up outside
function Loader:_Fit()
	local screen = self.gui.AbsoluteSize
	if screen.X < 1 then
		return
	end
	self.scale = math.clamp(math.min((screen.X - 20) / 560, (screen.Y - 20) / 497), 0.5, 1)
	if self.current then
		self.current.UIScale.Scale = self.scale
		self.offset = self:_Clamp(self.offset)
		self:_Place(self.current)
	end
	self:_CloseMenu()
end

function Loader:_Clamp(offset)
	local space = (self.gui.AbsoluteSize - self.current.AbsoluteSize) / 2
	local x, y = math.max(space.X, 0), math.max(space.Y, 0)
	return Vector2.new(math.clamp(offset.X, -x, x), math.clamp(offset.Y, -y, y))
end

function Loader:_Pop(window)
	window.UIScale.Scale = self.scale * 0.96
	tween(window.UIScale, smooth, { Scale = self.scale })
end

function Loader:_Open(name, still)
	local window = self.windows[name]
	if self.current then
		self.current.Visible = false
	end
	self:_EndDrag(true)
	self:_CloseMenu()
	self.current = window
	self:_Place(window)
	window.Visible = true
	self:Show()
	if still then
		window.UIScale.Scale = self.scale
	else
		self:_Pop(window)
	end
end

------------------------------------------------------------------- drag

function Loader:_BuildDrag()
	local box = frame(self.gui, {
		Name = "Drag",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = grey(8),
		BackgroundTransparency = 0.45,
		Visible = false,
		ZIndex = 20,
	})
	outline(box, grey(70))
	lines(box, 0.9)
	for x = 0, 1 do
		for y = 0, 1 do
			local corner = Vector2.new(x, y)
			for _, size in { UDim2.fromOffset(22, 2), UDim2.fromOffset(2, 22) } do
				frame(box, { Name = "Corner", AnchorPoint = corner, Position = UDim2.fromScale(x, y), Size = size, BackgroundColor3 = blue })
			end
		end
	end
	logo(box, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -14), Size = UDim2.fromOffset(26, 26) })
	label(box, {
		Name = "Hint",
		Text = "Release to move",
		TextColor3 = grey(200),
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 14),
		Size = UDim2.fromOffset(160, 16),
	})
	local corner = frame(box, {
		Name = "Coords",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(0, -6),
		Size = UDim2.fromOffset(104, 20),
		BackgroundColor3 = grey(12),
	})
	outline(corner)
	frame(corner, { Name = "Edge", Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = blue })
	self.coords = label(corner, {
		RichText = true,
		TextSize = 10,
		TextColor3 = grey(230),
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
	})
	self.dragBox = box
end

function Loader:_MoveDrag(offset)
	self.dragTo = offset
	self.dragBox.Position = UDim2.new(0.5, offset.X, 0.5, offset.Y)
	local corner = (self.gui.AbsoluteSize - self.current.AbsoluteSize) / 2 + offset
	self.coords.Text = string.format(
		'<font color="#787878">X</font> %d   <font color="#787878">Y</font> %d',
		corner.X,
		corner.Y
	)
end

-- the window stays still while you drag, only the outline moves.
-- input is only listened to while the mouse is held
function Loader:_BeginDrag(input)
	local touch = input.UserInputType == Enum.UserInputType.Touch
	if self.dragging or not (touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
		return
	end
	self:_CloseMenu()

	local start, from = input.Position, self.offset
	local size = self.current.AbsoluteSize
	self.dragBox.Size = UDim2.fromOffset(size.X, size.Y)
	self:_MoveDrag(from)
	self.dragBox.Visible = true

	self.dragging = {
		UserInputService.InputChanged:Connect(function(moved)
			if moved == input or (not touch and moved.UserInputType == Enum.UserInputType.MouseMovement) then
				local delta = moved.Position - start
				self:_MoveDrag(self:_Clamp(from + Vector2.new(delta.X, delta.Y)))
			end
		end),
		UserInputService.InputEnded:Connect(function(ended)
			if ended == input or (not touch and ended.UserInputType == Enum.UserInputType.MouseButton1) then
				self:_EndDrag()
			end
		end),
	}
end

function Loader:_EndDrag(cancel)
	if not self.dragging then
		return
	end
	for _, connection in self.dragging do
		connection:Disconnect()
	end
	self.dragging = nil
	self.dragBox.Visible = false
	if not cancel and self.dragTo ~= self.offset then
		self.offset = self.dragTo
		tween(self.current, smooth, { Position = UDim2.new(0.5, self.offset.X, 0.5, self.offset.Y) })
	end
end

------------------------------------------------------------------- intro

-- rain falls on loops of plain tweens, so nothing runs per frame.
-- drops above the umbrella stop on it instead of reaching the floor
function Loader:_Rain(layer, centre, k)
	local screen = self.gui.AbsoluteSize
	local drops = {}
	local function drop(x, floor, delay)
		local length = math.random(14, 34)
		local line = frame(layer, {
			Name = "Drop",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromOffset(x, -4),
			Size = UDim2.fromOffset(1, length),
			BackgroundColor3 = blue,
			BackgroundTransparency = 1 - math.random(18, 50) / 100,
		})
		local time = math.random(55, 85) / 100 * floor / screen.Y
		tween(line, TweenInfo.new(time, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, delay), {
			Position = UDim2.fromOffset(x, floor),
		})
		drops[#drops + 1] = line
	end

	local count = math.clamp(math.floor(screen.X / 24), 20, 70)
	for i = 1, count do
		local x = (i - 0.5 + math.random(-40, 40) / 100) * screen.X / count
		if math.abs(x - centre.X) > 54 then
			drop(x, screen.Y + 40, math.random(0, 50) / 100)
		end
	end

	-- called once the umbrella is open
	local function shelter()
		for i = -3, 3 do
			local x = i * 13 + math.random(-3, 3)
			local roof = 34 * math.sqrt(math.max(1 - (x / 46) ^ 2, 0))
			drop(centre.X + x, centre.Y - roof + 2, math.random(0, 30) / 100)
		end
	end
	local function stop()
		for _, line in drops do
			tween(line, TweenInfo.new(0.25 * k), { BackgroundTransparency = 1 })
		end
	end
	return shelter, stop
end

-- a few drops thrown off the umbrella when it snaps open
function Loader:_Splash(layer, centre, k)
	for i = 1, 10 do
		local side = i <= 5 and -1 or 1
		local far = math.random(44, 84) * side
		local dot = frame(layer, {
			Name = "Splash",
			Position = UDim2.fromOffset(centre.X + side * math.random(14, 34), centre.Y - math.random(6, 24)),
			Size = UDim2.fromOffset(2, 2),
			BackgroundColor3 = blue,
		})
		tween(dot, TweenInfo.new(0.5 * k, Enum.EasingStyle.Quad), {
			Position = UDim2.fromOffset(centre.X + far, centre.Y + math.random(-34, 26)),
			BackgroundTransparency = 1,
		})
	end
end

-- the umbrella drops in and opens, then the box around it grows into the next window
function Loader:_Intro(nextWindow)
	local k = math.max(tonumber(self.config.IntroDuration) or defaults.IntroDuration, 0.6) / 2.4
	local screen = self.gui.AbsoluteSize
	local centre = Vector2.new(math.floor(screen.X / 2), math.floor(screen.Y / 2) - 30)
	local skipped = false

	local layer = button(self.gui, { Name = "Intro", Size = UDim2.fromScale(1, 1), BackgroundColor3 = grey(6), BackgroundTransparency = 1, ZIndex = 30 })
	layer.Activated:Connect(function()
		skipped = true
	end)
	local function rest(seconds)
		local finish = os.clock() + seconds * k
		while os.clock() < finish and not skipped and not self.dead do
			task.wait()
		end
	end

	self.intro = layer
	self.visible = true
	self.gui.Enabled = true

	tween(layer, TweenInfo.new(0.3 * k), { BackgroundTransparency = 0.08 })
	local shelter, stopRain = self:_Rain(layer, centre, k)

	local box = frame(layer, {
		Name = "Box",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = grey(16),
		BackgroundTransparency = 1,
		ZIndex = 2,
	})
	local edge = outline(box, grey(50))
	edge.Transparency = 1
	local marks = {}
	for x = 0, 1 do
		for y = 0, 1 do
			local corner = Vector2.new(x, y)
			for _, size in { UDim2.fromOffset(18, 2), UDim2.fromOffset(2, 18) } do
				marks[#marks + 1] = frame(box, { Name = "Corner", AnchorPoint = corner, Position = UDim2.fromScale(x, y), Size = size, BackgroundColor3 = blue })
				marks[#marks].BackgroundTransparency = 1
			end
		end
	end

	-- squeezed flat it looks like a closed umbrella
	local umbrella = logo(layer, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(centre.X, centre.Y - 150),
		Size = UDim2.fromOffset(11, 96),
		ImageTransparency = 1,
		ZIndex = 4,
	})
	umbrella.ScaleType = Enum.ScaleType.Stretch

	local title = frame(layer, {
		Name = "Title",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(centre.X, centre.Y + 62),
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 4,
	})
	local titleScale = new("UIScale", { Parent = title })
	new("UIListLayout", { Parent = title, FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder })
	local letters = {}
	for first, last in utf8.graphemes(self.config.Title) do
		local slot = frame(title, { Name = "Slot", LayoutOrder = first, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, ClipsDescendants = true })
		letters[#letters + 1] = label(slot, {
			Name = "Letter",
			Text = self.config.Title:sub(first, last),
			TextSize = 24,
			FontFace = bold,
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
		})
	end

	local here = self.selected and self.selected.here and self.selected.info.Name
	local note = label(layer, {
		Name = "Note",
		Text = here or self.config.Invite,
		TextColor3 = grey(140),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(centre.X, centre.Y + 89),
		Size = UDim2.fromOffset(300, 16),
		ZIndex = 4,
	})

	rest(0.25)
	if not skipped then
		tween(umbrella, TweenInfo.new(0.35 * k, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.fromOffset(centre.X, centre.Y),
			ImageTransparency = 0,
		})
	end
	rest(0.4)
	if not skipped then
		tween(umbrella, TweenInfo.new(0.4 * k, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(96, 96) })
		self:_Splash(layer, centre, k)
		shelter()
		tween(box, TweenInfo.new(0.5 * k, Enum.EasingStyle.Quint), { Size = UDim2.fromOffset(240, 200) })
		for _, mark in marks do
			tween(mark, TweenInfo.new(0.3 * k), { BackgroundTransparency = 0 })
		end
	end
	rest(0.2)
	for i, letter in letters do
		if not skipped then
			tween(letter, TweenInfo.new(0.4 * k, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, i * 0.03 * k), { Position = UDim2.new() })
		end
	end
	rest(0.4)
	if not skipped then
		tween(note, TweenInfo.new(0.3 * k), { TextTransparency = 0 })
	end
	rest(0.75)
	if self.dead then
		return
	end

	-- grow into the window. the logo and name land exactly where its top bar has them
	if skipped then
		k = math.min(k, 0.6)
	end
	local scale = self.scale
	local window = self.windows[nextWindow]
	local size = Vector2.new(window.Size.X.Offset, window.Size.Y.Offset) * scale
	local corner = (self.gui.AbsoluteSize - size) / 2
	local grow = TweenInfo.new(0.4 * k, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
	local width = title.AbsoluteSize.X / titleScale.Scale

	stopRain()
	for _, letter in letters do
		tween(letter, TweenInfo.new(0.1), { Position = UDim2.new() })
	end
	for _, mark in marks do
		tween(mark, TweenInfo.new(0.1), { BackgroundTransparency = 0 })
	end
	tween(note, TweenInfo.new(0.1), { TextTransparency = 1 })
	tween(edge, grow, { Transparency = 0 })
	tween(box, grow, { Size = UDim2.fromOffset(size.X, size.Y), BackgroundTransparency = 0 })
	tween(umbrella, grow, {
		Position = UDim2.fromOffset(corner.X + 21 * scale, corner.Y + 21 * scale),
		Size = UDim2.fromOffset(18 * scale, 18 * scale),
		ImageTransparency = 0,
	})
	tween(titleScale, grow, { Scale = scale / 2 })
	tween(title, grow, { Position = UDim2.fromOffset(corner.X + (38 + width / 4) * scale, corner.Y + 21 * scale) })
	task.wait(0.4 * k + 0.03)
	if self.dead then
		return
	end

	-- the real window is underneath now, fade the copy away
	self:_Open(nextWindow, true)
	umbrella.Visible, title.Visible = false, false
	local fade = TweenInfo.new(0.25)
	tween(layer, fade, { BackgroundTransparency = 1 })
	tween(box, fade, { BackgroundTransparency = 1 })
	tween(edge, fade, { Transparency = 1 })
	for _, mark in marks do
		tween(mark, fade, { BackgroundTransparency = 1 })
	end
	layer.Active, layer.Interactable = false, false
	self.intro = nil
	task.delay(0.3, layer.Destroy, layer)
end

-------------------------------------------------------------- games page

function Loader:_BuildMain()
	local window = self:_Window("main", 560, 497)
	self:_Title(window)

	local avatar = image(window, {
		Name = "Avatar",
		Position = UDim2.new(1, -33, 0, 10),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = grey(10),
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150",
	})
	outline(avatar)
	self.account = label(window, {
		Name = "Account",
		RichText = true,
		TextColor3 = grey(130),
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(1, -302, 0, 2),
		Size = UDim2.fromOffset(260, 40),
	})
	self:_PaintAccount()

	local home = frame(window, { Name = "Home", Position = UDim2.fromOffset(0, 43), Size = UDim2.new(1, 0, 1, -43) })
	self.home = home

	local top = frame(home, { Name = "Selected", Position = UDim2.fromOffset(9, 0), Size = UDim2.fromOffset(542, 66), BackgroundColor3 = grey(17) })
	outline(top, grey(38))
	frame(top, { Name = "Edge", Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = blue })
	self.topIcon = image(top, { Name = "Icon", Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = grey(10) })
	outline(self.topIcon)
	self.topName = label(top, {
		Name = "Title",
		TextSize = 14,
		FontFace = bold,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(70, 12),
		Size = UDim2.fromOffset(240, 20),
	})
	self.topStatus = label(top, { Name = "Status", TextSize = 10, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16) })
	self.topDate = label(top, { Name = "Date", TextSize = 10, TextColor3 = grey(130), AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), LayoutOrder = 1 })
	local info = frame(top, { Name = "Info", Position = UDim2.fromOffset(70, 34), Size = UDim2.fromOffset(240, 16) })
	new("UIListLayout", { Parent = info, FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) })
	self.topStatus.Parent = info
	self.topDate.Parent = info

	local logs = link(top, "Update logs", UDim2.new(1, -222, 0, 19), UDim2.fromOffset(70, 28))
	logs.TextSize = 10
	logs.Activated:Connect(function()
		self:_OpenLogs(self.selected)
	end)
	self.loadButton = bigButton(top, "Load", UDim2.new(1, -140, 0, 19), UDim2.fromOffset(128, 28), "blue")
	self.loadButton.Activated:Connect(function()
		self:Load()
	end)

	local search = searchBox(home, "Search " .. #self.games .. " games", UDim2.fromOffset(9, 74), UDim2.fromOffset(206, 22))
	search:GetPropertyChangedSignal("Text"):Connect(function()
		self.query = search.Text:lower()
		self:_Refresh(true)
	end)
	self.query = ""

	self.paintFilter = filterBar(
		home,
		UDim2.fromOffset(223, 74),
		UDim2.fromOffset(328, 22),
		{ "All", "Favourites", "Recent", "Updating", "Hidden" },
		function(name)
			self.filter = name
			self:_Refresh(true)
		end
	)

	local grid = new("ScrollingFrame", {
		Parent = home,
		Name = "Games",
		Position = UDim2.fromOffset(8, 103),
		Size = UDim2.fromOffset(545, gridHeight),
		BackgroundTransparency = 1,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = blue,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(),
	})
	self.grid = grid
	self.empty = label(home, {
		Name = "Empty",
		Text = "No games here",
		TextColor3 = grey(100),
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(9, 250),
		Size = UDim2.fromOffset(542, 20),
		Visible = false,
	})

	for i = 1, poolSize do
		self.tiles[i] = self:_BuildTile(grid)
	end
	grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		local row = math.max(math.floor(grid.CanvasPosition.Y / stepY), 0)
		if row ~= self.row then
			self:_PaintGrid()
		end
	end)
end

function Loader:_BuildTile(grid)
	local box = button(grid, { Name = "Game", Size = UDim2.fromOffset(tileWidth, tileHeight), BackgroundColor3 = grey(17), Visible = false })
	local tile = { box = box, stroke = outline(box, grey(38)) }

	tile.art = image(box, { Name = "Art", Size = UDim2.new(1, 0, 0, 70), BackgroundColor3 = grey(10), ScaleType = Enum.ScaleType.Crop })
	tile.blank = image(box, {
		Name = "Blank",
		Image = images.logo,
		ImageColor3 = grey(62),
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 35),
		Size = UDim2.fromOffset(26, 26),
	})
	tile.name = label(box, {
		Name = "Title",
		FontFace = bold,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(8, 73),
		Size = UDim2.new(1, -12, 0, 16),
	})
	tile.status = label(box, { Name = "Status", TextSize = 10, Position = UDim2.fromOffset(8, 88), Size = UDim2.new(1, -30, 0, 14) })
	tile.star = image(box, { Name = "Star", Image = images.star, ImageColor3 = yellow, Position = UDim2.new(1, -19, 0, 89), Size = UDim2.fromOffset(12, 12) })

	box.MouseEnter:Connect(function()
		tile.hover = true
		self:_PaintTile(tile)
	end)
	box.MouseLeave:Connect(function()
		tile.hover = false
		self:_PaintTile(tile)
	end)
	box.Activated:Connect(function()
		self:_Select(tile.game)
	end)
	box.MouseButton2Click:Connect(function()
		self:_OpenMenu(tile.game, UserInputService:GetMouseLocation())
	end)
	box.TouchLongPress:Connect(function(points, state)
		if state == Enum.UserInputState.Begin then
			self:_OpenMenu(tile.game, points[1] + GuiService:GetGuiInset())
		end
	end)
	return tile
end

function Loader:_PaintTile(tile)
	local entry = tile.game
	if not entry then
		return
	end
	local picked = entry == self.selected
	tile.box.BackgroundColor3 = picked and grey(28) or tile.hover and grey(24) or grey(17)
	tile.stroke.Color = picked and blue or tile.hover and grey(70) or grey(38)
	tile.name.TextColor3 = (picked or tile.hover) and white or grey(200)
end

-- only the rows you can see have tiles. scrolling moves the same ones around,
-- so 10 games and 500 games cost the same
function Loader:_PaintGrid()
	local row = math.max(math.floor(self.grid.CanvasPosition.Y / stepY), 0)
	self.row = row
	for i, tile in self.tiles do
		local index = row * columns + i
		local entry = self.shown[index]
		tile.game = entry
		tile.box.Visible = entry ~= nil
		if entry then
			local info = entry.info
			local x, y = (index - 1) % columns, (index - 1) // columns
			tile.box.Position = UDim2.fromOffset(1 + x * stepX, 1 + y * stepY)
			tile.art.Image = info.Icon and thumbnail(info.Icon) or ""
			tile.art.ImageTransparency = entry.ready and 0 or 0.5
			tile.blank.Visible = not info.Icon
			tile.name.Text = info.Name
			tile.status.Text = info.Status or "Updating"
			tile.status.TextColor3 = entry.ready and green or yellow
			tile.star.Visible = self.save.favourites[entry.id] == true
			self:_PaintTile(tile)
		end
	end
end

function Loader:_Refresh(toTop)
	local save, filter = self.save, self.filter
	local recent = {}
	for i, id in save.recent do
		recent[id] = i
	end

	local anyHidden = false
	local shown = {}
	for _, entry in self.games do
		local hidden = save.hidden[entry.id] == true
		anyHidden = anyHidden or hidden
		local fits
		if filter == "Hidden" then
			fits = hidden
		else
			fits = not hidden
				and (
					filter == "All"
					or filter == "Favourites" and save.favourites[entry.id]
					or filter == "Recent" and recent[entry.id]
					or filter == "Updating" and not entry.ready
				)
		end
		if fits and (self.query == "" or entry.search:find(self.query, 1, true)) then
			shown[#shown + 1] = entry
		end
	end

	-- nothing left to unhide, so the tab goes away
	if filter == "Hidden" and not anyHidden then
		self.filter = "All"
		return self:_Refresh(true)
	end

	-- the game you're in, then favourites, then everything else
	local function rank(entry)
		if filter == "Recent" then
			return recent[entry.id]
		end
		return (entry.here and 0 or save.favourites[entry.id] and 1 or 2) * 10000 + entry.order
	end
	table.sort(shown, function(a, b)
		return rank(a) < rank(b)
	end)

	self.shown = shown
	self.empty.Visible = #shown == 0
	self.grid.CanvasSize = UDim2.fromOffset(0, math.ceil(#shown / columns) * stepY)
	if toTop then
		self.grid.CanvasPosition = Vector2.zero
	end
	self.paintFilter(self.filter, not anyHidden and "Hidden" or nil)
	self:_PaintGrid()
end

function Loader:_PaintAccount()
	local name = player.DisplayName:gsub("[<>&]", "")
	local left = self.locked and "" or self.config.KeySystem and "   " .. timeLeft(self.expires) or ""
	self.account.Text = '<font color="#FFFFFF"><b>' .. name .. "</b></font>" .. left
end

function Loader:_PaintSelected()
	local entry = self.selected
	if not entry then
		self.topName.Text = "No games yet"
		self.topStatus.Text = "Check back soon"
		self.topStatus.TextColor3 = grey(130)
		self.loadButton.Label.Text = "Not ready"
		paintButton(self.loadButton, "off")
		return
	end
	local info = entry.info
	setIcon(self.topIcon, info.Icon)
	self.topName.Text = info.Name
	self.topStatus.Text = info.Status or "Updating"
	self.topStatus.TextColor3 = entry.ready and green or yellow
	self.topDate.Text = info.Updated and "Updated " .. info.Updated or ""
	self.loadButton.Label.Text = entry.ready and "Load" or "Not ready"
	paintButton(self.loadButton, entry.ready and "blue" or "off")
end

function Loader:_Select(entry)
	if not entry or entry == self.selected or self.loading then
		return
	end
	self.selected = entry
	self:_PaintSelected()
	for _, tile in self.tiles do
		self:_PaintTile(tile)
	end
end

function Loader:SelectGame(name)
	for _, entry in self.games do
		if entry.info.Name == name then
			return self:_Select(entry)
		end
	end
end

------------------------------------------------------- right click menu

function Loader:_BuildMenu()
	-- covers the screen while the menu is open so any click outside closes it
	local cover = button(self.gui, { Name = "MenuCover", Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 10 })
	cover.MouseButton1Down:Connect(function()
		self:_CloseMenu()
	end)
	cover.MouseButton2Down:Connect(function()
		self:_CloseMenu()
	end)

	local menu = frame(cover, { Name = "Menu", Active = true, BackgroundColor3 = grey(16) })
	outline(menu)
	lines(menu)
	frame(menu, { Name = "Accent", Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = blue })
	local title = label(menu, {
		Name = "Title",
		FontFace = bold,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(10, 2),
		Size = UDim2.new(1, -20, 0, 24),
	})

	local y = 26
	local rows = {}
	local function line()
		frame(menu, { Name = "Line", Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = grey(40) })
		y += 1
	end
	local function row(name, icon, callback)
		local object = button(menu, { Name = name, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = grey(32), BackgroundTransparency = 1 })
		local picture = image(object, {
			Name = "Icon",
			Image = images[icon],
			ImageColor3 = grey(163),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 9, 0.5, 0),
			Size = UDim2.fromOffset(15, 15),
		})
		local text = label(object, { Name = "Label", Text = name, TextColor3 = grey(180), Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -36, 1, 0) })
		object.MouseEnter:Connect(function()
			object.BackgroundTransparency = 0
			text.TextColor3 = white
			picture.ImageColor3 = icon == "star" and yellow or blue
		end)
		object.MouseLeave:Connect(function()
			object.BackgroundTransparency = 1
			text.TextColor3 = grey(180)
			picture.ImageColor3 = grey(163)
		end)
		object.Activated:Connect(function()
			local entry = self.menuGame
			self:_CloseMenu()
			callback(entry)
		end)
		rows[icon] = text
		y += 24
	end

	line()
	row("Load", "play", function(entry)
		self:_Select(entry)
		self:Load()
	end)
	row("Join game", "join", function(entry)
		self:Notify({ Title = "Joining", Text = "Taking you to " .. entry.info.Name .. "." })
		local ok, problem = pcall(TeleportService.Teleport, TeleportService, entry.info.PlaceId, player)
		if not ok then
			self:Notify({ Title = "Couldn't join", Text = tostring(problem), Type = "Error" })
		end
	end)
	line()
	row("Add to favourites", "star", function(entry)
		self:_Flip("favourites", entry)
	end)
	row("Load automatically", "auto", function(entry)
		self:_Flip("auto", entry)
		if self.save.auto[entry.id] then
			self:Notify({ Title = entry.info.Name, Text = "Loads by itself when you're in this game.", Type = "Success" })
		end
	end)
	row("Update logs", "logs", function(entry)
		self:_OpenLogs(entry)
	end)
	line()
	row("Copy game link", "copy", function(entry)
		self:_Copy("https://www.roblox.com/games/" .. entry.info.PlaceId)
	end)
	row("Hide game", "hide", function(entry)
		self:_Flip("hidden", entry)
	end)

	menu.Size = UDim2.fromOffset(174, y)
	self.menuCover, self.menu, self.menuTitle, self.menuRows = cover, menu, title, rows
end

function Loader:_Flip(name, entry)
	local list = self.save[name]
	list[entry.id] = not list[entry.id] or nil
	self:_WriteSave()
	self:_Refresh()
end

function Loader:_OpenMenu(entry, point)
	if not entry or self.loading then
		return
	end
	local save, rows = self.save, self.menuRows
	self.menuGame = entry
	self.menuTitle.Text = entry.info.Name
	rows.star.Text = save.favourites[entry.id] and "Remove favourite" or "Add to favourites"
	rows.auto.Text = save.auto[entry.id] and "Stop loading by itself" or "Load automatically"
	rows.hide.Text = save.hidden[entry.id] and "Show game again" or "Hide game"

	local room = self.gui.AbsoluteSize - self.menu.AbsoluteSize - Vector2.new(8, 8)
	self.menu.Position = UDim2.fromOffset(math.clamp(point.X, 8, math.max(room.X, 8)), math.clamp(point.Y, 8, math.max(room.Y, 8)))
	self.menuCover.Visible = true
end

function Loader:_CloseMenu()
	if self.menuCover then
		self.menuCover.Visible = false
	end
end

function Loader:_Copy(text)
	if setClipboard and pcall(setClipboard, text) then
		self:Notify({ Title = "Copied", Text = text, Duration = 2.5 })
	else
		self:Notify({ Title = "Couldn't copy", Text = text, Type = "Warning", Duration = 8 })
	end
end

------------------------------------------------------------ update logs

function Loader:_BuildLogs()
	local page, header = panel(self.windows.main, "Update logs", UDim2.fromOffset(9, 43), UDim2.fromOffset(542, 445))
	page.Visible = false
	self.logPage = page

	local back = link(header, "Back to games", UDim2.new(1, -110, 0, 0), UDim2.new(0, 100, 1, 0))
	back.TextSize = 10
	back.Activated:Connect(function()
		page.Visible = false
		self.home.Visible = true
	end)

	local search = searchBox(page, "Search a game", UDim2.fromOffset(10, 31), UDim2.fromOffset(300, 22))
	search:GetPropertyChangedSignal("Text"):Connect(function()
		self:_FilterLogs()
	end)
	self.logSearch = search
	self.paintLogFilter = filterBar(page, UDim2.fromOffset(318, 31), UDim2.fromOffset(214, 22), { "All games", "This game" }, function(name)
		self.logFilter = name
		self:_FilterLogs()
	end)

	local list = new("ScrollingFrame", {
		Parent = page,
		Name = "List",
		Position = UDim2.fromOffset(10, 61),
		Size = UDim2.new(1, -20, 1, -71),
		BackgroundColor3 = grey(10),
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = blue,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	})
	outline(list)
	new("UIListLayout", { Parent = list, SortOrder = Enum.SortOrder.LayoutOrder })
	self.logList = list
	self.noLogs = label(page, {
		Name = "Empty",
		Text = "No updates here",
		TextColor3 = grey(100),
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(10, 200),
		Size = UDim2.new(1, -20, 0, 20),
		Visible = false,
	})
end

function Loader:_BuildLog(log, order)
	local icon
	for _, entry in self.games do
		if entry.info.Name == log.Game then
			icon = entry.info.Icon
			break
		end
	end

	local box = frame(self.logList, { Name = "Log", LayoutOrder = order, Size = UDim2.new(1, 0, 0, 56), AutomaticSize = Enum.AutomaticSize.Y })
	local picture = image(box, {
		Name = "Icon",
		Position = UDim2.fromOffset(12, 11),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = grey(17),
	})
	setIcon(picture, icon)
	outline(picture)
	label(box, { Name = "Game", Text = log.Game or self.config.Title, TextSize = 12, FontFace = bold, Position = UDim2.fromOffset(58, 9), Size = UDim2.fromOffset(230, 18) })
	label(box, {
		Name = "Date",
		Text = (log.Version and "Version " .. log.Version .. "   " or "") .. (log.Date or ""),
		TextSize = 10,
		TextColor3 = grey(120),
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(1, -172, 0, 9),
		Size = UDim2.fromOffset(160, 18),
	})

	local rows = frame(box, { Name = "Lines", Position = UDim2.fromOffset(58, 30), Size = UDim2.new(1, -72, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	new("UIListLayout", { Parent = rows, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) })
	new("UIPadding", { Parent = rows, PaddingBottom = UDim.new(0, 11) })
	for i, line in log.Lines or {} do
		local tag = tags[tostring(line[1]):upper()] or { tostring(line[1]), blue }
		local row = frame(rows, { Name = "Line", LayoutOrder = i, Size = UDim2.new(1, 0, 0, 15), AutomaticSize = Enum.AutomaticSize.Y })
		label(row, { Name = "Tag", Text = tag[1], TextColor3 = tag[2], TextSize = 10, FontFace = bold, Size = UDim2.fromOffset(56, 15) })
		label(row, {
			Name = "Text",
			Text = tostring(line[2]),
			TextColor3 = grey(180),
			TextWrapped = true,
			Position = UDim2.fromOffset(58, 0),
			Size = UDim2.new(1, -58, 0, 15),
			AutomaticSize = Enum.AutomaticSize.Y,
		})
	end
	frame(box, { Name = "Divider", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = grey(28) })

	return { box = box, game = log.Game, search = (log.Game or ""):lower() }
end

function Loader:_OpenLogs(entry)
	-- built the first time someone looks at them, most people never do
	if not self.logs then
		self.logs = {}
		for i, log in self.config.Changelog do
			self.logs[i] = self:_BuildLog(log, i)
		end
	end
	self.logGame = entry and entry.info.Name
	self.logFilter = self.logGame and "This game" or "All games"
	self.logSearch.Text = ""
	self:_FilterLogs()
	self.home.Visible = false
	self.logPage.Visible = true
end

function Loader:_FilterLogs()
	if not self.logs then
		return
	end
	local query = self.logSearch.Text:lower()
	local only = self.logFilter == "This game" and self.logGame
	local any = false
	for _, log in self.logs do
		local fits = (not only or log.game == only) and (query == "" or log.search:find(query, 1, true) ~= nil)
		log.box.Visible = fits
		any = any or fits
	end
	self.noLogs.Visible = not any
	self.logList.CanvasPosition = Vector2.zero
	self.paintLogFilter(self.logFilter)
end

------------------------------------------------------------- key screen

function Loader:_BuildKey()
	local window = self:_Window("key", 280, 180)
	self:_Title(window)
	link(window, "Get a key", UDim2.new(1, -92, 0, 2), UDim2.fromOffset(80, 38)).Activated:Connect(function()
		local url = self.config.Invite
		self:_Copy(url:find("^https?://") and url or "https://" .. url)
	end)

	local box = panel(window, "Enter your key", UDim2.fromOffset(9, 40), UDim2.new(1, -18, 1, -49))
	self.keyInput, self.keyStroke = textBox(box, "Paste your key here", UDim2.fromOffset(10, 32), UDim2.new(1, -20, 0, 26))
	self.keyInput.FocusLost:Connect(function(enter)
		if enter then
			self:_SubmitKey()
		end
	end)
	self.keyError = label(box, {
		Name = "Error",
		TextSize = 10,
		TextColor3 = red,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(10, 63),
		Size = UDim2.new(1, -20, 0, 14),
		Visible = false,
	})

	local remember = button(box, { Name = "Remember", Position = UDim2.fromOffset(10, 68), Size = UDim2.new(1, -20, 0, 15) })
	local check = frame(remember, { Name = "Check", Position = UDim2.fromOffset(1, 2), Size = UDim2.fromOffset(11, 11), BackgroundColor3 = white })
	outline(check, grey(10))
	local fade = new("UIGradient", { Parent = check, Rotation = 90 })
	local text = label(remember, { Name = "Label", Text = "Remember me", Position = UDim2.fromOffset(20, 0), Size = UDim2.new(1, -20, 1, 0) })
	local function paint()
		local on = self.preferences.RememberKey
		fade.Color = on and blueFade or offFade
		check.UIStroke.Color = on and grey(10) or grey(50)
		text.TextColor3 = on and grey(240) or grey(160)
	end
	paint()
	remember.Activated:Connect(function()
		self:_SetPreference("RememberKey", not self.preferences.RememberKey)
		paint()
	end)
	self.remember = remember

	self.loginButton = bigButton(box, "Log in", UDim2.new(0, 10, 1, -36), UDim2.new(1, -20, 0, 26), "blue")
	self.loginButton.Activated:Connect(function()
		self:_SubmitKey()
	end)
end

function Loader:_KeyMessage(message)
	local height = 0
	if message then
		height = TextService:GetTextSize(message, 10, Enum.Font.Montserrat, Vector2.new(236, 200)).Y
		self.keyError.Text = message
		self.keyError.Size = UDim2.new(1, -20, 0, height + 2)
		height += 6
	end
	self.keyError.Visible = message ~= nil
	self.keyStroke.Color = message and red or grey(44)
	self.remember.Position = UDim2.fromOffset(10, 68 + height)
	self.windows.key.Size = UDim2.fromOffset(280, 180 + height)
end

function Loader:_SubmitKey(saved)
	if self.checking or not self.locked then
		return
	end
	local key = self.keyInput.Text:gsub("%s", "")
	if key == "" then
		self:_KeyMessage("Paste your key first.")
		return
	end

	self.checking = true
	self.keyInput.TextEditable = false
	self.loginButton.Label.Text = "Checking"
	paintButton(self.loginButton, "off")
	self:_KeyMessage()

	task.spawn(function()
		local ok, result = pcall(self.config.KeySystem.Check, key)
		if self.dead then
			return
		end
		if not ok or type(result) ~= "table" then
			warn("[Umbrella] key check failed:", result)
			result = { Retry = true, Message = "Couldn't reach the key server. Try again." }
		end
		self.checking = false
		self.keyInput.TextEditable = true
		self.loginButton.Label.Text = "Log in"
		paintButton(self.loginButton, "blue")
		if type(result.Notify) == "table" then
			self:Notify(result.Notify)
		end

		if not result.Valid then
			-- Retry means the server was down, so don't throw the saved key away
			if saved and not result.Retry then
				removeFile(self.config.KeyFile)
			end
			self:_KeyMessage(tostring(result.Message or "That key isn't valid."))
			return
		end

		self.key = key
		self.expires = tonumber(result.Expires)
		self.locked = false
		if self.preferences.RememberKey then
			writeFile(self.config.KeyFile, key)
		end
		self:_PaintAccount()
		self:_Open("main")
		self:_AutoLoad()
	end)
end

-- forgets the key and goes back to the key screen
function Loader:UnloadKey()
	if self.dead or self.locked or self.loading or not self.config.KeySystem then
		return
	end
	if env[self.config.KeyGlobal] == self.key then
		env[self.config.KeyGlobal] = nil
	end
	removeFile(self.config.KeyFile)
	self.key, self.expires, self.locked = nil, nil, true
	self.keyInput.Text = ""
	self:_KeyMessage()
	self:_PaintAccount()
	self:_Open("key")
end

---------------------------------------------------------------- loading

local stepWait = 0.15 -- so the steps don't just flash past
local startupTime = 1.5 -- how long a script gets to error before we call it loaded

function Loader:_BuildLoading()
	local window = self:_Window("loading", 280, 180)
	local icon = image(window, { Name = "Icon", Position = UDim2.fromOffset(12, 14), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = grey(10) })
	outline(icon)
	local title = label(window, {
		Name = "Title",
		TextSize = 12,
		FontFace = bold,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(56, 14),
		Size = UDim2.new(1, -108, 0, 18),
	})
	local status = label(window, { Name = "Status", TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(56, 32), Size = UDim2.new(1, -68, 0, 14) })
	local percent = label(window, {
		Name = "Percent",
		TextSize = 12,
		FontFace = bold,
		TextColor3 = blue,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(1, -62, 0, 14),
		Size = UDim2.fromOffset(50, 18),
	})
	local track = frame(window, { Name = "Track", Position = UDim2.fromOffset(12, 58), Size = UDim2.new(1, -24, 0, 3), BackgroundColor3 = grey(34) })
	local fill = frame(track, { Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = blue })

	local list = frame(window, { Name = "Steps", Position = UDim2.fromOffset(9, 71), Size = UDim2.new(1, -18, 0, 100), BackgroundColor3 = grey(17) })
	outline(list, grey(38))
	local steps = {}
	for i, name in { self.config.KeySystem and "Check key" or "Check game", "Download", "Get ready", "Start" } do
		local row = frame(list, { Name = name, Position = UDim2.fromOffset(0, 8 + (i - 1) * 22), Size = UDim2.new(1, 0, 0, 18) })
		steps[i] = {
			row = row,
			edge = frame(row, { Name = "Edge", Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = blue }),
			name = label(row, { Name = "Step", Text = name, Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(160, 18) }),
			state = label(row, {
				Name = "State",
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Right,
				Position = UDim2.new(1, -92, 0, 0),
				Size = UDim2.fromOffset(80, 18),
			}),
		}
	end

	local buttons = frame(window, { Name = "Buttons", Position = UDim2.new(0, 9, 1, -35), Size = UDim2.new(1, -18, 0, 26), Visible = false })
	bigButton(buttons, "Close", UDim2.new(), UDim2.new(0.5, -3, 1, 0)).Activated:Connect(function()
		self:_Open("main")
	end)
	bigButton(buttons, "Try again", UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 1, 0), "blue").Activated:Connect(function()
		self:Load()
	end)

	self.load = { window = window, icon = icon, title = title, status = status, percent = percent, fill = fill, list = list, steps = steps, buttons = buttons }
end

function Loader:_PaintStep(current, problem)
	local ui = self.load
	local color = problem and red or blue
	for i, step in ui.steps do
		local now = i == current
		step.row.Visible = not problem or i <= current
		step.edge.Visible = now
		step.edge.BackgroundColor3 = color
		step.name.FontFace = now and bold or font
		step.name.TextColor3 = now and white or i < current and grey(170) or grey(90)
		step.state.Text = i < current and "Done" or now and (problem and "Failed" or "Now") or "Waiting"
		step.state.TextColor3 = i < current and green or now and color or grey(90)
	end

	local done = (current - 1) / #ui.steps
	ui.percent.Visible = not problem
	ui.percent.Text = math.floor(done * 100) .. "%"
	ui.fill.BackgroundColor3 = color
	tween(ui.fill, smooth, { Size = UDim2.fromScale(done, 1) })
	ui.window.Accent.BackgroundColor3 = color
	ui.status.Text = problem or "This only takes a moment"
	ui.status.TextColor3 = problem and red or grey(140)
	ui.buttons.Visible = problem ~= nil

	local height = problem and 12 + current * 22 or 100
	ui.list.Size = UDim2.new(1, -18, 0, height)
	ui.window.Size = UDim2.fromOffset(280, problem and height + 115 or 180)
end

function Loader:Load()
	local entry = self.selected
	if self.dead or self.loading or self.locked or not entry then
		return
	end
	local info = entry.info
	if not entry.ready then
		self:Notify({ Title = info.Name, Text = "This game isn't ready yet. Check the update logs.", Type = "Warning" })
		return
	end

	self.loading = true
	local ui = self.load
	setIcon(ui.icon, info.Icon)
	ui.title.Text = "Loading " .. info.Name
	ui.fill.Size = UDim2.fromScale(0, 1)
	self:_PaintStep(1)
	self:_Open("loading")

	task.spawn(function()
		local step = 1
		local function nextStep()
			task.wait(stepWait)
			step += 1
			if not self.dead then
				self:_PaintStep(step)
			end
		end

		local ok, problem = pcall(function()
			if self.expires and self.expires <= os.time() then
				error("Your key has expired", 0)
			end
			nextStep()
			local source = info.Url and game:HttpGet(info.Url, true)
			nextStep()
			local run
			if source then
				local problem
				run, problem = loadstring(source)
				if not run then
					error(problem, 0)
				end
			end
			nextStep()
			if self.dead then
				return
			end
			if run then
				self:_Run(run)
			end
			if self.config.OnLoad then
				self.config.OnLoad(info)
			end
		end)

		if self.dead then
			return
		end
		self.loading = false
		if not ok then
			warn("[Umbrella] " .. info.Name .. ":", problem)
			ui.title.Text = "Couldn't load " .. info.Name
			local short = { tostring(problem), "The download failed", "The script has an error in it", "The script stopped with an error" }
			self:_PaintStep(step, short[step])
			self:Show()
			return
		end
		self:_Loaded(entry)
	end)
end

function Loader:_Run(run)
	if self.key and self.config.KeyGlobal then
		env[self.config.KeyGlobal] = self.key
	end
	-- scripts can run forever, so give it a moment and move on if nothing broke
	local finished, problem = false, nil
	task.spawn(function()
		local ok, result = pcall(run)
		finished = true
		problem = not ok and (result or "unknown error") or nil
	end)
	local stop = os.clock() + startupTime
	while not finished and os.clock() < stop do
		task.wait(0.05)
	end
	if problem then
		error(problem, 0)
	end
end

function Loader:_Loaded(entry)
	local recent = self.save.recent
	local at = table.find(recent, entry.id)
	if at then
		table.remove(recent, at)
	end
	table.insert(recent, 1, entry.id)
	recent[13] = nil
	self:_WriteSave()

	self:Notify({ Title = "Loaded", Text = entry.info.Name .. " is running.", Type = "Success" })
	if self.preferences.CloseAfterLoad then
		self:_Close()
	else
		self:_Refresh()
		self:_Open("main")
	end
end

function Loader:_AutoLoad()
	local entry = self.selected
	if not entry or not entry.here or not entry.ready then
		return
	end
	if self.save.auto[entry.id] or self.preferences.AutoLoad then
		task.delay(0.5, function()
			if not self.dead and self.selected == entry then
				self:Load()
			end
		end)
	end
end

----------------------------------------------------------- notifications

function Loader:Notify(options)
	if not self.toastGui.Parent then
		return
	end
	if type(options) == "string" then
		options = { Text = options }
	end
	if #self.toasts >= 5 then
		self.toasts[1].Dismiss()
	end

	local color = toastColors[options.Type] or blue
	local body = tostring(options.Text or "")
	local height = 40 + math.max(TextService:GetTextSize(body, 10, Enum.Font.Montserrat, Vector2.new(232, 400)).Y, 10)

	self.toastCount = (self.toastCount or 0) + 1
	local slot = frame(self.toastHolder, { Name = "Toast", LayoutOrder = self.toastCount, Size = UDim2.new(1, 0, 0, 0) })
	local card = button(slot, { Name = "Card", Position = UDim2.fromOffset(300, 0), Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = grey(16) })
	outline(card)
	lines(card)
	frame(card, { Name = "Edge", Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = color })
	label(card, { Name = "Title", Text = tostring(options.Title or self.config.Title), FontFace = bold, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 16) })
	label(card, {
		Name = "Body",
		Text = body,
		TextSize = 10,
		TextColor3 = grey(160),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(14, 27),
		Size = UDim2.new(1, -28, 1, -34),
	})
	local bar = frame(card, { Name = "Time", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = color })

	local time = math.max(tonumber(options.Duration) or 4, 0.5)
	local timer = TweenService:Create(bar, TweenInfo.new(time, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 1) })
	local toast = {}

	function toast.Dismiss()
		local at = table.find(self.toasts, toast)
		if not at then
			return
		end
		table.remove(self.toasts, at)
		timer:Cancel()
		tween(card, smooth, { Position = UDim2.fromOffset(300, 0) })
		tween(slot, smooth, { Size = UDim2.new(1, 0, 0, 0) }).Completed:Once(function()
			slot:Destroy()
		end)
	end

	timer.Completed:Connect(function(state)
		if state == Enum.PlaybackState.Completed then
			toast.Dismiss()
		end
	end)
	card.MouseEnter:Connect(function()
		timer:Pause()
	end)
	card.MouseLeave:Connect(function()
		if table.find(self.toasts, toast) then
			timer:Play()
		end
	end)
	card.Activated:Connect(toast.Dismiss)

	self.toasts[#self.toasts + 1] = toast
	tween(slot, smooth, { Size = UDim2.new(1, 0, 0, height + 8) })
	tween(card, smooth, { Position = UDim2.new() })
	timer:Play()
	return toast
end

------------------------------------------------------------- everything else

function Loader:GetPreference(id)
	return self.preferences[id]
end

function Loader:_SetPreference(id, value)
	self.preferences[id] = value
	if self.config.OnPreferenceChanged then
		task.spawn(self.config.OnPreferenceChanged, id, value)
	end
end

function Loader:Show()
	if self.dead or self.visible or not self.current then
		return
	end
	self.visible = true
	self.gui.Enabled = true
	self:_Pop(self.current)
end

function Loader:Hide()
	if self.dead or not self.visible then
		return
	end
	self.visible = false
	self:_EndDrag(true)
	self:_CloseMenu()
	self.gui.Enabled = false
end

function Loader:Toggle()
	if self.intro then
		return
	end
	if self.visible then
		self:Hide()
	else
		self:Show()
	end
end

-- removes the window but lets the last notifications finish
function Loader:_Close()
	if self.dead then
		return
	end
	self.dead = true
	self.visible = false
	self:_EndDrag(true)
	self.toggle:Disconnect()
	self.gui:Destroy()
	table.clear(self.tiles)
	table.clear(self.windows)
	self.logs, self.current, self.load, self.intro = nil, nil, nil, nil
	if rawget(_G, "UmbrellaLoader") == self then
		_G.UmbrellaLoader = nil
	end
	task.delay(6, function()
		self.toastGui:Destroy()
	end)
end

function Loader:Unload()
	self:Notify({ Title = "Unloaded", Text = "Run the script again to open it." })
	self:_Close()
end

function Loader:Destroy()
	self:_Close()
	self.toastGui:Destroy()
	table.clear(self.toasts)
end

return Loader
