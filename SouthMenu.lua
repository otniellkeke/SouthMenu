-- ╔══════════════════════════════════════════════╗
-- ║   SouthMenu VD | Visual Rebuild v3.0         ║
-- ║   Owner: Otniel | Violence District          ║
-- ║   Logo: Shark S | Theme: Red & Black         ║
-- ╚══════════════════════════════════════════════╝

local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS          = game:GetService("UserInputService")
local RunService   = game:GetService("RunService")
local Lighting     = game:GetService("Lighting")
local lp           = Players.LocalPlayer
local cam          = workspace.CurrentCamera

for _,n in ipairs({"SouthMenu_VD","VD_ESP","VD_Cross","FPS_UI"}) do
    local f=game.CoreGui:FindFirstChild(n) or lp.PlayerGui:FindFirstChild(n)
    if f then f:Destroy() end
end

local ok = pcall(function() return game.CoreGui.Name end)
local GUI_PARENT = ok and game.CoreGui or lp.PlayerGui

-- ══════ STATE ══════
local S = {
    Aimbot=false,AimPart="HumanoidRootPart",AimFOV=250,AimSmooth=0.5,AimConn=nil,
    SilentAim=false,
    GodMode=false,GodConn=nil,
    NoFallDmg=false,FastVault=false,UnlimitedVault=false,
    DodgeSlash=false,AutoVault=false,AutoPalletSlide=false,
    FastZigzag=false,FakeLag=false,
    KillerAimbot=false,AntiBlind=false,InfLunge=false,
    AimLockToggle=false,CureSilentAim=false,ThirdPerson=false,AutoStalk=false,
    FastVaultKiller=false,FastBreakPallet=false,
    VaultSpeed=2.5,SpeedBreak=2,
    ESP=false,ESPName=true,ESPHP=true,ESPDist=false,ESPConn=nil,
    ESPGen=false,ESPPallet=false,ESPHook=false,ESPExit=false,
    KillerWarn=false,ModeOutline=false,
    FullBright=false,NoFog=false,NoShadow=false,LowGrafik=false,CleanSky=false,
    SpeedBoost=false,SpeedVal=50,HighJump=false,JumpVal=120,
    Fly=false,FlyConn=nil,
    HideName=false,Crosshair=false,CrossSize=8,
    FPSDisplay=false,
    MaxZoom=false,CustomFOV=false,FOVVal=70,StretchCam=false,
    TrollSpeed=false,TrollSpeedVal=50,
    EmoteWheel=false,
}

-- ══════ UTIL ══════
local function getHRP(p) local c=p.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum(p) local c=p.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function lerp(a,b,t) return a+(b-a)*t end
local function isAlive(p)
    if p==lp then return false end
    local h=getHum(p) return h and h.Health>0
end
local function getClosest()
    local best,dist=nil,S.AimFOV
    local center=cam.ViewportSize/2
    for _,p in ipairs(Players:GetPlayers()) do
        if isAlive(p) then
            local hrp=getHRP(p) if not hrp then continue end
            local pos,vis=cam:WorldToViewportPoint(hrp.Position)
            if vis then
                local d=(Vector2.new(pos.X,pos.Y)-center).Magnitude
                if d<dist then dist=d best=p end
            end
        end
    end
    return best
end

-- ══════ FEATURES ══════
local function toggleAimbot(on)
    if S.AimConn then S.AimConn:Disconnect() S.AimConn=nil end
    if not on then return end
    S.AimConn=RunService.RenderStepped:Connect(function()
        if not UIS:IsKeyDown(Enum.KeyCode.Q) then return end
        local t=getClosest() if not t then return end
        local hrp=getHRP(t) if not hrp then return end
        local part=t.Character and t.Character:FindFirstChild(S.AimPart) or hrp
        cam.CFrame=cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position,part.Position),S.AimSmooth)
    end)
end

local function toggleGod(on)
    if S.GodConn then S.GodConn:Disconnect() S.GodConn=nil end
    if not on then return end
    S.GodConn=RunService.Heartbeat:Connect(function()
        local h=getHum(lp) if not h then return end
        if h.Health<h.MaxHealth then pcall(function() h.Health=h.MaxHealth end) end
    end)
end

local function applyMovement()
    local h=getHum(lp) if not h then return end
    h.WalkSpeed=S.SpeedBoost and S.SpeedVal or 16
    h.JumpPower=S.HighJump and S.JumpVal or 50
end

lp.CharacterAdded:Connect(function(c)
    task.wait(0.5)
    local h=c:FindFirstChildOfClass("Humanoid") if not h then return end
    if S.SpeedBoost then h.WalkSpeed=S.SpeedVal end
    if S.HighJump then h.JumpPower=S.JumpVal end
    if S.NoFallDmg then
        h:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)
    end
end)

local function toggleFly(on)
    if S.FlyConn then S.FlyConn:Disconnect() S.FlyConn=nil end
    local char=lp.Character if not char then return end
    local hrp=char:FindFirstChild("HumanoidRootPart") if not hrp then return end
    local h=getHum(lp)
    for _,n in ipairs({"FlyBG","FlyBV"}) do
        local o=hrp:FindFirstChild(n) if o then o:Destroy() end
    end
    if not on then if h then h.PlatformStand=false end return end
    if h then h.PlatformStand=true end
    local bg=Instance.new("BodyGyro",hrp) bg.Name="FlyBG"
    bg.MaxTorque=Vector3.new(1e9,1e9,1e9) bg.D=100
    local bv=Instance.new("BodyVelocity",hrp) bv.Name="FlyBV"
    bv.Velocity=Vector3.zero bv.MaxForce=Vector3.new(1e9,1e9,1e9)
    S.FlyConn=RunService.RenderStepped:Connect(function()
        if not S.Fly then
            pcall(function() bg:Destroy() bv:Destroy() end)
            if h then h.PlatformStand=false end
            if S.FlyConn then S.FlyConn:Disconnect() S.FlyConn=nil end return
        end
        local dir=Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir+=cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir-=cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir-=cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir+=cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir+=Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir-=Vector3.new(0,1,0) end
        bv.Velocity=dir.Magnitude>0 and dir.Unit*60 or Vector3.zero
        bg.CFrame=cam.CFrame
    end)
end

local origFog,origBright=Lighting.FogEnd,Lighting.Brightness
local function setFullBright(on)
    Lighting.Brightness=on and 10 or origBright
    Lighting.FogEnd=on and 1e6 or origFog
    Lighting.GlobalShadows=not on
    Lighting.ClockTime=on and 14 or Lighting.ClockTime
