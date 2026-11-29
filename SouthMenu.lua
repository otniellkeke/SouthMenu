-- ╔══════════════════════════════════════════╗
-- ║   SouthMenu VD | Full Release Build      ║
-- ║   Owner: Otniel | Game: Violence District ║
-- ║   Toggle UI: INSERT                      ║
-- ╚══════════════════════════════════════════╝

local Players       = game:GetService("Players")
local TweenService  = game:GetService("TweenService")
local UIS           = game:GetService("UserInputService")
local RunService    = game:GetService("RunService")
local Lighting      = game:GetService("Lighting")
local lp            = Players.LocalPlayer
local cam           = workspace.CurrentCamera

-- CLEANUP
for _,n in ipairs({"SouthMenu_VD","VD_ESP","VD_Cross"}) do
    local f = (game.CoreGui:FindFirstChild(n) or lp.PlayerGui:FindFirstChild(n))
    if f then f:Destroy() end
end

local GUI_PARENT = (pcall(function() return game.CoreGui.Name end)) and game.CoreGui or lp.PlayerGui

-- ══════════════════════════════════════════
-- STATE
-- ══════════════════════════════════════════
local S = {
    -- combat
    Aimbot=false, AimPart="HumanoidRootPart", AimFOV=250, AimSmooth=0.5,
    SilentAim=false, AimConn=nil,
    -- survivor
    GodMode=false, GodConn=nil,
    NoFallDmg=false,
    FastVault=false, UnlimitedVault=false, DodgeSlash=false,
    AutoVault=false, AutoPalletSlide=false,
    FastZigzag=false, FakeLag=false,
    -- killer
    KillerAimbot=false, AntiBind=false, InfLunge=false,
    FastVaultKiller=false, FastBreakPallet=false,
    -- esp
    ESP=false, ESPSurv=false, ESPKill=false,
    ESPName=true, ESPHP=true, ESPDist=false,
    ESPBox=false, ESPConn=nil,
    -- world
    FullBright=false, NoFog=false, NoShadow=false,
    LowGrafik=false, CleanSky=false,
    -- movement
    SpeedBoost=false, SpeedVal=50,
    HighJump=false, JumpVal=120,
    Fly=false, FlyConn=nil,
    -- misc
    HideName=false, Crosshair=false,
    CrossColor=Color3.fromRGB(255,0,0), CrossSize=8,
}

-- ══════════════════════════════════════════
-- UTIL
-- ══════════════════════════════════════════
local function getHRP(p) local c=p.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum(p) local c=p.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function isAlive(p)
    if p==lp then return false end
    local h=getHum(p) return h and h.Health>0
end
local function lerp(a,b,t) return a+(b-a)*t end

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

-- ══════════════════════════════════════════
-- FEATURES
-- ══════════════════════════════════════════

-- AIMBOT
local function toggleAimbot(on)
    if S.AimConn then S.AimConn:Disconnect() S.AimConn=nil end
    if not on then return end
    S.AimConn=RunService.RenderStepped:Connect(function()
        if not UIS:IsKeyDown(Enum.KeyCode.Q) then return end
        local t=getClosest() if not t then return end
        local hrp=getHRP(t) if not hrp then return end
        local part=t.Character and t.Character:FindFirstChild(S.AimPart) or hrp
        local goal=CFrame.new(cam.CFrame.Position, part.Position)
        cam.CFrame=cam.CFrame:Lerp(goal, S.AimSmooth)
    end)
end

-- GOD MODE
local function toggleGod(on)
    if S.GodConn then S.GodConn:Disconnect() S.GodConn=nil end
    if not on then return end
    S.GodConn=RunService.Heartbeat:Connect(function()
        local h=getHum(lp) if not h then return end
        if h.Health<h.MaxHealth then
            pcall(function() h.Health=h.MaxHealth end)
        end
    end)
end

-- NO FALL DAMAGE
local function applyNoFall(char)
    local h=char:WaitForChild("Humanoid",5) if not h then return end
    h:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)
    h.FallingDown:Connect(function()
        h:ChangeState(Enum.HumanoidStateType.GettingUp)
    end)
end
lp.CharacterAdded:Connect(function(c)
    if S.NoFallDmg then applyNoFall(c) end
    local h=c:WaitForChild("Humanoid",5) if not h then return end
    if S.SpeedBoost then h.WalkSpeed=S.SpeedVal end
    if S.HighJump   then h.JumpPower=S.JumpVal end
end)
if lp.Character then
    if S.NoFallDmg then applyNoFall(lp.Character) end
end

-- SPEED & JUMP
local function applyMovement()
    local h=getHum(lp) if not h then return end
    h.WalkSpeed=S.SpeedBoost and S.SpeedVal or 16
    h.JumpPower=S.HighJump and S.JumpVal or 50
end

-- FLY
local function toggleFly(on)
    if S.FlyConn then S.FlyConn:Disconnect() S.FlyConn=nil end
    local char=lp.Character if not char then return end
    local hrp=char:FindFirstChild("HumanoidRootPart") if not hrp then return end
    local h=getHum(lp)
    for _,n in ipairs({"FlyBG","FlyBV"}) do
        local o=hrp:FindFirstChild(n) if o then o:Destroy() end
    end
    if not on then
        if h then h.PlatformStand=false end return
    end
    if h then h.PlatformStand=true end
    local bg=Instance.new("BodyGyro",hrp) bg.Name="FlyBG"
    bg.MaxTorque=Vector3.new(1e9,1e9,1e9) bg.D=100
    local bv=Instance.new("BodyVelocity",hrp) bv.Name="FlyBV"
    bv.Velocity=Vector3.zero bv.MaxForce=Vector3.new(1e9,1e9,1e9)
    S.FlyConn=RunService.RenderStepped:Connect(function()
        if not S.Fly then
            pcall(function() bg:Destroy() bv:Destroy() end)
            if h then h.PlatformStand=false end
            S.FlyConn:Disconnect() S.FlyConn=nil return
        end
        local spd=60
        local dir=Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir+=cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir-=cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir-=cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir+=cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir+=Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir-=Vector3.new(0,1,0) end
        bv.Velocity=dir.Magnitude>0 and dir.Unit*spd or Vector3.zero
        bg.CFrame=cam.CFrame
    end)
