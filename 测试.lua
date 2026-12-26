--@ArceusMetadata:OnAmITwnMCUUXjByOwNfMHZAY1RlA0U4ZH9SfXxEWwgNVUgaZ0BDRQcQPF1nCgl/QE8JQn5gT0J3GWcrJAQTKFpKERIkVhUiICYkITowORReemdqQwZgZUJ1Vn8WBjAzMFYtaU8IXlBQQAx6WgIATkAUTDFYVz1RTUJVLyITEGYPZ35/Uk8lSkhSBG5LVSA2cX13f30iRQE5GTdWDGVkSXlUZg1FbGB0H2suGFgABUVKGmkfSw==
local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService   = game:GetService("RunService")
local Lighting     = game:GetService("Lighting")
local LocalPlayer  = Players.LocalPlayer

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Lisz123456789/DBNB/main/DBUI"))()

local Window = Library:Window({
    ToggleKeybind = Enum.KeyCode.RightControl,
    Icon = "rbxassetid://71953031400395",
    Title = "ink_破坏者谜团2",
    IntroText = "",
    ConfigId = "ink_Forseken",
})
Library:EnableQuickButtons()

local function notify(title, content)
    Library:Notify(tostring(title) .. (content and ("\n" .. tostring(content)) or ""))
end

local function makeSlider(cat, cfg)
    return cat:Input({
        Title = string.format("%s (%s~%s)", cfg.Title, cfg.Min or 0, cfg.Max or 100),
        Icon = cfg.Icon or "sliders-horizontal",
        Placeholder = tostring(cfg.Default or cfg.Min or 0),
        Callback = function(v)
            local n = tonumber(v)
            if not n then return end
            n = math.clamp(n, cfg.Min or 0, cfg.Max or 100)
            if cfg.Step then n = math.floor(n / cfg.Step + 0.5) * cfg.Step end
            if cfg.Callback then cfg.Callback(n) end
        end
    })
end

local COLOR_OPTIONS = {
    {name="红", color=Color3.fromRGB(255, 0, 0)},
    {name="绿", color=Color3.fromRGB(0, 255, 0)},
    {name="蓝", color=Color3.fromRGB(0, 120, 255)},
    {name="黄", color=Color3.fromRGB(255, 215, 0)},
    {name="白", color=Color3.fromRGB(255, 255, 255)},
    {name="黑", color=Color3.fromRGB(0, 0, 0)},
    {name="紫", color=Color3.fromRGB(183, 0, 255)},
    {name="橙", color=Color3.fromRGB(255, 150, 0)},
    {name="青", color=Color3.fromRGB(0, 255, 219)},
    {name="粉", color=Color3.fromRGB(255, 105, 180)},
}
local COLOR_NAMES = {}
for _, o in ipairs(COLOR_OPTIONS) do table.insert(COLOR_NAMES, o.name) end

local function colorNameOf(c)
    if not c then return "白" end
    for _, o in ipairs(COLOR_OPTIONS) do
        if math.abs(o.color.R - c.R) < 0.05
            and math.abs(o.color.G - c.G) < 0.05
            and math.abs(o.color.B - c.B) < 0.05 then
            return o.name
        end
    end
    return "白"
end

local function makeColorPicker(cat, cfg)
    return cat:Dropdown({
        Title = cfg.Title,
        Icon = "palette",
        Options = COLOR_NAMES,
        Default = colorNameOf(cfg.Default),
        Callback = function(v)
            for _, o in ipairs(COLOR_OPTIONS) do
                if o.name == v then
                    if cfg.Callback then cfg.Callback(o.color) end
                    return
                end
            end
        end
    })
end

local MainTab  = Window:Category({ Title = "主要功能", Icon = "settings" })
local AimTab   = Window:Category({ Title = "自瞄",     Icon = "crosshair" })
local TransTab = Window:Category({ Title = "传送",     Icon = "send" })
local C_Normal  = Window:Category({ Title = "透视玩家", Icon = "user" })
local C_Sheriff = Window:Category({ Title = "透视警长", Icon = "shield" })
local C_Killer  = Window:Category({ Title = "透视杀手", Icon = "alert-triangle" })
local C_Coin    = Window:Category({ Title = "透视硬币", Icon = "circle" })
local C_Gun     = Window:Category({ Title = "透视枪械", Icon = "target" })

MainTab:Button({
    Title = "查看实时状态",
    Icon = "activity",
    Callback = function()
        local char = LocalPlayer.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        local health = hum and math.floor(hum.Health) or 0
        local ping = 0
        pcall(function()
            ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        notify("实时状态", "生命: "..health.." | 延迟: "..ping.."ms | 在线: "..#Players:GetPlayers().."人")
    end
})

MainTab:Button({
    Title = "飞行",
    Icon = "plane",
    Callback = function()
        local ok, err = pcall(function()
            local url = "https://raw.githubusercontent.com/inkkkkkkkk/Theinkremains/refs/heads/main/%E9%A3%9E%E8%A1%8C%E8%84%9A%E6%9C%AC.lua"
            local func = loadstring(game:HttpGet(url))
            if func then func() else error("loadstring 失败") end
        end)
        if not ok then
            warn("[ink_HUB] 飞行脚本加载失败: " .. tostring(err))
            notify("加载失败", "飞行脚本加载出错")
        end
    end
})

local speedEnabled = false
local speedValue   = 16
MainTab:Toggle({
    Title = "启用修改速度", Icon = "zap", Default = false,
    Callback = function(v)
        speedEnabled = v
        local char = LocalPlayer.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v and speedValue or 16 end
    end
})
makeSlider(MainTab, { Title="修改速度", Min=16, Max=100, Default=16, Step=1,
    Callback = function(v)
        speedValue = v
        if speedEnabled then
            local char = LocalPlayer.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = v end
        end
    end
})

local jumpEnabled = false
local jumpValue   = 50
MainTab:Toggle({
    Title = "启用修改跳跃高度", Icon = "arrow-up", Default = false,
    Callback = function(v)
        jumpEnabled = v
        local char = LocalPlayer.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = v and jumpValue or 50 end
    end
})
makeSlider(MainTab, { Title="修改跳跃高度", Min=20, Max=200, Default=50, Step=1,
    Callback = function(v)
        jumpValue = v
        if jumpEnabled then
            local char = LocalPlayer.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum.JumpPower = v end
        end
    end
})

makeSlider(MainTab, { Title="视野", Min=60, Max=120, Default=70, Step=1,
    Callback = function(v) workspace.CurrentCamera.FieldOfView = v end
})

local xrayenabled = false
local xraytransparency = 0.6
local originaltransparencies = {}
MainTab:Toggle({
    Title = "X光", Icon = "eye", Default = false,
    Callback = function(v)
        xrayenabled = v
        if v then
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") and not obj:IsDescendantOf(LocalPlayer.Character) then
                    originaltransparencies[obj] = obj.Transparency
                    obj.Transparency = xraytransparency
                end
            end
        else
            for obj, t in pairs(originaltransparencies) do
                if obj and obj.Parent then obj.Transparency = t end
            end
            originaltransparencies = {}
        end
    end
})
makeSlider(MainTab, { Title="X光透明度", Min=0, Max=100, Default=60, Step=1,
    Callback = function(v)
        xraytransparency = v / 100
        if xrayenabled then
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart")
                    and not obj:IsDescendantOf(LocalPlayer.Character)
                    and originaltransparencies[obj] then
                    obj.Transparency = v / 100
                end
            end
        end
    end
})

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.1)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        if speedEnabled then hum.WalkSpeed = speedValue end
        if jumpEnabled then hum.JumpPower = jumpValue end
    end
end)

