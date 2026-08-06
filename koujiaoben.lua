--[[
    ════════════════════════════════════════════════════════════
    📱 Delta 注入器 - 终极外挂菜单 v2.0
    适配：Delta Injector (Android/iOS)
    功能分区：战斗 | 视觉 | 移动 | 玩家 | 世界 | 杂项 | 设置
    ════════════════════════════════════════════════════════════
]]

-- ============================================================
--  Delta 环境检测
-- ============================================================

local isDelta = pcall(function() return delta end)
local isArceusX = pcall(function() return arceus end)
local isHydrogen = pcall(function() return hydrogen end)

print("[Delta] 注入器检测: " .. (isDelta and "✅ Delta" or isArceusX and "Arceus X" or isHydrogen and "Hydrogen" or "未知"))

-- Delta 专用函数
local function DeltaTap(x, y)
    if isDelta then
        delta.tap(x, y)
    elseif isArceusX then
        arceus.tap(x, y)
    elseif isHydrogen then
        hydrogen.tap(x, y)
    else
        -- 通用方法
        local VirtualInputManager = game:GetService("VirtualInputManager")
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0)
    end
end

-- Delta 专用：获取屏幕尺寸
local function GetViewportSize()
    return workspace.CurrentCamera.ViewportSize
end

-- ============================================================
--  服务引用
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- ============================================================
--  工具函数
-- ============================================================

local function GetClosestEnemy()
    local closest = nil
    local closestDist = math.huge
    local char = LocalPlayer.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local enemyRoot = player.Character:FindFirstChild("HumanoidRootPart")
            if enemyRoot then
                local dist = (root.Position - enemyRoot.Position).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closest = player
                end
            end
        end
    end
    return closest
end

local function GetAllEnemies()
    local enemies = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            table.insert(enemies, player)
        end
    end
    return enemies
end

local function GetHumanoid(character)
    return character:FindFirstChildOfClass("Humanoid")
end

local function GetScreenCenter()
    local size = GetViewportSize()
    return size.X / 2, size.Y / 2
end

-- ============================================================
--  Delta 专用：创建 UI（使用 ScreenGui）
-- ============================================================

-- 创建主 GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Delta_Menu"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

-- 保护 GUI（Delta 专用）
if isDelta and delta.protect_gui then
    delta.protect_gui(ScreenGui)
end

-- ============================================================
--  功能状态存储
-- ============================================================

local Features = {
    -- Combat
    Aimbot = { enabled = false, targetPart = "Head", fov = 120, smoothness = 5 },
    AutoShoot = { enabled = false, delay = 0.1 },
    OneTap = { enabled = false },
    NoRecoil = { enabled = false },
    InfiniteAmmo = { enabled = false },
    
    -- Visuals
    ESP = { enabled = false },
    BoxESP = { enabled = false, color = Color3.new(0, 1, 0) },
    NameESP = { enabled = false },
    HealthBar = { enabled = false },
    WallHack = { enabled = false, transparency = 0.3 },
    FOVChanger = { enabled = false, value = 120 },
    Brightness = { enabled = false, value = 1 },
    
    -- Movement
    Fly = { enabled = false, speed = 30 },
    Speed = { enabled = false, value = 30 },
    SuperJump = { enabled = false, power = 100 },
    Noclip = { enabled = false },
    AutoWalk = { enabled = false },
    Teleport = { enabled = false },
    
    -- Player
    GodMode = { enabled = false },
    InfiniteStamina = { enabled = false },
    SetHealth = { enabled = false, value = 100 },
    
    -- World
    TimeChanger = { enabled = false, value = 12 },
    ClearFog = { enabled = false },
    DeleteParts = { enabled = false },
    
    -- Misc
    AutoFarm = { enabled = false },
    AutoRespawn = { enabled = false },
    AntiAFK = { enabled = false },
    SpamChat = { enabled = false, message = "Hello!", delay = 5 },
}

-- ============================================================
--  创建 Delta 菜单 UI
-- ============================================================

-- 主框架
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 350, 0, 500)
MainFrame.Position = UDim2.new(0.5, -175, 0.5, -250)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BackgroundTransparency = 0.05
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

-- 圆角 (用 UICorner)
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = MainFrame

-- 标题栏
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 45)
TitleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = TitleBar

-- 标题文字
local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, -60, 1, 0)
TitleText.Position = UDim2.new(0, 15, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "⚡ Delta 外挂菜单"
TitleText.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleText.TextSize = 18
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Font = Enum.Font.GothamBold
TitleText.Parent = TitleBar

-- 关闭按钮
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 40, 0, 40)
CloseBtn.Position = UDim2.new(1, -45, 0, 2)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
CloseBtn.TextSize = 22
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TitleBar
CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
    -- 同时切换ESP显示
    if Features.ESP.enabled then
        ToggleESP(Features.ESP.enabled)
    end
