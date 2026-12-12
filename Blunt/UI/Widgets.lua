return function(B)
    local U, T, C = B.Core.Util, B.Core.Theme, B.Core.Config
    local W = {}

    local function card(parent, h)
        local c = U.new("Frame", {
            Size = UDim2.new(1, 0, 0, h or 38),
            BackgroundColor3 = T.raised, BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, parent)
        B.Core.Glass.apply(c, { tint = T.raised, transparency = 0.55, grain = 0.9 })
        U.pad(c, 10)
        B.InputTargets[c] = true
        local hover = U.new("Frame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = T.accent,
            BackgroundTransparency = 1, BorderSizePixel = 0,
        }, c)
        U.corner(hover, 9)
        c.MouseEnter:Connect(function() U.tween(hover, 0.14, { BackgroundTransparency = 0.92 }) end)
        c.MouseLeave:Connect(function() U.tween(hover, 0.14, { BackgroundTransparency = 1 }) end)
        return c
    end

    local function label(c, name, desc)
        U.new("TextLabel", {
            Size = UDim2.new(1, -74, 0, 16), Position = UDim2.new(0, 0, 0, desc and 0 or 3),
            BackgroundTransparency = 1, Font = T.font, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.text, Text = name,
        }, c)
        if desc then
            U.new("TextLabel", {
                Size = UDim2.new(1, -74, 0, 12), Position = UDim2.new(0, 0, 0, 17),
                BackgroundTransparency = 1, Font = T.font, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = T.dim,
                TextTransparency = 0.25, Text = desc,
            }, c)
        end
    end

    function W.section(parent, title, desc)
        local box = U.new("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
        }, parent)
        U.list(box, 6)
        U.new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
            Font = T.fontBold, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = T.accent, Text = title,
        }, box)
        if desc then
            U.new("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1, Font = T.font, TextSize = 11,
                TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = T.dim, TextTransparency = 0.3, Text = desc,
            }, box)
        end
        local body = U.new("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
        }, box)
        U.list(body, 5)
        return body
    end

    function W.toggle(parent, o)
        local c = card(parent, 40)
        label(c, o.name, o.desc)
        local pill = U.new("Frame", {
            Size = UDim2.new(0, 38, 0, 21), Position = UDim2.new(1, -38, 0.5, -10),
            BackgroundColor3 = T.line, BorderSizePixel = 0,
        }, c)
        U.corner(pill, 11)
        local knob = U.new("Frame", {
            Size = UDim2.new(0, 15, 0, 15), Position = UDim2.new(0, 3, 0.5, -7),
            BackgroundColor3 = T.text, BorderSizePixel = 0,
        }, pill)
        U.corner(knob, 8)
        local hit = U.new("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, c)

        local api = { value = false }
        local function paint(v, silent)
            api.value = v
            U.tween(pill, 0.16, { BackgroundColor3 = v and T.accent or T.line })
            U.tween(knob, 0.16, {
                Position = v and UDim2.new(1, -18, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
            })
            if o.flag then C:set(o.flag, v) end
            if not silent and o.callback then U.pcall(o.callback, v) end
        end
        hit.MouseButton1Click:Connect(function() paint(not api.value) end)
        api.set = function(v) paint(v, true) end
        api.get = function() return api.value end
        paint((o.flag and C:get(o.flag, o.default) or o.default) == true, true)
        api.destroy = function() U.destroy(c) end
        return api
    end

    function W.slider(parent, o)
        local c = card(parent, 48)
        label(c, o.name, o.desc)
        local readout = U.new("TextLabel", {
            Size = UDim2.new(0, 54, 0, 14), Position = UDim2.new(1, -54, 0, 1),
            BackgroundTransparency = 1, Font = T.fontBold, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = T.accent, Text = "",
        }, c)
        local track = U.new("Frame", {
            Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 1, -8),
            BackgroundColor3 = T.line, BorderSizePixel = 0,
        }, c)
        U.corner(track, 2)
        local fill = U.new("Frame", {
            Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = T.accent, BorderSizePixel = 0,
        }, track)
        U.corner(fill, 2)
        local knob = U.new("Frame", {
            Size = UDim2.new(0, 11, 0, 11), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
        }, track)
        U.corner(knob, 6)
        local grab = U.new("TextButton", {
            Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 0.5, -8),
            BackgroundTransparency = 1, Text = "",
        }, track)

        local api = { value = o.default or o.min or 0 }
        local min, max = o.min or 0, o.max or 100
        local step, dec = o.step or 1, o.decimals or 0

        local function quant(v)
            v = math.clamp(v, min, max)
            if step > 0 then v = math.floor((v - min) / step + 0.5) * step + min end
            return math.clamp(v, min, max)
        end

        local function paint(v, silent)
            api.value = quant(v)
            local a = (api.value - min) / math.max(max - min, 1e-6)
            fill.Size = UDim2.new(a, 0, 1, 0)
            knob.Position = UDim2.new(a, 0, 0.5, 0)
            readout.Text = string.format("%." .. dec .. "f", api.value)
            if o.flag then C:set(o.flag, api.value) end
            if not silent and o.callback then U.pcall(o.callback, api.value) end
        end

        local dragging = false
        grab.MouseButton1Down:Connect(function()
            dragging = true
            paint(min + ((B.Core.Env.Input:GetMouseLocation().X - track.AbsolutePosition.X)
                / math.max(track.AbsoluteSize.X, 1)) * (max - min), false)
        end)
        local mc = B.Core.Env.Input.InputChanged:Connect(function(i)
            if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
                paint(min + ((i.Position.X - track.AbsolutePosition.X)
                    / math.max(track.AbsoluteSize.X, 1)) * (max - min), false)
            end
        end)
        local me = B.Core.Env.Input.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
        end)

        api.set = function(v) paint(v, true) end
        api.get = function() return api.value end
        paint(o.flag and C:get(o.flag, o.default) or o.default or min, true)
        api.destroy = function()
            mc:Disconnect(); me:Disconnect(); U.destroy(c)
        end
        return api
    end

    function W.dropdown(parent, o)
        local c = card(parent, 38)
        label(c, o.name, o.desc)
        local chev = U.new("TextLabel", {
            Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(1, -16, 0.5, -8),
            BackgroundTransparency = 1, Font = T.fontBold, TextSize = 12,
            TextColor3 = T.dim, Text = "v",
        }, c)
        local hit = U.new("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, c)
        local list = U.new("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = T.surface, BorderSizePixel = 0, Visible = false,
        }, c)
        U.corner(list, 8)
        U.pad(list, 4)
        U.list(list, 2)

        local api = { value = nil, open = false }
        local rows = {}

        local function render()
            for _, r in ipairs(rows) do U.destroy(r) end
            rows = {}
            for _, opt in ipairs(o.options or {}) do
                local sel = api.value == opt
                local row = U.new("TextButton", {
                    Size = UDim2.new(1, 0, 0, 24),
                    BackgroundColor3 = sel and T.accent or T.raised,
                    BackgroundTransparency = sel and 0.15 or 1, BorderSizePixel = 0,
                    Font = T.font, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = sel and Color3.new(1, 1, 1) or T.text, Text = "  " .. tostring(opt),
                }, list)
                U.corner(row, 6)
                row.MouseButton1Click:Connect(function()
                    api.value = opt
                    if o.flag then C:set(o.flag, opt) end
                    if o.callback then U.pcall(o.callback, opt) end
                    render(); api.close()
                end)
                table.insert(rows, row)
            end
        end

        function api.close() api.open = false; list.Visible = false; U.tween(chev, 0.15, { Rotation = 0 }) end
        function api.openList() api.open = true; render(); list.Visible = true; U.tween(chev, 0.15, { Rotation = 180 }) end
        hit.MouseButton1Click:Connect(function() if api.open then api.close() else api.openList() end end)
        api.set = function(v) api.value = v; if o.flag then C:set(o.flag, v) end; if api.open then render() end end
        api.get = function() return api.value end
        api.refresh = function(opts) o.options = opts; render() end
        api.value = o.flag and C:get(o.flag, o.default) or o.default
        render()
        api.destroy = function() U.destroy(c) end
        return api
    end

    function W.keybind(parent, o)
        local c = card(parent, 38)
        label(c, o.name, o.desc)
        local btn = U.new("TextButton", {
            Size = UDim2.new(0, 74, 0, 22), Position = UDim2.new(1, -74, 0.5, -11),
            BackgroundColor3 = T.raised, BorderSizePixel = 0, Font = T.fontBold,
            TextSize = 11, TextColor3 = T.dim, Text = "-",
        }, c)
        U.corner(btn, 6)
        U.stroke(btn, T.line, 1)

        local api = { key = nil, listening = false }
        local conn
        local function paint()
            btn.Text = api.listening and "..." or (api.key and api.key.Name or "-")
            btn.TextColor3 = api.key and T.accent or T.dim
        end
        local function stop()
            api.listening = false
            if conn then conn:Disconnect(); conn = nil end
            paint()
        end
        btn.MouseButton1Click:Connect(function()
            if api.listening then stop(); return end
            api.listening = true; paint()
            conn = B.Core.Env.Input.InputBegan:Connect(function(i, gp)
                if gp or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
                api.key = i.KeyCode == Enum.KeyCode.Backspace and nil or i.KeyCode
                if o.flag then C:set(o.flag, api.key and api.key.Name or "") end
                if o.callback then U.pcall(o.callback, api.key) end
                stop()
            end)
        end)
        api.set = function(n) api.key = n and Enum.KeyCode[n] or nil; paint() end
        api.get = function() return api.key end
        local saved = o.flag and C:get(o.flag, "")
        if saved and saved ~= "" then api.key = Enum.KeyCode[saved] end
        paint()
        api.destroy = function() stop(); U.destroy(c) end
        return api
    end

    function W.textbox(parent, o)
        local c = card(parent, 38)
        label(c, o.name, o.desc)
        local box = U.new("TextBox", {
            Size = UDim2.new(0, 96, 0, 22), Position = UDim2.new(1, -96, 0.5, -11),
            BackgroundColor3 = T.raised, BorderSizePixel = 0, Font = T.font,
            TextSize = 11, TextColor3 = T.text, PlaceholderText = o.placeholder or "",
            PlaceholderColor3 = T.dim, Text = "", ClearTextOnFocus = false,
        }, c)
        U.corner(box, 6)
        U.stroke(box, T.line, 1)
        U.pad(box, 4)
        box.FocusLost:Connect(function(enter)
            if o.flag then C:set(o.flag, box.Text) end
            if o.callback then U.pcall(o.callback, box.Text, enter) end
        end)
        local api = {}
        api.set = function(v) box.Text = tostring(v or "") end
        api.get = function() return box.Text end
        if o.flag then api.set(C:get(o.flag, o.default or "")) end
        api.destroy = function() U.destroy(c) end
        return api
    end

    function W.button(parent, o)
        local c = U.new("TextButton", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = o.danger and T.danger or T.accent,
            BackgroundTransparency = 0.85, BorderSizePixel = 0, Font = T.fontBold,
            TextSize = 12, TextColor3 = o.danger and T.danger or T.accent, Text = o.name,
        }, parent)
        U.corner(c, 8)
        B.InputTargets[c] = true
        c.MouseEnter:Connect(function() U.tween(c, 0.14, { BackgroundTransparency = 0.7 }) end)
        c.MouseLeave:Connect(function() U.tween(c, 0.14, { BackgroundTransparency = 0.85 }) end)
        c.MouseButton1Click:Connect(function() if o.callback then U.pcall(o.callback) end end)
        local api = {}
        api.set = function(t) c.Text = t end
        api.destroy = function() U.destroy(c) end
        return api
    end

    function W.divider(parent)
        U.new("Frame", {
            Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.line,
            BackgroundTransparency = 0.4, BorderSizePixel = 0,
        }, parent)
    end

    return W
end