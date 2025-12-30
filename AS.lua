-- Dex Hub UI Template (No gameplay exploits included)
-- Theme: Yellow, modern, clean, lightweight
-- Mobile & PC compatible (touch + mouse)
-- Floating icon, draggable UI, key gate
-- Tabs: ESP, Funções, Info
-- Each option uses an independent switch; none start enabled
-- Creator display: Modz Z☆ X

-- Configuration
local CONFIG = {
    ScriptName = "Dex Hub",
    Creator = "Modz Z☆ X",
    Executor = "Delta",
    Compatibility = "Mobile & PC",
    ThemeColor = Color3.fromRGB(255, 204, 0), -- Yellow
    AccentColor = Color3.fromRGB(255, 170, 0),
    KeyRequired = true,
    KeyValue = "modz Z☆ X"
}

-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer

-- Utility: create round-corner UIs
local function roundify(ui, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = ui
    return c
end

local function stroke(ui, thickness, color, transparency)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 1
    s.Color = color or Color3.fromRGB(255, 255, 255)
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = ui
    return s
end

local function padding(ui, px)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, px)
    p.PaddingBottom = UDim.new(0, px)
    p.PaddingLeft = UDim.new(0, px)
    p.PaddingRight = UDim.new(0, px)
    p.Parent = ui
    return p
end

local function createSwitch(labelText, defaultValue)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 36)
    holder.BackgroundTransparency = 1

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -70, 1, 0)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 14
    label.TextColor3 = Color3.fromRGB(240, 240, 240)
    label.Parent = holder

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 64, 0, 28)
    btn.Position = UDim2.new(1, -64, 0.5, -14)
    btn.Text = defaultValue and "Ligado" or "Desligado"
    btn.BackgroundColor3 = defaultValue and CONFIG.AccentColor or Color3.fromRGB(60, 60, 60)
    btn.TextColor3 = Color3.fromRGB(20, 20, 20)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    roundify(btn, 10)
    stroke(btn, 1, Color3.fromRGB(30, 30, 30), 0.3)
    btn.Parent = holder

    local state = defaultValue or false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = state and "Ligado" or "Desligado"
        btn.BackgroundColor3 = state and CONFIG.AccentColor or Color3.fromRGB(60, 60, 60)
    end)

    return holder, function() return state end, function(v)
        state = v
        btn.Text = state and "Ligado" or "Desligado"
        btn.BackgroundColor3 = state and CONFIG.AccentColor or Color3.fromRGB(60, 60, 60)
    end
end