end

-- FULLBRIGHT
local origFog,origBright,origShadow=Lighting.FogEnd,Lighting.Brightness,Lighting.GlobalShadows
local function setFullBright(on)
    Lighting.Brightness=on and 10 or origBright
    Lighting.FogEnd=on and 1e6 or origFog
    Lighting.GlobalShadows=on and false or origShadow
    Lighting.ClockTime=on and 14 or Lighting.ClockTime
end
local function setNoFog(on)
    Lighting.FogEnd=on and 1e6 or origFog
    Lighting.FogStart=on and 1e6 or 0
end
local function setNoShadow(on)
    Lighting.GlobalShadows=not on
end
local function setLowGrafik(on)
    pcall(function() settings().Rendering.QualityLevel=on and 1 or 10 end)
    for _,v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled=not on
        end
    end
end
local function setCleanSky(on)
    local sky=Lighting:FindFirstChildOfClass("Sky")
    if sky then sky.Parent=on and game:GetService("ReplicatedStorage") or Lighting end
end

-- HIDE NAME
local function setHideName(on)
    local char=lp.Character if not char then return end
    local head=char:FindFirstChild("Head") if not head then return end
    for _,v in ipairs(head:GetChildren()) do
        if v:IsA("BillboardGui") then v.Enabled=not on end
    end
end

-- CROSSHAIR
local function buildCrosshair()
    local old=GUI_PARENT:FindFirstChild("VD_Cross")
    if old then old:Destroy() end
    if not S.Crosshair then return end
    local sg=Instance.new("ScreenGui",GUI_PARENT)
    sg.Name="VD_Cross" sg.ResetOnSpawn=false
    local dot=Instance.new("Frame",sg)
    dot.AnchorPoint=Vector2.new(0.5,0.5)
    dot.Position=UDim2.new(0.5,0,0.5,0)
    dot.Size=UDim2.new(0,S.CrossSize,0,S.CrossSize)
    dot.BackgroundColor3=S.CrossColor
    dot.BorderSizePixel=0
    Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
    -- crosslines
    for _,axis in ipairs({"H","V"}) do
        local line=Instance.new("Frame",sg)
        line.AnchorPoint=Vector2.new(0.5,0.5)
        line.Position=UDim2.new(0.5,0,0.5,0)
        line.BackgroundColor3=S.CrossColor
        line.BorderSizePixel=0
        line.Size=axis=="H" and UDim2.new(0,20,0,2) or UDim2.new(0,2,0,20)
    end
end

-- ══════════════════════════════════════════
-- ESP SYSTEM (proper box + name + hp + dist)
-- ══════════════════════════════════════════
local espFolder=Instance.new("Folder",GUI_PARENT) espFolder.Name="VD_ESP"

local function getRoleColor(p)
    -- coba detect survivor/killer dari team atau karakter tag
    local char=p.Character
    if not char then return Color3.fromRGB(100,200,255) end
    -- default survivor = biru, killer = merah
    return Color3.fromRGB(100,200,255)
end

