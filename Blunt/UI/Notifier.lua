return function(B)
    local U, T, E = B.Core.Util, B.Core.Theme, B.Core.Env

    local N = { _q = {}, _live = 0, _max = 4, _seq = 0 }
    local PRIO = { critical = 4, alert = 3, value = 2, info = 1 }
    local ACCENT = { critical = T.danger, alert = T.warn, value = T.accent, info = T.line }

    function N:ensure()
        if self._gui then return end
        local sg = U.new("ScreenGui", {
            Name = "BluntNotify", ResetOnSpawn = false,
            IgnoreGuiInset = true, DisplayOrder = 9999,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        })
        E.mount(sg)
        local stack = U.new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14),
            Size = UDim2.new(0, 340, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
        }, sg)
        U.list(stack, 8)
        stack.UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        self._gui, self._stack = sg, stack
    end

    local function drain(self)
        table.sort(self._q, function(a, b)
            if a.p ~= b.p then return a.p > b.p end
            return a.seq < b.seq
        end)
        while self._live < self._max and #self._q > 0 do
            local job = table.remove(self._q, 1)
            self._live += 1
            task.spawn(function()
                U.pcall(job.run)
                self._live -= 1
                drain(self)
            end)
        end
    end

    function N:push(o)
        self:ensure()
        self._seq += 1
        local p = PRIO[o.priority or "info"] or 1
        local life = o.duration or ({ 3, 4, 5, 7 })[p] or 4
        table.insert(self._q, {
            p = p, seq = self._seq,
            run = function()
                local card = U.new("Frame", {
                    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = T.surface, BackgroundTransparency = 1,
                    ClipsDescendants = true,
                }, self._stack)
                U.corner(card, T.radius)
                U.stroke(card, ACCENT[o.priority or "info"], 1)
                U.pad(card, 12)
                B.InputTargets[card] = true

                local col = U.new("Frame", {
                    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                }, card)
                U.list(col, 3)

                U.new("TextLabel", {
                    Size = UDim2.new(1, -18, 0, 16), BackgroundTransparency = 1,
                    Font = T.fontBold, TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = ACCENT[o.priority or "info"],
                    Text = tostring(o.title or "Blunt"),
                }, col)

                if o.body then
                    U.new("TextLabel", {
                        Size = UDim2.new(1, -18, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1, Font = T.font, TextSize = 12,
                        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
                        TextColor3 = T.text, TextTransparency = 0.15,
                        Text = tostring(o.body),
                    }, col)
                end

                local x = U.new("TextButton", {
                    Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(1, -4, 0, -4),
                    BackgroundTransparency = 1, Font = T.fontBold, TextSize = 13,
                    TextColor3 = T.dim, Text = "x",
                }, card)

                U.tween(card, 0.22, { BackgroundTransparency = 0.08 })
                B.Core.Theme.sfx = B.Core.Theme.sfx

                local closed = false
                local function close()
                    if closed then return end
                    closed = true
                    U.tween(card, 0.18, {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 0, card.AbsoluteSize.Y),
                    })
                    task.delay(0.18, function() U.destroy(card) end)
                end
                x.MouseButton1Click:Connect(close)
                task.delay(life, close)
            end
        })
        drain(self)
    end

    function N:destroy()
        U.destroy(self._gui)
        self._gui, self._stack, self._q = nil, nil, {}
    end

    return N
end