local function createSlider(labelText, minVal, maxVal, defaultVal)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 58)
    holder.BackgroundTransparency = 1

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 18)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 14
    label.TextColor3 = Color3.fromRGB(240, 240, 240)
    label.Parent = holder

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 8)
    bar.Position = UDim2.new(0, 0, 0, 26)
    bar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    roundify(bar, 6)
    bar.Parent = holder

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = CONFIG.AccentColor
    roundify(fill, 6)
    fill.Parent = bar

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(1, 0, 0, 20)
    valueLabel.Position = UDim2.new(0, 0, 0, 36)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(defaultVal or minVal)
    valueLabel.Font = Enum.Font.Gotham
    valueLabel.TextSize = 12
    valueLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    valueLabel.Parent = holder

    local currentValue = defaultVal or minVal
    local dragging = false

    local function setValueFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = math.floor(minVal + (maxVal - minVal) * rel + 0.5)
        currentValue = v
        fill.Size = UDim2.new(rel, 0, 1, 0)
        valueLabel.Text = tostring(v)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setValueFromX(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setValueFromX(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- Initialize fill position
    do
        local rel = (currentValue - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        valueLabel.Text = tostring(currentValue)
    end

    return holder, function() return currentValue end, function(v)
        currentValue = math.clamp(v, minVal, maxVal)
        local rel = (currentValue - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        valueLabel.Text = tostring(currentValue)
    end
end

-- ScreenGui root
local screen = Instance.new("ScreenGui")
screen.Name = "DexHub_UI"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.ZIndexBehavior = Enum.ZIndexBehavior.Global
screen.Parent = (game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui"))

-- Floating icon (always visible, draggable)
local icon = Instance.new("TextButton")
icon.Size = UDim2.new(0, 46, 0, 46)
icon.Position = UDim2.new(0, 20, 0, 200)
icon.BackgroundColor3 = CONFIG.ThemeColor
icon.Text = "D"
icon.TextColor3 = Color3.fromRGB(30, 30, 30)
icon.Font = Enum.Font.GothamBlack
icon.TextSize = 22
roundify(icon, 23)
stroke(icon, 2, Color3.fromRGB(35, 35, 35), 0.1)
icon.Parent = screen

local iconDragging = false
local iconDragOffset = Vector2.zero

local function startDragIcon(input)
    iconDragging = true
    iconDragOffset = Vector2.new(
        input.Position.X - icon.AbsolutePosition.X,
        input.Position.Y - icon.AbsolutePosition.Y
    )
end

local function stopDragIcon()
    iconDragging = false
end

icon.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        startDragIcon(input)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if iconDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local newPos = Vector2.new(input.Position.X, input.Position.Y) - iconDragOffset
        -- Clamp to screen bounds
        local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
        newPos = Vector2.new(
            math.clamp(newPos.X, 0, viewport.X - icon.AbsoluteSize.X),
            math.clamp(newPos.Y, 0, viewport.Y - icon.AbsoluteSize.Y)
        )
        icon.Position = UDim2.new(0, math.floor(newPos.X + 0.5), 0, math.floor(newPos.Y + 0.5))
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        stopDragIcon()
    end
end)

-- Main interface (draggable)
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 460, 0, 320)
main.Position = UDim2.new(0, 80, 0, 160)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
roundify(main, 14)
stroke(main, 1, Color3.fromRGB(40, 40, 40), 0.2)
main.Visible = false
main.Parent = screen

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 36)
titleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
roundify(titleBar, 14)
titleBar.Parent = main

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -80, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = CONFIG.ScriptName
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Font = Enum.Font.GothamSemibold
titleLabel.TextSize = 16
titleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
titleLabel.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -36, 0.5, -14)
closeBtn.Text = "✕"
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
closeBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
roundify(closeBtn, 8)
stroke(closeBtn, 1, Color3.fromRGB(60, 60, 60), 0.3)
closeBtn.Parent = titleBar

local function toggleMain()
    main.Visible = not main.Visible
    local tween = TweenService:Create(main, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundTransparency = main.Visible and 0 or 0.3
    })
    tween:Play()
end

icon.MouseButton1Click:Connect(toggleMain)
closeBtn.MouseButton1Click:Connect(toggleMain)

-- Drag main by title bar
do
    local dragging = false
    local dragOffset = Vector2.zero

    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragOffset = Vector2.new(input.Position.X - main.AbsolutePosition.X, input.Position.Y - main.AbsolutePosition.Y)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local newPos = Vector2.new(input.Position.X, input.Position.Y) - dragOffset
            local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
            newPos = Vector2.new(
                math.clamp(newPos.X, 0, viewport.X - main.AbsoluteSize.X),
                math.clamp(newPos.Y, 0, viewport.Y - main.AbsoluteSize.Y)
            )
            main.Position = UDim2.new(0, math.floor(newPos.X + 0.5), 0, math.floor(newPos.Y + 0.5))
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- Layout: Sidebar and Content
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 140, 1, -36)
sidebar.Position = UDim2.new(0, 0, 0, 36)
sidebar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
roundify(sidebar, 14)
padding(sidebar, 10)
sidebar.Parent = main

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -160, 1, -36)
content.Position = UDim2.new(0, 150, 0, 36)
content.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
roundify(content, 14)
padding(content, 12)
content.Parent = main

