local P=game:GetService("Players") local R=game:GetService("RunService") local U=game:GetService("UserInputService") local L=game:GetService("Lighting") local LP=P.LocalPlayer local CG=game:GetService("CoreGui")
_G.RD=_G.RD or {} local RD=_G.RD

-- SKY
RD.D={T="rbxassetid://10714362544",S=1500,C=Color3.fromRGB(255,200,200)}
function RD.sky()
    local o=L:FindFirstChild("BlackSky") if o then o:Destroy() end
    local s=Instance.new("Sky") s.Name="BlackSky"
    for _,f in ipairs({"SkyboxBk","SkyboxFt","SkyboxLf","SkyboxRt"}) do s[f]="rbxassetid://243660364" end
    s.SkyboxDn="rbxassetid://243664612" s.SkyboxUp="rbxassetid://243664612" s.SunTextureId="" s.MoonTextureId="" s.StarCount=0 s.Parent=L
    local c=workspace.CurrentCamera if not c then return end
    local old=c:FindFirstChild("CloudDome") if old then old:Destroy() end
    local f=Instance.new("Folder") f.Name="CloudDome" f.Parent=c
    local d=Instance.new("Part") d.Shape=Enum.PartType.Ball d.Size=Vector3.new(RD.D.S,RD.D.S,RD.D.S) d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false d.CastShadow=false d.Material=Enum.Material.SmoothPlastic d.Color=Color3.fromRGB(0,0,0) d.Transparency=0.98 d.Parent=f
    for _,face in ipairs({Enum.NormalId.Back,Enum.NormalId.Front,Enum.NormalId.Left,Enum.NormalId.Right,Enum.NormalId.Top,Enum.NormalId.Bottom}) do
        local t=Instance.new("Texture") t.Texture=RD.D.T t.Face=face t.StudsPerTileU=200 t.StudsPerTileV=200 t.Color3=RD.D.C t.Transparency=0.2 t.Parent=d
    end
    RD.dome=d
end
function RD.rmsky() local o=L:FindFirstChild("BlackSky") if o then o:Destroy() end local c=workspace.CurrentCamera if c then local f=c:FindFirstChild("CloudDome") if f then f:Destroy() end end RD.dome=nil end
pcall(RD.sky)

RD.C={ESP=true,Aim=true,ShowRole=true,ShowDist=true,FillT=0.65,ShowHP=true,ShowWeapon=true,ShowSkeleton=true,
Col={["мирный"]=Color3.fromRGB(80,200,120),["преступник"]=Color3.fromRGB(255,0,0),["полицейский"]=Color3.fromRGB(60,120,255),["unknown"]=Color3.fromRGB(200,200,200)},
FOV=120,Smooth=0.05,Team=true,Wall=true,Max=500,SI=4,EI=3,Sens=1,AllRed=false,Sky=true,Gun=true,GId="rbxassetid://13452841346",GVol=2.5,GPitch=0.95,GInt=0.05,Hit=true,HVol=1}
local C=RD.C
RD.aim=false RD.lock=nil RD.fr=0
local vpC,vpS=nil,nil local MM=(type(mousemoverel)=="function")

-- GUN SOUND
local lg,go,ho=0,nil,{}
local function gun()
    if not C.Gun then return end local n=tick() if n-lg<C.GInt then return end lg=n
    if not go or not go.Parent then go=Instance.new("Sound") go.Name="CustomGunSound" go.Parent=CG end
    go.SoundId=C.GId go.Volume=C.GVol go.PlaybackSpeed=C.GPitch go:Play()
end
local function hT(t) if ho[t] then return end ho[t]=true t.Activated:Connect(gun) end
local function hC(ch) if not ch then return end for _,c in ipairs(ch:GetChildren()) do if c:IsA("Tool") then hT(c) end end ch.ChildAdded:Connect(function(c) if c:IsA("Tool") then hT(c) end end) end
if LP.Character then hC(LP.Character) end LP.CharacterAdded:Connect(hC)

