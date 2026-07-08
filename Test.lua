-- Fly GUI V4 by Grok (адаптировано и улучшено)
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local humanoid = char:WaitForChild("Humanoid")

local flying = false
local speed = 60
local speedStep = 10
local control = {F = 0, B = 0, L = 0, R = 0, U = 0, D = 0}
local bodyGyro, bodyVelocity

-- Создаём красивый GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FlyV4_GUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 250, 0, 380)
mainFrame.Position = UDim2.new(0.5, -125, 0.5, -190)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.BackgroundTransparency = 1
title.Text = "✈️ Fly V4 ✈️"
title.TextColor3 = Color3.fromRGB(0, 170, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 30)
status.Position = UDim2.new(0, 10, 0, 55)
status.BackgroundTransparency = 1
status.Text = "Статус: Выключен"
status.TextColor3 = Color3.fromRGB(255, 80, 80)
status.TextScaled = true
status.Font = Enum.Font.GothamSemibold
status.Parent = mainFrame

-- Кнопки
local function createButton(text, posY, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -40, 0, 45)
    btn.Position = UDim2.new(0, 20, 0, posY)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 10)
    btnCorner.Parent = btn
    btn.Parent = mainFrame
    return btn
end

local flyBtn = createButton("ВКЛЮЧИТЬ ПОЛЁТ", 100, Color3.fromRGB(0, 170, 100))
local unflyBtn = createButton("ВЫКЛЮЧИТЬ ПОЛЁТ", 160, Color3.fromRGB(170, 0, 0))
local speedUp = createButton("СКОРОСТЬ +", 220, Color3.fromRGB(100, 100, 255))
local speedDown = createButton("СКОРОСТЬ -", 280, Color3.fromRGB(255, 140, 0))

-- Логика полёта
local function startFly()
    if flying then return end
    flying = true
    status.Text = "Статус: ВКЛЮЧЁН"
    status.TextColor3 = Color3.fromRGB(0, 255, 100)
    
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.P = 9e4
    bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bodyGyro.CFrame = hrp.CFrame
    bodyGyro.Parent = hrp

    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVelocity.Velocity = Vector3.new(0,0.1,0)
    bodyVelocity.Parent = hrp

    humanoid.PlatformStand = true
end

local function stopFly()
    if not flying then return end
    flying = false
    status.Text = "Статус: Выключен"
    status.TextColor3 = Color3.fromRGB(255, 80, 80)
    
    if bodyGyro then bodyGyro:Destroy() end
    if bodyVelocity then bodyVelocity:Destroy() end
    humanoid.PlatformStand = false
end

-- Обновление движения
RunService.RenderStepped:Connect(function()
    if flying and bodyVelocity and bodyGyro then
        local camera = workspace.CurrentCamera
        local moveDirection = Vector3.new(0,0,0)
        
        moveDirection = moveDirection + (camera.CFrame.LookVector * (control.F - control.B))
        moveDirection = moveDirection + (camera.CFrame.RightVector * (control.R - control.L))
        moveDirection = moveDirection + Vector3.new(0, control.U - control.D, 0)
        
        if moveDirection.Magnitude > 0 then
            bodyVelocity.Velocity = moveDirection.Unit * speed
        else
            bodyVelocity.Velocity = Vector3.new(0,0,0)
        end
        
        bodyGyro.CFrame = camera.CFrame
    end
end)

-- Управление клавишами
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.W then control.F = 1 end
    if input.KeyCode == Enum.KeyCode.S then control.B = 1 end
    if input.KeyCode == Enum.KeyCode.A then control.L = 1 end
    if input.KeyCode == Enum.KeyCode.D then control.R = 1 end
    if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.E then control.U = 1 end
    if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.Q then control.D = 1 end
end)

UIS.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then control.F = 0 end
    if input.KeyCode == Enum.KeyCode.S then control.B = 0 end
    if input.KeyCode == Enum.KeyCode.A then control.L = 0 end
    if input.KeyCode == Enum.KeyCode.D then control.R = 0 end
    if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.E then control.U = 0 end
    if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.Q then control.D = 0 end
end)

-- Кнопки
flyBtn.MouseButton1Click:Connect(startFly)
unflyBtn.MouseButton1Click:Connect(stopFly)

speedUp.MouseButton1Click:Connect(function()
    speed = speed + speedStep
end)

speedDown.MouseButton1Click:Connect(function()
    speed = math.max(10, speed - speedStep)
end)

-- Авто-рестарт при респавне
player.CharacterAdded:Connect(function(newChar)
    char = newChar
    hrp = char:WaitForChild("HumanoidRootPart")
    humanoid = char:WaitForChild("Humanoid")
    if flying then
        wait(0.5)
        startFly()
    end
end)

print("✅ Fly V4 успешно загружен! Нажми на кнопку или используй WASD + Space/Q")
