return function(B)
    local U, E, C = B.Core.Util, B.Core.Env, B.Core.Config
    local A = { tab = "Utility", model = "openai/gpt-4o-mini" }

    function A:ask(prompt)
        local key = C:get("ai.key", "")
        if key == "" then
            B.UI.Notifier:push({ title = "AI", body = "Set an API key first.", priority = "alert" })
            return
        end
        task.spawn(function()
            local ok, res = pcall(function()
                return E.Http:RequestAsync({
                    Url = "https://openrouter.ai/api/v1/chat/completions",
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "application/json",
                        ["Authorization"] = "Bearer " .. key,
                    },
                    Body = E.Http:JSONEncode({
                        model = A.model,
                        messages = {
                            { role = "system", content = "You are Blunt, a terse Roblox scripting assistant. Answer in Luau." },
                            { role = "user", content = prompt },
                        },
                    }),
                })
            end)
            if not ok or not res.Success then
                B.UI.Notifier:push({ title = "AI", body = "Request failed.", priority = "alert" })
                return
            end
            local body = E.Http:JSONDecode(res.Body)
            local text = body.choices and body.choices[1]
                and body.choices[1].message and body.choices[1].message.content or "no reply"
            B.UI.Notifier:push({ title = "AI", body = text, priority = "value", duration = 10 })
        end)
    end

    function A.build(page)
        local W = B.UI.Widgets
        local s = W.section(page, "AI assistant", "OpenRouter. Key stored in config.json.")
        W.textbox(s, { name = "API key", flag = "ai.key", placeholder = "sk-or-..." })
        W.textbox(s, { name = "Prompt", flag = "ai.last", placeholder = "write a fly script" })
        W.button(s, { name = "Ask", callback = function() A:ask(C:get("ai.last", "")) end })
    end

    return A
end