-- RDpena FULL (ESP + Skeleton + HP + Weapon + Aimbot + HitFeedback + Sky + GunSound + Menu + DragList)
local P=game:GetService("Players")
local R=game:GetService("RunService")
local U=game:GetService("UserInputService")
local L=game:GetService("Lighting")
local LP=P.LocalPlayer
local CG=game:GetService("CoreGui")

-- SKY (black Sky + cloud dome)
local D={T="rbxassetid://10714362544",S=1500,C=Color3.fromRGB(255,200,200),Dome=nil,F=nil}
local function sky()
    if D.F then D.F:Destroy() end; D.F=nil; D.Dome=nil
    local o=L:FindFirstChild("BlackSky"); if o then o:Destroy() end
    local s=Instance.new("Sky"); s.Name="BlackSky"
    for _,f in ipairs({"SkyboxBk","SkyboxFt","SkyboxLf","SkyboxRt"}) do s[f]="rbxassetid://243660364" end
    s.SkyboxDn="rbxassetid://243664612"; s.SkyboxUp="rbxassetid://243664612"; s.SunTextureId=""; s.MoonTextureId=""; s.StarCount=0; s.Parent=L
    local c=workspace.CurrentCamera; if not c then return end
    local f=Instance.new("Folder"); f.Name="CloudDome"; f.Parent=c; D.F=f
    local d=Instance.new("Part"); d.Shape=Enum.PartType.Ball; d.Size=Vector3.new(D.S,D.S,D.S); d.Anchored=true
    d.CanCollide=false; d.CanTouch=false; d.CanQuery=false; d.CastShadow=false; d.Material=Enum.Material.SmoothPlastic
    d.Color=Color3.fromRGB(0,0,0); d.Transparency=0.98; d.Parent=f; D.Dome=d
    for _,face in ipairs({Enum.NormalId.Back,Enum.NormalId.Front,Enum.NormalId.Left,Enum.NormalId.Right,Enum.NormalId.Top,Enum.NormalId.Bottom}) do
        local t=Instance.new("Texture"); t.Texture=D.T; t.Face=face; t.StudsPerTileU=200; t.StudsPerTileV=200; t.Color3=D.C; t.Transparency=0.2; t.Parent=d
    end
end
local function rmsky() if D.F then D.F:Destroy() end; D.F=nil; D.Dome=nil; local o=L:FindFirstChild("BlackSky"); if o then o:Destroy() end end
pcall(sky)

local C={
    ESP=true, Aim=true, ShowRole=true, ShowDist=true, FillT=0.65, ShowHP=true, ShowWeapon=true, ShowSkeleton=true,
    Col={["мирный"]=Color3.fromRGB(80,200,120),["преступник"]=Color3.fromRGB(255,0,0),["полицейский"]=Color3.fromRGB(60,120,255),["unknown"]=Color3.fromRGB(200,200,200)},
    FOV=120, Smooth=0.05, Team=true, Wall=true, Max=500, SI=4, EI=3, Sens=1, AllRed=false, Sky=true,
    Gun=true, GId="rbxassetid://13452841346", GVol=2.5, GPitch=0.95, GInt=0.05, Hit=true, HVol=1
}
local aim, lock, fr = false, nil, 0
local vpC, vpS = nil, nil
local MM = (type(mousemoverel) == "function")

-- GUN SOUND
local lg, go, ho = 0, nil, {}
local function gun()
    if not C.Gun then return end
    local n=tick(); if n-lg<C.GInt then return end; lg=n
    if not go or not go.Parent then go=Instance.new("Sound"); go.Name="CustomGunSound"; go.Parent=CG end
    go.SoundId=C.GId; go.Volume=C.GVol; go.PlaybackSpeed=C.GPitch; go:Play()
end
local function hT(t) if ho[t] then return end; ho[t]=true; t.Activated:Connect(gun) end
local function hC(ch)
    if not ch then return end
    for _,c in ipairs(ch:GetChildren()) do if c:IsA("Tool") then hT(c) end end
    ch.ChildAdded:Connect(function(c) if c:IsA("Tool") then hT(c) end end)
end
if LP.Character then hC(LP.Character) end
LP.CharacterAdded:Connect(hC)

