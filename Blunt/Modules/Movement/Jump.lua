return function(B)
    local U, E = B.Core.Util, B.Core.Env
    local M = { tab = "Movement", _on = false, _power = 80 }

    function M:apply()
        local h = U.humanoid()
        if not h then return end
        if self._on then
            h.UseJumpPower = true
            h.JumpPower = self._power
        else
            h.JumpPower = 50
        end
    end

    function M:start() self._on = true; self:apply() end
    function M:stop() self._on = false; self:apply() end

    function M.build(page)
        local W = B.UI.Widgets
        local s = W.section(page, "Jump")
        W.toggle(s, { name = "Enable", flag = "move.jump", callback = function(v)
            if v then M:start() else M:stop() end
        end })
        W.slider(s, { name = "Jump power", flag = "move.jump.power", min = 50, max = 300, step = 5, default = 80,
            callback = function(v) M._power = v; M:apply() end })
        W.toggle(s, { name = "Infinite jump", flag = "move.inf", callback = function(v)
            if v then
                M._ij = E.Input.JumpRequest:Connect(function()
                    local h = U.humanoid()
                    if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
                end)
            elseif M._ij then M._ij:Disconnect(); M._ij = nil end
        end })
    end

    return M
end