end
local function setNoFog(on) Lighting.FogEnd=on and 1e6 or origFog end
local function setNoShadow(on) Lighting.GlobalShadows=not on end
local function setLowGrafik(on)
    pcall(function() settings().Rendering.QualityLevel=on and 1 or 10 end)
end
local function setCleanSky(on)
    local sky=Lighting:FindFirstChildOfClass("Sky")
    if sky then sky.Parent=on and game:GetService("ReplicatedStorage") or Lighting end
end
local function setHideName(on)
    local char=lp.Character if not char then return end
    local head=char:FindFirstChild("Head") if not head then return end
    for _,v in ipairs(head:GetChildren()) do
        if v:IsA("BillboardGui") then v.Enabled=not on end
    end
end
local function buildCrosshair()
    local old=GUI_PARENT:FindFirstChild("VD_Cross") if old then old:Destroy() end
    if not S.Crosshair then return end
    local sg=Instance.new("ScreenGui",GUI_PARENT) sg.Name="VD_Cross" sg.ResetOnSpawn=false
    local dot=Instance.new("Frame",sg)
    dot.AnchorPoint=Vector2.new(0.5,0.5) dot.Position=UDim2.new(0.5,0,0.5,0)
    dot.Size=UDim2.new(0,S.CrossSize,0,S.CrossSize)
    dot.BackgroundColor3=Color3.fromRGB(255,0,0) dot.BorderSizePixel=0
    Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
    for _,axis in ipairs({"H","V"}) do
        local line=Instance.new("Frame",sg)
        line.AnchorPoint=Vector2.new(0.5,0.5) line.Position=UDim2.new(0.5,0,0.5,0)
        line.BackgroundColor3=Color3.fromRGB(255,0,0) line.BorderSizePixel=0
        line.Size=axis=="H" and UDim2.new(0,20,0,2) or UDim2.new(0,2,0,20)
    end
end

-- ESP
local espFolder=Instance.new("Folder",GUI_PARENT) espFolder.Name="VD_ESP"
local function buildESP(p)
    if p==lp then return end
    local old=espFolder:FindFirstChild("ESP_"..p.Name) if old then old:Destroy() end
    local bb=Instance.new("BillboardGui",espFolder)
    bb.Name="ESP_"..p.Name bb.AlwaysOnTop=true
    bb.Size=UDim2.new(0,130,0,65) bb.StudsOffset=Vector3.new(0,3,0) bb.ResetOnSpawn=false
    local box=Instance.new("Frame",bb)
    box.Size=UDim2.new(1,0,1,0) box.BackgroundColor3=Color3.fromRGB(0,0,0)
    box.BackgroundTransparency=0.55 box.BorderSizePixel=0
    Instance.new("UICorner",box).CornerRadius=UDim.new(0,5)
    local boxStroke=Instance.new("UIStroke",box)
    boxStroke.Color=Color3.fromRGB(200,0,0) boxStroke.Thickness=1.2
    local nameLbl=Instance.new("TextLabel",box)
    nameLbl.Size=UDim2.new(1,0,0,20) nameLbl.BackgroundTransparency=1
    nameLbl.Text=p.Name nameLbl.TextSize=11 nameLbl.Font=Enum.Font.GothamBold
    nameLbl.TextColor3=Color3.new(1,1,1) nameLbl.TextStrokeTransparency=0
    local hpBG=Instance.new("Frame",box)
    hpBG.Size=UDim2.new(1,-6,0,5) hpBG.Position=UDim2.new(0,3,0,22)
    hpBG.BackgroundColor3=Color3.fromRGB(40,40,40) hpBG.BorderSizePixel=0
    Instance.new("UICorner",hpBG).CornerRadius=UDim.new(1,0)
    local hpFill=Instance.new("Frame",hpBG)
    hpFill.Size=UDim2.new(1,0,1,0) hpFill.BackgroundColor3=Color3.fromRGB(80,255,80)
    hpFill.BorderSizePixel=0 Instance.new("UICorner",hpFill).CornerRadius=UDim.new(1,0)
    local hpLbl=Instance.new("TextLabel",box)
    hpLbl.Size=UDim2.new(1,0,0,14) hpLbl.Position=UDim2.new(0,0,0,30)
    hpLbl.BackgroundTransparency=1 hpLbl.TextSize=9 hpLbl.Font=Enum.Font.Gotham
    hpLbl.TextColor3=Color3.fromRGB(80,255,80) hpLbl.TextStrokeTransparency=0
    local distLbl=Instance.new("TextLabel",box)
    distLbl.Size=UDim2.new(1,0,0,12) distLbl.Position=UDim2.new(0,0,0,47)
    distLbl.BackgroundTransparency=1 distLbl.TextSize=9 distLbl.Font=Enum.Font.Gotham
    distLbl.TextColor3=Color3.fromRGB(160,160,160) distLbl.TextStrokeTransparency=0
    local conn
    conn=RunService.Heartbeat:Connect(function()
        if not espFolder or not espFolder.Parent then conn:Disconnect() return end
        local c=p.Character
        if not c then bb.Enabled=false return end
        local hrp=c:FindFirstChild("HumanoidRootPart")
        local h=c:FindFirstChildOfClass("Humanoid")
        if hrp then bb.Adornee=hrp bb.Enabled=true end
        if h then
            local pct=math.clamp(h.Health/math.max(h.MaxHealth,1),0,1)
            hpFill.Size=UDim2.new(pct,0,1,0)
            hpFill.BackgroundColor3=Color3.fromRGB(lerp(255,80,pct),lerp(80,255,pct),80)
            hpLbl.Text=S.ESPHP and ("HP "..math.floor(h.Health).."/"..math.floor(h.MaxHealth)) or ""
        end
        nameLbl.Text=S.ESPName and p.Name or ""
        if S.ESPDist then
            local myHRP=getHRP(lp)
            if myHRP and hrp then
                distLbl.Text=math.floor((hrp.Position-myHRP.Position).Magnitude).."m"
            end
        else distLbl.Text="" end
        boxStroke.Color=Color3.fromRGB(200,0,0)
    end)
    p.CharacterAdded:Connect(function() task.wait(0.5) end)
end

local espPAConn
local function toggleESP(on)
    espFolder:ClearAllChildren()
    if espPAConn then espPAConn:Disconnect() espPAConn=nil end
    if not on then return end
    for _,p in ipairs(Players:GetPlayers()) do buildESP(p) end
    espPAConn=Players.PlayerAdded:Connect(buildESP)
    Players.PlayerRemoving:Connect(function(p)
        local b=espFolder:FindFirstChild("ESP_"..p.Name) if b then b:Destroy() end
    end)
end