-- ROLE
function RD.role(p)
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
    for _,n in ipairs({"Role","role","Team","team","Job","job"}) do local a=p:GetAttribute(n)
        if a then local s=tostring(a):lower()
            if s:find("мир") or s:find("citizen") then return "мирный" end
            if s:find("преступ") or s:find("criminal") then return "преступник" end
            if s:find("полиц") or s:find("police") then return "полицейский" end
        end
    end
    if p.Character then for _,c in ipairs(p.Character:GetChildren()) do
        if c:IsA("Tool") then local n=c.Name:lower()
            if n:find("gun") or n:find("pistol") or n:find("rifle") or n:find("knife") then return "преступник" end
        end
    end end
    if C.AllRed then return "преступник" end
    return "unknown"
end
function RD.diag()
    print("=== ROLE ===")
    for _,p in ipairs(P:GetPlayers()) do if p~=LP then
        print(p.Name,"Team:",p.Team and p.Team.Name or "nil")
        for k,v in pairs(p:GetAttributes()) do print(" ",k,v) end
    end end
    print("=== END ===")
end
function RD.tool(p)
    if not p.Character then return nil end
    for _,c in ipairs(p.Character:GetChildren()) do if c:IsA("Tool") then return c end end
end

-- SKELETON
local sg=Instance.new("ScreenGui") sg.Name="Skel" sg.ResetOnSpawn=false sg.Parent=CG
local sl={}
for i=1,120 do local f=Instance.new("Frame") f.BackgroundColor3=Color3.fromRGB(255,150,150) f.BorderSizePixel=0 f.Visible=false f.Parent=sg sl[i]=f end
local function ln(i,a,b)
    local l=sl[i] if not l then return end
    if not a or not b then l.Visible=false return end
    local d=b-a local m=d.Magnitude
    if m<1 then l.Visible=false return end
    l.Visible=true l.Size=UDim2.new(0,m,0,1) l.Position=UDim2.new(0,a.X,0,a.Y) l.Rotation=math.deg(math.atan2(d.Y,d.X))