end)

-- 标签页容器
local TabContainer = Instance.new("Frame")
TabContainer.Size = UDim2.new(1, 0, 0, 40)
TabContainer.Position = UDim2.new(0, 0, 0, 45)
TabContainer.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
TabContainer.BorderSizePixel = 0
TabContainer.Parent = MainFrame

-- 内容容器 (滚动)
local ContentContainer = Instance.new("ScrollingFrame")
ContentContainer.Size = UDim2.new(1, 0, 1, -85)
ContentContainer.Position = UDim2.new(0, 0, 0, 85)
ContentContainer.BackgroundTransparency = 1
ContentContainer.BorderSizePixel = 0
ContentContainer.ScrollBarThickness = 4
ContentContainer.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 120)
ContentContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentContainer.Parent = MainFrame

-- ============================================================
--  标签页系统
-- ============================================================

local Tabs = {}
local CurrentTab = nil

local function CreateTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 50, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = icon
    btn.TextColor3 = Color3.fromRGB(180, 180, 200)
    btn.TextSize = 18
    btn.Font = Enum.Font.GothamBold
    btn.Parent = TabContainer
    
    -- 标签文字（小字显示在图标下）
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 14)
    label.Position = UDim2.new(0, 0, 1, -14)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(150, 150, 170)
    label.TextSize = 9
    label.Font = Enum.Font.Gotham
    label.Parent = btn
    
    -- 选中指示器
    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 30, 0, 3)
    indicator.Position = UDim2.new(0.5, -15, 1, -3)
    indicator.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.Parent = btn
    
    local tabContent = Instance.new("Frame")
    tabContent.Size = UDim2.new(1, 0, 0, 0)
    tabContent.BackgroundTransparency = 1
    tabContent.Visible = false
    tabContent.Parent = ContentContainer
    
    local tabData = {
        button = btn,
        indicator = indicator,
        content = tabContent,
        elements = {},
        height = 0,
    }
    
    btn.MouseButton1Click:Connect(function()
        SwitchTab(tabData)
    end)
    
    return tabData
end

local function SwitchTab(tabData)
    for _, t in pairs(Tabs) do
        t.content.Visible = false
        t.indicator.Visible = false
        t.button.TextColor3 = Color3.fromRGB(180, 180, 200)
    end
    tabData.content.Visible = true
    tabData.indicator.Visible = true
    tabData.button.TextColor3 = Color3.fromRGB(255, 255, 255)
    CurrentTab = tabData
    UpdateCanvasSize()
end

local function UpdateCanvasSize()
    local maxHeight = 0
    for _, tab in pairs(Tabs) do
        if tab.content.Visible then
            maxHeight = math.max(maxHeight, tab.height)
        end
    end
    ContentContainer.CanvasSize = UDim2.new(0, 0, 0, maxHeight + 20)
end

-- ============================================================
--  UI 元素创建函数
-- ============================================================

local function AddSection(tab, title)
    local section = Instance.new("Frame")
    section.Size = UDim2.new(1, -20, 0, 40)
    section.Position = UDim2.new(0, 10, 0, tab.height)
    section.BackgroundTransparency = 1
    section.Parent = tab.content
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = title
    label.TextColor3 = Color3.fromRGB(150, 150, 200)
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.GothamBold
    label.Parent = section
    
    tab.height = tab.height + 45
    return section
end

local function AddToggle(tab, text, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -20, 0, 35)
    frame.Position = UDim2.new(0, 10, 0, tab.height)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    frame.BackgroundTransparency = 0.5
    frame.BorderSizePixel = 0
    frame.Parent = tab.content
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 240)
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.Parent = frame
    
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 50, 0, 25)
    toggleBtn.Position = UDim2.new(1, -60, 0.5, -12.5)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    toggleBtn.Text = default and "ON" or "OFF"
    toggleBtn.TextColor3 = default and Color3.fromRGB(0, 255, 150) or Color3.fromRGB(255, 100, 100)
    toggleBtn.TextSize = 11
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.BorderSizePixel = 0
    toggleBtn.Parent = frame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 12)
    btnCorner.Parent = toggleBtn
    
    local state = default
    toggleBtn.MouseButton1Click:Connect(function()
        state = not state
        toggleBtn.Text = state and "ON" or "OFF"
        toggleBtn.BackgroundColor3 = state and Color3.fromRGB(0, 150, 80) or Color3.fromRGB(60, 60, 70)
        toggleBtn.TextColor3 = state and Color3.fromRGB(0, 255, 150) or Color3.fromRGB(255, 100, 100)
        if callback then callback(state) end
    end)
    
    if default and callback then callback(true) end
    
    tab.height = tab.height + 40
    return { setState = function(s) state = s end }
end