local function findSafePosition(targetHrp, baseDistance)
    local angles = {
        Vector3.new(0, 0, baseDistance),
        Vector3.new(0, 0, -baseDistance),
        Vector3.new(baseDistance, 0, 0),
        Vector3.new(-baseDistance, 0, 0),
        Vector3.new(baseDistance * 0.7, 0, baseDistance * 0.7),
        Vector3.new(-baseDistance * 0.7, 0, baseDistance * 0.7),
    }
    local distances = { baseDistance, 3, 1.5 }
    for _, dist in ipairs(distances) do
        for _, offset in ipairs(angles) do
            local curOffset = offset * (dist / baseDistance)
            local targetCFrame = targetHrp.CFrame * CFrame.new(curOffset)
            local pos = targetCFrame.Position + Vector3.new(0, 2, 0)
            local boxSize = Vector3.new(3, 4, 3)
            local params = OverlapParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = { LocalPlayer.Character, targetHrp.Parent }
            local parts = workspace:GetPartBoundsInBox(CFrame.new(pos), boxSize, params)
            local blocked = false
            for _, p in ipairs(parts) do
                if p.CanCollide and p.Transparency < 0.8 then blocked = true; break end
            end
            if not blocked then return targetCFrame end
        end
    end
    return targetHrp.CFrame * CFrame.new(0, 0, baseDistance)
end

local killerRadarEnabled  = false
local sheriffRadarEnabled = false
local radarDistance = 40
local radarHighlights = {}
local mySelfHighlight = nil
local selfHighlightConn = nil
local radarGui = nil
local isRadarUIOpen = false
local radarSound = nil

local function updateSelfHighlight(active, color)
    local char = LocalPlayer.Character
    if not char then return end
    if active then
        if not mySelfHighlight or mySelfHighlight.Parent ~= char then
            if mySelfHighlight then mySelfHighlight:Destroy() end
            mySelfHighlight = Instance.new("Highlight")
            mySelfHighlight.Name = "ink_SelfGradientOutline"
            mySelfHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            mySelfHighlight.FillTransparency = 1
            mySelfHighlight.OutlineTransparency = 0
            mySelfHighlight.Adornee = char
            mySelfHighlight.Parent = char
        end
        mySelfHighlight.Enabled = true
        if color then
            if selfHighlightConn then selfHighlightConn:Disconnect(); selfHighlightConn = nil end
            mySelfHighlight.OutlineColor = color
            mySelfHighlight.FillColor = color
            elseif not selfHighlightConn then
                selfHighlightConn = RunService.Heartbeat:Connect(function()
                    if mySelfHighlight and mySelfHighlight.Enabled then
                        local t = (math.sin(tick() * 4) + 1) / 2
                        local c = Color3.fromRGB(255,0,0):Lerp(Color3.fromRGB(0,120,255), t)
                        mySelfHighlight.OutlineColor = c
                        mySelfHighlight.FillColor = c
                    end
                end)
            end
        else
            if mySelfHighlight then mySelfHighlight.Enabled = false end
            if selfHighlightConn then selfHighlightConn:Disconnect(); selfHighlightConn = nil end
        end
    end

local function createPersistentRadarUI()
    if radarGui and radarGui.Parent then return end
    radarGui = Instance.new("ScreenGui")
    radarGui.Name = "ink_RadarPersistent"
    radarGui.ResetOnSpawn = false
    radarGui.IgnoreGuiInset = true
    radarGui.DisplayOrder = 999998
    radarGui.Parent = game:GetService("CoreGui")

    local frame = Instance.new("Frame")
    frame.Name = "RadarFrame"
    frame.Size = UDim2.fromOffset(260, 65)
    frame.AnchorPoint = Vector2.new(1, 1)
    frame.Position = UDim2.new(1, 300, 1, -100)
    frame.BackgroundTransparency = 1
    frame.Parent = radarGui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

    local stroke = Instance.new("UIStroke", frame)
    stroke.Name = "RadarStroke"
    stroke.Color = Color3.fromRGB(255,255,255)
    stroke.Transparency = 0.2
    stroke.Thickness = 1.5

    local baseBg = Instance.new("Frame", frame)
    baseBg.Size = UDim2.fromScale(1,1)
    baseBg.BackgroundColor3 = Color3.fromRGB(100,100,100)
    baseBg.BackgroundTransparency = 0.5
    baseBg.ZIndex = 1
    Instance.new("UICorner", baseBg).CornerRadius = UDim.new(0, 8)

    local tBase = Instance.new("TextLabel", baseBg)
    tBase.Name = "TitleBase"
    tBase.Size = UDim2.new(1,-50,0,20)
    tBase.Position = UDim2.new(0,50,0,12)
    tBase.BackgroundTransparency = 1
    tBase.Text = "威胁靠近"
    tBase.TextColor3 = Color3.fromRGB(80,80,80)
    tBase.Font = Enum.Font.GothamBold
    tBase.TextSize = 15
    tBase.TextXAlignment = Enum.TextXAlignment.Left
    tBase.ZIndex = 3

    local cBase = Instance.new("TextLabel", baseBg)
    cBase.Name = "ContentBase"
    cBase.Size = UDim2.new(1,-50,0,20)
    cBase.Position = UDim2.new(0,50,0,32)
    cBase.BackgroundTransparency = 1
    cBase.Text = "请小心！"
    cBase.TextColor3 = Color3.fromRGB(120,120,120)
    cBase.Font = Enum.Font.Gotham
    cBase.TextSize = 13
    cBase.TextXAlignment = Enum.TextXAlignment.Left
    cBase.ZIndex = 3

    local fillBg = Instance.new("Frame", frame)
    fillBg.Size = UDim2.fromScale(1,1)
    fillBg.BackgroundColor3 = Color3.fromRGB(25,25,25)
    fillBg.BackgroundTransparency = 0
    fillBg.ZIndex = 2
    Instance.new("UICorner", fillBg).CornerRadius = UDim.new(0, 8)

    local bgGrad = Instance.new("UIGradient", fillBg)
    bgGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.9, 1),
        NumberSequenceKeypoint.new(0.91, 0),
        NumberSequenceKeypoint.new(1, 0)
    })
    bgGrad.Offset = Vector2.new(-1, 0)

    local tFill = Instance.new("TextLabel", fillBg)
    tFill.Name = "TitleFill"
    tFill.Size = UDim2.new(1,-50,0,20)
    tFill.Position = UDim2.new(0,50,0,12)
    tFill.BackgroundTransparency = 1
    tFill.Text = "威胁靠近"
    tFill.TextColor3 = Color3.fromRGB(255,255,255)
    tFill.Font = Enum.Font.GothamBold
    tFill.TextSize = 15
    tFill.TextXAlignment = Enum.TextXAlignment.Left
    tFill.ZIndex = 3

    local cFill = Instance.new("TextLabel", fillBg)
    cFill.Name = "ContentFill"
    cFill.Size = UDim2.new(1,-50,0,20)
    cFill.Position = UDim2.new(0,50,0,32)
    cFill.BackgroundTransparency = 1
    cFill.Text = "请小心！"
    cFill.TextColor3 = Color3.fromRGB(180,180,180)
    cFill.Font = Enum.Font.Gotham
    cFill.TextSize = 13
    cFill.TextXAlignment = Enum.TextXAlignment.Left
    cFill.ZIndex = 3

    TweenService:Create(frame, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        { Position = UDim2.new(1, -20, 1, -100) }):Play()
    TweenService:Create(bgGrad, TweenInfo.new(1.5, Enum.EasingStyle.Linear),
        { Offset = Vector2.new(1, 0) }):Play()
    isRadarUIOpen = true
