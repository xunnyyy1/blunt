return function(B)
    local U, E = B.Core.Util, B.Core.Env
    local M = { tab = "Player" }

    function M:go(cf)
        local root = U.root()
        if root then root.CFrame = cf end
    end

    function M.build(page)
        local W = B.UI.Widgets
        local s = W.section(page, "Teleport")
        local dd
        dd = W.dropdown(s, {
            name = "Target player", options = {},
            callback = function(name)
                local p = E.Players:FindFirstChild(name)
                local root = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if root then M:go(root.CFrame * CFrame.new(0, 0, 4)) end
            end,
        })
        local function refresh()
            local names = {}
            for _, p in ipairs(E.Players:GetPlayers()) do
                if p ~= E.LP then table.insert(names, p.Name) end
            end
            dd.refresh(names)
        end
        refresh()
        E.Players.PlayerAdded:Connect(refresh)
        E.Players.PlayerRemoving:Connect(refresh)

        W.textbox(s, { name = "Coords", placeholder = "x,y,z", callback = function(t)
            local x, y, z = t:match("([-%d%.]+),([-%d%.]+),([-%d%.]+)")
            if x then M:go(CFrame.new(tonumber(x), tonumber(y), tonumber(z))) end
        end })
        W.button(s, { name = "Copy my position", callback = function()
            local root = U.root()
            if root and E.caps.setclipboard then
                local p = root.Position
                setclipboard(string.format("%.1f,%.1f,%.1f", p.X, p.Y, p.Z))
                B.UI.Notifier:push({ title = "Teleport", body = "Copied.", priority = "info" })
            end
        end })
    end

    return M
end