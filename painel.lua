
-- PAINEL PERSONALIZADO V1.0
-- Compatível com Roblox LocalScript
-- Interface de testes para seu próprio jogo

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local speed = 16
local currentTheme = "Escuro"
local transparency = 0.05

local themes = {
    Escuro = Color3.fromRGB(30,30,35),
    Claro = Color3.fromRGB(235,235,240),
    Oceano = Color3.fromRGB(10,75,110),
    Floresta = Color3.fromRGB(25,85,50)
}

local gui = Instance.new("ScreenGui")
gui.Name = "PainelPersonalizado"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(340,300)
main.Position = UDim2.new(0.5,-170,0.5,-150)
main.BackgroundColor3 = themes.Escuro
main.BackgroundTransparency = transparency
main.Active = true
main.Draggable = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0,12)
corner.Parent = main

local function button(text, position, parent, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(145,35)
    b.Position = position
    b.Text = text
    b.TextSize = 14
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(65,65,75)
    b.Parent = parent

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0,7)
    c.Parent = b

    b.Activated:Connect(callback)
    return b
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-80,0,35)
title.Position = UDim2.fromOffset(10,5)
title.Text = "PAINEL PERSONALIZADO"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundTransparency = 1
title.Parent = main

local close = button("X",UDim2.new(1,-38,0,5),main,function()
    main.Visible = false
end)
close.Size = UDim2.fromOffset(30,30)

local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(90,35)
reopen.Position = UDim2.new(0,10,0,10)
reopen.Text = "ABRIR PAINEL"
reopen.Visible = false
reopen.Parent = gui
reopen.Activated:Connect(function()
    main.Visible = true
    reopen.Visible = false
end)

local tabs = {"Jogador","Desempenho","Aparência","Configurações"}
local pages = {}

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(10,85)
content.Size = UDim2.new(1,-20,1,-95)
content.BackgroundTransparency = 1
content.Parent = main

for i,name in ipairs(tabs) do
    local tab = button(name,UDim2.fromOffset((i-1)*80+5,45),main,function()
        for _,page in pairs(pages) do
            page.Visible = false
        end
        pages[name].Visible = true
    end)
    tab.Size = UDim2.fromOffset(78,30)

    local page = Instance.new("Frame")
    page.Size = UDim2.fromScale(1,1)
    page.BackgroundTransparency = 1
    page.Visible = i == 1
    page.Parent = content
    pages[name] = page
end

-- JOGADOR
local playerPage = pages.Jogador

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1,0,0,30)
speedLabel.Text = "Velocidade: 16"
speedLabel.TextColor3 = Color3.new(1,1,1)
speedLabel.BackgroundTransparency = 1
speedLabel.Parent = playerPage

button("+ Velocidade",UDim2.fromOffset(5,40),playerPage,function()
    speed = math.min(speed+5,100)
    speedLabel.Text = "Velocidade: "..speed
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = speed end
end)

button("- Velocidade",UDim2.fromOffset(165,40),playerPage,function()
    speed = math.max(speed-5,0)
    speedLabel.Text = "Velocidade: "..speed
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = speed end
end)

-- DESEMPENHO
local performance = pages.Desempenho

local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size = UDim2.new(1,0,0,30)
fpsLabel.Position = UDim2.fromOffset(5,5)
fpsLabel.TextColor3 = Color3.new(1,1,1)
fpsLabel.BackgroundTransparency = 1
fpsLabel.Parent = performance

local pingLabel = fpsLabel:Clone()
pingLabel.Position = UDim2.fromOffset(5,40)
pingLabel.Parent = performance

local memoryLabel = fpsLabel:Clone()
memoryLabel.Position = UDim2.fromOffset(5,75)
memoryLabel.Parent = performance

local frames = 0
local elapsed = 0

RunService.RenderStepped:Connect(function(dt)
    frames += 1
    elapsed += dt
    if elapsed >= 1 then
        fpsLabel.Text = "FPS: "..math.floor(frames/elapsed)
        frames = 0
        elapsed = 0

        local ok,ping = pcall(function()
            return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        pingLabel.Text = ok and ("Ping: "..math.floor(ping).." ms") or "Ping: indisponível"

        local ok2,mem = pcall(function()
            return Stats:GetTotalMemoryUsageMb()
        end)
        memoryLabel.Text = ok2 and ("Memória: "..math.floor(mem).." MB") or "Memória: indisponível"
    end
end)

-- APARÊNCIA
local appearance = pages.Aparência

local y = 5
for name,color in pairs(themes) do
    button(name,UDim2.fromOffset(5,y),appearance,function()
        currentTheme = name
        main.BackgroundColor3 = color
    end)
    y += 42
end

local transparencyLabel = Instance.new("TextLabel")
transparencyLabel.Position = UDim2.fromOffset(165,5)
transparencyLabel.Size = UDim2.fromOffset(150,30)
transparencyLabel.Text = "Transparência"
transparencyLabel.TextColor3 = Color3.new(1,1,1)
transparencyLabel.BackgroundTransparency = 1
transparencyLabel.Parent = appearance

local slider = Instance.new("TextBox")
slider.Position = UDim2.fromOffset(165,40)
slider.Size = UDim2.fromOffset(140,35)
slider.Text = "0.05"
slider.Parent = appearance

slider.FocusLost:Connect(function()
    local value = tonumber(slider.Text)
    if value then
        transparency = math.clamp(value,0,0.8)
        main.BackgroundTransparency = transparency
    end
end)

-- CONFIGURAÇÕES
local settings = pages.Configurações

button("Minimizar",UDim2.fromOffset(5,5),settings,function()
    main.Visible = false
    reopen.Visible = true
end)

button("Restaurar posição",UDim2.fromOffset(5,50),settings,function()
    main.Position = UDim2.new(0.5,-170,0.5,-150)
end)

button("Fechar painel",UDim2.fromOffset(5,95),settings,function()
    gui:Destroy()
end)

-- ATALHO RIGHTSHIFT
UserInputService.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        if gui.Parent then
            main.Visible = not main.Visible
            reopen.Visible = false
        end
    end
end)

print("Painel Personalizado carregado!")