end

local function updateRadarUI(killerNear, sheriffNear)
    local anyThreat = killerNear or sheriffNear
    if anyThreat then
        if not isRadarUIOpen then
            createPersistentRadarUI()
            if not radarSound then
                radarSound = Instance.new("Sound")
                radarSound.SoundId = "rbxassetid://87047730068459"
                radarSound.Volume = 5
                radarSound.Looped = false
                radarSound.Parent = game:GetService("SoundService")
            end
            radarSound:Play()
        end
        local frame = radarGui:FindFirstChild("RadarFrame")
        if not frame then return end
        local fillBg = frame:FindFirstChildWhichIsA("Frame", true)
        local stroke = frame:FindFirstChild("RadarStroke")
        local tb = frame:FindFirstChild("TitleBase", true)
        local cb = frame:FindFirstChild("ContentBase", true)
        local tf = frame:FindFirstChild("TitleFill", true)
        local cf = frame:FindFirstChild("ContentFill", true)
        if killerNear and sheriffNear then
            tb.Text = "极度危险！"; cb.Text = "杀手和警长同时靠近"
            tf.Text = "极度危险！"; cf.Text = "杀手和警长同时靠近"
            fillBg.BackgroundColor3 = Color3.fromRGB(30,10,30)
            if not stroke:FindFirstChildOfClass("UIGradient") then
                local g = Instance.new("UIGradient")
                g.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255,0,0)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150,0,150)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(0,120,255)),
                })
                g.Parent = stroke
            end
        elseif killerNear then
            tb.Text = "警告：杀手"; cb.Text = "杀手正在靠近你！"
            tf.Text = "警告：杀手"; cf.Text = "杀手正在靠近你！"
            fillBg.BackgroundColor3 = Color3.fromRGB(40,10,10)
            local g = stroke:FindFirstChildOfClass("UIGradient")
            if g then g:Destroy() end
            stroke.Color = Color3.fromRGB(255,0,0)
        elseif sheriffNear then
            tb.Text = "警告：警长"; cb.Text = "警长正在靠近你！"
            tf.Text = "警告：警长"; cf.Text = "警长正在靠近你！"
            fillBg.BackgroundColor3 = Color3.fromRGB(10,20,40)
            local g = stroke:FindFirstChildOfClass("UIGradient")
            if g then g:Destroy() end
            stroke.Color = Color3.fromRGB(0,120,255)
        end
    elseif isRadarUIOpen and radarGui then
        isRadarUIOpen = false
        local frame = radarGui:FindFirstChild("RadarFrame")
        if frame then
            local t = TweenService:Create(frame,
                TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
                { Position = UDim2.new(1, 300, 1, -100) })
            t:Play()
            t.Completed:Wait()
        end
        radarGui:Destroy()
        radarGui = nil
    end
end

task.spawn(function()
    while true do
        task.wait(0.1)
        local char = LocalPlayer.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        local killerNear, sheriffNear = false, false
        if hrp then
            local myRole = "Normal"
            local myBp = LocalPlayer:FindFirstChild("Backpack") or char:FindFirstChildOfClass("Backpack")
            local myHasKnife = (myBp and myBp:FindFirstChild("Knife")) or char:FindFirstChild("Knife")
            local myHasGun   = (myBp and myBp:FindFirstChild("Gun"))   or char:FindFirstChild("Gun")
            if myHasGun then myRole = "Sheriff"
            elseif myHasKnife then myRole = "Killer" end

            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local eHrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if eHrp and (hrp.Position - eHrp.Position).Magnitude <= radarDistance then
                        local bp = p:FindFirstChild("Backpack") or p.Character:FindFirstChildOfClass("Backpack")
                        local hasKnife = (bp and bp:FindFirstChild("Knife")) or p.Character:FindFirstChild("Knife")
                        local hasGun   = (bp and bp:FindFirstChild("Gun"))   or p.Character:FindFirstChild("Gun")
                        local isThreat, hlColor = false, nil
                        if (myRole == "Normal" or myRole == "Sheriff") and killerRadarEnabled and hasKnife then
                            isThreat = true; hlColor = Color3.fromRGB(255,0,0); killerNear = true
                        end
                        if (myRole == "Normal" or myRole == "Killer") and sheriffRadarEnabled and hasGun then
                            isThreat = true
                            hlColor = hlColor and Color3.fromRGB(150,0,150) or Color3.fromRGB(0,120,255)
                            sheriffNear = true
                        end
                        if isThreat and hlColor then
                            if not radarHighlights[p] or not radarHighlights[p].Parent then
                                local hl = Instance.new("Highlight")
                                hl.Name = "ink_RadarOutline"
                                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                hl.FillTransparency = 1
                                hl.OutlineTransparency = 0
                                hl.Adornee = p.Character
                                hl.Parent = p.Character
                                radarHighlights[p] = hl
                            end
                            radarHighlights[p].OutlineColor = hlColor
                            radarHighlights[p].FillColor = hlColor
                        elseif radarHighlights[p] then
                            radarHighlights[p]:Destroy()
                            radarHighlights[p] = nil
                        end
                    elseif radarHighlights[p] then
                        radarHighlights[p]:Destroy()
                        radarHighlights[p] = nil
                    end
                end
            end
            for p, hl in pairs(radarHighlights) do
                if not p.Character or not p.Character:FindFirstChild("HumanoidRootPart") then
                    hl:Destroy(); radarHighlights[p] = nil
                end
            end
        end
        if killerNear and sheriffNear then updateSelfHighlight(true)
        elseif killerNear then updateSelfHighlight(true, Color3.fromRGB(255,0,0))
        elseif sheriffNear then updateSelfHighlight(true, Color3.fromRGB(0,120,255))
        else updateSelfHighlight(false) end
        updateRadarUI(killerNear, sheriffNear)
    end
end)

MainTab:Toggle({
    Title = "杀手靠近提示", Icon = "alert-triangle", Default = false,
    Callback = function(v)
        killerRadarEnabled = v
        if v then notify("杀手雷达", "已开启杀手靠近提示") end
    end
})
MainTab:Toggle({
    Title = "警长靠近提示", Icon = "shield", Default = false,
    Callback = function(v)
        sheriffRadarEnabled = v
        if v then notify("警长雷达", "已开启警长靠近提示") end
    end
})
makeSlider(MainTab, { Title="雷达检测距离", Min=10, Max=100, Default=40, Step=1,
    Callback = function(v) radarDistance = v end
})

local autoDodgeEnabled  = false
local autoDodgeLastTime = 0
local autoDodgeRange    = 15

