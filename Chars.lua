local ctx=getgenv().OCtx
if not ctx then warn("[Outcome] core nao carregou") return end
local P,TCS,RS,HS,LP,ACC,TXT,DIM,CARD,LN,PK,mk,cr,st,sec=ctx.P,ctx.TCS,ctx.RS,ctx.HS,ctx.LP,ctx.ACC,ctx.TXT,ctx.DIM,ctx.CARD,ctx.LN,ctx.PK,ctx.mk,ctx.cr,ctx.st,ctx.sec
local Cfg=ctx.Cfg
sec(PK,"SKINS",8)
local ib=mk("TextBox",{Size=UDim2.new(1,-76,0,28),Position=UDim2.fromOffset(12,30),BackgroundColor3=Color3.fromRGB(30,28,40),Text="",PlaceholderText="Nome do char...",Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=TXT,PlaceholderColor3=DIM,ClearTextOnFocus=false,ZIndex=15},PK); cr(ib,6)
local ab=mk("TextButton",{Size=UDim2.fromOffset(56,28),Position=UDim2.new(1,-68,0,30),BackgroundColor3=ACC,Text="ADD",Font=Enum.Font.GothamBold,TextSize=11,TextColor3=Color3.fromRGB(255,255,255),AutoButtonColor=false,ZIndex=15},PK); cr(ab,6)
local cS=mk("ScrollingFrame",{Size=UDim2.new(1,-24,1,-72),Position=UDim2.fromOffset(12,66),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new(0,0,0,0),ZIndex=14},PK); mk("UIGridLayout",{CellSize=UDim2.new(.5,-4,0,38),CellPadding=UDim2.fromOffset(8,8),SortOrder=Enum.SortOrder.LayoutOrder},cS)
local function sendChat(cmd) pcall(function() local ch=TCS:FindFirstChild("TextChannels"); local g=ch and ch:FindFirstChild("RBXGeneral"); if g then g:SendAsync(cmd) end end) end
local charRemote
for _,d in ipairs(RS:GetDescendants()) do if d:IsA("RemoteEvent") then local n=d.Name:lower(); if n:find("char") or n:find("skin") or n:find("avatar") or n:find("morph") then charRemote=d; break end end end
local function applyChar(skin) sendChat(";char me "..skin); if charRemote then pcall(function() charRemote:FireServer(skin) end) end end
local function loadChars() if not readfile then return end; local ok,raw=pcall(readfile,"outcome_chars.json"); if not ok or not raw then return end; local ok2,list=pcall(function() return HS:JSONDecode(raw) end); if ok2 and type(list)=="table" then Cfg.Chars=list end end
local function saveChars() if not writefile then return end; pcall(writefile,"outcome_chars.json",HS:JSONEncode(Cfg.Chars)) end
local function rebuildChars() for _,c in ipairs(cS:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end; for i,sk in ipairs(Cfg.Chars) do local b=mk("TextButton",{BackgroundColor3=CARD,BackgroundTransparency=.2,Text=sk,Font=Enum.Font.GothamMedium,TextSize=11,TextColor3=TXT,TextWrapped=true,AutoButtonColor=false,LayoutOrder=i,ZIndex=15},cS); cr(b,8); local s=st(b,LN,1,.3); b.MouseEnter:Connect(function() s.Color=ACC end); b.MouseLeave:Connect(function() s.Color=LN end); b.MouseButton1Click:Connect(function() applyChar(sk) end) end; cS.CanvasSize=UDim2.new(0,0,0,math.ceil(#Cfg.Chars/2)*46) end
ab.MouseButton1Click:Connect(function() local t=ib.Text:gsub("%s+",""); if t=="" then return end; for _,c in ipairs(Cfg.Chars) do if c==t then return end end; table.insert(Cfg.Chars,t); ib.Text=""; rebuildChars(); saveChars() end)
loadChars(); rebuildChars()
