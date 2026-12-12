return function(B)
    local U, E = B.Core.Util, B.Core.Env
    local M = { tab = "Combat", _on = false, _fov = 120, _smooth = 0.25 }

    local function best()
        local cam = workspace.CurrentCamera
        local center = cam.ViewportSize / 2
        local pick, bestD = nil, self and 1e9 or 1e9
        for _, p in ipairs(E.Players:GetPlayers()) do
            if p ~= E.LP and p.Character then
                local head = p.Character:FindFirstChild("Head")
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if head and hum and hum.Health > 0 then
                    local sp, on = cam:WorldToViewportPoint(head.Position)
                    if on then
                        local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if d < M._fov and d < bestD then
                            pick, bestD = head, d
                        end
                    end
                end
            end
        end
        return pick
    end

    function M:start()
        self._on = true
        self._conn = E.RunService.RenderStepped:Connect(function()
            if not E.Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
            local t = best()
            if not t then return end
            local cam = workspace.CurrentCamera
            local goal = CFrame.lookAt(cam.CFrame.Position, t.Position)
            cam.CFrame = cam.CFrame:Lerp(goal, M._smooth)
        end)
    end

    function M:stop()
        self._on = false
        if self._conn then self._conn:Disconnect(); self._conn = nil end
    end

    function M.build(page)
        local W = B.UI.Widgets
        local s = W.section(page, "Aimbot", "Hold right mouse to lock onto the nearest head in FOV.")
        W.toggle(s, { name = "Enable", flag = "combat.aim", callback = function(v)
            if v then M:start() else M:stop() end
        end })
        W.slider(s, { name = "FOV", flag = "combat.aim.fov", min = 20, max = 400, step = 5, default = 120,
            callback = function(v) M._fov = v end })
        W.slider(s, { name = "Smoothing", flag = "combat.aim.smooth", min = 0.05, max = 1, step = 0.05,
            decimals = 2, default = 0.25, callback = function(v) M._smooth = v end })
    end

    return M
end