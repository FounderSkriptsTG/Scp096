-- 🦵 SCP-096 MOBILE HUB | Tsunami + ВЕЗДЕ
-- 📱 Delta Mobile | Анимация + Захват игроков
-- Нажми зеленую кнопку внизу!

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- GUI (зеленая кнопка)
local gui = Instance.new("ScreenGui")
gui.Parent = player:WaitForChild("PlayerGui")
gui.IgnoreGuiInset = true

local scpBtn = Instance.new("TextButton")
scpBtn.Size = UDim2.new(0, 90, 0, 90)
scpBtn.Position = UDim2.new(0.88, 0, 0.82, 0)
scpBtn.BackgroundColor3 = Color3.new(0.2, 0.8, 0.2)
scpBtn.Text = "096"
scpBtn.TextScaled = true
scpBtn.Font = Enum.Font.SourceSansBold
scpBtn.TextColor3 = Color3.new(1,1,1)
scpBtn.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1,0)
corner.Parent = scpBtn

-- SCP-096 РЕЖИМ
local scpMode = false
local targetPlayer = nil
local speed = 50

scpBtn.MouseButton1Click:Connect(function()
    scpMode = not scpMode
    
    if scpMode then
        scpBtn.Text = "STOP"
        scpBtn.BackgroundColor3 = Color3.new(0.8, 0.2, 0.2)
        
        -- АНИМАЦИЯ SCP-096
        spawn(function()
            while scpMode do
                -- Дрожание экрана
                local shake = Vector3.new(
                    math.random(-2,2)/10,
                    math.random(-2,2)/10,
                    0
                )
                rootPart.CFrame = rootPart.CFrame + shake
                wait(0.03)
            end
        end)
        
        -- Меняем внешку
        for _, part in pairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                part.BrickColor = BrickColor.new("White")
                part.Material = Enum.Material.Neon
            end
        end
        
    else
        scpBtn.Text = "096"
        scpBtn.BackgroundColor3 = Color3.new(0.2, 0.8, 0.2)
    end
end)

-- БЕССМЕРТИЕ + VIP СТЕНЫ (всегда вкл)
spawn(function()
    while true do
        -- Бессмертие
        if humanoid then
            humanoid.Health = 100
        end
        
        -- Удаление VIP стен
        for _, part in pairs(Workspace:GetDescendants()) do
            if part:IsA("BasePart") and part.Name:lower():find("vip") then
                part.CanCollide = false
                part.Transparency = 1
            end
        end
        wait(1)
    end
end)

-- ОСНОВНОЙ SCP-096 ЛОГИКА
RunService.Heartbeat:Connect(function()
    if scpMode and character and rootPart then
        
        -- Ищем ближайшего игрока
        local closestPlayer = nil
        local closestDist = math.huge
        
        for _, otherPlayer in pairs(Players:GetPlayers()) do
            if otherPlayer ~= player and otherPlayer.Character and otherPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (rootPart.Position - otherPlayer.Character.HumanoidRootPart.Position).Magnitude
                if dist < closestDist and dist < 500 then
                    closestDist = dist
                    closestPlayer = otherPlayer
                end
            end
        end
        
        targetPlayer = closestPlayer
        
        if targetPlayer and targetPlayer.Character then
            local targetRoot = targetPlayer.Character.HumanoidRootPart
            
            -- СУПЕР СКОРОСТЬ к цели
            local direction = (targetRoot.Position - rootPart.Position).Unit
            rootPart.Velocity = direction * speed
            
            -- ПРОВЕРКА БЛИЗОСТЬ (ЗАХВАТ!)
            if closestDist < 8 then
                -- АНИМАЦИЯ ЗАХВАТА
                rootPart.CFrame = targetRoot.CFrame * CFrame.new(0, 0, -3)
                
                -- ВЗЯЛ ЗА ГОЛОВУ + ВПЕЧАТАЛ В ПОЛ
                spawn(function()
                    -- Берем за голову
                    local head = targetPlayer.Character:FindFirstChild("Head")
                    if head then
                        local weld = Instance.new("WeldConstraint")
                        weld.Part0 = rootPart
                        weld.Part1 = head
                        weld.Parent = head
                        
                        wait(1)
                        
                        -- Впечатываем в пол
                        targetRoot.CFrame = rootPart.CFrame * CFrame.new(0, -20, 0)
                        wait(0.5)
                        
                        -- Отпускаем (БЕЗ УРОНА)
                        weld:Destroy()
                    end
                end)
                
                speed = 80 -- Становимся еще быстрее после захвата
            end
        end
    end
end)

-- АВТОФАРМ (когда не SCP)
spawn(function()
    while true do
        if not scpMode then
            for _, obj in pairs(Workspace:GetChildren()) do
                if obj:FindFirstChildOfClass("ClickDetector") then
                    local dist = (rootPart.Position - obj.Position).Magnitude
                    if dist < 50 then
                        fireclickdetector(obj:FindFirstChildOfClass("ClickDetector"))
                    end
                end
            end
        end
        wait(0.1)
    end
end)

print("🦵 SCP-096 готов! Жми зеленую кнопку!")
