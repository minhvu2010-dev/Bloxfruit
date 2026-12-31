--[[
    ╔══════════════════════════════════════════════════════╗
    ║   MV HUB v6.3 - FULL FIXED EDITION                   ║
    ║  Fix Icon | Fix Menu | Width/Height | Neon Color      ║
    ╚══════════════════════════════════════════════════════╝
    Author: Minh Vu
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- ============ LOAD GAME DATA ============
local GameData = { Melees = {}, Races = {}, Islands = {}, Fruits = {}, Swords = {}, Guns = {} }

local function LoadMelees()
    GameData.Melees = {}
    pcall(function()
        local styles = ReplicatedStorage:FindFirstChild("Styles")
        if styles then for _, v in pairs(styles:GetChildren()) do table.insert(GameData.Melees, v.Name) end end
    end)
    if #GameData.Melees == 0 then
        GameData.Melees = {"Combat","Black Leg","Electro","Fishman Karate","Superhuman","Death Step","Sharkman Karate","Dragon Talon","Godhuman","Sanguine Art"}
    end
end

local function LoadRaces()
    GameData.Races = {}
    pcall(function()
        local races = ReplicatedStorage:FindFirstChild("Races")
        if races then for _, v in pairs(races:GetChildren()) do table.insert(GameData.Races, v.Name) end end
    end)
    if #GameData.Races == 0 then GameData.Races = {"Human","Fishman","Cyborg","Skypiea","Mink"} end
end

local function LoadIslands()
    GameData.Islands = {}
    pcall(function()
        local islands = Workspace:FindFirstChild("Islands") or Workspace:FindFirstChild("Map")
        if islands then
            for _, v in pairs(islands:GetChildren()) do
                if v:IsA("Model") then table.insert(GameData.Islands, v.Name) end
            end
        end
    end)
    if #GameData.Islands == 0 then
        GameData.Islands = {"Starter Island","Marine Fortress","Middle Town","Jungle","Pirate Village","Desert","Frozen Village","Colosseum","Skylands","Prison","Magma Village","Underwater City","Upper Skylands","Fountain City","Marineford","Castle on the Sea"}
    end
end

local function LoadFruits()
    GameData.Fruits = {}
    pcall(function()
        local fruits = ReplicatedStorage:FindFirstChild("Fruits")
        if fruits then for _, v in pairs(fruits:GetChildren()) do table.insert(GameData.Fruits, v.Name) end end
    end)
    if #GameData.Fruits == 0 then
        GameData.Fruits = {"Random","Flame","Ice","Sand","Dark","Light","Rubber","Spring","Bomb","Smoke","Spike","Diamond","Blizzard","Magma"}
    end
end

local function LoadSwords()
    GameData.Swords = {}
    pcall(function()
        local swords = ReplicatedStorage:FindFirstChild("Swords")
        if swords then for _, v in pairs(swords:GetChildren()) do table.insert(GameData.Swords, v.Name) end end
    end)
    if #GameData.Swords == 0 then
        GameData.Swords = {"Katana","Cutlass","Soul Cane","Iron Mace","Triple Dark Blade","Dual Katana","Shark Saw","Yama","Dark Blade","Cursed Dual Katana"}
    end
end

local function LoadGuns()
    GameData.Guns = {}
    pcall(function()
        local guns = ReplicatedStorage:FindFirstChild("Guns")
        if guns then for _, v in pairs(guns:GetChildren()) do table.insert(GameData.Guns, v.Name) end end
    end)
    if #GameData.Guns == 0 then
        GameData.Guns = {"Slingshot","Flintlock","Musket","Cannon","Acidum Rifle","Soul Guitar","Bazooka"}
    end
end

LoadMelees(); LoadRaces(); LoadIslands(); LoadFruits(); LoadSwords(); LoadGuns()

-- ============ CONFIG ============
local Config = {
    DevilFruitESP = false,
    FastSpeed = false, SpeedValue = 100,
    HighJump = false, JumpValue = 200,
    Noclip = false,
    WaterWalk = false,
    LavaWalk = false,
    Fly = false, FlyHeight = 50, FlySpeed = 50,
    GhostMode = false,
    AutoFarm = false,
    AutoQuest = false,
    FarmWeapon = "1. Melee",
    FarmRadius = 200,
    AutoBuyFruit = false,
    AutoRaid = false, RaidType = "Flame",
    AutoChest = false, ChestRadius = 1000,
    AutoSea = false, SeaMob = "Sea Beast",
    AutoAim = false, AimTarget = nil,
    SelectedMelee = GameData.Melees[1] or "Combat",
    SelectedRace = GameData.Races[1] or "Human",
    SelectedIsland = GameData.Islands[1] or "Starter Island",
    SelectedFruit = "Random",
    LoadedMobs = {},
    SelectedMobIndex = 1,
    LoadedPlayers = {},
    QuestLevel = 1,
    QuestChain = "Bandit",
    BelyFarm = false,
    -- UI Settings
    UI = {
        Transparency = 0.05,
        Width = 620,
        Height = 500,
        NeonColor = Color3.fromRGB(220, 0, 0),
        NeonColorName = "Red",
        NeonEnabled = true,
    }
}

-- ============ MÀU NEON ============
local NeonColors = {
    ["Red"] = Color3.fromRGB(220, 0, 0),
    ["Blue"] = Color3.fromRGB(0, 100, 255),
    ["Green"] = Color3.fromRGB(0, 220, 80),
    ["Purple"] = Color3.fromRGB(180, 0, 255),
    ["Pink"] = Color3.fromRGB(255, 0, 150),
    ["Orange"] = Color3.fromRGB(255, 150, 0),
    ["Yellow"] = Color3.fromRGB(255, 220, 0),
    ["Cyan"] = Color3.fromRGB(0, 220, 220),
    ["White"] = Color3.fromRGB(255, 255, 255),
    ["Gold"] = Color3.fromRGB(255, 200, 0),
}

-- ============ TẠO GUI (DÙNG CORE GUI - AN TOÀN HƠN) ============
local function GetParent()
    local ok, result = pcall(function()
        return CoreGui
    end)
    if ok and result then return result end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MVHub_" .. tostring(math.random(1000, 9999))
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = GetParent()

-- ============ ICON NỔI - FIX HIỆN ============
local FloatingIcon = Instance.new("TextButton")
FloatingIcon.Name = "MVHubIcon"
FloatingIcon.Size = UDim2.new(0, 60, 0, 60)
FloatingIcon.Position = UDim2.new(0, 20, 0.5, -30)
FloatingIcon.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
FloatingIcon.BackgroundTransparency = 0
FloatingIcon.Text = "🏴‍☠️"
FloatingIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatingIcon.TextSize = 30
FloatingIcon.Font = Enum.Font.GothamBold
FloatingIcon.AutoButtonColor = false
FloatingIcon.Active = true
FloatingIcon.Visible = true
FloatingIcon.ZIndex = 1000
FloatingIcon.Parent = ScreenGui

local IconCorner = Instance.new("UICorner")
IconCorner.CornerRadius = UDim.new(1, 0)
IconCorner.Parent = FloatingIcon

local IconStroke = Instance.new("UIStroke")
IconStroke.Color = Color3.fromRGB(255, 255, 255)
IconStroke.Thickness = 3
IconStroke.Parent = FloatingIcon

-- Hiệu ứng pulse cho icon
local pulse = 0
RunService.Heartbeat:Connect(function()
    pulse = pulse + 0.05
    local s = 1 + math.sin(pulse) * 0.08
    pcall(function()
        FloatingIcon.Size = UDim2.new(0, 60*s, 0, 60*s)
    end)
end)

-- ============ MAIN FRAME ============
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, Config.UI.Width, 0, Config.UI.Height)
MainFrame.Position = UDim2.new(0.5, -Config.UI.Width/2, 0.5, -Config.UI.Height/2)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BackgroundTransparency = Config.UI.Transparency
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.ZIndex = 500
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Config.UI.NeonColor
MainStroke.Thickness = 3
MainStroke.Parent = MainFrame

-- Hiệu ứng neon sáng (pulse viền)
local neonPulse = 0
RunService.Heartbeat:Connect(function()
    if not Config.UI.NeonEnabled then return end
    neonPulse = neonPulse + 0.05
    local brightness = 0.5 + math.sin(neonPulse) * 0.5
    pcall(function()
        MainStroke.Transparency = 1 - brightness
        MainStroke.Thickness = 2 + brightness * 2
    end)
end)

local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 42)
TitleBar.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
TitleBar.BackgroundTransparency = Config.UI.Transparency
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -90, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "🏴‍☠️ MV HUB v6.3"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 20
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 0, 32)
CloseBtn.Position = UDim2.new(1, -42, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.Parent = TitleBar
local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 5)
CloseCorner.Parent = CloseBtn

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 35, 0, 32)
MinimizeBtn.Position = UDim2.new(1, -82, 0, 5)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
MinimizeBtn.Text = "—"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 16
MinimizeBtn.Parent = TitleBar
local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 5)
MinCorner.Parent = MinimizeBtn