local function AddSlider(tab, text, min, max, default, suffix, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -20, 0, 50)
    frame.Position = UDim2.new(0, 10, 0, tab.height)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    frame.BackgroundTransparency = 0.5
    frame.BorderSizePixel = 0
    frame.Parent = tab.content
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 0, 18)
    label.Position = UDim2.new(0, 10, 0, 2)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 240)
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.Parent = frame
    
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0.3, 0, 0, 18)
    valueLabel.Position = UDim2.new(0.7, 0, 0, 2)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default) .. (suffix or "")
    valueLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
    valueLabel.TextSize = 12
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Font = Enum.Font.Gotham
    valueLabel.Parent = frame
    
    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(0.9, 0, 0, 4)
    slider.Position = UDim2.new(0.05, 0, 1, -12)
    slider.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    slider.BorderSizePixel = 0
    slider.Parent = frame
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    fill.BorderSizePixel = 0
    fill.Parent = slider
    
    local value = default
    local dragging = false
    
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    
    slider.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    
    slider.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.Touch then
            local pos = input.Position.X / slider.AbsoluteSize.X
            pos = math.clamp(pos, 0, 1)
            value = min + (max - min) * pos
            value = math.round(value * 100) / 100
            fill.Size = UDim2.new(pos, 0, 1, 0)
            valueLabel.Text = tostring(value) .. (suffix or "")
            if callback then callback(value) end
        end
    end)
    
    if default and callback then callback(default) end
    
    tab.height = tab.height + 55
    return { setValue = function(v) value = v end }
end

local function AddDropdown(tab, text, options, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -20, 0, 40)
    frame.Position = UDim2.new(0, 10, 0, tab.height)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    frame.BackgroundTransparency = 0.5
    frame.BorderSizePixel = 0
    frame.Parent = tab.content
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 240)
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.Parent = frame
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 100, 0, 28)
    btn.Position = UDim2.new(1, -110, 0.5, -14)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    btn.Text = default or options[1]
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.Gotham
    btn.BorderSizePixel = 0
    btn.Parent = frame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn
    
    local current = default or options[1]
    local index = 1
    for i, opt in ipairs(options) do
        if opt == current then index = i break end
    end
    
    btn.MouseButton1Click:Connect(function()
        index = index % #options + 1
        current = options[index]
        btn.Text = current
        if callback then callback(current) end
    end)
    
    if callback then callback(current) end
    
    tab.height = tab.height + 45
    return { setValue = function(v) current = v; btn.Text = v end }
end

local function AddButton(tab, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 40)
    btn.Position = UDim2.new(0, 10, 0, tab.height)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
    btn.Font = Enum.Font.Gotham
    btn.BorderSizePixel = 0
    btn.Parent = tab.content
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)
    
    tab.height = tab.height + 45
    return btn
end

local function AddLabel(tab, text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 25)
    label.Position = UDim2.new(0, 10, 0, tab.height)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(180, 180, 200)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.Parent = tab.content
    
    tab.height = tab.height + 30
    return label
end

local function AddSeparator(tab)
    local sep = Instance.new("Frame")
    sep.Size = UDim2.new(0.9, 0, 0, 1)
    sep.Position = UDim2.new(0.05, 0, 0, tab.height)
    sep.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    sep.BorderSizePixel = 0
    sep.Parent = tab.content
    
    tab.height = tab.height + 10
    return sep
end

-- ============================================================
--  创建标签页
-- ============================================================

local tabs = {}

tabs.combat = CreateTab("战斗", "⚔️")
tabs.visual = CreateTab("视觉", "👁️")
tabs.movement = CreateTab("移动", "🏃")
tabs.player = CreateTab("玩家", "👤")
tabs.world = CreateTab("世界", "🌍")
tabs.misc = CreateTab("杂项", "🎯")
tabs.settings = CreateTab("设置", "⚙️")

-- ============================================================
--  战斗 Tab
-- ============================================================

local combatSec1 = AddSection(tabs.combat, "🎯 瞄准辅助")
local combatSec2 = AddSection(tabs.combat, "💥 攻击增强")

AddToggle(tabs.combat, "自动瞄准 (Aimbot)", false, function(enabled)
    Features.Aimbot.enabled = enabled
    if enabled then
        StartAimbot()
    else
        StopAimbot()
    end
end)

AddDropdown(tabs.combat, "瞄准部位", {"Head", "Torso", "HumanoidRootPart"}, "Head", function(option)
    Features.Aimbot.targetPart = option
end)

AddSlider(tabs.combat, "瞄准范围 (FOV)", 10, 360, 120, "°", function(value)
    Features.Aimbot.fov = value
end)

AddSlider(tabs.combat, "平滑度", 1, 20, 5, "", function(value)
    Features.Aimbot.smoothness = value
end)