-- ROLE
local function role(p)
    if p.Team then local t=p.Team.Name:lower()
        if t:find("мир") or t:find("citizen") then return "мирный" end
        if t:find("преступ") or t:find("criminal") then return "преступник" end
        if t:find("полиц") or t:find("police") then return "полицейский" end
    end
    if p.TeamColor then local c=p.TeamColor.Name:lower()
        if c:find("red") then return "преступник" end
        if c:find("blue") then return "полицейский" end
        if c:find("green") then return "мирный" end
    end
    for _,n in ipairs({"Role","role","Team","team","Job","job"}) do
        local a=p:GetAttribute(n)
        if a then local s=tostring(a):lower()
            if s:find("мир") or s:find("citizen") then return "мирный" end
            if s:find("преступ") or s:find("criminal") then return "преступник" end
            if s:find("полиц") or s:find("police") then return "полицейский" end
        end
    end
    if p.Character then
        for _,c in ipairs(p.Character:GetChildren()) do
            if c:IsA("Tool") then local n=c.Name:lower()
                if n:find("gun") or n:find("pistol") or n:find("rifle") or n:find("knife") then return "преступник" end
            end
        end
    end
    if C.AllRed then return "преступник" end
    return "unknown"
end
local function diag()
    print("=== ROLE ===")
    for _,p in ipairs(P:GetPlayers()) do if p~=LP then
        print(p.Name,"Team:",p.Team and p.Team.Name or "nil")
        for k,v in pairs(p:GetAttributes()) do print(" ",k,v) end
    end end
    print("=== END ===")
end
local function held(p)
    if not p.Character then return nil end
    for _,c in ipairs(p.Character:GetChildren()) do if c:IsA("Tool") then return c end end
end

-- SKELETON
local sg=Instance.new("ScreenGui"); sg.Name="Skel"; sg.ResetOnSpawn=false; sg.Parent=CG
local sl={}
for i=1,120 do
    local f=Instance.new("Frame"); f.BackgroundColor3=Color3.fromRGB(255,150,150); f.BorderSizePixel=0; f.Visible=false; f.Parent=sg; sl[i]=f
end
local function ln(i,a,b)
    local l=sl[i]; if not l then return end
    if not a or not b then l.Visible=false; return end
    local d=b-a; local m=d.Magnitude
    if m<1 then l.Visible=false; return end
    l.Visible=true; l.Size=UDim2.new(0,m,0,1); l.Position=UDim2.new(0,a.X,0,a.Y); l.Rotation=math.deg(math.atan2(d.Y,d.X))
end
local function jt(ch)
    return {
        head=ch:FindFirstChild("Head"), up=ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso"), lo=ch:FindFirstChild("LowerTorso"),
        la=ch:FindFirstChild("LeftUpperArm") or ch:FindFirstChild("Left Arm"), ra=ch:FindFirstChild("RightUpperArm") or ch:FindFirstChild("Right Arm"),
        lh=ch:FindFirstChild("LeftLowerArm") or ch:FindFirstChild("LeftHand"), rh=ch:FindFirstChild("RightLowerArm") or ch:FindFirstChild("RightHand"),
        ll=ch:FindFirstChild("LeftUpperLeg") or ch:FindFirstChild("Left Leg"), rl=ch:FindFirstChild("RightUpperLeg") or ch:FindFirstChild("Right Leg"),
        lf=ch:FindFirstChild("LeftLowerLeg") or ch:FindFirstChild("LeftFoot"), rf=ch:FindFirstChild("RightLowerLeg") or ch:FindFirstChild("RightFoot")
    }
end
local function prj(c,w) local s=c:WorldToViewportPoint(w); if s.Z<=0 then return nil end; return Vector2.new(s.X,s.Y) end
local function skel(idx,ch,cam)
    local j=jt(ch); if not j.head or not j.up then return 0 end
    local function Q(x) if not x then return nil end; return prj(cam,x.Position) end
    local h,u,l,la,ra,lh,rh,ll,rl,lf,rf=Q(j.head),Q(j.up),Q(j.lo),Q(j.la),Q(j.ra),Q(j.lh),Q(j.rh),Q(j.ll),Q(j.rl),Q(j.lf),Q(j.rf)
    local t={{h,u},{u,la},{u,ra},{u,l},{l,ll},{l,rl},{la,lh},{ra,rh},{ll,lf},{rl,rf}}
    local n=0; for _,q in ipairs(t) do n+=1; ln(idx+n,q[1],q[2]) end; return n
