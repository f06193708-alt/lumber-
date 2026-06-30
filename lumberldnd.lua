-- Lumber Tycoon 2 - Mobile Auto Oak Farm
-- Для Delta Executor (телефон)
-- Нажмите на галочку ✅ в левом верхнем углу

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("Lumber Tycoon 2", "DarkTheme")

-- Переменные
local AutoFarm = false
local TreeTarget = nil
local Player = game.Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")
local MenuVisible = false

-- СОЗДАНИЕ КНОПКИ-ГАЛОЧКИ ДЛЯ ТЕЛЕФОНА
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

local ToggleButton = Instance.new("TextButton")
ToggleButton.Parent = ScreenGui
ToggleButton.Size = UDim2.new(0, 60, 0, 60)
ToggleButton.Position = UDim2.new(0, 10, 0, 10) -- Левый верхний угол
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
ToggleButton.BackgroundTransparency = 0.2
ToggleButton.Text = "✅"
ToggleButton.TextSize = 35
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.BorderSizePixel = 0
ToggleButton.ZIndex = 999

-- Сглаживание углов
local UICorner = Instance.new("UICorner")
UICorner.Parent = ToggleButton
UICorner.CornerRadius = UDim.new(1, 0)

-- Эффект нажатия
ToggleButton.MouseButton1Click:Connect(function()
    if Window.Visible then
        Window:ToggleVisibility(false)
    else
        Window:ToggleVisibility(true)
    end
end)

-- Функция поиска ближайшего дуба
function FindNearestOak()
    local nearest = nil
    local shortestDist = math.huge
    
    for _, tree in pairs(workspace:GetDescendants()) do
        if tree:IsA("Model") and tree.Name:lower():find("oak") then
            local pos = tree:FindFirstChild("Position") or tree:FindFirstChild("Head")
            if pos then
                local dist = (RootPart.Position - pos.Position).magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    nearest = tree
                end
            end
        end
    end
    return nearest
end

-- Функция рубки
function ChopTree()
    if not TreeTarget then return end
    
    local tool = Player.Backpack:FindFirstChild("Rukiryaxe") or Player.Character:FindFirstChild("Rukiryaxe")
    if not tool then
        for _, item in pairs(Player.Backpack:GetChildren()) do
            if item:IsA("Tool") and (item.Name:lower():find("axe") or item.Name:lower():find("topor")) then
                tool = item
                break
            end
        end
    end
    
    if tool then
        game:GetService("ReplicatedStorage"):WaitForChild("ToolActivation"):FireServer(tool, "Activate")
        wait(0.1)
        game:GetService("ReplicatedStorage"):WaitForChild("ToolActivation"):FireServer(tool, "Deactivate")
    end
end

-- Основной цикл фарма
spawn(function()
    while true do
        wait(0.1)
        if AutoFarm then
            TreeTarget = FindNearestOak()
            
            if TreeTarget then
                local treePos = TreeTarget:FindFirstChild("Position")
                if treePos then
                    -- Подход к дереву
                    game:GetService("ReplicatedStorage"):WaitForChild("RemoteHarvest"):FireServer("Swing", TreeTarget)
                    
                    -- Рубка
                    for i = 1, 3 do
                        ChopTree()
                        wait(0.2)
                    end
                end
            else
                wait(1)
            end
        end
    end
end)

-- СОЗДАНИЕ МЕНЮ
local MainTab = Window:NewTab("🌳 Фарм")
local MainSection = MainTab:NewSection("Авто рубка")

-- Кнопка с индикацией включения
local FarmButton = MainSection:NewButton("🔘 ВКЛ/ВЫКЛ фарм", "Нажмите для активации", function()
    AutoFarm = not AutoFarm
    if AutoFarm then
        ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        ToggleButton.Text = "🟢"
        print("✅ Авто рубка дуба ВКЛЮЧЕНА")
    else
        ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
        ToggleButton.Text = "✅"
        print("⛔ Авто рубка дуба ВЫКЛЮЧЕНА")
    end
end)

MainSection:NewButton("📌 Телепорт к дубу", "Переместиться к ближайшему дубу", function()
    local target = FindNearestOak()
    if target then
        local pos = target:FindFirstChild("Position")
        if pos then
            RootPart.CFrame = CFrame.new(pos.Position + Vector3.new(0, 2, 3))
            print("✨ Телепорт выполнен!")
        end
    else
        print("❌ Дуб не найден!")
    end
end)

-- Вкладка с настройками
local SettingsTab = Window:NewTab("⚙️ Настройки")
local SettingsSection = SettingsTab:NewSection("Параметры")

SettingsSection:NewSlider("🏃 Скорость", "Скорость ходьбы", 16, 100, function(s)
    Humanoid.WalkSpeed = s
end)

SettingsSection:NewSlider("⬆️ Прыжок", "Сила прыжка", 50, 300, function(j)
    Humanoid.JumpPower = j
end)

SettingsSection:NewButton("🔄 Сброс персонажа", "Респавн", function()
    Player:LoadCharacter()
end)

-- Вкладка с информацией
local InfoTab = Window:NewTab("ℹ️ Инфо")
local InfoSection = InfoTab:NewSection("О скрипте")

InfoSection:NewLabel("🌲 Lumber Tycoon 2")
InfoSection:NewLabel("📱 Мобильная версия")
InfoSection:NewLabel("✅ Нажмите на галочку")
InfoSection:NewLabel("для открытия меню")
InfoSection:NewLabel("🎯 Авто-рубка: ДУБ")

-- Статус-бар (меняет цвет кнопки при активации)
spawn(function()
    while true do
        wait(0.5)
        if AutoFarm then
            ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
            ToggleButton.Text = "🟢"
        else
            ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
            ToggleButton.Text = "✅"
        end
    end
end)

print("✅ Скрипт загружен!")
print("📍 Нажмите на ✅ в левом верхнем углу")
