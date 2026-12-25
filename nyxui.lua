--[[ NyxUI v1 - menu library (single file)
    loadstring(game:HttpGet(".../nyxui.lua"))()
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Lib = {}
Lib.Themes = {"Nyx", "Midnight", "Sakura", "Blood", "Emerald"}

local P = {
    Nyx      = {bg = Color3.fromRGB(9, 6, 16),  panel = Color3.fromRGB(17, 11, 28), card = Color3.fromRGB(26, 16, 42), hover = Color3.fromRGB(38, 23, 60), accent = Color3.fromRGB(168, 85, 247), accent2 = Color3.fromRGB(124, 58, 237), text = Color3.fromRGB(243, 238, 255), sub = Color3.fromRGB(166, 150, 196), stroke = Color3.fromRGB(74, 48, 116)},
    Midnight = {bg = Color3.fromRGB(6, 9, 18),  panel = Color3.fromRGB(11, 17, 32), card = Color3.fromRGB(18, 27, 48), hover = Color3.fromRGB(28, 41, 68), accent = Color3.fromRGB(56, 132, 255), accent2 = Color3.fromRGB(37, 99, 235), text = Color3.fromRGB(236, 243, 255), sub = Color3.fromRGB(148, 166, 198), stroke = Color3.fromRGB(48, 78, 128)},
    Sakura   = {bg = Color3.fromRGB(16, 8, 14),  panel = Color3.fromRGB(28, 14, 24), card = Color3.fromRGB(40, 20, 34), hover = Color3.fromRGB(56, 28, 48), accent = Color3.fromRGB(244, 114, 182), accent2 = Color3.fromRGB(219, 39, 119), text = Color3.fromRGB(255, 240, 248), sub = Color3.fromRGB(206, 158, 184), stroke = Color3.fromRGB(120, 62, 94)},
    Blood    = {bg = Color3.fromRGB(14, 5, 5),   panel = Color3.fromRGB(26, 9, 9),   card = Color3.fromRGB(38, 14, 14), hover = Color3.fromRGB(54, 20, 20), accent = Color3.fromRGB(239, 68, 68), accent2 = Color3.fromRGB(185, 28, 28), text = Color3.fromRGB(255, 238, 238), sub = Color3.fromRGB(206, 150, 150), stroke = Color3.fromRGB(120, 50, 50)},
    Emerald  = {bg = Color3.fromRGB(4, 14, 10),   panel = Color3.fromRGB(8, 26, 19),   card = Color3.fromRGB(12, 38, 28), hover = Color3.fromRGB(18, 54, 40), accent = Color3.fromRGB(16, 185, 129), accent2 = Color3.fromRGB(5, 150, 105), text = Color3.fromRGB(232, 255, 245), sub = Color3.fromRGB(140, 196, 172), stroke = Color3.fromRGB(40, 110, 84)},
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

local function window() return Instance.new("Frame") end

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
    self._tabs = {}
    self.visible = true

    local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
    local gui = new("ScreenGui", {
        Name = "NyxUI", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
    }, pg)
    self.GUI = gui

    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local w = math.clamp(math.floor(vp.X * 0.92), 320, 640)
    local h = math.clamp(math.floor(vp.Y * 0.82), 380, 700)

    local root = new("Frame", {
        Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(w, h),
        BackgroundColor3 = self._theme.bg, BackgroundTransparency = 0.02,
        BorderSizePixel = 0, ClipsDescendants = false,
    }, gui)
    self.Root = root
    corner(root, 14)
    self._stroke = stroke(root, self._theme.accent, 1.4, 0.25)
    local grad = Instance.new("UIGradient"); grad.Rotation = 90
    grad.Color = ColorSequence.new(self._theme.bg, self._theme.panel)
    grad.Parent = root

    -- title bar
    local bar = new("Frame", {
        Name = "Bar", Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1,
    }, root)
    self.Bar = bar

    local logo = new("TextLabel", {
        Text = "Nyx", Font = Enum.Font.GothamBold, TextSize = 24, TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = self._theme.text, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 8), Size = UDim2.fromOffset(120, 26),
    }, bar)
    local logoAcc = new("Frame", {
        Size = UDim2.fromOffset(6, 22), Position = UDim2.fromOffset(8, 11),
        BackgroundColor3 = self._theme.accent, BorderSizePixel = 0,
    }, bar)
    corner(logoAcc, 3)
    local badge = new("TextLabel", {
        Text = opts.Version or "v1.0", Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = self._theme.sub, BackgroundColor3 = self._theme.card,
        BackgroundTransparency = 0.2, Position = UDim2.fromOffset(72, 15), Size = UDim2.fromOffset(48, 18),
    }, bar)
    corner(badge, 6)
    local subL = new("TextLabel", {
        Text = opts.Subtitle or "", Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = self._theme.sub, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(16, 32), Size = UDim2.new(1, -140, 0, 14),
    }, bar)

    local function ctrl(txt, x, cb)
        local b = new("TextButton", {
            Text = txt, Font = Enum.Font.GothamBold, TextSize = 15,
            TextColor3 = self._theme.sub, BackgroundTransparency = 1, AutoButtonColor = false,
            Position = UDim2.new(1, x, 0, 4), Size = UDim2.fromOffset(28, 24),
        }, bar)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    self._body = new("Frame", { Name = " Body", Size = UDim2.new(1, 0, 1, -54),
        Position = UDim2.fromOffset(0, 54), BackgroundTransparency = 1 }, root)

    local side = new("Frame", { Name = "Side", Size = UDim2.new(0, 108, 1, -8),
        Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1 }, self._body)
    self._side = side
    local sideList = new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, side)
    self._sideList = sideList

    local content = new("Frame", { Name = "Content", Position = UDim2.fromOffset(116, 0),
        Size = UDim2.new(1, -124, 1, -6), BackgroundTransparency = 1 }, self._body)
    self._content = content

    -- drag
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

    -- controls
    local minimized = false
    ctrl("-", -76, function()
        minimized = not minimized
        root.Size = minimized and UDim2.fromOffset(w, 54) or UDim2.fromOffset(w, h)
        self._body.Visible = not minimized
    end)
    ctrl("X", -40, function() self:SetVisible(false) end)

    -- notify layer
    local noteHolder = new("Frame", {
        Name = "Notes", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 64),
        Size = UDim2.fromOffset(220, 300), BackgroundTransparency = 1,
    }, gui)
    new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right }, noteHolder)

    function self:Notify(o)
        o = o or {}
        local f = new("Frame", {
            Size = UDim2.fromOffset(220, 44), BackgroundColor3 = self._theme.card,
            BackgroundTransparency = 0.05, BorderSizePixel = 0,
        }, noteHolder)
        corner(f, 8)
        stroke(f, self._theme.accent, 1, 0.5)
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

    function self:SetTheme(name)
        local t = P[name]; if not t then return end
        self._themeName = name; self._theme = t
        root.BackgroundColor3 = t.bg
        grad.Color = ColorSequence.new(t.bg, t.panel)
        self._stroke.Color = t.accent
        for _, fn in ipairs(self._accentFns) do pcall(fn, t) end
        for _, tb in ipairs(self._tabs) do pcall(function() tb:ApplyTheme(t) end) end
        pcall(self.Notify, self, {Title = "Tema", Content = name})
    end

    function self:SetGlass(v)
        root.BackgroundTransparency = v and 0.28 or 0.02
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

    function self:AddTab(o)
        o = o or {}
        local idx = #self._tabs + 1
        local tb = setmetatable({ _win = self, _name = o.Title or ("Tab"..idx), _idx = idx }, Tab)

        local holder = new("ScrollingFrame", {
            Name = "Tab" .. idx, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = self._theme.accent,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = (idx == 1),
        }, self._content)
        new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
        new("UIPadding", { PaddingBottom = UDim.new(0, 12) }, holder)
        tb._holder = holder

        local btn = new("TextButton", {
            Name = "TabBtn", Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = self._theme.card,
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            LayoutOrder = idx,
        }, self._side)
        corner(btn, 8)
        local ind = new("Frame", { Size = UDim2.fromOffset(3, 16), Position = UDim2.new(0, 0, 0.5, -8),
            BackgroundColor3 = self._theme.accent, BorderSizePixel = 0, Visible = false }, btn)
        corner(ind, 2)
        local ico = new("Frame", { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(14, 15),
            BackgroundColor3 = self._theme.sub, BorderSizePixel = 0, Rotation = 45 }, btn)
        corner(ico, 2)
        local lbl = new("TextLabel", {
            Text = tb._name, Font = Enum.Font.GothamMedium, TextSize = 12,
            TextColor3 = self._theme.sub, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -32, 1, 0),
        }, btn)

        btn.MouseButton1Click:Connect(function()
            for i, other in ipairs(self._tabs) do
                other._holder.Visible = (i == idx)
                other:SetActive(i == idx)
            end
        end)

        function tb:SetActive(active)
            btn.BackgroundTransparency = active and 0.15 or 1
            btn.BackgroundColor3 = self._win._theme.accent2
            ind.Visible = active
            ico.BackgroundColor3 = active and self._win._theme.text or self._win._theme.sub
            lbl.TextColor3 = active and self._win._theme.text or self._win._theme.sub
            lbl.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
        end

        function tb:ApplyTheme(t)
            ind.BackgroundColor3 = t.accent
            btn.BackgroundColor3 = t.accent2
            ico.BackgroundColor3 = (btn.BackgroundTransparency < 1) and t.text or t.sub
            lbl.TextColor3 = (btn.BackgroundTransparency < 1) and t.text or t.sub
            holder.ScrollBarImageColor3 = t.accent
        end

        function tb:AddSection(title)
            return Section.new(self, title)
        end

        function tb:Select() btn.MouseButton1Click:Fire() end

        table.insert(self._tabs, tb)
        if idx == 1 then tb:SetActive(true) end
        return tb
    end

    function self:SelectTab(tab)
        if tab then tab:Select() end
    end

    return self
