
-- RAINBOW MENU V8.0
-- LocalScript | StarterPlayer > StarterPlayerScripts
-- For your own Roblox Studio experience

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local old = playerGui:FindFirstChild("RainbowMenuV8")
if old then old:Destroy() end

local COLORS = {
    Color3.fromRGB(255,55,75),
    Color3.fromRGB(255,145,40),
    Color3.fromRGB(255,225,55),
    Color3.fromRGB(55,235,115),
    Color3.fromRGB(50,175,255),
    Color3.fromRGB(125,80,255),
    Color3.fromRGB(255,75,220)
}

local gui = Instance.new("ScreenGui")
gui.Name = "RainbowMenuV8"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = playerGui

local function round(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0,radius or 10)
    c.Parent = obj
end

local function outline(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.new(1,1,1)
    s.Thickness = thickness or 1.5
    s.Parent = obj
    return s
end

local function textLabel(parent, text, size, pos, textSize)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Size = size
    t.Position = pos
    t.Text = text
    t.TextColor3 = Color3.new(1,1,1)
    t.TextStrokeTransparency = 0
    t.Font = Enum.Font.GothamBold
    t.TextSize = textSize or 14
    t.Parent = parent
    return t
end

local function getCharacter()
    return player.Character
end

local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local char = getCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- BOUNDARY-SAFE DRAG
local function makeDraggable(object, handle)
    handle = handle or object
    handle.Active = true

    local dragging = false
    local dragStart
    local startPosition
    local activeInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = object.Position
            activeInput = input

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    activeInput = nil
                end
            end)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        if activeInput and activeInput.UserInputType == Enum.UserInputType.Touch
            and input ~= activeInput then
            return
        end

        local delta = input.Position - dragStart
        local x = startPosition.X.Offset + delta.X
        local y = startPosition.Y.Offset + delta.Y

        local viewport = workspace.CurrentCamera.ViewportSize
        local width = object.AbsoluteSize.X
        local height = object.AbsoluteSize.Y

        x = math.clamp(x,0,math.max(0,viewport.X-width))
        y = math.clamp(y,0,math.max(0,viewport.Y-height))

        object.Position = UDim2.fromOffset(x,y)
    end)
end

-- ICON
local icon = Instance.new("TextButton")
icon.Name = "RainbowIcon"
icon.Size = UDim2.fromOffset(58,58)
icon.Position = UDim2.fromOffset(18,250)
icon.BackgroundColor3 = Color3.fromRGB(20,20,29)
icon.Text = "⚡"
icon.TextSize = 31
icon.Font = Enum.Font.GothamBlack
icon.TextColor3 = Color3.new(1,1,1)
icon.Parent = gui
round(icon,18)
local iconBorder = outline(icon,COLORS[1],3)
makeDraggable(icon)

-- RESTORE ICON BUTTON
local restore = Instance.new("TextButton")
restore.Size = UDim2.fromOffset(42,42)
restore.Position = UDim2.fromOffset(18,320)
restore.BackgroundColor3 = Color3.fromRGB(35,35,48)
restore.Text = "⚡"
restore.TextSize = 22
restore.TextColor3 = Color3.new(1,1,1)
restore.Visible = false
restore.Parent = gui
round(restore,14)
outline(restore,COLORS[5],2)
makeDraggable(restore)

-- ICON RAINBOW BORDER
task.spawn(function()
    local n = 1
    while gui.Parent do
        n = n % #COLORS + 1
        TweenService:Create(iconBorder,TweenInfo.new(.3),{
            Color = COLORS[n]
        }):Play()
        task.wait(.3)
    end
end)

-- DECORATIVE PARTICLES
local particles = {}
for i = 1,12 do
    local p = Instance.new("Frame")
    p.Size = UDim2.fromOffset(5,5)
    p.BackgroundColor3 = COLORS[(i-1)%7+1]
    p.BorderSizePixel = 0
    p.ZIndex = 10
    p.Parent = gui
    round(p,8)
    particles[i] = p
end

