return function(B)
    local Signal = {}
    Signal.__index = Signal

    function Signal.new()
        return setmetatable({ _h = {} }, Signal)
    end

    function Signal:Connect(fn)
        local c = { fn = fn, live = true }
        table.insert(self._h, c)
        return {
            Disconnect = function()
                c.live = false
                local i = table.find(self._h, c)
                if i then table.remove(self._h, i) end
            end
        }
    end

    function Signal:Fire(...)
        for _, c in ipairs(table.clone(self._h)) do
            if c.live then
                local ok, err = pcall(c.fn, ...)
                if not ok then warn("[Blunt] signal: " .. tostring(err)) end
            end
        end
    end

    function Signal:Clear()
        self._h = {}
    end

    return Signal
end