end

-- ESP
local E={}
local function mkE(p)
    if p==LP or E[p] then return end
    local h=Instance.new("Highlight"); h.FillColor=Color3.fromRGB(255,60,60); h.FillTransparency=C.FillT
    h.OutlineColor=Color3.fromRGB(255,255,255); h.OutlineTransparency=0; h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop; h.Enabled=false; h.Parent=CG
    local b=Instance.new("BillboardGui"); b.Size=UDim2.new(0,180,0,64); b.AlwaysOnTop=true; b.Enabled=false; b.Parent=CG
    local l=Instance.new("TextLabel"); l.Size=UDim2.new(1,0,0,16); l.BackgroundTransparency=1; l.TextColor3=Color3.new(1,1,1); l.TextStrokeTransparency=0; l.Font=Enum.Font.GothamBold; l.TextSize=12; l.Parent=b
    local hb=Instance.new("Frame"); hb.Size=UDim2.new(1,-16,0,5); hb.Position=UDim2.new(0,8,0,18); hb.BackgroundColor3=Color3.fromRGB(25,25,25); hb.BackgroundTransparency=0.25; hb.BorderSizePixel=0; hb.Parent=b
    local hc=Instance.new("UICorner"); hc.CornerRadius=UDim.new(1,0); hc.Parent=hb
    local hf=Instance.new("Frame"); hf.Size=UDim2.new(1,0,1,0); hf.BackgroundColor3=Color3.fromRGB(80,220,100); hf.BorderSizePixel=0; hf.Parent=hb
    local fc=Instance.new("UICorner"); fc.CornerRadius=UDim.new(1,0); fc.Parent=hf
    local w=Instance.new("TextLabel"); w.Size=UDim2.new(1,0,0,14); w.Position=UDim2.new(0,0,0,25); w.BackgroundTransparency=1; w.TextColor3=Color3.fromRGB(255,230,150); w.TextStrokeTransparency=0.4; w.Font=Enum.Font.Gotham; w.TextSize=10; w.Parent=b
    local ic=Instance.new("ImageLabel"); ic.Size=UDim2.new(0,22,0,22); ic.Position=UDim2.new(1,-26,0,40); ic.BackgroundTransparency=1; ic.Visible=false; ic.Parent=b
    E[p]={H=h,B=b,L=l,HB=hb,HF=hf,W=w,I=ic}
end
local function kE(p) local o=E[p]; if o then o.H:Destroy(); o.B:Destroy(); E[p]=nil end end
local function upE()
    local mp=nil
    if LP.Character then local h=LP.Character:FindFirstChild("HumanoidRootPart"); if h then mp=h.Position end end
    local cam=workspace.CurrentCamera; local si=0
    for p,o in pairs(E) do
        local ch=p.Character; local hrp=ch and ch:FindFirstChild("HumanoidRootPart"); local hd=ch and ch:FindFirstChild("Head"); local hum=ch and ch:FindFirstChildOfClass("Humanoid")
        if hrp and hd and hum and C.ESP then
            local r=role(p); local col=C.Col[r] or C.Col.unknown
            o.H.Adornee=ch; o.H.FillColor=col; o.H.Enabled=true; o.B.Adornee=hd; o.B.Enabled=true
            local d=mp and math.floor((mp-hrp.Position).Magnitude) or 0
            local txt=""; if C.ShowRole then txt=r end; if C.ShowDist then txt=txt..(txt~="" and " | " or "")..d.."m" end
            o.L.Text=txt; o.L.TextColor3=col
            if C.ShowHP then
                o.HB.Visible=true
                local pc=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
                o.HF.Size=UDim2.new(pc,0,1,0)
                o.HF.BackgroundColor3=pc>0.6 and Color3.fromRGB(80,220,100) or pc>0.3 and Color3.fromRGB(255,200,60) or Color3.fromRGB(255,70,70)
            else o.HB.Visible=false end
            if C.ShowWeapon then
                local t=held(p); o.W.Text=t and t.Name or ""
                if t and t.TextureId and t.TextureId~="" then o.I.Image=t.TextureId; o.I.Visible=true else o.I.Visible=false end
            else o.W.Text=""; o.I.Visible=false end
            if C.ShowSkeleton and cam then si+=skel(si,ch,cam) end
        else
            o.H.Enabled=false; o.B.Enabled=false; o.HB.Visible=false; o.W.Text=""; o.I.Visible=false
        end
    end
    for i=si+1,#sl do if sl[i].Visible then sl[i].Visible=false end end
