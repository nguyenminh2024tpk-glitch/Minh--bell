
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local allowedKeys = {["1234"]=1, ["2222"]=1, ["2025"]=1}

local rainbowFrames, rainbowTexts, hue = {}, {}, 0
RunService.Heartbeat:Connect(function()
    hue = (hue + 0.005) % 1
    for _, s in pairs(rainbowFrames) do if s and s.Parent then s.Color = Color3.fromHSV(hue,0.8,1) end end
    for _, l in pairs(rainbowTexts) do if l and l.Parent then l.TextColor3 = Color3.fromHSV(hue,1,1) end end
end)

local function RainbowBorder(frame)
    local s = Instance.new("UIStroke", frame)
    s.Thickness = 3
    table.insert(rainbowFrames, s)
end

local function RainbowText(lbl)
    table.insert(rainbowTexts, lbl)
end

local function runMarquee()
    local g = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
    g.IgnoreGuiInset = true
    local t = Instance.new("TextLabel", g)
    t.Size = UDim2.new(0,300,0,50)
    t.Position = UDim2.new(0,-300,0.05,0)
    t.BackgroundTransparency = 1
    t.Text = "SCRIPT BY MINHMINER"
    t.Font = Enum.Font.GothamBold
    t.TextScaled = true
    t.TextStrokeTransparency = 0
    RainbowText(t)

    local x = -t.AbsoluteSize.X
    local c
    c = RunService.RenderStepped:Connect(function()
        if t.Parent then
            x = x + 2
            if x > workspace.CurrentCamera.ViewportSize.X then x = -t.AbsoluteSize.X end
            t.Position = UDim2.new(0, x, 0.05, 0)
        else
            c:Disconnect()
        end
    end)

    local fi = TweenService:Create(t, TweenInfo.new(1.5), {TextTransparency=0})
    local fo = TweenService:Create(t, TweenInfo.new(1.5), {TextTransparency=1})
    task.spawn(function()
        while t.Parent do
            fi:Play() fi.Completed:Wait()
            task.wait(2)
            fo:Play() fo.Completed:Wait()
        end
    end)
    task.delay(7, function() if g then g:Destroy() end end)
end

local floatEnabled, floatPart, floatCon = false, nil, nil
local function stopFloat()
    if floatPart then floatPart:Destroy() floatPart = nil end
    if floatCon then floatCon:Disconnect() floatCon = nil end
end
local function startFloat()
    stopFloat()
    local c = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local hrp = c:WaitForChild("HumanoidRootPart")
    floatPart = Instance.new("Part")
    floatPart.Size = Vector3.new(15,1,15)
    floatPart.Anchored = true
    floatPart.CanCollide = false
    floatPart.Transparency = 1
    floatPart.Parent = workspace
    floatCon = RunService.Heartbeat:Connect(function()
        if floatPart and hrp.Parent then
            floatPart.Position = hrp.Position - Vector3.new(0,3,0)
        end
    end)
end

local boostEnabled, speedEnabled, gravityEnabled, invisEnabled, antiLagEnabled = false, false, false, false, false
local function toggleBoost()
    boostEnabled = not boostEnabled
    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = boostEnabled and 50 or 16 end
end
local function toggleSpeed()
    speedEnabled = not speedEnabled
    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = speedEnabled and 100 or 16 end
end
local function toggleGravity()
    gravityEnabled = not gravityEnabled
    workspace.Gravity = gravityEnabled and 50 or 196.2
end
local function toggleInvisible()
    invisEnabled = not invisEnabled
    local char = LocalPlayer.Character
    if char then
        for _, p in pairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                p.LocalTransparencyModifier = invisEnabled and 1 or 0
            end
        end
    end
end
local function toggleAntiLag()
    antiLagEnabled = not antiLagEnabled
    settings().Rendering.QualityLevel = antiLagEnabled and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
end

