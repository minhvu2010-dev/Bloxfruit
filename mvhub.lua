--[[
    ╔══════════════════════════════════════════════════════╗
    ║   MV HUB v6.4 - ICON + MENU FIXED (REAL FIX)         ║
    ║   Fix: CoreGui blocked | Wait load | Fallback         ║
    ╚══════════════════════════════════════════════════════╝
    Author: Minh Vu
]]

-- ============ SERVICES ============
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")

-- ============ PLAYER ============
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- ============ CONFIG ============
local Config = {
    UI = {
        Transparency = 0.05,
        Width = 620,
        Height = 500,
        NeonColor = Color3.fromRGB(220, 0, 0),
        NeonColorName = "Red",
        NeonEnabled = true,
    }
}

-- ============ FIX: TẠO GUI AN TOÀN ============
-- Thử CoreGui trước, nếu không được thì dùng PlayerGui
local function CreateScreenGuiSafe()
    -- Bước 1: Xóa GUI cũ nếu có
    pcall(function()
        for _, gui in pairs(LocalPlayer:WaitForChild("PlayerGui"):GetChildren()) do
            if gui.Name:find("MVHub") then gui:Destroy() end
        end
        for _, gui in pairs(CoreGui:GetChildren()) do
            if gui.Name:find("MVHub") then gui:Destroy() end
        end
    end)

    -- Bước 2: Tạo ScreenGui
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "MVHub_" .. tostring(math.random(1000, 9999))
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.DisplayOrder = 999
    screenGui.IgnoreGuiInset = false -- ← QUAN TRỌNG: false để không bị ẩn

    -- Bước 3: Thử gán vào CoreGui trước
    local success = pcall(function()
        screenGui.Parent = CoreGui
    end)

    -- Bước 4: Nếu CoreGui lỗi → dùng PlayerGui
    if not success or not screenGui.Parent then
        pcall(function()
            screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
        end)
    end

    -- Bước 5: Fallback cuối - StarterGui
    if not screenGui.Parent then
        pcall(function()
            screenGui.Parent = StarterGui
        end)
    end

    return screenGui
end

-- Đợi game load xong
task.wait(1)

-- Tạo GUI
local ScreenGui = CreateScreenGuiSafe()

-- Kiểm tra GUI có được tạo không
if not ScreenGui then
    warn("❌ Không thể tạo ScreenGui!")
    return
end

print("✅ Đã tạo ScreenGui, Parent =", tostring(ScreenGui.Parent))

-- ============ ICON NỔI ============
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

-- Pulse animation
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

-- Neon pulse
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

-- Title Bar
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
TitleLabel.Text = "🏴‍☠️ MV HUB v6.4"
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

-- Containers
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

-- ============ TẠO TAB ============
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
CreateDropdown(FarmTab, "Vũ Khí Farm", {"1. Melee","2. Fruit","3. Kiếm (Sword)","4. Súng (Gun)"}, function(v) end)
CreateSlider(FarmTab, "Bán Kính Load Quái", 50, 1000, 200, function(v) end)
CreateButton(FarmTab, "🔄 Load Quái Xung Quanh", function() print("Load quái") end)
CreateButton(FarmTab, "🎯 Teleport Đến Quái Đã Chọn", function() print("Tele quái") end)
CreateToggle(FarmTab, "Auto Farm (Tự Đánh)", function(state) print("Auto Farm:", state) end)
CreateButton(FarmTab, "🎲 Random Trái Ác Quỷ (Tại Chỗ)", function() print("Random trái") end)

-- ============ TAB QUEST ============
CreateDropdown(QuestTab, "Chuỗi Nhiệm Vụ", {"Bandit","Monkey","Brute","Pirate"}, function(v) end)
CreateSlider(QuestTab, "Cấp Độ Nhiệm Vụ", 1, 10, 1, function(v) end)
CreateToggle(QuestTab, "Auto Quest", function(state) print("Auto Quest:", state) end)
CreateToggle(QuestTab, "Auto Farm Bely", function(state) print("Auto Bely:", state) end)
CreateToggle(QuestTab, "Auto Quest + Bely", function(state) print("Kết hợp:", state) end)
CreateButton(QuestTab, "📋 Nhận Nhiệm Vụ Ngay", function() print("Nhận NV") end)
CreateButton(QuestTab, "✅ Trả Nhiệm Vụ Ngay", function() print("Trả NV") end)

-- ============ TAB TELEPORT ============
CreateButton(TeleTab, "🔄 Load Người Chơi", function() print("Load player") end)
CreateButton(TeleTab, "🎯 Teleport Đến Người Chơi", function() print("Tele player") end)
CreateButton(TeleTab, "⚡ Dash / Blink", function() print("Dash") end)
CreateButton(TeleTab, "🌊 Teleport Biển", function() print("Tele biển") end)

