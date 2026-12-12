return function(B)
    local U, E = B.Core.Util, B.Core.Env
    local M = { tab = "Troll" }

    function M:run()
        local char = E.LP.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        if hum.RigType ~= Enum.HumanoidRigType.R6 then
            B.UI.Notifier:push({ title = "Reanimate", body = "R6 only.", priority = "alert" })
            return
        end

        local root = char:FindFirstChild("HumanoidRootPart")
        if root then root.Anchored = true end

        for _, j in ipairs(char:GetDescendants()) do
            if j:IsA("Motor6D") then j:Destroy() end
        end

        local torso = char:FindFirstChild("Torso")
        local function joint(name, p0, p1, c0, c1)
            local m = Instance.new("Motor6D")
            m.Name = name
            m.Part0, m.Part1 = p0, p1
            m.C0, m.C1 = c0, c1
            m.Parent = p0
            return m
        end

        if torso then
            joint("Neck", torso, char:FindFirstChild("Head") or torso,
                CFrame.new(0, 1, 0), CFrame.new(0, -0.5, 0))
            joint("Right Shoulder", torso, char:FindFirstChild("Right Arm") or torso,
                CFrame.new(1, 0.5, 0), CFrame.new(-0.5, 0.5, 0))
            joint("Left Shoulder", torso, char:FindFirstChild("Left Arm") or torso,
                CFrame.new(-1, 0.5, 0), CFrame.new(0.5, 0.5, 0))
            joint("Right Hip", torso, char:FindFirstChild("Right Leg") or torso,
                CFrame.new(1, -1, 0), CFrame.new(0.5, 1, 0))
            joint("Left Hip", torso, char:FindFirstChild("Left Leg") or torso,
                CFrame.new(-1, -1, 0), CFrame.new(-0.5, 1, 0))
            joint("RootJoint", root or torso, torso,
                CFrame.new(0, 0, 0), CFrame.new(0, 0, 0))
        end

        local animator = hum:FindFirstChildOfClass("Animator")
            or U.new("Animator", {}, hum)
        animator:Destroy()
        animator = U.new("Animator", {}, hum)

        local animate = char:FindFirstChild("Animate")
        if animate then animate:Destroy() end
        local fresh = E.LP:FindFirstChild("PlayerScripts")
            and E.LP.PlayerScripts:FindFirstChild("Animate")
        if fresh then
            local copy = fresh:Clone()
            copy.Parent = char
        end

        task.wait(0.15)
        if root then root.Anchored = false end
        B.UI.Notifier:push({ title = "Reanimate", body = "Joints rebuilt.", priority = "value" })
    end

    function M.build(page)
        local W = B.UI.Widgets
        local s = W.section(page, "Reanimate", "Rebuilds Motor6D rig and restarts the animate script.")
        W.button(s, { name = "Reanimate now", callback = function() M:run() end })
        W.button(s, { name = "Reanimate on respawn", callback = function()
            M._resp = E.LP.CharacterAdded:Connect(function() task.wait(2); M:run() end)
            B.UI.Notifier:push({ title = "Reanimate", body = "Queued on respawn.", priority = "info" })
        end })
        W.button(s, { name = "Stop on-respawn", danger = true, callback = function()
            if M._resp then M._resp:Disconnect(); M._resp = nil end
        end })
    end

    return M
end