local function makeDrag(obj)
    local dragging, dragStartPos, objStartPos
    obj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStartPos = input.Position
            objStartPos = obj.Position
        end
    end)
    obj.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStartPos
            obj.Position = UDim2.new(objStartPos.X.Scale, objStartPos.X.Offset + delta.X,
                                     objStartPos.Y.Scale, objStartPos.Y.Offset + delta.Y)
        end
    end)
end

local function addMinimizeButton(frame)
    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(0,25,0,25)
    btn.Position = UDim2.new(1,-30,0,5)
    btn.Text = "-"
    btn.BackgroundColor3 = Color3.fromRGB(100,100,100)
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)

    local minimized = false
    local fullSize = frame.Size
    btn.MouseButton1Click:Connect(function()
        minimized = not minimized
        frame.Size = minimized and UDim2.new(fullSize.X.Scale, fullSize.X.Offset, 0, 30) or fullSize
    end)
end

local function createTab(name, size, position, buttons)
    if LocalPlayer.PlayerGui:FindFirstChild(name) then return end
    local g = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
    g.Name = name
    local f = Instance.new("Frame", g)
    f.Size = size
    f.Position = position
    f.BackgroundColor3 = Color3.fromRGB(25,25,35)
    Instance.new("UICorner", f).CornerRadius = UDim.new(0,12)
    RainbowBorder(f)
    makeDrag(f)

    local title = Instance.new("TextLabel", f)
    title.Size = UDim2.new(1,0,0,30)
    title.Text = name
    title.BackgroundTransparency = 1
    title.TextScaled = true
    RainbowText(title)

    for _, btn in ipairs(buttons) do
        local b = Instance.new("TextButton", f)
        b.Size = UDim2.new(0, btn.SizeX or 160, 0, btn.SizeY or 40)
        b.Position = btn.Position
        b.Text = btn.Text
        b.TextScaled = true
        b.BackgroundColor3 = btn.Color or Color3.fromRGB(60,60,100)
        b.TextColor3 = Color3.fromRGB(255,255,255)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
        b.MouseButton1Click:Connect(btn.Callback)
    end
end

local function loadTabs()
    createTab("Tab1 - Movement", UDim2.new(0,280,0,140), UDim2.new(0,50,0,100), {
        {Text="Boost", Position=UDim2.new(0,10,0,40), Callback=toggleBoost},
        {Text="Speed", Position=UDim2.new(0,150,0,40), Callback=toggleSpeed},
        {Text="Gravity", Position=UDim2.new(0,10,0,80), Callback=toggleGravity},
        {Text="Float: Off", Position=UDim2.new(0,150,0,80), Callback=function(btn)
            floatEnabled = not floatEnabled
            if floatEnabled then startFloat() else stopFloat() end
            btn.Text = floatEnabled and "Float: On" or "Float: Off"
        end},
    })

    createTab("Tab2 - Invisible", UDim2.new(0,200,0,100), UDim2.new(0,400,0,100), {
        {Text="Invisible: Off", Position=UDim2.new(0.5,-80,0.5,-20), Callback=function(btn)
            toggleInvisible()
            btn.Text = invisEnabled and "Invisible: On" or "Invisible: Off"
        end},
    })

    createTab("Tab3 - AntiLag", UDim2.new(0,200,0,100), UDim2.new(0,650,0,100), {
        {Text="AntiLag: Off", Position=UDim2.new(0.5,-80,0.5,-20), Callback=function(btn)
            toggleAntiLag()
            btn.Text = antiLagEnabled and "AntiLag: On" or "AntiLag: Off"
        end},
    })
end