local function buildESP(p)
    if p==lp then return end
    local existing=espFolder:FindFirstChild("ESP_"..p.Name)
    if existing then existing:Destroy() end

    local bb=Instance.new("BillboardGui",espFolder)
    bb.Name="ESP_"..p.Name
    bb.AlwaysOnTop=true
    bb.Size=UDim2.new(0,120,0,60)
    bb.StudsOffset=Vector3.new(0,3,0)
    bb.ResetOnSpawn=false

    -- background box
    local box=Instance.new("Frame",bb)
    box.Size=UDim2.new(1,0,1,0)
    box.BackgroundColor3=Color3.fromRGB(0,0,0)
    box.BackgroundTransparency=0.5
    box.BorderSizePixel=0
    Instance.new("UICorner",box).CornerRadius=UDim.new(0,4)
    local boxStroke=Instance.new("UIStroke",box)
    boxStroke.Color=getRoleColor(p)
    boxStroke.Thickness=1

    -- name
    local nameLbl=Instance.new("TextLabel",box)
    nameLbl.Name="NameLbl"
    nameLbl.Size=UDim2.new(1,0,0,20)
    nameLbl.Position=UDim2.new(0,0,0,0)
    nameLbl.BackgroundTransparency=1
    nameLbl.Text=p.Name
    nameLbl.TextSize=12
    nameLbl.Font=Enum.Font.GothamBold
    nameLbl.TextColor3=Color3.fromRGB(255,255,255)
    nameLbl.TextStrokeTransparency=0

    -- hp bar background
    local hpBG=Instance.new("Frame",box)
    hpBG.Size=UDim2.new(1,-4,0,5)
    hpBG.Position=UDim2.new(0,2,0,22)
    hpBG.BackgroundColor3=Color3.fromRGB(50,50,50)
    hpBG.BorderSizePixel=0
    Instance.new("UICorner",hpBG).CornerRadius=UDim.new(1,0)

    local hpFill=Instance.new("Frame",hpBG)
    hpFill.Name="HpFill"
    hpFill.Size=UDim2.new(1,0,1,0)
    hpFill.BackgroundColor3=Color3.fromRGB(80,255,80)
    hpFill.BorderSizePixel=0
    Instance.new("UICorner",hpFill).CornerRadius=UDim.new(1,0)

    -- hp text
    local hpLbl=Instance.new("TextLabel",box)
    hpLbl.Name="HpLbl"
    hpLbl.Size=UDim2.new(1,0,0,14)
    hpLbl.Position=UDim2.new(0,0,0,30)
    hpLbl.BackgroundTransparency=1
    hpLbl.Text="HP: ?"
    hpLbl.TextSize=10
    hpLbl.Font=Enum.Font.Gotham
    hpLbl.TextColor3=Color3.fromRGB(80,255,80)
    hpLbl.TextStrokeTransparency=0

    -- distance
    local distLbl=Instance.new("TextLabel",box)
    distLbl.Name="DistLbl"
    distLbl.Size=UDim2.new(1,0,0,12)
    distLbl.Position=UDim2.new(0,0,0,46)
    distLbl.BackgroundTransparency=1
    distLbl.Text=""
    distLbl.TextSize=9
    distLbl.Font=Enum.Font.Gotham
    distLbl.TextColor3=Color3.fromRGB(180,180,180)
    distLbl.TextStrokeTransparency=0

    local function refresh()
        local c=p.Character
        if not c then bb.Enabled=false return end
        local hrp=c:FindFirstChild("HumanoidRootPart")
        local h=c:FindFirstChildOfClass("Humanoid")
        if hrp then
            bb.Adornee=hrp
            bb.Enabled=true
            -- distance
            local myHRP=getHRP(lp)
            if myHRP and S.ESPDist then
                local d=math.floor((hrp.Position-myHRP.Position).Magnitude)
                distLbl.Text=d.."m"
            else
                distLbl.Text=""
            end
        end
        if h then
            local pct=math.clamp(h.Health/h.MaxHealth,0,1)
            hpFill.Size=UDim2.new(pct,0,1,0)
            local r=lerp(255,80,pct) local g=lerp(80,255,pct)
            hpFill.BackgroundColor3=Color3.fromRGB(r,g,80)
            if S.ESPHP then
                hpLbl.Text="HP: "..math.floor(h.Health).."/"..math.floor(h.MaxHealth)
            else
                hpLbl.Text=""
            end
        end
        nameLbl.Text=S.ESPName and p.Name or ""
        nameLbl.Visible=S.ESPName
        hpBG.Visible=S.ESPBox or S.ESPName
    end

    -- update tiap 0.1s biar ringan
    local updateConn
    updateConn=RunService.Heartbeat:Connect(function()
        if not espFolder or not espFolder.Parent then
            updateConn:Disconnect() return
        end
        refresh()
    end)

    p.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        local h=char:WaitForChild("Humanoid",5)
        if h then h:GetPropertyChangedSignal("Health"):Connect(refresh) end
        refresh()
    end)

    if p.Character then
        local h=getHum(p)
        if h then h:GetPropertyChangedSignal("Health"):Connect(refresh) end
        refresh()
    end
end

local espPlayerConn
local function toggleESP(on)
    espFolder:ClearAllChildren()
    if espPlayerConn then espPlayerConn:Disconnect() espPlayerConn=nil end
    if not on then return end
    for _,p in ipairs(Players:GetPlayers()) do buildESP(p) end
    espPlayerConn=Players.PlayerAdded:Connect(buildESP)
    Players.PlayerRemoving:Connect(function(p)
        local b=espFolder:FindFirstChild("ESP_"..p.Name)
        if b then b:Destroy() end
    end)
end

-- ══════════════════════════════════════════
-- UI
-- ══════════════════════════════════════════
local gui=Instance.new("ScreenGui",GUI_PARENT)
gui.Name="SouthMenu_VD"
gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.DisplayOrder=999

-- MAIN WINDOW
local main=Instance.new("Frame",gui)
main.Size=UDim2.new(0,700,0,560)
main.Position=UDim2.new(0.5,-350,0.5,-280)
main.BackgroundColor3=Color3.fromRGB(8,8,8)
main.BorderSizePixel=0
main.ClipsDescendants=true
Instance.new("UICorner",main).CornerRadius=UDim.new(0,12)
local mainStroke=Instance.new("UIStroke",main)
mainStroke.Color=Color3.fromRGB(160,0,0)
mainStroke.Thickness=1.5

-- SIDEBAR
local sidebar=Instance.new("Frame",main)
sidebar.Size=UDim2.new(0,170,1,0)
sidebar.BackgroundColor3=Color3.fromRGB(12,12,12)
sidebar.BorderSizePixel=0

-- sidebar top brand
local brand=Instance.new("Frame",sidebar)
brand.Size=UDim2.new(1,0,0,70)
brand.BackgroundColor3=Color3.fromRGB(120,0,0)
brand.BorderSizePixel=0

-- gradient di brand
local grad=Instance.new("UIGradient",brand)
grad.Color=ColorSequence.new{
    ColorSequenceKeypoint.new(0,Color3.fromRGB(160,0,0)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(80,0,0))
}
grad.Rotation=90

local shk=Instance.new("TextLabel",brand)
shk.Size=UDim2.new(0,40,0,40) shk.Position=UDim2.new(0,10,0,8)
shk.BackgroundTransparency=1 shk.Text="🦈"
shk.TextSize=28 shk.Font=Enum.Font.GothamBold
shk.TextColor3=Color3.new(1,1,1)

local ttl=Instance.new("TextLabel",brand)
ttl.Size=UDim2.new(1,-54,0,22) ttl.Position=UDim2.new(0,52,0,10)
ttl.BackgroundTransparency=1 ttl.Text="SouthMenu"
ttl.TextSize=15 ttl.Font=Enum.Font.GothamBold
ttl.TextColor3=Color3.new(1,1,1)
ttl.TextXAlignment=Enum.TextXAlignment.Left

