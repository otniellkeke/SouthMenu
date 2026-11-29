-- SouthMenu VD | Full Build
-- Owner: Otniel | Game: Violence District
-- Toggle: INSERT key

local Players    = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS        = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local lp         = Players.LocalPlayer

-- cleanup
for _, n in ipairs({"SouthMenu_VD","VD_ESP"}) do
    local f = game.CoreGui:FindFirstChild(n)
    if f then f:Destroy() end
end

_G.VD = {
    ESP=false, ESPSurvivor=false, ESPKiller=false,
    Aimbot=false, AimConn=nil,
    FakeZigzag=false, FakeLag=false,
    GodMode=false, NoFallDmg=false,
    FullBright=false, NoFog=false, NoShadow=false, LowGrafik=false,
    HideName=false, SpeedBoost=false, SpeedVal=50,
}

-- util
local function getHRP(p) local c=p.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum(p) local c=p.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function isEnemy(p)
    if p==lp then return false end
    local h=getHum(p) return h and h.Health>0
end
local function getClosest()
    local best,dist=nil,300
    local center=workspace.CurrentCamera.ViewportSize/2
    for _,p in ipairs(Players:GetPlayers()) do
        if isEnemy(p) then
            local hrp=getHRP(p) if not hrp then continue end
            local pos,vis=workspace.CurrentCamera:WorldToViewportPoint(hrp.Position)
            if vis then
                local d=(Vector2.new(pos.X,pos.Y)-center).Magnitude
                if d<dist then dist=d best=p end
            end
        end
    end
    return best
end

-- ESP
local espFolder=Instance.new("Folder",game.CoreGui) espFolder.Name="VD_ESP"
local function buildESP(p)
    if p==lp then return end
    local bb=Instance.new("BillboardGui",espFolder)
    bb.Name="BB_"..p.Name bb.AlwaysOnTop=true
    bb.Size=UDim2.new(0,90,0,28) bb.StudsOffset=Vector3.new(0,2.5,0)
    local lbl=Instance.new("TextLabel",bb)
    lbl.Size=UDim2.new(1,0,1,0) lbl.BackgroundTransparency=1
    lbl.TextColor3=Color3.fromRGB(255,50,50)
    lbl.TextStrokeTransparency=0 lbl.Font=Enum.Font.GothamBold lbl.TextScaled=true
    local function refresh()
        local c=p.Character if not c then lbl.Text=p.Name return end
        local h=c:FindFirstChildOfClass("Humanoid")
        local hrp=c:FindFirstChild("HumanoidRootPart")
        if hrp then bb.Adornee=hrp end
        lbl.Text=h and (p.Name.." "..math.floor(h.Health)) or p.Name
    end
    refresh()
    p.CharacterAdded:Connect(function(char)
        task.wait(0.5) refresh()
        local h=char:WaitForChild("Humanoid",5)
        if h then h:GetPropertyChangedSignal("Health"):Connect(refresh) end
    end)
    if p.Character then
        local h=getHum(p)
        if h then h:GetPropertyChangedSignal("Health"):Connect(refresh) end
    end
end
local espConn
local function toggleESP(on)
    espFolder:ClearAllChildren()
    if espConn then espConn:Disconnect() espConn=nil end
    if not on then return end
    for _,p in ipairs(Players:GetPlayers()) do buildESP(p) end
    espConn=Players.PlayerAdded:Connect(buildESP)
    Players.PlayerRemoving:Connect(function(p)
        local b=espFolder:FindFirstChild("BB_"..p.Name) if b then b:Destroy() end
    end)
end

-- aimbot
local aimConn
local function toggleAimbot(on)
    if aimConn then aimConn:Disconnect() aimConn=nil end
    if not on then return end
    aimConn=RunService.RenderStepped:Connect(function()
        if not UIS:IsKeyDown(Enum.KeyCode.Q) then return end
        local t=getClosest() if not t then return end
        local hrp=getHRP(t) if not hrp then return end
        workspace.CurrentCamera.CFrame=CFrame.new(workspace.CurrentCamera.CFrame.Position,hrp.Position)
    end)
end

-- fullbright
local function setFullBright(on)
    local l=game:GetService("Lighting")
    l.Brightness= on and 10 or 1
    l.ClockTime= on and 14 or 14
    l.FogEnd= on and 1e6 or 1e4
    l.GlobalShadows= not on