local function loadMainGui()
    if LocalPlayer.PlayerGui:FindFirstChild("MainGui") then return end
    local g = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
    g.Name = "MainGui"
    local m = Instance.new("Frame", g)
    m.Size = UDim2.new(0,320,0,80)
    m.Position = UDim2.new(0.5,-160,0.5,-40)
    m.BackgroundColor3 = Color3.fromRGB(30,30,40)
    Instance.new("UICorner", m).CornerRadius = UDim.new(0,12)
    RainbowBorder(m)
    makeDrag(m)
    addMinimizeButton(m)

    local t = Instance.new("TextLabel", m)
    t.Size = UDim2.new(1,0,0,30)
    t.Text = "Main GUI - MinhMiner Script"
    t.BackgroundTransparency = 1
    t.TextScaled = true
    RainbowText(t)

    local c = Instance.new("TextButton", m)
    c.Size = UDim2.new(0,25,0,25)
    c.Position = UDim2.new(1,-30,0,5)
    c.Text = "X"
    c.BackgroundColor3 = Color3.fromRGB(200,50,50)
    c.TextColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", c).CornerRadius = UDim.new(0,6)
    c.MouseButton1Click:Connect(function() g:Destroy() end)

    local openTabs = Instance.new("TextButton", m)
    openTabs.Size = UDim2.new(0,80,0,35)
    openTabs.Position = UDim2.new(0,10,0,40)
    openTabs.Text = "Open Tabs"
    openTabs.BackgroundColor3 = Color3.fromRGB(70,70,100)
    openTabs.TextColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", openTabs).CornerRadius = UDim.new(0,6)
    openTabs.MouseButton1Click:Connect(loadTabs)
end

local function showKeyBox()
    if LocalPlayer.PlayerGui:FindFirstChild("KeyGui") then return end
    local g = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
    g.Name = "KeyGui"

    local f = Instance.new("Frame", g)
    f.Size = UDim2.new(0,320,0,80)
    f.Position = UDim2.new(0.5,-160,0.5,-40)
    f.BackgroundColor3 = Color3.fromRGB(50,50,50)
    Instance.new("UICorner", f).CornerRadius = UDim.new(0,12)
    RainbowBorder(f)

    local b = Instance.new("TextBox", f)
    b.Size = UDim2.new(0,300,0,40)
    b.Position = UDim2.new(0.5,-150,0.5,-20)
    b.PlaceholderText = "Enter your key"
    b.TextScaled = true
    b.TextColor3 = Color3.fromRGB(0,0,0)
    b.BackgroundColor3 = Color3.fromRGB(200,200,200)
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,12)

    local sb = Instance.new("TextButton", f)
    sb.Size = UDim2.new(0,150,0,30)
    sb.Position = UDim2.new(0.5,-75,1,-35)
    sb.Text = "Submit"
    sb.TextColor3 = Color3.fromRGB(255,255,255)
    sb.BackgroundColor3 = Color3.fromRGB(0,200,0)
    sb.TextScaled = true
    Instance.new("UICorner", sb).CornerRadius = UDim.new(0,12)

    sb.MouseButton1Click:Connect(function()
        local k = b.Text
        if allowedKeys[k] and allowedKeys[k] > 0 then
            allowedKeys[k] = allowedKeys[k] - 1
            g:Destroy()
            loadMainGui()
        else
            b.Text = ""
            b.PlaceholderText = "Invalid key"
            b.TextColor3 = Color3.fromRGB(200,0,0)
        end
    end)
end

local function antiExploit()
    local forbiddenScripts = {"dex", "infiniteyield", "cmdx", "synapse"}
    RunService.Heartbeat:Connect(function()
        for _, scr in pairs(game:GetDescendants()) do
            if scr:IsA("LocalScript") or scr:IsA("ModuleScript") then
                for _, name in pairs(forbiddenScripts) do
                    if string.find(scr.Name:lower(), name:lower()) then
                        scr:Destroy()
                        warn("[ANTI SCRIPT] Destroyed forbidden script:", scr.Name)
                    end
                end
            end
        end
    end)
end

local function antiGuiHijack()
    RunService.Heartbeat:Connect(function()
        if not LocalPlayer.PlayerGui:FindFirstChild("MainGui") then
            loadMainGui()
        end
    end)
end

runMarquee()
showKeyBox()
antiExploit()
antiGuiHijack()