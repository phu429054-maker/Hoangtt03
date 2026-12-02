local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local afkBoost = remotes:WaitForChild("AfkBoost")
local shotFx = remotes:WaitForChild("ShotFx")
local herdShoot = remotes:WaitForChild("HerdShoot")
local herdWatch = remotes:WaitForChild("HerdWatch")
local eggAction = remotes:WaitForChild("EggAction")

local RARITY_RANK = {
    ["COMMON"] = 1,
    ["UNCOMMON"] = 2,
    ["RARE"] = 3,
    ["EPIC"] = 4,
    ["LEGENDARY"] = 5,
    ["MYTHIC"] = 6,
    ["SECRET"] = 7,
    ["GOD"] = 8,
}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "hoangtt03Script"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 220, 0, 240)
mainFrame.Position = UDim2.new(0, 20, 0.5, -120)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = mainFrame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(60, 60, 60)
stroke.Thickness = 1
stroke.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "hoangtt.03 script"
title.TextColor3 = Color3.fromRGB(220, 220, 220)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local function makeButton(text, posY)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 40)
    btn.Position = UDim2.new(0, 10, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    btn.TextScaled = true
    btn.Font = Enum.Font.Gotham
    btn.Parent = mainFrame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(70, 70, 70)
    s.Thickness = 1
    s.Parent = btn
    return btn
end

local afkButton = makeButton("Vô hạn ×2: TẮT", 35)
local shotButton = makeButton("Tự Bắn Thú Xịn: TẮT", 85)
local skipButton = makeButton("Bỏ Qua Xem Trứng: TẮT", 135)
local equipButton = makeButton("Tự Trang Bị Pet: TẮT", 185)

local afkActive = false
local afkTask = nil

local function toggleAfk()
    afkActive = not afkActive
    if afkActive then
        afkButton.Text = "Vô hạn ×2: BẬT"
        afkButton.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
        afkTask = task.spawn(function()
            while afkActive do
                afkBoost:FireServer()
                task.wait(0.5)
            end
        end)
    else
        afkButton.Text = "Vô hạn ×2: TẮT"
        afkButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        if afkTask then
            task.cancel(afkTask)
            afkTask = nil
        end
    end
end

afkButton.MouseButton1Click:Connect(toggleAfk)

local skipActive = false
local skipTask = nil

local function toggleSkip()
    skipActive = not skipActive
    if skipActive then
        skipButton.Text = "Bỏ Qua Xem Trứng: BẬT"
        skipButton.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
        skipTask = task.spawn(function()
            while skipActive do
                herdWatch:FireServer({3, 2, 1, 4})
                task.wait(0.5)
            end
        end)
    else
        skipButton.Text = "Bỏ Qua Xem Trứng: TẮT"
        skipButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        if skipTask then
            task.cancel(skipTask)
            skipTask = nil
        end
    end
end

skipButton.MouseButton1Click:Connect(toggleSkip)

local equipActive = false
local equipTask = nil

local function toggleEquip()
    equipActive = not equipActive
    if equipActive then
        equipButton.Text = "Tự Trang Bị Pet: BẬT"
        equipButton.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
        equipTask = task.spawn(function()
            while equipActive do
                eggAction:FireServer("EquipBest")
                task.wait(0.5)
            end
        end)
    else
        equipButton.Text = "Tự Trang Bị Pet: TẮT"
        equipButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        if equipTask then
            task.cancel(equipTask)
            equipTask = nil
        end
    end
end

equipButton.MouseButton1Click:Connect(toggleEquip)

local shotActive = false
local shotTask = nil

local function getBillboardRarity(billboard)
    local label = billboard:FindFirstChildWhichIsA("TextLabel", true)
    if not label then return 0 end
    local text = label.Text:upper():gsub("%s", "")
    for rarity, rank in pairs(RARITY_RANK) do
        if text:find(rarity) then
            return rank
        end
    end
    return 0
end

local function getBillboardPosition(billboard)
    local adornee = billboard.Adornee
    if not adornee then
        adornee = billboard.Parent
    end
    if not adornee then return nil end
    if adornee:IsA("Attachment") then
        return adornee.WorldPosition
    elseif adornee:IsA("BasePart") then
        return adornee.Position
    end
    return nil
end

local function getAnimalId(billboard)
    local parent = billboard.Parent
    while parent and parent ~= workspace do
        if parent:IsA("Model") then
            local idValue = parent:FindFirstChild("Id") or parent:FindFirstChild("ID") or parent:FindFirstChild("AnimalId")
            if idValue and (idValue:IsA("IntValue") or idValue:IsA("NumberValue") or idValue:IsA("StringValue")) then
                return idValue.Value
            end
            if parent:GetAttribute("Id") then
                return parent:GetAttribute("Id")
            end
            if parent:GetAttribute("AnimalId") then
                return parent:GetAttribute("AnimalId")
            end
        end
        parent = parent.Parent
    end
    return nil
end

local function findBestAnimal()
    local bestRank = 0
    local bestPos = nil
    local bestId = nil
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BillboardGui") then
            local rank = getBillboardRarity(obj)
            if rank > bestRank then
                local pos = getBillboardPosition(obj)
                if pos then
                    bestRank = rank
                    bestPos = pos
                    bestId = getAnimalId(obj)
                end
            end
        end
    end
    return bestPos, bestRank, bestId
end

local function autoShotLoop()
    while shotActive do
        local pos, rank, id = findBestAnimal()
        if pos then
            if id then
                herdShoot:FireServer(id)
            end
            shotFx:FireServer(pos)
        end
        task.wait(0.3)
    end
end

local function toggleShot()
    shotActive = not shotActive
    if shotActive then
        shotButton.Text = "Tự Bắn Thú Xịn: BẬT"
        shotButton.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
        shotTask = task.spawn(autoShotLoop)
    else
        shotButton.Text = "Tự Bắn Thú Xịn: TẮT"
        shotButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        if shotTask then
            task.cancel(shotTask)
            shotTask = nil
        end
    end
end

shotButton.MouseButton1Click:Connect(toggleShot)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        mainFrame.Visible = not mainFrame.Visible
    end
end)