end

function Section.new(tab, title)
    local self = setmetatable({ _tab = tab, _win = tab._win }, Section)
    local f = new("Frame", { Name = "Section", Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = #tab._holder:GetChildren() }, tab._holder)
    self.Frame = f
    local head = new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1 }, f)
    local hbar = new("Frame", { Size = UDim2.fromOffset(3, 14), Position = UDim2.fromOffset(0, 4),
        BackgroundColor3 = self._win._theme.accent, BorderSizePixel = 0 }, head)
    corner(hbar, 2)
    new("TextLabel", {
        Text = title or "", Font = Enum.Font.GothamBold, TextSize = 14,
        TextColor3 = self._win._theme.text, BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -12, 1, 0),
    }, head)
    local body = new("Frame", { Size = UDim2.new(1, 0, 0, 0), Position = UDim2.fromOffset(0, 26),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, f)
    self._body = body
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, body)
    self._count = 0
    return self
end

function Section:_card(height)
    self._count = self._count + 1
    local w = self._win
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, height or 44), BackgroundColor3 = w._theme.card,
        BackgroundTransparency = 0.05, BorderSizePixel = 0, LayoutOrder = self._count,
    }, self._body)
    corner(f, 9)
    stroke(f, w._theme.stroke, 1, 0.55)
    local accentFn = function(t) f.BackgroundColor3 = t.card end
    table.insert(w._accentFns, accentFn)
    return f
