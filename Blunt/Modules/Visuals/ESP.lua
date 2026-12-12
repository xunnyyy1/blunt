return function(B)
    local U, E = B.Core.Util, B.Core.Env
    local M = { tab = "Visuals", _on = false, _box = true, _names = true, _hl = {} }

    local function clear()
        for _, h in pairs(M._hl) do U.destroy(h) end
        M._hl = {}
    end

    local function apply(p)
        if not M._on then return end
        local char = p.Character
        if not char then return end
        if M._hl[p] then return end
        local h = Instance.new("Highlight")
        h.FillColor = p == E.LP and B.Core.Theme.ok or B.Core.Theme.danger
        h.FillTransparency = 0.6
        h.OutlineColor = Color3.new(1, 1, 1)
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Adornee = char
        h.Parent = B.gui or E.CoreGui
        M._hl[p] = h
    end

    function M:start()
        self._on = true
        for _, p in ipairs(E.Players:GetPlayers()) do
            if p ~= E.LP then U.pcall(apply, p) end
        end
        self._added = E.Players.PlayerAdded:Connect(function(p)
            p.CharacterAdded:Connect(function() task.wait(1); U.pcall(apply, p) end)
        end)
    end

    function M:stop()
        self._on = false
        if self._added then self._added:Disconnect() end
        clear()
    end

    function M.build(page)
        local W = B.UI.Widgets
        local s = W.section(page, "Player ESP", "Highlight-based, streams fine.")
        W.toggle(s, { name = "Enable", flag = "vis.esp", callback = function(v)
            if v then M:start() else M:stop() end
        end })
        W.slider(s, { name = "Fill transparency", flag = "vis.esp.alpha", min = 0, max = 0.95, step = 0.05,
            decimals = 2, default = 0.6, callback = function(v)
                for _, h in pairs(M._hl) do h.FillTransparency = v end
            end })
        W.button(s, { name = "Refresh", callback = function() clear(); if M._on then M:start() end end })
    end

    return M
end