RunService.RenderStepped:Connect(function()
    if not icon.Parent then return end
    local center = icon.AbsolutePosition + icon.AbsoluteSize/2
    local t = os.clock()
    for i,p in ipairs(particles) do
        local a = t*1.7 + i*math.pi*2/#particles
        local r = 39 + math.sin(t*3+i)*3
        p.Position = UDim2.fromOffset(
            center.X + math.cos(a)*r - 2.5,
            center.Y + math.sin(a)*r - 2.5
        )
    end
end)

-- MAIN PANEL
local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(290,405)
panel.Position = UDim2.new(.5,-145,.5,-202)
panel.BackgroundColor3 = Color3.fromRGB(23,23,32)
panel.Visible = false
panel.Parent = gui
round(panel,15)
local panelBorder = outline(panel,COLORS[1],2)
makeDraggable(panel,panel)

task.spawn(function()
    local n = 1
    while gui.Parent do
        n = n % #COLORS + 1
        TweenService:Create(panelBorder,TweenInfo.new(.35),{
            Color = COLORS[n]
        }):Play()
        task.wait(.35)
    end
end)

local top = Instance.new("Frame")
top.Size = UDim2.new(1,0,0,42)
top.BackgroundColor3 = Color3.fromRGB(36,36,49)
top.Parent = panel
round(top,12)
makeDraggable(panel,top)

textLabel(top,"RAINBOW MENU V8.0",
    UDim2.new(1,-55,1,0),UDim2.fromOffset(12,0),15)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32,30)
close.Position = UDim2.new(1,-38,0,6)
close.BackgroundColor3 = Color3.fromRGB(170,45,60)
close.Text = "×"
close.TextColor3 = Color3.new(1,1,1)
close.TextSize = 23
close.Parent = top
round(close,8)

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(0,45)
content.Size = UDim2.new(1,0,1,-45)
content.BackgroundTransparency = 1
content.Parent = panel

local pages = {}
local currentPage

local function showPage(name)
    for _,page in pairs(pages) do
        page.Visible = false
    end
    if pages[name] then
        pages[name].Visible = true
        currentPage = name
    end
end

local function createPage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1,0,1,0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.CanvasSize = UDim2.fromOffset(0,0)
    page.Visible = false
    page.Parent = content

    local heading = textLabel(page,name,
        UDim2.new(1,-20,0,27),UDim2.fromOffset(10,5),16)
    heading.TextXAlignment = Enum.TextXAlignment.Left

    pages[name] = page
    return page
end

local function addButton(page, title, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1,-20,0,34)
    b.Position = UDim2.fromOffset(10,y)
    b.BackgroundColor3 = Color3.fromRGB(43,43,56)
    b.Text = title
    b.TextColor3 = Color3.new(1,1,1)
    b.TextStrokeTransparency = .25
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = page
    round(b,9)
    outline(b,COLORS[(math.floor(y/40)%7)+1],1.2)
    b.Activated:Connect(callback)
    return b
end

local function addBack(page)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(82,27)
    b.Position = UDim2.new(1,-92,0,5)
    b.BackgroundColor3 = Color3.fromRGB(65,65,80)
    b.Text = "← Trở lại"
    b.TextColor3 = Color3.new(1,1,1)
    b.TextSize = 11
    b.Font = Enum.Font.GothamBold
    b.Parent = page
    round(b,7)
    b.Activated:Connect(function()
        showPage("Trang chủ")
    end)
end

-- PAGES
local home = createPage("Trang chủ")
local teleportPage = createPage("Teleport")
local flyPage = createPage("Fly")
local movementPage = createPage("Speed / Jump")
local timePage = createPage("Time Back")
local espPage = createPage("ESP")
local trackPage = createPage("Player Track")
local settingsPage = createPage("Cài đặt")

for name,page in pairs(pages) do
    if name ~= "Trang chủ" then
        addBack(page)
    end
end

-- HOME CATEGORIES
local categories = {
    {"Teleport","Teleport"},
    {"Fly","Fly"},
    {"Speed / Jump","Speed / Jump"},
    {"Time Back","Time Back"},
    {"ESP","ESP"},
    {"Player Track","Player Track"},
    {"Cài đặt","Cài đặt"}
}

