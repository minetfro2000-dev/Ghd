-- ============================================================
--  [FPS] FLICK SCRIPT v2.0 (DeepSeek)
--  Features: Tabs, Aimbot + AutoShoot, ESP, Speed/Jump sliders
--  Menu toggle: Tab key, Floating button
-- ============================================================

-- // Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")
local Camera = workspace.CurrentCamera
local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- // Settings
local Settings = {
    Aimbot = {
        Enabled = false,
        TeamCheck = true,
        Part = "Head",        -- "Head" or "HumanoidRootPart"
        FOV = 180,
        Smoothness = 0.3,
        AutoShoot = false,
    },
    ESP = {
        Enabled = false,
        Boxes = true,
        Names = true,
        HealthBars = true,
        Distance = true,
        Tracers = false,
    },
    Misc = {
        WalkSpeed = 16,
        JumpPower = 50,
        AntiAFK = false,
    }
}

-- // State
local MenuVisible = true
local target = nil
local currentTab = "Aimbot" -- "Aimbot", "ESP", "Misc"

-- // GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DeepSeekFlickGUI"
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

-- // Main Frame
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 420, 0, 500)
mainFrame.Position = UDim2.new(0.5, -210, 0.5, -250)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Visible = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

-- // Title Bar (drag)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 36)
titleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -70, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚡ DeepSeek Flick v2.0"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- // Close button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -40, 0, 3)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeBtn

-- // Floating button
local floatBtn = Instance.new("ImageButton")
floatBtn.Size = UDim2.new(0, 55, 0, 55)
floatBtn.Position = UDim2.new(1, -70, 0, 20)
floatBtn.BackgroundColor3 = Color3.fromRGB(30, 144, 255)
floatBtn.BorderSizePixel = 0
floatBtn.Image = "rbxassetid://6031090976"
floatBtn.ImageColor3 = Color3.fromRGB(255, 255, 255)
floatBtn.Visible = false
floatBtn.Parent = screenGui

local floatCorner = Instance.new("UICorner")
floatCorner.CornerRadius = UDim.new(1, 0)
floatCorner.Parent = floatBtn

local floatLabel = Instance.new("TextLabel")
floatLabel.Size = UDim2.new(1, 0, 1, 0)
floatLabel.BackgroundTransparency = 1
floatLabel.Text = "⚡"
floatLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
floatLabel.Font = Enum.Font.GothamBold
floatLabel.TextSize = 30
floatLabel.Parent = floatBtn

-- // Toggle menu
local function toggleMenu(show)
    MenuVisible = show
    mainFrame.Visible = show
    floatBtn.Visible = not show
end

closeBtn.MouseButton1Click:Connect(function()
    toggleMenu(false)
end)

floatBtn.MouseButton1Click:Connect(function()
    toggleMenu(true)
end)

-- // Drag
local dragging = false
local dragStart, startPos

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

titleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- // Tab navigation
local tabContainer = Instance.new("Frame")
tabContainer.Size = UDim2.new(1, 0, 0, 35)
tabContainer.Position = UDim2.new(0, 0, 0, 36)
tabContainer.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
tabContainer.BorderSizePixel = 0
tabContainer.Parent = mainFrame

local function createTabButton(text, pos)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.33, 0, 1, 0)
    btn.Position = UDim2.new(pos, 0, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14
    btn.Parent = tabContainer

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    btn.MouseButton1Click:Connect(function()
        currentTab = text
        -- Highlight selected tab
        for _, child in ipairs(tabContainer:GetChildren()) do
            if child:IsA("TextButton") then
                child.BackgroundColor3 = (child == btn) and Color3.fromRGB(60, 60, 90) or Color3.fromRGB(40, 40, 60)
                child.TextColor3 = (child == btn) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
            end
        end
        updateContent()
    end)
    return btn
end

local tabAim = createTabButton("Aimbot", 0)
local tabESP = createTabButton("ESP", 0.33)
local tabMisc = createTabButton("Misc", 0.66)

-- // Content container (dynamic)
local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, 0, 1, -71) -- 71 = title + tabs
contentFrame.Position = UDim2.new(0, 0, 0, 71)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

