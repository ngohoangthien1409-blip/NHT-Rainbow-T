
-- ⚡ NHT RAINBOW V8 LITE
-- LocalScript | StarterPlayerScripts

local P=game:GetService("Players")
local U=game:GetService("UserInputService")
local R=game:GetService("RunService")
local T=game:GetService("TweenService")
local pl=P.LocalPlayer
local gui=Instance.new("ScreenGui",pl:WaitForChild("PlayerGui"))
gui.Name="NHT_RAINBOW_V8"
gui.ResetOnSpawn=false

local function char() return pl.Character end
local function root() return char() and char():FindFirstChild("HumanoidRootPart") end
local function hum() return char() and char():FindFirstChildOfClass("Humanoid") end
local function make(class,parent,props)
 local o=Instance.new(class)
 for k,v in pairs(props) do o[k]=v end
 o.Parent=parent
 return o
end

local icon=make("TextButton",gui,{Size=UDim2.fromOffset(55,55),Position=UDim2.fromOffset(20,220),Text="⚡",TextSize=30,BackgroundColor3=Color3.fromRGB(25,25,38),TextColor3=Color3.new(1,1,1)})
Instance.new("UICorner",icon).CornerRadius=UDim.new(0,16)

local panel=make("Frame",gui,{Size=UDim2.fromOffset(285,390),Position=UDim2.new(.5,-142,.5,-195),BackgroundColor3=Color3.fromRGB(25,25,38),Visible=false})
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,14)
local stroke=make("UIStroke",panel,{Thickness=2})
local colors={Color3.fromRGB(255,50,70),Color3.fromRGB(255,150,30),Color3.fromRGB(255,230,50),Color3.fromRGB(40,230,100),Color3.fromRGB(40,160,255),Color3.fromRGB(130,70,255),Color3.fromRGB(255,60,210)}
task.spawn(function()
 local i=1
 while gui.Parent do
  stroke.Color=colors[i]
  i=i%7+1
  task.wait(.2)
 end
end)

local title=make("TextLabel",panel,{Size=UDim2.new(1,-45,0,40),Text="⚡ NHT RAINBOW V8",TextColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=15})
local close=make("TextButton",panel,{Position=UDim2.new(1,-40,0,5),Size=UDim2.fromOffset(32,30),Text="×",TextSize=22,BackgroundColor3=Color3.fromRGB(180,45,60),TextColor3=Color3.new(1,1,1)})
close.Activated:Connect(function() panel.Visible=false end)

local body=make("ScrollingFrame",panel,{Position=UDim2.fromOffset(5,45),Size=UDim2.new(1,-10,1,-50),CanvasSize=UDim2.fromOffset(0,500),BackgroundTransparency=1,ScrollBarThickness=3})
local function button(parent,text,y,fn)
 local b=make("TextButton",parent,{Position=UDim2.fromOffset(5,y),Size=UDim2.new(1,-10,0,35),Text=text,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(48,48,65),Font=Enum.Font.GothamBold,TextSize=13})
 Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
 b.Activated:Connect(fn)
 return b
end
local function box(parent,placeholder,y)
 return make("TextBox",parent,{Position=UDim2.fromOffset(5,y),Size=UDim2.new(1,-10,0,32),PlaceholderText=placeholder,Text="",TextSize=13,BackgroundColor3=Color3.fromRGB(60,60,75),TextColor3=Color3.new(1,1,1),ClearTextOnFocus=false})
end

local names={"Teleport","Fly","Speed","Jump","Time Back","ESP","Player Track","Settings"}
for i,n in ipairs(names) do button(body,n.."     "..i,5+(i-1)*42,function() end) end

local saved={}
local tp=box(body,"Location name",350)
button(body,"Save Location",385,function() if root() and tp.Text~="" then saved[tp.Text]=root().CFrame end end)
button(body,"Teleport",425,function() if root() and saved[tp.Text] then root().CFrame=saved[tp.Text] end end)

-- FLY
local flying=false
local speed=55
local vertical=0
local flyButton=button(body,"Fly: OFF",465,function()
 flying=not flying
 flyButton.Text=flying and "Fly: ON" or "Fly: OFF"
end)
local up=button(gui,"▲",nil,function() vertical=1 end)
up.Position=UDim2.new(1,-65,.65,0)
up.Size=UDim2.fromOffset(48,45)
local down=button(gui,"▼",nil,function() vertical=-1 end)
down.Position=UDim2.new(1,-65,.76,0)
down.Size=UDim2.fromOffset(48,45)
up.Visible=false
down.Visible=false

