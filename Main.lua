-- Natural Disaster Survival PRO
-- Получите ключ в Discord: discord.gg/ndspro

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

-- 🔐 Простая система ключей
local KeySystem = {
    _validKey = "NDS-PRO-2024-VIP-ACCESS", -- Единственный ключ
    _activated = false,
    _hwid = ""
}

-- 🎯 Основные функции
local NDSPro = {
    IsActive = false,
    GodMode = false,
    AutoSurvive = false,
    SpeedBoost = false,
    NoFallDamage = false,
    ESP = false,
    
    -- Системные
    Connections = {},
    ESPFolders = {},
    OriginalSpeed = 16
}

-- 🔐 Генерация HWID
local function GenerateHWID()
    local hwid = ""
    pcall(function()
        hwid = game:GetService("RbxAnalyticsService"):GetClientId()
    end)
    return hwid ~= "" and hwid or HttpService:GenerateGUID(false)
end

-- 🔐 Проверка ключа
function KeySystem:Validate(inputKey)
    if self._activated then return true end
    
    if inputKey == self._validKey then
        self._activated = true
        self._hwid = GenerateHWID()
        return true, "✅ Ключ активирован!"
    else
        return false, "❌ Неверный ключ! Получите в Discord: discord.gg/ndspro"
    end
end

function KeySystem:IsValid()
    return self._activated
end

-- 🛡️ Режим Бога (God Mode)
function NDSPro:ToggleGodMode()
    if not KeySystem:IsValid() then return end
    
    self.GodMode = not self.GodMode
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            if self.GodMode then
                humanoid.MaxHealth = math.huge
                humanoid.Health = math.huge
            else
                humanoid.MaxHealth = 100
                humanoid.Health = 100
            end
        end
    end
end

-- 🏃‍♂️ Ускорение (Speed Boost)
function NDSPro:ToggleSpeedBoost()
    if not KeySystem:IsValid() then return end
    
    self.SpeedBoost = not self.SpeedBoost
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            if self.SpeedBoost then
                self.OriginalSpeed = humanoid.WalkSpeed
                humanoid.WalkSpeed = 50
            else
                humanoid.WalkSpeed = self.OriginalSpeed
            end
        end
    end
end

-- 🪂 Нет урона от падения
function NDSPro:ToggleNoFallDamage()
    if not KeySystem:IsValid() then return end
    
    self.NoFallDamage = not self.NoFallDamage
    if self.NoFallDamage then
        self.Connections.fallDamage = RunService.Heartbeat:Connect(function()
            local character = player.Character
            if character then
                local humanoid = character:FindFirstChild("Humanoid")
                if humanoid then
                    -- Предотвращаем смерть от падения
                    if humanoid.Health < 10 then
                        humanoid.Health = 100
                    end
                end
            end
        end)
    else
        if self.Connections.fallDamage then
            self.Connections.fallDamage:Disconnect()
            self.Connections.fallDamage = nil
        end
    end
end

-- 👁️ ESP игроков
function NDSPro:ToggleESP()
    if not KeySystem:IsValid() then return end
    
    self.ESP = not self.ESP
    
    if self.ESP then
        self.Connections.esp = RunService.Heartbeat:Connect(function()
            self:UpdateESP()
        end)
    else
        if self.Connections.esp then
            self.Connections.esp:Disconnect()
            self.Connections.esp = nil
        end
        self:ClearESP()
    end
end

function NDSPro:UpdateESP()
    local playerCharacter = player.Character
    if not playerCharacter then return end
    
    local playerRoot = playerCharacter:FindFirstChild("HumanoidRootPart")
    if not playerRoot then return end
    
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            local character = otherPlayer.Character
            if character then
                self:CreateOrUpdatePlayerESP(otherPlayer, character, playerRoot)
            end
        end
    end
end

