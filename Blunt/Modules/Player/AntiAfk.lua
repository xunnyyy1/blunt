return function(B)
    local U, E = B.Core.Util, B.Core.Env
    local M = { tab = "Player" }

    function M:start()
        self._conn = E.Input.WindowFocusReleased:Connect(function()
            E.Services.VirtualUser:CaptureController()
            E.Services.VirtualUser:ClickButton2(Vector2.zero)
        end)
        self._idle = E.LP.Idled:Connect(function()
            E.Services.VirtualUser:CaptureController()
            E.Services.VirtualUser:ClickButton2(Vector2.zero)
        end)
    end

    function M:stop()
        if self._conn then self._conn:Disconnect() end
        if self._idle then self._idle:Disconnect() end
    end

    function M.build(page)
        local W = B.UI.Widgets
        local s = W.section(page, "Anti-AFK", "Defeats the 20 minute idle kick.")
        W.toggle(s, { name = "Enable", flag = "player.antiafk", callback = function(v)
            if v then M:start() else M:stop() end
        end })
    end

    return M
end