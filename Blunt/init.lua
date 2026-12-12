--[[
    Blunt · v1.0.0 · remote entrypoint
]]

local ENV = (getgenv and getgenv()) or _G

if ENV.Blunt and type(ENV.Blunt) == "table" and ENV.Blunt.Unload then
    pcall(ENV.Blunt.Unload)
end

local USER, REPO, BRANCH = "xunnyyy1", "blunt", "main"

local RAW = ("https://raw.githubusercontent.com/%s/%s/%s/Blunt/")
    :format(USER, REPO, BRANCH)

local CDN = ("https://cdn.jsdelivr.net/gh/%s/%s@%s/Blunt/")
    :format(USER, REPO, BRANCH)

local B = {
    Name = "Blunt", Version = "1.0.0", Build = "release",
    Base = "Blunt",
    Core = {}, UI = {}, Modules = {}, Integrations = {},
    cleanups = {}, InputTargets = {}, cache = {},
}
ENV.Blunt = B

local function localRead(rel)
    if not (isfile and readfile) then return nil end
    local p = B.Base .. "/" .. rel
    if not isfile(p) then return nil end
    local ok, src = pcall(readfile, p)
    return ok and src or nil
end

local function fetch(url)
    local ok, body = pcall(function() return game:HttpGet(url, true) end)
    if ok and type(body) == "string" and #body > 0
        and not body:find("^404:") and not body:find("^<html") then
        return body
    end
    return nil
end

local function remoteRead(rel)
    local bust = "?t=" .. tostring(os.time())
    local src = fetch(RAW .. rel .. bust) or fetch(CDN .. rel)
    if src then B.cache[rel] = src end
    return src
end

function B.source(rel)
    if B.cache[rel] then return B.cache[rel] end
    return remoteRead(rel) or localRead(rel)
end

function B.require(rel)
    local src = B.source(rel)
    if not src then
        warn("[Blunt] could not resolve " .. rel)
        return nil
    end
    local chunk, err = loadstring(src, "@Blunt/" .. rel)
    if not chunk then
        warn("[Blunt] parse error " .. rel .. ": " .. tostring(err))
        return nil
    end
    local ok, fnOrMod = pcall(chunk)
    if not ok then
        warn("[Blunt] runtime error " .. rel .. ": " .. tostring(fnOrMod))
        return nil
    end
    if type(fnOrMod) == "function" then
        local ok2, mod = pcall(fnOrMod, B)
        if not ok2 then
            warn("[Blunt] module error " .. rel .. ": " .. tostring(mod))
            return nil
        end
        return mod
    end
    return fnOrMod
end

function B.onUnload(fn) table.insert(B.cleanups, fn) end

function B.Unload()
    for i = #B.cleanups, 1, -1 do pcall(B.cleanups[i]) end
    if B.Core.Config then pcall(function() B.Core.Config:flush() end) end
    if B.Core.Glass then pcall(function() B.Core.Glass.destroy() end) end
    if B.UI.Notifier then pcall(function() B.UI.Notifier:destroy() end) end
    if ENV.Blunt == B then ENV.Blunt = nil end
end

local MANIFEST = {
    { "Core", "Env.lua" },
    { "Core", "Util.lua" },
    { "Core", "Signal.lua" },
    { "Core", "Storage.lua" },
    { "Core", "Config.lua" },
    { "Core", "Theme.lua" },
    { "Core", "Glass.lua" },

    { "UI", "Notifier.lua" },
    { "UI", "Widgets.lua" },
    { "UI", "Window.lua" },
    { "UI", "Palette.lua" },
    { "UI", "CommandBar.lua" },

    { "Modules", "Voice/VCShield.lua" },
    { "Modules", "Movement/Speed.lua" },
    { "Modules", "Movement/Fly.lua" },
    { "Modules", "Movement/Jump.lua" },
    { "Modules", "Player/AntiAfk.lua" },
    { "Modules", "Player/Teleport.lua" },
    { "Modules", "Visuals/ESP.lua" },
    { "Modules", "Combat/Aimbot.lua" },
    { "Modules", "Troll/Reanimate.lua" },
    { "Modules", "Utility/Keybinds.lua" },

    { "Integrations", "PluginLoader.lua" },
    { "Integrations", "AI.lua" },
}

local function prefetch()
    local done = 0
    local total = #MANIFEST
    for _, entry in ipairs(MANIFEST) do
        task.spawn(function()
            remoteRead(entry[1] .. "/" .. entry[2])
            done += 1
        end)
    end
    local deadline = os.clock() + 20
    while done < total and os.clock() < deadline do
        task.wait(0.05)
    end
end

task.spawn(function()
    prefetch()

    for _, entry in ipairs(MANIFEST) do
        local slot, file = entry[1], entry[2]
        local name = file:match("([%w_]+)%.lua$")
        local mod = B.require(slot .. "/" .. file)
        if mod ~= nil then B[slot][name] = mod end
    end

    if B.Core.Config then B.Core.Config:load() end
    if B.UI.Window then B.UI.Window:mount() end
    if B.UI.Palette then B.UI.Palette:mount() end
    if B.Integrations.PluginLoader then B.Integrations.PluginLoader:loadAll() end

    if B.UI.Notifier then
        B.UI.Notifier:push({
            title = "Blunt", body = "v" .. B.Version .. " loaded",
            priority = "value", duration = 3,
        })
    end

    B.ready = true
end)