local TabContainer = Instance.new("Frame")
TabContainer.Size = UDim2.new(0, 140, 1, -42)
TabContainer.Position = UDim2.new(0, 0, 0, 42)
TabContainer.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
TabContainer.BackgroundTransparency = Config.UI.Transparency
TabContainer.BorderSizePixel = 0
TabContainer.Parent = MainFrame

local ContentContainer = Instance.new("Frame")
ContentContainer.Size = UDim2.new(1, -140, 1, -42)
ContentContainer.Position = UDim2.new(0, 140, 0, 42)
ContentContainer.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
ContentContainer.BackgroundTransparency = Config.UI.Transparency
ContentContainer.BorderSizePixel = 0
ContentContainer.Parent = MainFrame

local Tabs = {}
local TabButtons = {}

local function CreateTab(name, icon)
    local TabBtn = Instance.new("TextButton")
    TabBtn.Size = UDim2.new(1, -10, 0, 42)
    TabBtn.Position = UDim2.new(0, 5, 0, #Tabs * 47 + 5)
    TabBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    TabBtn.Text = (icon or "") .. " " .. name
    TabBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    TabBtn.Font = Enum.Font.Gotham
    TabBtn.TextSize = 13
    TabBtn.Parent = TabContainer
    local C = Instance.new("UICorner")
    C.CornerRadius = UDim.new(0, 5)
    C.Parent = TabBtn

    local Page = Instance.new("ScrollingFrame")
    Page.Name = name
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.BorderSizePixel = 0
    Page.ScrollBarThickness = 4
    Page.ScrollBarImageColor3 = Config.UI.NeonColor
    Page.Visible = false
    Page.Parent = ContentContainer

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 5)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = Page

    local Padding = Instance.new("UIPadding")
    Padding.PaddingTop = UDim.new(0, 8)
    Padding.PaddingLeft = UDim.new(0, 8)
    Padding.PaddingRight = UDim.new(0, 8)
    Padding.PaddingBottom = UDim.new(0, 8)
    Padding.Parent = Page

    Tabs[name] = {Button = TabBtn, Page = Page}
    table.insert(TabButtons, TabBtn)

    TabBtn.MouseButton1Click:Connect(function()
        for _, t in pairs(Tabs) do
            t.Page.Visible = false
            t.Button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        end
        Page.Visible = true
        TabBtn.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
    end)
    return Page
end

local function CreateToggle(parent, text, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 38)
    Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Frame.Parent = parent
    local C = Instance.new("UICorner")
    C.CornerRadius = UDim.new(0, 5)
    C.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -60, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(220, 220, 220)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Toggle = Instance.new("TextButton")
    Toggle.Size = UDim2.new(0, 45, 0, 22)
    Toggle.Position = UDim2.new(1, -50, 0.5, -11)
    Toggle.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    Toggle.Text = ""
    Toggle.Parent = Frame
    local TC = Instance.new("UICorner")
    TC.CornerRadius = UDim.new(1, 0)
    TC.Parent = Toggle

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 16, 0, 16)
    Circle.Position = UDim2.new(0, 3, 0.5, -8)
    Circle.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    Circle.Parent = Toggle
    local CC = Instance.new("UICorner")
    CC.CornerRadius = UDim.new(1, 0)
    CC.Parent = Circle

    local state = false
    Toggle.MouseButton1Click:Connect(function()
        state = not state
        if state then
            TweenService:Create(Toggle, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(200, 0, 0)}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.15), {Position = UDim2.new(1, -19, 0.5, -8)}):Play()
        else
            TweenService:Create(Toggle, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(60, 60, 60)}):Play()
            TweenService:Create(Circle, TweenInfo.new(0.15), {Position = UDim2.new(0, 3, 0.5, -8)}):Play()
        end
        callback(state)
    end)
end

local function CreateButton(parent, text, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -5, 0, 38)
    Btn.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
    Btn.Text = text
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 13
    Btn.Parent = parent
    local C = Instance.new("UICorner")
    C.CornerRadius = UDim.new(0, 5)
    C.Parent = Btn
    Btn.MouseButton1Click:Connect(callback)
end