AddToggle(tabs.combat, "自动射击 (AutoShoot)", false, function(enabled)
    Features.AutoShoot.enabled = enabled
    if enabled then
        StartAutoShoot()
    else
        StopAutoShoot()
    end
end)

AddSlider(tabs.combat, "射击延迟", 0.01, 1, 0.1, "s", function(value)
    Features.AutoShoot.delay = value
end)

AddToggle(tabs.combat, "一击必杀 (OneTap)", false, function(enabled)
    Features.OneTap.enabled = enabled
    print("⚠️ OneTap 需要针对具体游戏实现")
end)

AddToggle(tabs.combat, "无后坐力", false, function(enabled)
    Features.NoRecoil.enabled = enabled
    print("⚠️ NoRecoil 需要针对具体游戏实现")
end)

AddToggle(tabs.combat, "无限弹药", false, function(enabled)
    Features.InfiniteAmmo.enabled = enabled
    print("⚠️ InfiniteAmmo 需要针对具体游戏实现")
end)

-- ============================================================
--  视觉 Tab
-- ============================================================

local visualSec1 = AddSection(tabs.visual, "👁️ ESP透视")
local visualSec2 = AddSection(tabs.visual, "🌌 世界视觉")

AddToggle(tabs.visual, "启用 ESP", false, function(enabled)
    Features.ESP.enabled = enabled
    if enabled then
        StartESP()
    else
        StopESP()
    end
end)

AddToggle(tabs.visual, "方框透视", false, function(enabled)
    Features.BoxESP.enabled = enabled
end)

AddToggle(tabs.visual, "名字显示", false, function(enabled)
    Features.NameESP.enabled = enabled
end)

AddToggle(tabs.visual, "血量条", false, function(enabled)
    Features.HealthBar.enabled = enabled
end)

AddColorPicker(tabs.visual, "ESP 颜色", Color3.new(0, 1, 0), function(color)
    Features.BoxESP.color = color
end)

AddToggle(tabs.visual, "透視 (WallHack)", false, function(enabled)
    Features.WallHack.enabled = enabled
    ToggleWallHack(enabled)
end)

AddSlider(tabs.visual, "透視透明度", 0, 10, 3, "", function(value)
    Features.WallHack.transparency = value / 10
    if Features.WallHack.enabled then
        ToggleWallHack(true)
    end
end)

AddToggle(tabs.visual, "视距修改 (FOV)", false, function(enabled)
    Features.FOVChanger.enabled = enabled
    if enabled then
        Camera.FieldOfView = Features.FOVChanger.value
    else
        Camera.FieldOfView = 70
    end
end)

AddSlider(tabs.visual, "FOV 数值", 20, 180, 120, "°", function(value)
    Features.FOVChanger.value = value
    if Features.FOVChanger.enabled then
        Camera.FieldOfView = value
    end
end)

-- ============================================================
--  移动 Tab
-- ============================================================

local moveSec1 = AddSection(tabs.movement, "🚀 飞行/加速")
local moveSec2 = AddSection(tabs.movement, "🪄 特殊移动")

AddToggle(tabs.movement, "飞行 (Fly)", false, function(enabled)
    Features.Fly.enabled = enabled
    if enabled then
        StartFly()
    else
        StopFly()
    end
end)

AddSlider(tabs.movement, "飞行速度", 10, 150, 30, "", function(value)
    Features.Fly.speed = value
end)

AddToggle(tabs.movement, "加速 (Speed)", false, function(enabled)
    Features.Speed.enabled = enabled
    local char = LocalPlayer.Character
    if char then
        local humanoid = GetHumanoid(char)
        if humanoid then
            humanoid.WalkSpeed = enabled and Features.Speed.value or 16
        end
    end
end)

AddSlider(tabs.movement, "加速数值", 16, 250, 50, "", function(value)
    Features.Speed.value = value
    if Features.Speed.enabled then
        local char = LocalPlayer.Character
        if char then
            local humanoid = GetHumanoid(char)
            if humanoid then
                humanoid.WalkSpeed = value
            end
        end
    end
end)

AddToggle(tabs.movement, "跳跃增强", false, function(enabled)
    Features.SuperJump.enabled = enabled
    local char = LocalPlayer.Character
    if char then
        local humanoid = GetHumanoid(char)
        if humanoid then
            humanoid.JumpPower = enabled and Features.SuperJump.power or 50
        end
    end
end)

AddSlider(tabs.movement, "跳跃力量", 50, 500, 100, "", function(value)
    Features.SuperJump.power = value
    if Features.SuperJump.enabled then
        local char = LocalPlayer.Character
        if char then
            local humanoid = GetHumanoid(char)
            if humanoid then
                humanoid.JumpPower = value
            end
        end
    end
end)

AddToggle(tabs.movement, "穿墙 (Noclip)", false, function(enabled)
    Features.Noclip.enabled = enabled
    if enabled then
        StartNoclip()
    else
        StopNoclip()
    end
end)