end
local function jt(ch)
    return{head=ch:FindFirstChild("Head"),up=ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso"),lo=ch:FindFirstChild("LowerTorso"),la=ch:FindFirstChild("LeftUpperArm") or ch:FindFirstChild("Left Arm"),ra=ch:FindFirstChild("RightUpperArm") or ch:FindFirstChild("Right Arm"),lh=ch:FindFirstChild("LeftLowerArm") or ch:FindFirstChild("LeftHand"),rh=ch:FindFirstChild("RightLowerArm") or ch:FindFirstChild("RightHand"),ll=ch:FindFirstChild("LeftUpperLeg") or ch:FindFirstChild("Left Leg"),rl=ch:FindFirstChild("RightUpperLeg") or ch:FindFirstChild("Right Leg"),lf=ch:FindFirstChild("LeftLowerLeg") or ch:FindFirstChild("LeftFoot"),rf=ch:FindFirstChild("RightLowerLeg") or ch:FindFirstChild("RightFoot")}
end
local function prj(c,w) local s=c:WorldToViewportPoint(w) if s.Z<=0 then return nil end return Vector2.new(s.X,s.Y) end
local function skel(idx,ch,cam)
    local j=jt(ch) if not j.head or not j.up then return 0 end
    local function Q(x) if not x then return nil end return prj(cam,x.Position) end
    local h,u,l,la,ra,lh,rh,ll,rl,lf,rf=Q(j.head),Q(j.up),Q(j.lo),Q(j.la),Q(j.ra),Q(j.lh),Q(j.rh),Q(j.ll),Q(j.rl),Q(j.lf),Q(j.rf)
    local t={{h,u},{u,la},{u,ra},{u,l},{l,ll},{l,rl},{la,lh},{ra,rh},{ll,lf},{rl,rf}}
    local n=0 for _,q in ipairs(t) do n+=1 ln(idx+n,q[1],q[2]) end return n
end

-- ESP
local E={}
RD.E=E
local function mkE(p)
    if p==LP or E[p] then return end
    local h=Instance.new("Highlight") h.FillColor=Color3.fromRGB(255,60,60) h.FillTransparency=C.FillT h.OutlineColor=Color3.fromRGB(255,255,255) h.OutlineTransparency=0 h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop h.Enabled=false h.Parent=CG
    local b=Instance.new("BillboardGui") b.Size=UDim2.new(0,180,0,64) b.AlwaysOnTop=true b.Enabled=false b.Parent=CG
    local l=Instance.new("TextLabel") l.Size=UDim2.new(1,0,0,16) l.BackgroundTransparency=1 l.TextColor3=Color3.new(1,1,1) l.TextStrokeTransparency=0 l.Font=Enum.Font.GothamBold l.TextSize=12 l.Parent=b
    local hb=Instance.new("Frame") hb.Size=UDim2.new(1,-16,0,5) hb.Position=UDim2.new(0,8,0,18) hb.BackgroundColor3=Color3.fromRGB(25,25,25) hb.BackgroundTransparency=0.25 hb.BorderSizePixel=0 hb.Parent=b
    local hc=Instance.new("UICorner") hc.CornerRadius=UDim.new(1,0) hc.Parent=hb
    local hf=Instance.new("Frame") hf.Size=UDim2.new(1,0,1,0) hf.BackgroundColor3=Color3.fromRGB(80,220,100) hf.BorderSizePixel=0 hf.Parent=hb
    local fc=Instance.new("UICorner") fc.CornerRadius=UDim.new(1,0) fc.Parent=hf
    local w=Instance.new("TextLabel") w.Size=UDim2.new(1,0,0,14) w.Position=UDim2.new(0,0,0,25) w.BackgroundTransparency=1 w.TextColor3=Color3.fromRGB(255,230,150) w.TextStrokeTransparency=0.4 w.Font=Enum.Font.Gotham w.TextSize=10 w.Parent=b
    local ic=Instance.new("ImageLabel") ic.Size=UDim2.new(0,22,0,22) ic.Position=UDim2.new(1,-26,0,40) ic.BackgroundTransparency=1 ic.Visible=false ic.Parent=b
    E[p]={H=h,B=b,L=l,HB=hb,HF=hf,W=w,I=ic}
end
local function kE(p) local o=E[p] if o then o.H:Destroy() o.B:Destroy() E[p]=nil end end
function RD.upE()
    local mp=nil if LP.Character then local h=LP.Character:FindFirstChild("HumanoidRootPart") if h then mp=h.Position end end
    local cam=workspace.CurrentCamera local si=0
    for p,o in pairs(E) do
        local ch=p.Character local hrp=ch and ch:FindFirstChild("HumanoidRootPart") local hd=ch and ch:FindFirstChild("Head") local hum=ch and ch:FindFirstChildOfClass("Humanoid")
        if hrp and hd and hum and C.ESP then
            local r=RD.role(p) local col=C.Col[r] or C.Col.unknown
            o.H.Adornee=ch o.H.FillColor=col o.H.Enabled=true o.B.Adornee=hd o.B.Enabled=true
            local d=mp and math.floor((mp-hrp.Position).Magnitude) or 0
            local txt="" if C.ShowRole then txt=r end if C.ShowDist then txt=txt..(txt~="" and " | " or "")..d.."m" end
            o.L.Text=txt o.L.TextColor3=col
            if C.ShowHP then o.HB.Visible=true local pc=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1) o.HF.Size=UDim2.new(pc,0,1,0) o.HF.BackgroundColor3=pc>0.6 and Color3.fromRGB(80,220,100) or pc>0.3 and Color3.fromRGB(255,200,60) or Color3.fromRGB(255,70,70) else o.HB.Visible=false end
            if C.ShowWeapon then local t=RD.tool(p) o.W.Text=t and t.Name or "" if t and t.TextureId and t.TextureId~="" then o.I.Image=t.TextureId o.I.Visible=true else o.I.Visible=false end else o.W.Text="" o.I.Visible=false end
            if C.ShowSkeleton and cam then si+=skel(si,ch,cam) end
        else o.H.Enabled=false o.B.Enabled=false o.HB.Visible=false o.W.Text="" o.I.Visible=false end
    end
    for i=si+1,#sl do if sl[i].Visible then sl[i].Visible=false end end
