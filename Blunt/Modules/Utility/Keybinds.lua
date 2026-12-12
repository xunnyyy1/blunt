return function(B)
    local U, E = B.Core.Util, B.Core.Env
    local M = { tab = "Utility", _map = {} }

    function M:bind(key, fn)
        if not key then return end
        table.insert(self._map, { key = key, fn = fn })
    end

    function M:start()
        self._conn = E.Input.InputBegan:Connect(function(i, gp)
            if gp or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
            for _, b in ipairs(M._map) do
                if b.key == i.KeyCode then U.pcall(b.fn) end
            end
        end)
    end

    function M:stop()
        if self._conn then self._conn:Disconnect() end
    end

    function M.build(page)
        local W = B.UI.Widgets
        local s = W.section(page, "Keybinds", "Global binds. UI toggle is RightShift, palette is ;")
        W.keybind(s, { name = "Toggle UI", flag = "kb.ui",
            callback = function(k)
                if B.UI.Window then B.UI.Window._kb = k end
            end })
        W.keybind(s, { name = "Toggle speed", flag = "kb.speed", callback = function(k)
            if not k then return end
            M:bind(k, function()
                local mod = B.Modules.Speed
                if mod then if mod._on then mod:stop() else mod:start() end end
            end)
        end })
        W.button(s, { name = "Start bind listener", callback = function() M:start() end })
    end

    return M
end