end

function Section:AddParagraph(o)
    o = o or {}
    local f = self:_card(0)
    f.AutomaticSize = Enum.AutomaticSize.Y
    local title = new("TextLabel", {
        Text = o.Title or "", Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = self._win._theme.text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 14),
    }, f)
    local desc = new("TextLabel", {
        Text = o.Content or "", Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = self._win._theme.sub, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -20, 0, 16),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, f)
    new("UIPadding", { PaddingBottom = UDim.new(0, 20) }, f)
    local el = mkElement(f, {})
    function el:SetDesc(txt) desc.Text = txt end
    function el:SetValue(txt) desc.Text = txt end
    return el
end

function Section:AddButton(o)
    o = o or {}
    local f = self:_card(44)
    new("TextLabel", {
        Text = o.Title or "Button", Font = Enum.Font.GothamMedium, TextSize = 12,
        TextColor3 = self._win._theme.text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0),
    }, f)
    if o.Description then
        f.Size = UDim2.new(1, 0, 0, 54)
        new("TextLabel", {
            Text = o.Description, Font = Enum.Font.GothamMedium, TextSize = 10,
            TextColor3 = self._win._theme.sub, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(10, 26), Size = UDim2.new(1, -34, 0, 18), TextWrapped = true,
        }, f)
    end
    new("TextLabel", {
        Text = ">", Font = Enum.Font.GothamBold, TextSize = 14,
        TextColor3 = self._win._theme.sub, BackgroundTransparency = 1,
        Position = UDim2.new(1, -26, 0, 0), Size = UDim2.fromOffset(18, 44),
    }, f)
    local btn = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, f)
    btn.MouseButton1Click:Connect(function() if o.Callback then pcall(o.Callback) end end)
    btn.MouseEnter:Connect(function() f.BackgroundColor3 = self._win._theme.hover end)
    btn.MouseLeave:Connect(function() f.BackgroundColor3 = self._win._theme.card end)
    return mkElement(f, {})
end