end

-- FOV
local fov
do local g=Instance.new("ScreenGui") g.Name="FOV" g.ResetOnSpawn=false g.Parent=CG
    fov=Instance.new("Frame") fov.BackgroundTransparency=1 fov.BorderSizePixel=0 fov.Size=UDim2.new(0,C.FOV*2,0,C.FOV*2) fov.Position=UDim2.new(0.5,-C.FOV,0.5,-C.FOV) fov.Parent=g
    local s=Instance.new("UIStroke") s.Color=Color3.new(1,1,1) s.Thickness=2 s.Transparency=0.3 s.Parent=fov
    local c=Instance.new("UICorner") c.CornerRadius=UDim.new(1,0) c.Parent=fov
end
local function upF() if not fov then return end fov.Visible=C.Aim fov.Size=UDim2.new(0,C.FOV*2,0,C.FOV*2) fov.Position=UDim2.new(0.5,-C.FOV,0.5,-C.FOV) end

-- AIMBOT
local function cam() return workspace.CurrentCamera end
local function alive(ch) local h=ch and ch:FindFirstChildOfClass("Humanoid") return h and h.Health>0 end
local function mate(p) if not C.Team then return false end if not LP.Team then return false end return p.Team==LP.Team end
local function los(tp)
    if not C.Wall then return true end
    local c=cam() local o=c.CFrame.Position local d=tp.Position-o
    local ig={LP.Character,tp.Parent}
    local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances=ig rp.IgnoreWater=true
    return workspace:Raycast(o,d,rp)==nil
end
local function apart(ch) local h=ch:FindFirstChild("Head") if h then return h end return ch:FindFirstChild("HumanoidRootPart") end
local function body(ch) local h=ch:FindFirstChild("Head") if h then return h end local hr=ch:FindFirstChild("HumanoidRootPart") if hr then return hr end return ch:FindFirstChildWhichIsA("BasePart") end
local function pr(c,w) local s=c:WorldToViewportPoint(w) if s.Z<=0 then return nil end return Vector2.new(s.X,s.Y) end
local function val(tp)
    if not tp or not tp.Parent then return false end
    if not alive(tp.Parent) then return false end
    if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        if (tp.Position-LP.Character.HumanoidRootPart.Position).Magnitude>C.Max then return false end
    end
    return los(tp)
end
local function find()
    local c=cam() local vp=c.ViewportSize
    if not vpC or vpS~=vp then vpS=vp vpC=vp/2 end
    local b,bd=nil,C.FOV
    for _,p in ipairs(P:GetPlayers()) do
        if p==LP or mate(p) then continue end
        local ch=p.Character if not alive(ch) then continue end
        local ap=apart(ch) if not ap then continue end
        if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            if (ap.Position-LP.Character.HumanoidRootPart.Position).Magnitude>C.Max then continue end
        end
        local s=pr(c,ap.Position) if not s then continue end
        local d=(s-vpC).Magnitude
        if d<bd and los(ap) then b=ap bd=d end
    end
    return b
end
local function tgt()
    if RD.lock and val(RD.lock) then return RD.lock end
    RD.lock=nil
    if RD.fr%C.SI~=0 then return nil end
    local t=find() if t then RD.lock=t end
    return RD.lock