local function CreateDropdown(parent, text, options, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 38)
    Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Frame.Parent = parent
    local C = Instance.new("UICorner")
    C.CornerRadius = UDim.new(0, 5)
    C.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.45, -5, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(220, 220, 220)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0.55, -10, 0, 26)
    Btn.Position = UDim2.new(0.45, 5, 0.5, -13)
    Btn.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
    Btn.Text = options[1] or "N/A"
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 12
    Btn.TextTruncate = Enum.TextTruncate.AtEnd
    Btn.Parent = Frame
    local BC = Instance.new("UICorner")
    BC.CornerRadius = UDim.new(0, 5)
    BC.Parent = Btn

    local index = 1
    Btn.MouseButton1Click:Connect(function()
        if #options == 0 then return end
        index = index % #options + 1
        Btn.Text = options[index]
        callback(options[index])
    end)
end

local function CreateSlider(parent, text, min, max, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 55)
    Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Frame.Parent = parent
    local C = Instance.new("UICorner")
    C.CornerRadius = UDim.new(0, 5)
    C.Parent = Frame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -10, 0, 22)
    Label.Position = UDim2.new(0, 10, 0, 3)
    Label.BackgroundTransparency = 1
    Label.Text = text .. ": " .. default
    Label.TextColor3 = Color3.fromRGB(220, 220, 220)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(1, -20, 0, 8)
    Bar.Position = UDim2.new(0, 10, 0, 32)
    Bar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    Bar.Parent = Frame
    local BC = Instance.new("UICorner")
    BC.CornerRadius = UDim.new(1, 0)
    BC.Parent = Bar

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    Fill.BorderSizePixel = 0
    Fill.Parent = Bar
    local FC = Instance.new("UICorner")
    FC.CornerRadius = UDim.new(1, 0)
    FC.Parent = Fill

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 16, 0, 16)
    Knob.Position = UDim2.new((default-min)/(max-min), -8, 0.5, -8)
    Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Knob.Parent = Bar
    local KC = Instance.new("UICorner")
    KC.CornerRadius = UDim.new(1, 0)
    KC.Parent = Knob

    local dragging = false
    local function update(input)
        local pos = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
        local val = min + (max - min) * pos
        Fill.Size = UDim2.new(pos, 0, 1, 0)
        Knob.Position = UDim2.new(pos, -8, 0.5, -8)
        Label.Text = text .. ": " .. string.format("%.2f", val)
        callback(val)
    end

    Bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ============ TẠO TAB ============
local FarmTab = CreateTab("Farm", "🌾")
local QuestTab = CreateTab("Quest & Bely", "📜")
local TeleTab = CreateTab("Teleport", "📍")
local MoveTab = CreateTab("Di Chuyển", "🚀")
local RaidTab = CreateTab("Raid & Sea", "⚔️")
local AutoTab = CreateTab("Auto", "🤖")
local BuyTab = CreateTab("Mua", "🛒")
local ExtraTab = CreateTab("Khác", "🔧")
local SettingsTab = CreateTab("Cài Đặt", "⚙️")

-- ============ TAB FARM ============
CreateDropdown(FarmTab, "Vũ Khí Farm", {
    "1. Melee","2. Fruit","3. Kiếm (Sword)","4. Súng (Gun)"
}, function(v) Config.FarmWeapon = v end)

CreateSlider(FarmTab, "Bán Kính Load Quái", 50, 1000, 200, function(v) Config.FarmRadius = v end)

local mobScroll = Instance.new("ScrollingFrame")
mobScroll.Size = UDim2.new(1, -5, 0, 150)
mobScroll.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mobScroll.BorderSizePixel = 0
mobScroll.ScrollBarThickness = 4
mobScroll.ScrollBarImageColor3 = Color3.fromRGB(200, 0, 0)
mobScroll.Parent = FarmTab
local mobScrollCorner = Instance.new("UICorner")
mobScrollCorner.CornerRadius = UDim.new(0, 5)
mobScrollCorner.Parent = mobScroll
local mobLayout = Instance.new("UIListLayout")
mobLayout.Padding = UDim.new(0, 3)
mobLayout.SortOrder = Enum.SortOrder.LayoutOrder
mobLayout.Parent = mobScroll
local mobPadding = Instance.new("UIPadding")
mobPadding.PaddingTop = UDim.new(0, 5)
mobPadding.PaddingLeft = UDim.new(0, 5)
mobPadding.PaddingRight = UDim.new(0, 5)
mobPadding.Parent = mobScroll

local function RefreshMobList()
    for _, c in pairs(mobScroll:GetChildren()) do
        if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
    end
    if #Config.LoadedMobs == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, 0, 0, 40)
        empty.BackgroundTransparency = 1
        empty.Text = "Chưa load quái. Bấm 'Load Quái' để tìm quái xung quanh."
        empty.TextColor3 = Color3.fromRGB(150, 150, 150)
        empty.Font = Enum.Font.Gotham
        empty.TextSize = 12
        empty.Parent = mobScroll
        return
    end
    for i, mob in ipairs(Config.LoadedMobs) do
        local Btn = Instance.new("TextButton")
        Btn.Size = UDim2.new(1, -10, 0, 30)
        Btn.BackgroundColor3 = (i == Config.SelectedMobIndex) and Color3.fromRGB(160, 0, 0) or Color3.fromRGB(60, 60, 60)
        Btn.Text = string.format("[%d] %s (HP: %d)", i, mob.Name, math.floor(mob.Humanoid.Health))
        Btn.TextColor3 = Color3.fromRGB(220, 220, 220)
        Btn.Font = Enum.Font.Gotham
        Btn.TextSize = 12
        Btn.TextXAlignment = Enum.TextXAlignment.Left
        Btn.Parent = mobScroll
        local BC = Instance.new("UICorner")
        BC.CornerRadius = UDim.new(0, 4)
        BC.Parent = Btn
        Btn.MouseButton1Click:Connect(function()
            Config.SelectedMobIndex = i
            for _, c in pairs(mobScroll:GetChildren()) do
                if c:IsA("TextButton") then c.BackgroundColor3 = Color3.fromRGB(60, 60, 60) end
            end
            Btn.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
        end)
    end
end