local sttl=Instance.new("TextLabel",brand)
sttl.Size=UDim2.new(1,-54,0,14) sttl.Position=UDim2.new(0,52,0,34)
sttl.BackgroundTransparency=1 sttl.Text="Violence District"
sttl.TextSize=10 sttl.Font=Enum.Font.Gotham
sttl.TextColor3=Color3.fromRGB(220,220,220)
sttl.TextXAlignment=Enum.TextXAlignment.Left

local ver=Instance.new("TextLabel",brand)
ver.Size=UDim2.new(1,0,0,12) ver.Position=UDim2.new(0,0,0,56)
ver.BackgroundTransparency=1 ver.Text="by Otniel  •  v2.0"
ver.TextSize=9 ver.Font=Enum.Font.Gotham
ver.TextColor3=Color3.fromRGB(160,160,160)

-- sidebar tabs container
local tabList=Instance.new("Frame",sidebar)
tabList.Size=UDim2.new(1,0,1,-70)
tabList.Position=UDim2.new(0,0,0,70)
tabList.BackgroundTransparency=1
local tLayout=Instance.new("UIListLayout",tabList)
tLayout.SortOrder=Enum.SortOrder.LayoutOrder
tLayout.Padding=UDim.new(0,2)
Instance.new("UIPadding",tabList).PaddingTop=UDim.new(0,8)

-- sidebar divider
local sdiv=Instance.new("Frame",main)
sdiv.Size=UDim2.new(0,1,1,0)
sdiv.Position=UDim2.new(0,170,0,0)
sdiv.BackgroundColor3=Color3.fromRGB(40,0,0)
sdiv.BorderSizePixel=0

-- CONTENT FRAME
local contentFrame=Instance.new("Frame",main)
contentFrame.Size=UDim2.new(1,-170,1,-44)
contentFrame.Position=UDim2.new(0,170,0,44)
contentFrame.BackgroundTransparency=1
contentFrame.ClipsDescendants=true

-- TOP BAR (title + buttons)
local topBar=Instance.new("Frame",main)
topBar.Size=UDim2.new(1,-170,0,44)
topBar.Position=UDim2.new(0,170,0,0)
topBar.BackgroundColor3=Color3.fromRGB(14,14,14)
topBar.BorderSizePixel=0

-- separator line
local sep=Instance.new("Frame",topBar)
sep.Size=UDim2.new(1,0,0,1)
sep.Position=UDim2.new(0,0,1,-1)
sep.BackgroundColor3=Color3.fromRGB(40,0,0)
sep.BorderSizePixel=0

local pageTitle=Instance.new("TextLabel",topBar)
pageTitle.Size=UDim2.new(1,-90,1,0)
pageTitle.Position=UDim2.new(0,14,0,0)
pageTitle.BackgroundTransparency=1
pageTitle.Text="Exclusive"
pageTitle.TextSize=14
pageTitle.Font=Enum.Font.GothamBold
pageTitle.TextColor3=Color3.fromRGB(220,220,220)
pageTitle.TextXAlignment=Enum.TextXAlignment.Left

-- topbar buttons
local function mkTopBtn(txt,x,bg,cb)
    local b=Instance.new("TextButton",topBar)
    b.Size=UDim2.new(0,30,0,24)
    b.Position=UDim2.new(1,x,0.5,-12)
    b.BackgroundColor3=bg b.BorderSizePixel=0
    b.Text=txt b.TextSize=13 b.Font=Enum.Font.GothamBold
    b.TextColor3=Color3.new(1,1,1)
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,5)
    b.MouseButton1Click:Connect(cb)
    return b
end

local minimized=false
mkTopBtn("—",-74,Color3.fromRGB(50,50,50),function()
    minimized=not minimized
    TweenService:Create(main,TweenInfo.new(0.25,Enum.EasingStyle.Quad),{
        Size=minimized and UDim2.new(0,700,0,44) or UDim2.new(0,700,0,560)
    }):Play()
end)
mkTopBtn("✕",-38,Color3.fromRGB(140,0,0),function()
    TweenService:Create(main,TweenInfo.new(0.2),{
        Position=UDim2.new(main.Position.X.Scale,main.Position.X.Offset,
                           main.Position.Y.Scale,main.Position.Y.Offset-10),
        BackgroundTransparency=1
    }):Play()
    task.delay(0.21,function() main.Visible=false
        main.BackgroundTransparency=0
    end)
end)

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
    brand.InputBegan:Connect(startDrag)
    topBar.InputBegan:Connect(startDrag)
    local di
    local function trackMouse(inp)
        if inp.UserInputType==Enum.UserInputType.MouseMovement then di=inp end
    end
    brand.InputChanged:Connect(trackMouse)
    topBar.InputChanged:Connect(trackMouse)
    UIS.InputChanged:Connect(function(inp)
        if inp==di and drag then
            local d=inp.Position-ds
            main.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
        end
    end)
end

-- ══════════════════════════════════════════
-- PAGE SYSTEM
-- ══════════════════════════════════════════
local pages={}
local activeTab=nil

local function newPage(name)
    local scroll=Instance.new("ScrollingFrame",contentFrame)
    scroll.Size=UDim2.new(1,0,1,0)
    scroll.BackgroundTransparency=1
    scroll.ScrollBarThickness=3
    scroll.ScrollBarImageColor3=Color3.fromRGB(150,0,0)
    scroll.BorderSizePixel=0
    scroll.Visible=false
    scroll.CanvasSize=UDim2.new(0,0,0,0)
    local lay=Instance.new("UIListLayout",scroll)
    lay.SortOrder=Enum.SortOrder.LayoutOrder
    lay.Padding=UDim.new(0,5)
    local pad=Instance.new("UIPadding",scroll)
    pad.PaddingLeft=UDim.new(0,12)
    pad.PaddingRight=UDim.new(0,12)
    pad.PaddingTop=UDim.new(0,10)
    lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize=UDim2.new(0,0,0,lay.AbsoluteContentSize.Y+20)
    end)
    pages[name]=scroll
    return scroll