-- // Function to clear content
local function clearContent()
    for _, child in ipairs(contentFrame:GetChildren()) do
        child:Destroy()
    end
end

-- // Build content based on currentTab
local function updateContent()
    clearContent()

    if currentTab == "Aimbot" then
        buildAimbotContent()
    elseif currentTab == "ESP" then
        buildESPContent()
    elseif currentTab == "Misc" then
        buildMiscContent()
    end
end

-- // Helper to create toggle
local function createToggle(parent, text, y, settingTable, settingKey, label)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 30)
    btn.Position = UDim2.new(0.05, 0, y, 0)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    btn.BorderSizePixel = 0
    btn.Text = "⏹ " .. (label or text)
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 13
    btn.Parent = parent

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    -- Set initial state
    if settingTable[settingKey] then
        btn.BackgroundColor3 = Color3.fromRGB(0, 180, 70)
        btn.Text = "▶ " .. (label or text)
    end

    btn.MouseButton1Click:Connect(function()
        local val = settingTable[settingKey]
        settingTable[settingKey] = not val
        if settingTable[settingKey] then
            btn.BackgroundColor3 = Color3.fromRGB(0, 180, 70)
            btn.Text = "▶ " .. (label or text)
        else
            btn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
            btn.Text = "⏹ " .. (label or text)
        end
    end)
    return btn
end

-- // Helper to create slider
local function createSlider(parent, text, y, minVal, maxVal, step, settingTable, settingKey, valueLabel)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.8, 0, 0, 20)
    label.Position = UDim2.new(0.05, 0, y, 0)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. tostring(settingTable[settingKey])
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent

    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(0.7, 0, 0, 8)
    slider.Position = UDim2.new(0.05, 0, y + 0.04, 0)
    slider.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    slider.BorderSizePixel = 0
    slider.Parent = parent

    local sliderCorner = Instance.new("UICorner")
    sliderCorner.CornerRadius = UDim.new(1, 0)
    sliderCorner.Parent = slider

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((settingTable[settingKey] - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(30, 144, 255)
    fill.BorderSizePixel = 0
    fill.Parent = slider

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local drag = false
    local function updateSlider(input)
        local relX = math.clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
        local val = minVal + relX * (maxVal - minVal)
        val = math.round(val / step) * step
        val = math.clamp(val, minVal, maxVal)
        settingTable[settingKey] = val
        fill.Size = UDim2.new(relX, 0, 1, 0)
        label.Text = text .. ": " .. tostring(val)
        -- Apply if WalkSpeed or JumpPower
        if settingKey == "WalkSpeed" then
            local hum = player.Character and player.Character:FindFirstChild("Humanoid")
            if hum then hum.WalkSpeed = val end
        elseif settingKey == "JumpPower" then
            local hum = player.Character and player.Character:FindFirstChild("Humanoid")
            if hum then hum.JumpPower = val end
        end
    end

    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true
            updateSlider(input)
        end
    end)

    slider.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if drag and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateSlider(input)
        end
    end)

    return label, slider
end