U.InputEnded:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then vertical=0 end
end)

R.RenderStepped:Connect(function()
 up.Visible=flying and U.TouchEnabled
 down.Visible=flying and U.TouchEnabled
 if flying and root() and hum() then
  local cam=workspace.CurrentCamera
  local move=hum().MoveDirection
  local dir=move+Vector3.new(0,vertical,0)
  root().AssemblyLinearVelocity=dir*speed+Vector3.new(0,vertical*speed,0)
  root().CFrame=CFrame.lookAt(root().Position,root().Position+cam.CFrame.LookVector)
 end
end)

-- SPEED / JUMP
local speedBox=box(body,"WalkSpeed",515)
button(body,"Apply Speed",550,function()
 local n=tonumber(speedBox.Text)
 if n and hum() then hum().WalkSpeed=math.clamp(n,0,200) end
end)
local jumpBox=box(body,"JumpPower",590)
button(body,"Apply Jump",625,function()
 local n=tonumber(jumpBox.Text)
 if n and hum() then hum().UseJumpPower=true hum().JumpPower=math.clamp(n,0,200) end
end)

-- TIME BACK
local history={}
local recording=false
local replay=false
button(body,"Save / Start 30s",665,function()
 history={}
 recording=true
 replay=false
end)
button(body,"Play Time Back",705,function()
 replay=#history>1
end)
button(body,"Stop",745,function() replay=false end)

task.spawn(function()
 while gui.Parent do
  task.wait(.2)
  if recording and not replay and root() then
   table.insert(history,{root().CFrame,os.clock()})
   while history[1] and os.clock()-history[1][2]>30 do table.remove(history,1) end
  end
  if replay and root() then
   local item=table.remove(history)
   if item then root().CFrame=item[1] else replay=false end
  end
 end
end)

-- ESP
local esp=false
local marks={}
local function clearESP()
 for _,v in ipairs(marks) do v:Destroy() end
 table.clear(marks)
end
button(body,"Toggle Player ESP",785,function()
 esp=not esp
 clearESP()
 if esp then
  for _,p in ipairs(P:GetPlayers()) do
   if p~=pl and p.Character then
    local h=Instance.new("Highlight")
    h.Adornee=p.Character
    h.FillColor=Color3.fromRGB(255,50,80)
    h.Parent=gui
    table.insert(marks,h)
   end
  end
 end
end)

-- PLAYER TRACK
local tracking=nil
button(body,"Stop Tracking",825,function()
 tracking=nil
 workspace.CurrentCamera.CameraSubject=hum()
end)
local function trackPlayer(p)
 if p.Character then
  local h=p.Character:FindFirstChildOfClass("Humanoid")
  if h then tracking=p workspace.CurrentCamera.CameraSubject=h end
 end
end
for _,p in ipairs(P:GetPlayers()) do
 if p~=pl then button(body,"Track "..p.Name,865,function() trackPlayer(p) end) end
end
P.PlayerAdded:Connect(function(p)
 if p~=pl then button(body,"Track "..p.Name,body.CanvasPosition.Y+900,function() trackPlayer(p) end) end
end)
P.PlayerRemoving:Connect(function(p)
 if tracking==p then tracking=nil workspace.CurrentCamera.CameraSubject=hum() end
end)

-- SETTINGS
button(body,"Reset Speed / Jump",905,function()
 if hum() then hum().WalkSpeed=16 hum().JumpPower=50 end
end)
button(body,"Hide Icon",945,function()
 icon.Visible=false
 panel.Visible=false
end)

local restore=button(gui,"⚡",nil,function() icon.Visible=true restore.Visible=false end)
restore.Position=UDim2.fromOffset(20,280)
restore.Size=UDim2.fromOffset(45,45)
restore.Visible=false
icon:GetPropertyChangedSignal("Visible"):Connect(function() restore.Visible=not icon.Visible end)

icon.Activated:Connect(function() panel.Visible=not panel.Visible end)