end

local tabBtns={}
local function mkTab(label,icon,pgName,order)
    local btn=Instance.new("TextButton",tabList)
    btn.Size=UDim2.new(1,-8,0,40)
    btn.Position=UDim2.new(0,4,0,0)
    btn.BackgroundColor3=Color3.fromRGB(12,12,12)
    btn.BorderSizePixel=0
    btn.LayoutOrder=order
    btn.Text="" btn.AutoButtonColor=false
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,8)

    local indicator=Instance.new("Frame",btn)
    indicator.Size=UDim2.new(0,3,0.6,0)
    indicator.Position=UDim2.new(0,0,0.2,0)
    indicator.BackgroundColor3=Color3.fromRGB(150,0,0)
    indicator.BorderSizePixel=0
    Instance.new("UICorner",indicator).CornerRadius=UDim.new(1,0)
    indicator.Visible=false

    local ic=Instance.new("TextLabel",btn)
    ic.Size=UDim2.new(0,24,1,0) ic.Position=UDim2.new(0,14,0,0)
    ic.BackgroundTransparency=1 ic.Text=icon
    ic.TextSize=15 ic.Font=Enum.Font.GothamBold
    ic.TextColor3=Color3.fromRGB(120,120,120)

    local txt=Instance.new("TextLabel",btn)
    txt.Size=UDim2.new(1,-44,1,0) txt.Position=UDim2.new(0,42,0,0)
    txt.BackgroundTransparency=1 txt.Text=label
    txt.TextSize=12 txt.Font=Enum.Font.Gotham
    txt.TextColor3=Color3.fromRGB(140,140,140)
    txt.TextXAlignment=Enum.TextXAlignment.Left

    btn.MouseButton1Click:Connect(function()
        if activeTab==pgName then return end
        -- deactivate old
        if activeTab and tabBtns[activeTab] then
            local old=tabBtns[activeTab]
            TweenService:Create(old.btn,TweenInfo.new(0.15),{
                BackgroundColor3=Color3.fromRGB(12,12,12)
            }):Play()
            old.ic.TextColor3=Color3.fromRGB(120,120,120)
            old.txt.TextColor3=Color3.fromRGB(140,140,140)
            old.ind.Visible=false
            if pages[activeTab] then pages[activeTab].Visible=false end
        end
        -- activate new
        activeTab=pgName
        TweenService:Create(btn,TweenInfo.new(0.15),{
            BackgroundColor3=Color3.fromRGB(22,22,22)
        }):Play()
        ic.TextColor3=Color3.fromRGB(220,0,0)
        txt.TextColor3=Color3.new(1,1,1)
        indicator.Visible=true
        pageTitle.Text=label
        if pages[pgName] then pages[pgName].Visible=true end
    end)
    tabBtns[pgName]={btn=btn,ic=ic,txt=txt,ind=indicator}
end

-- ══════════════════════════════════════════
-- UI COMPONENTS
-- ══════════════════════════════════════════

local function Section(page,txt)
    local wrap=Instance.new("Frame",page)
    wrap.Size=UDim2.new(1,0,0,26) wrap.BackgroundTransparency=1
    local line1=Instance.new("Frame",wrap)
    line1.Size=UDim2.new(0,8,0,1) line1.Position=UDim2.new(0,0,0.5,0)
    line1.BackgroundColor3=Color3.fromRGB(150,0,0) line1.BorderSizePixel=0
    local lbl=Instance.new("TextLabel",wrap)
    lbl.Size=UDim2.new(1,-20,1,0) lbl.Position=UDim2.new(0,12,0,0)
    lbl.BackgroundTransparency=1 lbl.Text=txt
    lbl.TextSize=11 lbl.Font=Enum.Font.GothamBold
    lbl.TextColor3=Color3.fromRGB(160,0,0)
    lbl.TextXAlignment=Enum.TextXAlignment.Left
    local line2=Instance.new("Frame",wrap)
    line2.Size=UDim2.new(1,-12-lbl.TextBounds.X-4,0,1)
    line2.Position=UDim2.new(0,14+lbl.TextBounds.X+2,0.5,0)
    line2.BackgroundColor3=Color3.fromRGB(40,0,0) line2.BorderSizePixel=0
end

