return function(B)
    local U, T, E = B.Core.Util, B.Core.Theme, B.Core.Env
    local P = { cmds = {}, open = false }

    function P:register(name, desc, fn)
        table.insert(self.cmds, { name = name, desc = desc, fn = fn })
    end

    function P:mount()
        local sg = U.new("ScreenGui", {
            Name = "BluntPalette", ResetOnSpawn = false, IgnoreGuiInset = true,
            DisplayOrder = 6000,
        })
        E.mount(sg)
        local box = U.new("Frame", {
            Size = UDim2.new(0, 460, 0, 300), Position = UDim2.new(0.5, -230, 0.2, 0),
            BackgroundColor3 = T.bg, BorderSizePixel = 0, Visible = false,
        }, sg)
        U.corner(box, 12)
        U.stroke(box, T.accent, 1)
        B.InputTargets[box] = true
        self.box = box

        local input = U.new("TextBox", {
            Size = UDim2.new(1, -24, 0, 36), Position = UDim2.new(0, 12, 0, 12),
            BackgroundColor3 = T.surface, BorderSizePixel = 0, Font = T.font,
            TextSize = 13, TextColor3 = T.text, PlaceholderText = "command...",
            PlaceholderColor3 = T.dim, Text = "", ClearTextOnFocus = false,
        }, box)
        U.corner(input, 8)
        U.pad(input, 8)

        local list = U.new("ScrollingFrame", {
            Size = UDim2.new(1, -24, 1, -60), Position = UDim2.new(0, 12, 0, 56),
            BackgroundTransparency = 1, BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
        }, list and list.Parent or box)
        U.list(list, 3)
        self.list = list

        local function render()
            for _, c in ipairs(list:GetChildren()) do
                if c:IsA("TextButton") then c:Destroy() end
            end
            local q = input.Text:lower()
            for _, cmd in ipairs(self.cmds) do
                if q == "" or cmd.name:lower():find(q, 1, true) then
                    local row = U.new("TextButton", {
                        Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = T.raised,
                        BackgroundTransparency = 1, BorderSizePixel = 0, Font = T.font,
                        TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
                        TextColor3 = T.text, Text = "  " .. cmd.name .. "   " .. cmd.desc,
                    }, list)
                    U.corner(row, 6)
                    row.MouseButton1Click:Connect(function()
                        self:hide()
                        U.pcall(cmd.fn)
                    end)
                    table.insert(list, row)
                end
            end
        end

        input:GetPropertyChangedSignal("Text"):Connect(render)

        E.Input.InputBegan:Connect(function(i, gp)
            if gp then return end
            if i.KeyCode == Enum.KeyCode.Semicolon then
                self.open = not self.open
                box.Visible = self.open
                if self.open then
                    input.Text = ""
                    render()
                    task.defer(function() input:CaptureFocus() end)
                end
            elseif i.KeyCode == Enum.KeyCode.Escape and self.open then
                self:hide()
            end
        end)
    end

    function P:hide()
        self.open = false
        if self.box then self.box.Visible = false end
    end

    return P
end