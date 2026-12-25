--[[ NyxUI v2 - glass menu library (single file)
    loadstring(game:HttpGet(".../nyxui.lua"))()
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local Lib = {}
Lib.Themes = {"Nyx", "Midnight", "Sakura", "Blood", "Emerald", "Haruki", "Ocean", "Sunset", "Cyber", "Mono"}

local P = {
    Nyx      = {bg = Color3.fromRGB(9, 6, 16),  panel = Color3.fromRGB(17, 11, 28), card = Color3.fromRGB(30, 19, 48), hover = Color3.fromRGB(45, 28, 70), accent = Color3.fromRGB(168, 85, 247), accent2 = Color3.fromRGB(124, 58, 237), text = Color3.fromRGB(245, 240, 255), sub = Color3.fromRGB(170, 154, 198), stroke = Color3.fromRGB(90, 60, 140)},
    Midnight = {bg = Color3.fromRGB(6, 9, 18),  panel = Color3.fromRGB(11, 17, 32), card = Color3.fromRGB(20, 30, 52), hover = Color3.fromRGB(32, 46, 76), accent = Color3.fromRGB(86, 156, 255), accent2 = Color3.fromRGB(37, 99, 235), text = Color3.fromRGB(238, 245, 255), sub = Color3.fromRGB(150, 168, 200), stroke = Color3.fromRGB(56, 90, 150)},
    Sakura   = {bg = Color3.fromRGB(16, 8, 14),  panel = Color3.fromRGB(28, 14, 24), card = Color3.fromRGB(44, 22, 38), hover = Color3.fromRGB(62, 32, 54), accent = Color3.fromRGB(244, 114, 182), accent2 = Color3.fromRGB(219, 39, 119), text = Color3.fromRGB(255, 241, 249), sub = Color3.fromRGB(208, 160, 186), stroke = Color3.fromRGB(130, 70, 100)},
    Blood    = {bg = Color3.fromRGB(14, 5, 5),   panel = Color3.fromRGB(26, 9, 9),   card = Color3.fromRGB(42, 16, 16), hover = Color3.fromRGB(60, 24, 24), accent = Color3.fromRGB(245, 88, 88), accent2 = Color3.fromRGB(185, 28, 28), text = Color3.fromRGB(255, 240, 240), sub = Color3.fromRGB(208, 152, 152), stroke = Color3.fromRGB(130, 56, 56)},
    Emerald  = {bg = Color3.fromRGB(4, 14, 10),   panel = Color3.fromRGB(8, 26, 19),   card = Color3.fromRGB(14, 42, 31), hover = Color3.fromRGB(22, 62, 46), accent = Color3.fromRGB(34, 210, 145), accent2 = Color3.fromRGB(5, 150, 105), text = Color3.fromRGB(234, 255, 246), sub = Color3.fromRGB(144, 200, 176), stroke = Color3.fromRGB(46, 120, 92)},
    Haruki   = {bg = Color3.fromRGB(12, 7, 20),   panel = Color3.fromRGB(22, 13, 34),  card = Color3.fromRGB(36, 22, 54), hover = Color3.fromRGB(54, 34, 78), accent = Color3.fromRGB(212, 175, 55), accent2 = Color3.fromRGB(139, 92, 246), text = Color3.fromRGB(252, 246, 229), sub = Color3.fromRGB(196, 178, 140), stroke = Color3.fromRGB(120, 90, 40)},
    Ocean    = {bg = Color3.fromRGB(4, 12, 18),   panel = Color3.fromRGB(8, 22, 32),   card = Color3.fromRGB(14, 36, 50), hover = Color3.fromRGB(22, 54, 72), accent = Color3.fromRGB(34, 211, 238), accent2 = Color3.fromRGB(14, 116, 144), text = Color3.fromRGB(232, 250, 255), sub = Color3.fromRGB(140, 178, 196), stroke = Color3.fromRGB(40, 100, 120)},
    Sunset   = {bg = Color3.fromRGB(18, 8, 6),    panel = Color3.fromRGB(32, 14, 10),  card = Color3.fromRGB(50, 22, 16), hover = Color3.fromRGB(70, 32, 22), accent = Color3.fromRGB(251, 146, 60), accent2 = Color3.fromRGB(219, 39, 119), text = Color3.fromRGB(255, 242, 232), sub = Color3.fromRGB(210, 160, 130), stroke = Color3.fromRGB(130, 60, 40)},
    Cyber    = {bg = Color3.fromRGB(3, 10, 14),   panel = Color3.fromRGB(6, 18, 24),   card = Color3.fromRGB(10, 30, 40), hover = Color3.fromRGB(16, 46, 60), accent = Color3.fromRGB(0, 255, 200), accent2 = Color3.fromRGB(0, 128, 255), text = Color3.fromRGB(220, 255, 250), sub = Color3.fromRGB(120, 180, 190), stroke = Color3.fromRGB(0, 110, 100)},
    Mono     = {bg = Color3.fromRGB(10, 10, 12),  panel = Color3.fromRGB(20, 20, 24),  card = Color3.fromRGB(32, 32, 38), hover = Color3.fromRGB(48, 48, 56), accent = Color3.fromRGB(210, 210, 220), accent2 = Color3.fromRGB(120, 120, 130), text = Color3.fromRGB(245, 245, 250), sub = Color3.fromRGB(150, 150, 160), stroke = Color3.fromRGB(80, 80, 90)},
}

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end

local function corner(o, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = o
    return c
end

local function stroke(o, col, th, tr)
    local s = Instance.new("UIStroke"); s.Color = col; s.Thickness = th or 1
    s.Transparency = tr or 0.4; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = o
    return s
end

-- small vector icons drawn with frames (no external assets)
local function icon(parent, name)
    local box = new("Frame", { Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1 }, parent)
    local parts = {}
    local function rect(x, y, w, h, props)
        props = props or {}
        local p = new("Frame", {
            Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = props.ring and 1 or 0,
            BorderSizePixel = 0, Rotation = props.rot or 0,
        }, box)
        corner(p, props.round or 2)
        if props.ring then
            local s = stroke(p, Color3.new(1, 1, 1), props.th or 1.6, 0)
            parts[#parts + 1] = { obj = s, prop = "Color" }
        end
        parts[#parts + 1] = { obj = p, prop = "BackgroundColor3" }
        return p
    end
    local n = (name or ""):lower()
    if n == "farm" then
        rect(2, 2, 14, 14, { round = 7, ring = true, th = 1.8 })
        rect(7, 7, 4, 4, { round = 2 })
        rect(8, 4.5, 2, 9, { round = 1 })
    elseif n == "move" then
        rect(4, 3, 2, 9, { rot = 45, round = 1 })
        rect(10, 3, 2, 9, { rot = 45, round = 1 })
        rect(4, 8, 2, 9, { rot = -45, round = 1 })
        rect(10, 8, 2, 9, { rot = -45, round = 1 })
    elseif n == "anti" then
        rect(4, 2, 10, 10, { rot = 45, round = 2, ring = true, th = 1.6 })
        rect(8, 6, 2, 6, { round = 1 })
        rect(6, 8.5, 6, 2, { round = 1 })
    elseif n == "player" then
        rect(6, 1.5, 6, 6, { round = 3, ring = true, th = 1.6 })
        rect(3, 9.5, 12, 6, { round = 3, ring = true, th = 1.6 })
    elseif n == "esp" then
        rect(1.5, 5, 15, 8, { round = 4, ring = true, th = 1.6 })
        rect(7, 7, 4, 4, { round = 2 })
    elseif n == "misc" then
        rect(3, 3, 5, 5, { round = 2 })
        rect(10, 3, 5, 5, { round = 2 })
        rect(3, 10, 5, 5, { round = 2 })
        rect(10, 10, 5, 5, { round = 2 })
    elseif n == "config" then
        rect(4, 4, 10, 10, { round = 5, ring = true, th = 1.6 })
        rect(8.2, 0.5, 1.6, 3, { round = 1 })
        rect(8.2, 14.5, 1.6, 3, { round = 1 })
        rect(0.5, 8.2, 3, 1.6, { round = 1 })
        rect(14.5, 8.2, 3, 1.6, { round = 1 })
    elseif n == "combat" then
        rect(3, 8, 12, 2, { rot = 45, round = 1 })
        rect(3, 8, 12, 2, { rot = -45, round = 1 })
    elseif n == "logs" then
        rect(2, 3, 2, 2, { round = 1 }); rect(6, 3, 10, 2, { round = 1 })
        rect(2, 8, 2, 2, { round = 1 }); rect(6, 8, 7, 2, { round = 1 })
        rect(2, 13, 2, 2, { round = 1 }); rect(6, 13, 10, 2, { round = 1 })
    elseif n == "crown" then
        rect(3, 11, 12, 3, { round = 1 })
        rect(2, 6, 4, 4, { rot = 45, round = 1 })
        rect(7, 4, 4, 4, { rot = 45, round = 1 })
        rect(12, 6, 4, 4, { rot = 45, round = 1 })
    elseif n == "dump" then
        rect(2, 3, 14, 12, { round = 2, ring = true, th = 1.6 })
        rect(5, 6.5, 5, 1.6, { round = 1 })
        rect(5, 10, 8, 1.6, { round = 1 })
    elseif n == "role" then
        rect(4, 2, 10, 12, { round = 5, ring = true, th = 1.5 })
        rect(6, 6, 2, 2, { round = 1 })
        rect(10, 6, 2, 2, { round = 1 })
    else
        rect(4, 4, 10, 10, { round = 3, ring = true, th = 1.6 })
    end
    local function setColor(col)
        for _, p in ipairs(parts) do pcall(function() p.obj[p.prop] = col end) end
    end
    return box, setColor
end

local Win = {}
Win.__index = Win
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

local function mkElement(frame, methods)
    methods = methods or {}
    methods.Frame = frame
    return methods
end

function Lib:Window(opts)
    opts = opts or {}
    local self = setmetatable({}, Win)
    self._themeName = opts.Theme or "Nyx"
    self._theme = P[self._themeName] or P.Nyx
    self._accentFns = {}
    self._iconFns = {}
    self._tabs = {}
    self.visible = true
    self._modal = nil

    local parentGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    if opts.Parent == "CoreGui" then
        local ok, core = pcall(function()
            if type(gethui) == "function" then return gethui() end
            return game:GetService("CoreGui")
        end)
        if ok and core then parentGui = core end
    end
    local guiName = opts.RandomName and ("Haruki_Farm_" .. tostring(math.random(1000, 9999))) or "HarukiUI"
    local gui = new("ScreenGui", {
        Name = guiName, ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
    }, parentGui)
    self.GUI = gui

    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local w = math.clamp(math.floor(vp.X * 0.92), 320, 640)
    local h = math.clamp(math.floor(vp.Y * 0.82), 380, 700)

    local root = new("Frame", {
        Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(w, h),
        BackgroundColor3 = self._theme.bg, BackgroundTransparency = 0.22,
        BorderSizePixel = 0, ClipsDescendants = true,
    }, gui)
    self.Root = root
    self._uiScale = Instance.new("UIScale")
    self._uiScale.Scale = 1
    self._uiScale.Parent = root
    self._w, self._h = w, h
    corner(root, 18)
    self._stroke = stroke(root, self._theme.accent, 1.2, 0.45)
    local grad = Instance.new("UIGradient"); grad.Rotation = 90
    grad.Color = ColorSequence.new(self._theme.bg, self._theme.panel)
    grad.Parent = root

    -- side decoration: purple swoosh + crown watermark (matches reference art)
    if opts.Decor ~= false then
    local swoosh = new("Frame", {
        Name = "Swoosh", Size = UDim2.fromOffset(560, 240), Position = UDim2.new(1, -150, 0, 130),
        Rotation = -22, BackgroundColor3 = self._theme.accent, BackgroundTransparency = 0.9,
        BorderSizePixel = 0, ZIndex = 1,
    }, root)
    corner(swoosh, 120)
    local swg = Instance.new("UIGradient"); swg.Rotation = 90
    swg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1),
    })
    swg.Parent = swoosh
    table.insert(self._accentFns, function(t) swoosh.BackgroundColor3 = t.accent end)

    local wm, setWm = icon(root, "crown")
    wm.Size = UDim2.fromOffset(18, 18)
    wm.Position = UDim2.new(1, -118, 0, 48)
    wm.Rotation = 12
    wm.ZIndex = 1
    local wmScale = Instance.new("UIScale", wm); wmScale.Scale = 5
    setWm(self._theme.accent)
    for _, d in ipairs(wm:GetDescendants()) do
        if d:IsA("Frame") then d.BackgroundTransparency = 0.9 end
        if d:IsA("UIStroke") then d.Transparency = 0.9 end
        if d:IsA("GuiObject") then d.ZIndex = 1 end
    end
    table.insert(self._iconFns, setWm)
    end

    local sheen = new("Frame", {
        Name = "Sheen", Size = UDim2.new(1, -2, 0, 1), Position = UDim2.fromOffset(1, 0),
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.78, BorderSizePixel = 0,
    }, root)

    local bar = new("Frame", { Name = "Bar", Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1 }, root)
    self.Bar = bar

    local crown, setCrown = icon(bar, "crown")
    crown.Position = UDim2.fromOffset(14, 17)
    setCrown(self._theme.accent)
    table.insert(self._iconFns, setCrown)

    local logoL = new("TextLabel", {
        Text = opts.Title or "Nyx", Font = Enum.Font.GothamBold, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = self._theme.text, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(38, 11), Size = UDim2.fromOffset(120, 26),
    }, bar)
    local logoStroke = Instance.new("UIStroke", logoL)
    logoStroke.Color = self._theme.accent; logoStroke.Thickness = 1; logoStroke.Transparency = 0.35
    table.insert(self._accentFns, function(t) logoStroke.Color = t.accent end)

    if opts.Version and opts.Version ~= "" then
        local badge = new("TextLabel", {
            Text = tostring(opts.Version), Font = Enum.Font.GothamBold, TextSize = 10,
            TextColor3 = self._theme.text, BackgroundColor3 = self._theme.accent2,
            BackgroundTransparency = 0.25, Position = UDim2.fromOffset(88, 17), Size = UDim2.fromOffset(46, 17),
        }, bar)
        corner(badge, 8)
        table.insert(self._accentFns, function(t) badge.BackgroundColor3 = t.accent2 end)
    end

    local subL = new("TextLabel", {
        Text = opts.Subtitle or "", Font = Enum.Font.GothamMedium, TextSize = 10,
        TextColor3 = self._theme.sub, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(38, 34), Size = UDim2.new(1, -170, 0, 12),
    }, bar)
    self._sub = subL

    local pill = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -110, 0, 28),
        Size = UDim2.fromOffset(120, 22), BackgroundColor3 = self._theme.card,
        BackgroundTransparency = 0.35, BorderSizePixel = 0,
    }, bar)
    corner(pill, 11)
    local pillDot = new("Frame", { Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(9, 8),
        BackgroundColor3 = self._theme.accent, BorderSizePixel = 0 }, pill)
    corner(pillDot, 3)
    local pillTxt = new("TextLabel", {
        Text = "idle", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = self._theme.sub,
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(21, 0), Size = UDim2.new(1, -26, 1, 0),
    }, pill)
    table.insert(self._accentFns, function(t) pillDot.BackgroundColor3 = t.accent; pill.BackgroundColor3 = t.card end)

    local function ctrl(txt, x, cb)
        local b = new("TextButton", {
            Text = txt, Font = Enum.Font.GothamBold, TextSize = 14,
            TextColor3 = self._theme.sub, BackgroundTransparency = 1, AutoButtonColor = false,
            Position = UDim2.new(1, x, 0, 5), Size = UDim2.fromOffset(26, 22),
        }, bar)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    self._body = new("Frame", { Name = "Body", Size = UDim2.new(1, 0, 1, -56),
        Position = UDim2.fromOffset(0, 56), BackgroundTransparency = 1 }, root)

    self._top = (opts.Layout == "top")
    local side
    if self._top then
        side = new("ScrollingFrame", { Name = "TopTabs", Size = UDim2.new(1, -20, 0, 38),
            Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
            ScrollingDirection = Enum.ScrollingDirection.X, ClipsDescendants = true }, self._body)
        new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
            FillDirection = Enum.FillDirection.Horizontal }, side)
        side.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                local start = input.Position
                local startCanvas = side.CanvasPosition
                local conn, endConn
                conn = UIS.InputChanged:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
                        local d = i.Position - start
                        local maxX = math.max(0, side.AbsoluteCanvasSize.X - side.AbsoluteWindowSize.X)
                        side.CanvasPosition = Vector2.new(math.clamp(startCanvas.X - d.X, 0, maxX), 0)
                    end
                end)
                endConn = UIS.InputEnded:Connect(function(i)
                    if i == input then
                        pcall(function() conn:Disconnect(); endConn:Disconnect() end)
                    end
                end)
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseWheel then
                local maxX = math.max(0, side.AbsoluteCanvasSize.X - side.AbsoluteWindowSize.X)
                if maxX > 0 then
                    side.CanvasPosition = Vector2.new(math.clamp(side.CanvasPosition.X - i.Position.Z * 60, 0, maxX), 0)
                end
            end
        end)
    else
        side = new("ScrollingFrame", { Name = "Side", Size = UDim2.new(0, 112, 1, -10),
            Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = false }, self._body)
        new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, side)
    end
    self._side = side

    local content = new("Frame", { Name = "Content", Position = UDim2.fromOffset(10, 48),
        Size = UDim2.new(1, -20, 1, -54), BackgroundTransparency = 1 }, self._body)
    if not self._top then
        content.Position = UDim2.fromOffset(122, 0)
        content.Size = UDim2.new(1, -132, 1, -6)
    end
    self._content = content

    local dragging, dragStart, startPos
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = root.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    self._dragConn = UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)

    local minimized = false
    ctrl("-", -64, function()
        minimized = not minimized
        self._body.Visible = not minimized
        TweenService:Create(root, TweenInfo.new(0.22, Enum.EasingStyle.Quart), {
            Size = minimized and UDim2.fromOffset(w, 56) or UDim2.fromOffset(w, h),
        }):Play()
    end)
    ctrl("X", -34, function() self:SetVisible(false) end)

    local noteHolder = new("Frame", {
        Name = "Notes", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 70),
        Size = UDim2.fromOffset(230, 300), BackgroundTransparency = 1,
    }, gui)
    new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right }, noteHolder)

    function self:Notify(o)
        o = o or {}
        local f = new("Frame", {
            Size = UDim2.fromOffset(230, 44), BackgroundColor3 = self._theme.card,
            BackgroundTransparency = 0.18, BorderSizePixel = 0,
        }, noteHolder)
        corner(f, 10)
        stroke(f, self._theme.accent, 1, 0.55)
        new("TextLabel", {
            Text = o.Title or "Nyx", Font = Enum.Font.GothamBold, TextSize = 12,
            TextColor3 = self._theme.text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -16, 0, 14),
        }, f)
        new("TextLabel", {
            Text = o.Content or "", Font = Enum.Font.GothamMedium, TextSize = 11,
            TextColor3 = self._theme.sub, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true, Position = UDim2.fromOffset(10, 18), Size = UDim2.new(1, -16, 0, 22),
        }, f)
        task.delay(o.Duration or 3, function()
            TweenService:Create(f, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
            task.delay(0.2, function() f:Destroy() end)
        end)
    end

    function self:SetScale(v)
        v = tonumber(v) or 1
        v = math.clamp(v, 0.6, 1.4)
        if self._uiScale then self._uiScale.Scale = v end
    end

    function self:Center()
        if self.Root then self.Root.Position = UDim2.fromScale(0.5, 0.5) end
    end

    function self:SetStatus(txt, on)
        pillTxt.Text = tostring(txt or "")
        pillDot.BackgroundColor3 = on and self._theme.accent or self._theme.sub
    end

    function self:SetTheme(name)
        local t = P[name]; if not t then return end
        self._themeName = name; self._theme = t
        root.BackgroundColor3 = t.bg
        grad.Color = ColorSequence.new(t.bg, t.panel)
        self._stroke.Color = t.accent
        for _, fn in ipairs(self._accentFns) do pcall(fn, t) end
        for _, fn in ipairs(self._iconFns) do pcall(fn, t) end
        for _, tb in ipairs(self._tabs) do pcall(function() tb:ApplyTheme(t) end) end
        pcall(self.Notify, self, { Title = "Tema", Content = name })
    end

    function self:SetGlass(v)
        root.BackgroundTransparency = v and 0.3 or 0.06
    end

    function self:SetVisible(v)
        self.visible = v
        gui.Enabled = v
    end

    function self:IsVisible() return self.visible end

    function self:Destroy()
        pcall(function() self._dragConn:Disconnect() end)
        gui:Destroy()
    end

    function self:Modal(o)
        o = o or {}
        if self._modal then pcall(function() self._modal:Destroy() end) end
        local overlay = new("Frame", {
            Name = "ModalOverlay", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 100,
        }, gui)
        self._modal = overlay
        local card = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(math.clamp(w - 60, 240, 360), 260),
            BackgroundColor3 = self._theme.panel, BackgroundTransparency = 1,
            BorderSizePixel = 0, ZIndex = 101,
        }, overlay)
        corner(card, 14)
        stroke(card, self._theme.accent, 1.2, 0.4)
        new("TextLabel", {
            Text = o.Title or "Selecionar", Font = Enum.Font.GothamBold, TextSize = 15,
            TextColor3 = self._theme.text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -50, 0, 20),
        }, card)
        local close = new("TextButton", {
            Text = "X", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = self._theme.sub,
            BackgroundTransparency = 1, Position = UDim2.new(1, -32, 0, 6), Size = UDim2.fromOffset(24, 24),
        }, card)
        local list = new("ScrollingFrame", {
            Position = UDim2.fromOffset(10, 38), Size = UDim2.new(1, -20, 1, -48),
            BackgroundTransparency = 1, ScrollBarThickness = 2, BorderSizePixel = 0,
            ScrollBarImageColor3 = self._theme.accent, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 102,
        }, card)
        new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)

        local function closeModal()
            TweenService:Create(overlay, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(card, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
            task.delay(0.2, function() overlay:Destroy() end)
            if self._modal == overlay then self._modal = nil end
        end
        close.MouseButton1Click:Connect(closeModal)
        local cat = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 99 }, overlay)
        cat.MouseButton1Click:Connect(closeModal)

        for i, opt in ipairs(o.Values or {}) do
            local isCur = (tostring(opt) == tostring(o.Current))
            local ob = new("TextButton", {
                Text = tostring(opt), Font = isCur and Enum.Font.GothamBold or Enum.Font.GothamMedium, TextSize = 12,
                TextColor3 = isCur and self._theme.text or self._theme.sub,
                TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = self._theme.card,
                BackgroundTransparency = isCur and 0.1 or 0.55, BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 38), LayoutOrder = i, ZIndex = 103,
            }, list)
            corner(ob, 8)
            new("UIPadding", { PaddingLeft = UDim.new(0, 12) }, ob)
            ob.MouseButton1Click:Connect(function()
                closeModal()
                if o.Callback then pcall(o.Callback, opt) end
            end)
        end

        TweenService:Create(overlay, TweenInfo.new(0.22), { BackgroundTransparency = 0.45 }):Play()
        TweenService:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quart), { BackgroundTransparency = 0.12 }):Play()
        return overlay
    end

    function self:Debug()
        local out = {}
        for _, tb in ipairs(self._tabs) do
            local b = tb._btn
            table.insert(out, {
                name = tb._name,
                visible = b and b.Visible or false,
                width = b and b.AbsoluteSize.X or -1,
                height = b and b.AbsoluteSize.Y or -1,
                x = b and b.AbsolutePosition.X or -1,
                y = b and b.AbsolutePosition.Y or -1,
                pageVisible = tb._canvas and tb._canvas.Visible or false,
            })
        end
        return out
    end

    function self:AddTab(o)
        o = o or {}
        local idx = #self._tabs + 1
        local tb = setmetatable({ _win = self, _name = o.Title or ("Tab" .. idx), _idx = idx }, Tab)

        local btn = new("TextButton", {
            Name = "TabBtn", Size = self._top and UDim2.fromOffset(112, 36) or UDim2.new(1, 0, 0, 42),
            BackgroundColor3 = self._theme.card,
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            LayoutOrder = idx, ClipsDescendants = false,
        }, self._side)
        corner(btn, 10)
        local glow = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = self._theme.accent,
            BackgroundTransparency = 1, BorderSizePixel = 0 }, btn)
        corner(glow, 10)
        local ind = new("Frame", { Size = UDim2.fromOffset(3, 18), Position = UDim2.new(0, 0, 0.5, -9),
            BackgroundColor3 = self._theme.accent, BorderSizePixel = 0, Visible = false }, btn)
        corner(ind, 2)
        local icoFrame, setIco = icon(btn, o.Icon)
        icoFrame.Position = self._top and UDim2.fromOffset(10, 9) or UDim2.fromOffset(14, 11)
        setIco(self._theme.sub)
        table.insert(self._iconFns, setIco)
        local lbl = new("TextLabel", {
            Text = tb._name, Font = Enum.Font.GothamMedium, TextSize = 12,
            TextColor3 = self._theme.sub, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            Position = self._top and UDim2.fromOffset(34, 0) or UDim2.fromOffset(42, 0),
            Size = self._top and UDim2.new(1, -38, 1, 0) or UDim2.new(1, -46, 1, 0),
        }, btn)

        tb._btn = btn
        local page = new("Frame", {
            Name = "Tab" .. idx, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            BorderSizePixel = 0, Visible = (idx == 1),
        }, self._content)
        tb._canvas = page
        local holder = new("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 2, ScrollBarImageColor3 = self._theme.accent,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        }, page)
        new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
        new("UIPadding", { PaddingBottom = UDim.new(0, 14) }, holder)
        tb._holder = holder

        local ok, err = pcall(function()
            local head = new("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, LayoutOrder = 0 }, holder)
            new("TextLabel", {
                Text = tb._name, Font = Enum.Font.GothamBold, TextSize = 24,
                TextColor3 = self._theme.text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
                Size = UDim2.new(1, -10, 0, 30),
            }, head)
            local hline = new("Frame", { Size = UDim2.fromOffset(46, 3), Position = UDim2.fromOffset(2, 33),
                BackgroundColor3 = self._theme.accent, BorderSizePixel = 0 }, head)
            corner(hline, 2)
            new("Frame", { Size = UDim2.new(1, -50, 0, 1), Position = UDim2.fromOffset(52, 34),
                BackgroundColor3 = self._theme.stroke, BackgroundTransparency = 0.75, BorderSizePixel = 0 }, head)
            table.insert(self._accentFns, function(t) hline.BackgroundColor3 = t.accent end)
        end)
        if not ok then warn("[NyxUI] header " .. tb._name .. ": " .. tostring(err)) end

        local us = Instance.new("UIScale"); us.Scale = 1; us.Parent = page

        local function applyActive(active)
            TweenService:Create(btn, TweenInfo.new(0.18), { BackgroundTransparency = active and 0.2 or 1, BackgroundColor3 = self._theme.accent2 }):Play()
            TweenService:Create(glow, TweenInfo.new(0.18), { BackgroundTransparency = active and 0.75 or 1 }):Play()
            ind.Visible = active
            setIco(active and self._theme.text or self._theme.sub)
            lbl.TextColor3 = active and self._theme.text or self._theme.sub
            lbl.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
        end

        btn.MouseButton1Click:Connect(function()
            if page.Visible then return end
            for i, other in ipairs(self._tabs) do
                if i ~= idx then
                    other._canvas.Visible = false
                    other:SetActive(false)
                end
            end
            page.Visible = true
            page.Position = UDim2.fromOffset(0, 0)
            us.Scale = 0.99
            TweenService:Create(us, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Scale = 1 }):Play()
            tb:SetActive(true)
        end)

        function tb:SetActive(active) applyActive(active) end
        function tb:ApplyTheme(t)
            ind.BackgroundColor3 = t.accent
            glow.BackgroundColor3 = t.accent
            btn.BackgroundColor3 = t.accent2
            setIco((btn.BackgroundTransparency < 1) and t.text or t.sub)
            lbl.TextColor3 = (btn.BackgroundTransparency < 1) and t.text or t.sub
            holder.ScrollBarImageColor3 = t.accent
        end
        function tb:AddSection(title) return Section.new(self, title) end
        function tb:Select()
            if not page.Visible then btn.MouseButton1Click:Fire() end
        end

        table.insert(self._tabs, tb)
        if self._top then
            local n = #self._tabs
            for _, other in ipairs(self._tabs) do
                pcall(function() other._btn.Size = UDim2.new(1 / n, -6, 0, 36) end)
            end
        end
        if idx == 1 then applyActive(true) end
        return tb
    end

    function self:SelectTab(tab)
        if tab then tab:Select() end
    end

    TweenService:Create(root, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(w, h),
    }):Play()

    return self