local contentScroller = Instance.new("ScrollingFrame")
contentScroller.Size = UDim2.new(1, 0, 1, 0)
contentScroller.CanvasSize = UDim2.new(0, 0, 0, 0)
contentScroller.ScrollBarThickness = 4
contentScroller.BackgroundTransparency = 1
contentScroller.Parent = content

local uiList = Instance.new("UIListLayout")
uiList.Padding = UDim.new(0, 8)
uiList.HorizontalAlignment = Enum.HorizontalAlignment.Center
uiList.SortOrder = Enum.SortOrder.LayoutOrder
uiList.Parent = contentScroller

local function updateCanvas()
    contentScroller.CanvasSize = UDim2.new(0, 0, 0, contentScroller.UIListLayout.AbsoluteContentSize.Y + 12)
end
uiList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)

-- Sidebar buttons
local function createSidebarButton(text)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 36)
    btn.Position = UDim2.new(0, 10, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    btn.TextColor3 = Color3.fromRGB(230, 230, 230)
    btn.Text = text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    roundify(btn, 10)
    stroke(btn, 1, Color3.fromRGB(60, 60, 60), 0.3)
    btn.Parent = sidebar
    return btn
end

local btnESP = createSidebarButton("ESP")
local btnFuncs = createSidebarButton("Funções")
local btnInfo = createSidebarButton("Info")

-- Key Gate
local gateFrame = Instance.new("Frame")
gateFrame.Size = UDim2.new(1, 0, 1, 0)
gateFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
roundify(gateFrame, 14)
gateFrame.ZIndex = 5
gateFrame.Visible = CONFIG.KeyRequired
gateFrame.Parent = main

local gateText = Instance.new("TextLabel")
gateText.Size = UDim2.new(1, -24, 0, 60)
gateText.Position = UDim2.new(0, 12, 0, 40)
gateText.BackgroundTransparency = 1
gateText.Text = "Insira a Key para acessar"
gateText.Font = Enum.Font.GothamSemibold
gateText.TextSize = 16
gateText.TextColor3 = Color3.fromRGB(240, 240, 240)
gateText.Parent = gateFrame

local gateBox = Instance.new("TextBox")
gateBox.Size = UDim2.new(1, -24, 0, 40)
gateBox.Position = UDim2.new(0, 12, 0, 110)
gateBox.PlaceholderText = "Key"
gateBox.Text = ""
gateBox.ClearTextOnFocus = false
gateBox.TextColor3 = Color3.fromRGB(20, 20, 20)
gateBox.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
gateBox.Font = Enum.Font.Gotham
gateBox.TextSize = 14
roundify(gateBox, 10)
padding(gateBox, 10)
gateBox.Parent = gateFrame

local gateBtn = Instance.new("TextButton")
gateBtn.Size = UDim2.new(0, 120, 0, 40)
gateBtn.Position = UDim2.new(0.5, -60, 0, 170)
gateBtn.Text = "Entrar"
gateBtn.BackgroundColor3 = CONFIG.AccentColor
gateBtn.TextColor3 = Color3.fromRGB(25, 25, 25)
gateBtn.Font = Enum.Font.GothamBold
gateBtn.TextSize = 14
roundify(gateBtn, 10)
gateBtn.Parent = gateFrame

local gateStatus = Instance.new("TextLabel")
gateStatus.Size = UDim2.new(1, -24, 0, 20)
gateStatus.Position = UDim2.new(0, 12, 0, 220)
gateStatus.BackgroundTransparency = 1
gateStatus.Text = ""
gateStatus.Font = Enum.Font.Gotham
gateStatus.TextSize = 12
gateStatus.TextColor3 = Color3.fromRGB(255, 120, 120)
gateStatus.Parent = gateFrame

gateBtn.MouseButton1Click:Connect(function()
    if string.lower(gateBox.Text or "") == string.lower(CONFIG.KeyValue) then
        gateStatus.TextColor3 = Color3.fromRGB(140, 255, 140)
        gateStatus.Text = "Key aceita"
        TweenService:Create(gateFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 1
        }):Play()
        task.delay(0.25, function()
            gateFrame.Visible = false
        end)
    else
        gateStatus.TextColor3 = Color3.fromRGB(255, 120, 120)
        gateStatus.Text = "Key inválida"
    end
end)

