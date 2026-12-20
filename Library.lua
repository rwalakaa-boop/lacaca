local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local GuiService = game:GetService("GuiService")
local TeleportService = game:GetService("TeleportService")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer

local FontFamilies = {
	Montserrat = "rbxasset://fonts/families/Montserrat.json",
	Gotham = "rbxasset://fonts/families/GothamSSm.json",
	Inter = "rbxasset://fonts/families/Inter.json",
	Roboto = "rbxasset://fonts/families/Roboto.json",
	Builder = "rbxasset://fonts/families/BuilderSans.json",
}
local FontOrder = { "Montserrat", "Gotham", "Inter", "Roboto", "Builder" }

local Fonts = {}

local function SetFontFamily(Family)
	Fonts.Family = Family
	Fonts.Regular = Font.new(Family, Enum.FontWeight.Regular)
	Fonts.Medium = Font.new(Family, Enum.FontWeight.Medium)
	Fonts.Bold = Font.new(Family, Enum.FontWeight.Bold)
end
SetFontFamily(FontFamilies.Montserrat)

local Assets = {
	Logo = "rbxassetid://94183500055776",
	Shadow = "rbxassetid://86309156142449",
	Lines = "rbxassetid://80107649129149",
	Search = "rbxassetid://107141800326237",
	Chevron = "rbxassetid://118661329651655",
	Notify = "rbxassetid://17208361335",
}

local ClickSounds = {
	Soft = "rbxassetid://15675059323",
	Button = "rbxasset://sounds/button.wav",
	Switch = "rbxasset://sounds/switch.wav",
	Snap = "rbxasset://sounds/snap.mp3",
	Ping = "rbxasset://sounds/electronicpingshort.wav",
}
local ClickOrder = { "Soft", "Button", "Switch", "Snap", "Ping" }

local Icons = {
	Main = 91988047673555,
	Visuals = 85993175243040,
	World = 115505020559389,
	Players = 103243614951815,
	Misc = 77311983975596,
	Settings = 108283325306426,
	Config = 113589438109456,
	Target = 75836630778984,
	Shield = 132121619427769,
	Teleport = 100520895895916,
	Whitelist = 83738253120966,
	Unwhitelist = 121874695877087,
	Priority = 107820264360158,
	Id = 109812048268919,
	Copy = 71072066170098,
	Trash = 92990953320333,
	Warning = 96697711859377,
	Star = 110762622674616,
	Logs = 96730353107354,
	Auto = 95781315648008,
	Hide = 122568052481046,
	Music = 96355319336563,
}

-- tab names that get an icon when the script doesn't pass one
local TabIcons = {
	main = "Main", home = "Main", combat = "Main", rage = "Main", aim = "Main", legit = "Target", target = "Target",
	visuals = "Visuals", visual = "Visuals", esp = "Visuals", world = "World", players = "Players", player = "Players",
	misc = "Misc", other = "Misc", extra = "Misc", settings = "Settings", config = "Config", configs = "Config",
	detection = "Shield", defense = "Shield", defence = "Shield", teleport = "Teleport", teleports = "Teleport",
	auto = "Auto", farm = "Auto", autofarm = "Auto", ["auto farm"] = "Auto", ["auto buy"] = "Auto", shop = "Auto",
	logs = "Logs", music = "Music", whitelist = "Whitelist", favourites = "Star", favorites = "Star",
}

local ShadowSlice = Rect.new(110, 110, 146, 146)

local function Grey(Value)
	return Color3.fromRGB(Value, Value, Value)
end

local LightBlue = Color3.fromRGB(170, 206, 230)
local Green = Color3.fromRGB(126, 190, 120)
local Yellow = Color3.fromRGB(222, 188, 98)
local Red = Color3.fromRGB(200, 96, 90)

local function DarkPreset(Accent)
	return {
		Accent = Accent, Background = Grey(16), Main = Grey(17), Outline = Grey(44), Font = Grey(240),
		Subtext = Grey(150), Inline = Grey(10), Hover = Grey(30), Divider = Grey(38), Shadow = Grey(0),
	}
end

local Presets = {
	Umbrella = DarkPreset(LightBlue),
	Mono = DarkPreset(Grey(235)),
	Mint = DarkPreset(Color3.fromRGB(150, 214, 184)),
	Amber = DarkPreset(Color3.fromRGB(226, 190, 118)),
	Rose = DarkPreset(Color3.fromRGB(226, 150, 166)),
	Violet = DarkPreset(Color3.fromRGB(182, 168, 226)),
	Crimson = DarkPreset(Color3.fromRGB(214, 110, 110)),
	Ocean = DarkPreset(Color3.fromRGB(104, 150, 220)),
	Midnight = {
		Accent = Grey(235), Background = Grey(9), Main = Grey(11), Outline = Grey(34), Font = Grey(232),
		Subtext = Grey(138), Inline = Grey(5), Hover = Grey(24), Divider = Grey(28), Shadow = Grey(0),
	},
	Graphite = {
		Accent = Grey(220), Background = Grey(28), Main = Grey(31), Outline = Grey(60), Font = Grey(236),
		Subtext = Grey(156), Inline = Grey(20), Hover = Grey(44), Divider = Grey(50), Shadow = Grey(0),
	},
	Paper = {
		Accent = Grey(60), Background = Grey(238), Main = Grey(244), Outline = Grey(200), Font = Grey(28),
		Subtext = Grey(105), Inline = Grey(252), Hover = Grey(224), Divider = Grey(212), Shadow = Grey(120),
	},
}
Presets.Default = Presets.Umbrella
local PresetOrder = { "Umbrella", "Mono", "Mint", "Amber", "Rose", "Violet", "Crimson", "Ocean", "Midnight", "Graphite", "Paper" }
local Slots = { "Accent", "Background", "Main", "Outline", "Font", "Subtext", "Inline", "Hover", "Divider", "Shadow" }

local function Lift(Color, Amount)
	return Color3.fromRGB(
		math.clamp(math.floor(Color.R * 255 + 0.5) + Amount, 0, 255),
		math.clamp(math.floor(Color.G * 255 + 0.5) + Amount, 0, 255),
		math.clamp(math.floor(Color.B * 255 + 0.5) + Amount, 0, 255)
	)
end

local function Luma(Color)
	return Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114
end

-- text that has to stand out: white on dark themes, black on light ones
local function Emphasis(Theme)
	return Luma(Theme.Font) >= Luma(Theme.Background) and Grey(255) or Grey(0)
end

-- between normal text and dim text, used for element names and values
local function Soft(Theme)
	return Theme.Font:Lerp(Theme.Subtext, 0.4)
end

local function Faint(Theme, Amount)
	return Theme.Subtext:Lerp(Theme.Background, Amount)
end

local function Muted(Theme)
	return Faint(Theme, 0.3)
end

local function SliderColor(Theme)
	return Lift(Theme.Accent, -42)
end

-- laid over a flat colour so buttons, boxes and bars get darker towards the bottom
local Shade = ColorSequence.new(Grey(255), Grey(180))

local function ToHex(Color)
	return string.format("#%02X%02X%02X", math.floor(Color.R * 255 + 0.5), math.floor(Color.G * 255 + 0.5), math.floor(Color.B * 255 + 0.5))
end

local function FromHex(Text)
	local Hex = tostring(Text):gsub("#", ""):gsub("%s", "")
	if #Hex == 3 then
		Hex = Hex:sub(1, 1):rep(2) .. Hex:sub(2, 2):rep(2) .. Hex:sub(3, 3):rep(2)
	end
	if #Hex ~= 6 or Hex:find("[^%x]") then
		return nil
	end
	return Color3.fromRGB(tonumber(Hex:sub(1, 2), 16), tonumber(Hex:sub(3, 4), 16), tonumber(Hex:sub(5, 6), 16))
end

local function Dim(Text, Hex)
	return string.format('<font color="%s">%s</font>', Hex or "#787878", Text)
end

local KeyNames = {
	LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl",
	LeftAlt = "LAlt", RightAlt = "RAlt", Return = "Enter", Backspace = "Back", CapsLock = "Caps",
	PageUp = "PgUp", PageDown = "PgDn", Insert = "Ins", Delete = "Del", Escape = "Esc",
	MouseButton1 = "LMB", MouseButton2 = "RMB", MouseButton3 = "MMB",
	One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
}

local function KeyName(Key)
	if not Key then
		return "None"
	end
	return KeyNames[Key.Name] or Key.Name
end

local Maid = {}
Maid.__index = Maid

function Maid.new()
	return setmetatable({ Tasks = {} }, Maid)
end