local function doAutoDodge(reason)
    if tick() - autoDodgeLastTime < 1.0 then return end
    autoDodgeLastTime = tick()
    local char = LocalPlayer.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local success, finalPos = false, nil
    for _ = 1, 20 do
        local angle = math.rad(math.random(0, 360))
        local dist = math.random(20, 45)
        local testX = hrp.Position.X + math.cos(angle) * dist
        local testZ = hrp.Position.Z + math.sin(angle) * dist
        local rayOrigin = Vector3.new(testX, hrp.Position.Y + 30, testZ)
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = { char }
        local result = workspace:Raycast(rayOrigin, Vector3.new(0, -150, 0), rp)
        if result then
            local targetPos = result.Position + Vector3.new(0, 3, 0)
            local op = OverlapParams.new()
            op.FilterType = Enum.RaycastFilterType.Exclude
            op.FilterDescendantsInstances = { char }
            local partsInBox = workspace:GetPartBoundsInBox(CFrame.new(targetPos), Vector3.new(3,5,3), op)
            local blocked = false
            for _, p in ipairs(partsInBox) do
                if p.CanCollide and p.Transparency < 0.8 then blocked = true; break end
            end
            if not blocked then finalPos = targetPos; success = true; break end
        end
    end
    if success and finalPos then
        hrp.CFrame = CFrame.new(finalPos)
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        notify("极限闪避", reason)
    else
        notify("闪避失败", "周围全是墙或虚空")
    end
end

RunService.Heartbeat:Connect(function()
    if not autoDodgeEnabled then return end
    local char = LocalPlayer.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or char:FindFirstChild("Knife") then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Knife") then
            local eHrp = p.Character:FindFirstChild("HumanoidRootPart")
            if eHrp and (hrp.Position - eHrp.Position).Magnitude <= autoDodgeRange then
                doAutoDodge("规避持刀者 " .. p.Name)
                break
            end
        end
    end
end)

local function watchDodgePlayer(p)
    if p == LocalPlayer then return end
    local function checkKnife(char)
        local myChar = LocalPlayer.Character
        if myChar and myChar:FindFirstChild("Knife") then return end
        if autoDodgeEnabled and char:FindFirstChild("Knife") then
            doAutoDodge("预警: " .. p.Name .. " 拔刀")
        end
        char.ChildAdded:Connect(function(child)
            local myChar2 = LocalPlayer.Character
            if myChar2 and myChar2:FindFirstChild("Knife") then return end
            if autoDodgeEnabled and child.Name == "Knife" then
                doAutoDodge("预警: " .. p.Name .. " 拔刀")
            end
        end)
    end
    if p.Character then checkKnife(p.Character) end
    p.CharacterAdded:Connect(checkKnife)
end
for _, p in ipairs(Players:GetPlayers()) do watchDodgePlayer(p) end
Players.PlayerAdded:Connect(watchDodgePlayer)

MainTab:Toggle({
    Title = "自动躲刀", Icon = "shield", Default = false,
    Callback = function(v)
        autoDodgeEnabled = v
        if v then notify("防秒杀已开启", "杀手拿刀靠近时将自动瞬移") end
    end
})
makeSlider(MainTab, { Title="检测距离", Min=5, Max=60, Default=15, Step=1,
    Callback = function(v) autoDodgeRange = v end
})

local slashEnabled     = false
local killAuraEnabled  = false
local slashDelay       = 0.15
local auraCooldown     = 0.5
local lastTeleportTime = 0
local lobbyCenter      = Vector3.new(603.0, 467.8, 37.0)
local lobbyRadius      = 250
local originCFrame     = nil
local allowLobbyKill   = false

local function getMyKnife()
    local char = LocalPlayer.Character
    if not char then return nil end
    return char:FindFirstChild("Knife")
end

local function doSlash()
    local knife = getMyKnife()
    if not knife then return end
    local events = knife:FindFirstChild("Events")
    if events then
        local ev = events:FindFirstChild("KnifeStabbed")
        if ev then pcall(function() ev:FireServer() end) end
    end
end

local function isInLobby(hrp)
    if not hrp then return true end
    if (hrp.Position - lobbyCenter).Magnitude <= lobbyRadius then return true end
    local parent = hrp.Parent
    while parent and parent ~= workspace do
        if string.lower(parent.Name):find("lobby") then return true end
        parent = parent.Parent
    end
    return false
end

local function getClosestPlayerHrp()
    local closest, minDist = nil, math.huge
    local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myHrp then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local eHrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and eHrp then
                if allowLobbyKill or not isInLobby(eHrp) then
                    local d = (myHrp.Position - eHrp.Position).Magnitude
                    if d < minDist then minDist = d; closest = eHrp end
                end
            end
        end
    end
    return closest
end

task.spawn(function()
    while true do
        task.wait(slashDelay)
        if slashEnabled then doSlash() end
    end
end)

RunService.Heartbeat:Connect(function()
    if not killAuraEnabled then originCFrame = nil; return end
    if not originCFrame then
        local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if myHrp then originCFrame = myHrp.CFrame end
    end
    if tick() - lastTeleportTime < auraCooldown then return end
    local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myHrp then return end
    local target = getClosestPlayerHrp()
    if target then
        myHrp.CFrame = target.CFrame * CFrame.new(0, 1, 0)
        lastTeleportTime = tick()
        doSlash()
    elseif not allowLobbyKill and originCFrame and (myHrp.Position - originCFrame.Position).Magnitude > 5 then
        if not isInLobby(myHrp) then
            myHrp.CFrame = originCFrame
            lastTeleportTime = tick()
            notify("杀戮光环", "大厅外无其他玩家，已返回原地")
        end
    end
end)

MainTab:Toggle({
    Title = "自动刀人", Icon = "knife", Default = false,
    Callback = function(v)
        slashEnabled = v
        if v then notify("自动刀人", "已开启自动刀人") end
    end
})
makeSlider(MainTab, { Title="挥刀间隔", Min=0.05, Max=0.5, Default=0.15, Step=0.05,
    Callback = function(v) slashDelay = v end
})
MainTab:Toggle({
    Title = "杀戮光环", Icon = "target", Default = false,
    Callback = function(v)
        killAuraEnabled = v
        if v then notify("杀戮光环开启", "准备杀戮！")
        else originCFrame = nil end
    end
})
MainTab:Toggle({
    Title = "包含大厅玩家", Icon = "users", Default = false,
    Callback = function(v) allowLobbyKill = v end
})
makeSlider(MainTab, { Title="光环传送冷却", Min=0.2, Max=3, Default=0.5, Step=0.1,
    Callback = function(v) auraCooldown = v end
})

local autoPickupGunEnabled = false
local isAutoPickingUp      = false
local autoPickupNoclipConn = nil

local function setAutoPickupNoclip(state)
    if state then
        if not autoPickupNoclipConn then
            autoPickupNoclipConn = RunService.Stepped:Connect(function()
                local char = LocalPlayer.Character
                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
                    end
                end
            end)
        end
    else
        if autoPickupNoclipConn then
            autoPickupNoclipConn:Disconnect()
            autoPickupNoclipConn = nil
        end
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") and not part.CanCollide then part.CanCollide = true end
                    end
                end
            end
        end
    end
end

MainTab:Toggle({
    Title = "自动捡枪", Icon = "target", Default = false,
    Callback = function(v)
        autoPickupGunEnabled = v
        if v then notify("自动捡枪", "已开启，发现掉落枪械将自动拾取")
        else isAutoPickingUp = false; setAutoPickupNoclip(false) end
    end
})