CreateButton(FarmTab, "🔄 Load Quái Xung Quanh", function()
    Config.LoadedMobs = {}
    local hrp = Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local myPos = hrp.Position
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
            if v:FindFirstChild("HumanoidRootPart") then
                local dist = (v.HumanoidRootPart.Position - myPos).Magnitude
                if dist <= Config.FarmRadius then
                    if not Players:GetPlayerFromCharacter(v) then
                        table.insert(Config.LoadedMobs, v)
                    end
                end
            end
        end
    end
    table.sort(Config.LoadedMobs, function(a, b)
        return (a.HumanoidRootPart.Position - myPos).Magnitude < (b.HumanoidRootPart.Position - myPos).Magnitude
    end)
    RefreshMobList()
    print("Đã load " .. #Config.LoadedMobs .. " quái")
end)

CreateButton(FarmTab, "🎯 Teleport Đến Quái Đã Chọn", function()
    if #Config.LoadedMobs == 0 then print("Chưa load quái!"); return end
    local mob = Config.LoadedMobs[Config.SelectedMobIndex]
    if mob and mob:FindFirstChild("HumanoidRootPart") and Character:FindFirstChild("HumanoidRootPart") then
        Character.HumanoidRootPart.CFrame = mob.HumanoidRootPart.CFrame * CFrame.new(0, 0, -3)
    end
end)

local function AttackTarget(target)
    if not target or not target:FindFirstChild("HumanoidRootPart") then return end
    if Character:FindFirstChild("HumanoidRootPart") then
        Character.HumanoidRootPart.CFrame = target.HumanoidRootPart.CFrame * CFrame.new(0, 0, -3)
    end
    task.wait(0.1)
    local weapon = Config.FarmWeapon
    if weapon:find("1") or weapon:find("Melee") then
        pcall(function()
            local tool = Character:FindFirstChildOfClass("Tool")
            if tool then tool:Activate() end
            local commF = ReplicatedStorage:FindFirstChild("Remotes")
            if commF and commF:FindFirstChild("CommF_") then commF.CommF_:InvokeServer("Attack") end
        end)
    end
    if weapon:find("2") or weapon:find("Fruit") then
        pcall(function()
            local modules = ReplicatedStorage:FindFirstChild("Modules")
            if modules and modules:FindFirstChild("Net") then
                for _, move in pairs({"Z","X","C","V"}) do modules.Net["R-F"]:FireServer(move) end
            end
        end)
    end
    if weapon:find("3") or weapon:find("Kiếm") or weapon:find("Sword") then
        pcall(function()
            local tool = Character:FindFirstChildOfClass("Tool")
            if tool and (tool.Name:find("Sword") or tool.Name:find("Blade") or tool.Name:find("Katana") or tool.Name:find("Cutlass") or tool.Name:find("Mace") or tool.Name:find("Cane")) then tool:Activate() end
            local commF = ReplicatedStorage:FindFirstChild("Remotes")
            if commF and commF:FindFirstChild("CommF_") then commF.CommF_:InvokeServer("Attack") end
        end)
    end
    if weapon:find("4") or weapon:find("Súng") or weapon:find("Gun") then
        pcall(function()
            local tool = Character:FindFirstChildOfClass("Tool")
            if tool and (tool.Name:find("Gun") or tool.Name:find("Pistol") or tool.Name:find("Rifle") or tool.Name:find("Cannon") or tool.Name:find("Slingshot") or tool.Name:find("Musket")) then tool:Activate() end
        end)
    end
end

CreateToggle(FarmTab, "Auto Farm (Tự Đánh)", function(state)
    Config.AutoFarm = state
    if state then
        task.spawn(function()
            while Config.AutoFarm do
                if #Config.LoadedMobs == 0 then task.wait(1) else
                    local target = nil
                    for _, mob in ipairs(Config.LoadedMobs) do
                        if mob and mob.Parent and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                            target = mob; break
                        end
                    end
                    if target then AttackTarget(target); task.wait(0.3)
                    else task.wait(1) end
                end
            end
        end)
    end
end)

CreateButton(FarmTab, "🎲 Random Trái Ác Quỷ (Tại Chỗ)", function()
    pcall(function()
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then commF.CommF_:InvokeServer("Cousin", "Buy") end
    end)
    print("Đã random trái ác quỷ!")
end)

-- ============ TAB QUEST & BELY ============
CreateDropdown(QuestTab, "Chuỗi Nhiệm Vụ", {
    "Bandit","Monkey","Brute","Pirate","Sky Bandit","Desert Bandit","Snow Bandit",
    "Marine","Soldier","Kai","Jungle Pirate","Frost Bandit","Sky Warrior","God's Guard",
    "Galley Pirate","Mercenary","Mansion Pirate","Cyborg","Fishman","Reborn Skeleton"
}, function(v) Config.QuestChain = v end)

CreateSlider(QuestTab, "Cấp Độ Nhiệm Vụ", 1, 10, 1, function(v)
    Config.QuestLevel = math.floor(v)
end)

CreateToggle(QuestTab, "Auto Quest (Nhận + Đánh + Trả)", function(state)
    Config.AutoQuest = state
    if state then
        task.spawn(function()
            while Config.AutoQuest do
                pcall(function()
                    local commF = ReplicatedStorage:FindFirstChild("Remotes")
                    if commF and commF:FindFirstChild("CommF_") then
                        commF.CommF_:InvokeServer("StartQuest", Config.QuestChain, Config.QuestLevel)
                    end
                end)
                task.wait(1)
                local mobs = {}
                for _, v in pairs(Workspace:GetDescendants()) do
                    if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                        if v.Name:find(Config.QuestChain) then
                            table.insert(mobs, v)
                        end
                    end
                end
                if #mobs > 0 then
                    for _, mob in ipairs(mobs) do
                        if not Config.AutoQuest then break end
                        if mob and mob.Parent and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                            AttackTarget(mob)
                            task.wait(0.3)
                        end
                    end
                else
                    task.wait(2)
                end
                pcall(function()
                    local commF = ReplicatedStorage:FindFirstChild("Remotes")
                    if commF and commF:FindFirstChild("CommF_") then
                        commF.CommF_:InvokeServer("CompleteQuest")
                    end
                end)
                task.wait(1)
            end
        end)
    end
end)

CreateToggle(QuestTab, "Auto Farm Bely (Tiền)", function(state)
    Config.BelyFarm = state
    if state then
        task.spawn(function()
            while Config.BelyFarm do
                local hrp = Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local nearest, nearestDist = nil, math.huge
                    for _, v in pairs(Workspace:GetDescendants()) do
                        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                            if v:FindFirstChild("HumanoidRootPart") and not Players:GetPlayerFromCharacter(v) then
                                local dist = (v.HumanoidRootPart.Position - hrp.Position).Magnitude
                                if dist < nearestDist then
                                    nearest = v
                                    nearestDist = dist
                                end
                            end
                        end
                    end
                    if nearest then
                        AttackTarget(nearest)
                        task.wait(0.3)
                    end
                    pcall(function()
                        local commF = ReplicatedStorage:FindFirstChild("Remotes")
                        if commF and commF:FindFirstChild("CommF_") then
                            commF.CommF_:InvokeServer("Collect")
                        end
                    end)
                end
                task.wait(0.5)
            end
        end)
    end
end)

CreateToggle(QuestTab, "Auto Quest + Farm Bely (Kết Hợp)", function(state)
    if state then
        Config.AutoQuest = true
        Config.BelyFarm = true
        task.spawn(function()
            while Config.AutoQuest or Config.BelyFarm do
                pcall(function()
                    local commF = ReplicatedStorage:FindFirstChild("Remotes")
                    if commF and commF:FindFirstChild("CommF_") then
                        commF.CommF_:InvokeServer("StartQuest", Config.QuestChain, Config.QuestLevel)
                    end
                end)
                local hrp = Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local nearest, nearestDist = nil, math.huge
                    for _, v in pairs(Workspace:GetDescendants()) do
                        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                            if v:FindFirstChild("HumanoidRootPart") and not Players:GetPlayerFromCharacter(v) then
                                if v.Name:find(Config.QuestChain) then
                                    local dist = (v.HumanoidRootPart.Position - hrp.Position).Magnitude
                                    if dist < nearestDist then
                                        nearest = v
                                        nearestDist = dist
                                    end
                                end
                            end
                        end
                    end
                    if nearest then
                        AttackTarget(nearest)
                        task.wait(0.3)
                    end
                end
                pcall(function()
                    local commF = ReplicatedStorage:FindFirstChild("Remotes")
                    if commF and commF:FindFirstChild("CommF_") then
                        commF.CommF_:InvokeServer("CompleteQuest")
                    end
                end)
                task.wait(1)
            end
        end)
    else
        Config.AutoQuest = false
        Config.BelyFarm = false
    end
end)

CreateButton(QuestTab, "📋 Nhận Nhiệm Vụ Ngay", function()
    pcall(function()
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then
            commF.CommF_:InvokeServer("StartQuest", Config.QuestChain, Config.QuestLevel)
        end
    end)
    print("Đã nhận nhiệm vụ: " .. Config.QuestChain)
end)

CreateButton(QuestTab, "✅ Trả Nhiệm Vụ Ngay", function()
    pcall(function()
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then
            commF.CommF_:InvokeServer("CompleteQuest")
        end
    end)
    print("Đã trả nhiệm vụ!")
end)

-- ============ TAB TELEPORT ============
local playerScroll = Instance.new("ScrollingFrame")
playerScroll.Size = UDim2.new(1, -5, 0, 150)
playerScroll.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
playerScroll.BorderSizePixel = 0
playerScroll.ScrollBarThickness = 4
playerScroll.ScrollBarImageColor3 = Color3.fromRGB(200, 0, 0)
playerScroll.Parent = TeleTab
local playerScrollCorner = Instance.new("UICorner")
playerScrollCorner.CornerRadius = UDim.new(0, 5)
playerScrollCorner.Parent = playerScroll
local playerLayout = Instance.new("UIListLayout")
playerLayout.Padding = UDim.new(0, 3)
playerLayout.SortOrder = Enum.SortOrder.LayoutOrder
playerLayout.Parent = playerScroll
local playerPadding = Instance.new("UIPadding")
playerPadding.PaddingTop = UDim.new(0, 5)
playerPadding.PaddingLeft = UDim.new(0, 5)
playerPadding.PaddingRight = UDim.new(0, 5)
playerPadding.Parent = playerScroll

local function RefreshPlayerList()
    for _, c in pairs(playerScroll:GetChildren()) do
        if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
    end
    if #Config.LoadedPlayers == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, 0, 0, 40)
        empty.BackgroundTransparency = 1
        empty.Text = "Chưa load người chơi. Bấm 'Load Người Chơi'."
        empty.TextColor3 = Color3.fromRGB(150, 150, 150)
        empty.Font = Enum.Font.Gotham
        empty.TextSize = 12
        empty.Parent = playerScroll
        return
    end
    for i, p in ipairs(Config.LoadedPlayers) do
        local Btn = Instance.new("TextButton")
        Btn.Size = UDim2.new(1, -10, 0, 30)
        Btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        Btn.Text = string.format("[%d] %s", i, p.Name)
        Btn.TextColor3 = Color3.fromRGB(220, 220, 220)
        Btn.Font = Enum.Font.Gotham
        Btn.TextSize = 12
        Btn.TextXAlignment = Enum.TextXAlignment.Left
        Btn.Parent = playerScroll
        local BC = Instance.new("UICorner")
        BC.CornerRadius = UDim.new(0, 4)
        BC.Parent = Btn
        Btn.MouseButton1Click:Connect(function()
            Config.AimTarget = p
            for _, c in pairs(playerScroll:GetChildren()) do
                if c:IsA("TextButton") then c.BackgroundColor3 = Color3.fromRGB(60, 60, 60) end
            end
            Btn.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
            print("Đã chọn người chơi: " .. p.Name)
        end)
    end
end

CreateButton(TeleTab, "🔄 Load Người Chơi", function()
    Config.LoadedPlayers = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(Config.LoadedPlayers, p) end
    end
    RefreshPlayerList()
    print("Đã load " .. #Config.LoadedPlayers .. " người chơi")
end)

CreateButton(TeleTab, "🎯 Teleport Đến Người Chơi Đã Chọn", function()
    if not Config.AimTarget then print("Chưa chọn người chơi!"); return end
    local targetChar = Config.AimTarget.Character
    if targetChar and targetChar:FindFirstChild("HumanoidRootPart") and Character:FindFirstChild("HumanoidRootPart") then
        Character.HumanoidRootPart.CFrame = targetChar.HumanoidRootPart.CFrame * CFrame.new(0, 0, -3)
    end
end)

CreateButton(TeleTab, "⚡ Dash / Blink (Dịch Chuyển Tức Thời)", function()
    if Character:FindFirstChild("HumanoidRootPart") then
        local hrp = Character.HumanoidRootPart
        local dir = Humanoid.MoveDirection
        if dir.Magnitude < 0.1 then dir = hrp.CFrame.LookVector end
        hrp.CFrame = hrp.CFrame + dir * 50
        print("Đã dash 50 studs!")
    end
end)

CreateButton(TeleTab, "🌊 Teleport Biển (Random)", function()
    if Character:FindFirstChild("HumanoidRootPart") then
        Character.HumanoidRootPart.CFrame = CFrame.new(math.random(-5000, 5000), 5, math.random(-5000, 5000))
    end
end)

-- ============ TAB DI CHUYỂN ============
CreateToggle(MoveTab, "Chạy Nhanh", function(state)
    Config.FastSpeed = state
    if state then
        task.spawn(function()
            while Config.FastSpeed do
                if Character:FindFirstChild("Humanoid") then Character.Humanoid.WalkSpeed = Config.SpeedValue end
                task.wait(0.5)
            end
        end)
    else
        if Character:FindFirstChild("Humanoid") then Character.Humanoid.WalkSpeed = 16 end
    end
end)

CreateToggle(MoveTab, "Nhảy Cao", function(state)
    Config.HighJump = state
    if state then
        task.spawn(function()
            while Config.HighJump do
                if Character:FindFirstChild("Humanoid") then Character.Humanoid.JumpPower = Config.JumpValue end
                task.wait(0.5)
            end
        end)
    else
        if Character:FindFirstChild("Humanoid") then Character.Humanoid.JumpPower = 50 end
    end
end)

CreateToggle(MoveTab, "Bay (Fly)", function(state)
    Config.Fly = state
    if state then
        task.spawn(function()
            local bodyVelocity, bodyGyro
            while Config.Fly do
                if Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = Character.HumanoidRootPart
                    if not bodyVelocity or not bodyVelocity.Parent then
                        bodyVelocity = Instance.new("BodyVelocity")
                        bodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
                        bodyVelocity.Parent = hrp
                        bodyGyro = Instance.new("BodyGyro")
                        bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
                        bodyGyro.P = 10000
                        bodyGyro.Parent = hrp
                    end
                    local rayParams = RaycastParams.new()
                    rayParams.FilterDescendantsInstances = {Character}
                    rayParams.FilterType = Enum.RaycastFilterType.Exclude
                    local rayResult = Workspace:Raycast(hrp.Position, Vector3.new(0, -200, 0), rayParams)
                    local targetY = hrp.Position.Y
                    if rayResult then targetY = rayResult.Position.Y + Config.FlyHeight end
                    local vel = Humanoid.MoveDirection * Config.FlySpeed
                    local diffY = targetY - hrp.Position.Y
                    if math.abs(diffY) > 1 then vel = vel + Vector3.new(0, diffY * 2, 0) end
                    bodyVelocity.Velocity = vel
                    bodyGyro.CFrame = CFrame.new(hrp.Position, hrp.Position + Workspace.CurrentCamera.CFrame.LookVector)
                    Humanoid.PlatformStand = true
                end
                task.wait(0.03)
            end
            if Character then
                local hrp = Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local v = hrp:FindFirstChildOfClass("BodyVelocity"); if v then v:Destroy() end
                    local g = hrp:FindFirstChildOfClass("BodyGyro"); if g then g:Destroy() end
                end
                if Character:FindFirstChild("Humanoid") then Character.Humanoid.PlatformStand = false end
            end
        end)
    end
end)

CreateSlider(MoveTab, "Độ Cao Bay", 10, 500, 50, function(v) Config.FlyHeight = v end)
CreateSlider(MoveTab, "Tốc Độ Bay", 10, 300, 50, function(v) Config.FlySpeed = v end)

CreateToggle(MoveTab, "Đi Xuyên Vật Cản (Noclip)", function(state)
    Config.Noclip = state
    if state then
        task.spawn(function()
            while Config.Noclip do
                if Character then
                    for _, part in pairs(Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
                    end
                end
                task.wait(0.1)
            end
        end)
    else
        if Character then
            for _, part in pairs(Character:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then part.CanCollide = true end
            end
        end
    end
end)

CreateToggle(MoveTab, "Đi Trên Nước", function(state)
    Config.WaterWalk = state
    if state then
        task.spawn(function()
            while Config.WaterWalk do
                if Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = Character.HumanoidRootPart
                    local rayParams = RaycastParams.new()
                    rayParams.FilterDescendantsInstances = {Character}
                    rayParams.FilterType = Enum.RaycastFilterType.Exclude
                    local rayResult = Workspace:Raycast(hrp.Position, Vector3.new(0, -10, 0), rayParams)
                    if rayResult then
                        local hit = rayResult.Instance
                        if hit and (hit.Name:find("Water") or hit.Name:find("Sea") or hit.Material == Enum.Material.Water) then
                            hrp.CFrame = CFrame.new(rayResult.Position + Vector3.new(0, 3, 0))
                            hrp.Velocity = Vector3.new(hrp.Velocity.X, 0, hrp.Velocity.Z)
                        end
                    end
                end
                task.wait(0.05)
            end
        end)
    end
end)

CreateToggle(MoveTab, "Đi Trên Lava", function(state)
    Config.LavaWalk = state
    if state then
        task.spawn(function()
            while Config.LavaWalk do
                if Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = Character.HumanoidRootPart
                    local rayParams = RaycastParams.new()
                    rayParams.FilterDescendantsInstances = {Character}
                    rayParams.FilterType = Enum.RaycastFilterType.Exclude
                    local rayResult = Workspace:Raycast(hrp.Position, Vector3.new(0, -10, 0), rayParams)
                    if rayResult then
                        local hit = rayResult.Instance
                        if hit and (hit.Name:find("Lava") or hit.Name:find("Magma") or hit.Material == Enum.Material.Neon) then
                            hrp.CFrame = CFrame.new(rayResult.Position + Vector3.new(0, 3, 0))
                            hrp.Velocity = Vector3.new(hrp.Velocity.X, 0, hrp.Velocity.Z)
                        end
                    end
                end
                task.wait(0.05)
            end
        end)
    end
end)

CreateToggle(MoveTab, "Ghost Xuyên Tường", function(state)
    Config.GhostMode = state
    if state then
        task.spawn(function()
            while Config.GhostMode do
                for _, part in pairs(Character:GetChildren()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
                task.wait(0.1)
            end
        end)
    else
        for _, part in pairs(Character:GetChildren()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then part.CanCollide = true end
        end
    end
end)

local function TeleportToIsland(islandName)
    pcall(function()
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then commF.CommF_:InvokeServer("TravelMain", islandName) end
    end)
    local islandCFrames = {
        ["Starter Island"] = CFrame.new(1050, 20, 1400),
        ["Marine Fortress"] = CFrame.new(-2600, 20, 1600),
        ["Middle Town"] = CFrame.new(-650, 20, 1300),
        ["Jungle"] = CFrame.new(-1500, 20, 200),
        ["Pirate Village"] = CFrame.new(-1200, 20, 3000),
        ["Desert"] = CFrame.new(-1700, 50, -200),
        ["Frozen Village"] = CFrame.new(1150, 30, -1500),
        ["Colosseum"] = CFrame.new(-1500, 30, -3000),
        ["Skylands"] = CFrame.new(1800, 500, 1500),
        ["Prison"] = CFrame.new(5000, 30, 500),
        ["Magma Village"] = CFrame.new(-5000, 30, -1000),
        ["Underwater City"] = CFrame.new(-3500, -200, 1500),
        ["Upper Skylands"] = CFrame.new(-7500, 600, -4000),
        ["Fountain City"] = CFrame.new(5000, 30, -1000),
        ["Marineford"] = CFrame.new(-7500, 30, 4000),
        ["Castle on the Sea"] = CFrame.new(-5000, 30, 4000),
    }
    if islandCFrames[islandName] and Character:FindFirstChild("HumanoidRootPart") then
        Character.HumanoidRootPart.CFrame = islandCFrames[islandName]
    end
end

for i, island in ipairs(GameData.Islands) do
    if i > 15 then break end
    CreateButton(MoveTab, "🏝️ " .. island, function() TeleportToIsland(island) end)
end

-- ============ TAB RAID & SEA ============
CreateDropdown(RaidTab, "Loại Raid", {
    "Flame","Ice","Sand","Dark","Light","Rubber","Spring","Bomb","Smoke","Spike","Diamond","Blizzard","Magma"
}, function(v) Config.RaidType = v end)

CreateToggle(RaidTab, "Auto Raid (Tự Động Raid)", function(state)
    Config.AutoRaid = state
    if state then
        task.spawn(function()
            while Config.AutoRaid do
                pcall(function()
                    local commF = ReplicatedStorage:FindFirstChild("Remotes")
                    if commF and commF:FindFirstChild("CommF_") then
                        commF.CommF_:InvokeServer("Cousin", "Buy")
                        task.wait(0.5)
                        commF.CommF_:InvokeServer("Raids", "Buy", Config.RaidType)
                    end
                end)
                task.wait(2)
            end
        end)
    end
end)

CreateButton(RaidTab, "💰 Đổi Trái Cùi Nhất Lấy Chip", function()
    pcall(function()
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then
            commF.CommF_:InvokeServer("Cousin", "Buy")
            task.wait(1)
            commF.CommF_:InvokeServer("Raids", "Buy", Config.RaidType)
        end
    end)
    print("Đã đổi trái cùi lấy chip raid!")
end)

CreateDropdown(RaidTab, "Sea Beast Muốn Săn", {
    "Sea Beast","Terror Shark","Sea King","Kraken","Giant Sea Beast"
}, function(v) Config.SeaMob = v end)

CreateToggle(RaidTab, "Auto Săn Sea Beast", function(state)
    Config.AutoSea = state
    if state then
        task.spawn(function()
            while Config.AutoSea do
                local targets = {}
                for _, v in pairs(Workspace:GetDescendants()) do
                    if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                        if v.Name:find(Config.SeaMob) or v.Name:find("Sea") then
                            table.insert(targets, v)
                        end
                    end
                end
                if #targets > 0 then
                    local target = targets[1]
                    if Character:FindFirstChild("HumanoidRootPart") and target:FindFirstChild("HumanoidRootPart") then
                        Character.HumanoidRootPart.CFrame = target.HumanoidRootPart.CFrame * CFrame.new(0, 0, -10)
                        task.wait(0.2)
                        pcall(function()
                            local tool = Character:FindFirstChildOfClass("Tool")
                            if tool then tool:Activate() end
                            local modules = ReplicatedStorage:FindFirstChild("Modules")
                            if modules and modules:FindFirstChild("Net") then
                                for _, move in pairs({"Z","X","C","V"}) do modules.Net["R-F"]:FireServer(move) end
                            end
                        end)
                    end
                end
                task.wait(1)
            end
        end)
    end
end)

-- ============ TAB AUTO ============
CreateToggle(AutoTab, "Auto Nhặt Rương (Bay + Nhặt)", function(state)
    Config.AutoChest = state
    if state then
        task.spawn(function()
            while Config.AutoChest do
                local chests = {}
                for _, v in pairs(Workspace:GetDescendants()) do
                    if v:IsA("Part") and (v.Name:find("Chest") or v.Name:find("chest") or v.Name:find("Rương")) then
                        table.insert(chests, v)
                    end
                end
                if #chests > 0 then
                    local chest = chests[1]
                    if Character:FindFirstChild("HumanoidRootPart") then
                        local hrp = Character.HumanoidRootPart
                        local distance = (chest.Position - hrp.Position).Magnitude
                        if distance > 10 then
                            local bv = Instance.new("BodyVelocity")
                            bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                            bv.Velocity = (chest.Position - hrp.Position).Unit * 100
                            bv.Parent = hrp
                            task.wait(0.3)
                            if bv then bv:Destroy() end
                        end
                        pcall(function()
                            local commF = ReplicatedStorage:FindFirstChild("Remotes")
                            if commF and commF:FindFirstChild("CommF_") then commF.CommF_:InvokeServer("CollectChest") end
                        end)
                    end
                end
                task.wait(1)
            end
        end)
    end
end)

CreateToggle(AutoTab, "Auto Aim (Ghim Mục Tiêu)", function(state)
    Config.AutoAim = state
    if state then
        task.spawn(function()
            while Config.AutoAim do
                if Config.AimTarget and Config.AimTarget.Character then
                    local targetChar = Config.AimTarget.Character
                    if targetChar:FindFirstChild("HumanoidRootPart") and Character:FindFirstChild("HumanoidRootPart") then
                        local hrp = Character.HumanoidRootPart
                        local targetPos = targetChar.HumanoidRootPart.Position
                        Workspace.CurrentCamera.CFrame = CFrame.new(hrp.Position + Vector3.new(0, 5, 0), targetPos)
                        pcall(function()
                            local tool = Character:FindFirstChildOfClass("Tool")
                            if tool then tool:Activate() end
                            local modules = ReplicatedStorage:FindFirstChild("Modules")
                            if modules and modules:FindFirstChild("Net") then
                                for _, move in pairs({"Z","X","C","V"}) do modules.Net["R-F"]:FireServer(move) end
                            end
                        end)
                    end
                end
                task.wait(0.1)
            end
        end)
    end
end)

-- ============ TAB MUA ============
CreateToggle(BuyTab, "Mua Trái Random (Thật)", function(state)
    Config.AutoBuyFruit = state
    if state then
        task.spawn(function()
            while Config.AutoBuyFruit do
                pcall(function()
                    local commF = ReplicatedStorage:FindFirstChild("Remotes")
                    if commF and commF:FindFirstChild("CommF_") then
                        commF.CommF_:InvokeServer("Cousin", "Buy")
                        commF.CommF_:InvokeServer("Purchase Raw", Config.SelectedFruit)
                    end
                end)
                task.wait(1)
            end
        end)
    end
end)

CreateDropdown(BuyTab, "Chọn Trái", GameData.Fruits, function(v) Config.SelectedFruit = v end)
CreateDropdown(BuyTab, "Đổi Melee", GameData.Melees, function(v) Config.SelectedMelee = v end)

CreateButton(BuyTab, "🔄 Áp Dụng Melee (Thật)", function()
    pcall(function()
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then
            commF.CommF_:InvokeServer("SetFightingStyle", Config.SelectedMelee)
            commF.CommF_:InvokeServer("ChangeFightingStyle", Config.SelectedMelee)
        end
    end)
    print("Đã áp dụng melee: " .. Config.SelectedMelee)
end)

CreateDropdown(BuyTab, "Đổi Tộc", GameData.Races, function(v) Config.SelectedRace = v end)

CreateButton(BuyTab, "🔄 Áp Dụng Tộc (Thật)", function()
    pcall(function()
        local commF = ReplicatedStorage:FindFirstChild("Remotes")
        if commF and commF:FindFirstChild("CommF_") then
            commF.CommF_:InvokeServer("ChangeRace", Config.SelectedRace)
            commF.CommF_:InvokeServer("Race", Config.SelectedRace)
        end
    end)
    print("Đã áp dụng tộc: " .. Config.SelectedRace)
end)

-- ============ TAB KHÁC ============
CreateToggle(ExtraTab, "Dò Trái Ác Quỷ (ESP)", function(state)
    Config.DevilFruitESP = state
    if state then
        task.spawn(function()
            while Config.DevilFruitESP do
                for _, v in pairs(Workspace:GetDescendants()) do
                    if v:IsA("Part") and (v.Name:find("Fruit") or v.Name:find("Devil")) then
                        if not v:FindFirstChild("ESP") then
                            local hl = Instance.new("Highlight")
                            hl.Name = "ESP"
                            hl.FillColor = Color3.fromRGB(255, 0, 0)
                            hl.OutlineColor = Color3.fromRGB(255, 255, 0)
                            hl.Parent = v
                        end
                    end
                end
                task.wait(1)
            end
        end)
    else
        for _, v in pairs(Workspace:GetDescendants()) do
            local esp = v:FindFirstChild("ESP")
            if esp then esp:Destroy() end
        end
    end
end)

CreateButton(ExtraTab, "🔄 Reset Nhân Vật", function()
    if Character and Character:FindFirstChild("Humanoid") then Character.Humanoid.Health = 0 end
end)

CreateButton(ExtraTab, "🔄 Load Lại Dữ Liệu Game", function()
    LoadMelees(); LoadRaces(); LoadIslands(); LoadFruits(); LoadSwords(); LoadGuns()
    print("Đã load lại dữ liệu game!")
end)

-- ============ TAB CÀI ĐẶT (NÂNG CẤP) ============
CreateSlider(SettingsTab, "Độ trong suốt menu", 0, 1, 0.05, function(v)
    Config.UI.Transparency = v
    MainFrame.BackgroundTransparency = v
    TitleBar.BackgroundTransparency = v
    TabContainer.BackgroundTransparency = v
    ContentContainer.BackgroundTransparency = v
end)

CreateSlider(SettingsTab, "Chiều ngang menu (Width)", 300, 1200, 620, function(v)
    Config.UI.Width = v
    MainFrame.Size = UDim2.new(0, v, 0, Config.UI.Height)
    MainFrame.Position = UDim2.new(0.5, -v/2, 0.5, -Config.UI.Height/2)
end)

CreateSlider(SettingsTab, "Chiều dọc menu (Height)", 200, 900, 500, function(v)
    Config.UI.Height = v
    MainFrame.Size = UDim2.new(0, Config.UI.Width, 0, v)
    MainFrame.Position = UDim2.new(0.5, -Config.UI.Width/2, 0.5, -v/2)
end)

-- Chọn màu Neon
CreateDropdown(SettingsTab, "Màu Viền Neon", {
    "Red","Blue","Green","Purple","Pink","Orange","Yellow","Cyan","White","Gold"
}, function(v)
    Config.UI.NeonColorName = v
    Config.UI.NeonColor = NeonColors[v] or Color3.fromRGB(220, 0, 0)
    MainStroke.Color = Config.UI.NeonColor
    for _, tabBtn in ipairs(TabButtons) do
        -- Cập nhật màu scrollbar
    end
    print("Đã đổi màu neon: " .. v)
end)

CreateToggle(SettingsTab, "Bật Hiệu Ứng Neon (Sáng)", function(state)
    Config.UI.NeonEnabled = state
    if state then
        MainStroke.Color = Config.UI.NeonColor
        MainStroke.Thickness = 3
    else
        MainStroke.Thickness = 1
        MainStroke.Transparency = 0
    end
end)

CreateButton(SettingsTab, "🔓 Mở Menu", function()
    MainFrame.Visible = true
    FloatingIcon.Visible = false
end)

CreateButton(SettingsTab, "🔒 Ẩn Menu (Hiện Icon)", function()
    MainFrame.Visible = false
    FloatingIcon.Visible = true
end)

CreateButton(SettingsTab, "🔄 Reset Vị Trí Menu", function()
    MainFrame.Position = UDim2.new(0.5, -Config.UI.Width/2, 0.5, -Config.UI.Height/2)
    print("Đã reset vị trí menu!")
end)

-- ============ LOGIC ICON - FIX ============
FloatingIcon.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
    if MainFrame.Visible then
        FloatingIcon.Visible = false
    end
end)

-- Khi đóng menu → hiện lại icon
CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    FloatingIcon.Visible = true
end)

-- Thu nhỏ menu
MinimizeBtn.MouseButton1Click:Connect(function()
    ContentContainer.Visible = not ContentContainer.Visible
    TabContainer.Visible = not TabContainer.Visible
    if ContentContainer.Visible then
        MainFrame.Size = UDim2.new(0, Config.UI.Width, 0, Config.UI.Height)
    else
        MainFrame.Size = UDim2.new(0, 200, 0, 42)
    end
end)

-- ============ KÉO THẢ MENU ============
local dragging, dragInput, dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    Humanoid = char:WaitForChild("Humanoid")
    RootPart = char:WaitForChild("HumanoidRootPart")
end)

-- ============ KHỞI TẠO ============
Tabs["Farm"].Button.MouseButton1Click:Fire()
print("✅ MV HUB v6.3 Loaded - Full Fixed Edition")
print("📦 Melee:", #GameData.Melees, "| Tộc:", #GameData.Races, "| Đảo:", #GameData.Islands, "| Trái:", #GameData.Fruits)
print("🎨 Màu Neon:", Config.UI.NeonColorName)
print("📌 Tổng chức năng: 45+")