function Maid:Give(Task)
	self.Tasks[#self.Tasks + 1] = Task
	return Task
end

function Maid:Take(Task)
	local Index = table.find(self.Tasks, Task)
	if Index then
		table.remove(self.Tasks, Index)
	end
	return Task
end

function Maid:Clean()
	local Tasks = self.Tasks
	for Index = #Tasks, 1, -1 do
		local Task = Tasks[Index]
		Tasks[Index] = nil
		local Kind = typeof(Task)
		if Kind == "RBXScriptConnection" then
			Task:Disconnect()
		elseif Kind == "Instance" then
			Task:Destroy()
		elseif Kind == "thread" then
			pcall(task.cancel, Task)
		elseif Kind == "function" then
			pcall(Task)
		elseif Kind == "table" and type(Task.Destroy) == "function" then
			pcall(Task.Destroy, Task)
		end
	end
end

local function Create(Class, Props, Children)
	local Object = Instance.new(Class)
	local Parent
	if Props then
		for Key, Value in next, Props do
			if Key == "Parent" then
				Parent = Value
			else
				Object[Key] = Value
			end
		end
	end
	if Children then
		for _, Child in ipairs(Children) do
			Child.Parent = Object
		end
	end
	if Parent then
		Object.Parent = Parent
	end
	return Object
end

local Motion = { Enabled = true, Speed = 0.25, Easing = "Quad", Direction = "Out", Style = "Scale" }

local function MotionInfo(Multiplier, Style, Direction)
	return TweenInfo.new(
		Motion.Enabled and Motion.Speed * (Multiplier or 1) or 0,
		Enum.EasingStyle[Style or Motion.Easing] or Enum.EasingStyle.Quad,
		Enum.EasingDirection[Direction or Motion.Direction] or Enum.EasingDirection.Out
	)
end

local function Tween(Object, Info, Goals)
	if type(Info) == "number" then
		Info = MotionInfo(Info)
	end
	local Created = TweenService:Create(Object, Info, Goals)
	Created:Play()
	return Created
end

local function Gradient(Parent)
	return Create("UIGradient", { Rotation = 90, Color = Shade, Parent = Parent })
end

local function Stroke(Color, Thickness)
	return Create("UIStroke", {
		Color = Color or Grey(36),
		Thickness = Thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function Padding(Top, Bottom, Left, Right)
	return Create("UIPadding", {
		PaddingTop = UDim.new(0, Top or 0),
		PaddingBottom = UDim.new(0, Bottom or 0),
		PaddingLeft = UDim.new(0, Left or 0),
		PaddingRight = UDim.new(0, Right or 0),
	})
end

local function List(Direction, Gap, HAlign, VAlign)
	return Create("UIListLayout", {
		FillDirection = Direction or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, Gap or 0),
		HorizontalAlignment = HAlign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = VAlign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

local function Text(Props, Children)
	local Base = {
		BackgroundTransparency = 1,
		FontFace = Fonts.Medium,
		TextColor3 = Grey(236),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	}
	for Key, Value in next, Props do
		Base[Key] = Value
	end
	local Class = Base.Class or "TextLabel"
	Base.Class = nil
	return Create(Class, Base, Children)
end

local function Button(Props, Children)
	Props.Class = "TextButton"
	Props.AutoButtonColor = false
	if Props.Text == nil then
		Props.Text = ""
	end
	if Props.TextXAlignment == nil then
		Props.TextXAlignment = Enum.TextXAlignment.Center
	end
	return Text(Props, Children)
end

local function Line(Props)
	Props.BorderSizePixel = 0
	Props.Size = Props.Size or UDim2.new(1, 0, 0, 1)
	return Create("Frame", Props)
end

local function Shadow(Parent, Grow, Offset, Transparency, ZIndex)
	return Create("ImageLabel", {
		Name = "Shadow",
		Parent = Parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, Offset or 6),
		Size = UDim2.new(1, Grow, 1, Grow),
		BackgroundTransparency = 1,
		ZIndex = ZIndex or 0,
		Image = Assets.Shadow,
		ImageColor3 = Grey(0),
		ImageTransparency = Transparency or 0.5,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = ShadowSlice,
	})
end

local function Image(Props)
	Props.BackgroundTransparency = Props.BackgroundTransparency or 1
	Props.ScaleType = Props.ScaleType or Enum.ScaleType.Fit
	return Create("ImageLabel", Props)
end

local function TextWidth(Content, Size)
	local Ok, Bounds = pcall(TextService.GetTextSize, TextService, Content, Size, Enum.Font.GothamBold, Vector2.new(10000, 100))
	return Ok and Bounds.X or #Content * Size * 0.6
end

local function TextHeight(Content, Size, Width)
	local Ok, Bounds = pcall(TextService.GetTextSize, TextService, Content, Size, Enum.Font.GothamMedium, Vector2.new(Width, 10000))
	return Ok and Bounds.Y or Size
end

local InvisibleCharacters = { 0x200B, 0x200C, 0x200D, 0x2060, 0xFEFF }

local function HiddenName()
	local Parts = table.create(16)
	for Index = 1, 16 do
		Parts[Index] = utf8.char(InvisibleCharacters[math.random(#InvisibleCharacters)])
	end
	return table.concat(Parts)
end

local function Mount(Gui)
	Gui.Name = HiddenName()
	local Protect = (syn and syn.protect_gui) or protect_gui or protectgui
	if Protect then
		pcall(Protect, Gui)
	end
	local Candidates = {
		function()
			return game:GetService("CoreGui")
		end,
		function()
			return gethui()
		end,
		function()
			return LocalPlayer:WaitForChild("PlayerGui")
		end,
	}
	for _, Resolve in ipairs(Candidates) do
		local Ok, Parent = pcall(Resolve)
		if Ok and typeof(Parent) == "Instance" and pcall(function()
			Gui.Parent = Parent
		end) and Gui.Parent == Parent then
			return Parent
		end
	end
	return nil
end

local function GlobalEnv()
	return (getgenv and getgenv()) or _G
end

local SetClipboard = setclipboard or toclipboard or (Clipboard and Clipboard.set)
local GetClipboard = getclipboard or (Clipboard and Clipboard.get)

local Files = {
	Read = readfile,
	Write = writefile,
	Exists = isfile,
	Delete = delfile,
	List = listfiles,
	MakeFolder = makefolder,
	IsFolder = isfolder,
}

local function EnsureFolder(Path)
	if not (Files.MakeFolder and Files.IsFolder) then
		return
	end
	local Built = ""
	for Part in Path:gmatch("[^/\\]+") do
		Built = Built == "" and Part or (Built .. "/" .. Part)
		local Ok, Exists = pcall(Files.IsFolder, Built)
		if Ok and not Exists then
			pcall(Files.MakeFolder, Built)
		end
	end
end

local function ReadJson(Path)
	if not (Files.Read and Files.Exists) then
		return nil
	end
	local Ok, Exists = pcall(Files.Exists, Path)
	if not Ok or not Exists then
		return nil
	end
	local ReadOk, Source = pcall(Files.Read, Path)
	if not ReadOk then
		return nil
	end
	local DecodeOk, Data = pcall(HttpService.JSONDecode, HttpService, Source)
	return DecodeOk and Data or nil
end

local function WriteJson(Path, Data)
	if not Files.Write then
		return false
	end
	local Folder = Path:match("^(.*)[/\\]")
	if Folder then
		EnsureFolder(Folder)
	end
	local Ok, Source = pcall(HttpService.JSONEncode, HttpService, Data)
	return Ok and pcall(Files.Write, Path, Source) or false
end

local function Encode(Value)
	local Kind = typeof(Value)
	if Kind == "Color3" then
		return { __Color = ToHex(Value) }
	elseif Kind == "EnumItem" then
		return { __Enum = tostring(Value.EnumType), Name = Value.Name }
	elseif Kind == "table" then
		local Out = {}
		for Key, Item in next, Value do
			Out[Key] = Encode(Item)
		end
		return Out
	end
	return Value
end

local function Decode(Value)
	if type(Value) ~= "table" then
		return Value
	end
	if Value.__Color then
		return FromHex(Value.__Color)
	elseif Value.__Enum then
		local Ok, Item = pcall(function()
			return Enum[Value.__Enum][Value.Name]
		end)
		return Ok and Item or nil
	end
	local Out = {}
	for Key, Item in next, Value do
		Out[Key] = Decode(Item)
	end
	return Out
end

local PointerTypes = {
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.Touch] = true,
}

local MoveTypes = {
	[Enum.UserInputType.MouseMovement] = true,
	[Enum.UserInputType.Touch] = true,
}

local function Viewport()
	local Camera = workspace.CurrentCamera
	local Size = Camera and Camera.ViewportSize or Vector2.new(1920, 1080)
	local TopLeft, BottomRight = GuiService:GetGuiInset()
	return Size - TopLeft - BottomRight
end

local function Inside(Object, Point)
	if not Object or not Object.Parent then
		return false
	end
	local Pos, Size = Object.AbsolutePosition, Object.AbsoluteSize
	return Point.X >= Pos.X and Point.X <= Pos.X + Size.X and Point.Y >= Pos.Y and Point.Y <= Pos.Y + Size.Y
end

local function MousePoint()
	return UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
end

local function InputPoint(Input)
	return Vector2.new(Input.Position.X, Input.Position.Y)
end

local function ScaleOf(Object)
	local Scale = 1
	local Ancestor = Object.Parent
	while Ancestor and not Ancestor:IsA("LayerCollector") do
		local Scaler = Ancestor:FindFirstChildOfClass("UIScale")
		if Scaler then
			Scale *= Scaler.Scale
		end
		Ancestor = Ancestor.Parent
	end
	return Scale
end

local DragOutline = {}
DragOutline.__index = DragOutline

function DragOutline.new(Parent)
	local self = setmetatable({ Marks = {} }, DragOutline)

	local Frame = Create("Frame", {
		Name = "DragOutline",
		Parent = Parent,
		BackgroundColor3 = Grey(8),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 50,
	}, { Stroke(Grey(70)) })
	Create("ImageLabel", {
		Name = "Lines",
		Parent = Frame,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = Assets.Lines,
		ImageTransparency = 0.9,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(64, 64),
		ResampleMode = Enum.ResamplerMode.Pixelated,
		ZIndex = 50,
	})

	for _, Anchor in ipairs({ Vector2.new(0, 0), Vector2.new(1, 0), Vector2.new(0, 1), Vector2.new(1, 1) }) do
		for _, Size in ipairs({ UDim2.fromOffset(22, 2), UDim2.fromOffset(2, 22) }) do
			self.Marks[#self.Marks + 1] = Line({
				Name = "Corner",
				Parent = Frame,
				AnchorPoint = Anchor,
				Position = UDim2.fromScale(Anchor.X, Anchor.Y),
				Size = Size,
				ZIndex = 51,
			})
		end
	end

	self.Logo = Create("ImageLabel", {
		Name = "Logo",
		Parent = Frame,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -14),
		Size = UDim2.fromOffset(26, 26),
		BackgroundTransparency = 1,
		Image = Assets.Logo,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 51,
	})
	Gradient(self.Logo)
	self.Hint = Text({
		Name = "Hint",
		Parent = Frame,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 14),
		Size = UDim2.fromOffset(160, 16),
		Text = "Release to move",
		TextColor3 = Grey(200),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 51,
	})

	local Corner = Create("Frame", {
		Name = "Position",
		Parent = Frame,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(0, -6),
		Size = UDim2.fromOffset(104, 20),
		BackgroundColor3 = Grey(12),
		BorderSizePixel = 0,
		ZIndex = 52,
	}, { Stroke(Grey(44)) })
	self.Marks[#self.Marks + 1] = Line({ Name = "Edge", Parent = Corner, Size = UDim2.new(0, 2, 1, 0), ZIndex = 52 })
	self.Coords = Text({
		Name = "Value",
		Parent = Corner,
		Size = UDim2.fromScale(1, 1),
		RichText = true,
		TextSize = 10,
		TextColor3 = Grey(230),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 52,
	})

	self.Frame = Frame
	self.Active = false
	return self
end

function DragOutline:SetColor(Color)
	self.Logo.ImageColor3 = Color
	for _, Mark in ipairs(self.Marks) do
		Mark.BackgroundColor3 = Color
	end
end

function DragOutline:_Place(Point)
	self.Corner = Point
	self.Frame.Position = UDim2.fromOffset(Point.X, Point.Y)
	self.Coords.Text = string.format("%s %d   %s %d", Dim("X"), math.floor(Point.X), Dim("Y"), math.floor(Point.Y))
end

function DragOutline:Begin(Window, Point, Limits)
	self.Active = true
	self.Window = Window
	self.Start = Point
	self.Origin = Window.AbsolutePosition
	self.Size = Window.AbsoluteSize
	self.Limits = Limits
	self.Mode = Limits and "Resize" or "Move"
	self.Hint.Text = Limits and "Release to resize" or "Release to move"
	self.Frame.Size = UDim2.fromOffset(self.Size.X, self.Size.Y)
	self:_Place(self.Origin)
	if Limits then
		self:_Stretch(self.Size)
	end
	self.Frame.Visible = true
end

function DragOutline:_Stretch(Size)
	self.Target = Size
	self.Frame.Size = UDim2.fromOffset(Size.X, Size.Y)
	local Units = Size / self.Limits.Scale
	self.Coords.Text = string.format("%s %d   %s %d", Dim("W"), math.floor(Units.X + 0.5), Dim("H"), math.floor(Units.Y + 0.5))
end

function DragOutline:Move(Point)
	if not self.Active then
		return
	end
	if self.Mode == "Resize" then
		local Limits, Screen = self.Limits, Viewport()
		local Wanted = self.Size + (Point - self.Start)
		local Max = Vector2.new(math.min(Limits.Max.X, Screen.X - self.Origin.X), math.min(Limits.Max.Y, Screen.Y - self.Origin.Y))
		local Size = Vector2.new(
			math.floor(math.clamp(Wanted.X, Limits.Min.X, math.max(Max.X, Limits.Min.X))),
			math.floor(math.clamp(Wanted.Y, Limits.Min.Y, math.max(Max.Y, Limits.Min.Y)))
		)
		if Size ~= self.Target then
			self:_Stretch(Size)
		end
		return
	end
	local Screen, Size = Viewport(), self.Size
	local Target = self.Origin + (Point - self.Start)
	Target = Vector2.new(
		math.clamp(Target.X, 0, math.max(Screen.X - Size.X, 0)),
		math.clamp(Target.Y, 0, math.max(Screen.Y - Size.Y, 0))
	)
	if Target ~= self.Corner then
		self:_Place(Target)
	end
end

function DragOutline:Finish(Info)
	if not self.Active then
		return
	end
	self.Active = false
	self.Frame.Visible = false
	local Window = self.Window
	self.Window = nil
	if not Window or not Window.Parent then
		return
	end
	if self.Mode == "Resize" then
		local Grow = self.Target - self.Size
		local Limits = self.Limits
		self.Limits = nil
		if Grow.Magnitude < 1 then
			return
		end
		local Outer = math.max(ScaleOf(Window), 0.01)
		local Units = self.Target / Limits.Scale
		local Current = Window.Position
		Tween(Window, Info, {
			Size = UDim2.fromOffset(math.floor(Units.X + 0.5), math.floor(Units.Y + 0.5)),
			Position = UDim2.new(Current.X.Scale, Current.X.Offset + Grow.X / 2 / Outer, Current.Y.Scale, Current.Y.Offset + Grow.Y / 2 / Outer),
		})
		if Limits.Done then
			Limits.Done(Units)
		end
		return
	end
	local Delta = self.Corner - self.Origin
	if Delta.Magnitude < 1 then
		return
	end
	local Ratio = 1 / math.max(ScaleOf(Window), 0.01)
	local Current = Window.Position
	Tween(Window, Info, {
		Position = UDim2.new(Current.X.Scale, Current.X.Offset + Delta.X * Ratio, Current.Y.Scale, Current.Y.Offset + Delta.Y * Ratio),
	})
end

function DragOutline:Cancel()
	self.Active = false
	self.Window = nil
	self.Limits = nil
	self.Frame.Visible = false
end

function DragOutline:Destroy()
	self:Cancel()
	self.Frame:Destroy()
end

local Library = {}
Library.__index = Library

local Tab = {}
Tab.__index = Tab

local Container = {}
Container.__index = Container

local Section = setmetatable({}, { __index = Container })
Section.__index = Section

local Group = setmetatable({}, { __index = Container })
Group.__index = Group

Library.Presets = Presets
Library.Fonts = FontFamilies
Library.Icons = Icons

local Layout = {
	Width = 600,
	Height = 540,
	MinWidth = 480,
	MinHeight = 320,
	TopBar = 38,
	Tabs = 28,
	Footer = 26,
	Margin = 10,
	Column = 8,
	SectionGap = 6,
	SubTabs = 30,
}

local Fast = 0.6

local Defaults = {
	Title = "Umbrella",
	ToggleKey = Enum.KeyCode.RightShift,
	Folder = "Umbrella",
	FooterLeft = "",
	FooterRight = "",
	Theme = nil,
	Watermark = true,
	KeybindList = true,
	Notifications = true,
	Settings = true,
	Intro = true,
	IntroDuration = 2.4,
	IntroText = nil, -- line under the name, FooterLeft when empty
}

-- full body character that stands next to the menu until somebody picks another picture
local DefaultPicture = "16289982208"

-- saved files from the first version of the library use other colours and sizes
local SaveVersion = 2

function Library.new(Config)
	Config = Config or {}
	for Key, Value in next, Defaults do
		if Config[Key] == nil then
			Config[Key] = Value
		end
	end

	local Env = GlobalEnv()
	local Previous = rawget(Env, "UmbrellaLibrary")
	if type(Previous) == "table" and type(Previous.Destroy) == "function" then
		pcall(Previous.Destroy, Previous)
	end

	local self = setmetatable({}, Library)
	self.Config = Config
	self.Maid = Maid.new()
	self.Destroyed = false
	self.Visible = false
	self.Painters = {}
	self.Tabs = {}
	self.TabMap = {}
	self.Flags = {}
	self.Elements = {}
	self.Keybinds = {}
	self.Toasts = {}
	self.Theme = table.clone(Presets.Umbrella)
	self.Preset = "Umbrella"
	self.Rounding = 0
	self.FontName = "Montserrat"
	self.NotificationsEnabled = Config.Notifications
	self.KeybindListEnabled = Config.KeybindList
	Motion.Enabled, Motion.Speed, Motion.Easing, Motion.Direction, Motion.Style = true, 0.25, "Quad", "Out", "Scale"
	self.Anim = Motion
	self.Presented = setmetatable({}, { __mode = "k" })
	self.Twins = setmetatable({}, { __mode = "k" })
	self.Fading = setmetatable({}, { __mode = "k" })
	self.Settings = {
		Draggable = true,
		Blur = false,
		Sounds = Config.Sounds ~= false,
		NotifySounds = Config.Sounds ~= false,
		Volume = 50,
		ClickSound = "Soft",
		NotifySide = "Right",
		NotifyTime = 5,
		NotifyTimer = true,
		Scale = tonumber(Config.Scale) or 1,
		Width = Layout.Width,
		Height = Layout.Height,
		Weather = Config.Weather or "Off",
		WeatherColor = typeof(Config.WeatherColor) == "Color3" and Config.WeatherColor or nil,
		ShowUser = true,
		ShowFps = true,
		ShowPing = true,
		ShowTime = true,
		ListModes = true,
		ListKeys = true,
		ListActiveOnly = false,
		ListHideEmpty = true,
		Backdrop = Config.Backdrop or "Stars",
		MusicLine = true,
		ServerList = false,
		ServerHideFull = false,
		Skipped = {},
	}
	self.Style = { Lines = true, Strength = 5, Transparency = 0, PictureOn = true, Picture = DefaultPicture, PictureFit = "Outside right", PictureStrength = 100, PictureSize = 100, PictureShift = 0 }

	SetFontFamily(FontFamilies.Montserrat)

	local SavedTheme = ReadJson(self:_Path("theme.json"))
	if type(SavedTheme) == "table" and SavedTheme.Version == SaveVersion then
		self:_ApplyThemeData(Decode(SavedTheme), true)
	end
	if type(Config.Theme) == "table" then
		for Slot, Color in next, Config.Theme do
			if typeof(Color) == "Color3" and self.Theme[Slot] then
				self.Theme[Slot] = Color
			end
		end
	end

	self.Gui = self.Maid:Give(Create("ScreenGui", {
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 100,
	}))

	self.Popups = Create("Frame", {
		Name = "Popups",
		Parent = self.Gui,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 20,
	})
	self.PopupScale = Create("UIScale", { Parent = self.Popups })

	self.Outline = self.Maid:Give(DragOutline.new(self.Gui))
	self:_Painter(function()
		self.Outline:SetColor(self.Theme.Accent)
	end)

	self:_BuildWeather()
	self:_BuildWindow()
	self:_BuildPicture()
	self:_BuildBackdrop()
	self:_BuildMusicLine()
	self:_BuildTooltip()
	self:_BuildNotifications()
	self:_BuildWatermark()
	self:_BuildKeybindList()
	self:_BindInput()

	Mount(self.Gui)

	if Config.Settings then
		self:_BuildSettings()
	end

	Env.UmbrellaLibrary = self

	task.defer(function()
		if not self.Destroyed then
			self:_LoadSettings()
			if Config.Intro then
				self:_PlayIntro()
			else
				self:Show()
			end
		end
	end)
	return self
end

function Library:_Path(Name)
	return self.Config.Folder .. "/" .. Name
end

function Library:_Connect(Signal, Callback)
	return self.Maid:Give(Signal:Connect(Callback))
end

function Library:_Painter(Paint)
	self.Painters[#self.Painters + 1] = Paint
	Paint(true)
	return Paint
end

function Library:_Unpaint(Paint)
	local Index = table.find(self.Painters, Paint)
	if Index then
		table.remove(self.Painters, Index)
	end
end

function Library:_Skin(Object, Map)
	return self:_Painter(function()
		local Theme = self.Theme
		for Property, Value in next, Map do
			if type(Value) == "function" then
				Object[Property] = Value(Theme)
			else
				Object[Property] = Theme[Value]
			end
		end
	end)
end

function Library:_Set(Object, Instant, Goals)
	local Running = self.Fading[Object]
	if Instant then
		-- a fade that is still running would put the old colour back
		if Running then
			Running:Cancel()
			self.Fading[Object] = nil
		end
		for Property, Value in next, Goals do
			Object[Property] = Value
		end
	else
		self.Fading[Object] = Tween(Object, Fast, Goals)
	end
end

function Library:_Info(Multiplier, Style, Direction)
	return MotionInfo(Multiplier, Style, Direction)
end

-- A CanvasGroup can fade as one piece but makes text blurry, so its children
-- only live in there during the fade and sit in a normal frame the rest of the time.
function Library:_Flatten(Canvas, Flat)
	local Twin = self.Twins[Canvas]
	if not Twin then
		if not Flat then
			return
		end
		Twin = Create("Frame", {
			Name = "Static",
			Parent = Canvas.Parent,
			AnchorPoint = Canvas.AnchorPoint,
			Position = Canvas.Position,
			Size = Canvas.Size,
			ZIndex = Canvas.ZIndex,
			LayoutOrder = Canvas.LayoutOrder,
			BackgroundColor3 = Canvas.BackgroundColor3,
			BackgroundTransparency = Canvas.BackgroundTransparency,
			BorderSizePixel = 0,
			Visible = false,
		})
		for _, Property in ipairs({ "BackgroundColor3", "BackgroundTransparency" }) do
			Canvas:GetPropertyChangedSignal(Property):Connect(function()
				Twin[Property] = Canvas[Property]
			end)
		end
		self.Twins[Canvas] = Twin
	end
	if Twin.Visible == Flat then
		return
	end
	local From, To = Flat and Canvas or Twin, Flat and Twin or Canvas
	for _, Child in ipairs(From:GetChildren()) do
		Child.Parent = To
	end
	if not Flat then
		Canvas.GroupTransparency = 0
	end
	Canvas.Visible = not Flat
	Twin.Visible = Flat
end

function Library:_Present(Root, Canvas, Glow, GlowTransparency, Visible)
	if Visible and Root.Visible and self.Presented[Root] == true then
		return
	end
	local Token = {}
	local Info = self:_Info(Visible and 1 or 0.8, nil, Visible and "Out" or "In")
	if Visible then
		if not Root.Visible then
			self:_Flatten(Canvas, false)
			Canvas.GroupTransparency = 1
			Glow.ImageTransparency = 1
			Root.Visible = true
		elseif self.Twins[Canvas] and self.Twins[Canvas].Visible then
			self.Presented[Root] = true
			return
		end
		self.Presented[Root] = Token
		Tween(Canvas, Info, { GroupTransparency = 0 })
		Tween(Glow, Info, { ImageTransparency = GlowTransparency })
		task.delay(Info.Time, function()
			if self.Presented[Root] == Token and not self.Destroyed then
				self:_Flatten(Canvas, true)
				self.Presented[Root] = true
			end
		end)
		return
	end
	if not Root.Visible then
		return
	end
	self.Presented[Root] = Token
	self:_Flatten(Canvas, false)
	Tween(Canvas, Info, { GroupTransparency = 1 })
	Tween(Glow, Info, { ImageTransparency = 1 })
	task.delay(Info.Time, function()
		if self.Presented[Root] == Token then
			Root.Visible = false
		end
	end)
end

local SoundVolumes = { Click = 0.7, Notify = 1 }

function Library:_Play(Name)
	local Settings = self.Settings
	local Enabled = Settings.Sounds
	if Name == "Notify" then
		Enabled = Settings.NotifySounds
	end
	if not Enabled or self.Destroyed then
		return
	end
	self.SoundCache = self.SoundCache or {}
	local Sound = self.SoundCache[Name]
	if not Sound then
		Sound = Create("Sound", { Name = Name, Parent = self.Gui })
		self.SoundCache[Name] = Sound
	end
	Sound.SoundId = Name == "Click" and (ClickSounds[Settings.ClickSound] or ClickSounds.Soft) or Assets[Name]
	Sound.Volume = SoundVolumes[Name] * Settings.Volume / 100
	pcall(SoundService.PlayLocalSound, SoundService, Sound)
end

function Library:_Click()
	self:_Play("Click")
end

-- faint diagonal lines behind everything
function Library:_Hatch(Parent, ZIndex, Temporary)
	local Lines = Image({
		Name = "Hatch",
		Parent = Parent,
		Size = UDim2.fromScale(1, 1),
		Image = Assets.Lines,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(64, 64),
		ResampleMode = Enum.ResamplerMode.Pixelated,
		ZIndex = ZIndex or 0,
	})
	local function Paint()
		local Style = self.Style
		Lines.Visible = Style.Lines
		Lines.ImageColor3 = Emphasis(self.Theme)
		Lines.ImageTransparency = 1 - Style.Strength / 100
	end
	if Temporary then
		Paint()
	else
		self:_Painter(Paint)
	end
	return Lines, Paint
end

function Library:_Shadow(Parent, Grow, Offset, Transparency, ZIndex)
	local Glow = Shadow(Parent, Grow, Offset, Transparency, ZIndex)
	Glow.ImageColor3 = self.Theme.Shadow
	return Glow
end

function Library:_Fit(Frame, Source, Extra)
	local function Update()
		local Height = Source.AbsoluteSize.Y / math.max(ScaleOf(Source), 0.01)
		local Size = Frame.Size
		Frame.Size = UDim2.new(Size.X.Scale, Size.X.Offset, 0, math.floor(Extra + Height + 0.5))
	end
	self:_Connect(Source:GetPropertyChangedSignal("AbsoluteSize"), Update)
	Update()
end

function Library:_Icon(Icon)
	if type(Icon) == "number" then
		return "rbxassetid://" .. Icon
	end
	if type(Icon) == "string" and Icon ~= "" then
		if Icons[Icon] then
			return "rbxassetid://" .. Icons[Icon]
		end
		if Icon:match("^%d+$") then
			return "rbxassetid://" .. Icon
		end
		return Icon
	end
	return ""
end

function Library:_BuildWindow()
	local Window = Create("Frame", {
		Name = "Window",
		Parent = self.Gui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(Layout.Width, Layout.Height),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 1,
	})
	self.Window = Window
	self.WindowScale = Create("UIScale", { Parent = Window })

	local Body = Create("Frame", {
		Name = "Body",
		Parent = Window,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})
	self.Body = Body
	self.PopScale = Create("UIScale", { Parent = Body })

	self.WindowShadow = Shadow(Body, 130, 12, 0.1, 0)
	self:_Skin(self.WindowShadow, { ImageColor3 = "Shadow" })

	local Canvas = Create("CanvasGroup", {
		Name = "Canvas",
		Parent = Body,
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		ZIndex = 1,
	})
	self.Canvas = Canvas
	self:_Painter(function()
		Canvas.BackgroundColor3 = self.Theme.Background
		Canvas.BackgroundTransparency = self.Style.Transparency / 100
	end)
	self:_Hatch(Canvas)

	local Border = Create("Frame", {
		Name = "Border",
		Parent = Body,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
	})
	self.BorderStroke = Stroke()
	self.BorderStroke.Parent = Border
	self:_Skin(self.BorderStroke, { Color = "Outline" })

	local TopLine = Line({ Name = "Accent", Parent = Canvas, Size = UDim2.new(1, 0, 0, 2), ZIndex = 3 })
	self:_Skin(TopLine, { BackgroundColor3 = "Accent" })

	self:_BuildTopBar(Canvas)

	self.TabBar = Create("ScrollingFrame", {
		Name = "Tabs",
		Parent = Canvas,
		Position = UDim2.fromOffset(Layout.Margin, Layout.TopBar),
		Size = UDim2.new(1, -Layout.Margin * 2, 0, Layout.Tabs),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollingDirection = Enum.ScrollingDirection.X,
	}, { List(Enum.FillDirection.Horizontal, 1) })

	local Pages = Create("Frame", {
		Name = "Pages",
		Parent = Canvas,
		Position = UDim2.fromOffset(Layout.Margin, Layout.TopBar + Layout.Tabs),
		Size = UDim2.new(1, -Layout.Margin * 2, 1, -(Layout.TopBar + Layout.Tabs + Layout.Footer)),
		ClipsDescendants = true,
	})
	self.Pages = Pages
	local PagesStroke = Stroke()
	PagesStroke.Parent = Pages
	self:_Painter(function()
		Pages.BackgroundColor3 = Lift(self.Theme.Background, -4)
		Pages.BackgroundTransparency = self:_Glass(0.9)
		PagesStroke.Color = self.Theme.Divider
	end)
	self:_Hatch(Pages)

	local function Footer(Name, Content, Right)
		local Label = Text({
			Name = Name,
			Parent = Canvas,
			AnchorPoint = Vector2.new(Right and 1 or 0, 1),
			Position = UDim2.new(Right and 1 or 0, Right and -12 or 12, 1, 0),
			Size = UDim2.new(0.5, -16, 0, Layout.Footer),
			Text = Content,
			TextSize = 10,
			RichText = true,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Right and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left,
		})
		self:_Skin(Label, { TextColor3 = function(Theme)
			return Faint(Theme, 0.41)
		end })
		return Label
	end
	self.FooterLeft = Footer("FooterLeft", self.Config.FooterLeft, false)
	self.FooterRight = Footer("FooterRight", self.Config.FooterRight, true)

	self:_BuildGrip(Canvas)
end

function Library:_BuildTopBar(Parent)
	local TopBar = Create("Frame", {
		Name = "TopBar",
		Parent = Parent,
		Size = UDim2.new(1, 0, 0, Layout.TopBar),
		BackgroundTransparency = 1,
		Active = true,
	})
	self.TopBar = TopBar

	local Logo = Image({ Name = "Logo", Parent = TopBar, Position = UDim2.fromOffset(12, 11), Size = UDim2.fromOffset(18, 18), Image = Assets.Logo })
	Gradient(Logo)
	self:_Skin(Logo, { ImageColor3 = "Accent" })

	local Title = Text({
		Name = "Title",
		Parent = TopBar,
		Position = UDim2.fromOffset(38, 2),
		Size = UDim2.new(1, -220, 0, 36),
		Text = self.Config.Title,
		TextSize = 13,
		FontFace = Fonts.Bold,
		RichText = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	self:_Skin(Title, { TextColor3 = Emphasis })

	self.SearchBox, self.SearchInput = self:_SearchField(TopBar, {
		Name = "Search",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 10),
		Size = UDim2.fromOffset(150, 20),
	}, "Search", function(Query)
		self:_Filter(Query)
	end)
end

-- small box with a magnifier, shared by the top bar, dropdowns and AddSearch
function Library:_SearchField(Parent, Props, Placeholder, OnChange)
	Props.Parent = Parent
	local ZIndex = Props.ZIndex or 1
	local Box = Create("Frame", Props)
	local BoxStroke = Stroke()
	BoxStroke.Parent = Box
	local Icon = Image({
		Name = "Icon",
		Parent = Box,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 7, 0.5, 0),
		Size = UDim2.fromOffset(10, 10),
		Image = Assets.Search,
		ZIndex = ZIndex,
	})
	local Input = Text({
		Class = "TextBox",
		Name = "Input",
		Parent = Box,
		Position = UDim2.fromOffset(23, 0),
		Size = UDim2.new(1, -29, 1, 0),
		PlaceholderText = Placeholder or "Search",
		TextSize = 10,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		ZIndex = ZIndex,
	})
	local Focused = false
	local function Paint(Instant)
		local Theme = self.Theme
		Box.BackgroundColor3 = Theme.Inline
		Icon.ImageColor3 = Muted(Theme)
		Input.TextColor3 = Soft(Theme)
		Input.PlaceholderColor3 = Faint(Theme, 0.41)
		self:_Set(BoxStroke, Instant, { Color = Focused and Theme.Accent or Theme.Divider })
	end
	self:_Painter(Paint)
	self:_Connect(Input.Focused, function()
		Focused = true
		Paint(false)
	end)
	self:_Connect(Input.FocusLost, function()
		Focused = false
		Paint(false)
	end)
	self:_Connect(Input:GetPropertyChangedSignal("Text"), function()
		OnChange(Input.Text)
	end)
	return Box, Input
end

function Library:_BuildGrip(Parent)
	local Grip = Create("Frame", {
		Name = "Grip",
		Parent = Parent,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -3, 1, -3),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 3,
	})
	local Bracket = Create("Frame", {
		Name = "Bracket",
		Parent = Grip,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(9, 9),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
	local Bars = {
		Line({ Name = "Bottom", Parent = Bracket, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.new(1, 0, 0, 2), ZIndex = 3 }),
		Line({ Name = "Right", Parent = Bracket, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.new(0, 2, 1, 0), ZIndex = 3 }),
	}
	local Hovered, Held = false, false
	local function Paint(Instant)
		local Theme = self.Theme
		local Color = Held and Theme.Accent or (Hovered and Theme.Font or Faint(Theme, 0.4))
		for _, Bar in ipairs(Bars) do
			self:_Set(Bar, Instant, { BackgroundColor3 = Color })
		end
		self:_Set(Bracket, Instant, { Size = (Hovered or Held) and UDim2.fromOffset(11, 11) or UDim2.fromOffset(9, 9) })
	end
	self:_Painter(Paint)

	self:_Connect(Grip.MouseEnter, function()
		Hovered = true
		Paint(false)
	end)
	self:_Connect(Grip.MouseLeave, function()
		Hovered = false
		Paint(false)
	end)

	local LastPress = 0
	self:_Connect(Grip.InputBegan, function(Input)
		if not PointerTypes[Input.UserInputType] or not self.Visible or self.Outline.Active then
			return
		end
		local Now = os.clock()
		if Now - LastPress < 0.3 then
			LastPress = 0
			self:SetSize(Layout.Width, Layout.Height)
			return
		end
		LastPress = Now
		self:ClosePopups()
		local Scale = math.max(ScaleOf(self.Window) * self.WindowScale.Scale, 0.01)
		Held = true
		Paint(false)
		self.Outline:Begin(self.Window, InputPoint(Input), {
			Scale = Scale,
			Min = Vector2.new(Layout.MinWidth, Layout.MinHeight) * Scale,
			Max = Viewport(),
			Done = function(Units)
				self.Settings.Width = math.floor(Units.X + 0.5)
				self.Settings.Height = math.floor(Units.Y + 0.5)
				self:_SaveSettings()
			end,
		})
	end)
	self.ReleaseGrip = function()
		Held = false
		Paint(false)
	end
	self.Grip = Grip
end

function Library:SetFooter(Left, Right)
	if Left ~= nil then
		self.FooterLeft.Text = Left
	end
	if Right ~= nil then
		self.FooterRight.Text = Right
	end
end

function Library:_NewPage(Name, Parent)
	local Page = Create("ScrollingFrame", {
		Name = Name,
		Parent = Parent,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})
	self:_Skin(Page, { ScrollBarImageColor3 = function(Theme)
		return Lift(Theme.Outline, 36)
	end })

	local Columns = {}
	local Gap = Layout.Column
	for _, Side in ipairs({ "Left", "Right" }) do
		Columns[Side] = Create("Frame", {
			Name = Side,
			Parent = Page,
			Position = Side == "Left" and UDim2.fromOffset(Gap, Gap) or UDim2.new(0.5, Gap / 2, 0, Gap),
			Size = UDim2.new(0.5, -Gap * 1.5, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, { List(nil, Layout.SectionGap), Padding(0, Gap, 0, 0) })
	end
	return Page, Columns
end

-- Builds the button and the page. The settings page goes through here too.
function Library:_CreateTab(Key, Label, Icon, Order)
	local TabObject = setmetatable({}, Tab)
	TabObject.Library = self
	TabObject.Name = Key
	TabObject.FlagName = Key
	TabObject.Sections = {}
	TabObject.SubTabs = {}
	TabObject.Order = 0

	local TabButton = Button({
		Name = Label,
		Parent = self.TabBar,
		Size = UDim2.fromOffset(90, Layout.Tabs),
		LayoutOrder = Order,
	})
	local Holder = Create("Frame", {
		Name = "Holder",
		Parent = TabButton,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
	}, { List(Enum.FillDirection.Horizontal, 7, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
	local IconLabel
	if Icon ~= "" then
		IconLabel = Image({ Name = "Icon", Parent = Holder, LayoutOrder = 1, Size = UDim2.fromOffset(16, 16), Image = Icon })
	end
	local NameLabel = Text({
		Name = "Label",
		Parent = Holder,
		LayoutOrder = 2,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = Label,
		TextSize = 12,
	})
	TabObject.Button = TabButton
	TabObject.Icon = IconLabel
	TabObject.TextWidth = TextWidth(Label, 12)

	TabObject.Root = Create("Frame", {
		Name = Label,
		Parent = self.Pages,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	})
	TabObject.Page, TabObject.Columns = self:_NewPage("Page", TabObject.Root)

	local Hovered = false
	local function Paint(Instant)
		local Theme = self.Theme
		local Active = self.ActiveTab == Key
		local Color = Active and Emphasis(Theme) or (Hovered and Soft(Theme) or Faint(Theme, 0.15))
		NameLabel.FontFace = Active and Fonts.Bold or Fonts.Medium
		TabButton.BackgroundColor3 = Lift(Theme.Hover, 2)
		self:_Set(TabButton, Instant, { BackgroundTransparency = Active and 0 or 1 })
		self:_Set(NameLabel, Instant, { TextColor3 = Color })
		if IconLabel then
			self:_Set(IconLabel, Instant, { ImageColor3 = Active and Theme.Accent or Color })
		end
	end
	TabObject.Paint = Paint
	self:_Painter(Paint)

	self:_Connect(TabButton.MouseEnter, function()
		Hovered = true
		Paint(false)
	end)
	self:_Connect(TabButton.MouseLeave, function()
		Hovered = false
		Paint(false)
	end)
	self:_Connect(TabButton.Activated, function()
		self:_Click()
		self:SelectTab(Key)
	end)
	return TabObject
end

function Library:AddTab(Options)
	if type(Options) == "string" then
		Options = { Name = Options }
	end
	local Name = Options.Name or Options.Title or ("Tab " .. (#self.Tabs + 1))
	local Icon = Options.Icon
	if Icon == nil then
		Icon = TabIcons[string.lower(Name)]
	end

	local TabObject = self:_CreateTab(Name, Name, self:_Icon(Icon), #self.Tabs + 1)
	self.Tabs[#self.Tabs + 1] = TabObject
	self.TabMap[Name] = TabObject
	self:_LayoutTabs()

	if not self.ActiveTab then
		self:SelectTab(Name, true)
	end
	return TabObject
end

function Library:_AllTabs()
	local All = table.clone(self.Tabs)
	All[#All + 1] = self.SettingsTab
	return All
end

-- Equal widths while the names fit. Long names take space from short ones,
-- then the icons go, and after that the row scrolls.
function Library:_LayoutTabs()
	local All = self:_AllTabs()
	if #All == 0 then
		return
	end
	local Room = self.Window.Size.X.Offset - Layout.Margin * 2 - (#All - 1)
	local function Measure(WithIcons)
		local Total, Widest = 0, 0
		for _, Item in ipairs(All) do
			local Width = Item.TextWidth + 16 + (WithIcons and Item.Icon and 23 or 0)
			Item.Needed = Width
			Total += Width
			Widest = math.max(Widest, Width)
		end
		return Total, Widest
	end

	local ShowIcons = true
	local Total, Widest = Measure(true)
	if Total > Room then
		ShowIcons = false
		Total, Widest = Measure(false)
	end
	local Equal = Room / #All
	local Spare = math.max(Room - Total, 0) / #All
	local X = 0
	for _, Item in ipairs(All) do
		local Width = Widest <= Equal and Equal or Item.Needed + Spare
		-- whole pixels, so the last tab still ends exactly at the edge
		local Left = math.floor(X + 0.5)
		X += Width
		Item.Button.Size = UDim2.fromOffset(math.floor(X + 0.5) - Left, Layout.Tabs)
		if Item.Icon then
			Item.Icon.Visible = ShowIcons
		end
	end
end

function Library:SelectTab(Name, Instant)
	local Target = Name == "__Settings" and self.SettingsTab or self.TabMap[Name]
	if not Target or self.ActiveTab == Name then
		return
	end
	self:ClosePopups()

	local Previous = self.ActiveTab
	if Previous and Previous ~= "__Settings" then
		self.LastTab = Previous
	end
	self.ActiveTab = Name

	for _, Other in ipairs(self:_AllTabs()) do
		Other.Paint(Instant)
		Other.Root.Visible = Other == Target
	end
	self:_SlideIn(Target.Root, Instant)

	if self.SearchInput.Text ~= "" then
		self:_Filter(self.SearchInput.Text)
	end
	if Target.OnSelect then
		Target.OnSelect()
	end
end

function Library:_SlideIn(Page, Instant)
	if Instant then
		Page.Position = UDim2.new()
		return
	end
	Page.Position = UDim2.fromOffset(0, 8)
	Tween(Page, self:_Info(1, "Quint", "Out"), { Position = UDim2.new() })
end

function Tab:_BuildSubBar()
	local Library = self.Library
	local Bar = Create("Frame", {
		Name = "SubTabs",
		Parent = self.Root,
		Position = UDim2.fromOffset(Layout.Column, 6),
		Size = UDim2.new(1, -Layout.Column * 2, 0, 24),
		BackgroundTransparency = 1,
	})
	local Rule = Line({ Name = "Line", Parent = Bar, Position = UDim2.fromScale(0, 1) })
	Library:_Skin(Rule, { BackgroundColor3 = "Divider" })
	self.SubBar = Create("Frame", {
		Name = "Holder",
		Parent = Bar,
		Size = UDim2.new(1, 0, 1, 1),
		BackgroundTransparency = 1,
	}, { List(Enum.FillDirection.Horizontal, 0) })
end

function Tab:AddSubTab(Name)
	if type(Name) == "table" then
		Name = Name.Name or Name.Title
	end
	Name = Name or ("Sub tab " .. (#self.SubTabs + 1))
	local Library = self.Library
	local First = #self.SubTabs == 0
	if First then
		self:_BuildSubBar()
		self.MainPage = self.Page
		self.Page.Visible = false
		if #self.Sections > 0 then
			-- sections that were added straight to the tab become the first sub tab
			self:_AddSub("General", self.MainPage, self.Columns, self.Sections)
		end
	end

	local Page, Columns = Library:_NewPage(Name, self.Root)
	return self:_AddSub(Name, Page, Columns, {})
end

function Tab:_AddSub(Name, Page, Columns, Sections)
	local Library = self.Library
	local Parent = self
	Page.Position = UDim2.fromOffset(0, Layout.SubTabs)
	Page.Size = UDim2.new(1, 0, 1, -Layout.SubTabs)
	Page.Visible = false

	local Sub = setmetatable({
		Library = Library,
		Name = self.Name,
		FlagName = self.Name .. "/" .. Name,
		SubName = Name,
		Page = Page,
		Columns = Columns,
		Sections = Sections,
		SubTabs = {},
		Order = #Sections,
	}, Tab)

	local SubButton = Button({
		Name = Name,
		Parent = self.SubBar,
		LayoutOrder = #self.SubTabs + 1,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = Name,
	}, { Padding(0, 1, 15, 15) })
	local Underline = Line({
		Name = "Underline",
		Parent = SubButton,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 1),
		Size = UDim2.new(1, 30, 0, 2),
	})
	local Hovered = false
	function Sub.PaintSub(Instant)
		local Theme = Library.Theme
		local Active = Parent.ActiveSub == Sub
		SubButton.FontFace = Active and Fonts.Bold or Fonts.Medium
		Underline.BackgroundColor3 = Theme.Accent
		Library:_Set(Underline, Instant, { BackgroundTransparency = Active and 0 or 1 })
		Library:_Set(SubButton, Instant, { TextColor3 = Active and Emphasis(Theme) or (Hovered and Soft(Theme) or Faint(Theme, 0.18)) })
	end
	Library:_Painter(Sub.PaintSub)
	Library:_Connect(SubButton.MouseEnter, function()
		Hovered = true
		Sub.PaintSub(false)
	end)
	Library:_Connect(SubButton.MouseLeave, function()
		Hovered = false
		Sub.PaintSub(false)
	end)
	Library:_Connect(SubButton.Activated, function()
		Library:_Click()
		self:SelectSubTab(Name)
	end)

	self.SubTabs[#self.SubTabs + 1] = Sub
	if not self.ActiveSub then
		self:SelectSubTab(Name, true)
	end
	return Sub
end

function Tab:SelectSubTab(Name, Instant)
	local Target
	for _, Sub in ipairs(self.SubTabs) do
		if Sub.SubName == Name then
			Target = Sub
		end
	end
	if not Target or self.ActiveSub == Target then
		return
	end
	self.Library:ClosePopups()
	self.ActiveSub = Target
	for _, Sub in ipairs(self.SubTabs) do
		Sub.Page.Visible = Sub == Target
		Sub.PaintSub(Instant)
	end
	if not Instant then
		Target.Page.Position = UDim2.fromOffset(0, Layout.SubTabs + 8)
		Tween(Target.Page, self.Library:_Info(1, "Quint", "Out"), { Position = UDim2.fromOffset(0, Layout.SubTabs) })
	end
	if Target.OnSelect then
		Target.OnSelect()
	end
end

function Library:_Register(Element)
	self.Elements[#self.Elements + 1] = Element
	if Element.Flag then
		self.Flags[Element.Flag] = Element
	end
	return Element
end

local function Contains(Content, Query)
	return Content ~= nil and string.find(string.lower(tostring(Content)), Query, 1, true) ~= nil
end

local function FilterSections(Sections, Query)
	local Any = false
	for _, SectionObject in ipairs(Sections) do
		local TitleMatch = Query == "" or Contains(SectionObject.Title, Query)
		local Found = TitleMatch
		for _, Element in ipairs(SectionObject.Elements) do
			if Element.Frame and not Element.Inline then
				local Match = TitleMatch or Contains(Element.Name, Query)
				Element.Frame.Visible = Match and not Element.Hidden
				Found = Found or Match
			end
		end
		SectionObject.Frame.Visible = Found and not SectionObject.Hidden
		if SectionObject.Reveal then
			SectionObject:Reveal(Query ~= "" and Found)
		end
		Any = Any or Found
	end
	return Any
end

function Library:_Filter(Query)
	Query = string.lower(Query or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local Current = self.ActiveTab == "__Settings" and self.SettingsTab or self.TabMap[self.ActiveTab]
	if not Current then
		return
	end
	if #Current.SubTabs == 0 then
		FilterSections(Current.Sections, Query)
		return
	end
	local First, ActiveHas
	for _, Sub in ipairs(Current.SubTabs) do
		if FilterSections(Sub.Sections, Query) then
			First = First or Sub
			ActiveHas = ActiveHas or Sub == Current.ActiveSub
		end
	end
	if First and not ActiveHas then
		Current:SelectSubTab(First.SubName)
	end
end

function Library:_BindInput()
	local Outline = self.Outline

	self:_Connect(self.TopBar.InputBegan, function(Input)
		if not PointerTypes[Input.UserInputType] or not self.Visible or not self.Settings.Draggable or Outline.Active then
			return
		end
		local Point = InputPoint(Input)
		if Inside(self.SearchBox, Point) then
			return
		end
		self:ClosePopups()
		Outline:Begin(self.Window, Point)
	end)

	self:_Connect(UserInputService.InputChanged, function(Input)
		if MoveTypes[Input.UserInputType] then
			if Outline.Active then
				Outline:Move(InputPoint(Input))
			end
			if self.Dragging then
				self.Dragging(InputPoint(Input))
			end
		end
	end)

	self:_Connect(UserInputService.InputEnded, function(Input)
		if PointerTypes[Input.UserInputType] then
			if Outline.Active then
				Outline:Finish(self:_Info(1.1, "Quint", "Out"))
				if self.ReleaseGrip then
					self.ReleaseGrip()
				end
			end
			if self.Dragging then
				local OnEnd = self.DragEnd
				self.Dragging = nil
				self.DragEnd = nil
				if OnEnd then
					OnEnd()
				end
			end
		end
	end)

	self:_Connect(UserInputService.InputBegan, function(Input, Processed)
		if PointerTypes[Input.UserInputType] or Input.UserInputType == Enum.UserInputType.MouseButton2 then
			local Point = InputPoint(Input)
			local Popup = self.Popup
			if Popup and not Inside(Popup.Frame, Point) and not (Popup.Anchor and Inside(Popup.Anchor, Point)) then
				self:ClosePopups()
			end
		end
		if Processed or self.Binding then
			return
		end
		if Input.KeyCode == self.Config.ToggleKey then
			self:Toggle()
		end
	end)

	self:_Connect(self.Window:GetPropertyChangedSignal("Size"), function()
		self:_LayoutTabs()
	end)

	local Camera = workspace.CurrentCamera
	if Camera then
		self:_Connect(Camera:GetPropertyChangedSignal("ViewportSize"), function()
			self:ClosePopups()
		end)
	end
end

function Library:_Drag(Callback, OnEnd)
	self.Dragging = Callback
	self.DragEnd = OnEnd
end

function Library:_MakeMovable(Frame, Handle)
	Handle = Handle or Frame
	Handle.InputBegan:Connect(function(Input)
		if not PointerTypes[Input.UserInputType] then
			return
		end
		local Start = InputPoint(Input)
		local Origin = Frame.Position
		local Ratio = 1 / math.max(ScaleOf(Frame), 0.01)
		self:_Drag(function(Point)
			local Delta = (Point - Start) * Ratio
			Frame.Position = UDim2.new(Origin.X.Scale, Origin.X.Offset + Delta.X, Origin.Y.Scale, Origin.Y.Offset + Delta.Y)
		end)
	end)
end

function Library:_OpenPopup(Frame, Anchor, OnClose)
	self:ClosePopups()
	self.Popup = { Frame = Frame, Anchor = Anchor, OnClose = OnClose }
end

function Library:ClosePopups()
	local Popup = self.Popup
	if not Popup then
		return
	end
	self.Popup = nil
	if Popup.OnClose then
		Popup.OnClose()
	end
end

function Library:_PlacePopup(Frame, Anchor, Width, Height, Gap)
	local Scale = math.max(self.PopupScale.Scale, 0.01)
	local Screen = Viewport()
	local Pos, Size = Anchor.AbsolutePosition, Anchor.AbsoluteSize
	local W, H = Width * Scale, Height * Scale
	local X = math.clamp(Pos.X + Size.X - W, 4, math.max(Screen.X - W - 4, 4))
	local Y = Pos.Y + Size.Y + (Gap or 4) * Scale
	if Y + H > Screen.Y - 4 then
		Y = Pos.Y - H - (Gap or 4) * Scale
	end
	Frame.Position = UDim2.fromOffset(X / Scale, Y / Scale)
	Frame.Size = UDim2.fromOffset(Width, Height)
end

function Library:_Reveal(Instant)
	local Canvas, Border, Body = self.Canvas, self.BorderStroke, self.Body
	local Style = self.Anim.Style
	self.RevealToken = {}
	local Token = self.RevealToken
	self:_SlidePicture(true)
	if Instant or not self.Anim.Enabled then
		self:_Flatten(Canvas, false)
		Canvas.GroupTransparency = 0
		Border.Transparency = 0
		self.WindowShadow.ImageTransparency = 0.1
		self.PopScale.Scale = 1
		Body.Position = UDim2.new()
		self:_Flatten(Canvas, true)
		return
	end
	self:_Flatten(Canvas, false)
	Canvas.GroupTransparency = 1
	Border.Transparency = 1
	self.WindowShadow.ImageTransparency = 1
	self.PopScale.Scale = Style == "Scale" and 0.94 or 1
	Body.Position = Style == "Slide" and UDim2.fromOffset(0, 18) or UDim2.new()
	local Info = self:_Info(1.4)
	Tween(Canvas, Info, { GroupTransparency = 0 })
	Tween(Border, Info, { Transparency = 0 })
	Tween(self.WindowShadow, Info, { ImageTransparency = 0.1 })
	Tween(self.PopScale, Info, { Scale = 1 })
	Tween(Body, Info, { Position = UDim2.new() })
	task.delay(Info.Time, function()
		if self.RevealToken == Token and self.Visible and not self.Destroyed then
			self:_Flatten(Canvas, true)
		end
	end)
end

function Library:Show(Instant)
	if self.Destroyed or self.Visible or self.InIntro then
		return
	end
	self.Visible = true
	if not self.ActiveTab then
		self:SelectTab("__Settings", true)
	end
	self.Window.Visible = true
	self:_Reveal(Instant == true)
	self:_UpdateBlur()
end

function Library:Hide()
	if self.Destroyed or not self.Visible then
		return
	end
	self.Visible = false
	self:ClosePopups()
	self.Outline:Cancel()
	self:_HideTooltip()
	self:_UpdateBlur()
	self.RevealToken = nil
	if not self.Anim.Enabled then
		self.Window.Visible = false
		return
	end
	self:_SlidePicture(false)
	self:_Flatten(self.Canvas, false)
	local Style = self.Anim.Style
	local Info = self:_Info(1, nil, "In")
	Tween(self.Canvas, Info, { GroupTransparency = 1 })
	Tween(self.BorderStroke, Info, { Transparency = 1 })
	Tween(self.WindowShadow, Info, { ImageTransparency = 1 })
	if Style == "Scale" then
		Tween(self.PopScale, Info, { Scale = 0.94 })
	elseif Style == "Slide" then
		Tween(self.Body, Info, { Position = UDim2.fromOffset(0, 18) })
	end
	local Token = {}
	self.HideToken = Token
	task.delay(Info.Time, function()
		if not self.Destroyed and not self.Visible and self.HideToken == Token then
			self.Window.Visible = false
		end
	end)
end

function Library:Toggle()
	if self.Visible then
		self:Hide()
	else
		self:Show()
	end
end

function Library:_UpdateBlur()
	local Wanted = self.Visible and self.Settings.Blur
	if Wanted and not self.Blur then
		self.Blur = self.Maid:Give(Create("BlurEffect", { Size = 0, Parent = Lighting }))
	end
	local Blur = self.Blur
	if Blur then
		local Info = self:_Info(1.2)
		if Wanted then
			Blur.Enabled = true
		end
		Tween(Blur, Info, { Size = Wanted and 14 or 0 })
		if not Wanted then
			task.delay(Info.Time, function()
				if self.Blur == Blur and not (self.Visible and self.Settings.Blur) then
					Blur.Enabled = false
				end
			end)
		end
	end
end

function Library:SetSize(Width, Height, Instant)
	Width = math.max(math.floor(tonumber(Width) or Layout.Width), Layout.MinWidth)
	Height = math.max(math.floor(tonumber(Height) or Layout.Height), Layout.MinHeight)
	self.Settings.Width, self.Settings.Height = Width, Height
	self:ClosePopups()
	local Goal = UDim2.fromOffset(Width, Height)
	if Instant then
		self.Window.Size = Goal
	else
		Tween(self.Window, self:_Info(1.2, "Quint", "Out"), { Size = Goal })
	end
	self:_SaveSettings()
end

function Library:SetScale(Scale)
	Scale = math.clamp(Scale, 0.5, 1.5)
	self.Settings.Scale = Scale
	self.WindowScale.Scale = Scale
	self.PopupScale.Scale = Scale
	self:ClosePopups()
	self:_Sync()
end

local function Fire(Callback, ...)
	if type(Callback) == "function" then
		task.spawn(Callback, ...)
	end
end

local function Round(Value, Decimals)
	local Factor = 10 ^ (Decimals or 0)
	return math.floor(Value * Factor + 0.5) / Factor
end

function Library:_Hover(Object, Paint)
	local State = { On = false }
	self:_Connect(Object.MouseEnter, function()
		State.On = true
		Paint(false)
	end)
	self:_Connect(Object.MouseLeave, function()
		State.On = false
		Paint(false)
	end)
	return State
end

local function ReadableOn(Color)
	return Luma(Color) > 0.5 and Grey(18) or Grey(255)
end

-- Style: nil, "Quiet", "Primary", "Warning" or "Danger"
function Library:_Button(Parent, Props, Name, Style)
	Props.Name = Name
	Props.Parent = Parent
	Props.BackgroundTransparency = 0
	local Frame = Button(Props)
	Gradient(Frame)
	local Border = Stroke()
	Border.Parent = Frame
	local Label = Text({
		Name = "Label",
		Parent = Frame,
		Size = UDim2.fromScale(1, 1),
		Text = Name,
		FontFace = Fonts.Bold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = Frame.ZIndex,
	})

	local Item = { Frame = Frame, Label = Label, Style = Style }
	local Hover
	local function Paint(Instant)
		local Theme = self.Theme
		local Over = Hover and Hover.On
		local Fill = (Item.Style == "Primary" and Theme.Accent) or (Item.Style == "Warning" and Yellow) or (Item.Style == "Danger" and Red)
		if Fill then
			Border.Color = Lift(Fill, -50)
			Label.TextColor3 = ReadableOn(Fill)
			self:_Set(Frame, Instant, { BackgroundColor3 = Over and Lift(Fill, 14) or Fill })
			return
		end
		Border.Color = Lift(Theme.Outline, 6)
		self:_Set(Frame, Instant, { BackgroundColor3 = Lift(Theme.Hover, Over and 14 or 4) })
		self:_Set(Label, Instant, { TextColor3 = Item.Style == "Quiet" and not Over and Faint(Theme, 0.07) or Theme.Font })
	end
	self:_Painter(Paint)
	Hover = self:_Hover(Frame, Paint)

	function Item:SetStyle(NewStyle)
		self.Style = NewStyle
		Paint(true)
	end
	return Item
end

function Library:_Box(Parent, Props, Fill)
	local Class = Props.Class or "Frame"
	Props.Class = nil
	Props.Parent = Parent
	local Frame = Create(Class, Props)
	local Border = Stroke()
	Border.Parent = Frame
	self:_Skin(Frame, { BackgroundColor3 = Fill or "Inline" })
	self:_Skin(Border, { Color = "Outline" })
	return Frame, Border
end

-- frame with the grey header every section has
function Library:_Panel(Parent, Title, Order)
	local Frame = Create("Frame", {
		Name = Title,
		Parent = Parent,
		Size = UDim2.new(1, 0, 0, 22),
		LayoutOrder = Order,
		ClipsDescendants = true,
	})
	local Border = Stroke()
	Border.Parent = Frame
	local Header = Button({
		Name = "Header",
		Parent = Frame,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 0,
	})
	local Edge = Line({ Name = "Edge", Parent = Header, Size = UDim2.new(0, 2, 1, 0) })
	local Label = Text({
		Name = "Title",
		Parent = Header,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Text = Title,
		FontFace = Fonts.Bold,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	self:_Painter(function()
		local Theme = self.Theme
		Frame.BackgroundColor3 = Theme.Main
		Frame.BackgroundTransparency = self:_Glass(0.42)
		Border.Color = Lift(Theme.Outline, -10)
		Header.BackgroundColor3 = Lift(Theme.Main, 9)
		Header.BackgroundTransparency = (self.Scene or self.PictureInside) and 0.3 or 0
	end)
	return Frame, Header, Edge, Label
end

function Tab:_PickSide(Side)
	if Side == "Left" or Side == "Right" then
		return Side
	end
	return #self.Sections % 2 == 0 and "Left" or "Right"
end

function Tab:AddSection(Options)
	if type(Options) == "string" then
		Options = { Title = Options }
	end
	local Library = self.Library
	local Title = Options.Title or Options.Name or "Section"
	self.Order += 1

	local SectionObject = setmetatable({}, Section)
	SectionObject.Library = Library
	SectionObject.Tab = self
	SectionObject.Title = Title
	SectionObject.Elements = {}
	SectionObject.Order = 0
	SectionObject.Section = SectionObject
	SectionObject.Closed = Options.Closed == true

	local Frame, Header, Edge, Label = Library:_Panel(self.Columns[self:_PickSide(Options.Side)], Title, self.Order)
	SectionObject.Frame = Frame
	local Sign = Text({
		Name = "Sign",
		Parent = Header,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 0),
		Size = UDim2.new(0, 16, 1, 0),
		TextSize = 13,
		FontFace = Fonts.Bold,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	if Options.Description then
		Library:_Tooltip(Header, { Title = Title, Text = Options.Description })
	end

	local Items = Create("Frame", {
		Name = "Items",
		Parent = Frame,
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, { List(nil, 7), Padding(8, 10, 10, 10) })
	SectionObject.Items = Items

	local function IsOpen()
		return not SectionObject.Closed or SectionObject.Revealed
	end
	local function Resize(Instant)
		local Height = 22
		if IsOpen() then
			Height += math.floor(Items.AbsoluteSize.Y / math.max(ScaleOf(Items), 0.01) + 0.5)
		end
		Library:_Set(Frame, Instant, { Size = UDim2.new(1, 0, 0, Height) })
	end
	local function Paint(Instant)
		local Theme = Library.Theme
		local Open = IsOpen()
		Sign.Text = Open and "-" or "+"
		Sign.TextColor3 = Faint(Theme, 0.15)
		Library:_Set(Edge, Instant, { BackgroundColor3 = Open and Theme.Accent or Lift(Theme.Outline, 36) })
		Library:_Set(Label, Instant, { TextColor3 = Open and Theme.Font or Theme.Font:Lerp(Theme.Subtext, 0.78) })
	end
	Library:_Painter(Paint)
	Library:_Connect(Items:GetPropertyChangedSignal("AbsoluteSize"), function()
		Resize(true)
	end)

	function SectionObject:SetClosed(Closed)
		self.Closed = Closed == true
		Paint(false)
		Resize(false)
	end
	-- the search opens closed sections while something inside matches
	function SectionObject:Reveal(Wanted)
		if self.Revealed ~= Wanted then
			self.Revealed = Wanted
			Paint(true)
			Resize(true)
		end
	end
	Library:_Connect(Header.Activated, function()
		Library:_Click()
		Library:ClosePopups()
		SectionObject:SetClosed(not SectionObject.Closed)
	end)

	self.Sections[#self.Sections + 1] = SectionObject
	return SectionObject
end

function Tab:AddParagraph(Options)
	local Library = self.Library
	self.Order += 1

	local Frame, Header, Edge, Title = Library:_Panel(self.Columns[self:_PickSide(Options.Side)], Options.Title or "Paragraph", self.Order)
	Header.Active = false
	local Body = Text({
		Name = "Body",
		Parent = Frame,
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = Options.Text or "",
		TextWrapped = true,
		RichText = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, { Padding(8, 10, 10, 10) })
	Library:_Skin(Edge, { BackgroundColor3 = "Accent" })
	Library:_Skin(Title, { TextColor3 = "Font" })
	Library:_Skin(Body, { TextColor3 = "Subtext" })
	Library:_Fit(Frame, Body, 22)

	local Paragraph = { Frame = Frame }
	function Paragraph:Set(NewTitle, NewText)
		if NewTitle then
			Title.Text = NewTitle
		end
		if NewText then
			Body.Text = NewText
		end
	end
	self.Sections[#self.Sections + 1] = { Frame = Frame, Title = Options.Title or "", Elements = {} }
	return Paragraph
end

function Container:_Next()
	self.Order += 1
	return self.Order
end

function Container:_Add(Element, Options)
	local Library = self.Library
	local SectionObject = self.Section
	Element.Library = Library
	Element.Section = SectionObject
	Element.Name = Element.Name or Options.Name or Options.Text
	Element.Frame.LayoutOrder = self:_Next()
	if Options.Flag ~= false and Element.Value ~= nil then
		Element.Flag = Options.Flag or (SectionObject.Tab and (SectionObject.Tab.FlagName .. "/" .. SectionObject.Title .. "/" .. tostring(Element.Name)))
	end
	SectionObject.Elements[#SectionObject.Elements + 1] = Element
	Library:_Register(Element)
	if Options.Description then
		Library:_Tooltip(Element.Frame, {
			Title = Element.Name,
			Text = Options.Description,
			Left = Options.MetaLeft,
			Right = Options.MetaRight,
		})
	end
	function Element:SetVisible(Visible)
		self.Hidden = not Visible
		self.Frame.Visible = Visible
	end
	return Element
end

function Container:_Row(Name, Height)
	return Create("Frame", { Name = Name, Parent = self.Items, Size = UDim2.new(1, 0, 0, Height), BackgroundTransparency = 1 })
end

function Container:_Label(Parent, Name, Size)
	local Label = Text({
		Name = "Label",
		Parent = Parent,
		Size = Size or UDim2.new(1, 0, 0, 14),
		Text = Name,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	self.Library:_Skin(Label, { TextColor3 = Soft })
	return Label
end

-- Confirm = true, a text, or the same table Library:Confirm takes
local function ConfirmOptions(Value, Name, OnYes)
	local Options = type(Value) == "table" and table.clone(Value) or {}
	if type(Value) == "string" then
		Options.Text = Value
	end
	Options.Text = Options.Text or ("<font color=\"#FFFFFF\">" .. Name .. "</font> can get you banned. Do you still want to turn it on?")
	if Options.Remember == nil then
		Options.Remember = Name
	end
	Options.Callback = OnYes
	return Options
end

function Container:AddButton(Options)
	if type(Options) == "string" then
		Options = { Name = Options }
	end
	local Library = self.Library
	local Name = Options.Name or "Button"
	local Style = Options.Style or (Options.Primary and "Primary") or nil
	local Item = Library:_Button(self.Items, { Size = UDim2.new(1, 0, 0, 22) }, Name, Style)

	Library:_Connect(Item.Frame.Activated, function()
		Library:_Click()
		if Options.Confirm then
			Library:Confirm(ConfirmOptions(Options.Confirm, Name, function()
				Fire(Options.Callback)
			end))
			return
		end
		Fire(Options.Callback)
	end)

	local Element = { Frame = Item.Frame, Name = Name }
	function Element:SetText(Value)
		Item.Label.Text = Value
	end
	return self:_Add(Element, Options)
end

function Container:AddPrimaryButton(Options)
	if type(Options) == "string" then
		Options = { Name = Options }
	end
	Options.Primary = true
	return self:AddButton(Options)
end

function Container:AddToggle(Options)
	if type(Options) == "string" then
		Options = { Name = Options }
	end
	local Library = self.Library
	local Name = Options.Name or "Toggle"

	local Frame = Button({ Name = Name, Parent = self.Items, Size = UDim2.new(1, 0, 0, 15) })
	local Box = Create("Frame", { Name = "Box", Parent = Frame, Position = UDim2.fromOffset(1, 2), Size = UDim2.fromOffset(11, 11), BorderSizePixel = 0 })
	local BoxStroke = Stroke()
	BoxStroke.Parent = Box
	local BoxShade = Gradient(Box)
	local Label = Text({
		Name = "Label",
		Parent = Frame,
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Text = Name,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local Element = { Frame = Frame, Name = Name, Value = Options.Default == true, Type = "Toggle" }
	local Hover

	local function Paint(Instant)
		local Theme = Library.Theme
		local On = Element.Value
		local Over = Hover and Hover.On
		BoxShade.Enabled = On
		Library:_Set(Box, Instant, { BackgroundColor3 = On and Theme.Accent or Theme.Inline })
		Library:_Set(BoxStroke, Instant, { Color = On and Theme.Inline or Lift(Theme.Outline, Over and 40 or 12) })
		Library:_Set(Label, Instant, { TextColor3 = On and Theme.Font or (Over and Soft(Theme) or Theme.Subtext) })
	end
	Element.Paint = Paint
	Library:_Painter(Paint)
	Hover = Library:_Hover(Frame, Paint)

	function Element:Set(Value, Silent)
		Value = Value == true
		if Value == self.Value then
			return
		end
		self.Value = Value
		Paint(false)
		if self.OnChanged then
			self.OnChanged(Value)
		end
		if not Silent then
			Fire(Options.Callback, Value)
		end
	end
	function Element:Get()
		return self.Value
	end
	function Element:SetText(Value)
		Label.Text = Value
	end

	Library:_Connect(Frame.Activated, function()
		Library:_Click()
		if Options.Confirm and not Element.Value then
			Library:Confirm(ConfirmOptions(Options.Confirm, Name, function()
				Element:Set(true)
			end))
			return
		end
		Element:Set(not Element.Value)
	end)

	-- keybinds and colours that sit on the right of the toggle
	local Addons
	local function Addon()
		if not Addons then
			local Holder = Create("Frame", {
				Name = "Addons",
				Parent = Frame,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
			}, { List(Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
			Library:_Connect(Holder:GetPropertyChangedSignal("AbsoluteSize"), function()
				Label.Size = UDim2.new(1, -(28 + Holder.AbsoluteSize.X / math.max(ScaleOf(Holder), 0.01)), 1, 0)
			end)
			Addons = setmetatable({ Library = Library, Section = Element.Section, Order = 0, Items = Holder }, { __index = Container })
		end
		return Addons
	end
	function Element:AddKeybind(KeyOptions)
		KeyOptions = KeyOptions or {}
		KeyOptions.Inline = true
		KeyOptions.Name = KeyOptions.Name or Name
		if KeyOptions.Toggle == nil then
			KeyOptions.Toggle = Element
		elseif KeyOptions.Toggle == false then
			KeyOptions.Toggle = nil
		end
		return Addon():AddKeybind(KeyOptions)
	end
	function Element:AddColorPicker(ColorOptions)
		ColorOptions = ColorOptions or {}
		ColorOptions.Inline = true
		ColorOptions.Title = ColorOptions.Title or ColorOptions.Name or Name
		ColorOptions.Name = ColorOptions.Name or (Name .. " color")
		return Addon():AddColorPicker(ColorOptions)
	end

	return self:_Add(Element, Options)
end

Container.AddCheckbox = Container.AddToggle

-- dark bar with a gradient fill and the value in the middle
function Library:_FillBar(Parent, Props, Color)
	Props.Class = "TextButton"
	Props.AutoButtonColor = false
	Props.Text = ""
	local Track = self:_Box(Parent, Props)
	local Fill = Line({ Name = "Fill", Parent = Track, Size = UDim2.fromScale(0, 1) })
	Gradient(Fill)
	local Value = Text({
		Name = "Value",
		Parent = Track,
		Size = UDim2.fromScale(1, 1),
		TextSize = 10,
		FontFace = Fonts.Bold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeColor3 = Grey(0),
		TextStrokeTransparency = 0.65,
		ZIndex = 2,
	})
	self:_Painter(function()
		Fill.BackgroundColor3 = Color or SliderColor(self.Theme)
		Value.TextColor3 = Grey(255)
		-- the number can sit on a pale bar in light themes, so it needs a stronger outline there
		Value.TextStrokeTransparency = Luma(self.Theme.Inline) > 0.5 and 0.1 or 0.65
	end)
	return Track, Fill, Value
end

function Container:AddSlider(Options)
	local Library = self.Library
	local Name = Options.Name or "Slider"
	local Min, Max = Options.Min or 0, Options.Max or 100
	local Increment = Options.Increment
	local Decimals = Options.Decimals
	if Decimals == nil then
		Decimals = Increment and math.max(0, math.ceil(-math.log10(Increment) - 1e-9)) or 0
	end
	local Suffix = Options.Suffix or ""

	local Frame = self:_Row(Name, 33)
	self:_Label(Frame, Name)
	local Track, Fill, ValueLabel = Library:_FillBar(Frame, { Name = "Track", Position = UDim2.fromOffset(1, 17), Size = UDim2.new(1, -2, 0, 15) }, Options.Color)

	local Element = { Frame = Frame, Name = Name, Type = "Slider", Min = Min, Max = Max }
	Element.Value = Round(math.clamp(Options.Default or Min, Min, Max), Decimals)

	local function Format(Value)
		if Options.Format then
			return Options.Format(Value)
		end
		return string.format("%." .. Decimals .. "f", Value) .. Suffix
	end

	local function Update(Instant)
		local Alpha = Max == Min and 0 or (Element.Value - Min) / (Max - Min)
		ValueLabel.Text = Format(Element.Value)
		Library:_Set(Fill, Instant, { Size = UDim2.fromScale(Alpha, 1) })
	end
	Update(true)

	function Element:Set(Value, Silent)
		Value = tonumber(Value) or Min
		if Increment then
			Value = Min + math.floor((Value - Min) / Increment + 0.5) * Increment
		end
		Value = Round(math.clamp(Value, Min, Max), Decimals)
		if Value == self.Value then
			return
		end
		self.Value = Value
		Update(Library.Dragging ~= nil)
		if not Silent then
			Fire(Options.Callback, Value)
		end
	end
	function Element:Get()
		return self.Value
	end

	local function FromPoint(Point)
		local Left, Width = Track.AbsolutePosition.X, Track.AbsoluteSize.X
		local Alpha = Width > 0 and math.clamp((Point.X - Left) / Width, 0, 1) or 0
		Element:Set(Min + (Max - Min) * Alpha)
	end
	Library:_Connect(Track.InputBegan, function(Input)
		if PointerTypes[Input.UserInputType] then
			Library:_Drag(FromPoint)
			FromPoint(InputPoint(Input))
		end
	end)

	Options.MetaLeft = Options.MetaLeft or ("Range  " .. Format(Min) .. " to " .. Format(Max))
	Options.MetaRight = Options.MetaRight or ("Default  " .. Format(Element.Value))
	return self:_Add(Element, Options)
end

function Container:AddTextbox(Options)
	local Library = self.Library
	local Name = Options.Name or "Textbox"

	local Frame = self:_Row(Name, 38)
	self:_Label(Frame, Name)
	local Box, BoxStroke = Library:_Box(Frame, { Name = "Box", Position = UDim2.fromOffset(1, 17), Size = UDim2.new(1, -2, 0, 20) })
	local Input = Text({
		Class = "TextBox",
		Name = "Input",
		Parent = Box,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 1, 0),
		Text = Options.Default or "",
		PlaceholderText = Options.Placeholder or "",
		ClearTextOnFocus = Options.ClearOnFocus == true,
		ClipsDescendants = true,
	})
	Library:_Skin(Input, { TextColor3 = Soft, PlaceholderColor3 = function(Theme)
		return Faint(Theme, 0.45)
	end })

	local Element = { Frame = Frame, Name = Name, Value = Input.Text, Type = "Textbox" }
	function Element:Set(Value, Silent)
		Value = tostring(Value or "")
		Input.Text = Value
		self.Value = Value
		if not Silent then
			Fire(Options.Callback, Value, false)
		end
	end
	function Element:Get()
		return self.Value
	end

	Library:_Connect(Input.Focused, function()
		Tween(BoxStroke, Fast, { Color = Library.Theme.Accent })
	end)
	Library:_Connect(Input.FocusLost, function(Enter)
		Tween(BoxStroke, Fast, { Color = Library.Theme.Outline })
		local Value = Input.Text
		if Options.Numeric and not tonumber(Value) then
			Input.Text = Element.Value
			return
		end
		Element.Value = Value
		Fire(Options.Callback, Value, Enter)
	end)
	if Options.Numeric then
		Library:_Connect(Input:GetPropertyChangedSignal("Text"), function()
			local Clean = Input.Text:gsub("[^%d%.%-]", "")
			if Clean ~= Input.Text then
				Input.Text = Clean
			end
		end)
	end
	return self:_Add(Element, Options)
end

function Container:AddLabel(Options)
	if type(Options) == "string" then
		Options = { Text = Options }
	end
	local Label = Text({
		Name = "Label",
		Parent = self.Items,
		Size = UDim2.new(1, 0, 0, 14),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = Options.Text or "",
		TextWrapped = true,
		RichText = true,
	})
	self.Library:_Skin(Label, { TextColor3 = function(Theme)
		return Faint(Theme, 0.07)
	end })
	local Element = { Frame = Label, Name = Options.Text }
	function Element:Set(Value)
		Label.Text = Value
		self.Name = Value
	end
	Element.SetText = Element.Set
	return self:_Add(Element, Options)
end

function Container:AddCaption(Options)
	if type(Options) == "string" then
		Options = { Text = Options }
	end
	local Frame = self:_Row("Caption", self.Order == 0 and 12 or 16)
	local Label = Text({
		Name = "Label",
		Parent = Frame,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 12),
		Text = Options.Text or "",
		TextSize = 10,
		FontFace = Fonts.Bold,
	})
	self.Library:_Skin(Label, { TextColor3 = Muted })
	return self:_Add({ Frame = Frame, Name = Options.Text }, Options)
end

function Container:AddDivider()
	local Frame = self:_Row("Divider", 3)
	local Rule = Line({ Name = "Line", Parent = Frame, Position = UDim2.fromOffset(0, 1) })
	self.Library:_Skin(Rule, { BackgroundColor3 = "Divider" })
	return self:_Add({ Frame = Frame }, {})
end

-- row of buttons where one is picked
function Container:_Segmented(Parent, Props, Values, Default, OnChange)
	local Library = self.Library
	local Bar = Library:_Box(Parent, Props)
	local State = { Value = Default, Bar = Bar }
	local Entries = {}

	local function Paint(Instant)
		local Theme = Library.Theme
		for _, Entry in ipairs(Entries) do
			local Active = Entry.Value == State.Value
			Entry.Button.BackgroundColor3 = Lift(Theme.Hover, 4)
			Entry.Button.FontFace = Active and Fonts.Bold or Fonts.Medium
			Entry.Underline.BackgroundColor3 = Theme.Accent
			Library:_Set(Entry.Button, Instant, {
				BackgroundTransparency = Active and 0 or 1,
				TextColor3 = Active and Emphasis(Theme) or (Entry.Hover and Entry.Hover.On and Soft(Theme) or Faint(Theme, 0.15)),
			})
			Library:_Set(Entry.Underline, Instant, { BackgroundTransparency = Active and 0 or 1 })
		end
	end

	for Index, Value in ipairs(Values) do
		local Item = Button({
			Name = tostring(Value),
			Parent = Bar,
			Position = UDim2.fromScale((Index - 1) / #Values, 0),
			Size = UDim2.fromScale(1 / #Values, 1),
			Text = tostring(Value),
			TextSize = 10,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local Entry = {
			Value = Value,
			Button = Item,
			Underline = Line({ Name = "Underline", Parent = Item, Position = UDim2.new(0, 0, 1, -1) }),
		}
		Entries[Index] = Entry
		Entry.Hover = Library:_Hover(Item, Paint)
		Library:_Connect(Item.Activated, function()
			Library:_Click()
			State:Set(Value)
		end)
	end
	Library:_Painter(Paint)

	function State:Set(Value, Silent)
		if Value == self.Value then
			return
		end
		self.Value = Value
		Paint(false)
		if not Silent and OnChange then
			OnChange(Value)
		end
	end
	return State
end

function Container:AddMiniTabs(Options)
	local Values = Options.Tabs or Options.Options or {}
	local Frame = self:_Row("MiniTabs", 22)
	local Element = { Frame = Frame, Name = Options.Name or "Tabs", Type = "MiniTabs", Value = Options.Default or Values[1] }
	local State = self:_Segmented(Frame, { Name = "Bar", Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 0, 20) }, Values, Element.Value, function(Value)
		Element.Value = Value
		Fire(Options.Callback, Value)
	end)
	function Element:Set(Value, Silent)
		State:Set(Value, Silent)
		self.Value = Value
	end
	function Element:Get()
		return self.Value
	end
	if Options.Flag == nil then
		Options.Flag = false
	end
	return self:_Add(Element, Options)
end

function Container:AddChoice(Options)
	local Values = Options.Options or Options.Values or {}
	local Width = Options.Width or 150
	local Frame = self:_Row(Options.Name or "Choice", 20)
	self:_Label(Frame, Options.Name or "Choice", UDim2.new(1, -(Width + 8), 1, 0))
	local Element = { Frame = Frame, Name = Options.Name, Type = "Choice", Value = Options.Default or Values[1] }
	local State = self:_Segmented(Frame, {
		Name = "Options",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -1, 0, 1),
		Size = UDim2.new(0, Width, 1, -2),
	}, Values, Element.Value, function(Value)
		Element.Value = Value
		Fire(Options.Callback, Value)
	end)
	function Element:Set(Value, Silent)
		if not table.find(Values, Value) or Value == self.Value then
			return
		end
		self.Value = Value
		State:Set(Value, true)
		if not Silent then
			Fire(Options.Callback, Value)
		end
	end
	function Element:Get()
		return self.Value
	end
	return self:_Add(Element, Options)
end

function Container:AddSearch(Options)
	Options = Options or {}
	local Frame = self:_Row("Search", 22)
	local _, Input = self.Library:_SearchField(Frame, { Name = "Box", Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2) }, Options.Placeholder, function(Query)
		Fire(Options.Callback, Query)
	end)
	local Element = { Frame = Frame, Name = Options.Name or "Search" }
	function Element:Get()
		return Input.Text
	end
	return self:_Add(Element, Options)
end

function Container:AddProgressBar(Options)
	local Library = self.Library
	local Name = Options.Name or "Progress"
	local Max = Options.Max or 100

	local Frame = self:_Row(Name, 33)
	self:_Label(Frame, Name)
	local Track, Fill, ValueLabel = Library:_FillBar(Frame, { Name = "Track", Position = UDim2.fromOffset(1, 17), Size = UDim2.new(1, -2, 0, 15) }, Options.Color)
	Track.Active = false

	local Element = { Frame = Frame, Name = Name, Value = Options.Default or 0, Type = "Progress" }
	local function Update(Instant)
		local Alpha = math.clamp(Element.Value / Max, 0, 1)
		ValueLabel.Text = Options.Suffix and (Round(Element.Value, 1) .. Options.Suffix) or (math.floor(Alpha * 100 + 0.5) .. "%")
		Library:_Set(Fill, Instant, { Size = UDim2.fromScale(Alpha, 1) })
	end
	Update(true)
	function Element:Set(Value)
		Value = tonumber(Value) or 0
		if Value ~= self.Value then
			self.Value = Value
			Update(false)
		end
	end
	function Element:Get()
		return self.Value
	end
	Options.Flag = false
	return self:_Add(Element, Options)
end

function Container:_ButtonRow(Name, Buttons, PrimaryIndex)
	local Library = self.Library
	local Count = #Buttons
	local Frame = self:_Row(Name, 22)
	List(Enum.FillDirection.Horizontal, 6).Parent = Frame
	local Items = {}
	for Index, Data in ipairs(Buttons) do
		local Style = Data.Style or (Index == PrimaryIndex and "Primary") or nil
		local Item = Library:_Button(Frame, { LayoutOrder = Index, Size = UDim2.new(1 / Count, -6 * (Count - 1) / Count, 1, 0) }, Data.Name, Style)
		Library:_Connect(Item.Frame.Activated, function()
			Library:_Click()
			Fire(Data.Callback)
		end)
		Items[Index] = Item
	end
	return Frame, Items
end

function Container:AddButtonRow(Options)
	local Frame = self:_ButtonRow("ButtonRow", Options.Buttons or Options)
	return self:_Add({ Frame = Frame, Name = Options.Name }, Options.Buttons and Options or {})
end

function Container:AddActionBar(Options)
	local Frame = self:_ButtonRow("ActionBar", Options.Actions or Options, Options.Primary or 1)
	return self:_Add({ Frame = Frame, Name = Options.Name }, Options.Actions and Options or {})
end

-- Base of every floating box: popups, toasts, overlays. Accent is "Top", "Left" or nil.
-- Temporary cards are painted once and never added to the painters, so they leave nothing behind.
function Library:_Card(Parent, Width, Name, ZIndex, Accent, Temporary)
	local Root = Create("Frame", {
		Name = Name,
		Parent = Parent,
		Size = UDim2.fromOffset(Width, 0),
		BackgroundTransparency = 1,
		ZIndex = ZIndex or 1,
	})
	local Glow = self:_Shadow(Root, 50, 6, 0.3, 0)
	local Canvas = Create("CanvasGroup", {
		Name = "Canvas",
		Parent = Root,
		Position = UDim2.fromOffset(-1, -1),
		Size = UDim2.new(1, 2, 1, 2),
		BackgroundTransparency = 1,
	})
	local Surface = Create("Frame", {
		Name = "Surface",
		Parent = Canvas,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
	})
	local Border = Stroke()
	Border.Parent = Surface
	local _, PaintLines = self:_Hatch(Surface, 0, true)
	local Edge
	if Accent then
		Edge = Line({ Name = "Accent", Parent = Surface, ZIndex = 3, Size = Accent == "Left" and UDim2.new(0, 2, 1, 0) or UDim2.new(1, 0, 0, 2) })
	end

	local function Paint()
		local Theme = self.Theme
		Surface.BackgroundColor3 = Theme.Background
		Border.Color = Theme.Outline
		Glow.ImageColor3 = Theme.Shadow
		PaintLines()
		if Edge then
			Edge.BackgroundColor3 = Theme.Accent
		end
	end
	if Temporary then
		Paint()
	else
		self:_Painter(Paint)
	end
	return { Root = Root, Canvas = Canvas, Surface = Surface, Glow = Glow, Edge = Edge, Border = Border, Paint = Paint }
end

function Library:_ShowCard(Card, Visible)
	self:_Present(Card.Root, Card.Canvas, Card.Glow, 0.3, Visible)
end

function Library:_CreatePopup(Name, Accent)
	local Popup = self:_Card(self.Popups, 100, Name, 1, Accent)
	Popup.Root.Visible = false

	function Popup.Open(Anchor, Width, Height, OnClose)
		self:_PlacePopup(Popup.Root, Anchor, Width, Height)
		self:_OpenPopup(Popup.Root, Anchor, function()
			self:_ShowCard(Popup, false)
			if OnClose then
				OnClose()
			end
		end)
		self:_ShowCard(Popup, true)
	end
	function Popup.IsOpen()
		return self.Popup ~= nil and self.Popup.Frame == Popup.Root
	end
	return Popup
end

local RowHeight = 22

-- One list is shared by every dropdown and keybind menu. It only has as many rows as
-- fit on screen and moves them while scrolling, so long lists cost the same as short ones.
function Library:_GetList()
	if self.List then
		return self.List
	end
	local Popup = self:_CreatePopup("List")
	local Menu = { Popup = Popup, Rows = {}, Shown = {}, Query = "" }
	self.List = Menu

	local SearchFrame, SearchInput = self:_SearchField(Popup.Surface, { Name = "Search", Size = UDim2.new(1, 0, 0, 24) }, "Search", function(Query)
		Menu.Query = Query:lower()
		Menu.Filter()
	end)
	SearchFrame.BorderSizePixel = 0

	local Holder = Create("ScrollingFrame", {
		Name = "Options",
		Parent = Popup.Surface,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})
	local Empty = Text({
		Name = "Empty",
		Parent = Popup.Surface,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, RowHeight),
		Text = "No results",
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	self:_Skin(Empty, { TextColor3 = Muted })
	self:_Skin(Holder, { ScrollBarImageColor3 = function(Theme)
		return Lift(Theme.Outline, 36)
	end })

	local function PaintRow(Row)
		local Theme = self.Theme
		local Active = Menu.Source.IsSelected(Row.Value)
		Row.Button.BackgroundColor3 = Theme.Hover
		Row.Button.BackgroundTransparency = Active and 0 or (Row.Hovered and 0.5 or 1)
		Row.Edge.BackgroundColor3 = Theme.Accent
		Row.Edge.Visible = Active
		Row.Label.FontFace = Active and Fonts.Bold or Fonts.Medium
		Row.Label.TextColor3 = Active and Emphasis(Theme) or (Row.Hovered and Theme.Font or Theme.Subtext)
	end

	local function NewRow()
		local Item = Button({ Name = "Option", Parent = Holder, Size = UDim2.new(1, 0, 0, RowHeight) })
		local Row = {
			Button = Item,
			Edge = Line({ Name = "Edge", Parent = Item, Size = UDim2.new(0, 2, 1, 0) }),
			Label = Text({
				Name = "Label",
				Parent = Item,
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -18, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
		}
		Item.MouseEnter:Connect(function()
			Row.Hovered = true
			PaintRow(Row)
		end)
		Item.MouseLeave:Connect(function()
			Row.Hovered = false
			PaintRow(Row)
		end)
		Item.Activated:Connect(function()
			if Popup.IsOpen() then
				self:_Click()
				Menu.Source.Choose(Row.Value)
				Menu.Draw()
			end
		end)
		return Row
	end

	function Menu.Draw()
		local Total = #Menu.Shown
		local Scale = math.max(self.PopupScale.Scale, 0.01)
		local First = math.floor(Holder.CanvasPosition.Y / (RowHeight * Scale))
		local Needed = math.min(Menu.Visible + 1, Total)
		First = math.clamp(First, 0, math.max(Total - Needed, 0))
		for Index = 1, math.max(Needed, #Menu.Rows) do
			local Row = Menu.Rows[Index]
			if Index > Needed then
				Row.Button.Visible = false
			else
				if not Row then
					Row = NewRow()
					Menu.Rows[Index] = Row
				end
				Row.Value = Menu.Shown[First + Index]
				Row.Label.Text = tostring(Row.Value)
				Row.Button.Position = UDim2.fromOffset(0, (First + Index - 1) * RowHeight)
				Row.Button.Visible = true
				PaintRow(Row)
			end
		end
	end

	function Menu.Filter()
		table.clear(Menu.Shown)
		for _, Value in ipairs(Menu.Source.Values) do
			if Menu.Query == "" or tostring(Value):lower():find(Menu.Query, 1, true) then
				Menu.Shown[#Menu.Shown + 1] = Value
			end
		end
		Empty.Visible = #Menu.Shown == 0
		Holder.CanvasSize = UDim2.fromOffset(0, #Menu.Shown * RowHeight)
		Holder.CanvasPosition = Vector2.zero
		Menu.Draw()
	end

	self:_Connect(Holder:GetPropertyChangedSignal("CanvasPosition"), function()
		if Menu.Source then
			Menu.Draw()
		end
	end)

	-- Source: Anchor, Values, IsSelected, Choose, Width, Search, SearchPlaceholder, MaxVisible, OnClose
	function Menu.Open(Source)
		self:ClosePopups()
		Menu.Source = Source
		Menu.Visible = math.clamp(#Source.Values, 1, Source.MaxVisible or 8)
		local Top = Source.Search and 25 or 0
		SearchFrame.Visible = Source.Search == true
		SearchInput.PlaceholderText = Source.SearchPlaceholder or "Search"
		SearchInput.Text = ""
		Holder.Position = UDim2.fromOffset(0, Top)
		Holder.Size = UDim2.new(1, 0, 1, -Top)
		Menu.Query = ""
		Menu.Filter()
		Popup.Open(Source.Anchor, Source.Width, Menu.Visible * RowHeight + Top, Source.OnClose)
		if Source.Search then
			task.defer(function()
				if Popup.IsOpen() then
					SearchInput:CaptureFocus()
				end
			end)
		end
	end
	return Menu
end

function Container:AddDropdown(Options)
	local Library = self.Library
	local Name = Options.Name or "Dropdown"
	local Multi = Options.Multi == true
	local Values = table.clone(Options.Options or Options.Values or {})

	local Frame = self:_Row(Name, Options.Compact and 22 or 38)
	local BoxProps = { Class = "TextButton", Name = "Box", AutoButtonColor = false, Text = "" }
	if Options.Compact then
		local Width = Options.Width or 140
		self:_Label(Frame, Name, UDim2.new(1, -(Width + 8), 1, 0))
		BoxProps.AnchorPoint = Vector2.new(1, 0)
		BoxProps.Position = UDim2.new(1, -1, 0, 1)
		BoxProps.Size = UDim2.new(0, Width, 1, -2)
	else
		self:_Label(Frame, Name)
		BoxProps.Position = UDim2.fromOffset(1, 17)
		BoxProps.Size = UDim2.new(1, -2, 0, 20)
	end
	local Box = Library:_Box(Frame, BoxProps, function(Theme)
		return Lift(Theme.Hover, -8)
	end)
	local Selected = Text({
		Name = "Value",
		Parent = Box,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -30, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local Chevron = Image({
		Name = "Chevron",
		Parent = Box,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(8, 8),
		Image = Assets.Chevron,
	})
	Library:_Skin(Selected, { TextColor3 = function(Theme)
		return Theme.Font:Lerp(Theme.Subtext, 0.17)
	end })
	Library:_Skin(Chevron, { ImageColor3 = "Accent" })

	local Element = { Frame = Frame, Name = Name, Type = Multi and "MultiDropdown" or "Dropdown" }
	local function Clean(List)
		local Found = {}
		for _, Value in ipairs(type(List) == "table" and List or {}) do
			if table.find(Values, Value) then
				Found[#Found + 1] = Value
			end
		end
		return Found
	end
	if Multi then
		Element.Value = Clean(Options.Default)
	else
		Element.Value = Options.Default
		if Element.Value == nil then
			Element.Value = Values[1]
		end
	end

	local function Update()
		if not Multi then
			Selected.Text = Element.Value ~= nil and tostring(Element.Value) or (Options.Placeholder or "None")
			return
		end
		-- keep the order of the list, not the order they were clicked in
		local Picked = {}
		for _, Value in ipairs(Values) do
			if table.find(Element.Value, Value) then
				Picked[#Picked + 1] = tostring(Value)
			end
		end
		Selected.Text = #Picked > 0 and table.concat(Picked, ", ") or (Options.Placeholder or "None")
	end
	Update()

	local function IsSelected(Value)
		if Multi then
			return table.find(Element.Value, Value) ~= nil
		end
		return Element.Value == Value
	end

	local function Choose(Value)
		if not Multi then
			Element.Value = Value
			Update()
			Library:ClosePopups()
			Fire(Options.Callback, Value)
			return
		end
		local Index = table.find(Element.Value, Value)
		if Index then
			table.remove(Element.Value, Index)
		else
			table.insert(Element.Value, Value)
		end
		Update()
		Fire(Options.Callback, table.clone(Element.Value))
	end

	local Opened = false
	Library:_Connect(Box.Activated, function()
		Library:_Click()
		if Opened then
			Library:ClosePopups()
			return
		end
		local Search = Options.Search
		if Search == nil then
			Search = #Values > 10
		end
		Library:_GetList().Open({
			Anchor = Box,
			Values = Values,
			IsSelected = IsSelected,
			Choose = Choose,
			Width = Box.AbsoluteSize.X / math.max(Library.PopupScale.Scale, 0.01),
			Search = Search,
			SearchPlaceholder = Options.SearchPlaceholder,
			MaxVisible = Options.MaxVisible,
			OnClose = function()
				Opened = false
				Tween(Chevron, Fast, { Rotation = 0 })
			end,
		})
		Opened = true
		Tween(Chevron, Fast, { Rotation = 180 })
	end)

	function Element:Set(Value, Silent)
		if Multi then
			self.Value = Clean(Value)
		else
			if Value ~= nil and not table.find(Values, Value) then
				return
			end
			self.Value = Value
		end
		Update()
		if not Silent then
			Fire(Options.Callback, self:Get())
		end
	end
	function Element:Get()
		return Multi and table.clone(self.Value) or self.Value
	end
	function Element:Refresh(NewValues, Keep)
		Values = table.clone(NewValues or {})
		if Opened then
			Library:ClosePopups()
		end
		if Keep then
			self:Set(self.Value, true)
		else
			self:Set(Multi and {} or Values[1], true)
		end
	end

	Options.MetaRight = Options.MetaRight or (#Values .. " options")
	return self:_Add(Element, Options)
end

function Container:AddMultiDropdown(Options)
	Options.Multi = true
	return self:AddDropdown(Options)
end

-- shared like the list above, opening it just points it at another element
function Library:_GetPicker()
	if self.Picker then
		return self.Picker
	end
	local Popup = self:_CreatePopup("ColourPicker", "Top")
	local Surface = Popup.Surface
	local Picker = { Popup = Popup, Hue = 0, Sat = 0, Val = 1 }
	self.Picker = Picker

	local Title = Text({ Name = "Title", Parent = Surface, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 20), FontFace = Fonts.Bold, TextTruncate = Enum.TextTruncate.AtEnd })
	self:_Skin(Title, { TextColor3 = "Font" })

	local Palette = self:_Box(Surface, { Name = "Palette", Position = UDim2.fromOffset(10, 30), Size = UDim2.fromOffset(176, 130), Active = true })
	local Pure = Create("Frame", { Name = "Hue", Parent = Palette, Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 })
	Create("Frame", { Name = "White", Parent = Palette, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Grey(255), BorderSizePixel = 0, ZIndex = 2 }, {
		Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
	})
	Create("Frame", { Name = "Black", Parent = Palette, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Grey(0), BorderSizePixel = 0, ZIndex = 3 }, {
		Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
	})
	local Cursor = Create("Frame", {
		Name = "Cursor",
		Parent = Palette,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(7, 7),
		BorderSizePixel = 0,
		ZIndex = 4,
	}, { Stroke(Grey(0)) })

	local HueBar = self:_Box(Surface, { Name = "HueBar", Position = UDim2.fromOffset(194, 30), Size = UDim2.fromOffset(16, 130), Active = true })
	local Keys = {}
	for Index = 0, 6 do
		Keys[#Keys + 1] = ColorSequenceKeypoint.new(Index / 6, Color3.fromHSV(Index / 6 % 1, 1, 1))
	end
	Create("Frame", { Name = "Colours", Parent = HueBar, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Grey(255), BorderSizePixel = 0 }, {
		Create("UIGradient", { Rotation = 90, Color = ColorSequence.new(Keys) }),
	})
	local HueCursor = Create("Frame", {
		Name = "Cursor",
		Parent = HueBar,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(1, 2, 0, 3),
		BackgroundColor3 = Grey(255),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, { Stroke(Grey(0)) })

	local Fields = {}
	for _, Field in ipairs({ { "Hex", 10, 76 }, { "R", 92, 36 }, { "G", 134, 36 }, { "B", 176, 34 } }) do
		local Box = self:_Box(Surface, { Name = Field[1], Position = UDim2.fromOffset(Field[2], 170), Size = UDim2.fromOffset(Field[3], 20) })
		local Input = Text({
			Class = "TextBox",
			Name = "Input",
			Parent = Box,
			Size = UDim2.fromScale(1, 1),
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Center,
			ClearTextOnFocus = false,
		})
		self:_Skin(Input, { TextColor3 = Soft })
		Fields[Field[1]] = Input
	end

	local function Paint()
		local Color = Color3.fromHSV(Picker.Hue, Picker.Sat, Picker.Val)
		Pure.BackgroundColor3 = Color3.fromHSV(Picker.Hue, 1, 1)
		Cursor.Position = UDim2.fromScale(Picker.Sat, 1 - Picker.Val)
		Cursor.BackgroundColor3 = Color
		HueCursor.Position = UDim2.fromScale(0.5, Picker.Hue)
		Fields.Hex.Text = ToHex(Color)
		for _, Channel in ipairs({ "R", "G", "B" }) do
			Fields[Channel].Text = tostring(math.floor(Color[Channel] * 255 + 0.5))
		end
		return Color
	end
	local function Changed()
		local Color = Paint()
		if Picker.OnChange then
			Picker.OnChange(Color)
		end
	end
	function Picker.Set(Color, Silent)
		local Hue, Sat, Val = Color:ToHSV()
		-- greys have no hue, so keep the one that was picked before
		if Sat > 0 and Val > 0 then
			Picker.Hue = Hue
		end
		Picker.Sat, Picker.Val = Sat, Val
		if Silent then
			Paint()
		else
			Changed()
		end
	end

	local function DragPalette(Point)
		local Pos, Size = Palette.AbsolutePosition, Palette.AbsoluteSize
		Picker.Sat = math.clamp((Point.X - Pos.X) / math.max(Size.X, 1), 0, 1)
		Picker.Val = 1 - math.clamp((Point.Y - Pos.Y) / math.max(Size.Y, 1), 0, 1)
		Changed()
	end
	local function DragHue(Point)
		local Pos, Size = HueBar.AbsolutePosition, HueBar.AbsoluteSize
		Picker.Hue = math.clamp((Point.Y - Pos.Y) / math.max(Size.Y, 1), 0, 0.999)
		Changed()
	end
	for Object, Drag in next, { [Palette] = DragPalette, [HueBar] = DragHue } do
		self:_Connect(Object.InputBegan, function(Input)
			if PointerTypes[Input.UserInputType] then
				self:_Drag(Drag)
				Drag(InputPoint(Input))
			end
		end)
	end

	self:_Connect(Fields.Hex.FocusLost, function()
		local Color = FromHex(Fields.Hex.Text)
		if Color then
			Picker.Set(Color)
		else
			Paint()
		end
	end)
	for _, Channel in ipairs({ "R", "G", "B" }) do
		self:_Connect(Fields[Channel].FocusLost, function()
			local function Read(Key)
				return math.clamp(tonumber(Fields[Key].Text) or 0, 0, 255)
			end
			Picker.Set(Color3.fromRGB(Read("R"), Read("G"), Read("B")))
		end)
	end

	local Copy = self:_Button(Surface, { Position = UDim2.fromOffset(10, 197), Size = UDim2.fromOffset(98, 20) }, "Copy")
	local Paste = self:_Button(Surface, { Position = UDim2.fromOffset(112, 197), Size = UDim2.fromOffset(98, 20) }, "Paste")
	self:_Connect(Copy.Frame.Activated, function()
		self:_Click()
		self.CopiedColor = Color3.fromHSV(Picker.Hue, Picker.Sat, Picker.Val)
		if SetClipboard then
			pcall(SetClipboard, ToHex(self.CopiedColor))
		end
	end)
	self:_Connect(Paste.Frame.Activated, function()
		self:_Click()
		local Color = self.CopiedColor
		if GetClipboard then
			local Ok, Source = pcall(GetClipboard)
			Color = Ok and FromHex(Source) or Color
		end
		if Color then
			Picker.Set(Color)
		end
	end)

	function Picker.Open(Anchor, Name, Color, OnChange)
		self:ClosePopups()
		Title.Text = Name
		Picker.OnChange = nil
		Picker.Set(Color, true)
		Picker.OnChange = OnChange
		Picker.Anchor = Anchor
		Popup.Open(Anchor, 220, 226, function()
			Picker.Anchor = nil
		end)
	end
	return Picker
end

function Container:AddColorPicker(Options)
	local Library = self.Library
	local Name = Options.Name or "Color"
	local Inline = Options.Inline == true

	local Frame = Button({ Name = Name, Parent = self.Items, Size = Inline and UDim2.new(0, 24, 1, 0) or UDim2.new(1, 0, 0, 15) })
	if not Inline then
		self:_Label(Frame, Name, UDim2.new(1, -36, 1, 0))
	end
	local Swatch = Create("Frame", {
		Name = "Swatch",
		Parent = Frame,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -1, 0, 2),
		Size = UDim2.fromOffset(22, 11),
		BorderSizePixel = 0,
	})
	local SwatchStroke = Stroke()
	SwatchStroke.Parent = Swatch
	Library:_Skin(SwatchStroke, { Color = function(Theme)
		return Lift(Theme.Outline, 12)
	end })

	local Element = { Frame = Frame, Name = Name, Value = Options.Default or Grey(255), Type = "ColorPicker", Inline = Inline }
	Swatch.BackgroundColor3 = Element.Value

	Library:_Connect(Frame.Activated, function()
		Library:_Click()
		local Picker = Library:_GetPicker()
		if Picker.Anchor == Swatch then
			Library:ClosePopups()
			return
		end
		Picker.Open(Swatch, Options.Title or Name, Element.Value, function(Color)
			Element.Value = Color
			Swatch.BackgroundColor3 = Color
			Fire(Options.Callback, Color)
		end)
	end)

	function Element:Set(Color, Silent)
		if typeof(Color) ~= "Color3" then
			return
		end
		self.Value = Color
		Swatch.BackgroundColor3 = Color
		local Picker = Library.Picker
		if Picker and Picker.Anchor == Swatch and not Library.Dragging then
			Picker.Set(Color, true)
		end
		if not Silent then
			Fire(Options.Callback, Color)
		end
	end
	function Element:Get()
		return self.Value
	end
	return self:_Add(Element, Options)
end

local Modes = { "Toggle", "Hold", "Always" }

function Container:AddKeybind(Options)
	local Library = self.Library
	local Name = Options.Name or "Keybind"
	local Inline = Options.Inline == true

	local Frame = Create("Frame", {
		Name = Name,
		Parent = self.Items,
		Size = Inline and UDim2.fromScale(0, 1) or UDim2.new(1, 0, 0, 15),
		AutomaticSize = Inline and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
		BackgroundTransparency = 1,
	})
	if not Inline then
		self:_Label(Frame, Name, UDim2.new(1, -80, 1, 0))
	end
	local Key = Button({
		Name = "Key",
		Parent = Frame,
		AnchorPoint = Inline and Vector2.zero or Vector2.new(1, 0),
		Position = Inline and UDim2.new() or UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	local Element = {
		Frame = Frame,
		Name = Name,
		Type = "Keybind",
		Inline = Inline,
		Value = { Key = Options.Default, Mode = Options.Mode or "Toggle" },
		Active = Options.Mode == "Always",
		NoList = Options.NoList == true,
		Target = Options.Toggle,
	}

	local Hover
	local function Paint(Instant)
		local Theme = Library.Theme
		local Waiting = Library.Binding == Element
		Key.Text = Waiting and "[...]" or ("[" .. KeyName(Element.Value.Key) .. "]")
		Library:_Set(Key, Instant, { TextColor3 = Waiting and Theme.Accent or (Hover and Hover.On and Theme.Font or Faint(Theme, 0.22)) })
	end
	Library:_Painter(Paint)
	Hover = Library:_Hover(Key, Paint)

	function Element:SetActive(Active)
		if self.Active == Active then
			return
		end
		self.Active = Active
		if self.Target and self.Target.Set then
			self.Target:Set(Active)
		end
		Fire(Options.Callback, Active)
		Library:_RefreshKeybinds()
	end

	function Element:Set(Value, Silent)
		if typeof(Value) == "EnumItem" then
			Value = { Key = Value, Mode = self.Value.Mode }
		end
		if type(Value) ~= "table" then
			return
		end
		self.Value = { Key = Value.Key, Mode = table.find(Modes, Value.Mode) and Value.Mode or self.Value.Mode }
		if self.Value.Mode == "Always" then
			self:SetActive(true)
		elseif self.Value.Mode == "Hold" then
			self:SetActive(false)
		end
		Paint(true)
		Library:_RefreshKeybinds()
		if not Silent then
			Fire(Options.Changed, self.Value.Key, self.Value.Mode)
		end
	end
	function Element:Get()
		return self.Value
	end
	function Element:GetKey()
		return self.Value.Key
	end

	Library:_Connect(Key.MouseButton1Click, function()
		Library:_Click()
		if Library.Binding then
			return
		end
		Library:ClosePopups()
		Library.Binding = Element
		Paint(true)
	end)
	Library:_Connect(Key.MouseButton2Click, function()
		if Options.Modes == false then
			return
		end
		Library:_Click()
		Library:_GetList().Open({
			Anchor = Key,
			Values = Modes,
			Width = 130,
			IsSelected = function(Mode)
				return Element.Value.Mode == Mode
			end,
			Choose = function(Mode)
				Element:Set({ Key = Element.Value.Key, Mode = Mode })
				Library:ClosePopups()
			end,
		})
	end)

	Element.FinishBinding = function(NewKey)
		Library.Binding = nil
		Element:Set({ Key = NewKey, Mode = Element.Value.Mode })
	end

	Library.Keybinds[#Library.Keybinds + 1] = Element
	Library:_RefreshKeybinds()
	return self:_Add(Element, Options)
end

-- a toggle with its own options underneath, they show while it is on
function Container:AddToggleGroup(Options)
	local Library = self.Library
	local Name = Options.Name or "Group"
	local SectionObject = self.Section

	local Frame = self:_Row(Name, 15)
	Frame.ClipsDescendants = true
	local GroupObject = setmetatable({ Library = Library, Section = SectionObject, Order = 0, Frame = Frame }, Group)

	local Header = setmetatable({
		Library = Library,
		Section = { Elements = {}, Tab = SectionObject.Tab, Title = SectionObject.Title },
		Order = 0,
		Items = Frame,
	}, { __index = Container })
	local Toggle = Header:AddToggle({
		Name = Name,
		Default = Options.Default,
		Flag = Options.Flag,
		Callback = Options.Callback,
		Description = Options.Description,
		Confirm = Options.Confirm,
	})
	local Guide = Line({ Name = "Guide", Parent = Frame, Position = UDim2.fromOffset(6, 22), Size = UDim2.new(0, 1, 1, -22) })
	Library:_Skin(Guide, { BackgroundColor3 = "Divider" })
	local ItemsList = List(nil, 7)
	local Items = Create("Frame", {
		Name = "Items",
		Parent = Frame,
		Position = UDim2.fromOffset(20, 22),
		Size = UDim2.new(1, -20, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, { ItemsList })
	GroupObject.Items = Items
	GroupObject.Toggle = Toggle
	GroupObject.Value = Toggle.Value

	local function Resize(Instant)
		local Height = 15
		if Toggle.Value or Options.AlwaysOpen then
			local Inner = ItemsList.AbsoluteContentSize.Y / math.max(ScaleOf(Items), 0.01)
			Height += Inner > 0 and math.floor(Inner + 0.5) + 7 or 0
		end
		Library:_Set(Frame, Instant, { Size = UDim2.new(1, 0, 0, Height) })
	end
	GroupObject.Resize = Resize

	Toggle.OnChanged = function(Value)
		GroupObject.Value = Value
		Resize(false)
	end
	Library:_Connect(ItemsList:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		Resize(true)
	end)

	Frame.LayoutOrder = self:_Next()
	Toggle.Section = SectionObject
	Toggle.Frame = Frame
	SectionObject.Elements[#SectionObject.Elements + 1] = Toggle
	function GroupObject:Set(Value, Silent)
		Toggle:Set(Value, Silent)
	end
	function GroupObject:Get()
		return Toggle.Value
	end
	return GroupObject
end

-- "Are you sure?" over the menu. Options: Title, Text, Yes, No, Icon, Danger, Remember, Callback, OnNo
function Library:Confirm(Options)
	if type(Options) == "string" then
		Options = { Text = Options }
	end
	if self.Destroyed then
		return
	end
	local Remember = Options.Remember and tostring(Options.Remember) or nil
	if Remember and self.Settings.Skipped[Remember] then
		Fire(Options.Callback)
		return
	end
	self:ClosePopups()
	self:Show()
	local Ask = self.Ask or self:_BuildConfirm()
	if Ask.Options then
		Ask.Close(false)
	end

	local Color = Options.Danger and Red or Yellow
	local Body = Options.Text or ""
	local BodyHeight = math.max(TextHeight(Body:gsub("<[^>]+>", ""), 11, 236), 34)
	local Height = 98 + BodyHeight + (Remember and 24 or 0)
	Ask.Options = Options
	Ask.Remember = Remember
	Ask.Title.Text = Options.Title or "Are you sure?"
	Ask.Body.Text = Body
	Ask.Body.Size = UDim2.new(1, -74, 0, BodyHeight)
	Ask.Icon.Image = self:_Icon(Options.Icon or "Warning")
	Ask.Icon.ImageColor3 = Color
	Ask.Card.Edge.BackgroundColor3 = Color
	Ask.Skip.Frame.Visible = Remember ~= nil
	Ask.Skip:Set(false, true)
	Ask.SkipRow.Position = UDim2.new(0, 60, 0, 48 + BodyHeight)
	Ask.No.Label.Text = Options.No or "No"
	Ask.Yes.Label.Text = Options.Yes or "Yes"
	Ask.Yes:SetStyle(Options.Danger and "Danger" or "Warning")
	Ask.Card.Root.Size = UDim2.fromOffset(310, Height)
	Ask.Overlay.Visible = true
	Tween(Ask.Overlay, Fast, { BackgroundTransparency = 0.4 })
	self:_ShowCard(Ask.Card, true)
end

function Library:_BuildConfirm()
	local Overlay = Button({ Name = "Confirm", Parent = self.Body, Size = UDim2.fromScale(1, 1), ZIndex = 10, Visible = false })
	self:_Skin(Overlay, { BackgroundColor3 = function(Theme)
		return Lift(Theme.Background, -11)
	end })
	local Card = self:_Card(Overlay, 310, "Box", 1, "Top")
	Card.Root.AnchorPoint = Vector2.new(0.5, 0.5)
	Card.Root.Position = UDim2.fromScale(0.5, 0.5)
	Card.Root.Visible = false
	local Surface = Card.Surface

	local Ask = { Overlay = Overlay, Card = Card }
	self.Ask = Ask
	Ask.Icon = Image({ Name = "Icon", Parent = Surface, Position = UDim2.fromOffset(16, 20), Size = UDim2.fromOffset(30, 30) })
	Ask.Title = Text({ Name = "Title", Parent = Surface, Position = UDim2.fromOffset(60, 16), Size = UDim2.new(1, -74, 0, 18), TextSize = 13, FontFace = Fonts.Bold, TextTruncate = Enum.TextTruncate.AtEnd })
	Ask.Body = Text({ Name = "Body", Parent = Surface, Position = UDim2.fromOffset(60, 37), TextWrapped = true, RichText = true, TextYAlignment = Enum.TextYAlignment.Top })
	self:_Skin(Ask.Title, { TextColor3 = Emphasis })
	self:_Skin(Ask.Body, { TextColor3 = "Subtext" })

	Ask.SkipRow = Create("Frame", { Name = "Skip", Parent = Surface, Size = UDim2.new(1, -74, 0, 15), BackgroundTransparency = 1 })
	local Holder = setmetatable({ Library = self, Section = { Elements = {}, Title = "" }, Order = 0, Items = Ask.SkipRow }, { __index = Container })
	Ask.Skip = Holder:AddToggle({ Name = "Don't ask me again", Flag = false })

	local Rule = Line({ Name = "Line", Parent = Surface, Position = UDim2.new(0, 0, 1, -43) })
	self:_Skin(Rule, { BackgroundColor3 = "Divider" })
	Ask.No = self:_Button(Surface, { Position = UDim2.new(0, 9, 1, -33), Size = UDim2.new(0.5, -13, 0, 24) }, "No")
	Ask.Yes = self:_Button(Surface, { Position = UDim2.new(0.5, 4, 1, -33), Size = UDim2.new(0.5, -13, 0, 24) }, "Yes", "Warning")

	function Ask.Close(Accepted)
		local Options = Ask.Options
		if not Options then
			return
		end
		Ask.Options = nil
		if Accepted and Ask.Remember and Ask.Skip.Value then
			self.Settings.Skipped[Ask.Remember] = true
			self:_SaveSettings()
		end
		self:_ShowCard(Card, false)
		Tween(Overlay, Fast, { BackgroundTransparency = 1 })
		task.delay(self:_Info(Fast).Time, function()
			if not Ask.Options then
				Overlay.Visible = false
			end
		end)
		if Accepted then
			Fire(Options.Callback)
		else
			Fire(Options.OnNo)
		end
	end
	self:_Connect(Ask.No.Frame.Activated, function()
		self:_Click()
		Ask.Close(false)
	end)
	self:_Connect(Ask.Yes.Frame.Activated, function()
		self:_Click()
		Ask.Close(true)
	end)
	return Ask
end

function Library:_BuildTooltip()
	local Card = self:_Card(self.Gui, 240, "Tooltip", 40, "Top")
	Card.Root.Visible = false
	local function Label(Props, Color)
		Props.Parent = Card.Surface
		local Object = Text(Props)
		self:_Skin(Object, { TextColor3 = Color })
		return Object
	end
	Card.Title = Label({ Name = "Title", Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 0, 14), FontFace = Fonts.Bold, TextTruncate = Enum.TextTruncate.AtEnd }, "Font")
	Card.Body = Label({ Name = "Body", Position = UDim2.fromOffset(10, 25), TextSize = 10, TextWrapped = true, RichText = true, TextYAlignment = Enum.TextYAlignment.Top }, "Subtext")
	Card.Left = Label({ Name = "Left", Position = UDim2.new(0, 10, 1, -21), Size = UDim2.new(0.5, -10, 0, 14), TextSize = 10 }, Muted)
	Card.Right = Label({ Name = "Right", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 1, -21), Size = UDim2.new(0.5, -10, 0, 14), TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right }, Muted)
	Card.Scale = Create("UIScale", { Parent = Card.Root })
	self.Tooltip = Card
end

function Library:_Tooltip(Target, Data)
	local Pending
	self:_Connect(Target.MouseEnter, function()
		if Pending then
			task.cancel(Pending)
		end
		Pending = task.delay(0.45, function()
			Pending = nil
			if not self.Destroyed and self.Visible and not self.Dragging then
				self:_ShowTooltip(Data)
			end
		end)
	end)
	self:_Connect(Target.MouseLeave, function()
		if Pending then
			task.cancel(Pending)
			Pending = nil
		end
		self:_HideTooltip()
	end)
end

function Library:_ShowTooltip(Data)
	local Card = self.Tooltip
	local HasMeta = Data.Left ~= nil or Data.Right ~= nil
	Card.Title.Text = Data.Title or ""
	Card.Body.Text = Data.Text or ""
	Card.Left.Text = Data.Left or ""
	Card.Right.Text = Data.Right or ""
	local BodyHeight = math.max(TextHeight(Card.Body.Text, 10, 220), 12)
	Card.Body.Size = UDim2.new(1, -20, 0, BodyHeight)
	local Height = 25 + BodyHeight + (HasMeta and 28 or 10)
	Card.Root.Size = UDim2.fromOffset(240, Height)

	local Scale = self.Settings.Scale
	Card.Scale.Scale = Scale
	local Screen, Mouse = Viewport(), MousePoint()
	local X, Y = Mouse.X + 16, Mouse.Y + 14
	if X + 240 * Scale > Screen.X - 8 then
		X = Mouse.X - 240 * Scale - 12
	end
	Card.Root.Position = UDim2.fromOffset(X, math.min(Y, Screen.Y - Height * Scale - 8))
	self:_ShowCard(Card, true)
end

function Library:_HideTooltip()
	self:_ShowCard(self.Tooltip, false)
end

function Library:_BuildNotifications()
	self.NotifyHolder = Create("Frame", {
		Name = "Notifications",
		Parent = self.Gui,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 30,
	})
end

local ToastWidth = 260

function Library:_LayoutToasts()
	local Scale = self.Settings.Scale
	local Screen = Viewport()
	local Right = self.Settings.NotifySide ~= "Left"
	local X = Right and Screen.X - 20 - ToastWidth * Scale or 20
	local Y = Screen.Y - 20
	for Index = #self.Toasts, 1, -1 do
		local Toast = self.Toasts[Index]
		Y -= Toast.Height * Scale
		local Goal = UDim2.fromOffset(X, Y)
		if not Toast.Placed then
			Toast.Placed = true
			Toast.Root.Position = UDim2.fromOffset(X + (Right and 30 or -30), Y)
		end
		Tween(Toast.Root, self:_Info(1.2, "Quint", "Out"), { Position = Goal })
		Y -= 8 * Scale
	end
end

function Library:Notify(Options)
	if type(Options) == "string" then
		Options = { Text = Options }
	end
	if self.Destroyed or self.NotificationsEnabled == false then
		return nil
	end
	local Duration = Options.Duration or self.Settings.NotifyTime
	if Options.Sound ~= false then
		self:_Play("Notify")
	end

	local Theme = self.Theme
	local IconImage = self:_Icon(Options.Icon)
	local Left = IconImage ~= "" and 44 or 13
	local Body = Options.Text or ""
	local BodyHeight = math.max(TextHeight(Body:gsub("<[^>]+>", ""), 10, ToastWidth - Left - 10), 12)
	local Height = 42 + BodyHeight

	local Card = self:_Card(self.NotifyHolder, ToastWidth, "Notification", 1, "Left", true)
	local Root, Surface = Card.Root, Card.Surface
	Root.Size = UDim2.fromOffset(ToastWidth, Height)
	Create("UIScale", { Parent = Root, Scale = self.Settings.Scale })
	if IconImage ~= "" then
		Image({
			Name = "Icon",
			Parent = Surface,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 13, 0.5, 0),
			Size = UDim2.fromOffset(20, 20),
			Image = IconImage,
			ImageColor3 = Options.IconColor or Theme.Accent,
		})
	end
	Text({
		Name = "Title",
		Parent = Surface,
		Position = UDim2.fromOffset(Left, 9),
		Size = UDim2.new(1, -(Left + 40), 0, 14),
		Text = Options.Title or self.Config.Title,
		TextColor3 = Emphasis(Theme),
		FontFace = Fonts.Bold,
		RichText = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Text({
		Name = "Time",
		Parent = Surface,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 9),
		Size = UDim2.fromOffset(40, 14),
		Text = "now",
		TextSize = 10,
		TextColor3 = Faint(Theme, 0.37),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	Text({
		Name = "Body",
		Parent = Surface,
		Position = UDim2.fromOffset(Left, 27),
		Size = UDim2.new(1, -(Left + 10), 0, BodyHeight),
		Text = Body,
		TextSize = 10,
		TextColor3 = Theme.Subtext,
		TextWrapped = true,
		RichText = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	local Progress = Line({
		Name = "Progress",
		Parent = Surface,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = self.Settings.NotifyTimer and 0 or 1,
		ZIndex = 2,
	})

	local Toast = { Root = Root, Height = Height, Owner = self }
	Root.Visible = false
	self:_ShowCard(Card, true)
	table.insert(self.Toasts, Toast)

	local Timer
	local Remaining, Started = Duration, 0
	local function Run()
		Started = os.clock()
		Timer = Tween(Progress, TweenInfo.new(math.max(Remaining, 0.05), Enum.EasingStyle.Linear), { Size = UDim2.fromOffset(0, 1) })
		Timer.Completed:Once(function(State)
			if State == Enum.PlaybackState.Completed then
				Toast:Dismiss()
			end
		end)
	end

	function Toast:Dismiss()
		if self.Gone then
			return
		end
		self.Gone = true
		Timer:Cancel()
		local Owner = self.Owner
		local Index = table.find(Owner.Toasts, self)
		if Index then
			table.remove(Owner.Toasts, Index)
		end
		if Owner.Destroyed then
			Root:Destroy()
			return
		end
		Owner:_LayoutToasts()
		Owner:_ShowCard(Card, false)
		task.delay(Owner:_Info(0.8).Time + 0.05, Root.Destroy, Root)
	end

	-- hovering pauses the timer, clicking closes it
	local Hitbox = Button({ Name = "Hitbox", Parent = Root, Size = UDim2.fromScale(1, 1), ZIndex = 5 })
	Hitbox.MouseEnter:Connect(function()
		if not Toast.Gone and not Toast.Held then
			Toast.Held = true
			Remaining -= os.clock() - Started
			Timer:Cancel()
		end
	end)
	Hitbox.MouseLeave:Connect(function()
		if not Toast.Gone and Toast.Held then
			Toast.Held = false
			Run()
		end
	end)
	Hitbox.Activated:Connect(function()
		Toast:Dismiss()
	end)

	Run()
	while #self.Toasts > 5 do
		self.Toasts[1]:Dismiss()
	end
	self:_LayoutToasts()
	return Toast
end

local function PlayerLabel(Target)
	if typeof(Target) == "Instance" and Target:IsA("Player") then
		if Target.DisplayName ~= Target.Name then
			return "<b>" .. Target.DisplayName .. "</b> " .. Dim("@" .. Target.Name, "#787878")
		end
		return "<b>" .. Target.Name .. "</b>"
	end
	return "<b>" .. tostring(Target or "Unknown") .. "</b>"
end

local function Number(Value)
	Value = tonumber(Value) or 0
	if Value == math.floor(Value) then
		return tostring(Value)
	end
	return string.format("%.1f", Value)
end

function Library:_BuildFeed()
	local Holder = Create("Frame", {
		Name = "HitFeed",
		Parent = self.Gui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 72),
		Size = UDim2.fromOffset(600, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 30,
	}, { List(nil, 4, Enum.HorizontalAlignment.Center) })
	Create("UIScale", { Parent = Holder, Scale = self.Settings.Scale })
	self.Feed = { Holder = Holder, Entries = {}, Order = 0 }
	return self.Feed
end

function Library:NotifyDamage(Options)
	Options = Options or {}
	if self.Destroyed or self.NotificationsEnabled == false then
		return nil
	end
	local Feed = self.Feed or self:_BuildFeed()
	local Holder = Feed.Holder
	local Theme = self.Theme
	if Options.Sound == true then
		self:_Play("Notify")
	end

	local function Describe(Who, Fallback, Color)
		local IsPlayer = typeof(Who) == "Instance" and Who:IsA("Player")
		local Name = IsPlayer and Who.Name or tostring(Who or "Unknown")
		if not Color and IsPlayer and Who.Team then
			Color = Who.TeamColor.Color
		end
		return Name, Color or Fallback
	end
	local AttackerName, AttackerColor = Describe(Options.Attacker or LocalPlayer, Theme.Font, Options.AttackerColor)
	local TargetName, TargetColor = Describe(Options.Target, Theme.Font, Options.TargetColor)

	Feed.Order += 1
	local Root = Create("Frame", {
		Name = "Hit",
		Parent = Feed.Holder,
		LayoutOrder = Feed.Order,
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
	})
	local Canvas = Create("CanvasGroup", {
		Name = "Canvas",
		Parent = Root,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		GroupTransparency = 1,
	}, { Padding(0, 0, 10, 10), List(Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center) })
	local Border = Stroke(Theme.Outline)
	Border.Parent = Canvas

	local function Label(Text, Color, Font, Order)
		return Text and Create("TextLabel", {
			Name = "Label",
			Parent = Canvas,
			LayoutOrder = Order,
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Text = Text,
			TextSize = 11,
			FontFace = Font,
			TextColor3 = Color,
		})
	end
	Label(AttackerName, AttackerColor, Fonts.Bold, 1)
	local IconImage = self:_Icon(Options.Icon)
	if IconImage ~= "" then
		Create("ImageLabel", {
			Name = "Icon",
			Parent = Canvas,
			LayoutOrder = 2,
			Size = UDim2.fromOffset(Options.IconWidth or 18, 16),
			BackgroundTransparency = 1,
			Image = IconImage,
			ImageColor3 = Options.IconColor or Theme.Accent,
			ScaleType = Enum.ScaleType.Fit,
		})
	end
	local Middle = Options.Damage and (Number(Options.Damage) .. " dmg") or (Options.Killed and IconImage == "" and "killed") or nil
	Label(Middle, Options.Killed and Emphasis(Theme) or Faint(Theme, 0.2), Options.Killed and Fonts.Bold or Fonts.Medium, 3)
	Label(TargetName, TargetColor, Fonts.Bold, 4)

	local Entry = { Root = Root }
	table.insert(Feed.Entries, Entry)
	local function Remove(Item)
		if Item.Gone then
			return
		end
		Item.Gone = true
		local Index = table.find(Feed.Entries, Item)
		if Index then
			table.remove(Feed.Entries, Index)
		end
		local Info = self:_Info(1, "Quint", "In")
		self:_Flatten(Item.Canvas, false)
		Tween(Item.Canvas, Info, { GroupTransparency = 1 })
		task.delay(Info.Time, function()
			Item.Root:Destroy()
		end)
	end
	Entry.Canvas = Canvas
	while #Feed.Entries > (Options.Max or 6) do
		Remove(Feed.Entries[1])
	end

	Canvas.Position = UDim2.fromOffset(24, 0)
	local Info = self:_Info(1.2, "Quint", "Out")
	Tween(Canvas, Info, { GroupTransparency = 0, Position = UDim2.new() })
	task.delay(Info.Time, function()
		if not Entry.Gone and Root.Parent then
			local Width = Canvas.AbsoluteSize.X / math.max(Holder.AbsoluteSize.X / 600, 0.01)
			Canvas.AutomaticSize = Enum.AutomaticSize.None
			Canvas.Size = UDim2.new(0, math.ceil(Width), 1, 0)
			Root.AutomaticSize = Enum.AutomaticSize.None
			Root.Size = UDim2.fromOffset(math.ceil(Width), 24)
			self:_Flatten(Canvas, true)
		end
	end)
	task.delay(Options.Duration or 4, function()
		if not self.Destroyed then
			Remove(Entry)
		end
	end)
	return Entry
end

function Library:NotifyMod(Options)
	Options = Options or {}
	local Left = Options.Left == true
	local Lines = { PlayerLabel(Options.Player) .. (Left and " left your server" or (Options.Existing and " is in your server" or " joined your server")) }
	if Options.Role then
		Lines[2] = Dim(tostring(Options.Role), "#787878")
	end
	return self:Notify({
		Title = Options.Title or (Left and "Moderator left" or "Moderator detected"),
		Text = table.concat(Lines, "\n"),
		Icon = Options.Icon or "Shield",
		IconColor = Options.Color,
		Duration = Options.Duration or (Left and 5 or 10),
		Sound = Options.Sound,
	})
end

function Library:WatchMods(Options)
	Options = Options or {}
	local Watch = { Mods = {}, Connections = {} }
	local UserIds = {}
	for _, Id in ipairs(Options.UserIds or {}) do
		UserIds[tonumber(Id) or Id] = true
	end
	local Groups = Options.Groups or (Options.GroupId and { { GroupId = Options.GroupId, MinRank = Options.MinRank } }) or {}
	local Notify = Options.Notify ~= false

	local function Check(Player, Existing)
		if Player == LocalPlayer then
			return
		end
		task.spawn(function()
			local Role
			if UserIds[Player.UserId] then
				Role = Options.Role or "Staff"
			end
			for _, Group in ipairs(Groups) do
				if Role then
					break
				end
				local Ok, Rank = pcall(Player.GetRankInGroup, Player, Group.GroupId)
				if Ok and Rank >= (Group.MinRank or 1) then
					local Named, Name = pcall(Player.GetRoleInGroup, Player, Group.GroupId)
					Role = Named and Name or ("Rank " .. Rank)
				end
			end
			if not Role or Watch.Stopped or self.Destroyed or not Player.Parent then
				return
			end
			Watch.Mods[Player] = Role
			if Notify then
				self:NotifyMod({ Player = Player, Role = Role, Existing = Existing })
			end
			if Options.OnJoin then
				task.spawn(Options.OnJoin, Player, Role, Existing == true)
			end
		end)
	end

	Watch.Connections[1] = self:_Connect(Players.PlayerAdded, Check)
	Watch.Connections[2] = self:_Connect(Players.PlayerRemoving, function(Player)
		local Role = Watch.Mods[Player]
		if not Role then
			return
		end
		Watch.Mods[Player] = nil
		if Notify and Options.NotifyLeave ~= false then
			self:NotifyMod({ Player = Player, Role = Role, Left = true })
		end
		if Options.OnLeave then
			task.spawn(Options.OnLeave, Player, Role)
		end
	end)
	if Options.CheckExisting ~= false then
		for _, Player in ipairs(Players:GetPlayers()) do
			Check(Player, true)
		end
	end

	function Watch:Stop()
		self.Stopped = true
		for _, Connection in ipairs(self.Connections) do
			Connection:Disconnect()
		end
		table.clear(self.Mods)
	end
	function Watch:GetMods()
		local List = {}
		for Player, Role in pairs(self.Mods) do
			List[#List + 1] = { Player = Player, Role = Role }
		end
		return List
	end
	return Watch
end

function Library:_BuildWatermark()
	local Card = self:_Card(self.Gui, 200, "Watermark", 5, "Top")
	local Root = Card.Root
	Root.Position = UDim2.fromOffset(20, 20)
	Root.Size = UDim2.fromOffset(200, 28)
	Root.Visible = false
	self.WatermarkCard = Card
	self.WatermarkShown = self.Config.Watermark

	local Content = Create("Frame", {
		Name = "Content",
		Parent = Card.Surface,
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(0, 0, 1, -2),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
	}, { List(Enum.FillDirection.Horizontal, 9, nil, Enum.VerticalAlignment.Center), Padding(0, 0, 10, 10) })

	local Logo = Image({ Name = "Logo", Parent = Content, LayoutOrder = 1, Size = UDim2.fromOffset(14, 14), Image = Assets.Logo })
	Gradient(Logo)
	local Title = Text({ Name = "Title", Parent = Content, LayoutOrder = 2, Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, Text = self.Config.Title, FontFace = Fonts.Bold, RichText = true })
	self:_Skin(Logo, { ImageColor3 = "Accent" })
	self:_Skin(Title, { TextColor3 = Emphasis })

	local Parts = {}
	for Index, Name in ipairs({ "User", "Fps", "Ping", "Time" }) do
		local Rule = Line({ Name = "Line", Parent = Content, LayoutOrder = Index * 2 + 1, Size = UDim2.fromOffset(1, 12) })
		local Label = Text({ Name = Name, Parent = Content, LayoutOrder = Index * 2 + 2, Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, RichText = true })
		self:_Skin(Rule, { BackgroundColor3 = "Outline" })
		self:_Skin(Label, { TextColor3 = Soft })
		Parts[Name] = { Rule = Rule, Label = Label }
	end
	Parts.User.Label.Text = LocalPlayer.Name
	self.WatermarkParts = Parts

	self:_Connect(Content:GetPropertyChangedSignal("AbsoluteSize"), function()
		Root.Size = UDim2.fromOffset(math.ceil(Content.AbsoluteSize.X / math.max(ScaleOf(Content), 0.01)), 28)
	end)

	local Frames, Elapsed = 0, 0
	self:_Connect(RunService.RenderStepped, function(Delta)
		Frames += 1
		Elapsed += Delta
		if Elapsed < 0.5 then
			return
		end
		local Rate = math.floor(Frames / Elapsed + 0.5)
		Frames, Elapsed = 0, 0
		if not Root.Visible then
			return
		end
		local Ok, Ping = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)
		Parts.Fps.Label.Text = Rate .. Dim(" fps")
		Parts.Ping.Label.Text = math.floor((Ok and Ping or 0) * 1000 + 0.5) .. Dim(" ms")
		Parts.Time.Label.Text = os.date("%I:%M %p"):gsub("^0", "")
	end)

	self.WatermarkTitle = Title
	self:_MakeMovable(Root)
	self:_UpdateWatermark()
	self:_ShowCard(Card, self.WatermarkShown)
end

function Library:_UpdateWatermark()
	for Name, Part in next, self.WatermarkParts do
		local Shown = self.Settings["Show" .. Name]
		Part.Rule.Visible = Shown
		Part.Label.Visible = Shown
	end
end

function Library:SetWatermark(Visible, Title)
	if Visible ~= nil then
		self.WatermarkShown = Visible == true
		self:_ShowCard(self.WatermarkCard, self.WatermarkShown)
		self:_Sync()
	end
	if Title then
		self.WatermarkTitle.Text = Title
	end
end

function Library:_BuildKeybindList()
	local Card = self:_Card(self.Gui, 240, "Keybinds", 5, "Top")
	Card.Root.Position = UDim2.fromOffset(20, 60)
	Card.Root.Visible = false

	local Header = Create("Frame", { Name = "Header", Parent = Card.Surface, Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 22), BorderSizePixel = 0 })
	local Title = Text({ Name = "Title", Parent = Header, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Text = "Keybinds", FontFace = Fonts.Bold })
	self:_Skin(Title, { TextColor3 = "Font" })
	self:_Skin(Header, { BackgroundColor3 = function(Theme)
		return Lift(Theme.Background, 10)
	end })

	self.KeybindCard = Card
	self.KeybindRows = {}
	self:_MakeMovable(Card.Root)
	self:_Painter(function()
		self:_RefreshKeybinds()
	end)
	self:_BindKeybinds()
end

function Library:_KeybindRow(Index)
	local Row = self.KeybindRows[Index]
	if Row then
		return Row
	end
	local Frame = Create("Frame", {
		Name = "Entry",
		Parent = self.KeybindCard.Surface,
		Position = UDim2.fromOffset(0, 28 + (Index - 1) * 20),
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
	})
	local function Label(Name, Right, Width)
		return Text({
			Name = Name,
			Parent = Frame,
			AnchorPoint = Vector2.new(Right and 1 or 0, 0),
			Position = Right and UDim2.new(1, -Right, 0, 0) or UDim2.fromOffset(10, 0),
			Size = UDim2.new(0, Width, 1, 0),
			TextSize = Right and 10 or 11,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Right and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left,
		})
	end
	Row = {
		Frame = Frame,
		Edge = Line({ Name = "Edge", Parent = Frame, Position = UDim2.fromOffset(0, 4), Size = UDim2.fromOffset(2, 12) }),
		Name = Label("Name", nil, 132),
		Mode = Label("Mode", 60, 50),
		Key = Label("Key", 10, 46),
	}
	self.KeybindRows[Index] = Row
	return Row
end

function Library:_RefreshKeybinds()
	local Card = self.KeybindCard
	if not Card or self.Destroyed then
		return
	end
	local Theme, Settings = self.Theme, self.Settings
	local Count = 0
	for _, Bind in ipairs(self.Keybinds) do
		local On = Bind.Active
		if Bind.Value.Key and not Bind.NoList and (On or not Settings.ListActiveOnly) then
			Count += 1
			local Row = self:_KeybindRow(Count)
			Row.Frame.Visible = true
			Row.Edge.Visible = On
			Row.Edge.BackgroundColor3 = Theme.Accent
			Row.Name.Text = Bind.Name
			Row.Name.TextColor3 = On and Theme.Font or Faint(Theme, 0.22)
			Row.Mode.Text = Bind.Value.Mode
			Row.Mode.TextColor3 = Muted(Theme)
			Row.Mode.Visible = Settings.ListModes
			Row.Mode.Position = UDim2.new(1, Settings.ListKeys and -60 or -10, 0, 0)
			Row.Key.Text = "[" .. KeyName(Bind.Value.Key) .. "]"
			Row.Key.TextColor3 = On and Soft(Theme) or Muted(Theme)
			Row.Key.Visible = Settings.ListKeys
		end
	end
	for Index = Count + 1, #self.KeybindRows do
		self.KeybindRows[Index].Frame.Visible = false
	end
	Card.Root.Size = UDim2.fromOffset(240, Count > 0 and 32 + Count * 20 or 24)
	self:_ShowCard(Card, self.KeybindListEnabled and (Count > 0 or not Settings.ListHideEmpty))
end

local MouseKeys = {
	[Enum.UserInputType.MouseButton2] = Enum.KeyCode.Unknown,
	[Enum.UserInputType.MouseButton3] = Enum.KeyCode.Unknown,
}

local function InputKey(Input)
	if Input.UserInputType == Enum.UserInputType.Keyboard then
		return Input.KeyCode
	elseif MouseKeys[Input.UserInputType] then
		return Input.UserInputType
	end
	return nil
end

function Library:_BindKeybinds()
	self:_Connect(UserInputService.InputBegan, function(Input, Processed)
		local Binding = self.Binding
		if Binding then
			local Key = InputKey(Input)
			if not Key then
				return
			end
			if Key == Enum.KeyCode.Escape or Key == Enum.KeyCode.Backspace then
				Key = nil
			end
			task.defer(Binding.FinishBinding, Key)
			return
		end
		if Processed then
			return
		end
		local Key = InputKey(Input)
		if not Key then
			return
		end
		for _, Bind in ipairs(self.Keybinds) do
			if Bind.Value.Key == Key then
				local Mode = Bind.Value.Mode
				if Mode == "Toggle" then
					local Current = Bind.Active
					if Bind.Target and Bind.Target.Value ~= nil then
						Current = Bind.Target.Value == true
						Bind.Active = Current
					end
					Bind:SetActive(not Current)
				elseif Mode == "Hold" then
					Bind:SetActive(true)
				end
			end
		end
	end)
	self:_Connect(UserInputService.InputEnded, function(Input)
		local Key = InputKey(Input)
		if not Key then
			return
		end
		for _, Bind in ipairs(self.Keybinds) do
			if Bind.Value.Key == Key and Bind.Value.Mode == "Hold" then
				Bind:SetActive(false)
			end
		end
	end)
end

function Library:SetKeybindList(Visible)
	self.KeybindListEnabled = Visible == true
	self:_RefreshKeybinds()
	self:_Sync()
end

-- every public server of the game, your own first and friends right after
local ServerWidth = 300
local ServerRow = 36
local ServerRows = 6
local ServerPages = 3
local ServerFaces = 5
local ServerFriends = 3
local ServerSorts = {
	["Best ping"] = { Key = "Ping" },
	Fullest = { Key = "Playing", Descending = true },
	Emptiest = { Key = "Playing" },
}

local function IsFull(Server)
	return Server.Max > 0 and Server.Playing >= Server.Max
end

-- small avatar that shows who it is on hover
function Library:_Face(Parent)
	local Frame = Create("ImageLabel", { Name = "Avatar", Parent = Parent, AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(20, 20), BorderSizePixel = 0, Visible = false })
	local Border = Stroke()
	Border.Parent = Frame
	self:_Skin(Frame, { BackgroundColor3 = "Inline" })
	self:_Skin(Border, { Color = "Outline" })
	local Face = { Frame = Frame, Tip = {} }
	self:_Tooltip(Frame, Face.Tip)

	function Face:Set(Person, Right)
		Frame.Visible = Person ~= nil
		if not Person then
			return
		end
		Frame.Position = UDim2.new(1, -Right, 0.5, 0)
		if self.Id ~= Person.Id then
			self.Id = Person.Id
			self.Tip.Title = Person.DisplayName
			self.Tip.Text = "@" .. Person.Name
			Frame.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48"):format(Person.Id)
		end
	end
	return Face
end

function Library:_BuildServerList()
	local Card = self:_Card(self.Gui, ServerWidth, "Servers", 5, "Top")
	Card.Root.Position = UDim2.new(1, -ServerWidth - 20, 0, 60)
	Card.Root.Visible = false

	local Header = Create("Frame", { Name = "Header", Parent = Card.Surface, Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 22), BorderSizePixel = 0 })
	local Title = Text({ Name = "Title", Parent = Header, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.5, -10, 1, 0), Text = "Servers", FontFace = Fonts.Bold })
	local Status = Text({ Name = "Status", Parent = Header, Position = UDim2.fromScale(0.4, 0), Size = UDim2.new(0.6, -10, 1, 0), TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right })
	self:_Skin(Header, { BackgroundColor3 = function(Theme)
		return Lift(Theme.Background, 10)
	end })
	self:_Skin(Title, { TextColor3 = "Font" })
	self:_Skin(Status, { TextColor3 = Muted })

	local List = {
		Card = Card,
		Status = Status,
		Servers = {},
		Friends = {},
		Shown = {},
		Rows = {},
		Buttons = {},
		Sort = ServerSorts["Best ping"],
	}
	self.ServerCard = List

	Container._Segmented({ Library = self }, Card.Surface, {
		Name = "Sort",
		Position = UDim2.fromOffset(10, 33),
		Size = UDim2.new(1, -20, 0, 20),
	}, { "Best ping", "Fullest", "Emptiest" }, "Best ping", function(Value)
		List.Sort = ServerSorts[Value]
		List.Holder.CanvasPosition = Vector2.zero
		self:_RefreshServers()
		-- big games only send part of the list, so the emptiest ones need their own request
		if List.HasMore then
			self:_LoadServers()
		end
	end)

	List.Holder = Create("ScrollingFrame", {
		Name = "Rows",
		Parent = Card.Surface,
		Position = UDim2.fromOffset(0, 60),
		Size = UDim2.new(1, 0, 1, -100),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})
	self:_Skin(List.Holder, { ScrollBarImageColor3 = function(Theme)
		return Lift(Theme.Outline, 36)
	end })
	List.Holder:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		self:_PaintServers()
	end)

	for Index, Name in ipairs({ "Quick join", "Rejoin" }) do
		local Item = self:_Button(Card.Surface, {
			AnchorPoint = Vector2.new(Index - 1, 1),
			Position = UDim2.new(Index - 1, Index == 1 and 10 or -10, 1, -10),
			Size = UDim2.new(0.5, -14, 0, 22),
		}, Name, "Quiet")
		List.Buttons[Name] = Item
		Item.Frame.Activated:Connect(function()
			self:_Click()
			if self:_ArmServer(Name) then
				self:_JoinServer(Name == "Rejoin" and game.JobId or self:_PickServer())
			end
		end)
	end

	self:_MakeMovable(Card.Root, Header)
	self:_Painter(function()
		self:_RefreshServers()
	end)
	self:_Connect(Players.PlayerAdded, function()
		self:_PaintServers()
	end)
	self:_Connect(Players.PlayerRemoving, function()
		task.defer(self._PaintServers, self)
	end)
	self:_Connect(TeleportService.TeleportInitFailed, function(Player, _, Message)
		if Player == LocalPlayer and List.Joining then
			List.Joining = false
			self:Notify({ Title = "Could not join", Text = Message ~= "" and Message or "That server is not available.", Icon = "Warning" })
		end
	end)
end

-- joining leaves the game, so it takes a second click
function Library:_ArmServer(Key)
	local List = self.ServerCard
	if List.Armed == Key then
		List.Armed = nil
		self:_PaintServers()
		return true
	end
	local Token = {}
	List.Armed, List.ArmToken = Key, Token
	self:_PaintServers()
	task.delay(2.5, function()
		if List.ArmToken == Token and not self.Destroyed then
			List.Armed = nil
			self:_PaintServers()
		end
	end)
	return false
end

-- first server in the current order that has room
function Library:_PickServer()
	for _, Server in ipairs(self.ServerCard.Shown) do
		if not Server.Own and not IsFull(Server) then
			return Server.Id
		end
	end
	return nil
end

function Library:_JoinServer(Id)
	if not Id or Id == "" then
		self:Notify({ Title = "Servers", Text = "There is no server to join.", Icon = "Warning" })
		return
	end
	self.ServerCard.Joining = true
	self:Notify({ Title = "Joining server", Text = "Teleporting you now.", Icon = "Teleport" })
	local Ok = pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, Id, LocalPlayer)
	if not Ok then
		self.ServerCard.Joining = false
		self:Notify({ Title = "Could not join", Text = "Roblox refused the teleport.", Icon = "Warning" })
	end
end

function Library:_FetchServers(Order, Cursor)
	local Url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100&excludeFullGames=false"):format(game.PlaceId, Order)
	if Cursor then
		Url = Url .. "&cursor=" .. HttpService:UrlEncode(Cursor)
	end
	local Ok, Page = pcall(function()
		return HttpService:JSONDecode(game:HttpGet(Url))
	end)
	return Ok and type(Page) == "table" and type(Page.data) == "table" and Page or nil
end

-- friends playing this game, grouped by the server they are in
function Library:_FetchFriends()
	local Ok, Online = pcall(function()
		return LocalPlayer:GetFriendsOnline(200)
	end)
	if not Ok or type(Online) ~= "table" then
		return nil
	end
	local Friends = {}
	for _, Friend in ipairs(Online) do
		local Id = Friend.GameId
		if Friend.PlaceId == game.PlaceId and type(Id) == "string" and Id ~= "" and Id ~= game.JobId then
			Friends[Id] = Friends[Id] or {}
			table.insert(Friends[Id], { Id = Friend.VisitorId, Name = Friend.UserName, DisplayName = Friend.DisplayName or Friend.UserName })
		end
	end
	return Friends
end

-- loads now, then again every 30 seconds for as long as the panel is open
function Library:_LoadServers()
	local List = self.ServerCard
	local Token = {}
	List.LoadToken = Token
	local function Stopped()
		return self.Destroyed or List.LoadToken ~= Token
	end

	task.spawn(function()
		while not Stopped() do
			local Order = List.Sort == ServerSorts.Emptiest and "Asc" or "Desc"
			local Servers, Seen, Cursor = {}, {}, nil
			List.Loading = true
			self:_RefreshServers()
			local Friends = self:_FetchFriends()
			if Stopped() then
				return
			end
			List.Friends = Friends or List.Friends
			for Page = 1, ServerPages do
				local Data = self:_FetchServers(Order, Cursor)
				if Stopped() then
					return
				end
				if not Data then
					List.Failed = Page == 1
					break
				end
				List.Failed = false
				for _, Server in ipairs(Data.data) do
					if type(Server.id) == "string" and not Seen[Server.id] then
						Seen[Server.id] = true
						Servers[#Servers + 1] = {
							Id = Server.id,
							Playing = tonumber(Server.playing) or 0,
							Max = tonumber(Server.maxPlayers) or 0,
							Fps = tonumber(Server.fps),
							Ping = tonumber(Server.ping),
						}
					end
				end
				Cursor = type(Data.nextPageCursor) == "string" and Data.nextPageCursor or nil
				if not Cursor or Page == ServerPages then
					break
				end
				task.wait(0.5)
				if Stopped() then
					return
				end
			end
			List.Loading = false
			-- a failed request keeps the last list on screen
			if not List.Failed then
				List.Servers = Servers
				List.HasMore = Cursor ~= nil
			end
			self:_RefreshServers()
			task.wait(30)
		end
	end)
end

-- sorts the list and sizes the panel
function Library:_RefreshServers()
	local List = self.ServerCard
	if not List or self.Destroyed then
		return
	end
	local Key, Descending = List.Sort.Key, List.Sort.Descending
	local Friends = List.Friends
	local Shown, Known, Own = {}, {}, nil
	for _, Server in ipairs(List.Servers) do
		Known[Server.Id] = true
		if Server.Id == game.JobId then
			Own = Server
		elseif not IsFull(Server) or not self.Settings.ServerHideFull then
			Shown[#Shown + 1] = Server
		end
	end
	-- a friend can be in a server that did not make it into the list
	for Id in next, Friends do
		if not Known[Id] then
			Shown[#Shown + 1] = { Id = Id, Playing = 0, Max = 0 }
		end
	end
	-- friends come first and full servers last, whatever the order
	table.sort(Shown, function(A, B)
		local FriendsA, FriendsB = Friends[A.Id] ~= nil, Friends[B.Id] ~= nil
		if FriendsA ~= FriendsB then
			return FriendsA
		end
		local FullA, FullB = IsFull(A), IsFull(B)
		if FullA ~= FullB then
			return FullB
		end
		local Left, Right = A[Key], B[Key]
		if Left == Right then
			return A.Id < B.Id
		elseif not Left or not Right then
			return Left ~= nil
		end
		if Descending then
			return Left > Right
		end
		return Left < Right
	end)
	table.insert(Shown, 1, { Id = game.JobId, Own = true, Playing = 0, Max = 0, Ping = Own and Own.Ping })
	List.Shown = Shown

	local Count = #List.Servers
	if Count > 0 then
		List.Status.Text = Count .. (List.HasMore and "+" or "") .. " online"
	else
		List.Status.Text = List.Loading and "Loading" or List.Failed and "Could not load, trying again" or "No other servers"
	end
	List.Holder.CanvasSize = UDim2.fromOffset(0, #Shown * ServerRow)
	List.Card.Root.Size = UDim2.fromOffset(ServerWidth, 100 + math.min(#Shown, ServerRows) * ServerRow)
	self:_PaintServers()
end

function Library:_ServerRow(Index)
	local List = self.ServerCard
	local Row = List.Rows[Index]
	if Row then
		return Row
	end
	local Frame = Create("Frame", { Name = "Entry", Parent = List.Holder, Size = UDim2.new(1, 0, 0, ServerRow), BorderSizePixel = 0 })
	Row = {
		Frame = Frame,
		Faces = {},
		Edge = Line({ Name = "Edge", Parent = Frame, Size = UDim2.new(0, 2, 1, 0) }),
		Rule = Line({ Name = "Rule", Parent = Frame, Position = UDim2.new(0, 10, 1, -1), Size = UDim2.new(1, -20, 0, 1) }),
		Title = Text({ Name = "Title", Parent = Frame, Position = UDim2.fromOffset(12, 4), TextTruncate = Enum.TextTruncate.AtEnd }),
		Detail = Text({ Name = "Detail", Parent = Frame, Position = UDim2.fromOffset(12, 18), Size = UDim2.new(1, -62, 0, 13), TextSize = 10 }),
		More = Text({ Name = "More", Parent = Frame, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(0, 24, 1, 0), TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right }),
		Join = Button({ Name = "Join", Parent = Frame, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(0, 34, 1, 0), TextXAlignment = Enum.TextXAlignment.Right }),
	}
	for Spot = 1, ServerFaces do
		Row.Faces[Spot] = self:_Face(Frame)
	end
	Frame.MouseEnter:Connect(function()
		Row.Over = true
		self:_PaintServers()
	end)
	Frame.MouseLeave:Connect(function()
		Row.Over = false
		self:_PaintServers()
	end)
	Row.Join.Activated:Connect(function()
		local Server = Row.Server
		if not Server or IsFull(Server) then
			return
		end
		self:_Click()
		if self:_ArmServer(Server.Id) then
			self:_JoinServer(Server.Id)
		end
	end)
	List.Rows[Index] = Row
	return Row
end

function Library:_PaintServer(Row, Server)
	local Theme, List = self.Theme, self.ServerCard
	local People, Full = List.Friends[Server.Id], IsFull(Server)
	local Playing, Max, Limit, Right = Server.Playing, Server.Max, ServerFriends, 56
	if Server.Own then
		People = {}
		for Index, Player in ipairs(Players:GetPlayers()) do
			People[Index] = { Id = Player.UserId, Name = Player.Name, DisplayName = Player.DisplayName }
		end
		Playing, Max, Limit = #People, Players.MaxPlayers, ServerFaces
		Right = #People > Limit and 38 or 12
	end

	-- a server is named after who is in it, or its player count when nobody is known
	local Count = Max > 0 and ("%d of %d players"):format(Playing, Max) or "Player count unknown"
	local Title, Details = Count, {}
	if Server.Own then
		Title = "Your server"
	elseif People then
		Title = People[1].DisplayName .. (#People > 1 and " and " .. #People - 1 .. " more" or "")
	end
	if Title ~= Count then
		Details[1] = Count
	end
	if Server.Ping then
		Details[#Details + 1] = math.floor(Server.Ping + 0.5) .. " ms"
	end
	if Title == Count and Server.Fps then
		Details[#Details + 1] = math.floor(Server.Fps + 0.5) .. " fps"
	end

	local Faces = People and math.min(#People, Limit) or 0
	for Spot, Face in ipairs(Row.Faces) do
		Face:Set(Spot <= Faces and People[Spot] or nil, Right + (Faces - Spot) * 23)
	end
	Row.Title.Size = UDim2.new(1, -(Right + Faces * 23 + 18), 0, 14)
	Row.Title.Text = Title
	Row.Title.TextColor3 = Full and Muted(Theme) or Theme.Font
	Row.Detail.Text = table.concat(Details, ", ")
	Row.Detail.TextColor3 = Muted(Theme)
	Row.More.Visible = Server.Own == true and Playing > Faces
	Row.More.Text = "+" .. Playing - Faces
	Row.More.TextColor3 = Muted(Theme)

	Row.Frame.BackgroundColor3 = Theme.Hover
	Row.Frame.BackgroundTransparency = Row.Over and not Server.Own and 0.4 or 1
	Row.Edge.Visible = Server.Own == true
	Row.Edge.BackgroundColor3 = Theme.Accent
	Row.Rule.BackgroundColor3 = Theme.Divider

	local Armed = List.Armed == Server.Id
	Row.Join.Visible = not Server.Own
	Row.Join.Text = Full and "Full" or Armed and "Sure?" or "Join"
	Row.Join.TextColor3 = Full and Muted(Theme) or (Armed or Row.Over) and Theme.Accent or Soft(Theme)
end

-- only the rows in view exist, they get reused while scrolling
function Library:_PaintServers()
	local List = self.ServerCard
	if not List or self.Destroyed then
		return
	end
	local First = math.max(math.floor(List.Holder.CanvasPosition.Y / ServerRow), 0)
	for Index = 1, ServerRows + 1 do
		local Server = List.Shown[First + Index]
		if Server then
			local Row = self:_ServerRow(Index)
			Row.Server = Server
			Row.Frame.Visible = true
			Row.Frame.Position = UDim2.fromOffset(0, (First + Index - 1) * ServerRow)
			self:_PaintServer(Row, Server)
		elseif List.Rows[Index] then
			List.Rows[Index].Server = nil
			List.Rows[Index].Frame.Visible = false
		end
	end
	for Name, Item in next, List.Buttons do
		Item.Label.Text = List.Armed == Name and "Sure?" or Name
	end
end

function Library:SetServerList(Visible)
	Visible = Visible == true
	self.Settings.ServerList = Visible
	if Visible and not self.ServerCard then
		self:_BuildServerList()
	end
	local List = self.ServerCard
	if List and List.Enabled ~= Visible then
		List.Enabled = Visible
		List.LoadToken = nil
		if Visible then
			self:_LoadServers()
		end
		self:_ShowCard(List.Card, Visible)
	end
	self:_Sync()
end

local TargetHUD = {}
TargetHUD.__index = TargetHUD

local SessionPanel = {}
SessionPanel.__index = SessionPanel

local function Clock(Seconds)
	Seconds = math.max(math.floor(Seconds), 0)
	local Hours = Seconds // 3600
	local Minutes = (Seconds % 3600) // 60
	if Hours > 0 then
		return string.format("%dh %02dm", Hours, Minutes)
	end
	return string.format("%dm %02ds", Minutes, Seconds % 60)
end

local function Compact(Value)
	if type(Value) ~= "number" then
		return tostring(Value)
	end
	local Size = math.abs(Value)
	if Size >= 1e9 then
		return string.format("%.1fB", Value / 1e9)
	elseif Size >= 1e6 then
		return string.format("%.1fM", Value / 1e6)
	elseif Size >= 1e4 then
		return string.format("%.1fK", Value / 1e3)
	elseif Value == math.floor(Value) then
		return tostring(Value)
	end
	return string.format("%.1f", Value)
end

function Library:AddSession(Options)
	Options = Options or {}
	local Session = setmetatable({ Library = self, Stats = {}, Items = {}, Start = os.clock(), Shown = Options.Visible ~= false }, SessionPanel)

	local Card = self:_Card(self.Gui, Options.Width or 240, "Session", 5, "Top")
	local Root = Card.Root
	Root.AnchorPoint = Vector2.new(0, 0.5)
	Root.Position = Options.Position or UDim2.new(0, 20, 0.5, 0)
	Root.Visible = false
	Session.Card = Card
	Session.Root = Root
	Session.Scale = Create("UIScale", { Parent = Root, Scale = Options.Scale or 1 })
	Session.MaxItems = Options.MaxItems or 8

	local Header = Create("Frame", { Name = "Header", Parent = Card.Surface, Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 22), BorderSizePixel = 0 })
	local Title = Text({ Name = "Title", Parent = Header, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.6, -10, 1, 0), Text = Options.Title or "Session", FontFace = Fonts.Bold, TextTruncate = Enum.TextTruncate.AtEnd })
	local Timer = Text({
		Name = "Time",
		Parent = Header,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.new(0.4, -10, 1, 0),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	local Content = Create("Frame", {
		Name = "Content",
		Parent = Card.Surface,
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, { Padding(8, 10, 10, 10), List(nil, 8) })
	local SubTitle = Text({ Name = "Game", Parent = Content, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 12), TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd, Text = Options.Subtitle or "" })
	SubTitle.Visible = SubTitle.Text ~= ""
	local Grid = Create("Frame", { Name = "Stats", Parent = Content, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, {
		Create("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 30), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local ItemsLine = Line({ Name = "Line", Parent = Content, LayoutOrder = 3 })
	local ItemsHeader = Create("Frame", { Name = "ItemsHeader", Parent = Content, LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1 })
	local ItemsTitle = Text({ Name = "Title", Parent = ItemsHeader, Size = UDim2.fromScale(0.6, 1), Text = Options.ItemsTitle or "Items", TextSize = 10, FontFace = Fonts.Bold })
	local ItemsCount = Text({ Name = "Count", Parent = ItemsHeader, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(0.4, 1), TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right })
	local ItemList = Create("Frame", { Name = "Items", Parent = Content, LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, { List(nil, 3) })

	Session.Ui = {
		Timer = Timer, Grid = Grid, ItemList = ItemList, ItemsLine = ItemsLine, ItemsHeader = ItemsHeader, ItemsCount = ItemsCount, SubTitle = SubTitle,
	}

	Session.Painter = self:_Painter(function()
		local Theme = self.Theme
		Header.BackgroundColor3 = Lift(Theme.Background, 10)
		Title.TextColor3 = Theme.Font
		Timer.TextColor3 = Soft(Theme)
		SubTitle.TextColor3 = Muted(Theme)
		ItemsLine.BackgroundColor3 = Theme.Divider
		ItemsTitle.TextColor3 = Muted(Theme)
		ItemsCount.TextColor3 = Muted(Theme)
		for _, Stat in ipairs(Session.Stats) do
			Stat.Label.TextColor3 = Faint(Theme, 0.15)
			Stat.Value.TextColor3 = Stat.Color or Emphasis(Theme)
		end
		for _, Item in ipairs(Session.Items) do
			Item.Name.TextColor3 = Soft(Theme)
			Item.Count.TextColor3 = Theme.Font
		end
	end)

	for _, Stat in ipairs(Options.Stats or { { "Wins", 0 }, { "Losses", 0 } }) do
		Session:AddStat(Stat[1] or Stat.Name, Stat[2] or Stat.Value or 0, Stat.Color)
	end
	if Options.WinRate ~= false and Session:_Find("Wins") and Session:_Find("Losses") then
		Session:AddStat("Win rate", "0%")
		Session.AutoRate = true
		Session:_Rate()
	end
	for _, Item in ipairs(Options.Items or {}) do
		Session:SetItem(Item[1] or Item.Name, Item[2] or Item.Count or 1)
	end
	Session:_LayoutItems()

	self:_Fit(Root, Content, 24)
	if Options.Draggable ~= false then
		self:_MakeMovable(Root)
	end
	self:_ShowCard(Card, Session.Shown)

	Timer.Text = Clock(0)
	task.spawn(function()
		while Root.Parent and not self.Destroyed do
			task.wait(1)
			if Root.Visible then
				Timer.Text = Clock(Session:GetTime())
			end
		end
	end)
	return Session
end

function SessionPanel:_Find(Name)
	for _, Stat in ipairs(self.Stats) do
		if Stat.Key == Name then
			return Stat
		end
	end
end

function SessionPanel:_Rate()
	if not self.AutoRate then
		return
	end
	local Wins, Losses = self:_Find("Wins"), self:_Find("Losses")
	local Total = (tonumber(Wins.Raw) or 0) + (tonumber(Losses.Raw) or 0)
	local Rate = Total > 0 and math.floor((tonumber(Wins.Raw) or 0) / Total * 100 + 0.5) or 0
	local Stat = self:_Find("Win rate")
	Stat.Raw = Rate
	Stat.Value.Text = Rate .. "%"
end

function SessionPanel:AddStat(Name, Value, Color)
	local Existing = self:_Find(Name)
	if Existing then
		self:Set(Name, Value)
		return Existing
	end
	local Cell = Create("Frame", { Name = Name, Parent = self.Ui.Grid, LayoutOrder = #self.Stats + 1, BackgroundTransparency = 1 })
	local Label = Text({ Name = "Label", Parent = Cell, Size = UDim2.new(1, 0, 0, 12), Text = Name, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd })
	local ValueLabel = Text({ Name = "Value", Parent = Cell, Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 16), Text = Compact(Value), TextSize = 13, FontFace = Fonts.Bold, TextTruncate = Enum.TextTruncate.AtEnd })
	local Theme = self.Library.Theme
	Label.TextColor3 = Faint(Theme, 0.15)
	ValueLabel.TextColor3 = Color or Emphasis(Theme)
	local Stat = { Key = Name, Raw = Value, Frame = Cell, Label = Label, Value = ValueLabel, Color = Color }
	self.Stats[#self.Stats + 1] = Stat
	return Stat
end

function SessionPanel:Set(Name, Value)
	local Stat = self:_Find(Name) or self:AddStat(Name, Value)
	Stat.Raw = Value
	Stat.Value.Text = Compact(Value)
	if Name == "Wins" or Name == "Losses" then
		self:_Rate()
	end
	return self
end

function SessionPanel:Increment(Name, Amount)
	local Stat = self:_Find(Name)
	return self:Set(Name, (Stat and tonumber(Stat.Raw) or 0) + (Amount or 1))
end

function SessionPanel:Get(Name)
	local Stat = self:_Find(Name)
	return Stat and Stat.Raw
end

function SessionPanel:RemoveStat(Name)
	for Index, Stat in ipairs(self.Stats) do
		if Stat.Key == Name then
			Stat.Frame:Destroy()
			table.remove(self.Stats, Index)
			return self
		end
	end
	return self
end

function SessionPanel:SetItem(Name, Count)
	Count = Count or 1
	for Index, Item in ipairs(self.Items) do
		if Item.Key == Name then
			if Count <= 0 then
				Item.Frame:Destroy()
				table.remove(self.Items, Index)
			else
				Item.Raw = Count
				Item.Count.Text = "x" .. Compact(Count)
			end
			self:_LayoutItems()
			return self
		end
	end
	if Count <= 0 then
		return self
	end
	local Row = Create("Frame", { Name = Name, Parent = self.Ui.ItemList, LayoutOrder = #self.Items + 1, Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1 })
	local NameLabel = Text({ Name = "Name", Parent = Row, Size = UDim2.new(1, -50, 1, 0), Text = Name, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd })
	local CountLabel = Text({ Name = "Count", Parent = Row, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 50, 1, 0), Text = "x" .. Compact(Count), TextSize = 10, FontFace = Fonts.Bold, TextXAlignment = Enum.TextXAlignment.Right })
	local Theme = self.Library.Theme
	NameLabel.TextColor3 = Soft(Theme)
	CountLabel.TextColor3 = Theme.Font
	self.Items[#self.Items + 1] = { Key = Name, Raw = Count, Frame = Row, Name = NameLabel, Count = CountLabel }
	self:_LayoutItems()
	return self
end

function SessionPanel:AddItem(Name, Amount)
	for _, Item in ipairs(self.Items) do
		if Item.Key == Name then
			return self:SetItem(Name, Item.Raw + (Amount or 1))
		end
	end
	return self:SetItem(Name, Amount or 1)
end

function SessionPanel:RemoveItem(Name)
	return self:SetItem(Name, 0)
end

function SessionPanel:_LayoutItems()
	local Ui = self.Ui
	local Has = #self.Items > 0
	Ui.ItemsLine.Visible = Has
	Ui.ItemsHeader.Visible = Has
	Ui.ItemList.Visible = Has
	local Total = 0
	for Index, Item in ipairs(self.Items) do
		Total += Item.Raw
		Item.Frame.Visible = Index > #self.Items - self.MaxItems
	end
	Ui.ItemsCount.Text = tostring(Compact(Total))
end

function SessionPanel:GetTime()
	return os.clock() - self.Start
end

function SessionPanel:SetSubtitle(Value)
	self.Ui.SubTitle.Text = Value or ""
	self.Ui.SubTitle.Visible = (Value or "") ~= ""
	return self
end

function SessionPanel:Reset()
	self.Start = os.clock()
	for _, Stat in ipairs(self.Stats) do
		if type(Stat.Raw) == "number" then
			Stat.Raw = 0
			Stat.Value.Text = "0"
		end
	end
	self:_Rate()
	for _, Item in ipairs(self.Items) do
		Item.Frame:Destroy()
	end
	table.clear(self.Items)
	self:_LayoutItems()
	self.Ui.Timer.Text = Clock(0)
	return self
end

function SessionPanel:SetVisible(Visible)
	self.Shown = Visible == true
	self.Library:_ShowCard(self.Card, self.Shown)
	return self
end

function SessionPanel:Toggle()
	return self:SetVisible(not self.Shown)
end

function SessionPanel:Destroy()
	self.Library:_Unpaint(self.Painter)
	self.Library:_Unpaint(self.Card.Paint)
	self.Root:Destroy()
end

function Library:AddTargetHUD(Options)
	Options = Options or {}
	local Hud = setmetatable({ Library = self, Bars = {}, Stats = {}, Order = 0 }, TargetHUD)

	local Card = self:_Card(self.Gui, 240, "TargetHUD", 5, "Top")
	local Root, Surface = Card.Root, Card.Surface
	Root.AnchorPoint = Vector2.new(0.5, 0)
	Root.Position = Options.Position or UDim2.new(0.5, 0, 0.62, 0)
	Root.Visible = false
	Hud.Card = Card
	Hud.Root = Root
	Hud.Scale = Create("UIScale", { Parent = Root, Scale = Options.Scale or 1 })

	local Avatar = self:_AvatarBox(Surface)
	local DisplayName = Text({ Name = "DisplayName", Parent = Surface, Position = UDim2.fromOffset(58, 14), Size = UDim2.new(1, -138, 0, 16), Text = "No target", TextSize = 12, FontFace = Fonts.Bold, TextTruncate = Enum.TextTruncate.AtEnd })
	local Username = Text({ Name = "Username", Parent = Surface, Position = UDim2.fromOffset(58, 32), Size = UDim2.new(1, -138, 0, 14), TextSize = 10, RichText = true, TextTruncate = Enum.TextTruncate.AtEnd })
	local Distance = Text({ Name = "Distance", Parent = Surface, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 14), Size = UDim2.fromOffset(80, 16), TextSize = 10, FontFace = Fonts.Bold, TextXAlignment = Enum.TextXAlignment.Right })
	local StateHolder = Create("Frame", {
		Name = "State",
		Parent = Surface,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 32),
		Size = UDim2.fromOffset(80, 14),
		BackgroundTransparency = 1,
	}, { List(Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
	local StateIcon = Image({ Name = "Icon", Parent = StateHolder, LayoutOrder = 1, Size = UDim2.fromOffset(12, 12), Image = self:_Icon("Target"), Visible = false })
	local State = Text({ Name = "Label", Parent = StateHolder, LayoutOrder = 2, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, TextSize = 10, Text = "None" })

	local Content = Create("Frame", {
		Name = "Content",
		Parent = Surface,
		Position = UDim2.fromOffset(0, 60),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, { Padding(0, 0, 10, 10), List(nil, 7) })
	local Bars = Create("Frame", { Name = "Bars", Parent = Content, LayoutOrder = 1, Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, { List(nil, 5) })

	local ScoreLine = Line({ Name = "Line", Parent = Content, LayoutOrder = 2 })
	local Score = Create("Frame", { Name = "Score", Parent = Content, LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 21), BackgroundTransparency = 1 })
	local Me = Text({ Name = "Me", Parent = Score, Size = UDim2.new(0.4, 0, 0, 14), FontFace = Fonts.Bold, RichText = true, TextTruncate = Enum.TextTruncate.AtEnd })
	local ScoreLabel = Text({ Name = "Label", Parent = Score, Position = UDim2.fromScale(0.35, 0), Size = UDim2.new(0.3, 0, 0, 14), Text = "Kills", TextSize = 10, TextXAlignment = Enum.TextXAlignment.Center })
	local Them = Text({ Name = "Them", Parent = Score, Position = UDim2.fromScale(0.6, 0), Size = UDim2.new(0.4, 0, 0, 14), FontFace = Fonts.Bold, RichText = true, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd })
	local MeFill = Line({ Name = "MeFill", Parent = Score, Position = UDim2.new(0, 0, 1, -3), Size = UDim2.new(0.5, -1, 0, 3) })
	local ThemFill = Line({ Name = "ThemFill", Parent = Score, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 1, -3), Size = UDim2.new(0.5, -1, 0, 3) })

	local StatsLine = Line({ Name = "Line", Parent = Content, LayoutOrder = 4 })
	local Stats = Create("Frame", { Name = "Stats", Parent = Content, LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1 }, {
		List(Enum.FillDirection.Horizontal, 0, nil, Enum.VerticalAlignment.Center),
	})

	Hud.Ui = {
		State = State, StateIcon = StateIcon, Avatar = Avatar, DisplayName = DisplayName, Username = Username, Distance = Distance,
		BarHolder = Bars, Score = Score, ScoreLine = ScoreLine, Me = Me, Them = Them, ScoreLabel = ScoreLabel,
		MeFill = MeFill, ThemFill = ThemFill, StatsHolder = Stats, StatsLine = StatsLine,
	}
	Hud.ScoreData = { Me = 0, Them = 0, Visible = Options.Score ~= false }

	Hud.Painter = self:_Painter(function()
		local Theme = self.Theme
		Avatar.BackgroundColor3 = Theme.Inline
		DisplayName.TextColor3 = Emphasis(Theme)
		Username.TextColor3 = Faint(Theme, 0.22)
		Distance.TextColor3 = Theme.Font:Lerp(Theme.Subtext, 0.2)
		ScoreLine.BackgroundColor3 = Theme.Divider
		StatsLine.BackgroundColor3 = Theme.Divider
		ScoreLabel.TextColor3 = Faint(Theme, 0.22)
		StateIcon.ImageColor3 = Theme.Accent
		State.TextColor3 = Hud.Target and Theme.Accent or Muted(Theme)
		Hud:_PaintScore()
		for _, Bar in ipairs(Hud.Bars) do
			Bar:_Paint(true)
		end
		for _, Stat in ipairs(Hud.Stats) do
			Stat:_Paint()
		end
	end)

	for _, Bar in ipairs(Options.Bars or { { Name = "Health", Max = 100, Value = 100 } }) do
		Hud:AddBar(Bar.Name, Bar)
	end
	for _, Stat in ipairs(Options.Stats or {}) do
		Hud:AddStat(Stat[1] or Stat.Key, Stat[2] or Stat.Value)
	end
	Hud:_Layout()
	self:_Fit(Root, Content, 68)
	if Options.Draggable ~= false then
		self:_MakeMovable(Root)
	end
	if Options.Visible ~= false then
		Hud:Show()
	end
	return Hud
end

function Library:_AvatarBox(Parent)
	local Avatar = Create("ImageLabel", { Name = "Avatar", Parent = Parent, Position = UDim2.fromOffset(10, 12), Size = UDim2.fromOffset(38, 38), BorderSizePixel = 0 })
	local Border = Stroke()
	Border.Parent = Avatar
	Border.Color = self.Theme.Outline
	return Avatar
end

function TargetHUD:_Layout()
	local Ui = self.Ui
	Ui.Score.Visible = self.ScoreData.Visible
	Ui.ScoreLine.Visible = self.ScoreData.Visible
	Ui.StatsHolder.Visible = #self.Stats > 0
	Ui.StatsLine.Visible = #self.Stats > 0
	Ui.BarHolder.Visible = #self.Bars > 0
	for Index, Stat in ipairs(self.Stats) do
		Stat.Label.Size = UDim2.fromScale(1 / #self.Stats, 1)
		Stat.Label.TextXAlignment = (Index == 1 and Enum.TextXAlignment.Left)
			or (Index == #self.Stats and Enum.TextXAlignment.Right)
			or Enum.TextXAlignment.Center
	end
end

function TargetHUD:SetTarget(Player)
	local Ui = self.Ui
	if typeof(Player) ~= "Instance" or not Player:IsA("Player") then
		if self.Target == nil and Ui.DisplayName.Text == "No target" then
			return
		end
		self.Target = nil
		Ui.DisplayName.Text = "No target"
		Ui.Username.Text = ""
		Ui.Avatar.Image = ""
		Ui.Distance.Text = ""
		self:SetState("None")
		return
	end
	if self.Target ~= Player then
		self.Target = Player
		Ui.DisplayName.Text = Player.DisplayName
		Ui.Avatar.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", Player.UserId)
		self:SetTeam(Player.Team and Player.Team.Name)
		local Info = self.Library:_Info(1.4, "Quint", "Out")
		for _, Label in ipairs({ Ui.DisplayName, Ui.Username }) do
			Label.TextTransparency = 1
			Tween(Label, Info, { TextTransparency = 0 })
		end
		Ui.Avatar.ImageTransparency = 1
		Tween(Ui.Avatar, Info, { ImageTransparency = 0 })
		self:SetState("Locked")
	end
end

function TargetHUD:SetState(Value)
	local Ui, Theme = self.Ui, self.Library.Theme
	Value = tostring(Value)
	Ui.State.Text = Value:sub(1, 1):upper() .. Value:sub(2)
	Ui.State.TextColor3 = self.Target and Theme.Accent or Muted(Theme)
	Ui.StateIcon.Visible = self.Target ~= nil
end

function TargetHUD:SetDistance(Studs)
	self.Ui.Distance.Text = Studs and string.format("%.1f studs", Studs) or ""
end

function TargetHUD:SetTeam(Value)
	local Name = self.Target and ("@" .. self.Target.Name) or ""
	local Team = Value and tostring(Value) or ""
	self.Ui.Username.Text = Team ~= "" and (Name .. "  " .. Dim(Team)) or Name
end

local BarColors = { Health = Green, Ammo = Yellow }

local Bar = {}
Bar.__index = Bar

function TargetHUD:AddBar(Name, Options)
	Options = Options or {}
	self.Order += 1
	local Track = Create("Frame", { Name = Name, Parent = self.Ui.BarHolder, LayoutOrder = Options.Order or self.Order, Size = UDim2.new(1, 0, 0, 15), BorderSizePixel = 0 })
	local Border = Stroke()
	Border.Parent = Track
	local Fill = Line({ Name = "Fill", Parent = Track, Size = UDim2.fromScale(0, 1) })
	Gradient(Fill)
	local function Label(Align, Font)
		return Text({
			Parent = Track,
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(1, -12, 1, 0),
			TextSize = 10,
			FontFace = Font,
			TextXAlignment = Align,
			TextStrokeColor3 = Grey(0),
			TextStrokeTransparency = 0.65,
			ZIndex = 2,
		})
	end
	local Object = setmetatable({
		Hud = self,
		Library = self.Library,
		Name = Name,
		Frame = Track,
		Border = Border,
		Fill = Fill,
		LabelText = Label(Enum.TextXAlignment.Left, Fonts.Medium),
		ValueText = Label(Enum.TextXAlignment.Right, Fonts.Bold),
		Value = Options.Value or 0,
		Max = Options.Max or 100,
		Color = Options.Color,
	}, Bar)
	Object.LabelText.Text = Name
	self.Bars[#self.Bars + 1] = Object
	Object:_Paint(true)
	self:_Layout()
	return Object
end

function Bar:_Paint(Instant)
	local Theme = self.Library.Theme
	local Alpha = self.Max > 0 and math.clamp(self.Value / self.Max, 0, 1) or 0
	self.Frame.BackgroundColor3 = Theme.Inline
	self.Border.Color = Theme.Outline
	self.LabelText.TextColor3 = Grey(235)
	self.ValueText.TextColor3 = Grey(255)
	self.ValueText.Text = string.format("%d / %d", math.floor(self.Value + 0.5), math.floor(self.Max + 0.5))
	self.Library:_Set(self.Fill, Instant, {
		BackgroundColor3 = self.Color or BarColors[self.Name] or SliderColor(Theme),
		Size = UDim2.fromScale(Alpha, 1),
	})
end

function Bar:Set(Value, Max)
	Value = tonumber(Value) or 0
	Max = tonumber(Max) or self.Max
	-- scripts call this every frame, only start a tween when something moved
	if Value == self.Value and Max == self.Max then
		return
	end
	self.Value, self.Max = Value, Max
	self:_Paint(false)
end

function Bar:SetColor(Color)
	if Color ~= self.Color then
		self.Color = Color
		self:_Paint(false)
	end
end

function Bar:SetName(Name)
	self.Name = Name
	self.LabelText.Text = Name
end

function Bar:SetVisible(Visible)
	self.Frame.Visible = Visible
end

function Bar:Remove()
	local Bars = self.Hud.Bars
	local Index = table.find(Bars, self)
	if Index then
		table.remove(Bars, Index)
	end
	self.Frame:Destroy()
	self.Hud:_Layout()
end

function TargetHUD:GetBar(Name)
	for _, Item in ipairs(self.Bars) do
		if Item.Name == Name then
			return Item
		end
	end
	return nil
end

function TargetHUD:SetBar(Name, Value, Max)
	local Item = self:GetBar(Name)
	if Item then
		Item:Set(Value, Max)
	end
	return Item
end

function TargetHUD:SetBarColor(Name, Color)
	local Item = self:GetBar(Name)
	if Item then
		Item:SetColor(Color)
	end
	return Item
end

function TargetHUD:_PaintScore()
	local Ui, Data = self.Ui, self.ScoreData
	local Theme = self.Library.Theme
	Ui.Me.TextColor3 = Emphasis(Theme)
	Ui.Them.TextColor3 = Soft(Theme)
	Ui.Me.Text = Dim(Data.MeLabel or "You") .. "  " .. tostring(Data.Me)
	Ui.Them.Text = tostring(Data.Them) .. "  " .. Dim(Data.ThemLabel or "Them")
	local Total = Data.Me + Data.Them
	local Share = Total > 0 and Data.Me / Total or 0.5
	Tween(Ui.MeFill, Fast, { Size = UDim2.new(Share, -1, 0, 3), BackgroundColor3 = Data.MeColor or Theme.Accent })
	Tween(Ui.ThemFill, Fast, { Size = UDim2.new(1 - Share, -1, 0, 3), BackgroundColor3 = Data.ThemColor or Lift(Theme.Outline, 16) })
end

function TargetHUD:SetScore(Me, Them)
	local Data = self.ScoreData
	Me, Them = tonumber(Me) or 0, tonumber(Them) or 0
	if Me ~= Data.Me or Them ~= Data.Them then
		Data.Me, Data.Them = Me, Them
		self:_PaintScore()
	end
end

function TargetHUD:SetScoreColors(MeColor, ThemColor)
	local Data = self.ScoreData
	if MeColor ~= Data.MeColor or ThemColor ~= Data.ThemColor then
		Data.MeColor, Data.ThemColor = MeColor, ThemColor
		self:_PaintScore()
	end
end

function TargetHUD:SetScoreLabels(Label, MeLabel, ThemLabel)
	if Label then
		self.Ui.ScoreLabel.Text = Label
	end
	self.ScoreData.MeLabel = MeLabel or self.ScoreData.MeLabel
	self.ScoreData.ThemLabel = ThemLabel or self.ScoreData.ThemLabel
	self:_PaintScore()
end

function TargetHUD:ShowScore(Visible)
	self.ScoreData.Visible = Visible
	self:_Layout()
end

local Stat = {}
Stat.__index = Stat

function TargetHUD:AddStat(Key, Value)
	local Index = #self.Stats + 1
	local Label = Text({
		Name = Key,
		Parent = self.Ui.StatsHolder,
		LayoutOrder = Index,
		Size = UDim2.fromScale(1, 1),
		TextSize = 10,
		RichText = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local Object = setmetatable({ Hud = self, Library = self.Library, Key = Key, Value = Value, Label = Label }, Stat)
	self.Stats[Index] = Object
	Object:_Paint()
	self:_Layout()
	return Object
end

function Stat:_Paint()
	local Theme = self.Library.Theme
	self.Label.TextColor3 = Theme.Font:Lerp(Theme.Subtext, 0.17)
	self.Label.Text = Dim(self.Key) .. " " .. tostring(self.Value)
end

function Stat:Set(Value)
	if Value ~= self.Value then
		self.Value = Value
		self:_Paint()
	end
end

function Stat:Remove()
	local Stats = self.Hud.Stats
	local Index = table.find(Stats, self)
	if Index then
		table.remove(Stats, Index)
	end
	self.Label:Destroy()
	self.Hud:_Layout()
end

function TargetHUD:GetStat(Key)
	for _, Item in ipairs(self.Stats) do
		if Item.Key == Key then
			return Item
		end
	end
	return nil
end

function TargetHUD:SetStat(Key, Value)
	local Item = self:GetStat(Key) or self:AddStat(Key, Value)
	Item:Set(Value)
	return Item
end

function TargetHUD:Show()
	self.Library:_ShowCard(self.Card, true)
end

function TargetHUD:Hide()
	self.Library:_ShowCard(self.Card, false)
end

function TargetHUD:SetScale(Scale)
	self.Scale.Scale = Scale
end

function TargetHUD:Destroy()
	self.Library:_Unpaint(self.Painter)
	self.Library:_Unpaint(self.Card.Paint)
	self.Root:Destroy()
	table.clear(self.Bars)
	table.clear(self.Stats)
end

local WeatherRoles = {
	Snow = { Speed = { 28, 70 }, Size = { 2, 5 }, Fade = { 0.25, 0.7 } },
	Rain = { Speed = { 650, 950 }, Size = { 12, 20 }, Fade = { 0.55, 0.8 } },
	Star = { Speed = { 3, 9 }, Size = { 1, 3 }, Fade = { 0.1, 0.55 } },
	Meteor = { Speed = { 900, 1400 }, Size = { 90, 170 }, Fade = { 0, 0.15 } },
}

local WeatherKinds = {
	Snow = { { "Snow", 70 } },
	Rain = { { "Rain", 90 } },
	["Shooting stars"] = { { "Star", 40 }, { "Meteor", 14 } },
}

local WeatherOrder = { "Off", "Snow", "Rain", "Shooting stars" }
local RainSlant = 0.16
local MeteorTail = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.75, 0.65),
	NumberSequenceKeypoint.new(1, 0),
})

function Library:_BuildWeather()
	self.WeatherLayer = Create("Frame", {
		Name = "Weather",
		Parent = self.Gui,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 0,
	})
	self.Particles = {}
	self.WeatherAlpha = 0
	self.WeatherCount = 0
	self:_Connect(RunService.RenderStepped, function(Delta)
		self:_StepWeather(math.min(Delta, 0.1))
	end)
end

function Library:_SpawnParticle(Particle, Screen, Anywhere)
	local Role = Particle.Role
	local Spec = WeatherRoles[Role]
	local Random = math.random
	local Object = Particle.Object
	Particle.Speed = Spec.Speed[1] + Random() * (Spec.Speed[2] - Spec.Speed[1])
	Particle.Size = Spec.Size[1] + Random() * (Spec.Size[2] - Spec.Size[1])
	Particle.Fade = Spec.Fade[1] + Random() * (Spec.Fade[2] - Spec.Fade[1])
	Particle.Phase = Random() * math.pi * 2
	Particle.Sway = 8 + Random() * 18
	Particle.Rate = 0.6 + Random() * 1.4
	Particle.Wait = 0
	Particle.X = Random() * (Screen.X + 80) - 40
	Particle.Y = Anywhere and Random() * Screen.Y or -Particle.Size - Random() * 60
	Particle.Tail.Enabled = Role == "Meteor"
	Object.AnchorPoint = Vector2.zero
	if Role == "Snow" or Role == "Star" then
		local Size = Role == "Star" and math.floor(Particle.Size + 0.5) or Particle.Size
		Object.Size = UDim2.fromOffset(Size, Size)
		Object.Rotation = 0
		Particle.Corner.CornerRadius = UDim.new(1, 0)
	elseif Role == "Rain" then
		Object.Size = UDim2.fromOffset(1, Particle.Size)
		Object.Rotation = -math.deg(math.atan(RainSlant))
		Particle.Corner.CornerRadius = UDim.new(0, 0)
	else
		local Angle = math.rad(24 + Random() * 16)
		Particle.Direction = Vector2.new(math.cos(Angle), math.sin(Angle))
		Particle.X = Random() * Screen.X * 0.9 - Screen.X * 0.2
		Particle.Y = -20 - Random() * 160
		Particle.Wait = Anywhere and Random() * 2.5 or 0.3 + Random() * 2.2
		Object.AnchorPoint = Vector2.new(0.5, 0.5)
		Object.Size = UDim2.fromOffset(Particle.Size, 2)
		Object.Rotation = math.deg(Angle)
		Particle.Corner.CornerRadius = UDim.new(1, 0)
		Particle.Tail.Transparency = MeteorTail
	end
end

function Library:SetWeather(Kind, Color)
	if not WeatherKinds[Kind] then
		Kind = "Off"
	end
	self.Settings.Weather = Kind
	if Color ~= nil then
		self.Settings.WeatherColor = typeof(Color) == "Color3" and Color or nil
	end
	-- the intro has its own stars and puts this back when it ends
	if Kind ~= "Off" and not self.InIntro then
		self:_FillWeather(Kind)
	end
end

function Library:_FillWeather(Kind)
	self.WeatherTint = nil
	local Screen, Index = Viewport(), 0
	for _, Group in ipairs(WeatherKinds[Kind]) do
		for _ = 1, Group[2] do
			Index += 1
			local Particle = self.Particles[Index]
			if not Particle then
				local Object = Line({ Name = "Particle", Parent = self.WeatherLayer, BackgroundColor3 = Grey(255), BackgroundTransparency = 1 })
				Particle = {
					Object = Object,
					Corner = Create("UICorner", { Parent = Object }),
					Tail = Create("UIGradient", { Parent = Object, Enabled = false }),
				}
				self.Particles[Index] = Particle
			end
			Particle.Role = Group[1]
			Particle.Object.Visible = true
			self:_SpawnParticle(Particle, Screen, true)
		end
	end
	for Extra = Index + 1, #self.Particles do
		self.Particles[Extra].Object.Visible = false
	end
	self.WeatherCount = Index
end

function Library:SetWeatherColor(Color)
	self.Settings.WeatherColor = typeof(Color) == "Color3" and Color or nil
end

function Library:_StepWeather(Delta)
	local Active = self.InIntro or (self.Visible and WeatherKinds[self.Settings.Weather] ~= nil)
	local Target = Active and 1 or 0
	local Alpha = self.WeatherAlpha
	if Alpha == Target then
		if Target == 0 then
			if self.WeatherLayer.Visible then
				self.WeatherLayer.Visible = false
			end
			return
		end
	else
		local Rate = Delta / math.max(self.Anim.Enabled and self.Anim.Speed * 2.4 or 0, 0.001)
		Alpha = Target > Alpha and math.min(Alpha + Rate, 1) or math.max(Alpha - Rate, 0)
		self.WeatherAlpha = Alpha
	end
	if self.WeatherCount == 0 then
		return
	end
	self.WeatherLayer.Visible = true
	local Screen, Clock = Viewport(), os.clock()
	local Color = self.InIntro and Grey(240) or self.Settings.WeatherColor or self.Theme.Font
	local Recolor = Color ~= self.WeatherTint
	self.WeatherTint = Color
	for Index = 1, self.WeatherCount do
		local Particle = self.Particles[Index]
		local Object, Role = Particle.Object, Particle.Role
		local X, Strength = Particle.X, 1
		if Role == "Meteor" then
			if Particle.Wait > 0 then
				Particle.Wait -= Delta
				if Object.Visible then
					Object.Visible = false
				end
				continue
			else
				if not Object.Visible then
					Object.Visible = true
				end
				local Step = Particle.Direction * Particle.Speed * Delta
				Particle.X += Step.X
				Particle.Y += Step.Y
				X = Particle.X
				if Particle.Y > Screen.Y + Particle.Size or X > Screen.X + Particle.Size then
					self:_SpawnParticle(Particle, Screen, false)
					Strength = 0
				end
			end
		else
			Particle.Y += Particle.Speed * Delta
			if Role == "Snow" then
				X += math.sin(Clock * 0.9 + Particle.Phase) * Particle.Sway
			elseif Role == "Rain" then
				Particle.X += Particle.Speed * RainSlant * Delta
				X = Particle.X
			else
				Strength = 0.55 + 0.45 * math.sin(Clock * Particle.Rate + Particle.Phase)
			end
			if Particle.Y > Screen.Y + 20 or X > Screen.X + 60 then
				self:_SpawnParticle(Particle, Screen, false)
			end
		end
		Object.Position = UDim2.fromOffset(X, Particle.Y)
		if Recolor then
			Object.BackgroundColor3 = Color
		end
		Object.BackgroundTransparency = 1 - (1 - Particle.Fade) * Alpha * Strength
	end
end

function Library:_Sparks(Parent, Centre, Pace)
	for Index = 1, 10 do
		local Side = Index <= 5 and -1 or 1
		local Spark = Line({
			Name = "Spark",
			Parent = Parent,
			Position = UDim2.fromOffset(Centre.X + Side * math.random(14, 34), Centre.Y - math.random(6, 24)),
			Size = UDim2.fromOffset(2, 2),
			BackgroundColor3 = self.Theme.Accent,
			ZIndex = 3,
		})
		Tween(Spark, TweenInfo.new(0.5 * Pace, Enum.EasingStyle.Quad), {
			Position = UDim2.fromOffset(Centre.X + Side * math.random(44, 84), Centre.Y + math.random(-34, 26)),
			BackgroundTransparency = 1,
		})
	end
end

-- The umbrella drops in, opens, and the box around it grows into the window.
-- A click skips it. The stars are the "Shooting stars" weather, drawn above the backdrop.
-- picture behind the sections or a character next to the window, saved and shared with the theme
local PicturePlaces = { "Fill", "Left", "Right", "Outside left", "Outside right" }
local PictureSides = { ["Outside left"] = -1, ["Outside right"] = 1 }

function Library:_BuildPicture()
	self.Picture = Image({ Name = "Picture", Parent = self.Canvas, Visible = false, ZIndex = -1 })
	self:_Painter(function()
		local Id = self.Style.PictureOn and self.Style.Picture or ""
		if Id ~= self.PictureId then
			self:_LoadPicture(Id)
		end
		self:_PlacePicture()
	end)
end

function Library:_PlacePicture()
	local Style, Picture = self.Style, self.Picture
	local Place = Style.PictureFit
	local Outside = PictureSides[Place]
	self.PictureInside = self.PictureShown and not Outside
	if Outside then
		Picture.Parent = self.Body
		Picture.ZIndex = 0
	else
		-- the canvas swaps its children into a plain frame, the backdrop is always in the right one
		Picture.Parent = self.Backdrop and self.Backdrop.Parent or self.Canvas
		Picture.ZIndex = -1
	end

	if Place == "Fill" then
		Picture.ScaleType = Enum.ScaleType.Crop
		Picture.SizeConstraint = Enum.SizeConstraint.RelativeXY
		Picture.AnchorPoint, Picture.Position, Picture.Size = Vector2.zero, UDim2.new(), UDim2.fromScale(1, 1)
	else
		local Side = (Place == "Left" or Place == "Outside left") and 0 or 1
		Picture.ScaleType = Enum.ScaleType.Fit
		Picture.SizeConstraint = Enum.SizeConstraint.RelativeYY
		Picture.AnchorPoint = Outside and self:_PictureAnchor(true) or Vector2.new(Side, 1)
		Picture.Position = UDim2.fromScale(Side, 1)
		-- a square box keeps the feet on the bottom edge for any tall picture
		local Size = Style.PictureSize / 100
		Picture.Size = Outside and UDim2.fromScale(Size, Size) or UDim2.fromScale(0.66, 0.92)
	end
	Picture.ImageTransparency = 1 - Style.PictureStrength / 100
end

-- the character is in the middle of its box, the anchor decides how far it stands from the window
function Library:_PictureAnchor(Out)
	local Offset = Out and 0.12 + self.Style.PictureShift / 200 or -0.35
	return Vector2.new(0.5 - Offset * PictureSides[self.Style.PictureFit], 1)
end

-- a character outside slides out from behind the window when the menu opens
function Library:_SlidePicture(Out)
	local Picture = self.Picture
	if not PictureSides[self.Style.PictureFit] or not self.PictureShown then
		return
	end
	local Opacity = 1 - self.Style.PictureStrength / 100
	if not self.Anim.Enabled then
		Picture.AnchorPoint, Picture.ImageTransparency = self:_PictureAnchor(true), Opacity
		return
	end
	if Out then
		Picture.AnchorPoint, Picture.ImageTransparency = self:_PictureAnchor(false), 1
		Tween(Picture, self:_Info(2.4, "Quint"), { AnchorPoint = self:_PictureAnchor(true), ImageTransparency = Opacity })
	else
		Tween(Picture, self:_Info(0.8, nil, "In"), { AnchorPoint = self:_PictureAnchor(false), ImageTransparency = 1 })
	end
end

-- people copy decal ids from the website, the picture inside a decal has another id
local function ResolvePicture(Id)
	local Ok, Objects = pcall(function()
		return game:GetObjects("rbxassetid://" .. Id)
	end)
	local Found = Ok and type(Objects) == "table" and Objects[1]
	if Found then
		local Texture = Found:IsA("Decal") and Found.Texture
		Found:Destroy()
		if Texture and Texture ~= "" then
			return Texture
		end
	end
	return "rbxassetid://" .. Id
end

function Library:_LoadPicture(Id)
	local Picture = self.Picture
	self.PictureId = Id
	self.PictureShown = Id ~= ""
	Picture.Visible = self.PictureShown
	Picture.Image = ""
	if Id == "" then
		return
	end
	task.spawn(function()
		local Loaded = false
		for _, Source in ipairs({ ResolvePicture(Id), ("rbxthumb://type=Asset&id=%s&w=420&h=420"):format(Id) }) do
			if self.Destroyed or self.PictureId ~= Id then
				return
			end
			Picture.Image = Source
			pcall(function()
				ContentProvider:PreloadAsync({ Picture }, function(_, Status)
					Loaded = Status == Enum.AssetFetchStatus.Success
				end)
			end)
			if self.Destroyed or self.PictureId ~= Id then
				return
			end
			if Loaded then
				if self.Visible then
					self:_SlidePicture(true)
				end
				return
			end
		end
		if not self.Destroyed and self.PictureId == Id then
			self.PictureShown = false
			Picture.Visible = false
			self:_RunPainters()
			self:Notify({ Title = "Background image", Text = "Roblox could not load " .. Id .. ". Check the ID, or the image may not be approved.", Icon = "Warning" })
		end
	end)
end

-- moving background inside the menu
local BackdropOrder = { "Off", "Stars", "Rain on glass" }
local StarLayers = {
	{ Count = 50, Size = 1, Shift = 6, Drift = 0.003, Fade = 0.1 },
	{ Count = 34, Size = 2, Shift = 14, Drift = 0.006, Fade = 0 },
	{ Count = 12, Size = 3, Shift = 26, Drift = 0.011, Fade = 0 },
}
local RainRunners, RainBeads = 30, 40
local RunnerTail = NumberSequence.new(1, 0.1)

function Library:_BuildBackdrop()
	self.Backdrop = Create("Frame", {
		Name = "Backdrop",
		Parent = self.Canvas,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 0,
	})
	self:_Connect(RunService.RenderStepped, function(Delta)
		if not self.Window.Visible then
			return
		end
		Delta = math.min(Delta, 0.1)
		if self.Scene then
			self.Scene(Delta)
		end
		self:_StepMusic(Delta)
	end)
end

function Library:SetBackdrop(Kind)
	if not table.find(BackdropOrder, Kind) then
		Kind = "Off"
	end
	self.Settings.Backdrop = Kind
	if self.BackdropKind ~= Kind then
		self.BackdropKind = Kind
		self.Scene = nil
		self.Backdrop:ClearAllChildren()
		if Kind == "Stars" then
			self.Scene = self:_StarScene()
		elseif Kind == "Rain on glass" then
			self.Scene = self:_RainScene()
		end
		self.Backdrop.Visible = self.Scene ~= nil
		-- sections turn into glass while something moves behind them
		self:_RunPainters()
	end
	self:_Sync()
end

function Library:_Glass(Amount)
	local Solid = self.Style.Transparency / 100
	return (self.Scene or self.PictureInside) and math.max(Solid, Amount) or Solid
end

local function Dot(Parent, Size, Color)
	return Create("Frame", {
		Name = "Dot",
		Parent = Parent,
		Size = UDim2.fromOffset(Size, Size),
		BackgroundColor3 = Color,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, Size > 1 and { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) } or nil)
end

-- three layers that drift at their own speed and shift away from the mouse
function Library:_StarScene()
	local Random = math.random
	local Stars, Layers = {}, {}
	for Index, Spec in ipairs(StarLayers) do
		local Layer = Create("Frame", { Name = "Stars", Parent = self.Backdrop, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
		Layers[Index] = Layer
		for Number = 1, Spec.Count do
			Stars[#Stars + 1] = {
				Object = Dot(Layer, Spec.Size, Grey(255)),
				Spec = Spec,
				Accent = Number % 4 == 0,
				X = Random(),
				Y = Random(),
				Rate = 0.5 + Random() * 1.3,
				Phase = Random() * math.pi * 2,
			}
		end
	end
	local Meteor = Line({ Name = "Meteor", Parent = self.Backdrop, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(90, 1), Rotation = 28, BackgroundColor3 = Grey(255), Visible = false })
	Create("UIGradient", { Parent = Meteor, Transparency = RunnerTail })
	local Direction = Vector2.new(math.cos(math.rad(28)), math.sin(math.rad(28))) * 620
	local Place, Wait = Vector2.zero, 2
	local Look, Accent, Font = Vector2.zero, nil, nil

	return function(Delta)
		local Theme = self.Theme
		local Recolor = Accent ~= Theme.Accent or Font ~= Theme.Font
		Accent, Font = Theme.Accent, Theme.Font

		local Window = self.Window
		local Aim = (MousePoint() - Window.AbsolutePosition - Window.AbsoluteSize / 2) / Viewport()
		Look = Look:Lerp(Vector2.new(math.clamp(Aim.X, -1, 1), math.clamp(Aim.Y, -1, 1)), 1 - math.exp(-5 * Delta))
		for Index, Spec in ipairs(StarLayers) do
			Layers[Index].Position = UDim2.fromOffset(-Look.X * Spec.Shift * 2, -Look.Y * Spec.Shift * 2)
		end

		local Clock = os.clock()
		for _, Star in ipairs(Stars) do
			Star.X -= Star.Spec.Drift * Delta
			if Star.X < -0.05 then
				Star.X, Star.Y = 1.05, Random()
			end
			local Object = Star.Object
			Object.Position = UDim2.fromScale(Star.X, Star.Y)
			Object.BackgroundTransparency = 1 - (1 - Star.Spec.Fade) * (0.6 + 0.4 * math.sin(Clock * Star.Rate + Star.Phase))
			if Recolor then
				Object.BackgroundColor3 = Star.Accent and Accent or Font
			end
		end

		Wait -= Delta
		if Wait > 0 then
			return
		end
		local Width, Height = Window.Size.X.Offset, Window.Size.Y.Offset
		if not Meteor.Visible then
			Place = Vector2.new(Random() * Width * 0.7 - 60, -30)
			Meteor.BackgroundColor3 = Font
			Meteor.Visible = true
		end
		Place += Direction * Delta
		Meteor.Position = UDim2.fromOffset(Place.X, Place.Y)
		if Place.X > Width + 60 or Place.Y > Height + 40 then
			Meteor.Visible = false
			Wait = 3 + Random() * 5
		end
	end
end

-- beads sit on the glass, runners slide down in bursts and wipe the beads they touch
function Library:_RainScene()
	local Random = math.random
	local Runners, Beads = {}, {}
	local Tint
	for Index = 1, RainBeads do
		Beads[Index] = { Object = Dot(self.Backdrop, Random(1, 3), Grey(255)), Life = 0, Age = 0, X = 0, Y = 0 }
	end
	for Index = 1, RainRunners do
		local Head = Dot(self.Backdrop, 4, Grey(255))
		Head.AnchorPoint = Vector2.new(0.5, 0.5)
		Head.Size = UDim2.fromOffset(3, 6)
		Head.BackgroundTransparency = 0.05
		local Trail = Line({ Name = "Trail", Parent = self.Backdrop, AnchorPoint = Vector2.new(0.5, 1), BackgroundColor3 = Grey(255), BackgroundTransparency = 0.25 })
		Create("UIGradient", { Parent = Trail, Rotation = 90, Transparency = RunnerTail })
		Runners[Index] = { Head = Head, Trail = Trail, X = Random() * self.Window.Size.X.Offset, Y = Random() * self.Window.Size.Y.Offset, Speed = 0, Goal = 0, Tail = 14 + Random() * 50, Wait = Random() * 2 }
	end

	return function(Delta)
		local Width, Height = self.Window.Size.X.Offset, self.Window.Size.Y.Offset
		local Color = self.Theme.Font:Lerp(self.Theme.Accent, 0.5)
		if Color ~= Tint then
			Tint = Color
			for _, Object in ipairs(self.Backdrop:GetChildren()) do
				Object.BackgroundColor3 = Color
			end
		end

		for _, Runner in ipairs(Runners) do
			Runner.Wait -= Delta
			if Runner.Wait <= 0 then
				-- stuck for a moment, then it lets go
				local Moving = Runner.Goal > 0
				Runner.Goal = Moving and 0 or 60 + Random() * 200
				Runner.Wait = Moving and 0.3 + Random() * 1.6 or 0.3 + Random() * 0.9
				Runner.Lean = (Random() - 0.5) * 0.12
			end
			Runner.Speed += (Runner.Goal - Runner.Speed) * (1 - math.exp(-5 * Delta))
			Runner.Y += Runner.Speed * Delta
			Runner.X += Runner.Speed * (Runner.Lean or 0) * Delta
			if Runner.Y > Height + 110 then
				Runner.X, Runner.Y, Runner.Tail = Random() * Width, -6, 14
			end
			-- the streak dries slower than the drop moves
			Runner.Tail = math.clamp(Runner.Tail + (Runner.Speed * 0.9 - 26) * Delta, 14, 110)
			Runner.Head.Position = UDim2.fromOffset(Runner.X, Runner.Y)
			Runner.Trail.Position = UDim2.fromOffset(Runner.X, Runner.Y)
			Runner.Trail.Size = UDim2.fromOffset(1, Runner.Tail)
		end

		for _, Bead in ipairs(Beads) do
			Bead.Age += Delta
			if Bead.Age >= Bead.Life then
				Bead.Age, Bead.Life = 0, 3 + Random() * 7
				Bead.X, Bead.Y = Random() * Width, Random() * Height
				Bead.Object.Position = UDim2.fromOffset(Bead.X, Bead.Y)
			end
			for _, Runner in ipairs(Runners) do
				if Runner.Speed > 10 and math.abs(Runner.X - Bead.X) < 5 and math.abs(Runner.Y - Bead.Y) < 6 then
					Bead.Age = Bead.Life
					break
				end
			end
			local Left = Bead.Life - Bead.Age
			Bead.Object.BackgroundTransparency = 1 - 0.4 * math.clamp(math.min(Bead.Age, Left) * 2, 0, 1)
		end
	end
end

-- the accent line grows bars that follow whatever music is playing
local MusicBar, MusicGap, MusicHeight = 4, 3, 22
local MusicPlaces = { "SoundService", "ReplicatedStorage", "Lighting", "Workspace" }

function Library:_BuildMusicLine()
	self.Music = { Bars = {}, Heights = {}, Level = 0, Peak = 200 }
	self.Music.Holder = Create("Frame", {
		Name = "Music",
		Parent = self.Body,
		AnchorPoint = Vector2.new(0, 1),
		Size = UDim2.new(1, 0, 0, MusicHeight),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 2,
	})
	self:_Painter(function()
		for _, Bar in ipairs(self.Music.Bars) do
			Bar.BackgroundColor3 = self.Theme.Accent
		end
	end)
end

-- a script with its own player passes the Sound here, nil goes back to the game's music
function Library:SetMusic(Sound)
	self.Music.Custom = typeof(Sound) == "Instance" and Sound:IsA("Sound") and Sound or nil
	self.Music.Source = nil
	self.Music.ScanAt = nil
end

-- the longest sound that is playing, short ones are effects
function Library:_FindMusic()
	local Music = self.Music
	Music.Scanning = true
	task.spawn(function()
		local Best, Length = nil, 25
		local Places = { LocalPlayer:FindFirstChildOfClass("PlayerGui") }
		for _, Name in ipairs(MusicPlaces) do
			Places[#Places + 1] = game:GetService(Name)
		end
		for _, Place in ipairs(Places) do
			for Index, Object in ipairs(Place:GetDescendants()) do
				if Index % 4000 == 0 then
					task.wait()
				end
				if Object:IsA("Sound") and Object.IsPlaying and Object.Volume > 0 and Object.TimeLength > Length then
					Best, Length = Object, Object.TimeLength
				end
			end
			if Best then
				break
			end
		end
		Music.Source = Best
		Music.ScanAt = os.clock() + 10
		Music.Scanning = false
	end)
end

function Library:_StepMusic(Delta)
	local Music = self.Music
	local Wanted = self.Settings.MusicLine and self.Visible
	local Sound = Music.Custom or Music.Source
	local Loud = 0
	if Wanted then
		if Sound and Sound.Parent and Sound.IsPlaying then
			Loud = Sound.PlaybackLoudness
		elseif not Music.Custom and not Music.Scanning and os.clock() >= (Music.ScanAt or 0) then
			self:_FindMusic()
		end
	end
	if Loud < 1 and Music.Level < 0.01 then
		if Music.Holder.Visible then
			Music.Holder.Visible = false
		end
		return
	end

	-- quiet songs move as much as loud ones
	Music.Peak = math.max(Music.Peak * math.exp(-0.15 * Delta), Loud, 60)
	local Target = math.min(Loud / Music.Peak, 1) ^ 1.6
	Music.Level += (Target - Music.Level) * (1 - math.exp(-(Target > Music.Level and 30 or 9) * Delta))
	Music.Holder.Visible = true

	local Width = self.Window.Size.X.Offset
	local Count = math.floor((Width + MusicGap) / (MusicBar + MusicGap))
	local Bars, Heights = Music.Bars, Music.Heights
	if Width ~= Music.Width then
		Music.Width = Width
		local Start = math.floor((Width - Count * (MusicBar + MusicGap) + MusicGap) / 2)
		for Index = 1, math.max(Count, #Bars) do
			if not Bars[Index] then
				Bars[Index] = Line({ Name = "Bar", Parent = Music.Holder, AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = self.Theme.Accent })
				Create("UIGradient", { Parent = Bars[Index], Rotation = 90, Transparency = NumberSequence.new(0.65, 0) })
				Heights[Index] = 0
			end
			Bars[Index].Visible = Index <= Count
			Bars[Index].Position = UDim2.new(0, Start + (Index - 1) * (MusicBar + MusicGap), 1, 0)
		end
	end
	local Clock = os.clock()
	for Index = 1, Count do
		local Side = math.abs(Index / Count - 0.5) * 2
		local Wave = math.abs(math.noise(Index * 0.43, Clock * 2.6)) * 1.5 + math.abs(math.noise(Index * 0.11, Clock * 1.3, 7)) * 0.9
		local Goal = Music.Level * math.min(0.18 + Wave, 1) * (1 - Side * 0.45) * MusicHeight
		local Height = Heights[Index]
		Height += (Goal - Height) * (1 - math.exp(-(Goal > Height and 28 or 11) * Delta))
		Heights[Index] = Height
		Bars[Index].Size = UDim2.fromOffset(MusicBar, math.floor(Height + 0.5))
	end
end

function Library:_PlayIntro()
	local Theme, Screen = self.Theme, Viewport()
	local Pace = math.max(tonumber(self.Config.IntroDuration) or Defaults.IntroDuration, 0.6) / 2.4
	local Centre = Vector2.new(math.floor(Screen.X / 2), math.floor(Screen.Y / 2) - 30)
	local Skipped = false
	self.InIntro = true

	local TopLeft, BottomRight = GuiService:GetGuiInset()
	local Backdrop = Button({
		Name = "Intro",
		Parent = self.Gui,
		Position = UDim2.fromOffset(-TopLeft.X, -TopLeft.Y),
		Size = UDim2.new(1, TopLeft.X + BottomRight.X, 1, TopLeft.Y + BottomRight.Y),
		BackgroundColor3 = Grey(6),
		BorderSizePixel = 0,
		ZIndex = 25,
	})
	Backdrop.Activated:Connect(function()
		Skipped = true
	end)
	local Layer = Create("Frame", { Name = "IntroLogo", Parent = self.Gui, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 27 })

	local function Rest(Seconds)
		local Finish = os.clock() + Seconds * Pace
		while os.clock() < Finish and not Skipped and not self.Destroyed do
			task.wait()
		end
	end
	local function Play(Object, Seconds, Goals, Style, Direction, Delay)
		if not Skipped then
			Tween(Object, TweenInfo.new(Seconds * Pace, Style or Enum.EasingStyle.Quad, Direction or Enum.EasingDirection.Out, 0, false, (Delay or 0) * Pace), Goals)
		end
	end

	self.WeatherLayer.ZIndex = 26
	self:_FillWeather("Shooting stars")
	Play(Backdrop, 0.3, { BackgroundTransparency = 0.08 })

	local Box = Create("Frame", {
		Name = "Box",
		Parent = Layer,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(Screen.X / 2, Screen.Y / 2),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	local Edge = Stroke(Theme.Outline)
	Edge.Transparency = 1
	Edge.Parent = Box
	local Marks = {}
	for X = 0, 1 do
		for Y = 0, 1 do
			for _, Size in ipairs({ UDim2.fromOffset(18, 2), UDim2.fromOffset(2, 18) }) do
				Marks[#Marks + 1] = Line({
					Name = "Corner",
					Parent = Box,
					AnchorPoint = Vector2.new(X, Y),
					Position = UDim2.fromScale(X, Y),
					Size = Size,
					BackgroundColor3 = Theme.Accent,
					BackgroundTransparency = 1,
				})
			end
		end
	end

	-- squeezed flat it looks like a closed umbrella
	local Logo = Image({
		Name = "Logo",
		Parent = Layer,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(Centre.X, Centre.Y - 150),
		Size = UDim2.fromOffset(11, 96),
		Image = Assets.Logo,
		ImageColor3 = Theme.Accent,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 4,
	})
	Gradient(Logo)

	local Title = Create("Frame", {
		Name = "Title",
		Parent = Layer,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(Centre.X, Centre.Y + 62),
		Size = UDim2.fromOffset(0, 34),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, { List(Enum.FillDirection.Horizontal, 0) })
	local TitleScale = Create("UIScale", { Parent = Title })
	local Name = self.Config.Title:gsub("<[^>]+>", "")
	local Letters = {}
	for First, Last in utf8.graphemes(Name) do
		local Slot = Create("Frame", {
			Name = "Slot",
			Parent = Title,
			LayoutOrder = First,
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		})
		Letters[#Letters + 1] = Text({
			Name = "Letter",
			Parent = Slot,
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = Name:sub(First, Last),
			TextColor3 = Grey(255),
			TextSize = 26,
			FontFace = Fonts.Bold,
		})
	end

	local Note = Text({
		Name = "Note",
		Parent = Layer,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(Centre.X, Centre.Y + 89),
		Size = UDim2.fromOffset(300, 16),
		Text = self.Config.IntroText or self.Config.FooterLeft,
		TextColor3 = Grey(140),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
		RichText = true,
		ZIndex = 4,
	})

	Rest(0.25)
	Play(Logo, 0.35, { Position = UDim2.fromOffset(Centre.X, Centre.Y), ImageTransparency = 0 }, nil, Enum.EasingDirection.In)
	Rest(0.4)
	Play(Logo, 0.4, { Size = UDim2.fromOffset(96, 96) }, Enum.EasingStyle.Back)
	Play(Box, 0.5, { Size = UDim2.fromOffset(240, 200) }, Enum.EasingStyle.Quint)
	for _, Mark in ipairs(Marks) do
		Play(Mark, 0.3, { BackgroundTransparency = 0 })
	end
	if not Skipped then
		self:_Sparks(Layer, Centre, Pace)
	end
	Rest(0.2)
	for Index, Letter in ipairs(Letters) do
		Play(Letter, 0.4, { Position = UDim2.new() }, Enum.EasingStyle.Quint, nil, Index * 0.03)
	end
	Rest(0.4)
	Play(Note, 0.3, { TextTransparency = 0 })
	Rest(0.75)
	if self.Destroyed then
		return
	end

	-- grow into the window. the logo and name land exactly where the top bar has them
	local Scale, Window = self.WindowScale.Scale, self.Window
	local Size = Vector2.new(Window.Size.X.Offset, Window.Size.Y.Offset) * Scale
	local Place = Window.Position
	Screen = self.Gui.AbsoluteSize
	local Middle = Vector2.new(Screen.X * Place.X.Scale + Place.X.Offset, Screen.Y * Place.Y.Scale + Place.Y.Offset)
	local Corner = Middle - Size / 2
	local Width = Title.AbsoluteSize.X / TitleScale.Scale
	local Grow = TweenInfo.new(0.4 * (Skipped and math.min(Pace, 0.6) or Pace), Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
	local Short = TweenInfo.new(0.1)

	for _, Letter in ipairs(Letters) do
		Tween(Letter, Short, { Position = UDim2.new(), TextColor3 = Emphasis(Theme) })
	end
	for _, Mark in ipairs(Marks) do
		Tween(Mark, Short, { BackgroundTransparency = 0 })
	end
	Tween(Note, Short, { TextTransparency = 1 })
	Tween(Edge, Grow, { Transparency = 0 })
	Tween(Box, Grow, {
		Position = UDim2.fromOffset(Middle.X, Middle.Y),
		Size = UDim2.fromOffset(Size.X, Size.Y),
		BackgroundTransparency = 0,
	})
	Tween(Logo, Grow, {
		Position = UDim2.fromOffset(Corner.X + 21 * Scale, Corner.Y + 20 * Scale),
		Size = UDim2.fromOffset(18 * Scale, 18 * Scale),
		ImageTransparency = 0,
	})
	Tween(TitleScale, Grow, { Scale = Scale / 2 })
	Tween(Title, Grow, { Position = UDim2.fromOffset(Corner.X + (38 + Width / 4) * Scale, Corner.Y + 20 * Scale) })
	task.wait(Grow.Time + 0.03)
	if self.Destroyed then
		return
	end

	-- the real window is underneath now, fade the copy away
	self.InIntro = false
	self:Show(true)
	self.WeatherLayer.ZIndex = 0
	if self.Settings.Weather ~= "Shooting stars" then
		self:SetWeather(self.Settings.Weather)
	end
	Logo.Visible, Title.Visible = false, false
	Backdrop.Active, Backdrop.Interactable = false, false
	local Fade = TweenInfo.new(0.25)
	Tween(Backdrop, Fade, { BackgroundTransparency = 1 })
	Tween(Box, Fade, { BackgroundTransparency = 1 })
	Tween(Edge, Fade, { Transparency = 1 })
	for _, Mark in ipairs(Marks) do
		Tween(Mark, Fade, { BackgroundTransparency = 1 })
	end
	task.delay(0.3, function()
		Backdrop:Destroy()
		Layer:Destroy()
	end)
end

function Library:_RunPainters()
	for _, Paint in ipairs(self.Painters) do
		Paint(true)
	end
end

function Library:SetTheme(Slot, Color)
	if type(Slot) == "string" and Presets[Slot] and Color == nil then
		self.Preset = Slot == "Default" and "Umbrella" or Slot
		for Key, Value in next, Presets[Slot] do
			self.Theme[Key] = Value
		end
	elseif type(Slot) == "table" then
		for Key, Value in next, Slot do
			if typeof(Value) == "Color3" and self.Theme[Key] then
				self.Theme[Key] = Value
			end
		end
	elseif type(Slot) == "string" and typeof(Color) == "Color3" and self.Theme[Slot] then
		self.Theme[Slot] = Color
		self.Preset = nil
	else
		return
	end
	if self.List and self.List.Popup.IsOpen() then
		self:ClosePopups()
	end
	self:_RunPainters()
	if self.OnThemeChanged then
		self.OnThemeChanged()
	end
end

-- keeps the settings page right when a script changes something itself
function Library:_Sync()
	if self.SyncSettings then
		self.SyncSettings()
	end
end

function Library:GetTheme()
	return table.clone(self.Theme)
end

-- The menu is square now. This stays so older scripts that call it don't error.
function Library:SetRounding(Radius)
	self.Rounding = math.clamp(tonumber(Radius) or 0, 0, 12)
end

function Library:SetFont(Name)
	local Family = FontFamilies[Name]
	if not Family then
		return
	end
	self.FontName = Name
	SetFontFamily(Family)
	if not self.Gui then
		return
	end
	for _, Object in ipairs(self.Gui:GetDescendants()) do
		if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
			local Current = Object.FontFace
			Object.FontFace = Font.new(Family, Current.Weight, Current.Style)
		end
	end
end

function Library:_ThemeData()
	return {
		Version = SaveVersion,
		Theme = Encode(self.Theme),
		Style = self.Style,
		Font = self.FontName,
		Preset = self.Preset,
	}
end

function Library:_ApplyThemeData(Data, Initial)
	if type(Data) ~= "table" then
		return false
	end
	local Colors = type(Data.Theme) == "table" and Data.Theme or Data
	local Found = false
	for _, Slot in ipairs(Slots) do
		if typeof(Colors[Slot]) == "Color3" then
			self.Theme[Slot] = Colors[Slot]
			Found = true
		end
	end
	if not Found then
		return false
	end
	self.Preset = type(Data.Preset) == "string" and Presets[Data.Preset] and Data.Preset or nil
	if type(Data.Style) == "table" then
		for Key, Value in next, self.Style do
			if type(Data.Style[Key]) == type(Value) then
				self.Style[Key] = Data.Style[Key]
			end
		end
	end
	if Initial then
		if FontFamilies[Data.Font] then
			self.FontName = Data.Font
			SetFontFamily(FontFamilies[Data.Font])
		end
		return true
	end
	self:SetFont(Data.Font)
	self:SetTheme(self.Theme)
	return true
end

function Library:SaveTheme()
	return WriteJson(self:_Path("theme.json"), self:_ThemeData())
end

function Library:_QueueThemeSave()
	local Token = {}
	self.ThemeToken = Token
	task.delay(0.6, function()
		if self.ThemeToken == Token and not self.Destroyed then
			self:SaveTheme()
		end
	end)
end

function Library:ExportTheme()
	local Ok, Source = pcall(HttpService.JSONEncode, HttpService, self:_ThemeData())
	return Ok and Source or nil
end

function Library:ImportTheme(Source)
	local Ok, Data = pcall(HttpService.JSONDecode, HttpService, Source)
	if not Ok or type(Data) ~= "table" then
		return false
	end
	return self:_ApplyThemeData(Decode(Data), false)
end

function Library:_ConfigFolder()
	return self:_Path("configs")
end

function Library:_ConfigPath(Name)
	return self:_ConfigFolder() .. "/" .. Name .. ".json"
end

local function CleanName(Name)
	Name = tostring(Name or ""):gsub("[^%w%s%-_%.]", ""):gsub("^%s+", ""):gsub("%s+$", "")
	return Name
end

function Library:SaveConfig(Name)
	Name = CleanName(Name)
	if Name == "" then
		return false, "Enter a config name"
	end
	local Values = {}
	for Flag, Element in next, self.Flags do
		if Element.Get then
			Values[Flag] = Encode(Element:Get())
		end
	end
	local Ok = WriteJson(self:_ConfigPath(Name), { Saved = os.time(), Flags = Values })
	return Ok, Ok and nil or "Your executor can't write files"
end

function Library:LoadConfig(Name)
	Name = CleanName(Name)
	local Data = ReadJson(self:_ConfigPath(Name))
	if type(Data) ~= "table" or type(Data.Flags) ~= "table" then
		return false, "Config not found"
	end
	for Flag, Value in next, Data.Flags do
		local Element = self.Flags[Flag]
		if Element and Element.Set then
			pcall(Element.Set, Element, Decode(Value))
		end
	end
	return true
end

function Library:DeleteConfig(Name)
	Name = CleanName(Name)
	if not Files.Delete then
		return false
	end
	local Ok = pcall(Files.Delete, self:_ConfigPath(Name))
	if Ok and self:GetAutoload() == Name then
		self:SetAutoload(nil)
	end
	return Ok
end

function Library:ListConfigs()
	local Result = {}
	if not (Files.List and Files.IsFolder) then
		return Result
	end
	local Folder = self:_ConfigFolder()
	local Ok, Exists = pcall(Files.IsFolder, Folder)
	if not Ok or not Exists then
		return Result
	end
	local ListOk, Paths = pcall(Files.List, Folder)
	if not ListOk then
		return Result
	end
	for _, Path in ipairs(Paths) do
		local Name = tostring(Path):match("([^/\\]+)%.json$")
		if Name then
			local Data = ReadJson(self:_ConfigPath(Name))
			Result[#Result + 1] = { Name = Name, Saved = type(Data) == "table" and tonumber(Data.Saved) or 0 }
		end
	end
	table.sort(Result, function(A, B)
		return A.Saved > B.Saved
	end)
	return Result
end

function Library:GetAutoload()
	if not (Files.Read and Files.Exists) then
		return nil
	end
	local Path = self:_Path("autoload.txt")
	local Ok, Exists = pcall(Files.Exists, Path)
	if not Ok or not Exists then
		return nil
	end
	local ReadOk, Name = pcall(Files.Read, Path)
	Name = ReadOk and CleanName(Name) or ""
	return Name ~= "" and Name or nil
end

function Library:SetAutoload(Name)
	local Path = self:_Path("autoload.txt")
	if Name then
		if Files.Write then
			EnsureFolder(self.Config.Folder)
			pcall(Files.Write, Path, CleanName(Name))
		end
	elseif Files.Delete and Files.Exists then
		local Ok, Exists = pcall(Files.Exists, Path)
		if Ok and Exists then
			pcall(Files.Delete, Path)
		end
	end
end

function Library:_SaveSettings()
	local Token = {}
	self.SaveToken = Token
	task.delay(0.4, function()
		if self.SaveToken ~= Token or self.Destroyed then
			return
		end
		WriteJson(self:_Path("settings.json"), Encode({
			Version = SaveVersion,
			Settings = self.Settings,
			Anim = self.Anim,
			ToggleKey = self.Config.ToggleKey,
			Watermark = self.WatermarkShown,
			KeybindList = self.KeybindListEnabled,
			Notifications = self.NotificationsEnabled ~= false,
		}))
	end)
end

function Library:SetNotifySide(Side)
	self.Settings.NotifySide = Side == "Left" and "Left" or "Right"
	self:_LayoutToasts()
end

local OldOnly = { Width = true, Height = true, Scale = true, Sounds = true }

function Library:_LoadSettings()
	local Data = ReadJson(self:_Path("settings.json"))
	Data = type(Data) == "table" and Decode(Data) or {}
	local Current = Data.Version == SaveVersion
	if type(Data.Settings) == "table" then
		for Key, Value in next, Data.Settings do
			if type(Value) == type(self.Settings[Key]) and (Current or not OldOnly[Key]) then
				self.Settings[Key] = Value
			end
		end
		if typeof(Data.Settings.WeatherColor) == "Color3" then
			self.Settings.WeatherColor = Data.Settings.WeatherColor
		end
	end
	if type(Data.Anim) == "table" then
		for Key, Value in next, Data.Anim do
			if type(Value) == type(self.Anim[Key]) then
				self.Anim[Key] = Value
			end
		end
	end
	if typeof(Data.ToggleKey) == "EnumItem" then
		self.Config.ToggleKey = Data.ToggleKey
	end
	if type(Data.Watermark) == "boolean" then
		self:SetWatermark(Data.Watermark)
	end
	if type(Data.KeybindList) == "boolean" then
		self.KeybindListEnabled = Data.KeybindList
	end
	if type(Data.Notifications) == "boolean" then
		self.NotificationsEnabled = Data.Notifications
	end

	self:SetScale(self.Settings.Scale)
	self.Settings.Width = math.max(self.Settings.Width, Layout.MinWidth)
	self.Settings.Height = math.max(self.Settings.Height, Layout.MinHeight)
	self.Window.Size = UDim2.fromOffset(self.Settings.Width, self.Settings.Height)
	self:SetWeather(self.Settings.Weather)
	self:SetBackdrop(self.Settings.Backdrop)
	self:_UpdateWatermark()
	self:_RefreshKeybinds()
	self:SetServerList(self.Settings.ServerList)

	local Autoload = self:GetAutoload()
	if Autoload then
		task.delay(1, function()
			if not self.Destroyed and self:LoadConfig(Autoload) then
				self:Notify({ Title = "Config loaded", Text = Autoload .. " was loaded.", Icon = "Config" })
			end
		end)
	end
end

-- boxed list where one row can be picked, used for configs and theme presets
function Library:_PickList(SectionObject, Height, EmptyText, OnPick)
	local Frame = SectionObject:_Row("List", Height)
	Frame.LayoutOrder = SectionObject:_Next()
	local Box = self:_Box(Frame, { Name = "Box", Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2) })
	local Holder = Create("ScrollingFrame", {
		Name = "Rows",
		Parent = Box,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, { List() })
	local Empty = Text({ Name = "Empty", Parent = Box, Size = UDim2.fromScale(1, 1), Text = EmptyText, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Center })

	local Owner = self
	local Picks = { Rows = {}, Selected = nil }
	local function Paint()
		local Theme = self.Theme
		Holder.ScrollBarImageColor3 = Lift(Theme.Outline, 36)
		Empty.TextColor3 = Muted(Theme)
		for _, Row in ipairs(Picks.Rows) do
			local Active = Row.Key == Picks.Selected
			Row.Button.BackgroundColor3 = Theme.Hover
			Row.Button.BackgroundTransparency = Active and 0 or (Row.Over and 0.5 or 1)
			Row.Edge.Visible = Active
			Row.Edge.BackgroundColor3 = Theme.Accent
			Row.Label.FontFace = Active and Fonts.Bold or Fonts.Medium
			Row.Label.TextColor3 = Active and Emphasis(Theme) or (Row.Over and Theme.Font or Theme.Subtext)
			if Row.Icon then
				Row.Icon.ImageColor3 = Active and Theme.Accent or Muted(Theme)
			end
			if Row.Detail then
				Row.Detail.TextColor3 = Muted(Theme)
			end
		end
	end
	self:_Painter(Paint)

	function Picks:Select(Key)
		self.Selected = Key
		Paint()
	end

	-- Entries: { Key, Icon, Detail, Chips }
	function Picks:Fill(Entries)
		for _, Row in ipairs(self.Rows) do
			Row.Button:Destroy()
		end
		table.clear(self.Rows)
		for Index, Entry in ipairs(Entries) do
			local Item = Button({ Name = Entry.Key, Parent = Holder, LayoutOrder = Index, Size = UDim2.new(1, 0, 0, 22) })
			local Left = Entry.Icon and 30 or 10
			local Row = {
				Key = Entry.Key,
				Button = Item,
				Edge = Line({ Name = "Edge", Parent = Item, Size = UDim2.new(0, 2, 1, 0) }),
				Label = Text({ Name = "Label", Parent = Item, Position = UDim2.fromOffset(Left, 0), Size = UDim2.new(1, -(Left + 90), 1, 0), Text = Entry.Key, TextTruncate = Enum.TextTruncate.AtEnd }),
			}
			if Entry.Icon then
				Row.Icon = Image({ Name = "Icon", Parent = Item, Position = UDim2.fromOffset(9, 4), Size = UDim2.fromOffset(14, 14), Image = Owner:_Icon(Entry.Icon) })
			end
			if Entry.Detail then
				Row.Detail = Text({ Name = "Detail", Parent = Item, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0, 80, 1, 0), Text = Entry.Detail, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right })
			end
			for Spot, Color in ipairs(Entry.Chips or {}) do
				Create("Frame", {
					Name = "Chip",
					Parent = Item,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10 - (#Entry.Chips - Spot) * 16, 0.5, 0),
					Size = UDim2.fromOffset(11, 11),
					BackgroundColor3 = Color,
					BorderSizePixel = 0,
				}, { Stroke(Grey(70)) })
			end
			Item.MouseEnter:Connect(function()
				Row.Over = true
				Paint()
			end)
			Item.MouseLeave:Connect(function()
				Row.Over = false
				Paint()
			end)
			Item.Activated:Connect(function()
				Owner:_Click()
				Picks:Select(Entry.Key)
				OnPick(Entry.Key)
			end)
			self.Rows[Index] = Row
		end
		Empty.Visible = #Entries == 0
		Paint()
	end
	return Picks
end

function Library:_BuildSettings()
	local SettingsTab = self:_CreateTab("__Settings", "Settings", self:_Icon("Settings"), 1000)
	self.SettingsTab = SettingsTab
	self:_LayoutTabs()

	-- every control writes one value, saves, and reads it back when settings load
	local Syncs = {}
	function self.SyncSettings()
		for _, Sync in ipairs(Syncs) do
			Sync()
		end
	end
	local function Bind(Into, Method, Options, Store, Key, OnChange)
		Options.Flag = false
		Options.Default = Store[Key]
		Options.Callback = function(Value)
			Store[Key] = Value
			if OnChange then
				OnChange(Value)
			end
			self:_SaveSettings()
		end
		local Element = Into[Method](Into, Options)
		Syncs[#Syncs + 1] = function()
			Element:Set(Store[Key], true)
		end
		return Element
	end

	self:_BuildConfigPage(SettingsTab:AddSubTab("Configs"), Bind, Syncs)
	self:_BuildInterfacePage(SettingsTab:AddSubTab("Interface"), Bind, Syncs)
	self:_BuildThemePage(SettingsTab:AddSubTab("Theme"))
end

function Library:_BuildConfigPage(Page, Bind, Syncs)
	local Configs = Page:AddSection({ Title = "Configs", Side = "Left" })
	local Picks, Startup

	local function Feedback(Ok, Title, Success, Failure)
		self:Notify({
			Title = Ok and Title or "Config",
			Text = Ok and Success or (Failure or "Something went wrong."),
			Icon = Ok and "Config" or "Warning",
		})
	end
	local function ShowStartup()
		Startup:Set(Picks.Selected ~= nil and self:GetAutoload() == Picks.Selected, true)
	end
	local function Refresh()
		local Entries, Found = {}, false
		for Index, Config in ipairs(self:ListConfigs()) do
			Entries[Index] = {
				Key = Config.Name,
				Icon = "Config",
				Detail = Config.Saved > 0 and os.date("%d %b %H:%M", Config.Saved) or "",
			}
			Found = Found or Config.Name == Picks.Selected
		end
		if not Found then
			Picks.Selected = nil
		end
		Picks:Fill(Entries)
		ShowStartup()
	end
	self.RefreshConfigs = Refresh
	Page.OnSelect = Refresh
	self.SettingsTab.OnSelect = function()
		if self.SettingsTab.ActiveSub == Page then
			Refresh()
		end
	end

	local function Picked()
		if not Picks.Selected then
			self:Notify({ Title = "Config", Text = "Pick a config from the list first.", Icon = "Config" })
		end
		return Picks.Selected
	end

	Picks = self:_PickList(Configs, 222, "No configs yet", ShowStartup)
	Configs:AddButtonRow({
		{ Name = "Load", Callback = function()
			local Name = Picked()
			if Name then
				Feedback(self:LoadConfig(Name), "Config loaded", Name .. " was loaded.", "Couldn't load " .. Name .. ".")
			end
		end },
		{ Name = "Save", Callback = function()
			local Name = Picked()
			if Name then
				local Ok, Reason = self:SaveConfig(Name)
				Feedback(Ok, "Config saved", Name .. " was saved.", Reason)
				Refresh()
			end
		end },
		{ Name = "Delete", Style = "Quiet", Callback = function()
			local Name = Picked()
			if not Name then
				return
			end
			self:Confirm({
				Title = "Delete config?",
				Text = "Are you sure you want to delete <font color=\"#FFFFFF\">" .. Name .. "</font>? You can't undo this.",
				Icon = "Trash",
				Danger = true,
				Callback = function()
					Feedback(self:DeleteConfig(Name), "Config deleted", Name .. " was deleted.", "Couldn't delete " .. Name .. ".")
					Refresh()
				end,
			})
		end },
	})
	Startup = Configs:AddToggle({ Name = "Load on startup", Flag = false, Callback = function(Value)
		local Name = Picked()
		if not Name then
			Startup:Set(false, true)
			return
		end
		self:SetAutoload(Value and Name or nil)
	end })
	Configs:AddDivider()

	local NewRow = Configs:_Row("NewConfig", 22)
	NewRow.LayoutOrder = Configs:_Next()
	local NameBox, NameStroke = self:_Box(NewRow, { Name = "Box", Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -72, 0, 20) })
	local NameInput = Text({
		Class = "TextBox",
		Name = "Input",
		Parent = NameBox,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 1, 0),
		PlaceholderText = "New config",
		ClearTextOnFocus = false,
		ClipsDescendants = true,
	})
	self:_Skin(NameInput, { TextColor3 = Soft, PlaceholderColor3 = function(Theme)
		return Faint(Theme, 0.45)
	end })
	self:_Connect(NameInput.Focused, function()
		Tween(NameStroke, Fast, { Color = self.Theme.Accent })
	end)
	self:_Connect(NameInput.FocusLost, function()
		Tween(NameStroke, Fast, { Color = self.Theme.Outline })
	end)
	local CreateButton = self:_Button(NewRow, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 64, 1, 0) }, "Create")
	self:_Connect(CreateButton.Frame.Activated, function()
		self:_Click()
		local Name = CleanName(NameInput.Text)
		local Ok, Reason = self:SaveConfig(Name)
		Feedback(Ok, "Config created", Name .. " was created.", Reason)
		if Ok then
			NameInput.Text = ""
			Picks.Selected = Name
			Refresh()
		end
	end)

	local Menu = Page:AddSection({ Title = "Menu", Side = "Right" })
	local MenuKey
	MenuKey = Menu:AddKeybind({
		Name = "Menu key",
		Default = self.Config.ToggleKey,
		NoList = true,
		Modes = false,
		Flag = false,
		Changed = function(Key)
			if typeof(Key) == "EnumItem" and Key.EnumType == Enum.KeyCode then
				self.Config.ToggleKey = Key
				self:_SaveSettings()
			else
				MenuKey:Set({ Key = self.Config.ToggleKey }, true)
			end
		end,
	})
	Syncs[#Syncs + 1] = function()
		MenuKey:Set({ Key = self.Config.ToggleKey }, true)
	end
	Bind(Menu, "AddToggle", { Name = "Draggable" }, self.Settings, "Draggable")
	Bind(Menu, "AddToggle", { Name = "Blur background" }, self.Settings, "Blur", function()
		self:_UpdateBlur()
	end)
	local ScaleSlider = Menu:AddSlider({ Name = "UI scale", Min = 50, Max = 150, Default = self.Settings.Scale * 100, Increment = 5, Suffix = "%", Flag = false, Callback = function(Value)
		local function Apply()
			self:SetScale(Value / 100)
			self:_SaveSettings()
		end
		-- scaling while dragging would move the slider away from the mouse
		if self.Dragging then
			self.DragEnd = Apply
		else
			Apply()
		end
	end })
	Syncs[#Syncs + 1] = function()
		ScaleSlider:Set(self.Settings.Scale * 100, true)
	end

	local Overlays = Page:AddSection({ Title = "Overlays", Side = "Right" })
	Bind(Overlays, "AddToggle", { Name = "Watermark" }, self, "WatermarkShown", function(Value)
		self:SetWatermark(Value)
	end)
	Bind(Overlays, "AddToggle", { Name = "Keybind list" }, self, "KeybindListEnabled", function()
		self:_RefreshKeybinds()
	end)
	Bind(Overlays, "AddToggle", { Name = "Notifications" }, self, "NotificationsEnabled")
	Overlays:AddButton({ Name = "Unload", Style = "Quiet", Callback = function()
		self:Destroy()
	end })
	Refresh()
end

function Library:_BuildInterfacePage(Page, Bind, Syncs)
	local Settings, Anim = self.Settings, self.Anim

	local Animation = Page:AddSection({ Title = "Animation", Side = "Left" })
	Bind(Animation, "AddToggle", { Name = "Animations" }, Anim, "Enabled")
	Bind(Animation, "AddSlider", { Name = "Speed", Min = 0.05, Max = 1, Increment = 0.05, Suffix = " s" }, Anim, "Speed")
	Bind(Animation, "AddDropdown", { Name = "Easing", Options = { "Quad", "Sine", "Back", "Expo", "Quint" } }, Anim, "Easing")
	Bind(Animation, "AddChoice", { Name = "Direction", Options = { "In", "Out", "InOut" } }, Anim, "Direction")
	Bind(Animation, "AddChoice", { Name = "Open style", Options = { "Fade", "Slide", "Scale" } }, Anim, "Style")

	local Sounds = Page:AddSection({ Title = "Sounds", Side = "Left" })
	Bind(Sounds, "AddToggle", { Name = "Click sounds" }, Settings, "Sounds")
	Bind(Sounds, "AddToggle", { Name = "Notification sounds" }, Settings, "NotifySounds")
	Bind(Sounds, "AddToggle", { Name = "Top line follows music" }, Settings, "MusicLine")
	Bind(Sounds, "AddSlider", { Name = "Volume", Min = 0, Max = 100, Suffix = "%" }, Settings, "Volume")
	Bind(Sounds, "AddDropdown", { Name = "Click sound", Options = ClickOrder }, Settings, "ClickSound", function()
		self:_Click()
	end)

	local Weather = Page:AddSection({ Title = "Weather", Side = "Left" })
	Bind(Weather, "AddDropdown", { Name = "Inside the menu", Options = BackdropOrder }, Settings, "Backdrop", function(Value)
		self:SetBackdrop(Value)
	end)
	Bind(Weather, "AddDropdown", { Name = "Behind the menu", Options = WeatherOrder }, Settings, "Weather", function(Value)
		self:SetWeather(Value)
	end)
	local WeatherColor = Weather:AddColorPicker({ Name = "Colour", Default = Settings.WeatherColor or self.Theme.Font, Flag = false, Callback = function(Color)
		self:SetWeatherColor(Color)
		self:_SaveSettings()
	end })
	Syncs[#Syncs + 1] = function()
		WeatherColor:Set(Settings.WeatherColor or self.Theme.Font, true)
	end

	local Servers = Page:AddSection({ Title = "Server list", Side = "Right" })
	Bind(Servers, "AddToggle", { Name = "Show server list" }, Settings, "ServerList", function(Value)
		self:SetServerList(Value)
	end)
	Bind(Servers, "AddToggle", { Name = "Hide full servers" }, Settings, "ServerHideFull", function()
		self:_RefreshServers()
	end)

	local Toasts = Page:AddSection({ Title = "Notifications", Side = "Right" })
	Bind(Toasts, "AddChoice", { Name = "Side", Options = { "Left", "Right" } }, Settings, "NotifySide", function()
		self:_LayoutToasts()
	end)
	Bind(Toasts, "AddSlider", { Name = "Duration", Min = 1, Max = 15, Suffix = " s" }, Settings, "NotifyTime")
	Bind(Toasts, "AddToggle", { Name = "Show timer line" }, Settings, "NotifyTimer")

	local function WatermarkChanged()
		self:_UpdateWatermark()
	end
	local Watermark = Page:AddSection({ Title = "Watermark", Side = "Right" })
	Bind(Watermark, "AddToggle", { Name = "Show username" }, Settings, "ShowUser", WatermarkChanged)
	Bind(Watermark, "AddToggle", { Name = "Show fps" }, Settings, "ShowFps", WatermarkChanged)
	Bind(Watermark, "AddToggle", { Name = "Show ping" }, Settings, "ShowPing", WatermarkChanged)
	Bind(Watermark, "AddToggle", { Name = "Show time" }, Settings, "ShowTime", WatermarkChanged)

	local function ListChanged()
		self:_RefreshKeybinds()
	end
	local KeybindList = Page:AddSection({ Title = "Keybind list", Side = "Right" })
	Bind(KeybindList, "AddToggle", { Name = "Show mode" }, Settings, "ListModes", ListChanged)
	Bind(KeybindList, "AddToggle", { Name = "Show key" }, Settings, "ListKeys", ListChanged)
	Bind(KeybindList, "AddToggle", { Name = "Only show active" }, Settings, "ListActiveOnly", ListChanged)
	Bind(KeybindList, "AddToggle", { Name = "Hide when empty" }, Settings, "ListHideEmpty", ListChanged)
end

function Library:_BuildThemePage(Page)
	local Colours = Page:AddSection({ Title = "Colours", Side = "Left" })
	local Pickers = {}
	local Waiting = {}
	for _, Row in ipairs({
		{ "Accent", "Accent colour" },
		{ "Background", "Background" },
		{ "Main", "Section" },
		{ "Outline", "Outline" },
		{ "Font", "Text" },
		{ "Subtext", "Dim text" },
		{ "Inline", "Input" },
		{ "Hover", "Button" },
	}) do
		local Slot = Row[1]
		Pickers[Slot] = Colours:AddColorPicker({ Name = Row[2], Default = self.Theme[Slot], Flag = false, Callback = function(Color)
			-- dragging fires a lot, repaint the menu once per frame at most
			local Queued = Waiting[Slot] ~= nil
			Waiting[Slot] = Color
			if Queued then
				return
			end
			task.defer(function()
				local Latest = Waiting[Slot]
				Waiting[Slot] = nil
				if not self.Destroyed then
					self:SetTheme(Slot, Latest)
					self:_QueueThemeSave()
				end
			end)
		end })
	end

	local Style = Page:AddSection({ Title = "Style", Side = "Left" })
	local function StyleControl(Method, Options, Key, Into, OnChange)
		Options.Flag = false
		Options.Default = self.Style[Key]
		Options.Callback = function(Value)
			self.Style[Key] = Value
			if OnChange then
				OnChange(Value)
			end
			self:_RunPainters()
			self:_QueueThemeSave()
		end
		Into = Into or Style
		return Into[Method](Into, Options)
	end
	local Controls = {
		Lines = StyleControl("AddToggle", { Name = "Background lines" }, "Lines"),
		Strength = StyleControl("AddSlider", { Name = "Line strength", Min = 1, Max = 20, Suffix = "%" }, "Strength"),
		Transparency = StyleControl("AddSlider", { Name = "Window transparency", Min = 0, Max = 80, Suffix = "%" }, "Transparency"),
	}
	local FontList = Style:AddDropdown({ Name = "Font", Options = FontOrder, Default = self.FontName, Flag = false, Callback = function(Value)
		self:SetFont(Value)
		self:_QueueThemeSave()
	end })

	local PresetSection = Page:AddSection({ Title = "Presets", Side = "Right" })
	local Picks = self:_PickList(PresetSection, 178, "", function(Name)
		self:SetTheme(Name)
		self:_QueueThemeSave()
	end)
	local Entries = {}
	for Index, Name in ipairs(PresetOrder) do
		local Preset = Presets[Name]
		Entries[Index] = { Key = Name, Chips = { Preset.Background, Preset.Hover, Preset.Accent } }
	end
	Picks.Selected = self.Preset
	Picks:Fill(Entries)

	local function Say(Message, Icon)
		self:Notify({ Title = "Theme", Text = Message, Icon = Icon or "Copy" })
	end
	PresetSection:AddButtonRow({
		{ Name = "Import", Callback = function()
			if not GetClipboard then
				Say("Your executor can't read the clipboard.", "Warning")
				return
			end
			local Ok, Source = pcall(GetClipboard)
			if Ok and type(Source) == "string" and self:ImportTheme(Source) then
				self:_QueueThemeSave()
				Say("Theme imported from the clipboard.")
			else
				Say("The clipboard has no theme in it.", "Warning")
			end
		end },
		{ Name = "Export", Callback = function()
			local Source = self:ExportTheme()
			if Source and SetClipboard then
				pcall(SetClipboard, Source)
				Say("Theme copied to the clipboard.")
			else
				Say("Your executor can't write to the clipboard.", "Warning")
			end
		end },
		{ Name = "Reset", Style = "Quiet", Callback = function()
			self:Confirm({ Title = "Reset theme?", Text = "Your colours, font and style go back to the Umbrella theme.", Callback = function()
				self.Style.Lines, self.Style.Strength, self.Style.Transparency = true, 5, 0
				self.Style.PictureOn = true
				self.Style.Picture, self.Style.PictureFit, self.Style.PictureStrength = DefaultPicture, "Outside right", 100
				self.Style.PictureSize, self.Style.PictureShift = 100, 0
				self:SetFont("Montserrat")
				self:SetTheme("Umbrella")
				self:_QueueThemeSave()
			end })
		end },
	})

	local Background = Page:AddSection({ Title = "Background image", Side = "Right" })
	Controls.PictureOn = StyleControl("AddToggle", { Name = "Show background image" }, "PictureOn", Background)
	Controls.Picture = Background:AddTextbox({ Name = "Roblox image ID", Placeholder = "Paste an ID or link, empty removes it", Default = self.Style.Picture, Flag = false, Callback = function(Value)
		local Id = Value:match("%d%d%d%d+") or ""
		Controls.Picture:Set(Id, true)
		if Id ~= self.Style.Picture then
			self.Style.Picture = Id
			self:_RunPainters()
			self:_QueueThemeSave()
		end
	end })
	Controls.PictureFit = StyleControl("AddDropdown", { Name = "Place", Options = PicturePlaces }, "PictureFit", Background, function(Value)
		-- a picture behind text has to be dimmer than one next to the window
		self.Style.PictureStrength = PictureSides[Value] and 100 or 45
		Controls.PictureStrength:Set(self.Style.PictureStrength, true)
	end)
	Controls.PictureStrength = StyleControl("AddSlider", { Name = "Visibility", Min = 5, Max = 100, Suffix = "%" }, "PictureStrength", Background)
	Controls.PictureSize = StyleControl("AddSlider", { Name = "Character size", Min = 60, Max = 140, Suffix = "%" }, "PictureSize", Background)
	Controls.PictureShift = StyleControl("AddSlider", { Name = "Distance from the menu", Min = -50, Max = 50 }, "PictureShift", Background)

	if self.Config.ThemePreview ~= false then
		local Preview = Page:AddSection({ Title = "Preview", Side = "Right" })
		Preview:AddToggle({ Name = "This is a toggle", Default = true, Flag = false })
		Preview:AddToggle({ Name = "This toggle is off", Flag = false })
		Preview:AddSlider({ Name = "This is a slider", Default = 60, Suffix = "%", Flag = false })
		Preview:AddButton({ Name = "This is a button" })
	end

	self.OnThemeChanged = function()
		for Slot, Picker in next, Pickers do
			Picker:Set(self.Theme[Slot], true)
		end
		for Key, Control in next, Controls do
			Control:Set(self.Style[Key], true)
		end
		FontList:Set(self.FontName, true)
		Picks:Select(self.Preset)
	end
end

function Library:OnUnload(Callback)
	self.UnloadCallbacks = self.UnloadCallbacks or {}
	table.insert(self.UnloadCallbacks, Callback)
end

function Library:Destroy()
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	self.Visible = false
	self.Popup = nil
	self.Binding = nil
	self.Dragging = nil
	for _, Callback in ipairs(self.UnloadCallbacks or {}) do
		task.spawn(Callback)
	end
	for _, Toast in ipairs(table.clone(self.Toasts)) do
		Toast:Dismiss()
	end
	self.Maid:Clean()
	table.clear(self.Painters)
	table.clear(self.Elements)
	table.clear(self.Flags)
	table.clear(self.Keybinds)
	self.SyncSettings, self.OnThemeChanged, self.RefreshConfigs = nil, nil, nil
	local Env = GlobalEnv()
	if rawget(Env, "UmbrellaLibrary") == self then
		Env.UmbrellaLibrary = nil
	end
end

return Library
