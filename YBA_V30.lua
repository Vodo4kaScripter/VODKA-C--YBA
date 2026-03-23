-- [[ VODKA.CC OFFICIAL V30 : REPAIRED RADAR & FULL ESP ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local Config = { 
    Speed = 0.23, 
    UseSpeed = false, 
    UseItems = true, 
    UsePlayers = false,
    AutoFarm = false,
    FarmSpeed = 125 
}

local IgnoreList = {}

-- [[ ИНТЕРФЕЙС ]] --
if LocalPlayer.PlayerGui:FindFirstChild("VodkaCC_V30") then LocalPlayer.PlayerGui.VodkaCC_V30:Destroy() end
local SG = Instance.new("ScreenGui", LocalPlayer.PlayerGui) SG.Name = "VodkaCC_V30" SG.ResetOnSpawn = false
local Main = Instance.new("Frame", SG) Main.Size = UDim2.new(0, 220, 0, 280) Main.Position = UDim2.new(0.05, 0, 0.4, 0)
Main.BackgroundColor3 = Color3.fromRGB(10, 10, 10) Main.Active = true Main.Draggable = true Instance.new("UICorner", Main)

local CloseBtn = Instance.new("TextButton", Main) CloseBtn.Size = UDim2.new(0, 30, 0, 30) CloseBtn.Position = UDim2.new(1, -35, 0, 5)
CloseBtn.Text = "X" CloseBtn.TextColor3 = Color3.new(1,0,0) CloseBtn.BackgroundColor3 = Color3.fromRGB(20,20,20) Instance.new("UICorner", CloseBtn)
CloseBtn.MouseButton1Click:Connect(function() SG:Destroy() Config.AutoFarm = false end)

local function CreateBtn(txt, pos, cb)
    local b = Instance.new("TextButton", Main) b.Size = UDim2.new(0.9, 0, 0, 40) b.Position = UDim2.new(0.05, 0, 0, pos)
    b.Text = txt b.BackgroundColor3 = Color3.fromRGB(30, 30, 30) b.TextColor3 = Color3.new(1, 1, 1) b.Font = Enum.Font.GothamBold Instance.new("UICorner", b)
    b.MouseButton1Click:Connect(function() cb(b) end) return b
end

CreateBtn("SPEED: OFF", 50, function(b) Config.UseSpeed = not Config.UseSpeed b.Text = Config.UseSpeed and "SPEED: ON" or "SPEED: OFF" end)
CreateBtn("ITEM ESP: ON", 100, function(b) Config.UseItems = not Config.UseItems b.Text = Config.UseItems and "ITEM ESP: ON" or "ITEM ESP: OFF" end)
CreateBtn("PLAYER ESP: OFF", 150, function(b) Config.UsePlayers = not Config.UsePlayers b.Text = Config.UsePlayers and "PLAYER ESP: ON" or "PLAYER ESP: OFF" end)
CreateBtn("AUTO FARM: OFF", 200, function(b) Config.AutoFarm = not Config.AutoFarm b.Text = Config.AutoFarm and "AUTO FARM: ON" or "AUTO FARM: OFF" IgnoreList = {} end)

-- [[ ESP SYSTEM (ГЛОБАЛЬНАЯ) ]] --
local function ApplyESP(obj, text, color, isPlayer)
    if obj:FindFirstChild("VodkaTag") then 
        local tag = obj.VodkaTag:FindFirstChildOfClass("BillboardGui")
        if tag then tag.Enabled = isPlayer and Config.UsePlayers or (not isPlayer and Config.UseItems) end
        return 
    end
    local f = Instance.new("Folder", obj) f.Name = "VodkaTag"
    local b = Instance.new("BillboardGui", f) b.AlwaysOnTop = true b.Size = UDim2.new(0,120,0,30) b.Adornee = obj
    local l = Instance.new("TextLabel", b) l.Size = UDim2.new(1,0,1,0) l.BackgroundTransparency = 1 l.TextColor3 = color l.Font = Enum.Font.GothamBold l.TextSize = 11
    
    task.spawn(function()
        while obj and obj.Parent and SG.Parent do
            local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if myHrp then
                local pos = obj:IsA("Model") and obj:GetModelCFrame().Position or obj.Position
                l.Text = text .. " [" .. math.floor((myHrp.Position - pos).Magnitude) .. "m]"
            end
            b.Enabled = isPlayer and Config.UsePlayers or (not isPlayer and Config.UseItems)
            task.wait(1)
        end
    end)
end

-- [[ АВТОФАРМ 2.0 (БЕЗ ТУПНЯКОВ) ]] --
task.spawn(function()
    while task.wait(0.2) do
        if not Config.AutoFarm or not SG.Parent then continue end
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end

        local itemsFolder = workspace:FindFirstChild("Item_Spawns") and workspace.Item_Spawns:FindFirstChild("Items")
        local target = nil
        local minDist = math.huge

        if itemsFolder then
            local children = itemsFolder:GetChildren()
            if #children == 0 then -- Если предметов вообще нет, только тогда взлетаем
                hrp.CFrame = hrp.CFrame * CFrame.new(math.random(-20,20), 100, math.random(-20,20))
                task.wait(1)
                continue
            end

            for _, item in pairs(children) do
                local p = item:FindFirstChildWhichIsA("ProximityPrompt", true)
                if p and not IgnoreList[item] then
                    local d = (hrp.Position - item:GetModelCFrame().Position).Magnitude
                    if d < minDist then minDist = d target = item end
                end
            end
        end

        if target then
            local tPos = target:GetModelCFrame()
            local tween = TweenService:Create(hrp, TweenInfo.new((hrp.Position - tPos.Position).Magnitude / Config.FarmSpeed, Enum.EasingStyle.Linear), {CFrame = tPos})
            tween:Play()
            
            local s = tick()
            repeat task.wait() until (hrp.Position - tPos.Position).Magnitude < 6 or (tick() - s) > 5 or not Config.AutoFarm
            
            if Config.AutoFarm and (hrp.Position - tPos.Position).Magnitude < 10 then
                fireproximityprompt(target:FindFirstChildWhichIsA("ProximityPrompt", true))
                task.wait(0.1)
                IgnoreList[target] = true
            end
            tween:Cancel()
        end
    end
end)

-- [[ ГЛАВНЫЙ ЦИКЛ ОБНОВЛЕНИЯ ]] --
RunService.Heartbeat:Connect(function()
    if not SG.Parent then return end
    
    -- ESP Игроков
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            ApplyESP(p.Character.HumanoidRootPart, p.DisplayName, Color3.new(1, 1, 1), true)
        end
    end
    
    -- ESP Предметов
    local items = workspace:FindFirstChild("Item_Spawns") and workspace.Item_Spawns:FindFirstChild("Items")
    if items then
        for _, m in pairs(items:GetChildren()) do
            if m:IsA("Model") then
                local p = m:FindFirstChildWhichIsA("ProximityPrompt", true)
                ApplyESP(m, (p and p.ObjectText:upper() or "ITEM"), Color3.new(1, 1, 0), false)
            end
        end
    end

    -- Спидхак
    if Config.UseSpeed and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp, hum = LocalPlayer.Character.HumanoidRootPart, LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.MoveDirection.Magnitude > 0 then hrp.CFrame = hrp.CFrame + (hum.MoveDirection * Config.Speed) end
    end
end)

UserInputService.InputBegan:Connect(function(i, g) if not g and i.KeyCode == Enum.KeyCode.Insert then Main.Visible = not Main.Visible end end)