-- ══════════════════════════════════════════
-- GUI ROOT
-- ══════════════════════════════════════════
local gui=Instance.new("ScreenGui",GUI_PARENT)
gui.Name="SouthMenu_VD" gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.DisplayOrder=999

-- SHADOW
local shadow=Instance.new("Frame",gui)
shadow.Size=UDim2.new(0,724,0,584)
shadow.Position=UDim2.new(0.5,-362,0.5,-282)
shadow.BackgroundColor3=Color3.fromRGB(0,0,0)
shadow.BackgroundTransparency=0.5 shadow.BorderSizePixel=0
Instance.new("UICorner",shadow).CornerRadius=UDim.new(0,14)

-- MAIN
local main=Instance.new("Frame",gui)
main.Size=UDim2.new(0,700,0,560)
main.Position=UDim2.new(0.5,-350,0.5,-280)
main.BackgroundColor3=Color3.fromRGB(8,8,8)
main.BorderSizePixel=0 main.ClipsDescendants=true
Instance.new("UICorner",main).CornerRadius=UDim.new(0,12)
local mainStroke=Instance.new("UIStroke",main)
mainStroke.Color=Color3.fromRGB(140,0,0) mainStroke.Thickness=1.5

-- SIDEBAR
local sidebar=Instance.new("Frame",main)
sidebar.Size=UDim2.new(0,180,1,0)
sidebar.BackgroundColor3=Color3.fromRGB(10,10,10)
sidebar.BorderSizePixel=0

-- SIDEBAR BRAND (logo area)
local brandBG=Instance.new("Frame",sidebar)
brandBG.Size=UDim2.new(1,0,0,80)
brandBG.BackgroundColor3=Color3.fromRGB(8,8,8)
brandBG.BorderSizePixel=0

-- gradient
local brandGrad=Instance.new("UIGradient",brandBG)
brandGrad.Color=ColorSequence.new{
    ColorSequenceKeypoint.new(0,Color3.fromRGB(18,0,0)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(8,8,8))
}
brandGrad.Rotation=90

-- SHARK SVG LOGO (dibuat dari shapes)
local logoFrame=Instance.new("Frame",brandBG)
logoFrame.Size=UDim2.new(0,52,0,52) logoFrame.Position=UDim2.new(0,10,0,14)
logoFrame.BackgroundColor3=Color3.fromRGB(0,0,0) logoFrame.BorderSizePixel=0
Instance.new("UICorner",logoFrame).CornerRadius=UDim.new(0,8)
local logoStroke=Instance.new("UIStroke",logoFrame)
logoStroke.Color=Color3.fromRGB(160,0,0) logoStroke.Thickness=1.5

-- S letter (shark shape approximation)
local sLetter=Instance.new("TextLabel",logoFrame)
sLetter.Size=UDim2.new(1,0,1,0) sLetter.BackgroundTransparency=1
sLetter.Text="S" sLetter.TextSize=32 sLetter.Font=Enum.Font.GothamBold
sLetter.TextColor3=Color3.fromRGB(220,0,0)

-- red glow dot
local glowDot=Instance.new("Frame",logoFrame)
glowDot.Size=UDim2.new(0,6,0,6) glowDot.Position=UDim2.new(1,-9,0,4)
glowDot.BackgroundColor3=Color3.fromRGB(255,0,0) glowDot.BorderSizePixel=0
Instance.new("UICorner",glowDot).CornerRadius=UDim.new(1,0)
-- pulse glow dot
task.spawn(function()
    while gui and gui.Parent do
        TweenService:Create(glowDot,TweenInfo.new(0.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{
            BackgroundTransparency=0.8
        }):Play()
        task.wait(0.8)
        TweenService:Create(glowDot,TweenInfo.new(0.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{
            BackgroundTransparency=0
        }):Play()
        task.wait(0.8)
    end
end)

local titleTxt=Instance.new("TextLabel",brandBG)
titleTxt.Size=UDim2.new(1,-70,0,22) titleTxt.Position=UDim2.new(0,68,0,14)
titleTxt.BackgroundTransparency=1 titleTxt.Text="SouthMenu"
titleTxt.TextSize=15 titleTxt.Font=Enum.Font.GothamBold
titleTxt.TextColor3=Color3.new(1,1,1) titleTxt.TextXAlignment=Enum.TextXAlignment.Left

local gameTxt=Instance.new("TextLabel",brandBG)
gameTxt.Size=UDim2.new(1,-70,0,14) gameTxt.Position=UDim2.new(0,68,0,36)
gameTxt.BackgroundTransparency=1 gameTxt.Text="Violence District"
gameTxt.TextSize=10 gameTxt.Font=Enum.Font.Gotham
gameTxt.TextColor3=Color3.fromRGB(180,0,0) gameTxt.TextXAlignment=Enum.TextXAlignment.Left

local ownerTxt=Instance.new("TextLabel",brandBG)
ownerTxt.Size=UDim2.new(1,-70,0,12) ownerTxt.Position=UDim2.new(0,68,0,52)
ownerTxt.BackgroundTransparency=1 ownerTxt.Text="by Otniel • v3.0"
ownerTxt.TextSize=9 ownerTxt.Font=Enum.Font.Gotham
ownerTxt.TextColor3=Color3.fromRGB(100,100,100) ownerTxt.TextXAlignment=Enum.TextXAlignment.Left

-- brand bottom line
local brandLine=Instance.new("Frame",brandBG)
brandLine.Size=UDim2.new(1,-20,0,1) brandLine.Position=UDim2.new(0,10,1,-1)
brandLine.BackgroundColor3=Color3.fromRGB(40,0,0) brandLine.BorderSizePixel=0

-- TAB LIST
local tabScroll=Instance.new("ScrollingFrame",sidebar)
tabScroll.Size=UDim2.new(1,0,1,-80) tabScroll.Position=UDim2.new(0,0,0,80)
tabScroll.BackgroundTransparency=1 tabScroll.ScrollBarThickness=0
tabScroll.CanvasSize=UDim2.new(0,0,0,0) tabScroll.BorderSizePixel=0

local tabLayout=Instance.new("UIListLayout",tabScroll)
tabLayout.SortOrder=Enum.SortOrder.LayoutOrder tabLayout.Padding=UDim.new(0,2)
local tabPad=Instance.new("UIPadding",tabScroll)
tabPad.PaddingTop=UDim.new(0,8) tabPad.PaddingLeft=UDim.new(0,8) tabPad.PaddingRight=UDim.new(0,8)
tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    tabScroll.CanvasSize=UDim2.new(0,0,0,tabLayout.AbsoluteContentSize.Y+10)
end)

-- sidebar right border
local sideDiv=Instance.new("Frame",main)
sideDiv.Size=UDim2.new(0,1,1,0) sideDiv.Position=UDim2.new(0,180,0,0)
sideDiv.BackgroundColor3=Color3.fromRGB(30,0,0) sideDiv.BorderSizePixel=0

-- TOPBAR
local topBar=Instance.new("Frame",main)
topBar.Size=UDim2.new(1,-180,0,46) topBar.Position=UDim2.new(0,180,0,0)
topBar.BackgroundColor3=Color3.fromRGB(11,11,11) topBar.BorderSizePixel=0
local topDiv=Instance.new("Frame",topBar)
topDiv.Size=UDim2.new(1,0,0,1) topDiv.Position=UDim2.new(0,0,1,-1)
topDiv.BackgroundColor3=Color3.fromRGB(35,0,0) topDiv.BorderSizePixel=0

local pageTitle=Instance.new("TextLabel",topBar)
pageTitle.Size=UDim2.new(1,-100,1,0) pageTitle.Position=UDim2.new(0,14,0,0)
pageTitle.BackgroundTransparency=1 pageTitle.Text="Exclusive"
pageTitle.TextSize=14 pageTitle.Font=Enum.Font.GothamBold
pageTitle.TextColor3=Color3.fromRGB(220,220,220)
pageTitle.TextXAlignment=Enum.TextXAlignment.Left

-- topbar window buttons
local function mkWinBtn(txt,xOff,bg,cb)
    local b=Instance.new("TextButton",topBar)
    b.Size=UDim2.new(0,28,0,22) b.Position=UDim2.new(1,xOff,0.5,-11)
    b.BackgroundColor3=bg b.BorderSizePixel=0
    b.Text=txt b.TextSize=12 b.Font=Enum.Font.GothamBold
    b.TextColor3=Color3.new(1,1,1) b.AutoButtonColor=false
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,5)
    b.MouseButton1Click:Connect(cb)
    b.MouseEnter:Connect(function()
        TweenService:Create(b,TweenInfo.new(0.1),{BackgroundTransparency=0.3}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b,TweenInfo.new(0.1),{BackgroundTransparency=0}):Play()
    end)
    return b