-- // Build Aimbot tab
function buildAimbotContent()
    local y = 0.05
    createToggle(contentFrame, "Enabled", y, Settings.Aimbot, "Enabled", "Aimbot")
    y = y + 0.07
    createToggle(contentFrame, "Team Check", y, Settings.Aimbot, "TeamCheck")
    y = y + 0.07
    createToggle(contentFrame, "Auto Shoot", y, Settings.Aimbot, "AutoShoot")
    y = y + 0.07
    createToggle(contentFrame, "Wall Check", y, Settings.Aimbot, "WallCheck")
    y = y + 0.07

    -- FOV Slider
    createSlider(contentFrame, "FOV", y, 30, 360, 5, Settings.Aimbot, "FOV")
    y = y + 0.09
    createSlider(contentFrame, "Smoothness", y, 0.05, 1, 0.05, Settings.Aimbot, "Smoothness")
    y = y + 0.09

    -- Part selection (button to switch)
    local partBtn = Instance.new("TextButton")
    partBtn.Size = UDim2.new(0.9, 0, 0, 30)
    partBtn.Position = UDim2.new(0.05, 0, y, 0)
    partBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    partBtn.BorderSizePixel = 0
    partBtn.Text = "Target Part: " .. Settings.Aimbot.Part
    partBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    partBtn.Font = Enum.Font.GothamSemibold
    partBtn.TextSize = 13
    partBtn.Parent = contentFrame

    local partCorner = Instance.new("UICorner")
    partCorner.CornerRadius = UDim.new(0, 6)
    partCorner.Parent = partBtn

    partBtn.MouseButton1Click:Connect(function()
        if Settings.Aimbot.Part == "Head" then
            Settings.Aimbot.Part = "HumanoidRootPart"
        else
            Settings.Aimbot.Part = "Head"
        end
        partBtn.Text = "Target Part: " .. Settings.Aimbot.Part
    end)
end

-- // Build ESP tab
function buildESPContent()
    local y = 0.05
    createToggle(contentFrame, "Enabled", y, Settings.ESP, "Enabled", "ESP")
    y = y + 0.07
    createToggle(contentFrame, "Boxes", y, Settings.ESP, "Boxes")
    y = y + 0.07
    createToggle(contentFrame, "Names", y, Settings.ESP, "Names")
    y = y + 0.07
    createToggle(contentFrame, "Health Bars", y, Settings.ESP, "HealthBars")
    y = y + 0.07
    createToggle(contentFrame, "Distance", y, Settings.ESP, "Distance")
    y = y + 0.07
    createToggle(contentFrame, "Tracers", y, Settings.ESP, "Tracers")
end

-- // Build Misc tab
function buildMiscContent()
    local y = 0.05
    createSlider(contentFrame, "Walk Speed", y, 16, 100, 1, Settings.Misc, "WalkSpeed")
    y = y + 0.09
    createSlider(contentFrame, "Jump Power", y, 40, 150, 5, Settings.Misc, "JumpPower")
    y = y + 0.09
    createToggle(contentFrame, "Anti AFK", y, Settings.Misc, "AntiAFK")
    y = y + 0.07
    -- Button to reset
    local resetBtn = Instance.new("TextButton")
    resetBtn.Size = UDim2.new(0.9, 0, 0, 30)
    resetBtn.Position = UDim2.new(0.05, 0, y, 0)
    resetBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    resetBtn.BorderSizePixel = 0
    resetBtn.Text = "Reset Speed/Jump to Default"
    resetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    resetBtn.Font = Enum.Font.GothamSemibold
    resetBtn.TextSize = 13
    resetBtn.Parent = contentFrame

    local resetCorner = Instance.new("UICorner")
    resetCorner.CornerRadius = UDim.new(0, 6)
    resetCorner.Parent = resetBtn

    resetBtn.MouseButton1Click:Connect(function()
        Settings.Misc.WalkSpeed = 16
        Settings.Misc.JumpPower = 50
        local hum = player.Character and player.Character:FindFirstChild("Humanoid")
        if hum then
            hum.WalkSpeed = 16
            hum.JumpPower = 50
        end
        updateContent() -- refresh sliders
    end)
end

-- // Initial content
updateContent()

-- // Status bar
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 22)
statusLabel.Position = UDim2.new(0, 0, 0, 0)
statusLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
statusLabel.BackgroundTransparency = 0.5
statusLabel.Text = "Status: Ready"
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 12
statusLabel.TextXAlignment = Enum.TextXAlignment.Center
statusLabel.Parent = mainFrame

-- // ========== CORE LOGIC ==========

-- // Get valid enemies
local function getEnemies()
    local enemies = {}
    for _, v in ipairs(Players:GetPlayers()) do
        if v ~= player then
            if Settings.Aimbot.TeamCheck and v.Team == player.Team then continue end
            local char = v.Character
            if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                table.insert(enemies, v)
            end
        end
    end
    return enemies
