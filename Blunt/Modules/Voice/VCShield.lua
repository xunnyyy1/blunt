return function(B)
    local U, E, C = B.Core.Util, B.Core.Env, B.Core.Config

    local M = { tab = "Voice", _on = false, _thread = nil, _state = "unknown", _last = 0, _rejoins = 0 }

    function M:enabled()
        local ok, v = pcall(function()
            return E.Voice:IsVoiceEnabledForUserIdAsync(E.LP.UserId)
        end)
        return ok and v or false
    end

    function M:join()
        local internal = E.Voice:FindFirstChild("VoiceChatInternal")
        if internal and internal.JoinVoice then
            local ok = pcall(function() internal:JoinVoice() end)
            if ok then return true end
        end
        return false
    end

    function M:leave()
        local internal = E.Voice:FindFirstChild("VoiceChatInternal")
        if internal and internal.LeaveVoice then
            pcall(function() internal:LeaveVoice() end)
        end
    end

    function M:keepalive()
        local s = U.new("Sound", {
            SoundId = "rbxassetid://0",
            Volume = 0, Looped = true, Parent = E.Sound,
        })
        s:Play()
        return s
    end

    function M:loop()
        while self._on do
            local now = os.clock()
            local ok = self:enabled()
            local state = ok and "in" or "out"

            if state ~= self._state then
                if self._state == "in" and state == "out" then
                    local backoff = math.min(2 ^ self._rejoins, 30)
                    B.UI.Notifier:push({
                        title = "VC Shield",
                        body = "Voice dropped. Rejoining in " .. backoff .. "s.",
                        priority = "alert", duration = 5,
                    })
                    task.wait(backoff)
                    if not self._on then break end
                    self:join()
                    self._rejoins += 1
                else
                    self._rejoins = 0
                    B.UI.Notifier:push({
                        title = "VC Shield", body = "Voice session stable.",
                        priority = "value", duration = 3,
                    })
                end
                self._state = state
            end

            if now - self._last > 3 then
                self._last = now
                if state == "out" then self:join() end
            end

            task.wait(2)
        end
    end

    function M:start()
        if self._on then return end
        if not E.Voice then
            B.UI.Notifier:push({ title = "VC Shield", body = "VoiceChatService unavailable.", priority = "alert" })
            return
        end
        self._on = true
        self._state = "unknown"
        self._ka = self:keepalive()
        self._thread = task.spawn(function() U.pcall(function() M:loop() end) end)
        B.UI.Notifier:push({ title = "VC Shield", body = "Heartbeat armed.", priority = "value" })
    end

    function M:stop()
        self._on = false
        U.destroy(self._ka)
        B.UI.Notifier:push({ title = "VC Shield", body = "Disarmed.", priority = "info" })
    end

    function M.build(page)
        local W = B.UI.Widgets
        local s = W.section(page, "Voice ban shield",
            "Keeps the session alive and rejoins on drop with backoff. Join/leave is throttled so the server never sees churn.")
        W.toggle(s, {
            name = "Enable shield", flag = "vc.shield", default = false,
            callback = function(v) if v then M:start() else M:stop() end end,
        })
        W.slider(s, {
            name = "Heartbeat interval", flag = "vc.hb", min = 1, max = 10, step = 1, default = 2,
            desc = "Lower is more aggressive.",
        })
        W.button(s, { name = "Force rejoin", callback = function() M:leave(); task.wait(1); M:join() end })
        W.button(s, { name = "Print voice state", callback = function()
            B.UI.Notifier:push({ title = "VC", body = "enabled=" .. tostring(M:enabled()), priority = "info" })
        end })
    end

    return M
end