end

local minimized=false
mkWinBtn("—",-72,Color3.fromRGB(50,50,50),function()
    minimized=not minimized
    TweenService:Create(main,TweenInfo.new(0.25,Enum.EasingStyle.Quad),{
        Size=minimized and UDim2.new(0,700,0,46) or UDim2.new(0,700,0,560)
    }):Play()
    TweenService:Create(shadow,TweenInfo.new(0.25,Enum.EasingStyle.Quad),{
        Size=minimized and UDim2.new(0,724,0,70) or UDim2.new(0,724,0,584)
    }):Play()
end)
mkWinBtn("✕",-38,Color3.fromRGB(140,0,0),function()
    TweenService:Create(main,TweenInfo.new(0.2),{BackgroundTransparency=1}):Play()
    TweenService:Create(shadow,TweenInfo.new(0.2),{BackgroundTransparency=1}):Play()
    task.delay(0.21,function()
        main.Visible=false shadow.Visible=false
        main.BackgroundTransparency=0 shadow.BackgroundTransparency=0.5
    end)
end)

-- CONTENT AREA
local contentArea=Instance.new("Frame",main)
contentArea.Size=UDim2.new(1,-180,1,-46) contentArea.Position=UDim2.new(0,180,0,46)
contentArea.BackgroundTransparency=1 contentArea.ClipsDescendants=true

-- DRAG
do
    local drag,ds,sp=false
    local function startDrag(inp)
        if inp.UserInputType~=Enum.UserInputType.MouseButton1 then return end
        drag=true ds=inp.Position sp=main.Position
        inp.Changed:Connect(function()
            if inp.UserInputState==Enum.UserInputState.End then drag=false end
        end)
    end
    brandBG.InputBegan:Connect(startDrag)
    topBar.InputBegan:Connect(startDrag)
    local di
    local function trackM(inp)
        if inp.UserInputType==Enum.UserInputType.MouseMovement then di=inp end
    end
    brandBG.InputChanged:Connect(trackM)
    topBar.InputChanged:Connect(trackM)
    UIS.InputChanged:Connect(function(inp)
        if inp==di and drag then
            local d=inp.Position-ds
            local nx=sp.X.Offset+d.X local ny=sp.Y.Offset+d.Y
            main.Position=UDim2.new(0,nx,0,ny)
            shadow.Position=UDim2.new(0,nx-12,0,ny+2)
        end
    end)
end

-- ══════ PAGE SYSTEM ══════
local pages={} local activeTab=nil

local function newPage(name)
    local scroll=Instance.new("ScrollingFrame",contentArea)
    scroll.Size=UDim2.new(1,0,1,0) scroll.BackgroundTransparency=1
    scroll.ScrollBarThickness=3 scroll.ScrollBarImageColor3=Color3.fromRGB(140,0,0)
    scroll.BorderSizePixel=0 scroll.Visible=false scroll.CanvasSize=UDim2.new(0,0,0,0)
    local lay=Instance.new("UIListLayout",scroll)
    lay.SortOrder=Enum.SortOrder.LayoutOrder lay.Padding=UDim.new(0,5)
    local pad=Instance.new("UIPadding",scroll)
    pad.PaddingLeft=UDim.new(0,12) pad.PaddingRight=UDim.new(0,12) pad.PaddingTop=UDim.new(0,10)
    lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize=UDim2.new(0,0,0,lay.AbsoluteContentSize.Y+20)
    end)
    pages[name]=scroll return scroll
end