task.spawn(function()
    while task.wait(0.3) do
        if not autoPickupGunEnabled or isAutoPickingUp then continue end
        local char = LocalPlayer.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local bp = LocalPlayer:FindFirstChild("Backpack") or char:FindFirstChildOfClass("Backpack")
        local isKiller = (bp and bp:FindFirstChild("Knife")) or char:FindFirstChild("Knife")
        if isKiller then continue end
        local inLobby = false
        if (hrp.Position - Vector3.new(603.0, 467.8, 37.0)).Magnitude <= 250 then inLobby = true
        else
            local parent = hrp.Parent
            while parent and parent ~= workspace do
                if string.lower(parent.Name):find("lobby") then inLobby = true; break end
                parent = parent.Parent
            end
        end
        if inLobby then continue end
        local targetDrop = nil
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj.Name == "GunDrop" and obj:FindFirstChild("Fire") then targetDrop = obj; break end
        end
        if targetDrop then
            isAutoPickingUp = true
            local oCF = hrp.CFrame
            notify("发现掉落枪械", "正在拾取...")
            setAutoPickupNoclip(true)
            task.spawn(function()
                local startT = tick()
                while targetDrop and targetDrop.Parent and (tick() - startT < 5) do
                    local c = LocalPlayer.Character
                    local h = c and c:FindFirstChild("HumanoidRootPart")
                    if not h then break end
                    local tp = targetDrop:IsA("BasePart") and targetDrop
                        or (targetDrop.PrimaryPart or targetDrop:FindFirstChildWhichIsA("BasePart"))
                    if tp then
                        h.CFrame = CFrame.new(tp.Position + Vector3.new(0, 3, 0))
                        if firetouchinterest then
                            pcall(function()
                                firetouchinterest(h, tp, 0)
                                task.wait(0.02)
                                firetouchinterest(h, tp, 1)
                            end)
                        end
                    end
                    task.wait(0.15)
                end
                task.wait(0.2)
                local fc = LocalPlayer.Character
                local fh = fc and fc:FindFirstChild("HumanoidRootPart")
                if fh then fh.CFrame = oCF end
                task.wait(0.3)
                setAutoPickupNoclip(false)
                isAutoPickingUp = false
                if fh then notify("拾取完毕", "已返回原处") end
            end)
        end
    end
end)

local coinTeleportEnabled = false
local isTeleportingCoin   = false
local coinNoclipConn      = nil
local coinScanRadius      = 120
local coinCooldown        = 1.1

local function setCoinNoclip(state)
    if state then
        if not coinNoclipConn then
            coinNoclipConn = RunService.Stepped:Connect(function()
                local char = LocalPlayer.Character
                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
                    end
                end
            end)
        end
    else
        if coinNoclipConn then coinNoclipConn:Disconnect(); coinNoclipConn = nil end
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and not part.CanCollide then part.CanCollide = true end
            end
        end
    end
end

MainTab:Toggle({
    Title = "自动捡金币", Icon = "circle", Default = false,
    Callback = function(v)
        coinTeleportEnabled = v
        if v then notify("自动捡金币", "请不要移动否则你会被踢")
        else isTeleportingCoin = false; setCoinNoclip(false) end
    end
})

task.spawn(function()
    while task.wait(0.2) do
        if not coinTeleportEnabled or isTeleportingCoin then continue end
        local char = LocalPlayer.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local closestCoin, minDist = nil, math.huge
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj.Name == "CoinVisual" then
                local hasTouch = false
                local checkObj = obj
                for _ = 1, 4 do
                    if checkObj and (checkObj:FindFirstChild("TouchInterest") or checkObj:FindFirstChildOfClass("TouchTransmitter")) then
                        hasTouch = true; break
                    end
                    if checkObj then checkObj = checkObj.Parent end
                end
                if hasTouch then
                    local tp = obj:IsA("BasePart") and obj or obj:FindFirstAncestorWhichIsA("BasePart")
                    if tp then
                        local d = (hrp.Position - tp.Position).Magnitude
                        if d < minDist and d <= coinScanRadius then minDist = d; closestCoin = tp end
                    end
                end
            end
        end
        if closestCoin then
            isTeleportingCoin = true
            setCoinNoclip(true)
            hrp.CFrame = CFrame.new(closestCoin.Position + Vector3.new(0, 2.5, 0))
            if firetouchinterest then
                pcall(function()
                    firetouchinterest(hrp, closestCoin, 0)
                    task.wait(0.1)
                    firetouchinterest(hrp, closestCoin, 1)
                end)
            end
            task.wait(coinCooldown)
            setCoinNoclip(false)
            isTeleportingCoin = false
        end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    if coinTeleportEnabled then
        isTeleportingCoin = false
        setCoinNoclip(false)
    end
end)

AimTab:Button({
    Title = "加载警长X杀手辅助", Icon = "download",
    Callback = function()
        local ok, err = pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/inkkkkkkkk/Theinkremains/refs/heads/main/%E7%A0%B4%E5%9D%8F%E8%80%85%E8%B0%9C%E5%9B%A2%E8%87%AA%E5%8A%A8%E6%94%BB%E5%87%BB.lua"))()
        end)
        if ok then notify("加载成功", "警长X杀手辅助已启动")
        else warn("[ink_HUB] 辅助加载失败：", tostring(err)); notify("加载失败", "检查网络或执行器") end
    end
})

local AimbotSettings = {
    Enabled = false,
    TargetPart = "Head",
    WallCheck = false,
    TeamCheck = false,
    CircleEnabled = false,
    CircleRadius = 100,
    CircleThickness = 2,
    CircleColor = "彩色",
}
local Colors = {
    ["红"]=Color3.fromRGB(255,0,0),["橙"]=Color3.fromRGB(255,150,0),
    ["黄"]=Color3.fromRGB(255,255,15),["绿"]=Color3.fromRGB(0,255,0),
    ["青"]=Color3.fromRGB(0,255,219),["蓝"]=Color3.fromRGB(0,0,255),
    ["紫"]=Color3.fromRGB(183,0,255),["彩色"]=nil,
}
local Circle = Drawing.new("Circle")
Circle.Filled  = false
Circle.Visible = false

local function getCircleColor()
    if AimbotSettings.CircleColor ~= "彩色" and Colors[AimbotSettings.CircleColor] then
        return Colors[AimbotSettings.CircleColor]
    end
    return Color3.fromHSV((tick() % 5) / 5, 1, 1)
end

RunService.RenderStepped:Connect(function()
    if AimbotSettings.CircleEnabled then
        Circle.Visible   = true
        Circle.Position  = workspace.CurrentCamera.ViewportSize / 2
        Circle.Radius    = AimbotSettings.CircleRadius
        Circle.Thickness = AimbotSettings.CircleThickness
        Circle.Color     = getCircleColor()
    else
        Circle.Visible = false
    end
end)

local function hasTool(p, toolName)
    if not p or not p.Character then return false end
    local bp = p:FindFirstChild("Backpack") or p.Character:FindFirstChildOfClass("Backpack")
    return (bp and bp:FindFirstChild(toolName)) or p.Character:FindFirstChild(toolName) ~= nil
end

