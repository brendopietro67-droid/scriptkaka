local ctx=getgenv().OCtx
if not ctx then warn("[Outcome] core nao carregou") return end
local P,R,U,W,LP,ACC,TXT,DIM,CARD,OFF,LN,Cfg,mk,cr,st,PC,sec,div,tgl,sld,pls,updFOV=ctx.P,ctx.R,ctx.U,ctx.W,ctx.LP,ctx.ACC,ctx.TXT,ctx.DIM,ctx.CARD,ctx.OFF,ctx.LN,ctx.Cfg,ctx.mk,ctx.cr,ctx.st,ctx.PC,ctx.sec,ctx.div,ctx.tgl,ctx.sld,ctx.pls,ctx.updFOV
local restoreHitboxes,removeAllBoxes
local function isEnemy(plr)
    if plr.UserId==LP.UserId then return false end
    if Cfg.Aimbot.TeamCheck and LP.Team~=nil and plr.Team==LP.Team then return false end
    local ch=plr.Character; if not ch or ch==LP.Character then return false end
    local hu=ch:FindFirstChildOfClass("Humanoid"); return hu~=nil and hu.Health>0
end
ctx.isEnemy=isEnemy
sec(PC,"AIMBOT",8)
tgl(PC,"Ativar Aimbot",28,false,function(v) Cfg.Aimbot.On=v end)
sld(PC,"FOV",62,60,500,200,function(v) Cfg.Aimbot.FOV=v; updFOV() end)
sld(PC,"Suavidade",98,5,100,35,function(v) Cfg.Aimbot.Smooth=v end)
tgl(PC,"Team Check",134,true,function(v) Cfg.Aimbot.TeamCheck=v end)
pls(PC,"Alvo",168,{"Head","Torso"},"Head",function(v) Cfg.Aimbot.Part=v end)
tgl(PC,"Circulo FOV",202,true,function(v) Cfg.Aimbot.Circle=v; updFOV() end)
div(PC,240)
sec(PC,"HITBOX EXPANDER (INIMIGOS)",250)
tgl(PC,"Expandir Hitbox",270,false,function(v) Cfg.Hitbox.On=v; if not v then restoreHitboxes() end end)
pls(PC,"Escala",304,{5,10},5,function(v) Cfg.Hitbox.Scale=v; restoreHitboxes() end)
local bx=mk("TextButton",{Size=UDim2.new(1,-24,0,26),Position=UDim2.fromOffset(12,340),BackgroundColor3=OFF,Text="Caixa da hitbox: ON",Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=TXT,AutoButtonColor=false,ZIndex=15},PC); cr(bx,8)
bx.MouseButton1Click:Connect(function() Cfg.Hitbox.Box=not Cfg.Hitbox.Box; bx.Text="Caixa da hitbox: "..(Cfg.Hitbox.Box and "ON" or "OFF"); if not Cfg.Hitbox.Box then removeAllBoxes() end end)
local function getTarget()
    local cam=W.CurrentCamera; if not cam then return nil end
    local mc=LP.Character; if not mc then return nil end
    local myId=LP.UserId; local vp=cam.ViewportSize; local ctr=Vector2.new(vp.X*.5,vp.Y*.5); local maxD=Cfg.Aimbot.FOV*.5; local myT=LP.Team
    local best,bestD=nil,math.huge
    for _,plr in ipairs(P:GetPlayers()) do
        if plr.UserId~=myId and not (Cfg.Aimbot.TeamCheck and myT~=nil and plr.Team==myT) then
            local ch=plr.Character
            if ch and ch~=mc then
                local hu=ch:FindFirstChildOfClass("Humanoid")
                if hu and hu.Health>0 then
                    local pt=ch:FindFirstChild(Cfg.Aimbot.Part) or ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
                    if pt then
                        local sp,on=cam:WorldToViewportPoint(pt.Position)
                        if on and sp.Z>0 then
                            local d=(Vector2.new(sp.X,sp.Y)-ctr).Magnitude
                            if d<=maxD and d<bestD then best=pt; bestD=d end
                        end
                    end
                end
            end
        end
    end
    return best
end
local function hasLOS(part)
    local cam=W.CurrentCamera; if not cam then return false end
    local o=cam.CFrame.Position; local d=part.Position-o
    local rp=RaycastParams.new(); rp.FilterType=Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances={LP.Character,part.Parent,cam}
    return W:Raycast(o,d,rp)==nil
end
R:BindToRenderStep("OutcomeAim",Enum.RenderPriority.Camera.Value+1,function(dt)
    if not Cfg.Aimbot.On then return end
    local cam=W.CurrentCamera; if not cam then return end
    local t=getTarget(); if not t then return end
    if not hasLOS(t) then return end
    local pos=cam.CFrame.Position; local des=CFrame.lookAt(pos,t.Position); local a=math.clamp((Cfg.Aimbot.Smooth/100)*dt*60,0,1)
    cam.CFrame=cam.CFrame:Lerp(des,a)
end)
local saved,boxes={},{}
removeAllBoxes=function() for p,a in pairs(boxes) do pcall(function() a:Destroy() end); boxes[p]=nil end end
restoreHitboxes=function() for p,s in pairs(saved) do if p and p.Parent then pcall(function() p.Size=s end) end end; saved={}; removeAllBoxes() end
local function applyHB(plr)
    if not isEnemy(plr) then return end
    local ch=plr.Character
    for _,pn in ipairs({"Head","HumanoidRootPart","Torso"}) do
        local pt=ch:FindFirstChild(pn)
        if pt and pt:IsA("BasePart") then
            if not saved[pt] then saved[pt]=pt.Size end
            if Cfg.Hitbox.On then pt.Size=saved[pt]*Cfg.Hitbox.Scale else pt.Size=saved[pt] end
            if Cfg.Hitbox.Box then
                local ad=boxes[pt]
                if not ad or not ad.Parent then ad=mk("BoxHandleAdornment",{Adornee=pt,AlwaysOnTop=true,ZIndex=5,Transparency=.5,Color3=ACC},pt); boxes[pt]=ad end
                ad.Size=pt.Size
            elseif boxes[pt] then boxes[pt]:Destroy(); boxes[pt]=nil end
        end
    end
end
task.spawn(function() while true do task.wait(.15); if Cfg.Hitbox.On or Cfg.Hitbox.Box then for _,plr in ipairs(P:GetPlayers()) do applyHB(plr) end end end end)
P.PlayerAdded:Connect(function(plr) plr.CharacterAdded:Connect(function() task.wait(.5); applyHB(plr) end) end)
for _,plr in ipairs(P:GetPlayers()) do if plr~=LP then plr.CharacterAdded:Connect(function() task.wait(.5); applyHB(plr) end) end end
P.PlayerRemoving:Connect(function(plr) local ch=plr.Character; if ch then for _,d in ipairs(ch:GetDescendants()) do if d:IsA("BasePart") then saved[d]=nil; if boxes[d] then pcall(function() boxes[d]:Destroy() end); boxes[d]=nil end end end end end)
ctx.addDestroy(restoreHitboxes)