-- ============ TAB DI CHUYỂN ============
CreateToggle(MoveTab, "Chạy Nhanh", function(state) print("Speed:", state) end)
CreateToggle(MoveTab, "Nhảy Cao", function(state) print("Jump:", state) end)
CreateToggle(MoveTab, "Bay (Fly)", function(state) print("Fly:", state) end)
CreateSlider(MoveTab, "Độ Cao Bay", 10, 500, 50, function(v) end)
CreateSlider(MoveTab, "Tốc Độ Bay", 10, 300, 50, function(v) end)
CreateToggle(MoveTab, "Đi Xuyên Vật Cản (Noclip)", function(state) print("Noclip:", state) end)
CreateToggle(MoveTab, "Đi Trên Nước", function(state) print("Water:", state) end)
CreateToggle(MoveTab, "Đi Trên Lava", function(state) print("Lava:", state) end)
CreateToggle(MoveTab, "Ghost Xuyên Tường", function(state) print("Ghost:", state) end)
CreateButton(MoveTab, "🏝️ Starter Island", function() print("Tele đảo") end)
CreateButton(MoveTab, "🏝️ Marine Fortress", function() print("Tele đảo") end)
CreateButton(MoveTab, "🏝️ Middle Town", function() print("Tele đảo") end)

-- ============ TAB RAID ============
CreateDropdown(RaidTab, "Loại Raid", {"Flame","Ice","Sand"}, function(v) end)
CreateToggle(RaidTab, "Auto Raid", function(state) print("Auto Raid:", state) end)
CreateButton(RaidTab, "💰 Đổi Trái Cùi Lấy Chip", function() print("Đổi chip") end)
CreateDropdown(RaidTab, "Sea Beast", {"Sea Beast","Terror Shark"}, function(v) end)
CreateToggle(RaidTab, "Auto Săn Sea Beast", function(state) print("Auto Sea:", state) end)

-- ============ TAB AUTO ============
CreateToggle(AutoTab, "Auto Nhặt Rương", function(state) print("Auto Chest:", state) end)
CreateToggle(AutoTab, "Auto Aim", function(state) print("Auto Aim:", state) end)

-- ============ TAB MUA ============
CreateToggle(BuyTab, "Mua Trái Random", function(state) print("Mua trái:", state) end)
CreateDropdown(BuyTab, "Chọn Trái", {"Random","Flame","Ice"}, function(v) end)
CreateDropdown(BuyTab, "Đổi Melee", {"Combat","Black Leg","Electro"}, function(v) end)
CreateButton(BuyTab, "🔄 Áp Dụng Melee", function() print("Áp dụng melee") end)
CreateDropdown(BuyTab, "Đổi Tộc", {"Human","Fishman","Cyborg"}, function(v) end)
CreateButton(BuyTab, "🔄 Áp Dụng Tộc", function() print("Áp dụng tộc") end)

-- ============ TAB KHÁC ============
CreateToggle(ExtraTab, "Dò Trái Ác Quỷ (ESP)", function(state) print("ESP:", state) end)
CreateButton(ExtraTab, "🔄 Reset Nhân Vật", function() print("Reset") end)
CreateButton(ExtraTab, "🔄 Load Lại Dữ Liệu", function() print("Load data") end)

-- ============ TAB CÀI ĐẶT ============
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

CreateDropdown(SettingsTab, "Màu Viền Neon", {
    "Red","Blue","Green","Purple","Pink","Orange","Yellow","Cyan","White","Gold"
}, function(v)
    local colors = {
        Red = Color3.fromRGB(220, 0, 0),
        Blue = Color3.fromRGB(0, 100, 255),
        Green = Color3.fromRGB(0, 220, 80),
        Purple = Color3.fromRGB(180, 0, 255),
        Pink = Color3.fromRGB(255, 0, 150),
        Orange = Color3.fromRGB(255, 150, 0),
        Yellow = Color3.fromRGB(255, 220, 0),
        Cyan = Color3.fromRGB(0, 220, 220),
        White = Color3.fromRGB(255, 255, 255),
        Gold = Color3.fromRGB(255, 200, 0),
    }
    Config.UI.NeonColor = colors[v] or Color3.fromRGB(220, 0, 0)
    MainStroke.Color = Config.UI.NeonColor
end)

CreateToggle(SettingsTab, "Bật Hiệu Ứng Neon", function(state)
    Config.UI.NeonEnabled = state
    MainStroke.Color = Config.UI.NeonColor
    MainStroke.Thickness = state and 3 or 1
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
end)

-- ============ LOGIC ICON ============
FloatingIcon.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
    if MainFrame.Visible then
        FloatingIcon.Visible = false
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    FloatingIcon.Visible = true
end)

MinimizeBtn.MouseButton1Click:Connect(function()
    ContentContainer.Visible = not ContentContainer.Visible
    TabContainer.Visible = not TabContainer.Visible
    if ContentContainer.Visible then
        MainFrame.Size = UDim2.new(0, Config.UI.Width, 0, Config.UI.Height)
    else
        MainFrame.Size = UDim2.new(0, 200, 0, 42)
    end
end)

-- ============ KÉO THẢ ============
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
task.wait(0.5)

-- Đảm bảo icon hiện
FloatingIcon.Visible = true
MainFrame.Visible = false

-- Tự động mở tab Farm
pcall(function()
    Tabs["Farm"].Button.MouseButton1Click:Fire()
end)

print("✅ MV HUB v6.4 Loaded")
print("📌 Icon Parent:", tostring(FloatingIcon.Parent))
print("📌 Icon Visible:", tostring(FloatingIcon.Visible))
print("📌 ScreenGui Parent:", tostring(ScreenGui.Parent))
