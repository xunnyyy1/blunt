return function(B)
    local U, E = B.Core.Util, B.Core.Env
    local P = { dir = "Blunt/Integrations/Plugins", loaded = {} }

    function P:list()
        if not E.caps.listfiles then return {} end
        local ok, files = pcall(listfiles, self.dir)
        if not ok then return {} end
        return files
    end

    function P:load(file)
        local ok, src = pcall(readfile, file)
        if not ok then return end
        local chunk = loadstring(src, "@" .. file)
        if not chunk then
            B.UI.Notifier:push({ title = "Plugin", body = "Parse fail: " .. file, priority = "alert" })
            return
        end
        local ok2, err = pcall(chunk, B)
        if ok2 then
            table.insert(self.loaded, file)
            B.UI.Notifier:push({ title = "Plugin", body = "Loaded " .. file:match("[^/\\]+$"), priority = "value" })
        else
            B.UI.Notifier:push({ title = "Plugin", body = "Error: " .. tostring(err), priority = "alert" })
        end
    end

    function P:loadAll()
        for _, f in ipairs(self:list()) do
            if f:match("%.lua$") or f:match("%.iy$") then U.pcall(self.load, self, f) end
        end
    end

    return P
end