local tabBtns={}
local function mkTab(label,icon,pgName,order)
    local btn=Instance.new("TextButton",tabScroll)
    btn.Size=UDim2.new(1,0,0,38) btn.BackgroundColor3=Color3.fromRGB(10,10,10)
    btn.BorderSizePixel=0 btn.LayoutOrder=order btn.Text="" btn.AutoButtonColor=false
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,8)

    local indicator=Instance.new("Frame",btn)
    indicator.Size=UDim2.new(0,3,0.55,0) indicator.Position=UDim2.new(0,0,0.225,0)
    indicator.BackgroundColor3=Color3.fromRGB(200,0,0) indicator.BorderSizePixel=0
    Instance.new("UICorner",indicator).CornerRadius=UDim.new(1,0)
    indicator.Visible=false

    local ic=Instance.new("TextLabel",btn)
    ic.Size=UDim2.new(0,22,1,0) ic.Position=UDim2.new(0,14,0,0)
    ic.BackgroundTransparency=1 ic.Text=icon ic.TextSize=14
    ic.Font=Enum.Font.GothamBold ic.TextColor3=Color3.fromRGB(80,80,80)

    local txt=Instance.new("TextLabel",btn)
    txt.Size=UDim2.new(1,-42,1,0) txt.Position=UDim2.new(0,40,0,0)
    txt.BackgroundTransparency=1 txt.Text=label txt.TextSize=12
    txt.Font=Enum.Font.Gotham txt.TextColor3=Color3.fromRGB(100,100,100)
    txt.TextXAlignment=Enum.TextXAlignment.Left

    btn.MouseEnter:Connect(function()
        if activeTab==pgName then return end
        TweenService:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(16,16,16)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        if activeTab==pgName then return end
        TweenService:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(10,10,10)}):Play()
    end)

    btn.MouseButton1Click:Connect(function()
        if activeTab==pgName then return end
        if activeTab and tabBtns[activeTab] then
            local old=tabBtns[activeTab]
            TweenService:Create(old.btn,TweenInfo.new(0.15),{BackgroundColor3=Color3.fromRGB(10,10,10)}):Play()
            old.ic.TextColor3=Color3.fromRGB(80,80,80)
            old.txt.TextColor3=Color3.fromRGB(100,100,100)
            old.ind.Visible=false
            if pages[activeTab] then pages[activeTab].Visible=false end
        end
        activeTab=pgName
        TweenService:Create(btn,TweenInfo.new(0.15),{BackgroundColor3=Color3.fromRGB(20,0,0)}):Play()
        ic.TextColor3=Color3.fromRGB(220,0,0) txt.TextColor3=Color3.new(1,1,1)
        indicator.Visible=true pageTitle.Text=label
        if pages[pgName] then pages[pgName].Visible=true end
    end)
    tabBtns[pgName]={btn=btn,ic=ic,txt=txt,ind=indicator}
end

-- ══════ COMPONENTS ══════
local function Section(page,txt)
    local wrap=Instance.new("Frame",page)
    wrap.Size=UDim2.new(1,0,0,24) wrap.BackgroundTransparency=1
    local lbl=Instance.new("TextLabel",wrap)
    lbl.Size=UDim2.new(1,0,1,0) lbl.BackgroundTransparency=1
    lbl.Text="  "..txt lbl.TextSize=10 lbl.Font=Enum.Font.GothamBold
    lbl.TextColor3=Color3.fromRGB(150,0,0) lbl.TextXAlignment=Enum.TextXAlignment.Left
    local line=Instance.new("Frame",wrap)
    line.Size=UDim2.new(1,0,0,1) line.Position=UDim2.new(0,0,1,-1)
    line.BackgroundColor3=Color3.fromRGB(35,0,0) line.BorderSizePixel=0
end

local function Toggle(page,label,subtext,default,cb)
    local state=default or false
    local h=subtext and 48 or 38
    local card=Instance.new("Frame",page)
    card.Size=UDim2.new(1,0,0,h) card.BackgroundColor3=Color3.fromRGB(14,14,14)
    card.BorderSizePixel=0
    Instance.new("UICorner",card).CornerRadius=UDim.new(0,8)
    local cStroke=Instance.new("UIStroke",card)
    cStroke.Color=Color3.fromRGB(28,28,28) cStroke.Thickness=1

    local lbl=Instance.new("TextLabel",card)
    lbl.Size=UDim2.new(1,-58,0,18) lbl.Position=UDim2.new(0,12,0,subtext and 7 or 10)
    lbl.BackgroundTransparency=1 lbl.Text=label lbl.TextSize=12
    lbl.Font=Enum.Font.GothamBold lbl.TextColor3=Color3.fromRGB(215,215,215)
    lbl.TextXAlignment=Enum.TextXAlignment.Left

    if subtext then
        local sl=Instance.new("TextLabel",card)
        sl.Size=UDim2.new(1,-58,0,14) sl.Position=UDim2.new(0,12,0,27)
        sl.BackgroundTransparency=1 sl.Text=subtext sl.TextSize=9
        sl.Font=Enum.Font.Gotham sl.TextColor3=Color3.fromRGB(80,80,80)
        sl.TextXAlignment=Enum.TextXAlignment.Left
    end

    local track=Instance.new("Frame",card)
    track.Size=UDim2.new(0,42,0,22) track.Position=UDim2.new(1,-54,0.5,-11)
    track.BackgroundColor3=state and Color3.fromRGB(160,0,0) or Color3.fromRGB(32,32,32)
    track.BorderSizePixel=0
    Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)

    local knob=Instance.new("Frame",track)
    knob.Size=UDim2.new(0,16,0,16)
    knob.Position=state and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
    knob.BackgroundColor3=Color3.new(1,1,1) knob.BorderSizePixel=0
    Instance.new("UICorner",knob).CornerRadius=UDim.new(1,0)
    local kShadow=Instance.new("UIStroke",knob)
    kShadow.Color=Color3.fromRGB(0,0,0) kShadow.Thickness=1 kShadow.Transparency=0.6

    local click=Instance.new("TextButton",card)
    click.Size=UDim2.new(1,0,1,0) click.BackgroundTransparency=1 click.Text=""

    local function setState(v)
        state=v
        TweenService:Create(track,TweenInfo.new(0.18,Enum.EasingStyle.Quad),{
            BackgroundColor3=state and Color3.fromRGB(160,0,0) or Color3.fromRGB(32,32,32)
        }):Play()
        TweenService:Create(knob,TweenInfo.new(0.18,Enum.EasingStyle.Back),{
            Position=state and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
        }):Play()
        TweenService:Create(cStroke,TweenInfo.new(0.15),{
            Color=state and Color3.fromRGB(70,0,0) or Color3.fromRGB(28,28,28)
        }):Play()
        cb(state)
    end

    click.MouseButton1Click:Connect(function() setState(not state) end)
    click.MouseEnter:Connect(function()
        TweenService:Create(card,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(18,18,18)}):Play()
    end)
    click.MouseLeave:Connect(function()
        TweenService:Create(card,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(14,14,14)}):Play()
    end)
    return setState
end

local function Button(page,label,cb)
    local btn=Instance.new("TextButton",page)
    btn.Size=UDim2.new(1,0,0,36) btn.BackgroundColor3=Color3.fromRGB(120,0,0)
    btn.BorderSizePixel=0 btn.Text=label btn.TextSize=12
    btn.Font=Enum.Font.GothamBold btn.TextColor3=Color3.new(1,1,1) btn.AutoButtonColor=false
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,8)
    Instance.new("UIStroke",btn).Color=Color3.fromRGB(70,0,0)
    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn,TweenInfo.new(0.08),{BackgroundColor3=Color3.fromRGB(70,0,0)}):Play()
        task.delay(0.1,function()
            TweenService:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(120,0,0)}):Play()
        end)
        cb()
    end)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(140,0,0)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(120,0,0)}):Play()
    end)