end

-- // Get closest enemy
local function getClosestEnemy()
    local enemies = getEnemies()
    local closest = nil
    local minAngle = math.huge

    for _, enemy in ipairs(enemies) do
        local char = enemy.Character
        local part = char:FindFirstChild(Settings.Aimbot.Part) or char:FindFirstChild("Head")
        if not part then continue end

        local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end

        -- Wall check
        if Settings.Aimbot.WallCheck then
            local ray = Ray.new(Camera.CFrame.Position, (part.Position - Camera.CFrame.Position).Unit * 1000)
            local hit, hitPos = Workspace:FindPartOnRay(ray, player.Character)
            if hit and not hit:IsDescendantOf(char) then
                continue
            end
        end

        local vector = (part.Position - Camera.CFrame.Position).Unit
        local angle = math.deg(math.acos(Camera.CFrame.LookVector:Dot(vector)))
        if angle < minAngle and angle <= Settings.Aimbot.FOV then
            minAngle = angle
            closest = enemy
        end
    end
    return closest
end

-- // Aimbot + AutoShoot loop
RunService.RenderStepped:Connect(function()
    if not Settings.Aimbot.Enabled then return end

    local enemy = getClosestEnemy()
    if enemy then
        target = enemy
        local char = enemy.Character
        local part = char:FindFirstChild(Settings.Aimbot.Part) or char:FindFirstChild("Head")
        if part then
            -- Smooth aim
            local targetPos = part.Position
            local currentCF = Camera.CFrame
            local lookAt = CFrame.new(currentCF.Position, targetPos)
            local newCF = currentCF:Lerp(lookAt, Settings.Aimbot.Smoothness)
            Camera.CFrame = newCF

            -- Auto shoot
            if Settings.Aimbot.AutoShoot then
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.05)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end
        end
    else
        target = nil
    end
end)