for i,item in ipairs(categories) do
    addButton(home,item[1],40+(i-1)*43,function()
        showPage(item[2])
    end)
end
home.CanvasSize = UDim2.fromOffset(0,355)

-- INTRO EFFECT: 10 SECONDS
local function playIntro()
    local orbs = {}
    for i = 1,7 do
        local orb = Instance.new("Frame")
        orb.Name = "IntroOrb"
        orb.AnchorPoint = Vector2.new(.5,.5)
        orb.Size = UDim2.fromOffset(14,14)
        orb.BackgroundColor3 = COLORS[i]
        orb.BorderSizePixel = 0
        orb.ZIndex = 80
        orb.Parent = gui
        round(orb,20)
        orbs[i] = orb
    end

    local start = os.clock()
    local connection

    connection = RunService.RenderStepped:Connect(function()
        local elapsed = os.clock()-start
        local center = icon.AbsolutePosition+icon.AbsoluteSize/2
        local radius = 42+math.sin(elapsed*3)*5

        for i,orb in ipairs(orbs) do
            local angle = elapsed*2.4+(i-1)*math.pi*2/7
            local x = center.X+math.cos(angle)*radius
            local y = center.Y+math.sin(angle)*radius

            if elapsed >= 8 then
                local alpha = math.clamp((elapsed-8)/2,0,1)
                x = x+(center.X-x)*alpha
                y = y+(center.Y-y)*alpha
                orb.Size = UDim2.fromOffset(14-11*alpha,14-11*alpha)
                orb.BackgroundTransparency = alpha
            end

            orb.Position = UDim2.fromOffset(x,y)
        end

        if elapsed >= 10 then
            connection:Disconnect()
            for _,orb in ipairs(orbs) do
                orb:Destroy()
            end
        end
    end)
end

-- OPEN / CLOSE
local function toggleMenu()
    panel.Visible = not panel.Visible
    if panel.Visible then
        showPage("Trang chủ")
        restore.Visible = false
    end
end

icon.Activated:Connect(toggleMenu)
close.Activated:Connect(function()
    panel.Visible = false
end)

local iconHide = addButton(settingsPage,"Ẩn icon",45,function()
    icon.Visible = false
    for _,p in ipairs(particles) do p.Visible = false end
    restore.Visible = true
    panel.Visible = false
end)

restore.Activated:Connect(function()
    icon.Visible = true
    for _,p in ipairs(particles) do p.Visible = true end
    restore.Visible = false
end)

-- TELEPORT A/B
local savedA, savedB
local teleportStatus = textLabel(teleportPage,
    "A: Chưa lưu | B: Chưa lưu",
    UDim2.new(1,-20,0,30),UDim2.fromOffset(10,38),11)

local function updateTeleportStatus()
    teleportStatus.Text =
        (savedA and "A: Đã lưu" or "A: Chưa lưu")
        .." | "..(savedB and "B: Đã lưu" or "B: Chưa lưu")
end

local function teleportTo(cf)
    local root = getRoot()
    if root and cf then
        root.CFrame = cf
    end
end

addButton(teleportPage,"Lưu vị trí A",78,function()
    local root = getRoot()
    if root then savedA = root.CFrame updateTeleportStatus() end
end)

addButton(teleportPage,"Lưu vị trí B",118,function()
    local root = getRoot()
    if root then savedB = root.CFrame updateTeleportStatus() end
end)

addButton(teleportPage,"Đổi chỗ A và B",158,function()
    savedA,savedB = savedB,savedA
    updateTeleportStatus()
end)

addButton(teleportPage,"Dịch chuyển đến A",198,function()
    teleportTo(savedA)
end)

addButton(teleportPage,"Dịch chuyển đến B",238,function()
    teleportTo(savedB)
end)
teleportPage.CanvasSize = UDim2.fromOffset(0,290)

-- FLY
local flying = false
local flySpeed = 55
local flyVelocity
local flyGyro