function Section:AddToggle(key, o)
    o = o or {}
    local f = self:_card(46)
    new("TextLabel", {
        Text = o.Title or key or "Toggle", Font = Enum.Font.GothamMedium, TextSize = 12,
        TextColor3 = self._win._theme.text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -70, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd,
    }, f)
    local pill = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(38, 20), BackgroundColor3 = self._win._theme.hover, BorderSizePixel = 0 }, f)
    corner(pill, 10)
    local knob = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.fromOffset(16, 16), BackgroundColor3 = self._win._theme.sub, BorderSizePixel = 0 }, pill)
    corner(knob, 8)
    local state = o.Default and true or false
    local cbs = {}
    local el = mkElement(f, {})
    local function apply(v, silent)
        state = v
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = UDim2.new(0, v and 20 or 2, 0.5, 0),
            BackgroundColor3 = v and self._win._theme.text or self._win._theme.sub,
        }):Play()
        TweenService:Create(pill, TweenInfo.new(0.15), {
            BackgroundColor3 = v and self._win._theme.accent or self._win._theme.hover,
        }):Play()
        if not silent then for _, cb in ipairs(cbs) do pcall(cb, v) end end
    end
    apply(state, true)
    table.insert(self._win._accentFns, function(t)
        if state then pill.BackgroundColor3 = t.accent end
    end)
    local btn = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, f)
    btn.MouseButton1Click:Connect(function() apply(not state) end)
    function el:OnChanged(cb) table.insert(cbs, cb); return el end
    function el:Set(v) apply(v) end
    function el:Get() return state end
    return el
end

function Section:AddInput(key, o)
    o = o or {}
    local f = self:_card(52)
    new("TextLabel", {
        Text = o.Title or key or "Input", Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = self._win._theme.sub, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 14),
    }, f)
    local box = new("TextBox", {
        Text = o.Default or "", PlaceholderText = o.Placeholder or "", PlaceholderColor3 = self._win._theme.sub,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = self._win._theme.text,
        BackgroundColor3 = self._win._theme.panel, BackgroundTransparency = 0.2, BorderSizePixel = 0,
        TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
        Position = UDim2.fromOffset(10, 21), Size = UDim2.new(1, -20, 0, 24),
    }, f)
    corner(box, 6)
    new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, box)
    local cbs = {}
    local el = mkElement(f, {})
    box.FocusLost:Connect(function()
        for _, cb in ipairs(cbs) do pcall(cb, box.Text) end
    end)
    box.FocusLost:Connect(function(enter) if enter then for _, cb in ipairs(cbs) do pcall(cb, box.Text) end end end)
    function el:OnChanged(cb) table.insert(cbs, cb); return el end
    function el:Set(v) box.Text = tostring(v) end
    function el:Get() return box.Text end
    return el
end

function Section:AddDropdown(key, o)
    o = o or {}
    local f = self:_card(46)
    new("TextLabel", {
        Text = o.Title or key or "Select", Font = Enum.Font.GothamMedium, TextSize = 12,
        TextColor3 = self._win._theme.text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -70, 1, 0),
    }, f)
    local val = new("TextLabel", {
        Text = tostring(o.Default or (o.Values and o.Values[1]) or ""), Font = Enum.Font.GothamBold, TextSize = 11,
        TextColor3 = self._win._theme.accent, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right,
        Position = UDim2.new(1, -54, 0, 0), Size = UDim2.fromOffset(44, 46),
    }, f)
    local cbs = {}
    local el = mkElement(f, {})
    local win = self._win
    local btn = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, f)
    btn.MouseButton1Click:Connect(function()
        local pop = new("Frame", {
            Size = UDim2.fromOffset(f.AbsoluteSize.X, math.min(#(o.Values or {}) * 30 + 8, 180)),
            Position = UDim2.fromOffset(f.AbsolutePosition.X - win.Root.AbsolutePosition.X,
                f.AbsolutePosition.Y - win.Root.AbsolutePosition.Y + f.AbsoluteSize.Y + 4),
            BackgroundColor3 = win._theme.panel, BorderSizePixel = 0, ZIndex = 60,
        }, win.Root)
        corner(pop, 8); stroke(pop, win._theme.accent, 1, 0.4)
        local catcher = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 59 }, win.Root)
        catcher.MouseButton1Click:Connect(function() pop:Destroy(); catcher:Destroy() end)
        local list = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pop)
        new("UIListLayout", { Padding = UDim.new(0, 0) }, list)
        for i, opt in ipairs(o.Values or {}) do
            local ob = new("TextButton", {
                Text = tostring(opt), Font = Enum.Font.GothamMedium, TextSize = 11,
                TextColor3 = win._theme.text, TextXAlignment = Enum.TextXAlignment.Left,
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = i,
            }, list)
            new("UIPadding", { PaddingLeft = UDim.new(0, 10) }, ob)
            ob.MouseButton1Click:Connect(function()
                val.Text = tostring(opt)
                pop:Destroy(); catcher:Destroy()
                for _, cb in ipairs(cbs) do pcall(cb, opt) end
            end)
        end
    end)
    function el:OnChanged(cb) table.insert(cbs, cb); return el end
    function el:Set(v) val.Text = tostring(v) end
    function el:Get() return val.Text end
    return el
end

return Lib