local function Toggle(page,label,subtext,default,cb)
    local state=default or false
    local h=subtext and 46 or 38

    local card=Instance.new("Frame",page)
    card.Size=UDim2.new(1,0,0,h)
    card.BackgroundColor3=Color3.fromRGB(16,16,16)
    card.BorderSizePixel=0
    Instance.new("UICorner",card).CornerRadius=UDim.new(0,8)
    local cStroke=Instance.new("UIStroke",card)
    cStroke.Color=Color3.fromRGB(30,30,30) cStroke.Thickness=1

    local lbl=Instance.new("TextLabel",card)
    lbl.Size=UDim2.new(1,-58,0,18)
    lbl.Position=UDim2.new(0,12,0,subtext and 6 or 10)
    lbl.BackgroundTransparency=1 lbl.Text=label
    lbl.TextSize=12 lbl.Font=Enum.Font.GothamBold
    lbl.TextColor3=Color3.fromRGB(220,220,220)
    lbl.TextXAlignment=Enum.TextXAlignment.Left

    if subtext then
        local sl=Instance.new("TextLabel",card)
        sl.Size=UDim2.new(1,-58,0,14) sl.Position=UDim2.new(0,12,0,26)
        sl.BackgroundTransparency=1 sl.Text=subtext
        sl.TextSize=9 sl.Font=Enum.Font.Gotham
        sl.TextColor3=Color3.fromRGB(90,90,90)
        sl.TextXAlignment=Enum.TextXAlignment.Left
    end

    local track=Instance.new("Frame",card)
    track.Size=UDim2.new(0,42,0,22)
    track.Position=UDim2.new(1,-54,0.5,-11)
    track.BackgroundColor3=state and Color3.fromRGB(160,0,0) or Color3.fromRGB(35,35,35)
    track.BorderSizePixel=0
    Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)

    local knob=Instance.new("Frame",track)
    knob.Size=UDim2.new(0,16,0,16)
    knob.Position=state and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
    knob.BackgroundColor3=Color3.new(1,1,1) knob.BorderSizePixel=0
    Instance.new("UICorner",knob).CornerRadius=UDim.new(1,0)

    -- knob shadow
    local kShadow=Instance.new("UIStroke",knob)
    kShadow.Color=Color3.fromRGB(0,0,0) kShadow.Thickness=1
    kShadow.Transparency=0.5

    local clickArea=Instance.new("TextButton",card)
    clickArea.Size=UDim2.new(1,0,1,0)
    clickArea.BackgroundTransparency=1 clickArea.Text=""

    local function setState(v)
        state=v
        TweenService:Create(track,TweenInfo.new(0.18,Enum.EasingStyle.Quad),{
            BackgroundColor3=state and Color3.fromRGB(160,0,0) or Color3.fromRGB(35,35,35)
        }):Play()
        TweenService:Create(knob,TweenInfo.new(0.18,Enum.EasingStyle.Back),{
            Position=state and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
        }):Play()
        TweenService:Create(cStroke,TweenInfo.new(0.18),{
            Color=state and Color3.fromRGB(80,0,0) or Color3.fromRGB(30,30,30)
        }):Play()
        cb(state)
    end

    clickArea.MouseButton1Click:Connect(function() setState(not state) end)
    -- hover effect
    clickArea.MouseEnter:Connect(function()
        TweenService:Create(card,TweenInfo.new(0.1),{
            BackgroundColor3=Color3.fromRGB(20,20,20)
        }):Play()
    end)
    clickArea.MouseLeave:Connect(function()
        TweenService:Create(card,TweenInfo.new(0.1),{
            BackgroundColor3=Color3.fromRGB(16,16,16)
        }):Play()
    end)
    return setState
end

local function Button(page,label,cb)
    local btn=Instance.new("TextButton",page)
    btn.Size=UDim2.new(1,0,0,36)
    btn.BackgroundColor3=Color3.fromRGB(130,0,0)
    btn.BorderSizePixel=0
    btn.Text=label btn.TextSize=12
    btn.Font=Enum.Font.GothamBold
    btn.TextColor3=Color3.new(1,1,1)
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,8)
    local bStroke=Instance.new("UIStroke",btn)
    bStroke.Color=Color3.fromRGB(80,0,0) bStroke.Thickness=1

    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn,TweenInfo.new(0.08),{BackgroundColor3=Color3.fromRGB(80,0,0)}):Play()
        task.delay(0.1,function()
            TweenService:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(130,0,0)}):Play()
        end)
        cb()
    end)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(150,0,0)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(130,0,0)}):Play()
    end)
end

local function Slider(page,label,min,max,default,cb)
    local val=default
    local wrap=Instance.new("Frame",page)
    wrap.Size=UDim2.new(1,0,0,56)
    wrap.BackgroundColor3=Color3.fromRGB(16,16,16)
    wrap.BorderSizePixel=0
    Instance.new("UICorner",wrap).CornerRadius=UDim.new(0,8)
    Instance.new("UIStroke",wrap).Color=Color3.fromRGB(30,30,30)

    local lbl=Instance.new("TextLabel",wrap)
    lbl.Size=UDim2.new(1,-50,0,18) lbl.Position=UDim2.new(0,12,0,6)
    lbl.BackgroundTransparency=1 lbl.Text=label
    lbl.TextSize=11 lbl.Font=Enum.Font.GothamBold
    lbl.TextColor3=Color3.fromRGB(200,200,200)
    lbl.TextXAlignment=Enum.TextXAlignment.Left

    local valLbl=Instance.new("TextLabel",wrap)
    valLbl.Size=UDim2.new(0,46,0,18) valLbl.Position=UDim2.new(1,-54,0,6)
    valLbl.BackgroundTransparency=1 valLbl.Text=tostring(val)
    valLbl.TextSize=11 valLbl.Font=Enum.Font.GothamBold
    valLbl.TextColor3=Color3.fromRGB(200,0,0)
    valLbl.TextXAlignment=Enum.TextXAlignment.Right

    local track=Instance.new("Frame",wrap)
    track.Size=UDim2.new(1,-24,0,6) track.Position=UDim2.new(0,12,0,36)
    track.BackgroundColor3=Color3.fromRGB(35,35,35) track.BorderSizePixel=0
    Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)

    local fill=Instance.new("Frame",track)
    fill.Size=UDim2.new((val-min)/(max-min),0,1,0)
    fill.BackgroundColor3=Color3.fromRGB(160,0,0) fill.BorderSizePixel=0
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
        if not sliding then return end
        if i.UserInputType~=Enum.UserInputType.MouseMovement then return end
        local abs=track.AbsolutePosition
        local sz=track.AbsoluteSize
        local rel=math.clamp((i.Position.X-abs.X)/sz.X,0,1)
        val=math.floor(min+rel*(max-min))
        valLbl.Text=tostring(val)
        fill.Size=UDim2.new(rel,0,1,0)
        knob.Position=UDim2.new(rel,0,0.5,0)
        cb(val)
    end)
end