function NDSPro:CreateOrUpdatePlayerESP(otherPlayer, character, playerRoot)
    local espFolder = self.ESPFolders[otherPlayer]
    if not espFolder then
        espFolder = Instance.new("Folder")
        espFolder.Name = "ESP_" .. otherPlayer.Name
        espFolder.Parent = workspace
        self.ESPFolders[otherPlayer] = espFolder
    end
    
    espFolder:ClearAllChildren()
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChild("Humanoid")
    if not rootPart or not humanoid then return end
    
    local distance = (playerRoot.Position - rootPart.Position).Magnitude
    local health = math.floor(humanoid.Health)
    
    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.new(0, 150, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 500
    billboard.Parent = espFolder
    
    local background = Instance.new("Frame")
    background.Size = UDim2.new(1, 0, 1, 0)
    background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    background.BackgroundTransparency = 0.3
    background.BorderSizePixel = 0
    background.Parent = billboard
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0, 20)
    nameLabel.Position = UDim2.new(0, 0, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = otherPlayer.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextSize = 10
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Parent = billboard
    
    local infoLabel = Instance.new("TextLabel")
    infoLabel.Size = UDim2.new(1, 0, 0, 20)
    infoLabel.Position = UDim2.new(0, 0, 0, 20)
    infoLabel.BackgroundTransparency = 1
    infoLabel.Text = "❤️" .. health .. "HP | " .. math.floor(distance) .. "m"
    infoLabel.TextColor3 = health < 30 and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(50, 255, 50)
    infoLabel.TextSize = 9
    infoLabel.Font = Enum.Font.Gotham
    infoLabel.Parent = billboard
    
    billboard.Adornee = rootPart
end

function NDSPro:ClearESP()
    for _, espFolder in pairs(self.ESPFolders) do
        espFolder:Destroy()
    end
    self.ESPFolders = {}
end

-- 🤖 Авто-выживание
function NDSPro:ToggleAutoSurvive()
    if not KeySystem:IsValid() then return end
    
    self.AutoSurvive = not self.AutoSurvive
    
    if self.AutoSurvive then
        self.Connections.autoSurvive = RunService.Heartbeat:Connect(function()
            self:AutoSurviveLogic()
        end)
    else
        if self.Connections.autoSurvive then
            self.Connections.autoSurvive:Disconnect()
            self.Connections.autoSurvive = nil
        end
    end
end

function NDSPro:AutoSurviveLogic()
    local character = player.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then return end
    
    -- Автоматически ищем безопасные зоны
    local safeFound = false
    
    -- Проверяем, находимся ли мы в безопасном месте
    if humanoid.Health < 50 then
        -- Ищем высокие места (безопасные от наводнений и т.д.)
        local ray = Ray.new(rootPart.Position, Vector3.new(0, -50, 0))
        local hit = workspace:FindPartOnRay(ray, character)
        if hit then
            -- Поднимаемся на высоту если нужно
            rootPart.CFrame = rootPart.CFrame + Vector3.new(0, 10, 0)
        end
    end
end

-- 🎨 Создание интерфейса
function NDSPro:CreateUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "NDSProUI"
    screenGui.Parent = player.PlayerGui
    screenGui.ResetOnSpawn = false

    -- Основной контейнер
    local mainContainer = Instance.new("Frame")
    mainContainer.Size = UDim2.new(0, 350, 0, 400)
    mainContainer.Position = UDim2.new(0.5, -175, 0.5, -200)
    mainContainer.BackgroundColor3 = Color3.fromRGB(30, 40, 50)
    mainContainer.BackgroundTransparency = 0.1
    mainContainer.BorderSizePixel = 0
    mainContainer.ClipsDescendants = true
    mainContainer.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = mainContainer

    -- Верхняя панель
    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 50)
    topBar.Position = UDim2.new(0, 0, 0, 0)
    topBar.BackgroundColor3 = Color3.fromRGB(40, 50, 70)
    topBar.BorderSizePixel = 0
    topBar.Parent = mainContainer

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 1, 0)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "🌋 NDS PRO"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 16
    title.Font = Enum.Font.GothamBold
    title.Parent = topBar

    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.new(1, 0, 0, 20)
    subtitle.Position = UDim2.new(0, 0, 1, -20)
    subtitle.BackgroundTransparency = 1
    subtitle.Text = "Natural Disaster Survival"
    subtitle.TextColor3 = Color3.fromRGB(200, 200, 200)
    subtitle.TextSize = 10
    subtitle.Font = Enum.Font.Gotham
    subtitle.Parent = topBar

    -- Секция активации
    local activationSection = Instance.new("Frame")
    activationSection.Size = UDim2.new(0.8, 0, 0, 120)
    activationSection.Position = UDim2.new(0.1, 0, 0, 60)
    activationSection.BackgroundColor3 = Color3.fromRGB(40, 50, 60)
    activationSection.BorderSizePixel = 0
    activationSection.Parent = mainContainer

    local activationCorner = Instance.new("UICorner")
    activationCorner.CornerRadius = UDim.new(0, 8)
    activationCorner.Parent = activationSection

    local discordInfo = Instance.new("TextLabel")
    discordInfo.Size = UDim2.new(1, 0, 0, 30)
    discordInfo.Position = UDim2.new(0, 0, 0, 5)
    discordInfo.BackgroundTransparency = 1
    discordInfo.Text = "📢 Получите ключ в Discord:"
    discordInfo.TextColor3 = Color3.fromRGB(100, 150, 255)
    discordInfo.TextSize = 12
    discordInfo.Font = Enum.Font.GothamBold
    discordInfo.Parent = activationSection

    local discordLink = Instance.new("TextLabel")
    discordLink.Size = UDim2.new(1, 0, 0, 20)
    discordLink.Position = UDim2.new(0, 0, 0, 30)
    discordLink.BackgroundTransparency = 1
    discordLink.Text = "discord.gg/ndspro"
    discordLink.TextColor3 = Color3.fromRGB(150, 200, 255)
    discordLink.TextSize = 11
    discordLink.Font = Enum.Font.Gotham
    discordLink.Parent = activationSection

    -- Поле ввода ключа
    local keyInput = Instance.new("TextBox")
    keyInput.Size = UDim2.new(0.8, 0, 0, 30)
    keyInput.Position = UDim2.new(0.1, 0, 0, 55)
    keyInput.PlaceholderText = "Введите ключ активации..."
    keyInput.Text = ""
    keyInput.BackgroundColor3 = Color3.fromRGB(50, 60, 70)
    keyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyInput.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
    keyInput.TextSize = 12
    keyInput.Font = Enum.Font.Gotham
    keyInput.Parent = activationSection

    local keyInputCorner = Instance.new("UICorner")
    keyInputCorner.CornerRadius = UDim.new(0, 4)
    keyInputCorner.Parent = keyInput

    -- Кнопка активации
    local activateBtn = Instance.new("TextButton")
    activateBtn.Size = UDim2.new(0.8, 0, 0, 30)
    activateBtn.Position = UDim2.new(0.1, 0, 0, 90)
    activateBtn.Text = "⚡ АКТИВИРОВАТЬ"
    activateBtn.BackgroundColor3 = Color3.fromRGB(70, 150, 70)
    activateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    activateBtn.TextSize = 12
    activateBtn.Font = Enum.Font.GothamBold
    activateBtn.Parent = activationSection

    local activateCorner = Instance.new("UICorner")
    activateCorner.CornerRadius = UDim.new(0, 4)
    activateCorner.Parent = activateBtn

    -- Статус
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, 0, 0, 40)
    statusLabel.Position = UDim2.new(0, 0, 0, 190)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "🔒 Ожидание активации..."
    statusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
    statusLabel.TextSize = 12
    statusLabel.Font = Enum.Font.GothamBold
    statusLabel.TextWrapped = true
    statusLabel.Parent = mainContainer

    -- Контейнер для функций (появится после активации)
    local functionsContainer = Instance.new("Frame")
    functionsContainer.Size = UDim2.new(0.8, 0, 0, 200)
    functionsContainer.Position = UDim2.new(0.1, 0, 0, 190)
    functionsContainer.BackgroundTransparency = 1
    functionsContainer.Visible = false
    functionsContainer.Parent = mainContainer

    -- Функция создания кнопок
    local function createFunctionButton(text, yPos, callback)
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, 0, 0, 30)
        button.Position = UDim2.new(0, 0, 0, yPos)
        button.Text = text
        button.BackgroundColor3 = Color3.fromRGB(60, 70, 80)
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        button.TextSize = 11
        button.Font = Enum.Font.Gotham
        button.Parent = functionsContainer
        
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 4)
        corner.Parent = button
        
        button.MouseButton1Click:Connect(callback)
        
        -- Эффекты при наведении
        button.MouseEnter:Connect(function()
            button.BackgroundColor3 = Color3.fromRGB(80, 90, 100)
        end)
        
        button.MouseLeave:Connect(function()
            button.BackgroundColor3 = Color3.fromRGB(60, 70, 80)
        end)
        
        return button
    end

    -- Обработчик активации
    activateBtn.MouseButton1Click:Connect(function()
        local key = keyInput.Text:upper():gsub("%s+", "")
        if key == "" then
            statusLabel.Text = "❌ Введите ключ!"
            return
        end
        
        local success, message = KeySystem:Validate(key)
        if success then
            statusLabel.Text = "✅ " .. message
            activationSection.Visible = false
            functionsContainer.Visible = true
            NDSPro.IsActive = true
            
            -- Создаем кнопки функций
            createFunctionButton("🛡️ Режим Бога", 0, function()
                NDSPro:ToggleGodMode()
            end)
            
            createFunctionButton("🏃‍♂️ Ускорение", 35, function()
                NDSPro:ToggleSpeedBoost()
            end)
            
            createFunctionButton("🪂 Нет урона от падения", 70, function()
                NDSPro:ToggleNoFallDamage()
            end)
            
            createFunctionButton("👁️ ESP игроков", 105, function()
                NDSPro:ToggleESP()
            end)
            
            createFunctionButton("🤖 Авто-выживание", 140, function()
                NDSPro:ToggleAutoSurvive()
            end)
            
        else
            statusLabel.Text = "❌ " .. message
        end
    end)

    -- Горячие клавиши
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.Insert then
            mainContainer.Visible = not mainContainer.Visible
        elseif input.KeyCode == Enum.KeyCode.F1 then
            if NDSPro.IsActive then
                NDSPro:ToggleGodMode()
            end
        end
    end)

    self.MainContainer = mainContainer
end

-- 🚀 Инициализация
NDSPro:CreateUI()

-- Обработчики персонажа
player.CharacterAdded:Connect(function(character)
    if NDSPro.IsActive then
        wait(2)
        -- Автоматически применяем настройки к новому персонажу
        if NDSPro.SpeedBoost then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = 50
            end
        end
    end
end)

print("🌋 NDS PRO загружен!")
print("📢 Получите ключ: discord.gg/ndspro")
print("🔑 Ключ: NDS-PRO-2024-VIP-ACCESS")
print("📋 Горячие клавиши: Insert - меню, F1 - режим бога")
