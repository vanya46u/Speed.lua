-- // Максимальная скорость на каждом мире + Keyboard Control
-- Работает при телепортации между мирами, респавнах и смене персонажа

local player = game.Players.LocalPlayer
local MAX_SPEED = 200   -- Максимальная скорость (можно поставить 500+)
local step = 5          -- Шаг изменения при нажатии + / -

local humanoid = nil

local function applyMaxSpeed()
    if humanoid and humanoid.Parent then
        humanoid.WalkSpeed = MAX_SPEED
        -- Дополнительно ускоряем через BodyVelocity (на случай античитов)
        local root = humanoid.RootPart
        if root then
            local bv = root:FindFirstChild("SpeedBoost")
            if not bv then
                bv = Instance.new("BodyVelocity")
                bv.Name = "SpeedBoost"
                bv.MaxForce = Vector3.new(10000, 0, 10000)
                bv.Velocity = root.CFrame.LookVector * MAX_SPEED * 2
                bv.Parent = root
            end
            bv.Velocity = root.CFrame.LookVector * MAX_SPEED * 2
        end
    end
end

-- Обновление при любом изменении персонажа
local function onCharacterAdded(char)
    humanoid = char:WaitForChild("Humanoid")
    
    humanoid.WalkSpeed = MAX_SPEED
    
    humanoid.CharacterRemoving:Connect(function()
        humanoid = nil
    end)
    
    -- Постоянное поддержание скорости
    spawn(function()
        while humanoid and humanoid.Parent do
            applyMaxSpeed()
            wait(0.1)  -- каждые 0.1 секунды обновляем
        end
    end)
    
    print("✅ Максимальная скорость применена в новом мире!")
end

-- Подписываемся на события
player.CharacterAdded:Connect(onCharacterAdded)

-- Если персонаж уже существует
if player.Character then
    onCharacterAdded(player.Character)
end

-- Управление клавишами (+ и -)
game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.Plus or input.KeyCode == Enum.KeyCode.KeypadPlus then
        MAX_SPEED = MAX_SPEED + step
        print("Скорость увеличена до: " .. MAX_SPEED)
        applyMaxSpeed()
        
    elseif input.KeyCode == Enum.KeyCode.Minus or input.KeyCode == Enum.KeyCode.KeypadMinus then
        MAX_SPEED = math.max(16, MAX_SPEED - step)
        print("Скорость уменьшена до: " .. MAX_SPEED)
        applyMaxSpeed()
    end
end)

print("🚀 Максимальная скорость на всех мирах загружена! (+ и - для регулировки)")