end

-- low grafik
local function setLowGrafik(on)
    settings().Rendering.QualityLevel = on and 1 or 10
end

-- hide name
local function setHideName(on)
    local c=lp.Character if not c then return end
    local h=c:FindFirstChild("Head")
    if h then
        local gui=h:FindFirstChildOfClass("BillboardGui")
        if gui then gui.Enabled=not on end
    end
end

-- speedboost
local function applySpeed(val)
    local h=getHum(lp) if h then h.WalkSpeed=val end
end
lp.CharacterAdded:Connect(function(char)
    local h=char:WaitForChild("Humanoid",5) if not h then return end
    if _G.VD.SpeedBoost then h.WalkSpeed=_G.VD.SpeedVal end
end)

-- god mode (anti knock — keep health high)
local godConn
local function toggleGod(on)
    if godConn then godConn:Disconnect() godConn=nil end
    if not on then return end
    godConn=RunService.Heartbeat:Connect(function()
        local h=getHum(lp) if not h then return end
        if h.Health<h.MaxHealth*0.5 then h.Health=h.MaxHealth end
    end)
end

-- no fall damage
local function toggleNoFall(on)
    local char=lp.Character if not char then return end
    local h=char:FindFirstChildOfClass("Humanoid")
    if h then h.AutoJumpEnabled=on and false or true end
end
lp.CharacterAdded:Connect(function(char)
    if not _G.VD.NoFallDmg then return end
    local h=char:WaitForChild("Humanoid",5)
    if h then h:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false) end
end)

-- ============================================================
-- UI BUILD
-- ============================================================

local gui=Instance.new("ScreenGui",game.CoreGui)
gui.Name="SouthMenu_VD" gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling

local main=Instance.new("Frame",gui)
main.Size=UDim2.new(0,680,0,540)
main.Position=UDim2.new(0.5,-340,0.5,-270)
main.BackgroundColor3=Color3.fromRGB(10,10,10)
main.BorderSizePixel=0 main.ClipsDescendants=true
Instance.new("UICorner",main).CornerRadius=UDim.new(0,10)
local stroke=Instance.new("UIStroke",main)
stroke.Color=Color3.fromRGB(150,0,0) stroke.Thickness=1.5

-- sidebar
local sidebar=Instance.new("Frame",main)
sidebar.Size=UDim2.new(0,160,1,0)
sidebar.BackgroundColor3=Color3.fromRGB(14,14,14)
sidebar.BorderSizePixel=0

local sideLayout=Instance.new("UIListLayout",sidebar)
sideLayout.SortOrder=Enum.SortOrder.LayoutOrder
sideLayout.Padding=UDim.new(0,2)
Instance.new("UIPadding",sidebar).PaddingTop=UDim.new(0,56)

-- sidebar brand
local brand=Instance.new("Frame",sidebar)
brand.Size=UDim2.new(1,0,0,52)
brand.Position=UDim2.new(0,0,0,0)
brand.BackgroundColor3=Color3.fromRGB(130,0,0)
brand.BorderSizePixel=0 brand.ZIndex=5
local brandCorner=Instance.new("UICorner",brand)
brandCorner.CornerRadius=UDim.new(0,10)
local brandFix=Instance.new("Frame",brand)
brandFix.Size=UDim2.new(1,0,0.5,0) brandFix.Position=UDim2.new(0,0,0.5,0)
brandFix.BackgroundColor3=Color3.fromRGB(130,0,0) brandFix.BorderSizePixel=0 brandFix.ZIndex=5

local sharkLbl=Instance.new("TextLabel",brand)
sharkLbl.Size=UDim2.new(0,30,1,0) sharkLbl.Position=UDim2.new(0,8,0,0)
sharkLbl.BackgroundTransparency=1 sharkLbl.Text="🦈"
sharkLbl.TextSize=18 sharkLbl.Font=Enum.Font.GothamBold
sharkLbl.TextColor3=Color3.new(1,1,1) sharkLbl.ZIndex=6