end

function Section.new(tab, title)
    local self = setmetatable({ _tab = tab, _win = tab._win }, Section)
    local f = new("Frame", { Name = "Section", Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = #tab._holder:GetChildren() }, tab._holder)
    self.Frame = f
    local head = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 }, f)
    local hbar = new("Frame", { Size = UDim2.fromOffset(3, 14), Position = UDim2.fromOffset(0, 8),
        BackgroundColor3 = self._win._theme.accent, BorderSizePixel = 0 }, head)
    corner(hbar, 2)
    new("TextLabel", {
        Text = string.upper(title or ""), Font = Enum.Font.GothamBold, TextSize = 11,
        TextColor3 = self._win._theme.sub, BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -12, 1, 0),
    }, head)
    local body = new("Frame", { Size = UDim2.new(1, 0, 0, 0), Position = UDim2.fromOffset(0, 34),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, f)
    self._body = body
    new("UIListLayout", { Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder }, body)
    self._count = 0
    return self
end

function Section:_card(height)
    self._count = self._count + 1
    local w = self._win
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, height or 46), BackgroundColor3 = w._theme.card,
        BackgroundTransparency = 0.3, BorderSizePixel = 0, LayoutOrder = self._count,
    }, self._body)
    corner(f, 11)
    stroke(f, w._theme.stroke, 1, 0.62)
    table.insert(w._accentFns, function(t) f.BackgroundColor3 = t.card end)
    return f