end

local function Slider(page,label,min,max,default,cb)
    local val=default
    local wrap=Instance.new("Frame",page)
    wrap.Size=UDim2.new(1,0,0,58) wrap.BackgroundColor3=Color3.fromRGB(14,14,14)
    wrap.BorderSizePixel=0
    Instance.new("UICorner",wrap).CornerRadius=UDim.new(0,8)
    Instance.new("UIStroke",wrap).Color=Color3.fromRGB(28,28,28)
    local lbl=Instance.new("TextLabel",wrap)
    lbl.Size=UDim2.new(1,-54,0,18) lbl.Position=UDim2.new(0,12,0,8)
    lbl.BackgroundTransparency=1 lbl.Text=label lbl.TextSize=11
    lbl.Font=Enum.Font.GothamBold lbl.TextColor3=Color3.fromRGB(200,200,200)
    lbl.TextXAlignment=Enum.TextXAlignment.Left
    local valLbl=Instance.new("TextLabel",wrap)
    valLbl.Size=UDim2.new(0,46,0,18) valLbl.Position=UDim2.new(1,-54,0,8)
    valLbl.BackgroundTransparency=1 valLbl.Text=tostring(val) valLbl.TextSize=11
    valLbl.Font=Enum.Font.GothamBold valLbl.TextColor3=Color3.fromRGB(180,0,0)
    valLbl.TextXAlignment=Enum.TextXAlignment.Right
    local track=Instance.new("Frame",wrap)
    track.Size=UDim2.new(1,-24,0,6) track.Position=UDim2.new(0,12,0,38)
    track.BackgroundColor3=Color3.fromRGB(32,32,32) track.BorderSizePixel=0
    Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)
    local fill=Instance.new("Frame",track)
    fill.Size=UDim2.new((val-min)/(max-min),0,1,0)
    fill.BackgroundColor3=Color3.fromRGB(150,0,0) fill.BorderSizePixel=0
    Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
    local knob=Instance.new("TextButton",track)
    knob.Size=UDim2.new(0,14,0,14) knob.AnchorPoint=Vector2.new(0.5,0.5)
    knob.Position=UDim2.new((val-min)/(max-min),0,0.5,0)
    knob.BackgroundColor3=Color3.new(1,1,1) knob.BorderSizePixel=0 knob.Text=""
    Instance.new("UICorner",knob).CornerRadius=UDim.new(1,0)
    local sliding=false
    knob.MouseButton1Down:Connect(function() sliding=true end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then sliding=false end
    end)
    UIS.InputChanged:Connect(function(i)
        if not sliding or i.UserInputType~=Enum.UserInputType.MouseMovement then return end
        local abs=track.AbsolutePosition local sz=track.AbsoluteSize
        local rel=math.clamp((i.Position.X-abs.X)/sz.X,0,1)
        val=math.floor(min+rel*(max-min))
        valLbl.Text=tostring(val) fill.Size=UDim2.new(rel,0,1,0)
        knob.Position=UDim2.new(rel,0,0.5,0) cb(val)
    end)
end

-- ══════ BUILD PAGES ══════
local pgExclusive = newPage("Exclusive")
local pgSurvivor  = newPage("Survivor")
local pgKiller    = newPage("Killer")
local pgESP       = newPage("ESP")
local pgMisc      = newPage("Misc")
local pgConfig    = newPage("Config")

mkTab("Exclusive","⭐","Exclusive",1)
mkTab("Survivor","🧍","Survivor",2)
mkTab("Killer","⚔️","Killer",3)
mkTab("ESP","👁️","ESP",4)
mkTab("Misc","🔧","Misc",5)
mkTab("Config","⚙️","Config",6)

-- EXCLUSIVE
Section(pgExclusive,"Fake Lag & Auto")
Toggle(pgExclusive,"Fast Zigzag","For Survivor",false,function(v) S.FastZigzag=v end)
Toggle(pgExclusive,"Auto Vault",nil,false,function(v) S.AutoVault=v end)
Toggle(pgExclusive,"Auto Pallet Slide",nil,false,function(v) S.AutoPalletSlide=v end)
Toggle(pgExclusive,"Fake Lag","For Killer",false,function(v) S.FakeLag=v end)
Slider(pgExclusive,"Ping Ms",0,999,500,function(v) S.PingMs=v end)

Section(pgExclusive,"Aim Lock")
Toggle(pgExclusive,"Aim Lock (Hold Q)","Target Panel",false,function(v) S.Aimbot=v toggleAimbot(v) end)
Toggle(pgExclusive,"Silent Aim",nil,false,function(v) S.SilentAim=v end)
Toggle(pgExclusive,"Aim Lock Hidden",nil,false,function(v) S.AimLockHidden=v end)
Toggle(pgExclusive,"Aim Lock Toggle",nil,false,function(v) S.AimLockToggle=v end)
Slider(pgExclusive,"Aim Smoothness",1,20,5,function(v) S.AimSmooth=v/20 end)
Slider(pgExclusive,"Max Distance",50,1000,700,function(v) S.AimFOV=v end)

Section(pgExclusive,"Crosshair")
Toggle(pgExclusive,"Enable Crosshair",nil,false,function(v) S.Crosshair=v buildCrosshair() end)
Slider(pgExclusive,"Crosshair Size",2,20,8,function(v) S.CrossSize=v if S.Crosshair then buildCrosshair() end end)

Section(pgExclusive,"Player Emote")
Toggle(pgExclusive,"Emote Wheel GUI",nil,false,function(v) S.EmoteWheel=v end)

-- SURVIVOR
Section(pgSurvivor,"Survivor Ability")
Toggle(pgSurvivor,"God Mode (Anti Knock)",nil,false,function(v) S.GodMode=v toggleGod(v) end)
Toggle(pgSurvivor,"Dodge Slash Abys",nil,false,function(v) S.DodgeSlash=v end)
Toggle(pgSurvivor,"Unlimited Vault",nil,false,function(v) S.UnlimitedVault=v end)
Toggle(pgSurvivor,"Fast Vault","Anti Slow Vault",false,function(v) S.FastVault=v end)
Toggle(pgSurvivor,"No Fall Damage",nil,false,function(v)
    S.NoFallDmg=v
    local char=lp.Character if not char then return end
    local h=char:FindFirstChildOfClass("Humanoid") if not h then return end
    h:SetStateEnabled(Enum.HumanoidStateType.FallingDown,not v)
end)