AddToggle(tabs.movement, "自动行走", false, function(enabled)
    Features.AutoWalk.enabled = enabled
    if enabled then
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.W, false, game)
    else
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.W, false, game)
    end
end)

AddButton(tabs.movement, "📍 瞬移到鼠标位置", function()
    local target = Mouse.Hit.Position
    local char = LocalPlayer.Character
    if char then
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = CFrame.new(target)
        end
    end
end)

-- ============================================================
--  玩家 Tab
-- ============================================================

local playerSec1 = AddSection(tabs.player, "👤 玩家功能")

AddToggle(tabs.player, "无敌模式 (GodMode)", false, function(enabled)
    Features.GodMode.enabled = enabled
    local char = LocalPlayer.Character
    if char then
        local humanoid = GetHumanoid(char)
        if humanoid then
            if enabled then
                humanoid.MaxHealth = math.huge
                humanoid.Health = math.huge
                humanoid.BreakJointsOnDeath = false
            else
                humanoid.MaxHealth = 100
                humanoid.Health = 100
                humanoid.BreakJointsOnDeath = true
            end
        end
    end
end)

AddToggle(tabs.player, "无限体力", false, function(enabled)
    Features.InfiniteStamina.enabled = enabled
    print("⚠️ 无限体力需要针对具体游戏实现")
end)

AddSlider(tabs.player, "设置血量", 1, 100, 100, "", function(value)
    local char = LocalPlayer.Character
    if char then
        local humanoid = GetHumanoid(char)
        if humanoid then
            humanoid.Health = math.min(value, humanoid.MaxHealth)
        end
    end
end)

-- ============================================================
--  世界 Tab
-- ============================================================

local worldSec1 = AddSection(tabs.world, "🌍 世界功能")

AddToggle(tabs.world, "清除雾霾", false, function(enabled)
    Features.ClearFog.enabled = enabled
    if enabled then
        Lighting.FogEnd = 999999
        Lighting.FogStart = 0
    else
        Lighting.FogEnd = 100000
        Lighting.FogStart = 0
    end
end)

AddSlider(tabs.world, "修改时间", 0, 24, 12, ":00", function(value)
    Lighting.ClockTime = value
end)

AddButton(tabs.world, "🗑️ 删除点击的物体", function()
    local target = Mouse.Target
    if target and target:IsA("BasePart") then
        target:Destroy()
    end
end)

-- ============================================================
--  杂项 Tab
-- ============================================================

local miscSec1 = AddSection(tabs.misc, "🎯 杂项功能")

AddToggle(tabs.misc, "自动收割 (AutoFarm)", false, function(enabled)
    Features.AutoFarm.enabled = enabled
    print("⚠️ AutoFarm 需要针对具体游戏实现")
end)

AddToggle(tabs.misc, "自动重生", false, function(enabled)
    Features.AutoRespawn.enabled = enabled
    if enabled then
        local char = LocalPlayer.Character
        if char then
            local humanoid = GetHumanoid(char)
            if humanoid then
                humanoid:GetPropertyChangedSignal("Health"):Connect(function()
                    if humanoid.Health <= 0 then
                        task.wait(2)
                        LocalPlayer:LoadCharacter()
                    end
                end)
            end
        end
    end
end)

AddToggle(tabs.misc, "反AFK", false, function(enabled)
    Features.AntiAFK.enabled = enabled
    if enabled then
        StartAntiAFK()
    else
        StopAntiAFK()
    end
end)

AddToggle(tabs.misc, "聊天刷屏", false, function(enabled)
    Features.SpamChat.enabled = enabled
    if enabled then
        StartSpamChat()
    else
        StopSpamChat()
    end
end)

AddInput(tabs.misc, "刷屏消息", "Hello!", function(text)
    Features.SpamChat.message = text
end)

-- ============================================================
--  设置 Tab
-- ============================================================

local setSec1 = AddSection(tabs.settings, "⚙️ UI 设置")

AddToggle(tabs.settings, "显示菜单", true, function(enabled)
    MainFrame.Visible = enabled
end)

AddSlider(tabs.settings, "UI 透明度", 0, 10, 5, "", function(value)
    local trans = value / 10
    MainFrame.BackgroundTransparency = trans
end)

AddButton(tabs.settings, "🔄 重新加载脚本", function()
    -- 重载功能
    for _, v in pairs(Features) do
        if type(v) == "table" and v.enabled ~= nil then
            v.enabled = false
        end
    end
    print("✅ 已重置所有功能")
end)

AddButton(tabs.settings, "❌ 关闭所有功能", function()
    -- 关闭所有功能
    for name, feature in pairs(Features) do
        if type(feature) == "table" and feature.enabled ~= nil then
            feature.enabled = false
        end
    end
    -- 清理ESP
    StopESP()
    StopFly()
    StopNoclip()
    StopAimbot()
    StopAutoShoot()
    StopAntiAFK()
    StopSpamChat()
    print("✅ 已关闭所有功能")
end)

