local ctx=getgenv().OCtx
if not ctx then warn("[Outcome] core nao carregou") return end
local P,R,W,LP,ACC,TXT,DIM,PE,sec,tgl,isEnemy=ctx.P,ctx.R,ctx.W,ctx.LP,ctx.ACC,ctx.TXT,ctx.DIM,ctx.PE,ctx.sec,ctx.tgl,ctx.isEnemy
local ESP=ctx.Cfg.ESP
sec(PE,"ESP",8)
tgl(PE,"Ativar ESP",28,false,function(v) ESP.On=v end)
tgl(PE,"Skeleton",62,true,function(v) ESP.Skeleton=v end)
tgl(PE,"Box",96,true,function(v) ESP.Box=v end)
tgl(PE,"Vida",130,true,function(v) ESP.HP=v end)
tgl(PE,"Line",164,true,function(v) ESP.Line=v end)
tgl(PE,"Nome + Dist",198,true,function(v) ESP.Name=v end)
local Draw=Drawing or (getgenv and getgenv().Drawing)
if not Draw then warn("[Outcome] Drawing indisponivel") return end
local P15={{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}}
local P6={{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}
local pool={}
local function mkLn(c) local l=Draw.new("Line"); l.Thickness=1.5; l.Color=c or Color3.fromRGB(255,255,255); l.Transparency=0; l.Visible=false; return l end
local function mkTxt() local t=Draw.new("Text"); t.Size=13; t.Color=Color3.fromRGB(255,255,255); t.Center=true; t.Outline=true; t.Visible=false; return t end
local function mkSq() local s=Draw.new("Square"); s.Thickness=1; s.Filled=false; s.Color=Color3.fromRGB(255,255,255); s.Transparency=0; s.Visible=false; return s end
local function ensure(plr) local p=pool[plr]; if p then return p end; p={lines={}}; for i=1,20 do p.lines[i]=mkLn(ACC) end; p.box=mkSq(); p.hp=mkTxt(); p.nm=mkTxt(); p.snap=mkLn(Color3.fromRGB(255,255,255)); p.snap.Thickness=1; pool[plr]=p; return p end
local function hide(p) for _,l in ipairs(p.lines) do l.Visible=false end; p.box.Visible=false; p.hp.Visible=false; p.nm.Visible=false; p.snap.Visible=false end
local function proj(cam,pos) local s,on=cam:WorldToViewportPoint(pos); if not on or s.Z<=0 then return nil end; return Vector2.new(s.X,s.Y) end
R.RenderStepped:Connect(function()
    local cam=W.CurrentCamera; if not cam then return end; local vp=cam.ViewportSize
    if not ESP.On then for _,p in pairs(pool) do hide(p) end; return end
    for _,plr in ipairs(P:GetPlayers()) do
        if isEnemy(plr) then
            local ch=plr.Character; local p=ensure(plr)
            local r15=ch:FindFirstChild("UpperTorso")~=nil
            local prs=r15 and P15 or P6; local idx=0
            for _,pr in ipairs(prs) do
                local a=ch:FindFirstChild(pr[1]); local b=ch:FindFirstChild(pr[2])
                if a and b then
                    local pa=proj(cam,a.Position); local pb=proj(cam,b.Position)
                    if pa and pb then idx=idx+1; local l=p.lines[idx]; if l then l.From=pa; l.To=pb; l.Visible=ESP.Skeleton end end
                end
            end
            for i=idx+1,#p.lines do p.lines[i].Visible=false end
            local hd=ch:FindFirstChild("Head"); local hr=ch:FindFirstChild("HumanoidRootPart")
            if hd and hr then
                local ph=proj(cam,hd.Position+Vector3.new(0,hd.Size.Y/2,0)); local pf=proj(cam,hr.Position-Vector3.new(0,3,0))
                if ph and pf then
                    local x1=math.min(ph.X,pf.X)-20; local x2=math.max(ph.X,pf.X)+20; local y1=ph.Y; local y2=pf.Y
                    p.box.From=Vector2.new(x1,y1); p.box.To=Vector2.new(x2,y2); p.box.Visible=ESP.Box
                    local hu=ch:FindFirstChildOfClass("Humanoid")
                    if hu then
                        p.hp.Text=string.format("%d HP",math.floor(hu.Health)); p.hp.Position=Vector2.new(x2+6,(y1+y2)/2); p.hp.Visible=ESP.HP
                        local d=math.floor((cam.CFrame.Position-hd.Position).Magnitude)
                        p.nm.Text=plr.Name.." ["..d.."m]"; p.nm.Position=Vector2.new((x1+x2)/2,y1-16); p.nm.Visible=ESP.Name
                        p.snap.From=Vector2.new(vp.X/2,vp.Y); p.snap.To=Vector2.new((x1+x2)/2,y1); p.snap.Visible=ESP.Line
                    end
                end
            end
        else
            local p=pool[plr]; if p then hide(p) end
        end
    end
end)
local function clearPool()
    for _,p in pairs(pool) do
        pcall(function()
            for _,l in ipairs(p.lines) do l:Remove() end
            p.box:Remove(); p.hp:Remove(); p.nm:Remove(); p.snap:Remove()
        end)
    end
    pool={}
end
P.PlayerRemoving:Connect(function(plr) local p=pool[plr]; if p then pcall(function() for _,l in ipairs(p.lines) do l:Remove() end; p.box:Remove(); p.hp:Remove(); p.nm:Remove(); p.snap:Remove() end); pool[plr]=nil end end)
ctx.addDestroy(clearPool)
