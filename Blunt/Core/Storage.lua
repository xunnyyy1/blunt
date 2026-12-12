return function(B)
    local E = B.Core.Env
    local S = {}

    local function dir() return B.Base end

    local function ensure()
        if E.caps.makefolder and E.caps.isfolder and not isfolder(dir()) then
            pcall(makefolder, dir())
        end
    end

    function S.write(file, data)
        if not E.caps.writefile then return false end
        ensure()
        local ok, enc = pcall(function() return E.Http:JSONEncode(data) end)
        if not ok then return false end
        return pcall(writefile, dir() .. "/" .. file, enc)
    end

    function S.read(file, default)
        if not (E.caps.readfile and E.caps.isfile) then return default end
        local path = dir() .. "/" .. file
        if not isfile(path) then return default end
        local ok, raw = pcall(readfile, path)
        if not ok or not raw or raw == "" then return default end
        local ok2, dec = pcall(function() return E.Http:JSONDecode(raw) end)
        return ok2 and dec or default
    end

    function S.exists(file)
        return E.caps.isfile and isfile(dir() .. "/" .. file) or false
    end

    return S
end