local function isValidTarget(player)
    if not player or player == LocalPlayer or not player.Character then return false end
    local hum = player.Character:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local myKnife     = hasTool(LocalPlayer, "Knife")
    local targetKnife = hasTool(player, "Knife")
    if AimbotSettings.TeamCheck then
        if myKnife then if targetKnife then return false end
        else if not targetKnife then return false end end
    end
    local part = player.Character:FindFirstChild(AimbotSettings.TargetPart)
    if not part then return false end
    if AimbotSettings.WallCheck or AimbotSettings.TeamCheck then
        local origin = workspace.CurrentCamera.CFrame.Position
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = { LocalPlayer.Character, player.Character }
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.IgnoreWater = true
        local result = workspace:Raycast(origin, part.Position - origin, params)
        if result then
            local hitPlayer = Players:GetPlayerFromCharacter(result.Instance.Parent)
            if hitPlayer then
                if AimbotSettings.TeamCheck and myKnife and hasTool(hitPlayer, "Knife") then
                else return false end
            elseif AimbotSettings.WallCheck then
                return false
            end
        end
    end
    return true
end

local function getClosestInCircle()
    local closest, minDist = nil, math.huge
    local center = workspace.CurrentCamera.ViewportSize / 2
    for _, p in pairs(Players:GetPlayers()) do
        if isValidTarget(p) then
            local head = p.Character:FindFirstChild(AimbotSettings.TargetPart)
            if head then
                local pos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if d <= AimbotSettings.CircleRadius and d < minDist then
                        minDist = d; closest = p
                    end
                end
            end
        end
    end
    return closest
end

RunService.Heartbeat:Connect(function()
    if not AimbotSettings.Enabled then return end
    local t = getClosestInCircle()
    if t then
        local part = t.Character:FindFirstChild(AimbotSettings.TargetPart)
        if part then
            workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, part.Position)
        end
    end
end)

AimTab:Toggle({ Title="开启自瞄", Icon="crosshair", Default=false,
    Callback=function(s) AimbotSettings.Enabled = s end })
AimTab:Toggle({ Title="自瞄圆圈", Icon="circle", Default=false,
    Callback=function(s) AimbotSettings.CircleEnabled = s end })
AimTab:Dropdown({ Title="瞄准部位", Icon="target",
    Options={"Head","HumanoidRootPart"}, Default="Head",
    Callback=function(v) AimbotSettings.TargetPart = v end })
AimTab:Toggle({ Title="队伍检测", Icon="users", Default=false,
    Callback=function(s) AimbotSettings.TeamCheck = s end })
AimTab:Toggle({ Title="墙体检测", Icon="wall", Default=false,
    Callback=function(s) AimbotSettings.WallCheck = s end })
makeSlider(AimTab, { Title="圆圈大小", Min=30, Max=500, Default=100, Step=1,
    Callback=function(v) AimbotSettings.CircleRadius = v end })
makeSlider(AimTab, { Title="圆圈厚度", Min=1, Max=10, Default=2, Step=1,
    Callback=function(v) AimbotSettings.CircleThickness = v end })
AimTab:Dropdown({ Title="圆圈颜色", Icon="palette",
    Options={"红","橙","黄","绿","青","蓝","紫","彩色"}, Default="彩色",
    Callback=function(v) AimbotSettings.CircleColor = v end })

local selectedPlayer = nil

TransTab:Input({
    Title = "目标玩家名",
    Icon = "user",
    Placeholder = "输入玩家名",
    Callback = function(v) selectedPlayer = v end
})

TransTab:Button({
    Title = "传送到该玩家", Icon = "send",
    Callback = function()
        if not selectedPlayer or selectedPlayer == "" then
            notify("错误", "请先输入玩家名"); return
        end
        local target = Players:FindFirstChild(selectedPlayer)
        if not target or not target.Character then
            notify("错误", "目标玩家不存在或没有角色"); return
        end
        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
        local lRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not tRoot or not lRoot then
            notify("错误", "玩家没有 HumanoidRootPart"); return
        end
        lRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
        notify("传送成功", "已传送到 " .. selectedPlayer .. " 旁边")
    end
})

TransTab:Button({
    Title = "传送到警长旁边", Icon = "shield",
    Callback = function()
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local target = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local bp = p:FindFirstChild("Backpack") or p.Character:FindFirstChildOfClass("Backpack")
                if (bp and bp:FindFirstChild("Gun")) or p.Character:FindFirstChild("Gun") then
                    target = p; break
                end
            end
        end
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            hrp.CFrame = findSafePosition(target.Character.HumanoidRootPart, 5)
            notify("传送成功", "已传送到警长附近")
        else
            notify("未找到警长", "当前没有玩家拿到枪")
        end
    end
})

TransTab:Button({
    Title = "传送到杀手旁边", Icon = "knife",
    Callback = function()
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local target = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local bp = p:FindFirstChild("Backpack") or p.Character:FindFirstChildOfClass("Backpack")
                if (bp and bp:FindFirstChild("Knife")) or p.Character:FindFirstChild("Knife") then
                    target = p; break
                end
            end
        end
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            hrp.CFrame = findSafePosition(target.Character.HumanoidRootPart, 5)
            notify("传送成功", "已传送到杀手附近")
        else
            notify("未找到杀手", "当前没有玩家拿到刀")
        end
    end
})

TransTab:Button({
    Title = "传送到掉落枪械旁边", Icon = "target",
    Callback = function()
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local closestDrop, minDist = nil, math.huge
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj.Name == "GunDrop" and obj:FindFirstChild("Fire") then
                local pos
                if obj:IsA("BasePart") then pos = obj.Position
                elseif obj:IsA("Model") then pos = obj:GetBoundingBox().Position end
                if pos then
                    local d = (hrp.Position - pos).Magnitude
                    if d < minDist then minDist = d; closestDrop = obj end
                end
            end
        end
        if not closestDrop then notify("未找到", "全图没有掉落的枪械"); return end
        local tp = closestDrop:IsA("BasePart") and closestDrop
            or (closestDrop.PrimaryPart or closestDrop:FindFirstChildWhichIsA("BasePart"))
        if tp then
            hrp.CFrame = findSafePosition(tp, 4)
            notify("传送成功", "已传送到掉落枪械旁边")
        else
            notify("传送失败", "找到了枪械但无法获取位置")
        end
    end
})

TransTab:Button({
    Title = "传送到大厅", Icon = "home",
    Callback = function()
        local char = LocalPlayer.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local distToLobby = (hrp.Position - Vector3.new(603.0, 467.8, 37.0)).Magnitude
            if distToLobby > 100 then
                _G.lastGameCFrame = hrp.CFrame
                notify("已记录坐标", "随时可返回游戏原位置")
            end
            hrp.CFrame = CFrame.new(603.0, 467.8, 37.0)
        end
    end
})

TransTab:Button({
    Title = "返回前往大厅前的位置", Icon = "undo",
    Callback = function()
        local char = LocalPlayer.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            if _G.lastGameCFrame then
                hrp.CFrame = _G.lastGameCFrame
                notify("传送成功", "已返回游戏原位置")
            else
                notify("无法返回", "你还没记录过坐标")
            end
        end
    end
})

local categorySettings = {
    Normal = {
        title = "透视玩家",
        color = Color3.fromRGB(255,255,255),
        esp = false, outline = false, tracer = false,
        espColor = Color3.fromRGB(255,255,255),
        outlineColor = Color3.fromRGB(255,255,255),
        tracerColor = Color3.fromRGB(255,255,255),
    },
    Sheriff = {
        title = "透视警长",
        color = Color3.fromRGB(0,120,255),
        esp = false, outline = false, tracer = false,
        espColor = Color3.fromRGB(0,120,255),
        outlineColor = Color3.fromRGB(0,120,255),
        tracerColor = Color3.fromRGB(0,120,255),
    },
    Killer = {
        title = "透视杀手",
        color = Color3.fromRGB(255,0,0),
        esp = false, outline = false, tracer = false,
        espColor = Color3.fromRGB(255,0,0),
        outlineColor = Color3.fromRGB(255,0,0),
        tracerColor = Color3.fromRGB(255,0,0),
    },
}

