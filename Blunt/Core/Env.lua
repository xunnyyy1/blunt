return function(B)
    local E = {}

    E.Services = setmetatable({}, {
        __index = function(t, k)
            local ok, svc = pcall(game.GetService, game, k)
            if not ok then return nil end
            rawset(t, k, svc)
            return svc
        end
    })

    E.Players    = E.Services.Players
    E.LP         = E.Players.LocalPlayer
    E.RunService = E.Services.RunService
    E.Tween      = E.Services.TweenService
    E.Input      = E.Services.UserInputService
    E.Http       = E.Services.HttpService
    E.Sound      = E.Services.SoundService
    E.Lighting   = E.Services.Lighting
    E.CoreGui    = E.Services.CoreGui
    E.Voice      = E.Services.VoiceChatService
    E.Virtual    = E.Services.VirtualUser

    E.caps = {}
    local genv = (getgenv and getgenv()) or _G
    for _, name in ipairs({ "gethui", "cloneref", "writefile", "readfile",
                            "isfile", "listfiles", "makefolder", "isfolder",
                            "identifyexecutor", "setclipboard", "hookfunction",
                            "getconnections" }) do
        E.caps[name] = type(genv[name]) == "function"
    end

    function E.cloneref(o)
        if E.caps.cloneref then return cloneref(o) end
        return o
    end

    function E.executor()
        if E.caps.identifyexecutor then
            local ok, n = pcall(identifyexecutor)
            if ok then return n end
        end
        return "unknown"
    end

    function E.guiHost()
        if E.caps.gethui then
            local ok, h = pcall(gethui)
            if ok and h then return h end
        end
        return E.CoreGui
    end

    function E.mount(inst)
        local ok = pcall(function() inst.Parent = E.guiHost() end)
        if not ok then inst.Parent = E.LP:WaitForChild("PlayerGui") end
        return inst
    end

    return E
end