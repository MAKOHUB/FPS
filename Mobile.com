--// FPS Boost Script v4 (UI โหลดเต็มจอ + วงรีโหลด)
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- UI โหลดเต็มจอพร้อมวงรี
local function ShowLoadingUI(callback)
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    -- พื้นหลังมืด
    local Bg = Instance.new("Frame")
    Bg.Size = UDim2.new(1, 0, 1, 0)
    Bg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Bg.BorderSizePixel = 0
    Bg.Parent = ScreenGui

    -- วงรีโหลด
    local Circle = Instance.new("ImageLabel")
    Circle.Size = UDim2.new(0, 200, 0, 200)
    Circle.Position = UDim2.new(0.5, -100, 0.5, -100)
    Circle.BackgroundTransparency = 1
    Circle.Image = "rbxassetid://11505001309" -- รูปวงแหวนโหลด
    Circle.ImageColor3 = Color3.fromRGB(0, 170, 255)
    Circle.Parent = Bg

    -- ข้อความตรงกลาง
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 50)
    Title.Position = UDim2.new(0, 0, 0.5, -25)
    Title.BackgroundTransparency = 1
    Title.Text = "MAKO HUB Boost FPS"
    Title.Font = Enum.Font.SourceSansBold
    Title.TextSize = 28
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextStrokeTransparency = 0.2
    Title.Parent = Bg

    -- เปอร์เซ็นต์โหลด
    local PercentLabel = Instance.new("TextLabel")
    PercentLabel.Size = UDim2.new(1, 0, 0, 50)
    PercentLabel.Position = UDim2.new(0, 0, 0.5, 20)
    PercentLabel.BackgroundTransparency = 1
    PercentLabel.Text = "0%"
    PercentLabel.Font = Enum.Font.SourceSansBold
    PercentLabel.TextSize = 24
    PercentLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    PercentLabel.TextStrokeTransparency = 0.3
    PercentLabel.Parent = Bg

    -- แอนิเมชันโหลด
    for i = 1, 100 do
        Circle.Rotation = i * 3.6
        PercentLabel.Text = tostring(i) .. "%"
        task.wait(0.02)
    end

    ScreenGui:Destroy()
    callback()
end

-- ฟังก์ชันปรับตัวละคร
local function CleanCharacter(char)
    for _, item in ipairs(char:GetDescendants()) do
        if item:IsA("Accessory") or item:IsA("Hat") then
            item:Destroy()
        elseif item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
            item:Destroy()
        elseif item:IsA("Decal") and item.Name == "face" then
            item:Destroy()
        elseif item:IsA("BasePart") then
            item.Material = Enum.Material.SmoothPlastic
            item.Reflectance = 0
            item.CastShadow = false
        elseif item:IsA("Decal") or item:IsA("Texture") then
            item:Destroy()
        end
    end
end

-- ลบของในผู้เล่นทุกคน
local function CleanAllPlayers()
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then
            CleanCharacter(player.Character)
        end
        player.CharacterAdded:Connect(function(char)
            char:WaitForChild("Humanoid")
            task.wait(0.5)
            CleanCharacter(char)
        end)
    end
end

-- ปรับท้องฟ้าและแสง
local function SetBlueSky()
    Lighting:ClearAllChildren()
    local sky = Instance.new("Sky")
    sky.SkyboxBk = ""
    sky.SkyboxDn = ""
    sky.SkyboxFt = ""
    sky.SkyboxLf = ""
    sky.SkyboxRt = ""
    sky.SkyboxUp = ""
    sky.CelestialBodiesShown = false
    sky.Parent = Lighting

    Lighting.Ambient = Color3.fromRGB(135, 206, 235)
    Lighting.OutdoorAmbient = Color3.fromRGB(135, 206, 235)
    Lighting.Brightness = 1.5
    Lighting.EnvironmentDiffuseScale = 0.5
    Lighting.EnvironmentSpecularScale = 0.3
end

-- ลบเทกซ์เจอร์ของแมพ
local function CleanMapTextures()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Material = Enum.Material.SmoothPlastic
            obj.CastShadow = false
        elseif obj:IsA("Texture") or obj:IsA("Decal") then
            obj:Destroy()
        end
    end
end

-- สร้างตัวบอก FPS
local function CreateFPSCounter()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local TextLabel = Instance.new("TextLabel")
    TextLabel.Size = UDim2.new(0, 200, 0, 50)
    TextLabel.Position = UDim2.new(0, 10, 0, 10)
    TextLabel.BackgroundTransparency = 1
    TextLabel.TextColor3 = Color3.new(1, 1, 1)
    TextLabel.TextStrokeTransparency = 0
    TextLabel.Font = Enum.Font.SourceSansBold
    TextLabel.TextSize = 24
    TextLabel.Parent = ScreenGui

    local lastUpdate = tick()
    local frameCount = 0

    RunService.RenderStepped:Connect(function()
        frameCount += 1
        local now = tick()
        if now - lastUpdate >= 1 then
            TextLabel.Text = "FPS: " .. tostring(frameCount)
            frameCount = 0
            lastUpdate = now
        end
    end)
end

-- เริ่มรันหลังโหลด
ShowLoadingUI(function()
    CleanAllPlayers()
    CleanMapTextures()
    SetBlueSky()
    CreateFPSCounter()
end)

-- ผู้เล่นใหม่เข้ามาให้ทำด้วย
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(char)
        char:WaitForChild("Humanoid")
        task.wait(0.5)
        CleanCharacter(char)
    end)
end)