end

function Section:AddParagraph(o)
    o = o or {}
    local f = self:_card(0)
    f.AutomaticSize = Enum.AutomaticSize.Y
    new("TextLabel", {
        Text = o.Title or "", Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = self._win._theme.text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 15),
    }, f)
    local desc = new("TextLabel", {
        Text = o.Content or "", Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = self._win._theme.sub, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true, Position = UDim2.fromOffset(12, 28), Size = UDim2.new(1, -24, 0, 16),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, f)
    new("UIPadding", { PaddingBottom = UDim.new(0, 30) }, f)
    f.ClipsDescendants = false
    local el = mkElement(f, {})
    function el:SetDesc(txt) desc.Text = txt end
    function el:SetValue(txt) desc.Text = txt end
    return el
end

function Section:AddButton(o)
    o = o or {}
    local f = self:_card(o.Description and 62 or 52)
    new("TextLabel", {
        Text = o.Title or "Button", Font = Enum.Font.GothamMedium, TextSize = 12,
        TextColor3 = self._win._theme.text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -60, 1, 0),
    }, f)
    if o.Description then
        new("TextLabel", {
            Text = o.Description, Font = Enum.Font.GothamMedium, TextSize = 10,
            TextColor3 = self._win._theme.sub, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(12, 27), Size = UDim2.new(1, -60, 0, 18), TextWrapped = true,
        }, f)
    end
    if o.Value ~= nil then
        new("TextLabel", {
            Text = tostring(o.Value), Font = Enum.Font.GothamBold, TextSize = 11,
            TextColor3 = self._win._theme.accent, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right,
            Position = UDim2.new(1, -44, 0, 0), Size = UDim2.fromOffset(34, o.Description and 56 or 46),
        }, f)
    end
    local chev = new("TextLabel", {
        Text = ">", Font = Enum.Font.GothamBold, TextSize = 14,
        TextColor3 = self._win._theme.sub, BackgroundTransparency = 1,
        Position = UDim2.new(1, -18, 0, 0), Size = UDim2.fromOffset(12, o.Description and 56 or 46),
    }, f)
    table.insert(self._win._accentFns, function(t) chev.TextColor3 = t.sub end)
    local btn = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, f)
    btn.MouseButton1Click:Connect(function() if o.Callback then pcall(o.Callback) end end)
    btn.MouseEnter:Connect(function() TweenService:Create(f, TweenInfo.new(0.12), { BackgroundColor3 = self._win._theme.hover }):Play() end)
    btn.MouseLeave:Connect(function() TweenService:Create(f, TweenInfo.new(0.15), { BackgroundColor3 = self._win._theme.card }):Play() end)
    return mkElement(f, {})