AddLabel(tabs.settings, "─────────────────────────")
AddLabel(tabs.settings, "📱 Delta 注入器专用版")
AddLabel(tabs.settings, "⚡ 版本 2.0")
AddLabel(tabs.settings, "💡 三指双击切换菜单")

-- ============================================================
--  功能实现函数
-- ============================================================

-- ─── Aimbot ──────────────────────────────────────────────────

local aimbotConnection

function StartAimbot()
    if aimbotConnection then
        aimbotConnection:Disconnect()
        aimbotConnection = nil
    end
    
    aimbotConnection = RunService.RenderStepped:Connect(function()
        if not Features.Aimbot.enabled then return end
        
        local target = GetClosestEnemy()
        if not target or not target.Character then return end
        
        local targetPart = target.Character:FindFirstChild(Features.Aimbot.targetPart)
        if not targetPart then return end
        
        local char = LocalPlayer.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        
        local screenPos, onScreen = Camera:WorldToScreenPoint(targetPart.Position)
        if not onScreen then return end
        
        local cx, cy = GetScreenCenter()
        local dist = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(cx, cy)).Magnitude
        if dist > Features.Aimbot.fov then return end
        
        -- 平滑瞄准
        local lookAt = CFrame.new(root.Position, targetPart.Position)
        local lerpFactor = 1 / Features.Aimbot.smoothness
        root.CFrame = root.CFrame:Lerp(lookAt, math.min(lerpFactor, 1))
    end)
end

function StopAimbot()
    if aimbotConnection then
        aimbotConnection:Disconnect()
        aimbotConnection = nil
    end
end

-- ─── AutoShoot ──────────────────────────────────────────────

local shootConnection

function StartAutoShoot()
    if shootConnection then
        shootConnection:Disconnect()
        shootConnection = nil
    end
    
    shootConnection = RunService.RenderStepped:Connect(function()
        if not Features.AutoShoot.enabled then return end
        local target = GetClosestEnemy()
        if target and target.Character then
            local cx, cy = GetScreenCenter()
            DeltaTap(cx, cy)
            task.wait(Features.AutoShoot.delay)
        end
    end)
end

function StopAutoShoot()
    if shootConnection then
        shootConnection:Disconnect()
        shootConnection = nil
    end
end

-- ─── ESP ─────────────────────────────────────────────────────

local espObjects = {}
local espConnections = {}
local espGui

function StartESP()
    if espGui then
        espGui:Destroy()
        espGui = nil
    end
    
    espGui = Instance.new("ScreenGui")
    espGui.Name = "Delta_ESP"
    espGui.Parent = CoreGui
    espGui.ResetOnSpawn = false
    
    if isDelta and delta.protect_gui then
        delta.protect_gui(espGui)
    end
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            CreateESPFrame(player)
        end
    end
    
    local conn1 = Players.PlayerAdded:Connect(function(player)
        task.wait(0.5)
        if player ~= LocalPlayer then
            CreateESPFrame(player)
        end
    end)
    table.insert(espConnections, conn1)
    
    local conn2 = RunService.RenderStepped:Connect(UpdateESP)
    table.insert(espConnections, conn2)
end

function CreateESPFrame(player)
    local frame = Instance.new("Frame")
    frame.Name = player.Name .. "_ESP"
    frame.Size = UDim2.new(0, 100, 0, 150)
    frame.BackgroundTransparency = 0.7
    frame.BackgroundColor3 = Features.BoxESP.color
    frame.BorderSizePixel = 1
    frame.BorderColor3 = Color3.new(1, 1, 1)
    frame.Visible = false
    frame.Parent = espGui
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0, 20)
    nameLabel.Position = UDim2.new(0, 0, 1, 5)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.new(1, 1, 1)
    nameLabel.TextSize = 12
    nameLabel.Font = Enum.Font.Gotham
    nameLabel.Parent = frame
    
    local healthBar = Instance.new("Frame")
    healthBar.Size = UDim2.new(1, 0, 0, 4)
    healthBar.Position = UDim2.new(0, 0, 1, 25)
    healthBar.BackgroundColor3 = Color3.new(0, 1, 0)
    healthBar.Parent = frame
    
    local data = {
        frame = frame,
        nameLabel = nameLabel,
        healthBar = healthBar,
        player = player,
    }
    table.insert(espObjects, data)
    return data
end