local titleLbl=Instance.new("TextLabel",brand)
titleLbl.Size=UDim2.new(1,-42,0,20) titleLbl.Position=UDim2.new(0,42,0,6)
titleLbl.BackgroundTransparency=1 titleLbl.Text="SouthMenu"
titleLbl.TextSize=13 titleLbl.Font=Enum.Font.GothamBold
titleLbl.TextColor3=Color3.new(1,1,1)
titleLbl.TextXAlignment=Enum.TextXAlignment.Left titleLbl.ZIndex=6

local subLbl=Instance.new("TextLabel",brand)
subLbl.Size=UDim2.new(1,-42,0,14) subLbl.Position=UDim2.new(0,42,0,28)
subLbl.BackgroundTransparency=1 subLbl.Text="by Otniel"
subLbl.TextSize=10 subLbl.Font=Enum.Font.Gotham
subLbl.TextColor3=Color3.fromRGB(200,200,200)
subLbl.TextXAlignment=Enum.TextXAlignment.Left subLbl.ZIndex=6

-- content area
local content=Instance.new("Frame",main)
content.Size=UDim2.new(1,-160,1,0)
content.Position=UDim2.new(0,160,0,0)
content.BackgroundTransparency=1
content.ClipsDescendants=true

-- page container
local pages={}
local activePage=nil

local function newPage(name)
    local scroll=Instance.new("ScrollingFrame",content)
    scroll.Size=UDim2.new(1,0,1,0)
    scroll.BackgroundTransparency=1
    scroll.ScrollBarThickness=3
    scroll.ScrollBarImageColor3=Color3.fromRGB(150,0,0)
    scroll.BorderSizePixel=0 scroll.Visible=false
    scroll.CanvasSize=UDim2.new(0,0,0,0)
    local layout=Instance.new("UIListLayout",scroll)
    layout.SortOrder=Enum.SortOrder.LayoutOrder
    layout.Padding=UDim.new(0,5)
    local pad=Instance.new("UIPadding",scroll)
    pad.PaddingLeft=UDim.new(0,10) pad.PaddingRight=UDim.new(0,10)
    pad.PaddingTop=UDim.new(0,8)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize=UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+20)
    end)
    pages[name]={frame=scroll,layout=layout}
    return scroll
end

local function showPage(name)
    for k,v in pairs(pages) do v.frame.Visible=(k==name) end
    activePage=name
end

-- sidebar tab button
local tabBtns={}
local function mkTab(label,icon,pageName,order)
    local btn=Instance.new("TextButton",sidebar)
    btn.Size=UDim2.new(1,0,0,38)
    btn.BackgroundColor3=Color3.fromRGB(14,14,14)
    btn.BorderSizePixel=0 btn.LayoutOrder=order
    btn.Text="" btn.AutoButtonColor=false
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,6)

    local ic=Instance.new("TextLabel",btn)
    ic.Size=UDim2.new(0,24,1,0) ic.Position=UDim2.new(0,10,0,0)
    ic.BackgroundTransparency=1 ic.Text=icon
    ic.TextSize=14 ic.Font=Enum.Font.GothamBold
    ic.TextColor3=Color3.fromRGB(150,0,0)

    local txt=Instance.new("TextLabel",btn)
    txt.Size=UDim2.new(1,-38,1,0) txt.Position=UDim2.new(0,36,0,0)
    txt.BackgroundTransparency=1 txt.Text=label
    txt.TextSize=12 txt.Font=Enum.Font.Gotham
    txt.TextColor3=Color3.fromRGB(180,180,180)
    txt.TextXAlignment=Enum.TextXAlignment.Left

    btn.MouseButton1Click:Connect(function()
        showPage(pageName)
        for _,b in pairs(tabBtns) do
            b.btn.BackgroundColor3=Color3.fromRGB(14,14,14)
            b.txt.TextColor3=Color3.fromRGB(180,180,180)
        end
        btn.BackgroundColor3=Color3.fromRGB(25,25,25)
        txt.TextColor3=Color3.new(1,1,1)
    end)
    tabBtns[pageName]={btn=btn,txt=txt}
end

-- pages setup
local pgExclusive  = newPage("Exclusive")
local pgSurvivor   = newPage("Survivor")
local pgKiller     = newPage("Killer")
local pgESP        = newPage("ESP")
local pgConfig     = newPage("Config")