end

function Section:AddToggle(key, o)
    o = o or {}
    local h = o.Desc and 64 or 52
    local f = self:_card(h)
    local titleY = o.Desc and 6 or 0
    local titleH = o.Desc and 16 or h
    local title = new("TextLabel", {
        Text = o.Title or key or "Toggle", Font = Enum.Font.GothamMedium, TextSize = 12,
        TextColor3 = self._win._theme.text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(12, titleY), Size = UDim2.new(1, -74, 0, titleH),
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, f)
    local descL
    if o.Desc then
        descL = new("TextLabel", {
            Text = o.Desc, Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = self._win._theme.sub,
            BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.fromOffset(12, 27), Size = UDim2.new(1, -24, 0, 13),
        }, f)
    end
    local pill = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(40, 22), BackgroundColor3 = self._win._theme.hover, BorderSizePixel = 0 }, f)
    corner(pill, 11)
    local knob = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.fromOffset(18, 18), BackgroundColor3 = self._win._theme.sub, BorderSizePixel = 0 }, pill)
    corner(knob, 9)
    local state = o.Default and true or false
    local cbs = {}
    local el = mkElement(f, {})
    local function apply(v, silent)
        state = v
        TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quart), {
            Position = UDim2.new(0, v and 20 or 2, 0.5, 0),
            BackgroundColor3 = v and self._win._theme.text or self._win._theme.sub,
        }):Play()
        TweenService:Create(pill, TweenInfo.new(0.18), {
            BackgroundColor3 = v and self._win._theme.accent or self._win._theme.hover,
        }):Play()
        if not silent then for _, cb in ipairs(cbs) do pcall(cb, v) end end
    end
    apply(state, true)
    table.insert(self._win._accentFns, function(t) if state then pill.BackgroundColor3 = t.accent end end)
    local disabled = false
    local btn = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, f)
    btn.MouseButton1Click:Connect(function() if disabled then return end; apply(not state) end)
    function el:OnChanged(cb) table.insert(cbs, cb); return el end
    function el:Set(v) apply(v) end
    function el:Get() return state end
    function el:SetDisabled(v)
        disabled = v
        local alpha = v and 0.45 or 1
        title.TextTransparency = 1 - alpha
        if descL then descL.TextTransparency = 1 - alpha end
        btn.Active = not v
        btn.AutoButtonColor = not v
        pill.BackgroundTransparency = v and 0.5 or 0
    end
    return el