local drawTexts, drawLines, highlights = {}, {}, {}
local renderBound = false
local categoryNames = {"Normal","Sheriff","Killer"}

local function hasNamedTool(player, name)
    local bp = player:FindFirstChildOfClass("Backpack") or player:FindFirstChild("Backpack")
    if bp and bp:FindFirstChild(name) then return true end
    return player.Character and player.Character:FindFirstChild(name) ~= nil
end
local function getCategory(player)
    local hasKnife = hasNamedTool(player, "Knife")
    local hasGun   = hasNamedTool(player, "Gun")
    if hasKnife and hasGun then return nil end
    if hasKnife then return "Killer" end
    if hasGun then return "Sheriff" end
    return "Normal"
end
local function removePlayerVisuals(player)
    if drawTexts[player] then pcall(function() drawTexts[player]:Remove() end); drawTexts[player] = nil end
    if drawLines[player] then pcall(function() drawLines[player]:Remove() end); drawLines[player] = nil end
    if highlights[player] then pcall(function() highlights[player]:Destroy() end); highlights[player] = nil end
end
local function ensureText(p)
    if drawTexts[p] or not Drawing then return end
    local ok, o = pcall(function() return Drawing.new("Text") end)
    if not ok or not o then return end
    o.Size = 16; o.Center = true; o.Outline = true; o.Font = 2; o.Visible = false
    drawTexts[p] = o
end
local function ensureLine(p)
    if drawLines[p] or not Drawing then return end
    local ok, o = pcall(function() return Drawing.new("Line") end)
    if not ok or not o then return end
    o.Thickness = 2; o.Transparency = 1; o.Visible = false
    drawLines[p] = o
end
local function ensureHighlight(p)
    if highlights[p] or not p.Character then return end
    local ok, h = pcall(function()
        local hl = Instance.new("Highlight")
        hl.Name = "ink_HUB_PlayerOutline"
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillTransparency = 1
        hl.OutlineTransparency = 0
        hl.Adornee = p.Character
        hl.Parent = p.Character
        return hl
    end)
    if ok and h then highlights[p] = h end
end

local function updateVisuals()
    local cam = workspace.CurrentCamera
    if not cam then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local cat = getCategory(p)
            local s = cat and categorySettings[cat] or nil
            local char = p.Character
            local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
            local valid = s ~= nil and char ~= nil and root ~= nil
            local pos, onScreen
            if valid then pos, onScreen = cam:WorldToViewportPoint(root.Position) end
            local visible = valid and onScreen and pos.Z > 0

            local t = drawTexts[p]
            if t then
                if visible and s.esp then
                    local d = math.floor((cam.CFrame.Position - root.Position).Magnitude)
                    t.Color = s.espColor
                    t.Position = Vector2.new(pos.X, pos.Y - 20)
                    t.Text = p.Name .. " | " .. d .. " m"
                    t.Visible = true
                else t.Visible = false end
            end
            local l = drawLines[p]
            if l then
                if visible and s.tracer then
                    l.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
                    l.To   = Vector2.new(pos.X, pos.Y)
                    l.Color = s.tracerColor
                    l.Visible = true
                else l.Visible = false end
            end
            local h = highlights[p]
            if s and s.outline and char then
                if not h or h.Parent ~= char then
                    if h then pcall(function() h:Destroy() end) end
                    highlights[p] = nil
                    ensureHighlight(p)
                    h = highlights[p]
                end
                if h then
                    h.Adornee = char
                    h.OutlineColor = s.outlineColor
                    h.FillColor = s.outlineColor
                    h.Enabled = true
                end
            elseif h then h.Enabled = false end
            if not s then
                if t then t.Visible = false end
                if l then l.Visible = false end
                if h then h.Enabled = false end
            end
        end
    end
end

local function refreshRenderBinding()
    local any = false
    for _, k in ipairs(categoryNames) do
        local s = categorySettings[k]
        if s.esp or s.outline or s.tracer then any = true end
    end
    if any and not renderBound then
        RunService:BindToRenderStep("ink_HUB_ThreeCategoryESP",
            Enum.RenderPriority.Camera.Value + 1, updateVisuals)
        renderBound = true
    elseif not any and renderBound then
        RunService:UnbindFromRenderStep("ink_HUB_ThreeCategoryESP")
        renderBound = false
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                if drawTexts[p] then drawTexts[p].Visible = false end
                if drawLines[p] then drawLines[p].Visible = false end
                if highlights[p] then highlights[p].Enabled = false end
            end
        end
    end
end

local function setOption(cat, opt, v)
    local s = categorySettings[cat]
    s[opt] = v
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and getCategory(p) == cat then
            if opt == "esp" and v then ensureText(p) end
            if opt == "tracer" and v then ensureLine(p) end
            if opt == "outline" and v then ensureHighlight(p) end
        end
    end
    refreshRenderBinding()
end

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(0.2)
        local n = categorySettings.Normal; local s = categorySettings.Sheriff; local k = categorySettings.Killer
        if n.esp or s.esp or k.esp then ensureText(p) end
        if n.tracer or s.tracer or k.tracer then ensureLine(p) end
        if n.outline or s.outline or k.outline then ensureHighlight(p) end
    end)
end)
Players.PlayerRemoving:Connect(removePlayerVisuals)

local function addCategoryControls(cat, key)
    local s = categorySettings[key]
    local prefix = (key == "Normal" and "玩家") or (key == "Sheriff" and "警长") or "杀手"
    cat:Toggle({ Title = prefix .. "透视", Icon = "eye", Default = false,
        Callback = function(v) setOption(key, "esp", v) end })
    makeColorPicker(cat, { Title = prefix .. "透视颜色", Default = s.espColor,
        Callback = function(v) s.espColor = v end })
    cat:Toggle({ Title = prefix .. "轮廓", Icon = "square", Default = false,
        Callback = function(v) setOption(key, "outline", v) end })
    makeColorPicker(cat, { Title = prefix .. "轮廓颜色", Default = s.outlineColor,
        Callback = function(v) s.outlineColor = v end })
    cat:Toggle({ Title = prefix .. "追踪线", Icon = "move", Default = false,
        Callback = function(v) setOption(key, "tracer", v) end })
    makeColorPicker(cat, { Title = prefix .. "追踪线颜色", Default = s.tracerColor,
        Callback = function(v) s.tracerColor = v end })
end
addCategoryControls(C_Normal, "Normal")
addCategoryControls(C_Sheriff, "Sheriff")
addCategoryControls(C_Killer, "Killer")

local coinSettings = {
    esp = false, outline = false, tracer = false,
    espColor = Color3.fromRGB(255,215,0),
    outlineColor = Color3.fromRGB(255,215,0),
    tracerColor = Color3.fromRGB(255,215,0),
}
local coinHighlighted = {}
local coinRenderConn = nil

local function clearCoinESP()
    for _, d in pairs(coinHighlighted) do
        if d.Highlight then pcall(function() d.Highlight:Destroy() end) end
        if d.Text then pcall(function() d.Text:Remove() end) end
        if d.Line then pcall(function() d.Line:Remove() end) end
    end
    coinHighlighted = {}
    if coinRenderConn then coinRenderConn:Disconnect(); coinRenderConn = nil end