-- Tab switching logic
local currentTab = "ESP"
local function setTab(tab)
    currentTab = tab
    for _, child in ipairs(contentScroller:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end

    if tab == "ESP" then
        -- Build ESP tab switches only (no exploit functionality here)
        local items = {
            "ESP Caixa (Box)",
            "ESP Nome",
            "ESP Vida",
            "ESP Linha (Tracer)",
            "ESP Distância",
            "ESP Time / Inimigo",
            "ESP Cor personalizada (opcional)"
        }

        for _, name in ipairs(items) do
            local sw, get, set = createSwitch(name, false)
            sw.Parent = contentScroller
        end

    elseif tab == "FUNCOES" then
        -- Build Funções tab with switches and sliders (no exploit functionality)
        do
            local sw, get, set = createSwitch("Voo", false)
            sw.Parent = contentScroller
        end

        do
            local sw, get, set = createSwitch("Velocidade Ajustável", false)
            sw.Parent = contentScroller
            local slider, getVal, setVal = createSlider("Velocidade", 16, 100, 16)
            slider.Parent = contentScroller
        end

        do
            local sw, get, set = createSwitch("Pulo Ajustável", false)
            sw.Parent = contentScroller
            local slider, getVal, setVal = createSlider("Altura do Pulo", 50, 150, 50)
            slider.Parent = contentScroller
        end

        do
            local sw, get, set = createSwitch("Teleporte por clique", false)
            sw.Parent = contentScroller
        end

    elseif tab == "INFO" then
        local infoTitle = Instance.new("TextLabel")
        infoTitle.Size = UDim2.new(1, 0, 0, 30)
        infoTitle.BackgroundTransparency = 1
        infoTitle.Text = "Informações"
        infoTitle.Font = Enum.Font.GothamBold
        infoTitle.TextSize = 16
        infoTitle.TextColor3 = Color3.fromRGB(240, 240, 240)
        infoTitle.Parent = contentScroller

        local function addLine(label, value)
            local line = Instance.new("TextLabel")
            line.Size = UDim2.new(1, 0, 0, 24)
            line.BackgroundTransparency = 1
            line.Text = label .. ": " .. value
            line.Font = Enum.Font.Gotham
            line.TextSize = 14
            line.TextColor3 = Color3.fromRGB(230, 230, 230)
            line.TextXAlignment = Enum.TextXAlignment.Left
            line.Parent = contentScroller
        end

        addLine("Nome do Script", CONFIG.ScriptName)
        addLine("Criador", CONFIG.Creator)
        addLine("Compatibilidade", CONFIG.Compatibility)
        addLine("Executor", CONFIG.Executor)
    end

    updateCanvas()
end

btnESP.MouseButton1Click:Connect(function() setTab("ESP") end)
btnFuncs.MouseButton1Click:Connect(function() setTab("FUNCOES") end)
btnInfo.MouseButton1Click:Connect(function() setTab("INFO") end)

-- Initial tab
setTab("ESP")

-- Accessibility: safe focus
GuiService.AutoSelectGuiEnabled = false

-- Optional: persist icon when main closed (already persists); clicking icon toggles main.
-- All switches default to OFF as required.
-- Touch and mouse supported for dragging icon, dragging main, clicking, sliders.

-- Note:
-- This template is UI-only and intentionally does not implement gameplay ESP/teleport/flight.
-- You can connect the switches and sliders to your own legitimate, permission-compliant features.