end

-- FOV
local fov
do
    local g=Instance.new("ScreenGui"); g.Name="FOV"; g.ResetOnSpawn=false; g.Parent=CG
    fov=Instance.new("Frame"); fov.BackgroundTransparency=1; fov.BorderSizePixel=0; fov.Size=UDim2.new(0,C.FOV*2,0,C.FOV*2); fov.Position=UDim2.new(0.5,-C.FOV,0.5,-C.FOV); fov.Parent=g
    local s=Instance.new("UIStroke"); s.Color=Color3.new(1,1,1); s.Thickness=2; s.Transparency=0.3; s.Parent=fov
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(1,0); c.Parent=fov
end
local function upF() if not fov then return end; fov.Visible=C.Aim; fov.Size=UDim2.new(0,C.FOV*2,0,C.FOV*2); fov.Position=UDim2.new(0.5,-C.FOV,0.5,-C.FOV) end

-- AIMBOT
local function cam() return workspace.CurrentCamera end
local function alive(ch) local h=ch and ch:FindFirstChildOfClass("Humanoid"); return h and h.Health>0 end
local function mate(p) if not C.Team then return false end; if not LP.Team then return false end; return p.Team==LP.Team end
local function los(tp)
    if not C.Wall then return true end
    local c=cam(); local o=c.CFrame.Position; local d=tp.Position-o
    local ig={LP.Character,tp.Parent}
    local rp=RaycastParams.new(); rp.FilterType=Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances=ig; rp.IgnoreWater=true
    return workspace:Raycast(o,d,rp)==nil
end
local function apart(ch) local h=ch:FindFirstChild("Head"); if h then return h end; return ch:FindFirstChild("HumanoidRootPart") end
local function body(ch) local h=ch:FindFirstChild("Head"); if h then return h end; local hr=ch:FindFirstChild("HumanoidRootPart"); if hr then return hr end; return ch:FindFirstChildWhichIsA("BasePart") end
local function pr(c,w) local s=c:WorldToViewportPoint(w); if s.Z<=0 then return nil end; return Vector2.new(s.X,s.Y) end
local function val(tp)
    if not tp or not tp.Parent then return false end
    if not alive(tp.Parent) then return false end
    if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        if (tp.Position-LP.Character.HumanoidRootPart.Position).Magnitude>C.Max then return false end
    end
    return los(tp)
end
local function find()
    local c=cam(); local vp=c.ViewportSize
    if not vpC or vpS~=vp then vpS=vp; vpC=vp/2 end
    local b,bd=nil,C.FOV
    for _,p in ipairs(P:GetPlayers()) do
        if p==LP or mate(p) then continue end
        local ch=p.Character; if not alive(ch) then continue end
        local ap=apart(ch); if not ap then continue end
        if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            if (ap.Position-LP.Character.HumanoidRootPart.Position).Magnitude>C.Max then continue end
        end
        local s=pr(c,ap.Position); if not s then continue end
        local d=(s-vpC).Magnitude
        if d<bd and los(ap) then b=ap; bd=d end
    end
    return b
end
local function tgt()
    if lock and val(lock) then return lock end
    lock=nil
    if fr%C.SI~=0 then return nil end
    local t=find(); if t then lock=t end
    return lock
end
local function aimf(tp)
    local c=cam(); local t=tp.Position; local cp=c.CFrame.Position
    if MM then
        local s=c:WorldToViewportPoint(t); if s.Z<=0 then return end
        local vp=c.ViewportSize; local ce=vp/2
        local dt=Vector2.new(s.X,s.Y)-ce
        local mp=U:GetMouseLocation(); local tc=ce-Vector2.new(mp.X,mp.Y)
        mousemoverel(tc.X,tc.Y)
        local sm=1-C.Smooth
        mousemoverel(dt.X*sm*0.15*C.Sens,dt.Y*sm*0.15*C.Sens)
    else
        local dir=(t-cp).Unit; local cd=c.CFrame.LookVector
        local dt=math.clamp(cd:Dot(dir),-1,1); local ag=math.acos(dt)
        if C.Smooth<=0.01 then c.CFrame=CFrame.lookAt(cp,cp+dir); return end
        local ms=math.rad(120*(1-C.Smooth)); local st=math.min(ag,ms)
        if ag<0.001 then c.CFrame=CFrame.lookAt(cp,cp+dir); return end
        local ax=cd:Cross(dir); if ax.Magnitude<0.001 then c.CFrame=CFrame.lookAt(cp,cp+dir); return end
        ax=ax.Unit; c.CFrame=CFrame.lookAt(cp,cp+CFrame.fromAxisAngle(ax,st)*cd)
    end