-- ══════════════════════════════════════════
-- PAGES
-- ══════════════════════════════════════════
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

-- ══════ EXCLUSIVE ══════
Section(pgExclusive,"Fake Lag & Auto")
Toggle(pgExclusive,"Fast Zigzag","For Survivor",false,function(v) S.FastZigzag=v end)
Toggle(pgExclusive,"Auto Vault",nil,false,function(v) S.AutoVault=v end)
Toggle(pgExclusive,"Auto Pallet Slide",nil,false,function(v) S.AutoPalletSlide=v end)
Toggle(pgExclusive,"Fake Lag","For Killer",false,function(v) S.FakeLag=v end)

Section(pgExclusive,"Aim Lock")
Toggle(pgExclusive,"Aim Lock (Hold Q)","Target Panel",false,function(v)
    S.Aimbot=v toggleAimbot(v)
end)
Toggle(pgExclusive,"Silent Aim",nil,false,function(v) S.SilentAim=v end)
Slider(pgExclusive,"Aim Smoothness",0.05,1,0.5,function(v) S.AimSmooth=v end)
Slider(pgExclusive,"Aim FOV",50,500,250,function(v) S.AimFOV=v end)

Section(pgExclusive,"Crosshair")
Toggle(pgExclusive,"Enable Crosshair",nil,false,function(v)
    S.Crosshair=v buildCrosshair()
end)
Slider(pgExclusive,"Crosshair Size",4,20,8,function(v)
    S.CrossSize=v
    if S.Crosshair then buildCrosshair() end
end)

-- ══════ SURVIVOR ══════
Section(pgSurvivor,"Survivor Ability")
Toggle(pgSurvivor,"God Mode (Anti Knock)",nil,false,function(v)
    S.GodMode=v toggleGod(v)
end)
Toggle(pgSurvivor,"Dodge Slash Abys",nil,false,function(v) S.DodgeSlash=v end)
Toggle(pgSurvivor,"Unlimited Vault",nil,false,function(v) S.UnlimitedVault=v end)
Toggle(pgSurvivor,"Fast Vault","Anti Slow Vault",false,function(v) S.FastVault=v end)
Toggle(pgSurvivor,"No Fall Damage",nil,false,function(v)
    S.NoFallDmg=v
    local char=lp.Character if not char then return end
    local h=char:FindFirstChildOfClass("Humanoid") if not h then return end
    h:SetStateEnabled(Enum.HumanoidStateType.FallingDown,not v)
end)
Toggle(pgSurvivor,"Auto Vault (Survivor)",nil,false,function(v) S.AutoVaultSurv=v end)
Toggle(pgSurvivor,"Auto Pallet Slide","Survivor",false,function(v) S.AutoPalletSurv=v end)

Section(pgSurvivor,"Movement")
Toggle(pgSurvivor,"Speed Boost",nil,false,function(v)
    S.SpeedBoost=v applyMovement()
end)
Slider(pgSurvivor,"Speed Value",16,200,50,function(v)
    S.SpeedVal=v if S.SpeedBoost then applyMovement() end
end)
Toggle(pgSurvivor,"High Jump",nil,false,function(v)
    S.HighJump=v applyMovement()
end)
Slider(pgSurvivor,"Jump Value",50,300,120,function(v)
    S.JumpVal=v if S.HighJump then applyMovement() end
end)
Toggle(pgSurvivor,"Fly Mode (WASD + Space/Ctrl)",nil,false,function(v)
    S.Fly=v toggleFly(v)
end)

-- ══════ KILLER ══════
Section(pgKiller,"Killer Ability")
Toggle(pgKiller,"Enable Aimbot (Hold Q)",nil,false,function(v)
    S.KillerAimbot=v toggleAimbot(v)
end)
Toggle(pgKiller,"Anti Blind (Flash)","Kebal efek silau flashlight survivor",false,function(v)
    S.AntiBlind=v
end)
Toggle(pgKiller,"Infinity Lunge",nil,false,function(v) S.InfLunge=v end)
Toggle(pgKiller,"Aim Lock Toggle",nil,false,function(v)
    S.AimLockToggle=v
    if v then toggleAimbot(true) else if not S.KillerAimbot then toggleAimbot(false) end end
end)
Toggle(pgKiller,"Cure Silent Aim",nil,false,function(v) S.CureSilentAim=v end)
Toggle(pgKiller,"Third Person (Killer)",nil,false,function(v)
    S.ThirdPerson=v
    cam.CameraType=v and Enum.CameraType.Follow or Enum.CameraType.Custom
end)
Toggle(pgKiller,"Auto Stalk Myers",nil,false,function(v) S.AutoStalk=v end)

Section(pgKiller,"Fast Pallet & Vault")
Toggle(pgKiller,"Fast Vault (Killer)",nil,false,function(v) S.FastVaultKiller=v end)
Toggle(pgKiller,"Fast Break Pallet",nil,false,function(v) S.FastBreakPallet=v end)
Slider(pgKiller,"Vault Speed",1,5,2.5,function(v) S.VaultSpeedKiller=v end)
Slider(pgKiller,"Speed Break",1,5,2,function(v) S.SpeedBreak=v end)

-- ══════ ESP ══════
Section(pgESP,"ESP Players")
Toggle(pgESP,"Enable ESP",nil,false,function(v)
    S.ESP=v toggleESP(v)
end)
Toggle(pgESP,"ESP Survivor",nil,false,function(v) S.ESPSurv=v end)
Toggle(pgESP,"ESP Killer",nil,false,function(v) S.ESPKill=v end)
Toggle(pgESP,"Show Name",nil,true,function(v) S.ESPName=v end)
Toggle(pgESP,"Show HP",nil,true,function(v) S.ESPHP=v end)
Toggle(pgESP,"Show Distance",nil,false,function(v) S.ESPDist=v end)
Toggle(pgESP,"Mode Outline",nil,false,function(v) S.ESPOutline=v end)
Toggle(pgESP,"Show Hook Count",nil,false,function(v) S.ESPHook=v end)
Toggle(pgESP,"Killer Warn",nil,false,function(v) S.KillerWarn=v end)

