return function(B)
    local U = {}

    function U.pcall(fn, ...)
        local r = table.pack(pcall(fn, ...))
        if not r[1] then warn("[Blunt] " .. tostring(r[2])) end
        return table.unpack(r, 1, r.n)
    end

    function U.new(cls, props, parent)
        local o = Instance.new(cls)
        for k, v in pairs(props or {}) do
            if k ~= "Parent" then o[k] = v end
        end
        if parent then o.Parent = parent end
        return o
    end

    function U.tween(o, time, props, style, dir)
        local t = B.Core.Env.Tween:Create(o, TweenInfo.new(
            time or 0.2,
            style or Enum.EasingStyle.Quad,
            dir or Enum.EasingDirection.Out
        ), props)
        t:Play()
        return t
    end

    function U.corner(o, r)
        return U.new("UICorner", { CornerRadius = UDim.new(0, r or 12) }, o)
    end

    function U.stroke(o, c, th)
        return U.new("UIStroke", {
            Color = c or Color3.fromRGB(255, 255, 255),
            Thickness = th or 1,
            Transparency = 0.85,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, o)
    end

    function U.pad(o, n)
        return U.new("UIPadding", {
            PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n),
            PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n),
        }, o)
    end

    function U.list(o, pad, order)
        return U.new("UIListLayout", {
            Padding = UDim.new(0, pad or 6),
            SortOrder = order or Enum.SortOrder.LayoutOrder,
        }, o)
    end

    function U.destroy(o)
        if o then pcall(function() o:Destroy() end) end
    end

    function U.wrap(fn, label)
        return function(...)
            local ok, err = pcall(fn, ...)
            if not ok then warn("[Blunt:" .. tostring(label) .. "] " .. tostring(err)) end
        end
    end

    function U.throttle(fn, interval)
        local last = 0
        return function(...)
            local now = os.clock()
            if now - last < interval then return end
            last = now
            return fn(...)
        end
    end

    function U.retry(fn, tries, delay)
        for _ = 1, tries or 3 do
            local ok, res = pcall(fn)
            if ok then return res end
            task.wait(delay or 0.5)
        end
        return nil
    end

    function U.humanoid()
        local char = B.Core.Env.LP.Character
        return char and char:FindFirstChildOfClass("Humanoid")
    end

    function U.root()
        local char = B.Core.Env.LP.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    return U
end