Section(pgSurvivor,"Movement")
Toggle(pgSurvivor,"Auto Run [PC]",nil,false,function(v) S.AutoRun=v end)
Toggle(pgSurvivor,"MoonWalk [PC]",nil,false,function(v) S.MoonWalk=v end)
Toggle(pgSurvivor,"Speed Boost",nil,false,function(v) S.SpeedBoost=v applyMovement() end)
Slider(pgSurvivor,"Speed Value",16,200,50,function(v) S.SpeedVal=v if S.SpeedBoost then applyMovement() end end)
Toggle(pgSurvivor,"High Jump",nil,false,function(v) S.HighJump=v applyMovement() end)
Slider(pgSurvivor,"Jump Value",50,300,120,function(v) S.JumpVal=v if S.HighJump then applyMovement() end end)
Toggle(pgSurvivor,"Fly Mode (WASD+Space+Ctrl)",nil,false,function(v) S.Fly=v toggleFly(v) end)

-- KILLER
Section(pgKiller,"Killer Ability")
Toggle(pgKiller,"Enable Aimbot (Hold Q)",nil,false,function(v) S.KillerAimbot=v toggleAimbot(v) end)
Toggle(pgKiller,"Anti Blind (Flash)","Kebal efek silau flashlight survivor",false,function(v) S.AntiBlind=v end)
Toggle(pgKiller,"Infinity Lunge",nil,false,function(v) S.InfLunge=v end)
Toggle(pgKiller,"Aim Lock Hidden",nil,false,function(v) S.AimLockHiddenK=v end)
Toggle(pgKiller,"Aim Lock Toggle",nil,false,function(v) S.AimLockToggle=v end)
Toggle(pgKiller,"Auto Stalk Myers",nil,false,function(v) S.AutoStalk=v end)
Toggle(pgKiller,"Cure Silent Aim",nil,false,function(v) S.CureSilentAim=v end)
Toggle(pgKiller,"Third Person (Killer)",nil,false,function(v)
    S.ThirdPerson=v
    cam.CameraType=v and Enum.CameraType.Follow or Enum.CameraType.Custom
end)
Slider(pgKiller,"Aimbot Smoothness",1,20,5,function(v) S.AimSmooth=v/20 end)
Slider(pgKiller,"Melee Lock Distance",1,30,12,function(v) S.MeleeLockDist=v end)

Section(pgKiller,"Butcher Silent Aim")
Toggle(pgKiller,"Silent Aim Butcher",nil,false,function(v) S.SilentAimButcher=v end)
Toggle(pgKiller,"Show Laser",nil,false,function(v) S.ShowLaser=v end)
Slider(pgKiller,"Max Range",10,100,45,function(v) S.MaxRange=v end)
Slider(pgKiller,"Chain Speed",50,300,140,function(v) S.ChainSpeed=v end)
Slider(pgKiller,"Predict",0,2,0.6,function(v) S.Predict=v end)

Section(pgKiller,"Veil Spear Silent Aim")
Toggle(pgKiller,"Silent Veil OP","Only Under 230m",false,function(v) S.SilentVeilOP=v end)
Toggle(pgKiller,"Show Tracer/Laser",nil,false,function(v) S.ShowTracerVeil=v end)
Toggle(pgKiller,"Show FOV",nil,false,function(v) S.ShowFOVVeil=v end)
Toggle(pgKiller,"Veil Line","For Killer",false,function(v) S.VeilLine=v end)
Slider(pgKiller,"FOV Radius",50,600,400,function(v) S.FOVRadius=v end)
Slider(pgKiller,"Max Distance Veil",50,300,150,function(v) S.MaxDistVeil=v end)

Section(pgKiller,"Fast Pallet & Vault")
Toggle(pgKiller,"Fast Vault (Killer)",nil,false,function(v) S.FastVaultKiller=v end)
Toggle(pgKiller,"Fast Break Pallet",nil,false,function(v) S.FastBreakPallet=v end)
Slider(pgKiller,"Vault Speed",1,5,2.5,function(v) S.VaultSpeed=v end)
Slider(pgKiller,"Speed Break",1,5,2,function(v) S.SpeedBreakVal=v end)

-- ESP
Section(pgESP,"ESP Players")
Toggle(pgESP,"Enable ESP",nil,false,function(v) S.ESP=v toggleESP(v) end)
Toggle(pgESP,"ESP Survivor",nil,false,function(v) S.ESPSurv=v end)
Toggle(pgESP,"ESP Killer",nil,false,function(v) S.ESPKill=v end)
Toggle(pgESP,"ESP Bot / NPC",nil,false,function(v) S.ESPBot=v end)
Toggle(pgESP,"Mode Outline",nil,false,function(v) S.ModeOutline=v end)
Toggle(pgESP,"Show Hook Count",nil,false,function(v) S.ShowHookCount=v end)
Toggle(pgESP,"ESP Name",nil,true,function(v) S.ESPName=v end)
Toggle(pgESP,"ESP Distance",nil,false,function(v) S.ESPDist=v end)
Toggle(pgESP,"ESP Health State",nil,true,function(v) S.ESPHP=v end)
Toggle(pgESP,"ESP Zombie/Scp",nil,false,function(v) S.ESPZombie=v end)
Toggle(pgESP,"ESP Item Icon",nil,false,function(v) S.ESPItem=v end)
Toggle(pgESP,"Killer Warn",nil,false,function(v) S.KillerWarn=v end)

Section(pgESP,"ESP Maps")
Toggle(pgESP,"Generator",nil,false,function(v) S.ESPGen=v end)
Toggle(pgESP,"Gen Name & Progress",nil,false,function(v) S.ESPGenName=v end)
Toggle(pgESP,"Pallet",nil,false,function(v) S.ESPPallet=v end)
Toggle(pgESP,"Window / Vault",nil,false,function(v) S.ESPVault=v end)
Toggle(pgESP,"Hook",nil,false,function(v) S.ESPHookObj=v end)
Toggle(pgESP,"Exit Gate",nil,false,function(v) S.ESPExit=v end)