Section(pgESP,"ESP Maps")
Toggle(pgESP,"Generator ESP",nil,false,function(v) S.ESPGen=v end)
Toggle(pgESP,"Pallet ESP",nil,false,function(v) S.ESPPallet=v end)
Toggle(pgESP,"Hook ESP",nil,false,function(v) S.ESPHookObj=v end)
Toggle(pgESP,"Exit Gate ESP",nil,false,function(v) S.ESPExit=v end)

Section(pgESP,"World Effects")
Toggle(pgESP,"Full Bright",nil,false,function(v)
    S.FullBright=v setFullBright(v)
end)
Toggle(pgESP,"No Fog",nil,false,function(v)
    S.NoFog=v setNoFog(v)
end)
Toggle(pgESP,"No Shadow",nil,false,function(v)
    S.NoShadow=v setNoShadow(v)
end)
Toggle(pgESP,"Low Grafik",nil,false,function(v)
    S.LowGrafik=v setLowGrafik(v)
end)
Toggle(pgESP,"Clean Sky",nil,false,function(v)
    S.CleanSky=v setCleanSky(v)
end)

-- ══════ MISC ══════
Section(pgMisc,"Camera Settings")
Toggle(pgMisc,"Max Zoom","Pinch atau cubit",false,function(v)
    lp.CameraMaxZoomDistance=v and 500 or 12.5
    lp.CameraMinZoomDistance=v and 0 or 0.5
end)
Toggle(pgMisc,"Camera FOV",nil,false,function(v)
    S.CustomFOV=v
    cam.FieldOfView=v and 90 or 70
end)
Slider(pgMisc,"FOV Value",50,120,70,function(v)
    cam.FieldOfView=v
end)
Toggle(pgMisc,"Stretched Camera",nil,false,function(v)
    S.StretchCam=v
    cam.FieldOfView=v and 110 or 70
end)

Section(pgMisc,"Info Player")
Toggle(pgMisc,"FPS + Ping Display",nil,false,function(v)
    S.FPSDisplay=v
    local old=gui:FindFirstChild("FPS_UI") if old then old:Destroy() end
    if not v then return end
    local sg=Instance.new("ScreenGui",GUI_PARENT) sg.Name="FPS_UI"
    sg.ResetOnSpawn=false
    local lbl=Instance.new("TextLabel",sg)
    lbl.Size=UDim2.new(0,120,0,18)
    lbl.Position=UDim2.new(0,6,0,6)
    lbl.BackgroundColor3=Color3.fromRGB(0,0,0)
    lbl.BackgroundTransparency=0.5
    lbl.TextColor3=Color3.fromRGB(255,50,50)
    lbl.TextSize=11 lbl.Font=Enum.Font.GothamBold
    lbl.Text="FPS: -- | Ping: --"
    Instance.new("UICorner",lbl).CornerRadius=UDim.new(0,4)
    local last=tick()
    RunService.RenderStepped:Connect(function()
        if not S.FPSDisplay then return end
        local now=tick()
        local fps=math.floor(1/(now-last))
        last=now
        local ping=math.floor(lp:GetNetworkPing()*1000)
        lbl.Text="FPS: "..fps.." | Ping: "..ping.."ms"
    end)
end)

-- ══════ CONFIG ══════
Section(pgConfig,"Config Manager")
Button(pgConfig,"Print Config ke Console",function()
    print("╔══ SouthMenu VD Config ══╗")
    for k,v in pairs(S) do
        if type(v)=="boolean" then
            print("  "..k.." = "..tostring(v))
        end
    end
    print("╚══════════════════════╝")
end)
Button(pgConfig,"Reset Semua Toggle ke OFF",function()
    for k,v in pairs(S) do
        if type(v)=="boolean" then S[k]=false end
    end
    toggleESP(false) toggleAimbot(false) toggleGod(false)
    setFullBright(false) setNoFog(false) setNoShadow(false) setLowGrafik(false)
    toggleFly(false)
    print("[SouthMenu VD] Semua toggle direset.")
end)
Button(pgConfig,"Rejoin Server",function()
    game:GetService("TeleportService"):Teleport(game.PlaceId,lp)
end)
Button(pgConfig,"Reset Karakter",function()
    local h=getHum(lp) if h then h.Health=0 end
end)

Section(pgConfig,"Troll Players")
Toggle(pgConfig,"Hide Name",nil,false,function(v)
    S.HideName=v setHideName(v)
end)
Toggle(pgConfig,"Enable Speed Boost","Troll",false,function(v)
    S.TrollSpeed=v
    local h=getHum(lp) if h then h.WalkSpeed=v and 100 or 16 end
end)
Slider(pgConfig,"Speed Boost Value",1,200,50,function(v)
    S.TrollSpeedVal=v
end)

-- ══════════════════════════════════════════
-- OPEN DEFAULT + INSERT
-- ══════════════════════════════════════════
tabBtns["Exclusive"].btn.MouseButton1Click:Fire()

UIS.InputBegan:Connect(function(i,gp)
    if gp then return end
    if i.KeyCode==Enum.KeyCode.Insert then
        main.Visible=not main.Visible
        if main.Visible then
            TweenService:Create(main,TweenInfo.new(0.2,Enum.EasingStyle.Back),{
                Size=UDim2.new(0,700,0,560)
            }):Play()
        end
    end
end)

print("[SouthMenu VD] 🦈 Loaded — INSERT toggle | by Otniel | v2.0")
