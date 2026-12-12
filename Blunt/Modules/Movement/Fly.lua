return function(B)
    local U, E = B.Core.Util, B.Core.Env
    local M = { tab = "Movement", _on = false, _bv = nil, _bg = nil, _speed = 60 }

    function M:start()
        local root = U.root()
        if not root then return end
        self._on = true
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Velocity = Vector3.zero
        bv.Parent = root
        self._bv = bv
        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        bg.P = 3000
        bg.Parent = root
        self._bg = bg

        self._conn = E.RunService.RenderStepped:Connect(function()
            local cam = workspace.CurrentCamera
            local dir = Vector3.zero
            if not E.Input:GetFocusedTextBox() then
                if E.Input:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
                if E.Input:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
                if E.Input:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
                if E.Input:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
                if E.Input:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
                if E.Input:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
            end
            if dir.Magnitude > 0 then dir = dir.Unit end
            if self._bv then self._bv.Velocity = dir * self._speed end
            if self._bg then self._bg.CFrame = cam.CFrame end
        end)
    end

    function M:stop()
        self._on = false
        if self._conn then self._conn:Disconnect(); self._conn = nil end
        U.destroy(self._bv); U.destroy(self._bg)
        self._bv, self._bg = nil, nil
    end

    function M.build(page)
        local W = B.UI.Widgets
        local s = W.section(page, "Fly", "WASD + Space/Ctrl. Camera-relative.")
        W.toggle(s, { name = "Enable", flag = "move.fly", callback = function(v)
            if v then M:start() else M:stop() end
        end })
        W.slider(s, { name = "Speed", flag = "move.fly.speed", min = 20, max = 300, step = 5, default = 60,
            callback = function(v) M._speed = v end })
    end

    return M
end