Section(pgESP,"Info Player")
Toggle(pgESP,"FPS + Ping",nil,false,function(v)
    S.FPSDisplay=v
    local old=GUI_PARENT:FindFirstChild("FPS_UI") if old then old:Destroy() end
    if not v then return end
    local sg=Instance.new("ScreenGui",GUI_PARENT) sg.Name="FPS_UI" sg.ResetOnSpawn=false
    local card=Instance.new("Frame",sg)
    card.Size=UDim2.new(0,130,0,20) card.Position=UDim2.new(0,6,0,6)
    card.BackgroundColor3=Color3.fromRGB(0,0,0) card.BackgroundTransparency=0.4
    card.BorderSizePixel=0
    Instance.new("UICorner",card).CornerRadius=UDim.new(0,5)
    local lbl=Instance.new("TextLabel",card)
    lbl.Size=UDim2.new(1,0,1,0) lbl.BackgroundTransparency=1
    lbl.TextColor3=Color3.fromRGB(220,0,0) lbl.TextSize=10
    lbl.Font=Enum.Font.GothamBold lbl.Text="FPS: -- | Ping: --ms"
    local last=tick()
    RunService.RenderStepped:Connect(function()
        if not S.FPSDisplay then return end
        local now=tick()
        local fps=math.min(math.floor(1/(now-last+0.0001)),999)
        last=now
        local ping=math.floor(lp:GetNetworkPing()*1000)
        lbl.Text="FPS: "..fps.." | Ping: "..ping.."ms"
    end)
end)
Toggle(pgESP,"Next Killer Info",nil,false,function(v) S.NextKiller=v end)
Toggle(pgESP,"Next Map Info",nil,false,function(v) S.NextMap=v end)
Toggle(pgESP,"Stun Indicator",nil,false,function(v) S.StunIndicator=v end)
Toggle(pgESP,"Show Killer Perks",nil,false,function(v) S.ShowKillerPerks=v end)
Toggle(pgESP,"Killer Tracker UI",nil,false,function(v) S.KillerTracker=v end)
Toggle(pgESP,"Veil Line","For Survivor",false,function(v) S.VeilLineSurv=v end)

Section(pgESP,"World Effects")
Toggle(pgESP,"Full Bright",nil,false,function(v) S.FullBright=v setFullBright(v) end)
Toggle(pgESP,"No Fog",nil,false,function(v) S.NoFog=v setNoFog(v) end)
Toggle(pgESP,"No Shadow",nil,false,function(v) S.NoShadow=v setNoShadow(v) end)
Toggle(pgESP,"Low Grafik",nil,false,function(v) S.LowGrafik=v setLowGrafik(v) end)
Toggle(pgESP,"Clean Sky",nil,false,function(v) S.CleanSky=v setCleanSky(v) end)
Slider(pgESP,"Time of Day",0,24,14,function(v) Lighting.ClockTime=v end)

-- MISC
Section(pgMisc,"Camera Settings")
Toggle(pgMisc,"Max Zoom","Pinch atau Cubit",false,function(v)
    lp.CameraMaxZoomDistance=v and 500 or 12.5
end)
Toggle(pgMisc,"Killer Radar",nil,false,function(v) S.KillerRadar=v end)
Toggle(pgMisc,"Camera FOV",nil,false,function(v) S.CustomFOV=v end)
Toggle(pgMisc,"Stretched Camera",nil,false,function(v) cam.FieldOfView=v and 110 or 70 end)
Toggle(pgMisc,"DBD Camera",nil,false,function(v) S.DBDCam=v end)
Slider(pgMisc,"DBD Camera Distance",1,10,3,function(v) S.DBDCamDist=v end)
Slider(pgMisc,"FOV Value",50,120,70,function(v) cam.FieldOfView=v end)
Slider(pgMisc,"Custom Stretched",1,3,1,function(v) S.CustomStretched=v end)

Section(pgMisc,"Fake Perks")
Toggle(pgMisc,"Fake Quick Recovery",nil,false,function(v) S.FakeQuickRecovery=v end)
Toggle(pgMisc,"Fake Perfect Landing",nil,false,function(v) S.FakePerfectLanding=v end)
Toggle(pgMisc,"Fake Flowstate",nil,false,function(v) S.FakeFlowstate=v end)
Toggle(pgMisc,"Fake Brutal Strength","Gene Pallet For Killer",false,function(v) S.FakeBrutalStrength=v end)
Slider(pgMisc,"Perks Cooldown (detik)",1,60,10,function(v) S.PerksCooldown=v end)

-- CONFIG
Section(pgConfig,"Config Manager")
Button(pgConfig,"Save Config (Console)",function()
    print("╔══ SouthMenu VD — Config ══╗")
    for k,v in pairs(S) do
        if type(v)=="boolean" then print("  "..k.."="..tostring(v)) end
    end
    print("╚═══════════════════════════╝")
end)
Button(pgConfig,"Reset Semua Toggle",function()
    for k,v in pairs(S) do if type(v)=="boolean" then S[k]=false end end
    toggleESP(false) toggleAimbot(false) toggleGod(false)
    setFullBright(false) setNoFog(false) setNoShadow(false)
    setLowGrafik(false) toggleFly(false)
    print("[SouthMenu VD] Reset done.")
end)
Button(pgConfig,"Rejoin Server",function()
    game:GetService("TeleportService"):Teleport(game.PlaceId,lp)
end)
Button(pgConfig,"Reset Karakter",function()
    local h=getHum(lp) if h then h.Health=0 end
end)

Section(pgConfig,"Troll Players")
Toggle(pgConfig,"Tools Jerk",nil,false,function(v) S.ToolsJerk=v end)
Toggle(pgConfig,"Copy Avatar GUI",nil,false,function(v) S.CopyAvatar=v end)
Toggle(pgConfig,"Apply Korless",nil,false,function(v) S.ApplyKorless=v end)
Toggle(pgConfig,"Hide Name",nil,false,function(v) S.HideName=v setHideName(v) end)
Toggle(pgConfig,"Enable Speed Boost",nil,false,function(v)
    S.TrollSpeed=v
    local h=getHum(lp) if h then h.WalkSpeed=v and S.TrollSpeedVal or 16 end
end)
Slider(pgConfig,"Speed Boost Value",1,200,1,function(v)
    S.TrollSpeedVal=v
    if S.TrollSpeed then local h=getHum(lp) if h then h.WalkSpeed=v end end
end)

-- ══════ DEFAULT + INSERT ══════
task.wait(0.05)
tabBtns["Exclusive"].btn.MouseButton1Click:Fire()

UIS.InputBegan:Connect(function(i,gp)
    if gp then return end
    if i.KeyCode==Enum.KeyCode.Insert then
        main.Visible=not main.Visible
        shadow.Visible=main.Visible
        if main.Visible then
            TweenService:Create(main,TweenInfo.new(0.2,Enum.EasingStyle.Back),{
                Size=minimized and UDim2.new(0,700,0,46) or UDim2.new(0,700,0,560)
            }):Play()
        end
    end
end)

print("[SouthMenu VD] 🦈 v3.0 — INSERT toggle | by Otniel")