end

local function scanCoins()
    if not (coinSettings.esp or coinSettings.outline or coinSettings.tracer) then return end
    for visual, d in pairs(coinHighlighted) do
        if not visual or not visual.Parent then
            if d.Highlight then pcall(function() d.Highlight:Destroy() end) end
            if d.Text then pcall(function() d.Text:Remove() end) end
            if d.Line then pcall(function() d.Line:Remove() end) end
            coinHighlighted[visual] = nil
        end
    end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == "CoinVisual" and not coinHighlighted[obj] then
            local hasTouch = false
            local checkObj = obj
            for _ = 1, 4 do
                if checkObj and (checkObj:FindFirstChild("TouchInterest") or checkObj:FindFirstChildOfClass("TouchTransmitter")) then
                    hasTouch = true; break
                end
                if checkObj then checkObj = checkObj.Parent end
            end
            if hasTouch then
                local data = { Visual = obj }
                local target = obj:IsA("BasePart") and obj
                    or (obj:FindFirstAncestorWhichIsA("BasePart") or obj:FindFirstAncestorOfClass("Model"))
                if target and target ~= workspace then
                    local hl = Instance.new("Highlight")
                    hl.Adornee = target
                    hl.FillTransparency = 1
                    hl.OutlineColor = coinSettings.outlineColor
                    hl.OutlineTransparency = 0
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = target
                    hl.Enabled = coinSettings.outline
                    data.Highlight = hl
                end
                if Drawing then
                    local t = Drawing.new("Text")
                    t.Size = 16; t.Center = true; t.Outline = true; t.Font = 2
                    t.Color = coinSettings.espColor; t.Visible = false
                    data.Text = t
                    local l = Drawing.new("Line")
                    l.Thickness = 2; l.Transparency = 1
                    l.Color = coinSettings.tracerColor; l.Visible = false
                    data.Line = l
                end
                coinHighlighted[obj] = data
            end
        end
    end
end

local function updateCoinVisuals()
    if not (coinSettings.esp or coinSettings.outline or coinSettings.tracer) then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local h = cam.ViewportSize.Y
    for visual, d in pairs(coinHighlighted) do
        if visual and visual.Parent then
            if d.Highlight then
                d.Highlight.Enabled = coinSettings.outline
                d.Highlight.OutlineColor = coinSettings.outlineColor
            end
            local pos3D
            if visual:IsA("BasePart") then pos3D = visual.Position
            elseif visual.Parent and visual.Parent:IsA("BasePart") then pos3D = visual.Parent.Position
            elseif visual:IsA("Model") then pos3D = visual:GetBoundingBox().Position
            else
                local anc = visual:FindFirstAncestorWhichIsA("BasePart")
                if anc then pos3D = anc.Position end
            end
            if pos3D then
                local pos, on = cam:WorldToViewportPoint(pos3D)
                local dist = math.floor((cam.CFrame.Position - pos3D).Magnitude)
                if on and pos.Z > 0 then
                    if d.Text then
                        d.Text.Position = Vector2.new(pos.X, pos.Y - 20)
                        d.Text.Text = "Coin | " .. dist .. "m"
                        d.Text.Color = coinSettings.espColor
                        d.Text.Visible = coinSettings.esp
                    end
                    if d.Line then
                        d.Line.From = Vector2.new(cam.ViewportSize.X / 2, h)
                        d.Line.To = Vector2.new(pos.X, pos.Y)
                        d.Line.Color = coinSettings.tracerColor
                        d.Line.Visible = coinSettings.tracer
                    end
                else
                    if d.Text then d.Text.Visible = false end
                    if d.Line then d.Line.Visible = false end
                end
            end
        end
    end
end

local function updateCoinState()
    local any = coinSettings.esp or coinSettings.outline or coinSettings.tracer
    if any then
        if not coinRenderConn then
            coinRenderConn = RunService.RenderStepped:Connect(updateCoinVisuals)
            task.spawn(function()
                while coinRenderConn do
                    task.wait(1)
                    if coinSettings.esp or coinSettings.outline or coinSettings.tracer then scanCoins()
                    else break end
                end
            end)
        end
        scanCoins()
    else clearCoinESP() end
end

C_Coin:Toggle({ Title = "透视硬币", Icon = "eye", Default = false,
    Callback = function(v) coinSettings.esp = v; updateCoinState() end })
makeColorPicker(C_Coin, { Title = "硬币透视颜色", Default = coinSettings.espColor,
    Callback = function(v) coinSettings.espColor = v end })
C_Coin:Toggle({ Title = "硬币轮廓", Icon = "square", Default = false,
    Callback = function(v) coinSettings.outline = v; updateCoinState() end })
makeColorPicker(C_Coin, { Title = "硬币轮廓颜色", Default = coinSettings.outlineColor,
    Callback = function(v) coinSettings.outlineColor = v end })
C_Coin:Toggle({ Title = "硬币追踪线", Icon = "move", Default = false,
    Callback = function(v) coinSettings.tracer = v; updateCoinState() end })
makeColorPicker(C_Coin, { Title = "硬币追踪线颜色", Default = coinSettings.tracerColor,
    Callback = function(v) coinSettings.tracerColor = v end })

local gunDropSettings = {
    esp = false, outline = false, tracer = false,
    espColor = Color3.fromRGB(0,255,0),
    outlineColor = Color3.fromRGB(0,255,0),
    tracerColor = Color3.fromRGB(0,255,0),
}
local gunDropHighlighted = {}
local gunDropRenderConn = nil

local function clearGunDropESP()
    for _, d in pairs(gunDropHighlighted) do
        if d.Highlight then pcall(function() d.Highlight:Destroy() end) end
        if d.Text then pcall(function() d.Text:Remove() end) end
        if d.Line then pcall(function() d.Line:Remove() end) end
    end
    gunDropHighlighted = {}
    if gunDropRenderConn then gunDropRenderConn:Disconnect(); gunDropRenderConn = nil end
end

local function scanGunDrops()
    if not (gunDropSettings.esp or gunDropSettings.outline or gunDropSettings.tracer) then return end
    for visual, d in pairs(gunDropHighlighted) do
        if not visual or not visual.Parent then
            if d.Highlight then pcall(function() d.Highlight:Destroy() end) end
            if d.Text then pcall(function() d.Text:Remove() end) end
            if d.Line then pcall(function() d.Line:Remove() end) end
            gunDropHighlighted[visual] = nil
        end
    end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == "GunDrop" and not gunDropHighlighted[obj] and obj:FindFirstChild("Fire") then
            local data = { Visual = obj }
            local target = obj:IsA("BasePart") and obj
                or (obj:FindFirstAncestorWhichIsA("BasePart") or obj:FindFirstChildWhichIsA("BasePart") or obj)
            if target then
                local hl = Instance.new("Highlight")
                hl.Adornee = target
                hl.FillTransparency = 1
                hl.OutlineColor = gunDropSettings.outlineColor
                hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = target
                hl.Enabled = gunDropSettings.outline
                data.Highlight = hl
            end
            if Drawing then
                local t = Drawing.new("Text")
                t.Size = 16; t.Center = true; t.Outline = true; t.Font = 2
                t.Color = gunDropSettings.espColor; t.Visible = false
                data.Text = t
                local l = Drawing.new("Line")
                l.Thickness = 2; l.Transparency = 1
         