mkTab("Exclusive","⭐","Exclusive",1)
mkTab("Survivor","🧍","Survivor",2)
mkTab("Killer","⚔️","Killer",3)
mkTab("ESP","👁️","ESP",4)
mkTab("Config","⚙️","Config",5)

-- ============================================================
-- COMPONENTS
-- ============================================================

local function Section(page,txt)
    local f=Instance.new("Frame",page)
    f.Size=UDim2.new(1,0,0,22) f.BackgroundTransparency=1
    local l=Instance.new("TextLabel",f)
    l.Size=UDim2.new(1,0,1,0) l.BackgroundTransparency=1
    l.Text="── "..txt.." ──"
    l.TextSize=11 l.Font=Enum.Font.GothamBold
    l.TextColor3=Color3.fromRGB(150,0,0)
    l.TextXAlignment=Enum.TextXAlignment.Left
end

local function Toggle(page,txt,sub,default,cb)
    local state=default
    local f=Instance.new("Frame",page)
    f.Size=UDim2.new(1,0,0, sub and 42 or 36)
    f.BackgroundColor3=Color3.fromRGB(18,18,18)
    f.BorderSizePixel=0
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,6)

    local lbl=Instance.new("TextLabel",f)
    lbl.Size=UDim2.new(1,-55,0,20) lbl.Position=UDim2.new(0,10,0,sub and 4 or 8)
    lbl.BackgroundTransparency=1 lbl.Text=txt
    lbl.TextSize=12 lbl.Font=Enum.Font.Gotham
    lbl.TextColor3=Color3.fromRGB(210,210,210)
    lbl.TextXAlignment=Enum.TextXAlignment.Left

    if sub then
        local sl=Instance.new("TextLabel",f)
        sl.Size=UDim2.new(1,-55,0,14) sl.Position=UDim2.new(0,10,0,22)
        sl.BackgroundTransparency=1 sl.Text=sub
        sl.TextSize=9 sl.Font=Enum.Font.Gotham
        sl.TextColor3=Color3.fromRGB(100,100,100)
        sl.TextXAlignment=Enum.TextXAlignment.Left
    end

    local track=Instance.new("Frame",f)
    track.Size=UDim2.new(0,38,0,18)
    track.Position=UDim2.new(1,-48,0.5,-9)
    track.BackgroundColor3=state and Color3.fromRGB(150,0,0) or Color3.fromRGB(40,40,40)
    track.BorderSizePixel=0
    Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)

    local knob=Instance.new("Frame",track)
    knob.Size=UDim2.new(0,12,0,12)
    knob.Position=state and UDim2.new(1,-15,0.5,-6) or UDim2.new(0,3,0.5,-6)
    knob.BackgroundColor3=Color3.new(1,1,1) knob.BorderSizePixel=0
    Instance.new("UICorner",knob).CornerRadius=UDim.new(1,0)

    local btn=Instance.new("TextButton",f)
    btn.Size=UDim2.new(1,0,1,0) btn.BackgroundTransparency=1 btn.Text=""
    btn.MouseButton1Click:Connect(function()
        state=not state
        TweenService:Create(track,TweenInfo.new(0.15),{
            BackgroundColor3=state and Color3.fromRGB(150,0,0) or Color3.fromRGB(40,40,40)
        }):Play()
        TweenService:Create(knob,TweenInfo.new(0.15),{
            Position=state and UDim2.new(1,-15,0.5,-6) or UDim2.new(0,3,0.5,-6)
        }):Play()
        cb(state)
    end)
    return f
end

local function Button(page,txt,cb)
    local b=Instance.new("TextButton",page)
    b.Size=UDim2.new(1,0,0,34)
    b.BackgroundColor3=Color3.fromRGB(130,0,0)
    b.BorderSizePixel=0 b.Text=txt
    b.TextSize=12 b.Font=Enum.Font.GothamBold
    b.TextColor3=Color3.new(1,1,1)
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
    b.MouseButton1Click:Connect(function()
        TweenService:Create(b,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(70,0,0)}):Play()
        task.delay(0.12,function()
            TweenService:Create(b,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(130,0,0)}):Play()
        end)
        cb()
    end)
end

