return function(B)
    local U, E, T = B.Core.Util, B.Core.Env, B.Core.Theme
    local GRAIN = "rbxassetid://1316045217"
    local G = { _blur = nil, _depth = 0 }

    function G.push(intensity)
        if not G._blur then
            G._blur = U.new("BlurEffect", { Size = 0, Parent = E.Lighting })
        end
        G._depth += 1
        U.tween(G._blur, 0.25, { Size = intensity or 14 })
    end

    function G.pop()
        G._depth = math.max(G._depth - 1, 0)
        if G._depth == 0 and G._blur then
            local b = G._blur
            U.tween(b, 0.25, { Size = 0 })
            task.delay(0.35, function()
                if G._depth == 0 then U.destroy(b); G._blur = nil end
            end)
        end
    end

    function G.apply(frame, o)
        o = o or {}
        frame.BackgroundColor3 = o.tint or T.surface
        frame.BackgroundTransparency = o.transparency or 0.34
        U.corner(frame, o.radius or T.radius)
        frame.ClipsDescendants = true

        local sheen = U.new("Frame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, frame)
        U.new("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.82),
                NumberSequenceKeypoint.new(0.45, 1),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, sheen)

        local grain = U.new("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = GRAIN,
            ImageTransparency = o.grain or 0.86,
            ScaleType = Enum.ScaleType.Tile,
            TileSize = UDim2.new(0, 96, 0, 96),
        }, frame)

        local edge = U.new("UIStroke", {
            Color = Color3.fromRGB(255, 255, 255),
            Thickness = 1,
            Transparency = o.edge or 0.9,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, frame)

        return { sheen = sheen, grain = grain, edge = edge }
    end

    function G.destroy()
        U.destroy(G._blur)
        G._blur = nil
        G._depth = 0
    end

    return G
end