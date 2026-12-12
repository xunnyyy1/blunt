return function(B)
    local U, E = B.Core.Util, B.Core.Env
    local M = { tab = "Movement", _on = false, _val = 32, _conn = nil }

    local function apply()
        local h = U.humanoid()
        if h and M._on then h.WalkSpeed = M._val end
    end

    function M:start()
        self._on = true
        if not self._conn then
            self._conn = E.RunService.Heartbeat:Connect(apply)
        end
        apply()
    end

    function M:stop()
        self._on = false
        if self._conn then self._conn:Disconnect(); self._conn = nil end
        local h = U.humanoid()
        if h then h.WalkSpeed = 16 end
    end

    function M.build(page)
        local W = B.UI.Widgets
        local s = W.section(page, "Speed")
        W.toggle(s, { name = "Enable", flag = "move.speed", callback = function(v)
            if v then M:start() else M:stop() end
        end })
        W.slider(s, { name = "Walk speed", flag = "move.speed.val", min = 16, max = 250, step = 1, default = 32,
            callback = function(v) M._val = v; apply() end })
        W.button(s, { name = "Apply once", callback = function()
            local h = U.humanoid(); if h then h.WalkSpeed = M._val end
        end })
    end

    return M
end