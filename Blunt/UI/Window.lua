return function(B)
    local U, T, E, C = B.Core.Util, B.Core.Theme, B.Core.Env, B.Core.Config
    local Wd = { open = false, pages = {}, tabs = {} }

    local TABS = { "Movement", "Player", "Combat", "Visuals", "Troll", "Voice", "Utility", "Settings" }

    function Wd:mount()
        local sg = U.new("ScreenGui", {
            Name = "Blunt", ResetOnSpawn = false, IgnoreGuiInset = true,
            DisplayOrder = 5000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        })
        E.mount(sg)
        self.gui = sg

        local frame = U.new("Frame", {
            Name = "Main", Size = UDim2.new(0, 640, 0, 440),
            Position = UDim2.new(0.5, -320, 0.5, -220),
            BackgroundColor3 = T.bg, BorderSizePixel = 0, Visible = false,
        }, sg)
        B.Core.Glass.apply(frame, { tint = T.bg, transparency = 0.22, radius = 14, grain = 0.92 })
        B.InputTargets[frame] = true
        self.frame = frame

        local top = U.new("Frame", {
            Name = "Top",
            Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = T.surface,
            BackgroundTransparency = 0.35, BorderSizePixel = 0,
        }, frame)
        U.corner(top, 14)

        U.new("TextLabel", {
            Size = UDim2.new(0, 90, 1, 0), Position = UDim2.new(0, 16, 0, 0),
            BackgroundTransparency = 1, Font = T.fontBold, TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.text,
            Text = "Blunt",
        }, top)

        U.new("TextLabel", {
            Size = UDim2.new(0, 120, 1, 0), Position = UDim2.new(0, 62, 0, 0),
            BackgroundTransparency = 1, Font = T.font, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.dim,
            Text = "v" .. B.Version,
        }, top)

        local min = U.new("TextButton", {
            Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -66, 0, 8),
            BackgroundColor3 = T.raised, BorderSizePixel = 0, Font = T.fontBold,
            TextSize = 14, TextColor3 = T.dim, Text = "_",
        }, top)
        U.corner(min, 7)

        local close = U.new("TextButton", {
            Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -34, 0, 8),
            BackgroundColor3 = T.raised, BorderSizePixel = 0, Font = T.fontBold,
            TextSize = 14, TextColor3 = T.danger, Text = "x",
        }, top)
        U.corner(close, 7)

        local rail = U.new("Frame", {
            Size = UDim2.new(0, 138, 1, -56), Position = UDim2.new(0, 8, 0, 48),
            BackgroundColor3 = T.surface, BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
        }, frame)
        U.corner(rail, 10)
        U.pad(rail, 6)
        U.list(rail, 3)

        local body = U.new("ScrollingFrame", {
            Size = UDim2.new(1, -162, 1, -56), Position = UDim2.new(0, 154, 0, 48),
            BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 4, ScrollBarImageColor3 = T.line,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
        }, frame)
        U.pad(body, 4)
        self.body = body

        local buttons = {}
        local function select(name)
            for _, p in pairs(self.pages) do p.Visible = false end
            for n, b in pairs(buttons) do
                b.BackgroundTransparency = n == name and 0.75 or 1
                b.TextColor3 = n == name and T.accent or T.dim
            end
            if self.pages[name] then self.pages[name].Visible = true end
            C:set("ui.tab", name)
        end

        for _, name in ipairs(TABS) do
            local b = U.new("TextButton", {
                Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.accent,
                BackgroundTransparency = 1, BorderSizePixel = 0, Font = T.font,
                TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = T.dim, Text = "  " .. name,
            }, rail)
            U.corner(b, 7)
            buttons[name] = b

            local page = U.new("ScrollingFrame", {
                Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
                BorderSizePixel = 0, Visible = false,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollBarThickness = 0,
            }, body)
            U.list(page, 8)
            self.pages[name] = page
            table.insert(self.tabs, name)

            b.MouseButton1Click:Connect(function() select(name) end)
        end

        local dragging, startPos, startMouse
        top.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                startPos = frame.Position
                startMouse = i.Position
            end
        end)
        E.Input.InputChanged:Connect(function(i)
            if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
                local d = i.Position - startMouse
                frame.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + d.X,
                    startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
        E.Input.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
        end)

        min.MouseButton1Click:Connect(function() self:toggle(false) end)
        close.MouseButton1Click:Connect(function() self:toggle(false) end)

        for _, mod in pairs(B.Modules) do
            if type(mod) == "table" and mod.tab and self.pages[mod.tab] and mod.build then
                U.pcall(mod.build, self.pages[mod.tab])
            end
        end

        self:buildSettings()
        self.select = select
        self:registerCommands()
        if B.UI.CommandBar then B.UI.CommandBar:attach(self) end
        select(C:get("ui.tab", "Movement"))

        E.Input.InputBegan:Connect(function(i, gp)
            if gp then return end
            if i.KeyCode == Enum.KeyCode.RightShift then self:toggle() end
        end)
    end
    
    function Wd:registerCommands()
        local P = B.UI.Palette
        if not P then return end
        for _, name in ipairs(TABS) do
            P:register("go " .. name:lower(), "open " .. name, function() self.select(name) end)
        end
        P:register("save", "flush config to disk", function() C:flush() end)
        P:register("rejoin voice", "force a VC rejoin", function()
            local v = B.Modules.VCShield
            if v then v:leave(); task.wait(1); v:join() end
        end)
        P:register("unload", "close Blunt", function() B.Unload() end)
    end

    function Wd:buildSettings()
        local W = B.UI.Widgets
        local page = self.pages.Settings
        if not page or not W then return end
        local s = W.section(page, "Appearance")
        W.toggle(s, { name = "Interface sounds", flag = "ui.sfx", default = true })
        W.toggle(s, { name = "Stream proof", flag = "ui.streamproof", default = false,
            callback = function(v) self.gui.DisplayOrder = v and 99999 or 5000 end })

        local d = W.section(page, "Data")
        W.button(d, { name = "Save config", callback = function() C:flush() end })
        W.button(d, { name = "Reset config", danger = true, callback = function()
            C:reset()
            B.UI.Notifier:push({ title = "Config", body = "Reset. Rejoin to apply.", priority = "alert" })
        end })
        W.button(d, { name = "Unload Blunt", danger = true, callback = function() B.Unload() end })
    end

    function Wd:toggle(force)
        self.open = force ~= nil and force or not self.open
        self.frame.Visible = self.open
        if self.open then
            B.Core.Glass.push(16)
            self.frame.Size = UDim2.new(0, 620, 0, 420)
            U.tween(self.frame, 0.16, { Size = UDim2.new(0, 640, 0, 440) })
        else
            B.Core.Glass.pop()
        end
    end

    function Wd:destroy() U.destroy(self.gui) end

    return Wd
end