end

function Section:AddInput(key, o)
    o = o or {}
    local f = self:_card(62)
    new("TextLabel", {
        Text = o.Title or key or "Input", Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = self._win._theme.sub, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 14),
    }, f)
    local box = new("TextBox", {
        Text = o.Default or "", PlaceholderText = o.Placeholder or "", PlaceholderColor3 = self._win._theme.sub,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = self._win._theme.text,
        BackgroundColor3 = self._win._theme.panel, BackgroundTransparency = 0.45, BorderSizePixel = 0,
        TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
        Position = UDim2.fromOffset(10, 27), Size = UDim2.new(1, -20, 0, 26),
    }, f)
    corner(box, 7)
    new("UIPadding", { PaddingLeft = UDim.new(0, 9) }, box)
    local cbs = {}
    local el = mkElement(f, {})
    box.FocusLost:Connect(function()
        for _, cb in ipairs(cbs) do pcall(cb, box.Text) end
    end)
    function el:OnChanged(cb) table.insert(cbs, cb); return el end
    function el:Set(v) box.Text = tostring(v) end
    function el:Get() return box.Text end
    return el
end

function Section:AddDropdown(key, o)
    o = o or {}
    local f = self:_card(46)
    local el = mkElement(f, {})
    local win = self._win
    new("TextLabel", {
        Text = o.Title or key or "Select", Font = Enum.Font.GothamMedium, TextSize = 12,
        TextColor3 = win._theme.text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -74, 1, 0),
    }, f)
    local val = new("TextLabel", {
        Text = tostring(o.Default or (o.Values and o.Values[1]) or ""), Font = Enum.Font.GothamBold, TextSize = 11,
        TextColor3 = win._theme.accent, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right,
        Position = UDim2.new(1, -58, 0, 0), Size = UDim2.fromOffset(44, 46),
    }, f)
    local cbs = {}
    local btn = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, f)
    btn.MouseButton1Click:Connect(function()
        win:Modal({ Title = o.Title or key or "Selecionar", Values = o.Values, Current = val.Text, Callback = function(opt)
            val.Text = tostring(opt)
            for _, cb in ipairs(cbs) do pcall(cb, opt) end
        end })
    end)
    function el:OnChanged(cb) table.insert(cbs, cb); return el end
    function el:Set(v) val.Text = tostring(v) end
    function el:Get() return val.Text end
    return el
end

return Lib