end
local function aim(tp)
    local c=cam() local t=tp.Position local cp=c.CFrame.Position
    if MM then
        local s=c:WorldToViewportPoint(t) if s.Z<=0 then return end
        local vp=c.ViewportSize local ce=vp/2
        local dt=Vector2.new(s.X,s.Y)-ce
        local mp=U:GetMouseLocation() local tc=ce-Vector2.new(mp.X,mp.Y)
        mousemoverel(tc.X,tc.Y)
        local sm=1-C.Smooth
        mousemoverel(dt.X*sm*0.15*C.Sens,dt.Y*sm*0.15*C.Sens)
    else
        local dir=(t-cp).Unit local cd=c.CFrame.LookVector
        local dt=math.clamp(cd:Dot(dir),-1,1) local ag=math.acos(dt)
        if C.Smooth<=0.01 then c.CFrame=CFrame.lookAt(cp,cp+dir) return end
        local ms=math.rad(120*(1-C.Smooth)) local st=math.min(ag,ms)
        if ag<0.001 then c.CFrame=CFrame.lookAt(cp,cp+dir) return end
        local ax=cd:Cross(dir) if ax.Magnitude<0.001 then c.CFrame=CFrame.lookAt(cp,cp+dir) return end
        ax=ax.Unit c.CFrame=CFrame.lookAt(cp,cp+CFrame.fromAxisAngle(ax,st)*cd)
    end
end

-- HIT
local lh,ls,lc,sp,si={},{},0,{},0
local function snd(id,v) si+=1 local i=si%8 local s=sp[i] if not s then s=Instance.new("Sound") s.Parent=CG sp[i]=s end s.SoundId=id s.Volume=(v or 1)*C.HVol s:Play() end
local function cry(pos)
    local f=workspace:FindFirstChild("HitCrystals") if not f then f=Instance.new("Folder") f.Name="HitCrystals" f.Parent=workspace end
    for i=1,6 do local p=Instance.new("Part") p.Size=Vector3.new(0.4,0.4,0.4) p.Shape=Enum.PartType.Ball p.Material=Enum.Material.Neon p.Color=Color3.fromRGB(120,220,255) p.Anchored=false p.CanCollide=false p.Massless=true p.Position=pos p.Parent=f
        local d=Vector3.new(math.random(-100,100)/100,math.random(20,100)/100,math.random(-100,100)/100).Unit p.AssemblyLinearVelocity=d*25
        task.delay(1.2,function() if p and p.Parent then p:Destroy() end end)
    end
end
local function hh(p)
    local ch=p.Character if not ch then return false end
    local h=ch:FindFirstChild("Head") local r=ch:FindFirstChild("HumanoidRootPart") if not h or not r then return false end
    local cp=workspace.CurrentCamera.CFrame.Position return (h.Position-cp).Magnitude<(r.Position-cp).Magnitude
end
local function hits()
    if not C.Hit then return end local n=tick() if n-lc<0.08 then return end lc=n
    for _,p in ipairs(P:GetPlayers()) do if p~=LP then
        local ch=p.Character if ch then local h=ch:FindFirstChildOfClass("Humanoid") if h then
            local pv=lh[p] local ps=ls[p] local hit=(pv and h.Health<pv)
            local st=h:GetState()
            if ps and st~=ps then
                if st==Enum.HumanoidStateType.Dead or st==Enum.HumanoidStateType.Ragdoll or st==Enum.HumanoidStateType.FallingDown or st==Enum.HumanoidStateType.PlatformStanding then hit=true end
            end
            if hit then local pt=body(ch) if pt then snd("rbxassetid://13452841346",hh(p) and 1.5 or 0.8) cry(pt.Position) end end
            lh[p]=h.Health ls[p]=st
        end end
    end end
end

for _,p in ipairs(P:GetPlayers()) do mkE(p) end
P.PlayerAdded:Connect(mkE) P.PlayerRemoving:Connect(kE)

R.RenderStepped:Connect(function()
    RD.fr+=1
    if C.Aim and RD.aim then local t=tgt() if t then aim(t) end end
    if RD.fr%C.EI==0 then RD.upE() end
    hits() upF()
    if RD.dome and RD.dome.Parent then local c=workspace.CurrentCamera if c then RD.dome.CFrame=CFrame.new(c.CFrame.Position) end end
end)

U.InputBegan:Connect(function(i,gp)
    if i.UserInputType==Enum.UserInputType.MouseButton2 and not gp then RD.aim=true end
    if i.KeyCode==Enum.KeyCode.RightShift then if RD.toggle then RD.toggle() end end
    if i.KeyCode==Enum.KeyCode.F8 then RD.diag() end
end)
U.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton2 then RD.aim=false end end)
print("[RDpena] part1 ok")