local flyToggle = addButton(flyPage,"Bật Fly",45,function()
    flying = not flying
    flyToggle.Text = flying and "Tắt Fly" or "Bật Fly"

    if flying then
        local root = getRoot()
        if not root then
            flying = false
            flyToggle.Text = "Bật Fly"
            return
        end

        flyVelocity = Instance.new("BodyVelocity")
        flyVelocity.MaxForce = Vector3.new(1e6,1e6,1e6)
        flyVelocity.Velocity = Vector3.zero
        flyVelocity.Parent = root

        flyGyro = Instance.new("BodyGyro")
        flyGyro.MaxTorque = Vector3.new(1e6,1e6,1e6)
        flyGyro.P = 9000
        flyGyro.CFrame = camera.CFrame
        flyGyro.Parent = root
    else
        if flyVelocity then flyVelocity:Destroy() flyVelocity = nil end
        if flyGyro then flyGyro:Destroy() flyGyro = nil end
    end
end)

local flySpeedLabel = textLabel(flyPage,"Tốc độ: 55",
    UDim2.new(1,-20,0,25),UDim2.fromOffset(10,87),12)

addButton(flyPage,"Tăng tốc độ",120,function()
    flySpeed = math.min(150,flySpeed+5)
    flySpeedLabel.Text = "Tốc độ: "..flySpeed
end)

addButton(flyPage,"Giảm tốc độ",160,function()
    flySpeed = math.max(10,flySpeed-5)
    flySpeedLabel.Text = "Tốc độ: "..flySpeed
end)

-- MOBILE FLY UP/DOWN BUTTONS
local upButton = Instance.new("TextButton")
upButton.Size = UDim2.fromOffset(48,48)
upButton.Position = UDim2.new(1,-110,0.58,0)
upButton.Text = "▲"
upButton.TextSize = 20
upButton.TextColor3 = Color3.new(1,1,1)
upButton.BackgroundColor3 = Color3.fromRGB(40,40,55)
upButton.Visible = false
upButton.Parent = gui
round(upButton,14)
outline(upButton,COLORS[5],2)
makeDraggable(upButton)

local downButton = Instance.new("TextButton")
downButton.Size = UDim2.fromOffset(48,48)
downButton.Position = UDim2.new(1,-110,0.72,0)
downButton.Text = "▼"
downButton.TextSize = 20
downButton.TextColor3 = Color3.new(1,1,1)
downButton.BackgroundColor3 = Color3.fromRGB(40,40,55)
downButton.Visible = false
downButton.Parent = gui
round(downButton,14)
outline(downButton,COLORS[3],2)
makeDraggable(downButton)

local vertical = 0

local function bindHold(button,value)
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            vertical = value
        end
    end)
    button.InputEnded:Connect(function()
        if vertical == value then vertical = 0 end
    end)
end

bindHold(upButton,1)
bindHold(downButton,-1)

if UIS.TouchEnabled then
    upButton.Visible = true
    downButton.Visible = true
end

RunService.RenderStepped:Connect(function()
    if not flying then return end
    local root = getRoot()
    local hum = getHumanoid()
    if not root or not hum or not flyVelocity then return end

    local look = camera.CFrame.LookVector
    local right = camera.CFrame.RightVector
    local flatLook = Vector3.new(look.X,0,look.Z)
    local flatRight = Vector3.new(right.X,0,right.Z)

    if flatLook.Magnitude > 0 then flatLook = flatLook.Unit end
    if flatRight.Magnitude > 0 then flatRight = flatRight.Unit end

    local direction = hum.MoveDirection
    local forward = direction:Dot(flatLook)
    local sideways = direction:Dot(flatRight)

    local movement = look*forward + right*sideways
    movement += Vector3.new(0,vertical,0)

    if movement.Magnitude > 1 then
        movement = movement.Unit
    end

    flyVelocity.Velocity = movement*flySpeed
    flyGyro.CFrame = camera.CFrame
end)

-- SPEED / JUMP
local walkSpeed = 16
local jumpPower = 50

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(1,-20,0,32)
speedBox.Position = UDim2.fromOffset(10,45)
speedBox.PlaceholderText = "Nhập Speed"
speedBox.Text = ""
speedBox.TextSize = 13
speedBox.Parent = movementPage
round(speedBox,8)

