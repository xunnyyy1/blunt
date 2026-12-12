return function(B)
    local C = { _v = {}, _sig = B.Core.Signal.new(), _dirty = false }

    function C:get(k, default)
        local v = self._v[k]
        if v == nil then return default end
        return v
    end

    function C:set(k, v)
        if self._v[k] == v then return end
        self._v[k] = v
        self._dirty = true
        self._sig:Fire(k, v)
    end

    function C:on(k, fn)
        return self._sig:Connect(function(key, v)
            if key == k then fn(v) end
        end)
    end

    function C:load()
        local data = B.Core.Storage.read("config.json", {})
        if type(data) == "table" then
            for k, v in pairs(data) do self._v[k] = v end
        end
        self._dirty = false
    end

    function C:flush()
        if not self._dirty then return end
        B.Core.Storage.write("config.json", self._v)
        self._dirty = false
    end

    function C:reset()
        self._v = {}
        self._dirty = true
        self:flush()
    end

    task.spawn(function()
        while B.Core.Config do
            task.wait(8)
            C:flush()
        end
    end)

    return C
end