function UpdateESP()
    for _, data in ipairs(espObjects) do
        local player = data.player
        local char = player.Character
        if not char then
            data.frame.Visible = false
            continue
        end
        
        local root = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        if not root or not head then
            data.frame.Visible = false
            continue
        end
        
        local rootPos, onScreen = Camera:WorldToScreenPoint(root.Position)
        if not onScreen then
            data.frame.Visible = false
            continue
        end
        
        local headPos = Camera:WorldToScreenPoint(head.Position)
        local height = math.abs(headPos.Y - rootPos.Y) * 2
        local width = height * 0.6
        
        data.frame.Position = UDim2.new(0, rootPos.X - width/2, 0, rootPos.Y - height)
        data.frame.Size = UDim2.new(0, width, 0, height)
        data.frame.Visible = Features.BoxESP.enabled
        data.frame.BackgroundColor3 = Features.BoxESP.color
        
        local humanoid = GetHumanoid(char)
        if humanoid then
            local healthPercent = humanoid.Health / humanoid.MaxHealth
            data.healthBar.Size = UDim2.new(healthPercent, 0, 1, 0)
            data.healthBar.BackgroundColor3 = healthPercent > 0.5 and Color3.new(0, 1, 0) or 
                                              healthPercent > 0.25 and Color3.new(1, 1, 0) or 
                                              Color3.new(1, 0, 0)
        end
        
        data.nameLabel.Visible = Features.NameESP.enabled
    end
end

function StopESP()
    if espGui then
        espGui:Destroy()
        espGui = nil
    end
    espObjects = {}
    for _, conn in ipairs(espConnections) do
        pcall(function() conn:Disconnect() end)
    end
    espConnections = {}
end

-- ─── WallHack ───────────────────────────────────────────────

function ToggleWallHack(enabled)
    local transparency = Features.WallHack.transparency
    for _, part in ipairs(Workspace:GetDescendants()) do
        if part:IsA("BasePart") and part.Transparency ~= nil then
            if enabled then
                part.LocalTransparencyModifier = transparency
            else
                part.LocalTransparencyModifier = 0
            end
        end
    end
end

-- ─── Fly ────────────────────────────────────────────────────

local flyConnection

function StartFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    
    local char = LocalPlayer.Character
    if char then
        local humanoid = GetHumanoid(char)
        if humanoid then
            humanoid.PlatformStand = true
        end
    end
    
    flyConnection = RunService.RenderStepped:Connect(function()
        if not Features.Fly.enabled then return end
        local char = LocalPlayer.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        
        local moveDirection = Vector3.new(0, 0, 0)
        local speed = Features.Fly.speed
        
        -- 使用触摸控制
        local touches = UserInputService:GetTouchPositions()
        if #touches > 0 then
            local touch = touches[1]
            local cx, cy = GetScreenCenter()
            local dx = (touch.X - cx) / cx
            local dy = (touch.Y - cy) / cy
            
            if touch.X < cx then
                moveDirection = Camera.CFrame.LookVector * -dy + Camera.CFrame.RightVector * dx
            else
                moveDirection = Vector3.new(0, -dy, 0) * speed / 2
            end
            
            if moveDirection.Magnitude > 0 then
                moveDirection = moveDirection.Unit * speed
                root.Velocity = moveDirection
            else
                root.Velocity = Vector3.new(0, 0, 0)
            end
        end
    end)
end

function StopFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    local char = LocalPlayer.Character
    if char then
        local humanoid = GetHumanoid(char)
        if humanoid then
            humanoid.PlatformStand = false
        end
    end
end

-- ─── Noclip ─────────────────────────────────────────────────

local noclipConnection

function StartNoclip()
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
    
    noclipConnection = RunService.Heartbeat:Connect(function()
        if not Features.Noclip.enabled then return end
        local char = LocalPlayer.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end)
end

function StopNoclip()
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
    local char = LocalPlayer.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end

-- ─── AntiAFK ────────────────────────────────────────────────

local afkConnection

function StartAntiAFK()
    if afkConnection then
        afkConnection:Disconnect()
        afkConnection = nil
    end
    
    afkConnection = RunService.RenderStepped:Connect(function()
        if not Features.AntiAFK.enabled then return end
        local char = LocalPlayer.Character
        if char then
            local root = char:FindFirstChild("HumanoidRootPart")
            if root then
                root.CFrame = root.CFrame + Vector3.new(0, 0, 0.001)
            end
        end
    end)
end

function StopAntiAFK()
    if afkConnection then
        afkConnection:Disconnect()
        afkConnection = nil
    end
end

-- ─── SpamChat ───────────────────────────────────────────────

local spamConnection

function StartSpamChat()
    if spamConnection then
        spamConnection:Disconnect()
        spamConnection = nil
    end
    
    spamConnection = RunService.RenderStepped:Connect(function()
        if not Features.SpamChat.enabled then return end
        local chatService = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        if chatService then
            local sayRequest = chatService:FindFirstChild("SayMessageRequest")
            if sayRequest then
                sayRequest:FireServer(Features.SpamChat.message, "All")
                task.wait(Features.SpamChat.delay)
            end
        end
    end)