end

-- HIT FEEDBACK
local lh,ls,lc,sp,si={},{},0,{},0
local function snd(id,v)
    si+=1; local i=si%8; local s=sp[i]
    if not s then s=Instance.new("Sound"); s.Parent=CG; sp[i]=s end
    s.SoundId=id; s.Volume=(v or 1)*C.HVol; s:Play()
end
local function cry(pos)
    local f=workspace:FindFirstChild("HitCrystals")
    if not f then f=Instance.new("Folder"); f.Name="HitCrystals"; f.Parent=workspace end
    for i=1,6 do
        local p=Instance.new("Part"); p.Size=Vector3.new(0.4,0.4,0.4); p.Shape=Enum.PartType.Ball
        p.Material=Enum.Material.Neon; p.Color=Color3.fromRGB(120,220,255); p.Anchored=false; p.CanCollide=false; p.Massless=true; p.Position=pos; p.Parent=f
        local d=Vector3.new(math.random(-100,100)/100,math.random(20,100)/100,math.random(-100,100)/100).Unit
        p.AssemblyLinearVelocity=d*25
        task.delay(1.2,function() if p and p.Parent then p:Destroy() end end)
    end
end
local function hh(p)
    local ch=p.Character; if not ch then return false end
    local h=ch:FindFirstChild("Head"); local r=ch:FindFirstChild("HumanoidRootPart")
    if not h or not r then return false end
    local cp=workspace.CurrentCamera.CFrame.Position
    return (h.Position-cp).Magnitude<(r.Position-cp).Magnitude
end
local function hits()
    if not C.Hit then return end
    local n=tick(); if n-lc<0.08 then return end; lc=n
    for _,p in ipairs(P:GetPlayers()) do if p~=LP then
        local ch=p.Character
        if ch then
            local h=ch:FindFirstChildOfClass("Humanoid")
            if h then
                local pv=lh[p]; local ps=ls[p]; local hit=(pv and h.Health<pv)
                local st=h:GetState()
                if ps and st~=ps then
                    if st==Enum.HumanoidStateType.Dead or st==Enum.HumanoidStateType.Ragdoll or st==Enum.HumanoidStateType.FallingDown or st==Enum.HumanoidStateType.PlatformStanding then hit=true end
                end
                if hit then
                    local pt=body(ch)
                    if pt then snd("rbxassetid://13452841346",hh(p) and 1.5 or 0.8); cry(pt.Position) end
                end
                lh[p]=h.Health; ls[p]=st
            end
        end
    end end
end

for _,p in ipairs(P:GetPlayers()) do mkE(p) end
P.PlayerAdded:Connect(mkE); P.PlayerRemoving:Connect(kE)