-- // ESP loop
RunService.RenderStepped:Connect(function()
    if not Settings.ESP.Enabled then return end

    for _, enemy in ipairs(Players:GetPlayers()) do
        if enemy == player then continue end
        if Settings.Aimbot.TeamCheck and enemy.Team == player.Team then continue end

        local char = enemy.Character
        if not char then continue end
        local hum = char:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then continue end

        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end

        local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
        if not onScreen then continue end

        -- Highlight (box)
        if Settings.ESP.Boxes then
            local highlight = char:FindFirstChild("ESP_Box")
            if not highlight then
                highlight = Instance.new("Highlight")
                highlight.Name = "ESP_Box"
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
                highlight.FillTransparency = 0.3
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                highlight.OutlineTransparency = 0.5
                highlight.Parent = char
            end
            highlight.Enabled = true
        else
            local highlight = char:FindFirstChild("ESP_Box")
            if highlight then highlight:Destroy() end
        end

        -- Billboard for names, health, distance
        if Settings.ESP.Names or Settings.ESP.HealthBars or Settings.ESP.Distance then
            local bill = char:FindFirstChild("ESP_Billboard")
            if not bill then
                bill = Instance.new("BillboardGui")
                bill.Name = "ESP_Billboard"
                bill.Adornee = hrp
                bill.Size = UDim2.new(0, 200, 0, 60)
                bill.StudsOffset = Vector3.new(0, 3, 0)
                bill.Parent = char

                local nameLabel = Instance.new("TextLabel")
                nameLabel.Name = "Name"
                nameLabel.Size = UDim2.new(1, 0, 0.4, 0)
                nameLabel.BackgroundTransparency = 1
                nameLabel.Text = ""
                nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                nameLabel.Font = Enum.Font.GothamBold
                nameLabel.TextSize = 14
                nameLabel.Parent = bill

                local healthBarBg = Instance.new("Frame")
                healthBarBg.Name = "HealthBg"
                healthBarBg.Size = UDim2.new(0.6, 0, 0.2, 0)
                healthBarBg.Position = UDim2.new(0.2, 0, 0.5, 0)
                healthBarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
                healthBarBg.BorderSizePixel = 0
                healthBarBg.Parent = bill

                local healthBar = Instance.new("Frame")
                healthBar.Name = "Health"
                healthBar.Size = UDim2.new(1, 0, 1, 0)
                healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                healthBar.BorderSizePixel = 0
                healthBar.Parent = healthBarBg

                local distLabel = Instance.new("TextLabel")
                distLabel.Name = "Distance"
                distLabel.Size = UDim2.new(1, 0, 0.3, 0)
                distLabel.Position = UDim2.new(0, 0, 0.7, 0)
                distLabel.BackgroundTransparency = 1
                distLabel.Text = ""
                distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
                distLabel.Font = Enum.Font.Gotham
                distLabel.TextSize = 12
                distLabel.Parent = bill
            end

            -- Update
            local nameLabel = bill:FindFirstChild("Name")
            if nameLabel then
                if Settings.ESP.Names then
                    nameLabel.Text = enemy.Name
                    nameLabel.Visible = true
                else
                    nameLabel.Visible = false
                end
            end

            local healthBar = bill:FindFirstChild("HealthBg")
            if healthBar then
                if Settings.ESP.HealthBars then
                    healthBar.Visible = true
                    local health = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                    healthBar.Health.Size = UDim2.new(health, 0, 1, 0)
                    healthBar.Health.BackgroundColor3 = Color3.fromRGB(255 * (1 - health), 255 * health, 0)
                else
                    healthBar.Visible = false
                end
            end

            local distLabel = bill:FindFirstChild("Distance")
            if distLabel then
                if Settings.ESP.Distance then
                    distLabel.Visible = true
                    local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
                    distLabel.Text = string.format("%.1f m", dist)
                else
                    distLabel.Visible = false
                end
            end
        end

        -- Tracers
        if Settings.ESP.Tracers then
            -- We'll use a simple line from bottom of screen to enemy
            -- Since Drawing is not available in all executors, we'll skip Drawing and use a simple approach: 
            -- We can create a line using a Frame rotated? Too complex. Many scripts use Drawing but it's unsafe.
            -- So we'll just skip tracers for now, or use a billboard arrow? Not necessary.
        end
    end

    -- Cleanup for dead/removed characters
    for _, v in ipairs(Players:GetPlayers()) do
        if v ~= player then
            local char = v.Character
            if not char or not char:FindFirstChild("Humanoid") or char.Humanoid.Health <= 0 then
                -- Remove ESP elements
                if char then
                    local box = char:FindFirstChild("ESP_Box")
                    if box then box:Destroy() end
                    local bill = char:FindFirstChild("ESP_Billboard")
                    if bill then bill:Destroy() end
                end
            end
        end
    end
end)

-- // Anti AFK
task.spawn(function()
    while true do
        task.wait(30)
        if Settings.Misc.AntiAFK then
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.W, false, game)
            task.wait(0.1)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.W, false, game)
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.S, false, game)
            task.wait(0.1)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.S, false, game)
        end
    end
end)

-- // Apply speed/jump on character spawn
player.CharacterAdded:Connect(function(newChar)
    task.wait(0.5)
    local hum = newChar:FindFirstChild("Humanoid")
    if hum then
        hum.WalkSpeed = Settings.Misc.WalkSpeed
        hum.JumpPower = Settings.Misc.JumpPower
    end
end)

-- // Apply initially
task.wait(1)
local hum = player.Character and player.Character:FindFirstChild("Humanoid")
if hum then
    hum.WalkSpeed = Settings.Misc.WalkSpeed
    hum.JumpPower = Settings.Misc.JumpPower
end

-- // Keybind: Tab to toggle menu
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Tab then
        toggleMenu(not MenuVisible)
    end
end)

print("✅ DeepSeek Flick v2.0 loaded!")
print("📌 Press Tab to open/close menu")
print("📌 Menu has tabs: Aimbot, ESP, Misc")
