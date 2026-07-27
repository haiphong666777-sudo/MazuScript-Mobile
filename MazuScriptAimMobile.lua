-- LocalScript: Dành riêng cho Mobile (AimHUB Mobile Version)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Trạng thái
local aimbotEnabled = false
local espEnabled = false
local flyEnabled = false
local flySpeed = 50
local isAiming = false

-- Giao diện ScreenGui chính
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MazuAim"
screenGui.ResetOnSpawn = false
pcall(function() screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end)

-- 1. Nút mở/đóng Menu (Nằm ở góc trái trên)
local toggleMenuBtn = Instance.new("TextButton")
toggleMenuBtn.Name = "ToggleMenu"
toggleMenuBtn.Size = UDim2.new(0, 45, 0, 45)
toggleMenuBtn.Position = UDim2.new(0.02, 0, 0.15, 0)
toggleMenuBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
toggleMenuBtn.BackgroundTransparency = 0.4
toggleMenuBtn.Text = "menu"
toggleMenuBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
toggleMenuBtn.TextSize = 12
toggleMenuBtn.Font = Enum.Font.SourceSansBold
toggleMenuBtn.Parent = screenGui
Instance.new("UICorner", toggleMenuBtn).CornerRadius = UDim.new(1, 0)

-- 2. Khung Menu chính
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 200, 0, 210)
mainFrame.Position = UDim2.new(0.15, 0, 0.2, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
mainFrame.BackgroundTransparency = 0.1
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Visible = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.Text = "🎯 AimHUB Mobile"
title.TextColor3 = Color3.fromRGB(0, 255, 150)
title.TextSize = 15
title.Font = Enum.Font.SourceSansBold
title.BackgroundTransparency = 1
title.Parent = mainFrame

toggleMenuBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = not mainFrame.Visible
end)

-- Hàm tạo nút bấm trong Menu
local function createButton(name, posY, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 180, 0, 40)
    btn.Position = UDim2.new(0, 10, 0, posY)
    btn.Text = name .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 14
    btn.Parent = mainFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = name .. (state and ": ON" or ": OFF")
        btn.BackgroundColor3 = state and Color3.fromRGB(0, 150, 100) or Color3.fromRGB(40, 40, 40)
        callback(state)
    end)
end

-- 3. Nút Aim Lock nổi trên màn hình (Bên phải)
local aimButton = Instance.new("TextButton")
aimButton.Name = "AimButton"
aimButton.Size = UDim2.new(0, 75, 0, 75)
aimButton.Position = UDim2.new(0.82, 0, 0.45, 0)
aimButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
aimButton.BackgroundTransparency = 0.3
aimButton.Text = "AIM"
aimButton.TextColor3 = Color3.fromRGB(0, 255, 150)
aimButton.TextSize = 18
aimButton.Font = Enum.Font.SourceSansBold
aimButton.Active = true
aimButton.Draggable = true
aimButton.Visible = false
aimButton.Parent = screenGui
Instance.new("UICorner", aimButton).CornerRadius = UDim.new(1, 0)

aimButton.MouseButton1Down:Connect(function() isAiming = true end)
aimButton.MouseButton1Up:Connect(function() isAiming = false end)

-- Đăng ký tính năng vào Menu
createButton("Aimbot", 45, function(v)
    aimbotEnabled = v
    aimButton.Visible = v
end)

createButton("ESP Highlight", 95, function(v)
    espEnabled = v
end)

createButton("Fly Mode", 145, function(v)
    flyEnabled = v
end)

--------------------------------------------------------------------------------
-- LOGIC HOẠT ĐỘNG
--------------------------------------------------------------------------------

-- Aimbot Loop
RunService.RenderStepped:Connect(function()
    if aimbotEnabled and isAiming then
        local centerScreen = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        local target = nil
        local minDist = 300 -- Tầm bắt địch

        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                local head = p.Character.Head
                local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - centerScreen).Magnitude
                    if dist < minDist then
                        minDist = dist
                        target = head
                    end
                end
            end
        end

        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end
end)

-- ESP Highlight Loop
task.spawn(function()
    while true do
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hl = p.Character:FindFirstChild("AimHUB_MobileESP")
                if espEnabled then
                    if not hl then
                        hl = Instance.new("Highlight")
                        hl.Name = "AimHUB_MobileESP"
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.FillColor = Color3.fromRGB(0, 255, 150)
                        hl.Parent = p.Character
                    end
                else
                    if hl then hl:Destroy() end
                end
            end
        end
        task.wait(1)
    end
end)

-- Fly & Noclip Loop (Hỗ trợ cần gạt di chuyển di động)
RunService.RenderStepped:Connect(function(dt)
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")

    if flyEnabled and root and hum then
        hum.PlatformStand = true
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end

        local dir = Vector3.zero
        if hum.MoveDirection.Magnitude > 0 then
            dir = hum.MoveDirection
        end

        root.AssemblyLinearVelocity = Vector3.zero
        if dir.Magnitude > 0 then
            root.CFrame = root.CFrame + (dir * flySpeed * dt)
        end
    elseif not flyEnabled and hum and hum.PlatformStand then
        hum.PlatformStand = false
        if char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.CanCollide = true
        end
    end
end)