-- DRAGGABLE PLAYER LIST
local lgui=Instance.new("ScreenGui"); lgui.Name="ESPList"; lgui.ResetOnSpawn=false; lgui.Enabled=false; lgui.Parent=CG
local lfr=Instance.new("Frame"); lfr.Size=UDim2.new(0,340,0,340); lfr.Position=UDim2.new(0.5,-170,0.5,-170); lfr.BackgroundColor3=Color3.fromRGB(18,18,24); lfr.BorderSizePixel=0; lfr.Parent=lgui
local lc1=Instance.new("UICorner"); lc1.CornerRadius=UDim.new(0,10); lc1.Parent=lfr
local lt=Instance.new("TextLabel"); lt.Size=UDim2.new(1,0,0,30); lt.BackgroundTransparency=1; lt.Text="ESP — Игроки"; lt.TextColor3=Color3.fromRGB(240,240,245); lt.Font=Enum.Font.GothamBold; lt.TextSize=15; lt.Parent=lfr
local drag,ds,sp0=false,Vector2.zero,UDim2.new()
lt.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true; ds=Vector2.new(i.Position.X,i.Position.Y); sp0=lfr.Position end end)
U.InputChanged:Connect(function(i)
    if drag and i.UserInputType==Enum.UserInputType.MouseMovement then
        local d=Vector2.new(i.Position.X,i.Position.Y)-ds
        lfr.Position=UDim2.new(sp0.X.Scale,sp0.X.Offset+d.X,sp0.Y.Scale,sp0.Y.Offset+d.Y)
    end
end)
U.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
local lsc=Instance.new("ScrollingFrame"); lsc.Size=UDim2.new(1,-16,1,-40); lsc.Position=UDim2.new(0,8,0,34); lsc.BackgroundTransparency=1; lsc.BorderSizePixel=0; lsc.ScrollBarThickness=4; lsc.CanvasSize=UDim2.new(0,0,0,0); lsc.AutomaticCanvasSize=Enum.AutomaticSize.Y; lsc.Parent=lfr
local function refr()
    for _,c in ipairs(lsc:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    local mp=nil; if LP.Character then local h=LP.Character:FindFirstChild("HumanoidRootPart"); if h then mp=h.Position end end
    local y=0
    for _,p in ipairs(P:GetPlayers()) do if p~=LP then
        local ch=p.Character; local hrp=ch and ch:FindFirstChild("HumanoidRootPart"); local hum=ch and ch:FindFirstChildOfClass("Humanoid")
        local d=(hrp and mp) and math.floor((mp-hrp.Position).Magnitude) or 0
        local r=Instance.new("Frame"); r.Size=UDim2.new(1,-8,0,48); r.Position=UDim2.new(0,4,0,y); r.BackgroundColor3=Color3.fromRGB(28,28,38); r.BorderSizePixel=0; r.Parent=lsc
        local rc=Instance.new("UICorner"); rc.CornerRadius=UDim.new(0,6); rc.Parent=r
        local n=Instance.new("TextLabel"); n.Size=UDim2.new(0.6,0,0,18); n.Position=UDim2.new(0,8,0,2); n.BackgroundTransparency=1; n.Text=p.Name; n.TextColor3=Color3.fromRGB(255,180,180); n.Font=Enum.Font.GothamBold; n.TextSize=12; n.TextXAlignment=Enum.TextXAlignment.Left; n.Parent=r
        local dn=Instance.new("TextLabel"); dn.Size=UDim2.new(0,60,0,18); dn.Position=UDim2.new(1,-70,0,2); dn.BackgroundTransparency=1; dn.Text=d.."m"; dn.TextColor3=Color3.fromRGB(200,200,200); dn.Font=Enum.Font.Gotham; dn.TextSize=11; dn.Parent=r
        local hp=Instance.new("TextLabel"); hp.Size=UDim2.new(0,70,0,18); hp.Position=UDim2.new(1,-80,0,24); hp.BackgroundTransparency=1; hp.Text=hum and (math.floor(hum.Health).." HP") or "—"; hp.TextColor3=Color3.fromRGB(180,255,180); hp.Font=Enum.Font.Gotham; hp.TextSize=11; hp.Parent=r
        local t=held(p)
        local wp=Instance.new("TextLabel"); wp.Size=UDim2.new(0.6,0,0,18); wp.Position=UDim2.new(0,8,0,24); wp.BackgroundTransparency=1; wp.Text="Оружие: "..(t and t.Name or "—"); wp.TextColor3=Color3.fromRGB(255,230,150); wp.Font=Enum.Font.Gotham; wp.TextSize=11; wp.Parent=r
        y+=52
    end end
    lsc.CanvasSize=UDim2.new(0,0,0,y)
end
refr()
task.spawn(function() while true do task.wait(1); if lgui.Enabled then refr() end end end)

-- RDpena MENU
local K={bg=Color3.fromRGB(14,14,18),side=Color3.fromRGB(18,18,24),card=Color3.fromRGB(26,26,34),acc=Color3.fromRGB(220,60,90),txt=Color3.fromRGB(240,240,245),sub=Color3.fromRGB(140,140,155),red=Color3.fromRGB(200,50,70),blue=Color3.fromRGB(50,100,220)}
local ui=Instance.new("ScreenGui"); ui.Name="RDpenaUI"; ui.ResetOnSpawn=false; ui.Parent=CG
local mf=Instance.new("Frame"); mf.Size=UDim2.new(0,720,0,460); mf.Position=UDim2.new(0.5,-360,0.5,-230); mf.BackgroundColor3=K.bg; mf.BorderSizePixel=0; mf.Parent=ui
local mc=Instance.new("UICorner"); mc.CornerRadius=UDim.new(0,12); mc.Parent=mf
local ms=Instance.new("UIStroke"); ms.Color=Color3.fromRGB(40,40,55); ms.Thickness=1; ms.Parent=mf
local sd=Instance.new("Frame"); sd.Size=UDim2.new(0,170,1,0); sd.BackgroundColor3=K.side; sd.BorderSizePixel=0; sd.Parent=mf
local sc=Instance.new("UICorner"); sc.CornerRadius=UDim.new(0,12); sc.Parent=sd
local lo=Instance.new("Frame"); lo.Size=UDim2.new(0,34,0,34); lo.Position=UDim2.new(0,12,0,12); lo.BackgroundColor3=K.acc; lo.BorderSizePixel=0; lo.Parent=sd
local loc=Instance.new("UICorner"); loc.CornerRadius=UDim.new(0,8); loc.Parent=lo
local ltx=Instance.new("TextLabel"); ltx.Size=UDim2.fromScale(1,1); ltx.BackgroundTransparency=1; ltx.Text="R"; ltx.TextColor3=K.txt; ltx.Font=Enum.Font.GothamBlack; ltx.TextSize=20; ltx.Parent=lo
local br=Instance.new("TextLabel"); br.Size=UDim2.new(0,110,0,34); br.Position=UDim2.new(0,54,0,12); br.BackgroundTransparency=1; br.Text="RDpena"; br.TextColor3=K.txt; br.Font=Enum.Font.GothamBold; br.TextSize=17; br.TextXAlignment=Enum.TextXAlignment.Left; br.Parent=sd
local cats={"Combat","Render","Player","Util"}; local cf={}; local cy=70
for _,nm in ipairs(cats) do
    local b=Instance.new("TextButton"); b.Size=UDim2.new(1,-16,0,34); b.Position=UDim2.new(0,8,0,cy); b.BackgroundTransparency=1; b.Text="  "..nm; b.TextColor3=K.sub; b.Font=Enum.Font.GothamBold; b.TextSize=14; b.TextXAlignment=Enum.TextXAlignment.Left; b.Parent=sd
    cf[nm]=b; cy+=40
end
local tp=Instance.new("Frame"); tp.Size=UDim2.new(1,-170,0,48); tp.Position=UDim2.new(0,170,0,0); tp.BackgroundTransparency=1; tp.Parent=mf
local sr=Instance.new("TextBox"); sr.Size=UDim2.new(0,300,0,32); sr.Position=UDim2.new(0,16,0,8); sr.BackgroundColor3=K.card; sr.BorderSizePixel=0; sr.PlaceholderText="Поиск..."; sr.Text=""; sr.TextColor3=K.txt; sr.Font=Enum.Font.Gotham; sr.TextSize=14; sr.TextXAlignment=Enum.TextXAlignment.Left; sr.Parent=tp
local src=Instance.new("UICorner"); src.CornerRadius=UDim.new(0,8); src.Parent=sr
local spd=Instance.new("UIPadding"); spd.PaddingLeft=UDim.new(0,12); spd.Parent=sr
local ct=Instance.new("ScrollingFrame"); ct.Size=UDim2.new(1,-170,1,-48); ct.Position=UDim2.new(0,170,0,48); ct.BackgroundTransparency=1; ct.BorderSizePixel=0; ct.ScrollBarThickness=4; ct.CanvasSize=UDim2.new(0,0,0,0); ct.AutomaticCanvasSize=Enum.AutomaticSize.Y; ct.Plocal cpd=Instance.new("UIPadding"); cpd.PaddingLeft=UDim.new(0,16); cpd.PaddingRight=UDim.new(0,16); cpd.PaddingTop=UDim.new(0,8); cpd.PaddingBottom=UDim.new(0,16); cpd.Parent=ct
local gr=Instance.new("UIGridLayout"); gr.CellSize=UDim2.new(0.5,-6,0,72); gr.CellPadding=UDim2.new(0,12,0,12); gr.SortOrder=Enum.SortOrder.LayoutOrder; gr.Parent=ct
local cards={}
local function add(cat,title,desc,get,set)
    local c=Instance.new("Frame"); c.BackgroundColor3=K.card; c.BorderSizePixel=0; c.Parent=ct
    local cc=Instance.new("UICorner"); cc.CornerRadius=UDim.new(0,10); cc.Parent=c
    local g=Instance.new("UIGradient"); g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,K.red),ColorSequenceKeypoint.new(1,K.blue)}); g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(1,0.55)}); g.Rotation=25; g.Parent=c
    local ol=Instance.new("UIStroke"); ol.Color=Color3.fromRGB(80,80,100); ol.Thickness=1; ol.Parent=c
    local tl=Instance.new("TextLabel"); tl.Size=UDim2.new(1,-16,0,26); tl.Position=UDim2.new(0,8,0,6); tl.BackgroundTransparency=1; tl.Text=title; tl.TextColor3=K.txt; tl.Font=Enum.Font.GothamBold; tl.TextSize=14; tl.TextXAlignment=Enum.TextXAlignment.Left; tl.Parent=c
    local dl=Instance.new("TextLabel"); dl.Size=UDim2.new(1,-16,0,26); dl.Position=UDim2.new(0,8,0,32); dl.BackgroundTransparency=1; dl.Text=desc; dl.TextColor3=K.txt; dl.TextTransparency=0.35; dl.Font=Enum.Font.Gotham; dl.TextSize=11; dl.TextXAlignment=Enum.TextXAlignment.Left; dl.TextWrapped=true; dl.Parent=c
    local btn=Instance.new("TextButton"); btn.Size=UDim2.fromScale(1,1); btn.BackgroundTransparency=1; btn.Text=""; btn.Parent=c
    btn.MouseButton1Click:Connect(function()
        set(not get())
        ol.Color=get() and K.acc or Color3.fromRGB(80,80,100)
        if title=="ESP" then lgui.Enabled=C.ESP; refr() end
    end)
    table.insert(cards,{cat=cat,frame=c,title=title})
    ol.Color=get() and K.acc or Color3.fromRGB(80,80,100)