end

function StopSpamChat()
    if spamConnection then
        spamConnection:Disconnect()
        spamConnection = nil
    end
end

-- ============================================================
--  色选择器 (Color Picker) - 简化版
-- ============================================================

function AddColorPicker(tab, text, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -20, 0, 40)
    frame.Position = UDim2.new(0, 10, 0, tab.height)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    frame.BackgroundTransparency = 0.5
    frame.BorderSizePixel = 0
    frame.Parent = tab.content
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 240)
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.Parent = frame
    
    local colorDisplay = Instance.new("Frame")
    colorDisplay.Size = UDim2.new(0, 30, 0, 25)
    colorDisplay.Position = UDim2.new(1, -90, 0.5, -12.5)
    colorDisplay.BackgroundColor3 = default
    colorDisplay.BorderSizePixel = 0
    colorDisplay.Parent = frame
    
    local colorCorner = Instance.new("UICorner")
    colorCorner.CornerRadius = UDim.new(0, 4)
    colorCorner.Parent = colorDisplay
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 50, 0, 25)
    btn.Position = UDim2.new(1, -55, 0.5, -12.5)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    btn.Text = "选择"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 11
    btn.Font = Enum.Font.Gotham
    btn.BorderSizePixel = 0
    btn.Parent = frame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 4)
    btnCorner.Parent = btn
    
    local currentColor = default
    
    btn.MouseButton1Click:Connect(function()
        -- 循环切换颜色
        local colors = {
            Color3.new(0, 1, 0),    -- 绿
            Color3.new(1, 0, 0),    -- 红
            Color3.new(0, 0, 1),    -- 蓝
            Color3.new(1, 1, 0),    -- 黄
            Color3.new(1, 0, 1),    -- 紫
            Color3.new(0, 1, 1),    -- 青
            Color3.new(1, 0.5, 0),  -- 橙
            Color3.new(1, 1, 1),    -- 白
        }
        local found = false
        for i, c in ipairs(colors) do
            if c.R == currentColor.R and c.G == currentColor.G and c.B == currentColor.B then
                currentColor = colors[i % #colors + 1]
                found = true
                break
            end
        end
        if not found then
            currentColor = colors[1]
        end
        colorDisplay.BackgroundColor3 = currentColor
        if callback then callback(currentColor) end
    end)
    
    tab.height = tab.height + 45
    return colorDisplay
end

-- ============================================================
--  输入框 (Input)
-- ============================================================

function AddInput(tab, text, placeholder, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -20, 0, 40)
    frame.Position = UDim2.new(0, 10, 0, tab.height)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    frame.BackgroundTransparency = 0.5
    frame.BorderSizePixel = 0
    frame.Parent = tab.content
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.3, 0, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 240)
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.Parent = frame
    
    local input = Instance.new("TextBox")
    input.Size = UDim2.new(0.5, 0, 0, 28)
    input.Position = UDim2.new(0.5, 0, 0.5, -14)
    input.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    input.Text = placeholder or ""
    input.TextColor3 = Color3.fromRGB(255, 255, 255)
    input.TextSize = 12
    input.Font = Enum.Font.Gotham
    input.PlaceholderText = placeholder or "输入..."
    input.ClearTextOnFocus = false
    input.Parent = frame
    
    local inputCorner = Instance.new("UICorner")
    inputCorner.CornerRadius = UDim.new(0, 4)
    inputCorner.Parent = input
    
    input.FocusLost:Connect(function()
        if callback then callback(input.Text) end
    end)
    
    tab.height = tab.height + 45
    return input
end

-- ============================================================
--  三指双击切换菜单
-- ============================================================

local tapCount = 0
local lastTapTime = 0

UserInputService.TouchTap:Connect(function(touchPos, count)
    if count == 3 then
        local currentTime = tick()
        if currentTime - lastTapTime < 0.5 then
            tapCount = tapCount + 1
        else
            tapCount = 1
        end
        lastTapTime = currentTime
        
        if tapCount >= 2 then
            MainFrame.Visible = not MainFrame.Visible
            tapCount = 0
        end
    end
end)

-- ============================================================
--  初始化
-- ============================================================

-- 切换到战斗 Tab
SwitchTab(tabs.combat)

print("════════════════════════════════════════════════════════")
print("  📱 Delta 外挂菜单加载成功！")
print("  ═══════════════════════════════════════════════════")
print("  💡 三指双击屏幕切换菜单")
print("  💡 左半屏触摸控制飞行方向")
print("  💡 右半屏触摸控制飞行升降")
print("  ═══════════════════════════════════════════════════")
print("  ⚔️ 战斗 | 👁️ 视觉 | 🏃 移动")
print("  👤 玩家 | 🌍 世界 | 🎯 杂项 | ⚙️ 设置")
print("════════════════════════════════════════════════════════")