-- ============================================================
-- PAGE: EXCLUSIVE
-- ============================================================
Section(pgExclusive,"Fake Lag & Auto")
Toggle(pgExclusive,"Fast Zigzag","For Survivor",false,function(v)
    _G.VD.FakeZigzag=v
end)
Toggle(pgExclusive,"Auto Vault",nil,false,function(v) _G.VD.AutoVault=v end)
Toggle(pgExclusive,"Auto Pallet Slide",nil,false,function(v) _G.VD.AutoPalletSlide=v end)
Toggle(pgExclusive,"Fake Lag","For Killer",false,function(v)
    _G.VD.FakeLag=v
    if v then
        -- simple lag sim via busy loop is not possible cleanly
        -- placeholder toggle, hookable later
    end
end)

Section(pgExclusive,"Aim Lock")
Toggle(pgExclusive,"Aim Lock (Hold Q)","Target Panel",false,function(v)
    _G.VD.Aimbot=v toggleAimbot(v)
end)

Section(pgExclusive,"Crosshair")
Toggle(pgExclusive,"Enable Crosshair",nil,false,function(v)
    _G.VD.Crosshair=v
    local cg=game.CoreGui:FindFirstChild("VD_Crosshair")
    if cg then cg:Destroy() end
    if not v then return end
    local sg=Instance.new("ScreenGui",game.CoreGui) sg.Name="VD_Crosshair"
    sg.ResetOnSpawn=false
    local dot=Instance.new("Frame",sg)
    dot.Size=UDim2.new(0,8,0,8)
    dot.AnchorPoint=Vector2.new(0.5,0.5)
    dot.Position=UDim2.new(0.5,0,0.5,0)
    dot.BackgroundColor3=Color3.fromRGB(255,0,0)
    dot.BorderSizePixel=0
    Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
end)

-- ============================================================
-- PAGE: SURVIVOR
-- ============================================================
Section(pgSurvivor,"Survivor Ability")
Toggle(pgSurvivor,"God Mode (Anti Knock)",nil,false,function(v)
    _G.VD.GodMode=v toggleGod(v)
end)
Toggle(pgSurvivor,"Dodge Slash Abys",nil,false,function(v) _G.VD.DodgeSlash=v end)
Toggle(pgSurvivor,"Unlimited Vault",nil,false,function(v) _G.VD.UnlimitedVault=v end)
Toggle(pgSurvivor,"Fast Vault","Anti Slow Vault",false,function(v) _G.VD.FastVault=v end)
Toggle(pgSurvivor,"No Fall Damage",nil,false,function(v)
    _G.VD.NoFallDmg=v
    local char=lp.Character if not char then return end
    local h=char:FindFirstChildOfClass("Humanoid") if not h then return end
    h:SetStateEnabled(Enum.HumanoidStateType.FallingDown,not v)
end)

-- ============================================================
-- PAGE: KILLER
-- ============================================================
Section(pgKiller,"Killer Ability")
Toggle(pgKiller,"Enable Aimbot",nil,false,function(v)
    _G.VD.KillerAim=v toggleAimbot(v)
end)
Toggle(pgKiller,"Anti Blind (Flash)","Kebal efek silau flashlight survivor",false,function(v)
    _G.VD.AntiBlind=v
    local cam=workspace.CurrentCamera
    if v then
        cam.HeadLocked=false
    end
end)
Toggle(pgKiller,"Infinity Lunge",nil,false,function(v) _G.VD.InfLunge=v end)
Toggle(pgKiller,"Aim Lock Toggle",nil,false,function(v) _G.VD.AimLockToggle=v end)

Section(pgKiller,"Fast Pallet & Vault")
Toggle(pgKiller,"Fast Vault (Killer)",nil,false,function(v) _G.VD.FastVaultKiller=v end)
Toggle(pgKiller,"Fast Break Pallet",nil,false,function(v) _G.VD.FastBreakPallet=v end)

-- ============================================================
-- PAGE: ESP
-- ============================================================
Section(pgESP,"ESP Players")
Toggle(pgESP,"Enable ESP",nil,false,function(v)
    _G.VD.ESP=v toggleESP(v)
end)
Toggle(pgESP,"ESP Survivor",nil,false,function(v)
    _G.VD.ESPSurvivor=v
end)
Toggle(pgESP,"ESP Killer",nil,false,function(v)
    _G.VD.ESPKiller=v
end)
Toggle(pgESP,"ESP Name",nil,false,function(v) _G.VD.ESPName=v end)
Toggle(pgESP,"ESP Distance",nil,false,function(v) _G.VD.ESPDist=v end)