local jumpBox = Instance.new("TextBox")
jumpBox.Size = UDim2.new(1,-20,0,32)
jumpBox.Position = UDim2.fromOffset(10,85)
jumpBox.PlaceholderText = "Nhập Jump"
jumpBox.Text = ""
jumpBox.TextSize = 13
jumpBox.Parent = movementPage
round(jumpBox,8)

local function applyMovement()
    local hum = getHumanoid()
    if hum then
        hum.WalkSpeed = walkSpeed
        hum.UseJumpPower = true
        hum.JumpPower = jumpPower
    end
end

addButton(movementPage,"Áp dụng",125,function()
    local s = tonumber(speedBox.Text)
    local j = tonumber(jumpBox.Text)
    if s then walkSpeed = math.clamp(s,0,200) end
    if j then jumpPower = math.clamp(j,0,200) end
    applyMovement()
end)

addButton(movementPage,"Reset mặc định",165,function()
    walkSpeed = 16
    jumpPower = 50
    speedBox.Text = "16"
    jumpBox.Text = "50"
    applyMovement()
end)
movementPage.CanvasSize = UDim2.fromOffset(0,215)

-- TIME BACK: 30 SECOND BUFFER
local history = {}
local recording = true
local replaying = false
local replayIndex = 1
local duration = 30

local timeLabel = textLabel(timePage,"Đã ghi: 0.0 / 30 giây",
    UDim2.new(1,-20,0,25),UDim2.fromOffset(10,43),12)

local barBack = Instance.new("Frame")
barBack.Size = UDim2.new(1,-20,0,9)
barBack.Position = UDim2.fromOffset(10,73)
barBack.BackgroundColor3 = Color3.fromRGB(55,55,65)
barBack.Parent = timePage
round(barBack,8)

local bar = Instance.new("Frame")
bar.Size = UDim2.new(0,0,1,0)
bar.BackgroundColor3 = COLORS[5]
bar.Parent = barBack
round(bar,8)

addButton(timePage,"Phát lại hành trình",95,function()
    if #history > 1 then
        replaying = true
        replayIndex = 1
    end
end)

addButton(timePage,"Dừng phát lại",135,function()
    replaying = false
end)

addButton(timePage,"Xóa lịch sử",175,function()
    history = {}
    replaying = false
    timeLabel.Text = "Đã ghi: 0.0 / 30 giây"
    bar.Size = UDim2.new(0,0,1,0)
end)

task.spawn(function()
    while gui.Parent do
        task.wait(.2)
        local root = getRoot()

        if recording and root and not replaying then
            table.insert(history,{
                cf = root.CFrame,
                time = os.clock()
            })

            while #history > 0
                and os.clock()-history[1].time > duration do
                table.remove(history,1)
            end
        end

        if #history > 0 then
            local elapsed = math.min(duration,
                os.clock()-history[1].time)
            timeLabel.Text = string.format(
                "Đã ghi: %.1f / 30 giây",elapsed)
            bar.Size = UDim2.new(
                math.clamp(elapsed/duration,0,1),0,1,0)
        end
    end
end)

task.spawn(function()
    while gui.Parent do
        if replaying then
            local root = getRoot()
            if not root or replayIndex > #history then
                replaying = false
            else
                root.CFrame = history[replayIndex].cf
                replayIndex += 1
                task.wait(.2)
            end
        else
            task.wait(.05)
        end
    end
end)
timePage.CanvasSize = UDim2.fromOffset(0,225)

-- ESP PLAYERS AND TOOLS
local espPlayers = false
local espTools = false
local playerMarks = {}
local toolMarks = {}

local function clearMarks(list)
    for obj,mark in pairs(list) do
        if mark then mark:Destroy() end
        list[obj] = nil
    end
end

local function refreshESP()
    clearMarks(playerMarks)
    clearMarks(toolMarks)

    if espPlayers then
        for _,other in ipairs(Players:GetPlayers()) do
            if other ~= player and other.Character then
                local h = Instance.new("Highlight")
                h.FillCol
