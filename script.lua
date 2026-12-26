-- Aimbot a la cabeza + ESP
-- Menú: Insert

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local Settings = {
    Aimbot = false,
    TeamCheck = true,
    FOV = 120,
    Smoothness = 0.15,
    AimPart = "Head",
    VisibleCheck = true,

    ESP = true,
    Box = true,
    Names = true,
    Health = true,
    Distance = true,
    Tracers = false,
}

-- ==================== GUI ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CheatMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 340)
MainFrame.Position = UDim2.new(0.5, -130, 0, 16)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 32)
Title.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
Title.Text = "Aimbot + ESP"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.Parent = MainFrame
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 10)

local function makeButton(text, y, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.9, 0, 0, 28)
    b.Position = UDim2.new(0.05, 0, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
    b.Text = text
    b.TextColor3 = color or Color3.new(1, 1, 1)
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    b.Parent = MainFrame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local AimBtn   = makeButton("Aimbot: OFF", 42, Color3.fromRGB(255, 90, 90))
local TeamBtn  = makeButton("Team Check: ON", 76, Color3.fromRGB(90, 255, 130))
local EspBtn   = makeButton("ESP: ON", 110, Color3.fromRGB(90, 255, 130))
local BoxBtn   = makeButton("Box: ON", 144, Color3.fromRGB(90, 255, 130))
local NameBtn  = makeButton("Nombres: ON", 178, Color3.fromRGB(90, 255, 130))
local HpBtn    = makeButton("Vida: ON", 212, Color3.fromRGB(90, 255, 130))
local DistBtn  = makeButton("Distancia: ON", 246, Color3.fromRGB(90, 255, 130))
local TraceBtn = makeButton("Tracers: OFF", 280, Color3.fromRGB(255, 90, 90))

local function style(btn, on, onText, offText)
    btn.Text = on and onText or offText
    btn.TextColor3 = on and Color3.fromRGB(90, 255, 130) or Color3.fromRGB(255, 90, 90)
end

AimBtn.MouseButton1Click:Connect(function()
    Settings.Aimbot = not Settings.Aimbot
    style(AimBtn, Settings.Aimbot, "Aimbot: ON", "Aimbot: OFF")
end)
TeamBtn.MouseButton1Click:Connect(function()
    Settings.TeamCheck = not Settings.TeamCheck
    style(TeamBtn, Settings.TeamCheck, "Team Check: ON", "Team Check: OFF")
end)
EspBtn.MouseButton1Click:Connect(function()
    Settings.ESP = not Settings.ESP
    style(EspBtn, Settings.ESP, "ESP: ON", "ESP: OFF")
end)
BoxBtn.MouseButton1Click:Connect(function()
    Settings.Box = not Settings.Box
    style(BoxBtn, Settings.Box, "Box: ON", "Box: OFF")
end)
NameBtn.MouseButton1Click:Connect(function()
    Settings.Names = not Settings.Names
    style(NameBtn, Settings.Names, "Nombres: ON", "Nombres: OFF")
end)
HpBtn.MouseButton1Click:Connect(function()
    Settings.Health = not Settings.Health
    style(HpBtn, Settings.Health, "Vida: ON", "Vida: OFF")
end)
DistBtn.MouseButton1Click:Connect(function()
    Settings.Distance = not Settings.Distance
    style(DistBtn, Settings.Distance, "Distancia: ON", "Distancia: OFF")
end)
TraceBtn.MouseButton1Click:Connect(function()
    Settings.Tracers = not Settings.Tracers
    style(TraceBtn, Settings.Tracers, "Tracers: ON", "Tracers: OFF")
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- ==================== ESP (Drawing) ====================
local Drawings = {}

local function newDraw(class, props)
    local o = Drawing.new(class)
    for k, v in pairs(props) do
        o[k] = v
    end
    return o
end

local function ensure(player)
    if Drawings[player] then return Drawings[player] end
    Drawings[player] = {
        Box = newDraw("Square", { Thickness = 1, Filled = false, Visible = false, Color = Color3.fromRGB(255, 60, 60) }),
        Name = newDraw("Text", { Size = 13, Center = true, Outline = true, Visible = false, Color = Color3.new(1, 1, 1), Font = 2 }),
        Dist = newDraw("Text", { Size = 12, Center = true, Outline = true, Visible = false, Color = Color3.fromRGB(200, 200, 200), Font = 2 }),
        HpBg = newDraw("Square", { Filled = true, Visible = false, Color = Color3.fromRGB(20, 20, 20) }),
        Hp = newDraw("Square", { Filled = true, Visible = false, Color = Color3.fromRGB(80, 255, 80) }),
        Tracer = newDraw("Line", { Thickness = 1, Visible = false, Color = Color3.fromRGB(255, 80, 80) }),
    }
    return Drawings[player]
end

local function hide(d)
    for _, o in pairs(d) do
        o.Visible = false
    end
end

local function clearPlayer(player)
    local d = Drawings[player]
    if not d then return end
    for _, o in pairs(d) do
        o:Remove()
    end
    Drawings[player] = nil
end

Players.PlayerRemoving:Connect(clearPlayer)

local function isEnemy(player)
    if player == LocalPlayer then return false end
    if Settings.TeamCheck and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
        return false
    end
    return true
end

local function worldToBox(character)
    local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head")
    if not root then return nil end
    local cf, size = character:GetBoundingBox()
    local corners = {}
    for x = -1, 1, 2 do
        for y = -1, 1, 2 do
            for z = -1, 1, 2 do
                local world = (cf * CFrame.new(size.X / 2 * x, size.Y / 2 * y, size.Z / 2 * z)).Position
                local v, on = Camera:WorldToViewportPoint(world)
                if not on or v.Z <= 0 then return nil end
                corners[#corners + 1] = Vector2.new(v.X, v.Y)
            end
        end
    end
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    for _, p in ipairs(corners) do
        minX = math.min(minX, p.X)
        minY = math.min(minY, p.Y)
        maxX = math.max(maxX, p.X)
        maxY = math.max(maxY, p.Y)
    end
    return minX, minY, maxX - minX, maxY - minY
end

-- ==================== AIMBOT ====================
local function isVisible(part)
    if not Settings.VisibleCheck then return true end
    local origin = Camera.CFrame.Position
    local dir = part.Position - origin
    local hit = workspace:FindPartOnRayWithIgnoreList(Ray.new(origin, dir), { LocalPlayer.Character, Camera })
    return hit == nil or hit:IsDescendantOf(part.Parent)
end

local function getClosest()
    local best, bestDist = nil, Settings.FOV
    for _, player in ipairs(Players:GetPlayers()) do
        if isEnemy(player) and player.Character then
            local part = player.Character:FindFirstChild(Settings.AimPart)
            if part then
                local sp, on = Camera:WorldToViewportPoint(part.Position)
                if on and isVisible(part) then
                    local dist = (Vector2.new(sp.X, sp.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                    if dist < bestDist then
                        bestDist = dist
                        best = part
                    end
                end
            end
        end
    end
    return best
end

-- ==================== LOOP ====================
RunService.RenderStepped:Connect(function()
    -- Aimbot
    if Settings.Aimbot then
        local target = getClosest()
        if target then
            local goal = CFrame.new(Camera.CFrame.Position, target.Position)
            Camera.CFrame = Camera.CFrame:Lerp(goal, 1 - Settings.Smoothness)
        end
    end

    -- ESP
    for _, player in ipairs(Players:GetPlayers()) do
        local d = ensure(player)
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local show = Settings.ESP and isEnemy(player) and char and hum and hum.Health > 0

        if not show then
            hide(d)
        else
            local x, y, w, h = worldToBox(char)
            if not x then
                hide(d)
            else
                local enemyColor = Color3.fromRGB(255, 70, 70)

                d.Box.Visible = Settings.Box
                d.Box.Size = Vector2.new(w, h)
                d.Box.Position = Vector2.new(x, y)
                d.Box.Color = enemyColor

                d.Name.Visible = Settings.Names
                d.Name.Text = player.Name
                d.Name.Position = Vector2.new(x + w / 2, y - 16)

                local root = char:FindFirstChild("HumanoidRootPart")
                local studs = root and math.floor((root.Position - Camera.CFrame.Position).Magnitude) or 0
                d.Dist.Visible = Settings.Distance
                d.Dist.Text = studs .. "m"
                d.Dist.Position = Vector2.new(x + w / 2, y + h + 2)

                local ratio = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                local barH = h * ratio
                d.HpBg.Visible = Settings.Health
                d.HpBg.Size = Vector2.new(3, h)
                d.HpBg.Position = Vector2.new(x - 6, y)
                d.Hp.Visible = Settings.Health
                d.Hp.Size = Vector2.new(3, barH)
                d.Hp.Position = Vector2.new(x - 6, y + (h - barH))
                d.Hp.Color = Color3.fromRGB(255 * (1 - ratio), 255 * ratio, 40)

                d.Tracer.Visible = Settings.Tracers
                d.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                d.Tracer.To = Vector2.new(x + w / 2, y + h)
                d.Tracer.Color = enemyColor
            end
        end
    end
end)

print("Cargado | Insert abre/cierra el menú")