end
add("Combat","Aimbot","Наводит прицел",function() return C.Aim end,function(v) C.Aim=v end)
add("Combat","WallCheck","Не наводит через стены",function() return C.Wall end,function(v) C.Wall=v end)
add("Combat","All Red","Красит всех в красный",function() return C.AllRed end,function(v) C.AllRed=v end)
add("Combat","Hit Feedback","Звук и кристаллы",function() return C.Hit end,function(v) C.Hit=v end)
add("Combat","Gun Sound","Звук выстрела",function() return C.Gun end,function(v) C.Gun=v end)
add("Render","ESP","Подсветка + список",function() return C.ESP end,function(v) C.ESP=v end)
add("Render","Sky","Чёрное небо",function() return C.Sky end,function(v) C.Sky=v; if v then pcall(sky) else rmsky() end end)
add("Player","Team Check","Игнорировать тиммейтов",function() return C.Team end,function(v) C.Team=v end)
add("Util","Diagnostic","Вывод ролей (F8)",function() return false end,function() diag() end)
local function filter(q)
    q=(q or ""):lower()
    for _,c in ipairs(cards) do
        if q=="" or c.title:lower():find(q,1,true) or c.cat:lower():find(q,1,true) then c.frame.Visible=true else c.frame.Visible=false end
    end
end
sr:GetPropertyChangedSignal("Text"):Connect(function() filter(sr.Text) end)
for nm,b in pairs(cf) do
    b.MouseButton1Click:Connect(function()
        for _,c in ipairs(cards) do c.frame.Visible=(c.cat==nm) end
        sr.Text=""
    end)
end
U.InputBegan:Connect(function(i,gp)
    if i.UserInputType==Enum.UserInputType.MouseButton2 and not gp then aim=true end
    if i.KeyCode==Enum.KeyCode.RightShift then mf.Visible=not mf.Visible end
    if i.KeyCode==Enum.KeyCode.F8 then diag() end
end)
U.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton2 then aim=false end
end)
R.RenderStepped:Connect(function()
    fr+=1
    if C.Aim and aim then local t=tgt(); if t then aimf(t) end end
    if fr%C.EI==0 then upE() end
    hits()
    upF()
    if D.Dome and D.Dome.Parent then
        local c=workspace.CurrentCamera
        if c then D.Dome.CFrame=CFrame.new(c.CFrame.Position) end
    end
end)
print("[RDpena] loaded.")