Section(pgESP,"World Effects")
Toggle(pgESP,"Full Bright",nil,false,function(v)
    _G.VD.FullBright=v setFullBright(v)
end)
Toggle(pgESP,"No Fog",nil,false,function(v)
    _G.VD.NoFog=v
    game:GetService("Lighting").FogEnd=v and 1e6 or 1e4
end)
Toggle(pgESP,"No Shadow",nil,false,function(v)
    _G.VD.NoShadow=v
    game:GetService("Lighting").GlobalShadows=not v
end)
Toggle(pgESP,"Low Grafik",nil,false,function(v)
    _G.VD.LowGrafik=v setLowGrafik(v)
end)

-- ============================================================
-- PAGE: CONFIG
-- ============================================================
Section(pgConfig,"Config Manager")

-- simple save/load via _G table print (executors can't write files easily)
Button(pgConfig,"Save Config (Print ke Console)",function()
    local cfg={}
    for k,v in pairs(_G.VD) do
        if type(v)=="boolean" then cfg[k]=v end
    end
    print("[SouthMenu VD] Config:")
    for k,v in pairs(cfg) do print("  "..k.." = "..tostring(v)) end
end)
Button(pgConfig,"Reset Semua Toggle",function()
    for k,v in pairs(_G.VD) do
        if type(v)=="boolean" then _G.VD[k]=false end
    end
    toggleESP(false) toggleAimbot(false) toggleGod(false)
    setFullBright(false) setLowGrafik(false)
    print("[SouthMenu VD] Reset done.")
end)

Section(pgConfig,"Troll Players")
Toggle(pgConfig,"Hide Name",nil,false,function(v)
    _G.VD.HideName=v setHideName(v)
end)
Toggle(pgConfig,"Enable Speed Boost",nil,false,function(v)
    _G.VD.SpeedBoost=v
    applySpeed(v and _G.VD.SpeedVal or 16)
end)

-- ============================================================
-- DRAG (topbar = sidebar brand)
-- ============================================================
do
    local drag,ds,sp=false
    brand.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then
            drag=true ds=i.Position sp=main.Position
            i.Changed:Connect(function()
                if i.UserInputState==Enum.UserInputState.End then drag=false end
            end)
        end
    end)
    local di
    brand.InputChanged:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseMovement then di=i end
    end)
    UIS.InputChanged:Connect(function(i)
        if i==di and drag then
            local d=i.Position-ds
            main.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
        end
    end)
end

-- close / minimize top right
local topRight=Instance.new("Frame",main)
topRight.Size=UDim2.new(0,70,0,36)
topRight.Position=UDim2.new(1,-74,0,8)
topRight.BackgroundTransparency=1

local function mkTR(txt,x,bg,cb)
    local b=Instance.new("TextButton",topRight)
    b.Size=UDim2.new(0,30,0,24) b.Position=UDim2.new(0,x,0,0)
    b.BackgroundColor3=bg b.BorderSizePixel=0
    b.Text=txt b.TextColor3=Color3.new(1,1,1)
    b.TextSize=12 b.Font=Enum.Font.GothamBold
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,5)
    b.MouseButton1Click:Connect(cb)
    return b
end

local minimized=false
mkTR("—",0,Color3.fromRGB(50,50,50),function()
    minimized=not minimized
    TweenService:Create(main,TweenInfo.new(0.25),{
        Size=minimized and UDim2.new(0,680,0,52) or UDim2.new(0,680,0,540)
    }):Play()
end)
mkTR("✕",36,Color3.fromRGB(130,0,0),function() main.Visible=false end)

-- INSERT toggle
UIS.InputBegan:Connect(function(i,gp)
    if gp then return end
    if i.KeyCode==Enum.KeyCode.Insert then main.Visible=not main.Visible end
end)

-- default page
showPage("Exclusive")
tabBtns["Exclusive"].btn.BackgroundColor3=Color3.fromRGB(25,25,25)
tabBtns["Exclusive"].txt.TextColor3=Color3.new(1,1,1)

print("[SouthMenu VD] 🦈 Loaded — INSERT toggle | Owner: Otniel")
