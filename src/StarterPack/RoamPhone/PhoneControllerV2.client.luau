local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local p=Players.LocalPlayer
local tool=script.Parent
local remote=RS:WaitForChild("RoamRemotes"):WaitForChild("PhoneAction")
local catalog=RS:WaitForChild("RoamCatalog")
local toggle=RS:WaitForChild("RoamInputs"):WaitForChild("PhoneContext"):WaitForChild("TogglePhone")
local C={bg=Color3.fromRGB(12,18,24), panel=Color3.fromRGB(23,33,42), raised=Color3.fromRGB(33,46,56),
 white=Color3.fromRGB(239,247,247), muted=Color3.fromRGB(155,176,185), mint=Color3.fromRGB(76,236,204),
 amber=Color3.fromRGB(255,186,91), line=Color3.fromRGB(57,76,84)}
local oldGui=p:WaitForChild("PlayerGui"):FindFirstChild("RoamPhoneUI")
if oldGui then oldGui:Destroy() end
local gui=Instance.new("ScreenGui"); gui.Name="RoamPhoneUI"; gui.ResetOnSpawn=true; gui.DisplayOrder=30
gui.Parent=p:WaitForChild("PlayerGui")
local function round(obj,n)
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,n); c.Parent=obj
end
local function box(parent,x,y,w,h,color,r)
 local f=Instance.new("Frame"); f.BorderSizePixel=0; f.BackgroundColor3=color; f.Position=UDim2.fromOffset(x,y); f.Size=UDim2.fromOffset(w,h); f.Parent=parent
 if r then round(f,r) end
 return f
end
local function label(parent,s,x,y,w,h,size,color,bold)
 local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.Position=UDim2.fromOffset(x,y); l.Size=UDim2.fromOffset(w,h)
 l.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium; l.TextSize=size; l.TextColor3=color
 l.TextXAlignment=Enum.TextXAlignment.Left; l.TextYAlignment=Enum.TextYAlignment.Center; l.Text=s; l.Parent=parent; return l
end
local function button(parent,s,x,y,w,h,fn,active)
 local b=Instance.new("TextButton"); b.BorderSizePixel=0; b.BackgroundColor3=active and C.mint or C.raised
 b.Position=UDim2.fromOffset(x,y); b.Size=UDim2.fromOffset(w,h); b.Font=Enum.Font.GothamBold; b.TextSize=12
 b.TextColor3=active and C.bg or C.white; b.Text=s; b.Parent=parent; round(b,9)
 local edge=Instance.new("UIStroke");edge.Color=active and Color3.fromRGB(143,255,230) or C.line;edge.Transparency=active and .4 or .6;edge.Thickness=1;edge.Parent=b
 b.Activated:Connect(fn); return b
end
local function outline(obj,color,thick,alpha)
 local st=Instance.new("UIStroke");st.Color=color;st.Thickness=thick;st.Transparency=alpha or 0;st.Parent=obj;return st
end
local phone=box(gui,0,0,342,624,Color3.fromRGB(71,83,91),36)
phone.Name="Handset"
phone.AnchorPoint=Vector2.new(1,1); phone.Position=UDim2.new(.984,0,.975,0); phone.Visible=false
local function gradient(parent,top,bottom,angle)
 local g=Instance.new("UIGradient");g.Color=ColorSequence.new(top,bottom);g.Rotation=angle or 90;g.Parent=parent;return g
end
local rgb=Color3.fromRGB
gradient(phone,rgb(247,251,252),rgb(109,123,138),32)
outline(phone,rgb(152,173,178),1,.18)
local scale=Instance.new("UIScale");scale.Parent=phone
local function resize()
 local v=gui.AbsoluteSize
 if v.X>0 and v.Y>0 then
  local touch=UIS.PreferredInput==Enum.PreferredInput.Touch
  scale.Scale=math.min(1.08,v.X/(touch and 412 or 361),v.Y/652)
 end
end
resize()
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
for _,d in {{-2,122,36},{-2,169,36},{340,152,61}} do box(phone,d[1],d[2],4,d[3],rgb(116,135,145),2) end
box(phone,1,1,340,622,rgb(4,7,11),35)
local screen=box(phone,4,4,334,616,C.bg,32)
outline(screen,rgb(43,59,71),1,.42)
local wallpaper=box(screen,0,0,334,616,C.white,32)
local tintGlass=gradient(wallpaper,rgb(37,97,112),rgb(7,13,29),69)
local function clockText()
 local mins=math.floor(game.Lighting.ClockTime*60+.5)%1440
 return string.format("%02d:%02d",math.floor(mins/60),mins%60)
end
local clock=label(screen,clockText(),23,7,79,21,13,C.white,true)
box(screen,128,8,78,20,rgb(2,5,7),12)
box(screen,189,13,9,9,rgb(19,34,47),5)
box(screen,191,14,4,4,rgb(45,70,89),3)
for j=0,3 do box(screen,233+4*j,19-2*j,3,4+2*j,C.white,1) end
local battery=box(screen,282,12,25,12,C.raised,4)
outline(battery,C.muted,1,.15)
box(screen,308,15,2,6,C.muted,1)
local batteryFill=box(battery,2,2,21,8,C.mint,2)
local batteryText=label(screen,"",249,7,30,21,10,C.white,true);batteryText.TextXAlignment=Enum.TextXAlignment.Right
local status=label(screen,"",19,41,250,27,12,C.muted,false)
local function refreshStatus()
 clock.Text=clockText()
 status.Text=string.format("%s followers   ·   $%s",p:GetAttribute("Followers") or 0,p:GetAttribute("Cash") or 0)
 local value=math.clamp(p:GetAttribute("Battery") or 100,0,100)
 batteryFill.Size=UDim2.fromOffset(21*value/100,8)
 batteryFill.BackgroundColor3=value<20 and C.amber or C.mint
 batteryText.Text=math.floor(value).."%"
end
refreshStatus()
-- Same palette on the held glass. Hide this surface before showing the interactive overlay.
local sleepFace=Instance.new("SurfaceGui")
sleepFace.Name="FieldStandby";sleepFace.Face=Enum.NormalId.Front
sleepFace.CanvasSize=Vector2.new(258,468);sleepFace.LightInfluence=.18;sleepFace.Brightness=1.12
sleepFace.Active=false;sleepFace.Enabled=false;sleepFace.Parent=tool:WaitForChild("Screen")
local glass=box(sleepFace,0,0,258,468,C.white,18)
gradient(glass,rgb(39,98,113),rgb(8,15,33),60)
local standby=label(glass,clockText(),0,83,258,69,54,C.white,true)
standby.TextXAlignment=Enum.TextXAlignment.Center
label(glass,"ROAM     /     FIELD",65,155,155,25,13,C.mint,true)
box(glass,173,232,55,55,rgb(251,198,132),30)
for _,x in {55,183} do
 for _,dx in {-6,6} do box(glass,x+dx,253,5,96,C.bg) end
 for j=0,3 do box(glass,x-6,256+j*23,15,5,C.bg) end
end
for j=0,31 do local x=4+j*8;local y=254+63*(1-((x-120)/64)^2);y=math.max(256,y)
 if x<56 or x>184 then y=254+math.min(65,math.abs(math.abs(x-120)-64)) end
 box(glass,x,y,2,329-y,C.bg);box(glass,x-4,y,8,3,C.bg)
end
box(glass,0,328,258,9,C.bg);box(glass,0,350,258,87,C.bg)
box(glass,72,447,114,5,C.white,3)
local function updateSleep()
 sleepFace.Enabled=tool.Parent==p.Character and tool:GetAttribute("PhoneUIOpen")~=true
 if sleepFace.Enabled then standby.Text=clockText() end
end
tool:GetAttributeChangedSignal("PhoneUIOpen"):Connect(updateSleep)
tool.AncestryChanged:Connect(updateSleep)
game.Lighting:GetPropertyChangedSignal("ClockTime"):Connect(updateSleep)
local equipped,opened=false,false
local selected="maple"
local page="Home"
local savedBehavior,savedIcon
local content=box(screen,10,91,314,390,C.bg,12)
local toast=box(screen,14,496,306,42,C.panel,14)
toast.BackgroundTransparency=.25
toast.BackgroundColor3=rgb(19,39,52)
outline(toast,rgb(85,146,156),1,.69)
local notice=label(toast,"",12,2,282,38,11,C.white,false);notice.TextWrapped=true
notice.TextXAlignment=Enum.TextXAlignment.Center
local nav=box(screen,10,570,314,41,C.panel,10);nav.BackgroundTransparency=1
local render,tearDown,switch
local mouseBinding="RoamPhoneCursor"
local close
local looking=false
local interacting=false
local windowActive=true
local menu=game:GetService("GuiService")
local holdKeys={Enum.KeyCode.LeftControl,Enum.KeyCode.C,Enum.KeyCode.V}
local holdIndex=math.clamp(tonumber(p:GetAttribute("RoamHoldIndex")) or 1,1,#holdKeys)
local holdHint=label(screen,"",15,544,304,21,11,C.muted,true)
holdHint.TextXAlignment=Enum.TextXAlignment.Center
local function inputHint()
 local desktop=UIS.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
 holdHint.Text=desktop and ("Tap "..({"Ctrl","C","V"})[holdIndex]..(interacting and " to look around" or " to interact")) or UIS.PreferredInput==Enum.PreferredInput.Gamepad and "Y   Phone      •      X   Shutter" or ""
end
-- Device-local images are never sent to the server. Match an async screenshot
-- with an accepted shot, whether the callback or the server reply arrives first.
local photo={pending={},recent={},order={},sequence=0,last=-10,hidden={},grid=false}
function photo.finish(ticket)
 if not ticket.key or not ticket.image then return end
 photo.pending[ticket.number]=nil
 photo.recent[ticket.key]=ticket.image
 table.insert(photo.order,ticket.key)
 if #photo.order>6 then photo.recent[table.remove(photo.order,1)]=nil end
end
remote.OnClientEvent:Connect(function(event,number,key)
 local ticket=photo.pending[number]
 if event=="PhotoSaved" and ticket then ticket.key=key;photo.finish(ticket) end
end)
-- CaptureScreenshot returns the temporary image used by the gallery. Let a
-- complete frame render without the HUD before asking for those pixels.
function photo.restore(ticket)
 if photo.capturing~=ticket then return end
 photo.capturing=nil
 for _,layer in ticket.layers do
  if layer.Parent then layer.Enabled=true end
 end
 if ticket.after and photo.ui then task.defer(ticket.after) end
end
function photo.frame(cam)
 photo.sequence+=1
 local ticket={number=photo.sequence,layers={}}
 photo.capturing=ticket
 for _,layer in p.PlayerGui:GetChildren() do
  if layer:IsA("ScreenGui") and layer.Enabled and layer.Name:sub(1,4)=="Roam" then
   table.insert(ticket.layers,layer)
   layer.Enabled=false
  end
 end
 Run.PreRender:Wait()
 Run.PreRender:Wait()
 if photo.capturing~=ticket then return nil end
 if workspace.CurrentCamera~=cam or not equipped or not windowActive or menu.MenuIsOpen then
  photo.restore(ticket)
  return nil
 end
 photo.pending[ticket.number]=ticket
 task.delay(10,function() photo.pending[ticket.number]=nil end)
 local size=cam.ViewportSize
 local framing={Number=ticket.number,Fov=cam.FieldOfView,Aspect=size.X/math.max(1,size.Y),Eye=cam.CFrame.Position}
 -- A failed or unavailable device capture must never leave controls hidden.
 task.delay(1,function() photo.restore(ticket) end)
 local ok=pcall(function()
  game:GetService("CaptureService"):CaptureScreenshot(function(image)
   if photo.capturing~=ticket then return end
   photo.restore(ticket)
   if type(image)=="string" and image~="" then
    ticket.image=image
    photo.finish(ticket)
   end
  end)
 end)
 if not ok then photo.restore(ticket) end
 return framing
end
local function cameraLook()
 local desktop=UIS.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
 local owns=equipped and opened and windowActive and not menu.MenuIsOpen
 looking=owns and desktop and not interacting and UIS:GetFocusedTextBox()==nil
 phone.Interactable=not looking and owns
 if photo.back then photo.back.Modal=owns and desktop and not looking end
 if close then close.Modal=owns and desktop and not looking end
 inputHint()
 if not owns or not desktop then return end
 UIS.MouseBehavior=looking and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
 UIS.MouseIconEnabled=not looking
end
local function freeMouse()
 if not opened or not windowActive or menu.MenuIsOpen then return end
 if not looking and UIS.PreferredInput==Enum.PreferredInput.KeyboardAndMouse then
  UIS.MouseBehavior=Enum.MouseBehavior.Default;UIS.MouseIconEnabled=true
 end
end
local function releaseMouse()
 interacting=false;cameraLook()
 Run:UnbindFromRenderStep(mouseBinding)
 if menu.SelectedObject and menu.SelectedObject:IsDescendantOf(gui) then menu.SelectedObject=nil end
 if savedBehavior then UIS.MouseBehavior=savedBehavior end
 if savedIcon~=nil then UIS.MouseIconEnabled=savedIcon end
end
local phoneTween
local restingPosition=phone.Position
local function openPhone(value)
 local nextOpen=equipped and value
 if nextOpen==opened then return end
 if nextOpen then savedBehavior=UIS.MouseBehavior;savedIcon=UIS.MouseIconEnabled end
 opened=nextOpen
 if not opened and photo.ui then photo.close() end
 if opened then
  -- A rapid reopen can cancel the closing tween before its cleanup runs.
  if tearDown then tearDown() end
  page="Home"
  tool:SetAttribute("PhoneUIOpen",true)
 end
 if phoneTween then phoneTween:Cancel() end
 if opened then
  interacting=false;cameraLook();Run:UnbindFromRenderStep(mouseBinding);Run:BindToRenderStep(mouseBinding,Enum.RenderPriority.Last.Value,freeMouse)
  resize();phone.Position=restingPosition+UDim2.fromOffset(0,28);phone.Visible=true
  if render then render() end
  phoneTween=Tween:Create(phone,TweenInfo.new(.2,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=restingPosition})
  phoneTween:Play()
 else
  releaseMouse()
  phoneTween=Tween:Create(phone,TweenInfo.new(.15,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=restingPosition+UDim2.fromOffset(0,28)})
  phoneTween:Play()
  local closing=phoneTween
  closing.Completed:Once(function() if not opened and phoneTween==closing then phone.Visible=false;phone.Position=restingPosition;tool:SetAttribute("PhoneUIOpen",false);if tearDown then tearDown() end end end)
 end
end
close=button(screen,"×",286,39,31,31,function() openPhone(false) end,false); close.TextSize=19; close.Modal=false
local quick=button(gui,"ROAM  /  PHONE",0,0,136,36,function() openPhone(true) end,false)
quick.AnchorPoint=Vector2.new(1,1); quick.Position=UDim2.new(.985,0,.97,0); quick.Visible=false
local function info(id)
 local f=catalog:FindFirstChild(id); return f
end
local function display(id)
 local f=info(id); return f and f:GetAttribute("DisplayName") or id
end
local function count(id) return p:GetAttribute("PhotoCount_"..id) or 0 end
local function posted(id) return p:GetAttribute("Posted_"..id)==true end
local function targetLabel(id,shot)
 local room=workspace:FindFirstChild("RoamInteriors")
 local m=room and room:FindFirstChild(id)
 local t=m and m:FindFirstChild("PhotoTargets") and m.PhotoTargets:FindFirstChild(shot)
 return t and t:GetAttribute("Label") or ("Subject "..shot:sub(-1))
end
local function aim(id)
 local cam=workspace.CurrentCamera
 local all=workspace:FindFirstChild("RoamInteriors")
 local m=all and all:FindFirstChild(id)
 local targets=m and m:FindFirstChild("PhotoTargets")
 if not cam or not targets then return nil end
 local best,score=nil,.55
 for _,t in ipairs(targets:GetChildren()) do
  if t:IsA("BasePart") then
   local d=t.Position-cam.CFrame.Position
   if d.Magnitude>1 and d.Magnitude<=({22,30,38})[(p:GetAttribute("GearTier") or 0)+1] then
    local dot=cam.CFrame.LookVector:Dot(d.Unit)
    if dot>score then best=t; score=dot end
   end
  end
 end
 return best
end
local postsRemote=RS:WaitForChild("RoamRemotes"):WaitForChild("GetPosts")
local walkerRig=require(RS:WaitForChild("RoamPedestrianRig"))
local avatarSnapshot=require(RS:WaitForChild("RoamAvatarSnapshot"))
local feedCache,feedPageNum,feedLoading=nil,0,false
local feedOwnerId,feedOwnerName,accountPicker=p.UserId,p.Name,false
local feedSerial=0
local lastRequest=-10
local selfieMode=false
local function vec(v)
 if typeof(v)=="Vector3" then return v end
 if type(v)=="table" then return Vector3.new(tonumber(v[1]) or 0,tonumber(v[2]) or 0,tonumber(v[3]) or 0) end
 return nil
end
local function visualClone(character)
 if not character then return nil end
 local old=character.Archivable; character.Archivable=true
 local ok,copy=pcall(function() return character:Clone() end); character.Archivable=old
 if not ok or not copy then return nil end
 for _,v in ipairs(copy:GetDescendants()) do
  if v:IsA("BaseScript") or v:IsA("Tool") or v:IsA("JointInstance") or v:IsA("WeldConstraint") or v:IsA("Constraint") then v:Destroy()
  elseif v:IsA("BasePart") then v.Anchored=true; v.CanCollide=false; v.LocalTransparencyModifier=0; if v.Name=="HumanoidRootPart" then v.Transparency=1 end end
 end
 return copy
end
local function pairParts(source,copy)
 local pairsList={}
 if not source or not copy then return pairsList end
 for _,v in ipairs(source:GetDescendants()) do
  if v:IsA("BasePart") and not v:FindFirstAncestorOfClass("Tool") then
   local path={}; local at=v
   while at and at~=source do table.insert(path,1,at.Name); at=at.Parent end
   local dest=copy
   for _,name in ipairs(path) do dest=dest and dest:FindFirstChild(name) end
   if dest and dest:IsA("BasePart") then table.insert(pairsList,{v,dest}) end
  end
 end
 return pairsList
end
local frozenAvatar
local function storedPerson(model,person,view,shift)
 task.spawn(function()
  local pos,dir=vec(person.Pos),vec(person.Dir)
  if not pos or not dir or dir.Magnitude<.01 then return end
  pos+=shift or Vector3.zero
  local base=CFrame.lookAt(pos,pos+dir)
  local source=person.Appearance and avatarSnapshot.Build(person.Appearance) or nil
  local other=Players:GetPlayerByUserId(person.UserId or 0)
  local live=source or (other and other.Character)
  if not live or not view.Parent then if source then source:Destroy() end;return end
  local copy=frozenAvatar(live,base,person.Parts)
  if source then source:Destroy() end
  if not copy then return end
  if not view.Parent then copy:Destroy();return end
  copy.Parent=model
 end)
end
-- Exclude all character models once in the spatial query below.
local signsByView=setmetatable({},{__mode="k"})
local function trackSign(view,v)
 local text=v:GetAttribute("SignText")
 local pos=v:GetAttribute("SignPosition"); local normal=v:GetAttribute("SignNormal"); local size=v:GetAttribute("SignSize")
 if not text or not pos or not normal or not size then return end
 local l=Instance.new("TextLabel"); l.Name="SceneLettering"; l.AnchorPoint=Vector2.new(.5,.5); l.BackgroundColor3=v:GetAttribute("SignBackground") or C.bg
 l.BackgroundTransparency=.12; l.BorderSizePixel=0; l.Text=text; l.TextColor3=v:GetAttribute("SignColor") or C.white
 l.Font=v.Name=="Stencil" and Enum.Font.PermanentMarker or Enum.Font.GothamBold; l.TextScaled=true; l.TextStrokeTransparency=.32; l.ZIndex=4; l.Visible=false; l.Parent=view
 if v.Name=="Stencil" then
  l.BackgroundTransparency=1
  for j=0,10 do
   local stroke=box(l,0,0,1,1,({C.mint,Color3.fromRGB(240,159,76),Color3.fromRGB(195,91,139)})[1+j%3])
   stroke.AnchorPoint=Vector2.new(.5,.5);stroke.Position=UDim2.fromScale(.1+j*.08,.5);stroke.Size=UDim2.fromScale(.12,.65);stroke.Rotation=28*math.sin(j);stroke.BackgroundTransparency=.69;stroke.ZIndex=3
  end
 end
 local list=signsByView[view] or {}; signsByView[view]=list
 table.insert(list,{Label=l,Pos=pos,Normal=normal,Size=size})
end
local function projectSigns(view,cam)
 local list=signsByView[view]; if not list or not cam then return end
 local world=view:FindFirstChildOfClass("WorldModel")
 local now=os.clock()
 local aspect=math.max(.1,view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y))
 local tan=math.tan(math.rad(cam.FieldOfView)/2)
 for _,s in ipairs(list) do
  local rel=cam.CFrame:PointToObjectSpace(s.Pos); local depth=-rel.Z
  local facing=s.Normal:Dot(cam.CFrame.Position-s.Pos)
  if depth>1 and facing>0 then
   local nx=rel.X/(depth*tan*aspect); local ny=rel.Y/(depth*tan)
   local width=math.min(1,s.Size.X/(2*depth*tan*aspect))
   local height=math.min(1,s.Size.Y/(2*depth*tan))
   local visible=math.abs(nx)<1.15 and math.abs(ny)<1.15 and width>.025
   if visible and world then
    local origin=cam.CFrame.Position
    if not s.last or (now-s.last>.18 and (origin-s.eye).Magnitude>.25) then
     local ray=s.Pos-origin
     local hit=world:Raycast(origin,ray.Unit*math.max(0,ray.Magnitude-.32))
     s.covered=hit~=nil and hit.Instance.Transparency<.8
     s.last=now;s.eye=origin
    end
    visible=not s.covered
   end
   s.Label.Visible=visible
   if visible then
    s.Label.Position=UDim2.fromScale(.5+nx*.5,.5-ny*.5)
    s.Label.Size=UDim2.fromScale(width*.9,height*.88)
   end
  else s.Label.Visible=false end
 end
end
local function partPath(root,part)
 local path={};local at=part
 while at and at~=root do table.insert(path,1,at.Name);at=at.Parent end
 return path
end
local function captureAvatarPose()
 local char=p.Character;local root=char and char:FindFirstChild("HumanoidRootPart")
 if not root then return {} end
 local out={}
 for _,v in char:GetDescendants() do
  if v:IsA("BasePart") and not v:FindFirstAncestorOfClass("Tool") and #out<90 then
   local cf=root.CFrame:ToObjectSpace(v.CFrame)
   table.insert(out,{Path=partPath(char,v),CF={cf:GetComponents()}})
  end
 end
 return out
end
frozenAvatar=function(source,base,parts)
 local root=source and source:FindFirstChild("HumanoidRootPart")
 if not root then return nil end
 local copy=visualClone(source);if not copy then return nil end
 local saved={}
 for _,entry in ipairs(parts or {}) do
  if type(entry.Path)=="table" and type(entry.CF)=="table" and #entry.CF==12 then saved[table.concat(entry.Path,"/")]=entry.CF end
 end
 local hum=copy:FindFirstChildOfClass("Humanoid")
 if hum then hum.EvaluateStateMachine=false;hum.AutoRotate=false;hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
 local pairsList=pairParts(source,copy)
 for _,pair in ipairs(pairsList) do
  local original,dest=pair[1],pair[2]
  local cf=saved[table.concat(partPath(source,original),"/")]
  local rel=cf and CFrame.new(table.unpack(cf)) or root.CFrame:ToObjectSpace(original.CFrame)
  dest.Anchored=true;dest.CanCollide=false;dest.LocalTransparencyModifier=0;dest.CFrame=base*rel
 end
 return copy
end
local function sceneClone(v)
 local ok,copy=pcall(function() return v:Clone() end)
 if not ok or not copy then return nil end
 for _,child in copy:GetChildren() do
  if not (child:IsA("SpecialMesh") or child:IsA("Decal") or child:IsA("Texture") or child:IsA("SurfaceAppearance")) then child:Destroy() end
 end
 copy.Anchored=true;copy.CanCollide=false;return copy
end
local function riverProxy(model,pos,day,dir)
 -- ViewportFrames omit terrain. Approximate deep water, coastal shallows and broken sky reflections.
 local inlet=pos.X>996 and pos.X<1612 and pos.Z> -16 and pos.Z<412
 if pos.Y>170 or (not inlet and (pos.X<170 or pos.X>960 or pos.Z< -540 or pos.Z>420)) then return end
 local x0,x1,z0,z1=300,830,-420,300
 if inlet then x0,x1,z0,z1=1156,1452,144,252 end
 if day==nil then day=RS:GetAttribute("RoamDaylight")~=false end
 local rgb=Color3.fromRGB
 local deep=day and rgb(41,92,110) or rgb(15,34,49)
 local shallow=day and rgb(66,129,134) or rgb(23,57,67)
 local sky=day and rgb(191,219,227) or rgb(91,126,145)
 local function layer(name,x,y,z,sx,sz,tint,alpha,angle)
  local part=Instance.new("Part");part.Name=name;part.Anchored=true;part.CanCollide=false
  part.CastShadow=false;part.CanQuery=false;part.CanTouch=false
  part.Size=Vector3.new(sx,name=="WaterRipple" and .108 or .05,sz)
  part.CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,angle or 0,0)
  part.Color=tint;part.Material=Enum.Material.SmoothPlastic;part.Transparency=alpha
  if angle then
   local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=part
  end
  part.Parent=model
 end
 local width,depth=x1-x0,z1-z0
 layer("RiverSurface",(x0+x1)/2,-.03,(z0+z1)/2,width,depth,deep,0)
 for _,side in {-1,1} do
  local edge=side==1 and x0 or x1
  for k=1,4 do
   local span=4*k*k
   layer("Shallows",edge+side*span/2,-.006-.004*k,(z0+z1)/2,span,depth,shallow,.74)
  end
 end
  -- Far towers can fall outside the local 150-stud scene query. Use just the
 -- structural profile, inset within nearby real geometry to avoid flicker.
 if not inlet and math.abs(pos.Z)<365 then
  local v,cf=Vector3.new,CFrame.new
  local oxide=day and rgb(175,70,43) or rgb(87,42,40)
  local function structure(name,c,size,tint)
   local q=Instance.new("Part");q.Anchored=true;q.CanCollide=false;q.CanTouch=false;q.CanQuery=false
   q.Name=name;q.Size=size;q.CFrame=c;q.Color=tint;q.Material=Enum.Material.SmoothPlastic;q.Parent=model
  end
  structure("DistantDeck",cf(565,10,0),v(529,.78,27.7),rgb(52,61,64))
  layer("SpanShadow",565,.008,0,529,31,rgb(8,29,45),.54)
  for _,x in {440,690} do
   structure("BridgePier",cf(x,-2,0),v(14.8,19.8,37.8),rgb(108,108,102))
   for _,z in {-14,14} do structure("RedTower",cf(x,48,z),v(4,80,4),oxide) end
   for _,y in {22.96,41.33,59.7,83.75} do structure("Crossbeam",cf(x,y,0),v(4,2.38,31.7),oxide) end
   for j=1,6 do
    layer("PierReflection",x+j*.35,.027+j*.001,0,16+j*2,40+j*1.7,rgb(8,36,45),.85,.04*j)
   end
  end
  local function cable(x)
   if x>=440 and x<=690 then return 26.3+58.4*((x-565)/125)^2 end
   return 13+71.7*(math.min(x-300,830-x)/140)^1.62
  end
  for _,z in {-13,13} do
   structure("EdgeGirder",cf(565,9.15,z*1.06),v(529,1.65,.48),oxide)
   for _,span in {{300,440,6},{440,690,10},{690,830,6}} do
    local a=v(span[1],cable(span[1]),z)
    for j=1,span[3] do
     local x=span[1]+(span[2]-span[1])*j/span[3]
     local b=v(x,cable(x),z)
     local mid=(a+b)/2
     if (mid-pos).Magnitude>132 then
      structure("Cable",CFrame.lookAt(mid,b),v(.75,.75,(b-a).Magnitude+.14),oxide)
      if j<span[3] then structure("Drop",cf(x,(b.Y+10)/2,z),v(.37,b.Y-10,.37),oxide) end
     end
     a=b
    end
   end
  end
 end
 local rng
 local bearing=dir and math.atan2(dir.X,dir.Z) or 0
 -- World anchored glints, stable when the viewfinder refreshes.
 local ix,iz=math.floor(pos.X/38),math.floor(pos.Z/38)
 local count=0
 for radius=0,3 do
  for dx=-radius,radius do for dz=-radius,radius do
   if math.max(math.abs(dx),math.abs(dz))~=radius then continue end
   local gx,gz=(ix+dx)*38,(iz+dz)*38
   if gx+38<x0 or gx>x1 or gz+38<z0 or gz>z1 then continue end
   rng=Random.new(311*gx+17*gz)
   for j=1,4 do
    local x,z=gx+rng:NextNumber(0,38),gz+rng:NextNumber(0,38)
    if x<x0+4 or x>x1-4 or z<z0+3 or z>z1-3 then continue end
    local glint=rng:NextNumber()
    local tint=glint<.32 and deep:Lerp(rgb(6,27,34),.76) or sky
    local yaw=bearing+.21*math.sin(x*.067+z*.025)+rng:NextNumber(-.1,.1)
    layer("WaterRipple",x,.017,z,rng:NextNumber(1.3,6.8),glint>.8 and .46 or .89,tint,glint>.8 and .27 or .73,yaw)
    count+=1
    if count>=65 then return end
   end
  end end
 end
end
local function sceneParts(pos,dir)
 local params=OverlapParams.new()
 local exclude={}
 for _,other in Players:GetPlayers() do
  if other.Character then table.insert(exclude,other.Character) end
 end
 local walkers=workspace:FindFirstChild("RoamPedestrians")
 if walkers then table.insert(exclude,walkers) end
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances=exclude
 local ok,parts=pcall(function() return workspace:GetPartBoundsInRadius(pos,150,params) end)
 if not ok then return {} end
 local ranked={}
 for i,v in ipairs(parts) do
  if v.Parent and (v.Transparency<.85 or v:GetAttribute("SignText")) then
   local q=v.CFrame:PointToObjectSpace(pos);local h=v.Size/2
   local closest=v.CFrame:PointToWorldSpace(Vector3.new(math.clamp(q.X,-h.X,h.X),math.clamp(q.Y,-h.Y,h.Y),math.clamp(q.Z,-h.Z,h.Z)))
   local delta=closest-pos;local dist=delta.Magnitude
   local size=v.Size.Magnitude
   local dot=dist>.01 and dir:Dot(delta.Unit) or 1
   if (dist<12 or dot>-.15) and (dist<35 or size>1.1) then
    table.insert(ranked,{v,dist+(1-dot)*14})
   end
  end
 end
 table.sort(ranked,function(a,b) return a[2]<b[2] end)
 local out={};for i=1,math.min(#ranked,1250) do out[i]=ranked[i][1] end
 return out
end
local function vector(a)
 return type(a)=="table" and Vector3.new(a[1] or 0,a[2] or 0,a[3] or 0) or Vector3.zero
end
local function buildScene(model,descriptors,view)
 for _,d in ipairs(descriptors) do
  if type(d.C)=="table" and #d.C==12 and type(d.S)=="table" then
   local class=d.Shape=="Wedge" and "WedgePart" or d.Shape=="Corner" and "CornerWedgePart" or "Part"
   local part=Instance.new(class);part.Name="CapturedSurface";part.Anchored=true;part.CanCollide=false;part.CanQuery=false
   part.Size=vector(d.S);part.CFrame=CFrame.new(table.unpack(d.C));local col=vector(d.Color)
   part.Color=Color3.new(col.X,col.Y,col.Z);part.Transparency=d.T or 0;part.Reflectance=d.R or 0
   part.CanQuery=part.Transparency<.8 and not d.Sign
   pcall(function() part.Material=Enum.Material[d.Mat] or Enum.Material.SmoothPlastic end)
   if class=="Part" and (d.Shape=="Ball" or d.Shape=="Cylinder") then part.Shape=Enum.PartType[d.Shape] end
   if d.Mesh then
    pcall(function()
     local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType[d.Mesh.Type] or Enum.MeshType.FileMesh
     mesh.MeshId=d.Mesh.Id or "";mesh.TextureId=d.Mesh.Tex or "";mesh.Scale=vector(d.Mesh.Scale);mesh.Offset=vector(d.Mesh.Offset);mesh.Parent=part
    end)
   end
   for _,decal in ipairs(d.Decals or {}) do
    pcall(function()
     local obj=Instance.new("Decal");obj.Texture=decal.Id;obj.Face=Enum.NormalId[decal.Face];obj.Transparency=decal.T or 0;obj.Parent=part
    end)
   end
   if d.Sign then
    if d.Sign.Mural then part.Name="Stencil" end
    if d.Sign.Ink then part:SetAttribute("SignColor",Color3.new(table.unpack(d.Sign.Ink))) end
    part:SetAttribute("SignText",d.Sign.Text);part:SetAttribute("SignPosition",vector(d.Sign.Pos))
    part:SetAttribute("SignNormal",vector(d.Sign.Normal));part:SetAttribute("SignSize",vector(d.Sign.Size))
    trackSign(view,part)
   end
   part.Parent=model
  end
 end
end
local function renderPose(parent,record,pose,x,y,w,h)
 local ratio=pose.Aspect or 298/158
 if w/h>ratio then local width=math.floor(h*ratio);x+=(w-width)/2;w=width
 elseif h>w/ratio then local height=math.floor(w/ratio);y+=(h-height)/2;h=height end
 local image=pose.FrameKey and photo.recent[pose.FrameKey]
 if image and (not record.OwnerId or record.OwnerId==p.UserId) then
  local holder=box(parent,x,y,w,h,C.bg,8)
  local still=Instance.new("ImageLabel")
  still.Name="LocalCapture";still.Image=image;still.Size=UDim2.fromScale(1,1)
  still.BackgroundTransparency=1;still.ScaleType=Enum.ScaleType.Fit;still.Parent=holder;round(still,8)
  task.delay(3,function()
   if holder.Parent and still.Parent and not still.IsLoaded then
    photo.recent[pose.FrameKey]=nil
    still:Destroy()
    renderPose(holder,record,pose,0,0,w,h)
   end
  end)
  return holder
 end
 local view=Instance.new("ViewportFrame"); view.BorderSizePixel=0; view.BackgroundColor3=game:GetService("Lighting").ClockTime>6 and game:GetService("Lighting").ClockTime<18 and Color3.fromRGB(126,163,192) or Color3.fromRGB(28,39,60)
 view.Position=UDim2.fromOffset(x,y); view.Size=UDim2.fromOffset(w,h); view.Parent=parent; round(view,8)
 view.Ambient=Color3.fromRGB(195,203,211); view.LightColor=Color3.fromRGB(255,222,190); view.LightDirection=Vector3.new(-1,-2,-1)
 if pose.Daylight~=nil then view.BackgroundColor3=pose.Daylight and Color3.fromRGB(130,168,192) or Color3.fromRGB(28,39,60) end
 if record.Location=="sewer" then view.BackgroundColor3=Color3.fromRGB(18,19,21);view.Ambient=Color3.fromRGB(107,113,111) end
 local quality=math.clamp(tonumber(pose and pose.Quality) or tonumber(record.Quality) or 0,0,2)
 if quality==0 and not pose.Fov then
  view.ImageColor3=Color3.fromRGB(230,235,230)
  local rng=Random.new(79)
  for i=1,42 do
   local grain=Instance.new("Frame"); grain.BorderSizePixel=0; grain.BackgroundColor3=i%2==0 and Color3.new(1,1,1) or Color3.new(0,0,0)
   grain.BackgroundTransparency=.76; grain.Position=UDim2.fromScale(rng:NextNumber(.01,.98),rng:NextNumber(.01,.98))
   grain.Size=UDim2.fromOffset(rng:NextInteger(1,3),rng:NextInteger(1,2)); grain.ZIndex=3; grain.Parent=view
  end
 elseif quality==1 and not pose.Fov then view.ImageColor3=Color3.fromRGB(242,248,250) end
 local badge=Instance.new("TextLabel"); badge.AnchorPoint=Vector2.new(1,1); badge.Position=UDim2.new(1,-3,1,-3); badge.Size=UDim2.fromOffset(38,14)
 badge.BackgroundColor3=Color3.fromRGB(16,26,31); badge.BackgroundTransparency=.15; badge.TextColor3=C.mint; badge.Font=Enum.Font.GothamBold; badge.TextSize=9; badge.Text=({"SD","HD","PRO"})[quality+1]; badge.ZIndex=4; badge.Parent=view
 local sceneShift=Vector3.zero
 local pos,dir=vec(pose and pose.Pos),vec(pose and pose.Dir)
 if not pos or not dir then label(view,"Photo unavailable",9,0,w-18,h,11,C.muted,false); return view end
 if (record.Kind=="Selfie" or record.Kind=="World") and not pose.Scene and pose.Origin and record.Location=="home" then
  local home=workspace:FindFirstChild("RoamPlayerHomes") and workspace.RoamPlayerHomes:FindFirstChild("Studio_"..p.UserId)
  local saved=vec(pose.Origin)
  if home and home.PrimaryPart and saved then sceneShift=home.PrimaryPart.Position-saved; pos+=sceneShift end
 end
 local model=Instance.new("WorldModel"); model.Parent=view
 local room
 local interiors=(record.Location=="sewer" and workspace:FindFirstChild("RoamInteriors")) or RS:FindFirstChild("RoamPhotoScenes") or workspace:FindFirstChild("RoamInteriors")
 if record.Kind=="Field" then room=interiors and interiors:FindFirstChild(record.Location)
 elseif record.Kind=="Selfie" or record.Kind=="World" then
  room=interiors and interiors:FindFirstChild(record.Location)
  if record.Location=="home" then room=workspace:FindFirstChild("RoamPlayerHomes") and workspace.RoamPlayerHomes:FindFirstChild("Studio_"..p.UserId) end
 end
 if pose.Scene then
  if record.Location=="street" then riverProxy(model,pos,pose.Daylight,dir) end
  buildScene(model,pose.Scene,view)
 elseif room then
  for _,v in ipairs(room:GetDescendants()) do
   if v:IsA("BasePart") and (v.Transparency<.85 or v:GetAttribute("SignText")) and (v.Position-pos).Magnitude<72+math.min(v.Size.Magnitude/2,70) then
    trackSign(view,v)
    local copy=sceneClone(v)
    if copy then copy.Parent=model end
   end
  end
 elseif record.Kind=="Selfie" or record.Kind=="World" then
  riverProxy(model,pos,pose.Daylight,dir)
  for _,v in ipairs(sceneParts(pos,dir)) do
   trackSign(view,v)
   local copy=sceneClone(v)
   if copy then copy.Parent=model end
  end
 end
 local cam=Instance.new("Camera"); cam.CFrame=CFrame.lookAt(pos,pos+dir); cam.FieldOfView=pose.Fov or 65; cam.Parent=view; view.CurrentCamera=cam; projectSigns(view,cam); task.defer(projectSigns,view,cam)
 local avatar
 if record.Kind=="Selfie" then
  local ap,ad=vec(pose.AvatarPos),vec(pose.AvatarDir)
  if not ap then ap=pos-dir*6 end; if not ad or ad.Magnitude<.01 then ad=-dir end
  ap+=sceneShift
  local base=CFrame.lookAt(ap,ap+ad)
  local owner=Players:GetPlayerByUserId(record.OwnerId or p.UserId)
  if not pose.Appearance and owner and owner.Character and not pose.Scene then
   avatar=frozenAvatar(owner.Character,base,pose.Parts)
   if avatar then avatar.Parent=model end
  end
  if pose.Appearance then
   task.spawn(function()
    local ok,custom=pcall(function() return avatarSnapshot.Build(pose.Appearance) end)
    if not ok or not custom then if view.Parent then label(view,"Avatar unavailable. Reopen to retry.",8,6,w-16,22,10,C.amber,false) end;return end
    if not view.Parent then custom:Destroy();return end
    local frozen=frozenAvatar(custom,base,pose.Parts);custom:Destroy()
    if not frozen then return end
    frozen.Parent=model
    if avatar then avatar:Destroy() end
    avatar=frozen
   end)
  end
 end
 if pose and pose.Walkers then walkerRig.freeze(model,pose.Walkers) end
 for _,person in ipairs((pose and pose.People) or {}) do storedPerson(model,person,view,sceneShift) end
 return view,cam,avatar
end
local snapshotAttributes
local photoViewer,deleteDialog,requestPosts
local deleteRemote=RS:WaitForChild("RoamRemotes"):WaitForChild("DeletePost")
local function fitOverlay(panel,w,h)
 local shade=panel.Parent
 local sc=Instance.new("UIScale");sc.Parent=panel
 local function fit()
  local size=shade.AbsoluteSize
  if size.X>0 and size.Y>0 then sc.Scale=math.min(1,size.X/(w+16),size.Y/(h+16)) end
 end
 shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
 fit()
end
local function confirmDelete(seq)
 if deleteDialog and deleteDialog.Parent then return end
 local overlay=Instance.new("ScreenGui");overlay.Name="RoamDeletePost";overlay.DisplayOrder=95;overlay.ResetOnSpawn=false;overlay.Parent=p:WaitForChild("PlayerGui")
 deleteDialog=overlay
 overlay.Destroying:Connect(function() if deleteDialog==overlay then deleteDialog=nil end end)
 local shade=Instance.new("Frame");shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.3;shade.Active=true;shade.Parent=overlay
 local panel=box(shade,0,0,300,143,C.panel,14);panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5)
 fitOverlay(panel,300,143)
 label(panel,"Delete this post?",14,8,272,27,16,C.white,true)
 local hint=label(panel,"This removes it from your feed permanently.",14,36,272,42,11,C.muted,false);hint.TextWrapped=true
 button(panel,"CANCEL",12,93,132,36,function() overlay:Destroy() end,false).Modal=false
 local yes
 yes=button(panel,"DELETE",153,93,134,36,function()
  yes.Active=false;yes.Text="DELETING…"
  task.spawn(function()
   local ok,result=pcall(function() return deleteRemote:InvokeServer(seq) end)
   if ok and result then
    if photoViewer then photoViewer:Destroy() end
    overlay:Destroy();feedCache=nil;feedLoading=false;requestPosts(0)
    if opened then render() end
   elseif overlay.Parent then yes.Active=true;yes.Text="TRY AGAIN" end
  end)
 end,true);yes.Modal=false
end
local function attachZoom(view,record,pose)
 local hit=Instance.new("TextButton");hit.Size=UDim2.fromScale(1,1);hit.BackgroundTransparency=1;hit.Text="";hit.ZIndex=5;hit.Parent=view
 hit.Activated:Connect(function()
  if (photoViewer and photoViewer.Parent) or (deleteDialog and deleteDialog.Parent) then return end
  local overlay=Instance.new("ScreenGui");overlay.Name="RoamPhotoViewer";overlay.DisplayOrder=80;overlay.ResetOnSpawn=false;overlay.Parent=p:WaitForChild("PlayerGui")
  photoViewer=overlay
  overlay.Destroying:Connect(function() if photoViewer==overlay then photoViewer=nil end end)
  local shade=Instance.new("Frame");shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.28;shade.Active=true;shade.Parent=overlay
  local panel=box(shade,0,0,490,330,C.panel,16);panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5)
  fitOverlay(panel,490,330)
  label(panel,snapshotAttributes(record),12,5,320,27,14,C.white,true)
  if record.OwnerId==p.UserId and record.Sequence then
   button(panel,"DELETE",360,5,77,28,function() confirmDelete(record.Sequence) end,false).TextColor3=C.amber
  end
  renderPose(panel,record,pose,10,37,470,283)
  local close=button(panel,"×",450,5,30,28,function() overlay:Destroy() end,false);close.Modal=false
 end)
end
requestPosts=function(pageNo)
 feedSerial+=1; local serial=feedSerial
 feedLoading=true
 task.spawn(function()
  task.wait(math.max(0,.65-(os.clock()-lastRequest)))
  if serial~=feedSerial then return end
  lastRequest=os.clock()
  local ok,result=pcall(function() return postsRemote:InvokeServer(pageNo,feedOwnerId) end)
  if serial~=feedSerial then return end
  feedLoading=false
  if ok and type(result)=="table" and not result.Error then feedCache=result; feedPageNum=result.Page or 1
  else feedCache={Items={},Page=1,Pages=1,Error=true}; feedPageNum=1 end
  if opened and page=="Feed" and render then render() end
 end)
end
local function watchAccount(other)
 if other==p then return end
 other:GetAttributeChangedSignal("FeedRevision"):Connect(function()
  if feedOwnerId==other.UserId then
   feedCache=nil
   if opened and page=="Feed" and not accountPicker then requestPosts(0) end
  end
 end)
end
for _,other in Players:GetPlayers() do watchAccount(other) end
Players.PlayerAdded:Connect(watchAccount)
Players.PlayerRemoving:Connect(function(other)
 if feedOwnerId==other.UserId then
  feedOwnerId=p.UserId;feedOwnerName=p.Name;accountPicker=false;feedCache=nil;feedLoading=false
  if opened and page=="Feed" then requestPosts(0);render() end
 end
end)
local function rowsOf(record)
 local out={}
 for i=1,4 do local name="Shot"..i; local pose=record.Photos and record.Photos[name]; if pose then table.insert(out,{name,pose}) end end
 if record.Photos and record.Photos.Selfie then table.insert(out,{"Selfie",record.Photos.Selfie}) end
 return out
end
snapshotAttributes=function(record)
 local f=info(record.Location or "")
 if f then return f:GetAttribute("DisplayName") or f.Name end
 return record.Name or "Field selfie"
end
local function clearContent()
 for _,v in ipairs(content:GetChildren()) do if not v:IsA("UICorner") then v:Destroy() end end
end
local spotScrollY=0
local function spotsPage()
 label(content,"FIELD LOCATIONS",10,2,168,24,15,C.white,true)
 local ridge=button(content,"FERN RIDGE  ↗",184,0,121,30,function()
  RS.RoamRemotes.SelectGPS:FireServer("fernTrail")
  openPhone(false)
 end,false)
 ridge.Name="TrailGPS";ridge.TextSize=11;ridge.TextColor3=C.mint
 label(content,"Select a spot, then start GPS.",10,27,294,19,11,C.muted,false)
 local list=Instance.new("ScrollingFrame"); list.Name="LocationList"; list.Position=UDim2.fromOffset(8,51); list.Size=UDim2.fromOffset(298,186)
 list.BackgroundColor3=C.panel; list.BorderSizePixel=0; list.ScrollBarThickness=4; list.ScrollBarImageColor3=C.mint
 list.CanvasSize=UDim2.fromOffset(0,0); list.ScrollingDirection=Enum.ScrollingDirection.Y; list.Parent=content; round(list,9)
 local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,4); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=list
 local pad=Instance.new("UIPadding"); pad.PaddingTop=UDim.new(0,4); pad.PaddingLeft=UDim.new(0,4); pad.PaddingRight=UDim.new(0,8); pad.Parent=list
 local items={};for _,q in catalog:GetChildren() do if q.Name~="home" then items[#items+1]=q end end
 table.sort(items,function(a,b)
  local at=a:GetAttribute("Tier") or 0; local bt=b:GetAttribute("Tier") or 0
  if at==bt then local ar=a:GetAttribute("RequiredFollowers") or 0; local br=b:GetAttribute("RequiredFollowers") or 0; if ar==br then return a.Name<b.Name end; return ar<br end
  return at<bt
 end)
 local credits=0
 for _,spot in items do if spot:GetAttribute("StarterCredit") and posted(spot.Name) then credits+=1 end end
 for i,f in ipairs(items) do
  local id=f.Name; local req=f:GetAttribute("RequiredFollowers") or 0
  local locked=credits<(f:GetAttribute("CompletionRequired") or 0) or (p:GetAttribute("Followers") or 0)<req or (f:GetAttribute("Region")=="Downtown" and not p:GetAttribute("RegionUnlocked"))
  local row=button(list,"",0,0,280,32,function() spotScrollY=list.CanvasPosition.Y; selected=id; render() end,id==selected)
  row.Size=UDim2.new(1,-2,0,32); row.LayoutOrder=i
  local col=id==selected and C.bg or C.white
  local name=label(row,display(id),8,0,185,32,11,col,true); name.TextTruncate=Enum.TextTruncate.AtEnd
  local tag=label(row,posted(id) and "POSTED" or locked and "LOCKED" or "TIER "..(f:GetAttribute("Tier") or 1),194,0,76,32,9,id==selected and C.bg or C.muted,true); tag.TextXAlignment=Enum.TextXAlignment.Right
 end
 local function sizeCanvas() list.CanvasSize=UDim2.fromOffset(0,#items*36+8) end
 layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(sizeCanvas); sizeCanvas()
 list.CanvasPosition=Vector2.new(0,spotScrollY)
 local f=info(selected)
 if f then
  label(content,display(selected),10,243,294,23,14,C.mint,true)
  local req=f:GetAttribute("RequiredFollowers") or 0
  local lockedCity=f:GetAttribute("Region")=="Downtown" and not p:GetAttribute("RegionUnlocked")
  local rule=f:GetAttribute("CompletionRequired")
  local hintText=f:GetAttribute("Description") or ""
  if lockedCity then hintText="Route to Golden Gate. Unlock with 4 starter spots and 260 followers."
  elseif rule then hintText=string.format("Bridge unlock   •   %d/%d starter spots   •   %d/260 followers",credits,rule,p:GetAttribute("Followers") or 0) end
  local hint=label(content,hintText,10,267,294,32,11,C.muted,false);hint.TextWrapped=true;hint.TextYAlignment=Enum.TextYAlignment.Top
  local reward=math.floor((f:GetAttribute("RewardFollowers") or 0)*(1+.25*(p:GetAttribute("GearTier") or 0)))
  local line=posted(selected) and "First-post reward claimed" or ("+"..reward.." followers  /  $"..(f:GetAttribute("RewardCash") or 0))
  if f:GetAttribute("StarterCredit") then line..="   •   Starter" elseif selected=="sewer" then line..="   •   Journal +$20 on first post" end
  label(content,line,10,300,294,19,10,C.mint,true).TextTruncate=Enum.TextTruncate.AtEnd
  button(content,"GPS  /  ROUTE",8,322,145,37,function()
   local route=selected
   if f:GetAttribute("Region")=="Downtown" and not p:GetAttribute("RegionUnlocked") then route="goldengate" end
   p:SetAttribute("RoamGPS",route); RS.RoamRemotes.SelectGPS:FireServer(route); openPhone(false)
  end,true)
  local rule=label(content,"TIER "..(f:GetAttribute("Tier") or 1).."  •  "..req.." followers",159,322,147,37,10,C.muted,true);rule.TextXAlignment=Enum.TextXAlignment.Center
  if p:GetAttribute("RoamGPS") then
   button(content,"CLEAR GPS",8,363,298,24,function() p:SetAttribute("RoamGPS",nil); RS.RoamRemotes.SelectGPS:FireServer(nil); render() end,false)
  end
 end
end
local Notes=require(RS:WaitForChild("RoamFieldNotes"))
local function framedWalkers()
 local visible={}
 local folder=workspace:FindFirstChild("RoamPedestrians")
 if folder then
  for _,model in folder:GetChildren() do visible[model.Name]=true end
 end
 return visible
end
function photo.message(text)
 if photo.toast then
  photo.toast.Text=text
  photo.toast.Visible=text~=""
  photo.untilTime=os.clock()+3
 end
end
function photo.take(free)
 if menu.MenuIsOpen or not windowActive or not equipped or (opened and page~="Camera") or UIS:GetFocusedTextBox() then return end
 local cam=workspace.CurrentCamera
 if not cam or photo.capturing or os.clock()-photo.last<.52 then return end
 local area=p:GetAttribute("CurrentInterior") or ""
 local field=area~="" and area~="home" and info(area)
 local target=field and not selfieMode and not free and aim(area)
 local action,location,subject="Scene","scene",nil
 if opened and selfieMode then
  action="Selfie";location="selfie";subject=captureAvatarPose()
 elseif target then
  action="Capture";location=area;subject=target.Name
 elseif not opened then return
 elseif field and not free then
  photo.message("Aim at a PHOTO marker or use the round shutter for a free shot.")
  return
 end
 if action=="Scene" and os.clock()-(photo.lastScene or -10)<3 then
  photo.message("Wait a moment before taking another photo.")
  return
 end
 photo.last=os.clock()
 local framing=photo.frame(cam)
 if not framing then return end
 if action=="Scene" then photo.lastScene=os.clock() end
 remote:FireServer(action,location,subject,cam.CFrame.LookVector,framedWalkers(),framing)
 if photo.shutter then
  photo.shutter.BackgroundColor3=C.mint
  Tween:Create(photo.shutter,TweenInfo.new(.32),{BackgroundColor3=C.white}):Play()
 end
end
function photo.stopSelfie()
 local state=photo.front
 if not state then return end
 photo.front=nil
 Run:UnbindFromRenderStep("RoamFrontLens")
 if state.hum.Parent then state.hum.AutoRotate=state.rotate end
 for part,alpha in state.parts do if part.Parent then part.LocalTransparencyModifier=alpha end end
 if state.camera.Parent then
  state.camera.CFrame=state.cf
  state.camera.Focus=state.focus
  state.camera.CameraType=state.kind
 end
end
function photo.startSelfie()
 local char=p.Character
 local root=char and char:FindFirstChild("HumanoidRootPart")
 local head=char and char:FindFirstChild("Head")
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 local cam=workspace.CurrentCamera
 if not root or not head or not hum or not cam then return false end
 local state={camera=cam,cf=cam.CFrame,kind=cam.CameraType,focus=cam.Focus,hum=hum,rotate=hum.AutoRotate,parts={}}
 photo.front=state
 for _,v in char:GetDescendants() do
  if (v:IsA("BasePart") or v:IsA("Decal")) and not v:IsDescendantOf(tool) then
   state.parts[v]=v.LocalTransparencyModifier
   v.LocalTransparencyModifier=0
  end
 end
 hum.AutoRotate=false
 cam.CameraType=Enum.CameraType.Scriptable
 local function update()
  if not root.Parent or not head.Parent or workspace.CurrentCamera~=cam then photo.stopSelfie();return end
  local eye=root.Position+root.CFrame.LookVector*7+Vector3.new(0,2.2,0)
  cam.CFrame=CFrame.lookAt(eye,head.Position)
  cam.Focus=CFrame.new(head.Position)
 end
 update()
 Run:BindToRenderStep("RoamFrontLens",Enum.RenderPriority.Camera.Value+1,update)
 return true
end
function photo.close()
 if photo.capturing then photo.capturing.after=nil;photo.restore(photo.capturing) end
 if photo.keys then photo.keys:Destroy();photo.keys=nil end
 photo.stopSelfie()
 if photo.tick then photo.tick:Disconnect();photo.tick=nil end
 if photo.ui then photo.ui:Destroy();photo.ui=nil end
 for screenGui in photo.hidden do if screenGui.Parent then screenGui.Enabled=true end end
 table.clear(photo.hidden)
 photo.toast=nil;photo.shutter=nil;photo.back=nil
 selfieMode=false
 phone.Visible=opened
 quick.Visible=equipped and not opened
end
local function cameraPage()
 if (p:GetAttribute("Battery") or 100)<=0 then
  label(content,"Recharge at the studio dock.",10,12,290,38,14,C.amber,true)
  button(content,"GPS TO STUDIO",10,65,286,38,function() RS.RoamRemotes.SelectGPS:FireServer("home");openPhone(false) end,true)
  return
 end
 if photo.ui then return end
 local ui=Instance.new("ScreenGui")
 ui.Name="RoamViewfinder";ui.DisplayOrder=40;ui.IgnoreGuiInset=true;ui.ResetOnSpawn=true
 ui.Parent=p.PlayerGui;photo.ui=ui
 phone.Visible=false;quick.Visible=false
 for _,name in {"RoamStatus","RoamSprint","RoamGPSDisplay","RoamFieldGuide"} do
  local other=p.PlayerGui:FindFirstChild(name)
  if other and other.Enabled then photo.hidden[other]=true;other.Enabled=false end
 end
 local lines=box(ui,0,0,0,0,C.bg)
 lines.Name="Composition";lines.Size=UDim2.fromScale(1,1);lines.BackgroundTransparency=1;lines.Visible=photo.grid
 for j=1,2 do
  for _,vertical in {false,true} do
   local line=box(lines,0,0,1,1,C.white)
   line.BackgroundTransparency=.63
   line.Size=vertical and UDim2.new(0,1,1,0) or UDim2.new(1,0,0,1)
   line.Position=vertical and UDim2.fromScale(j/3,0) or UDim2.fromScale(0,j/3)
  end
 end
 local function plate(name,width,height)
  local frame=box(ui,0,0,width,height,C.bg,16)
  frame.Name=name;frame.BackgroundTransparency=.12
  frame.AnchorPoint=Vector2.new(.5,0)
  outline(frame,C.white,1,.83)
  return frame
 end
 local top=plate("Controls",342,48)
 local back=button(top,"‹  PHONE",6,6,82,36,function() switch("Home") end,false)
 back.Name="Back";photo.back=back
 local status=label(top,"",90,6,162,36,12,C.mint,true)
 status.TextXAlignment=Enum.TextXAlignment.Center
 local grid
 grid=button(top,"GRID",254,6,82,36,function()
  photo.grid=not photo.grid;lines.Visible=photo.grid
  grid.Text=photo.grid and "GRID ON" or "GRID"
 end,false)
 grid.Name="Grid";grid.Text=photo.grid and "GRID ON" or "GRID"
 local dock=plate("CameraDock",342,78)
 dock.AnchorPoint=Vector2.new(.5,1)
 local flip,gallery
 local function keyLabels()
  local keyboard=UIS.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
  flip.Text=(keyboard and "F   " or "")..(selfieMode and "WORLD" or "SELFIE")
  gallery.Text=keyboard and "G   GALLERY" or "GALLERY"
 end
 local function flipCamera()
  if selfieMode then photo.stopSelfie();selfieMode=false else selfieMode=photo.startSelfie() end
  keyLabels()
 end
 local function openGallery()
  tearDown();page="Gallery";cameraLook();render()
 end
 flip=button(dock,"SELFIE",10,18,97,42,flipCamera,false)
 flip.Name="Flip"
 local shoot=button(dock,"",141,9,60,60,function() photo.take(true) end,true)
 shoot.Name="Shutter";shoot.BackgroundColor3=C.white;photo.shutter=shoot
 shoot:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(1,0)
 outline(box(shoot,4,4,52,52,C.white,26),C.bg,2,0)
 gallery=button(dock,"GALLERY",235,18,97,42,openGallery,false)
 gallery.Name="Gallery"
 keyLabels()
 local keys=Instance.new("InputContext")
 keys.Name="RoamCameraShortcuts";keys.Priority=toggle.Parent.Priority+1;keys.Sink=false
 photo.keys=keys
 local function bind(name,key,callback)
  local action=Instance.new("InputAction")
  action.Name=name;action.Type=Enum.InputActionType.Bool
  local binding=Instance.new("InputBinding")
  binding.KeyCode=key;binding.Parent=action
  local function invoke()
   if photo.ui~=ui or not equipped or not opened or page~="Camera" then return end
   if not windowActive or menu.MenuIsOpen or UIS:GetFocusedTextBox() then return end
   if photo.capturing then photo.capturing.after=invoke;return end
   callback()
  end
  action.Pressed:Connect(invoke)
  action.Parent=keys
 end
 bind("FlipLens",Enum.KeyCode.F,flipCamera)
 bind("OpenGallery",Enum.KeyCode.G,openGallery)
 keys.Enabled=true;keys.Parent=toggle.Parent.Parent
 local tip=label(dock,"",0,-28,342,24,12,C.white,true)
 tip.TextXAlignment=Enum.TextXAlignment.Center;tip.TextStrokeTransparency=.32
 local badge=button(ui,"",0,0,318,42,function() photo.take(false) end,true)
 badge.Name="Subject";badge.AnchorPoint=Vector2.new(.5,1);badge.Visible=false
 local toast=plate("Feedback",342,43)
 local msg=label(toast,"",10,0,322,43,12,C.white,true)
 msg.TextXAlignment=Enum.TextXAlignment.Center;msg.TextWrapped=true;toast.Visible=false
 photo.toast=msg
 local function fit()
  local size=ui.AbsoluteSize
  local scale=math.clamp(math.min((size.X-24)/342,size.Y/480),.72,1.12)
  local short=size.Y<525
  for _,item in {top,dock,badge,toast} do
   local sc=item:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
   sc.Scale=scale;sc.Parent=item
  end
  local y=size.X<790 and 61 or 40
  top.Position=UDim2.new(.5,0,0,y)
  toast.Position=UDim2.new(.5,0,0,y+56*scale)
  local bottom=short and 53 or 82
  dock.Position=UDim2.new(.5,0,1,-bottom)
  badge.Position=UDim2.new(.5,0,1,-bottom-110*scale)
 end
 ui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit);fit()
 cameraLook()
 local elapsed=1
 photo.tick=Run.Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<.2 then return end;elapsed=0
  local cam=workspace.CurrentCamera;if not cam then return end
  local area=p:GetAttribute("CurrentInterior") or ""
  local field=area~="" and area~="home" and info(area)
  local mode=selfieMode and "SELFIE" or ({"SD","HD","PRO"})[(p:GetAttribute("GearTier") or 0)+1]
  status.Text=string.format("ROAM   /   %s    %d%%",mode,math.ceil(p:GetAttribute("Battery") or 100))
  local desktop=UIS.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
  keyLabels()
  tip.Text=desktop and ("Q  shutter     •     Tap "..({"Ctrl","C","V"})[holdIndex]..(interacting and " to look around" or " for controls")) or UIS.PreferredInput==Enum.PreferredInput.Gamepad and "X  shutter     •     Y  exit" or ""
  toast.Visible=os.clock()<(photo.untilTime or 0) and msg.Text~=""
  local target=not selfieMode and field and aim(area)
  badge.Visible=false
  if target then
   local done=p:GetAttribute("Shot_"..area.."_"..target.Name)
   badge.Text=(done and "✓  " or "CAPTURE   /   ")..(target:GetAttribute("Label") or target.Name)
   badge.Visible=true;badge.Interactable=not done
  elseif not selfieMode and field then
   tip.Text=display(area).."    •    "..count(area).." captured    /    Aim at a PHOTO marker"
  elseif not selfieMode then
   local note=Notes.match(area~="" and area or "street",cam.CFrame.Position,cam.CFrame.LookVector,p.Character,RS:GetAttribute("RoamDaylight"))
   if note and (not note.Downtown or p:GetAttribute("RegionUnlocked")) then
    badge.Text=(p:GetAttribute("Note_"..note.Id) and "✓  " or "+  ")..note.Title
    badge.Interactable=true;badge.Visible=true
   end
  end
 end)
 if UIS.PreferredInput==Enum.PreferredInput.Gamepad then menu.SelectedObject=shoot end
end
local function feedPage()
 if accountPicker then
  label(content,"CREATOR ACCOUNTS",10,2,294,25,16,C.white,true)
  label(content,"Players in this server",10,29,294,20,11,C.muted,false)
  local list=Instance.new("ScrollingFrame");list.Position=UDim2.fromOffset(8,55);list.Size=UDim2.fromOffset(298,279)
  list.BackgroundColor3=C.panel;list.BorderSizePixel=0;list.ScrollBarThickness=4;list.ScrollBarImageColor3=C.mint;list.Parent=content;round(list,10)
  local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,5);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=list
  local pad=Instance.new("UIPadding");pad.PaddingTop=UDim.new(0,6);pad.PaddingLeft=UDim.new(0,5);pad.PaddingRight=UDim.new(0,8);pad.Parent=list
  local people=Players:GetPlayers();table.sort(people,function(a,b) if a==p then return true elseif b==p then return false end;return a.Name<b.Name end)
  for i,other in ipairs(people) do
   local row=button(list,"",0,0,280,49,function()
    feedOwnerId=other.UserId;feedOwnerName=other.Name;accountPicker=false;feedCache=nil;feedLoading=false;requestPosts(0);render()
   end,false);row.Size=UDim2.new(1,-2,0,49);row.LayoutOrder=i
   local pic=Instance.new("ImageLabel");pic.BackgroundColor3=C.bg;pic.BorderSizePixel=0;pic.Position=UDim2.fromOffset(6,5);pic.Size=UDim2.fromOffset(39,39)
   pic.Image="rbxthumb://type=AvatarHeadShot&id="..other.UserId.."&w=100&h=100";pic.Parent=row;round(pic,20)
   local name=label(row,other.DisplayName,53,3,205,23,12,C.white,true);name.TextTruncate=Enum.TextTruncate.AtEnd
   label(row,"@"..other.Name..(other==p and "  ·  You" or ""),53,24,215,19,10,C.muted,false)
  end
  local function fit() list.CanvasSize=UDim2.fromOffset(0,#people*54+12) end
  layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit);fit()
  button(content,"BACK TO FEED",8,345,298,34,function() accountPicker=false;render() end,true)
  return
 end
 local owner=Players:GetPlayerByUserId(feedOwnerId)
 if not owner then owner=p;feedOwnerId=p.UserId;feedOwnerName=p.Name;feedCache=nil end
 local pic=Instance.new("ImageLabel");pic.BackgroundColor3=C.raised;pic.BorderSizePixel=0;pic.Position=UDim2.fromOffset(8,3);pic.Size=UDim2.fromOffset(40,40)
 pic.Image="rbxthumb://type=AvatarHeadShot&id="..feedOwnerId.."&w=100&h=100";pic.Parent=content;round(pic,20)
 local handle=label(content,"@"..feedOwnerName,55,1,153,21,12,C.mint,true);handle.TextTruncate=Enum.TextTruncate.AtEnd
 local done=0;for _,it in catalog:GetChildren() do if owner:GetAttribute("Posted_"..it.Name) then done+=1 end end
 local line=string.format("%s followers   •   %s posts   •   %d explored",owner:GetAttribute("Followers") or 0,feedCache and feedCache.Total or "…",done)
 label(content,line,54,22,254,21,10,C.muted,false).TextTruncate=Enum.TextTruncate.AtEnd
 button(content,"ACCOUNTS",211,1,94,23,function() accountPicker=true;render() end,false).TextSize=10
 button(content,"MY FEED",8,47,93,25,function() feedOwnerId=p.UserId;feedOwnerName=p.Name;feedCache=nil;requestPosts(0);render() end,false).TextSize=10
 button(content,"REFRESH",107,47,93,25,function() feedCache=nil;requestPosts(0);render() end,false).TextSize=10
 button(content,"DISCOVERIES",206,47,99,25,function()
  if content:FindFirstChild("DiscoverySheet") then return end
  local panel=box(content,4,76,305,307,C.panel,12);panel.Name="DiscoverySheet";panel.ZIndex=11;panel.Active=true
  local i=0
  for _,d in catalog:GetChildren() do if d.Name~="home" then
   local hit=owner:GetAttribute("Posted_"..d.Name)==true
   local row=label(panel,(hit and "✓   " or "–   ")..display(d.Name),12,4+i*25,267,24,11,hit and C.mint or C.muted,true)
   row.ZIndex=12;row.TextTruncate=Enum.TextTruncate.AtEnd;i+=1
  end end
  button(panel,"BACK",10,264,285,32,function() panel:Destroy() end,true).ZIndex=12
 end,false).TextSize=10
 if not feedCache and not feedLoading then requestPosts(0) end
 if not feedCache then label(content,"Loading saved posts…",10,70,290,34,12,C.muted,false);return end
 if feedCache.Error then
  label(content,"Feed unavailable. Try again.",10,70,290,34,12,C.amber,false)
  button(content,"RELOAD",10,110,100,30,function() feedCache=nil;requestPosts(0) end,true);return
 end
 local items=feedCache.Items or {}
 local sc=Instance.new("ScrollingFrame");sc.Name="PostList";sc.Position=UDim2.fromOffset(5,78);sc.Size=UDim2.fromOffset(304,256)
 sc.BackgroundTransparency=1;sc.BorderSizePixel=0;sc.ScrollBarThickness=4;sc.ScrollBarImageColor3=C.mint;sc.CanvasSize=UDim2.fromOffset(0,#items*222);sc.Parent=content
 if #items==0 then label(sc,"No posts yet.",8,6,285,44,12,C.muted,false) end
 for i,post in ipairs(items) do
  local card=box(sc,3,(i-1)*222,292,215,C.panel,11)
  local own=post.OwnerId==p.UserId
  local title=label(card,string.format("#%s  /  %s",tostring(post.Sequence or i),snapshotAttributes(post)),9,3,own and 190 or 273,25,11,C.white,true)
  title.TextTruncate=Enum.TextTruncate.AtEnd
  if own and post.Sequence then
   button(card,"DELETE",222,5,62,21,function() confirmDelete(post.Sequence) end,false).TextSize=9
  end
  local poses=rowsOf(post);local k=((post._Selected or 1)-1)%math.max(1,#poses)+1;local view
  if poses[k] then view=renderPose(card,post,poses[k][2],8,30,276,120);attachZoom(view,post,poses[k][2])
  else label(card,"Photo unavailable",8,30,276,120,11,C.muted,false) end
  local caption=label(card,post.Caption or "",9,177,271,32,10,C.white,false);caption.TextWrapped=true;caption.TextTruncate=Enum.TextTruncate.AtEnd
  local date=tonumber(post.Time) and os.date("!%b %d, %Y  %H:%M UTC",post.Time) or "Saved"
  label(card,(post.Kind=="Selfie" and "SELFIE" or "PHOTO").."  ·  "..date,9,151,198,24,9,C.muted,false)
  if #poses>1 then
   local nextButton
   nextButton=button(card,k.." / "..#poses.."  >",209,151,74,24,function()
    k=k%#poses+1;post._Selected=k
    if view then view:Destroy() end
    view=renderPose(card,post,poses[k][2],8,30,276,120);attachZoom(view,post,poses[k][2])
    nextButton.Text=k.." / "..#poses.."  >"
   end,false)
  end
 end
 button(content,"OLDER",8,342,86,29,function() if feedPageNum>1 then requestPosts(feedPageNum-1) end end,false)
 label(content,"PAGE "..feedPageNum.." / "..(feedCache.Pages or 1),101,342,105,29,9,C.muted,true)
 button(content,"NEWER",217,342,89,29,function() if feedPageNum<(feedCache.Pages or 1) then requestPosts(feedPageNum+1) end end,false)
end

local galleryRemote=RS:WaitForChild("RoamRemotes"):WaitForChild("GalleryAction")
local galleryCache,galleryLoading,galleryModal=nil,false,nil
local galleryBusy=false
local lastGalleryCall=-10
local function galleryCall(action,id,caption,done)
 task.spawn(function()
  while galleryBusy do task.wait(.06) end
  galleryBusy=true
  task.wait(math.max(0,.4-(os.clock()-lastGalleryCall)))
  lastGalleryCall=os.clock()
  local ok,result=pcall(function() return galleryRemote:InvokeServer(action,id,caption) end)
  galleryBusy=false
  done(ok and type(result)=="table" and result or {Error="Connection failed. Try again."})
 end)
end
local pendingDraft
local function openDraft(id)
 if pendingDraft or (galleryModal and galleryModal.Parent) then return end
 local ticket={}
 pendingDraft=ticket
 galleryCall("Get",id,nil,function(result)
  if pendingDraft~=ticket then return end
  pendingDraft=nil
  if not opened or page~="Gallery" or galleryModal and galleryModal.Parent then return end
  if result.Error or not result.Record then notice.Text=result.Error or "Draft unavailable.";return end
  local record=result.Record
  local poses={}
  for i=1,4 do local v=record.Photos and record.Photos["Shot"..i];if v then poses[#poses+1]=v end end
  if record.Photos and record.Photos.Selfie then poses[#poses+1]=record.Photos.Selfie end
  local overlay=Instance.new("ScreenGui");overlay.Name="RoamDraftViewer";overlay.DisplayOrder=85;overlay.ResetOnSpawn=false
  overlay.Parent=p:WaitForChild("PlayerGui");galleryModal=overlay
  overlay.Destroying:Connect(function() if galleryModal==overlay then galleryModal=nil end end)
  local shade=Instance.new("Frame");shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new(0,0,0)
  shade.BackgroundTransparency=.3;shade.Active=true;shade.Parent=overlay
  local panel=box(shade,0,0,470,366,C.panel,16);panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5)
  fitOverlay(panel,470,366)
  local draftTitle=label(panel,record.Name or "Photo draft",12,4,258,28,15,C.white,true)
  draftTitle.TextTruncate=Enum.TextTruncate.AtEnd
  button(panel,"×",429,5,30,27,function() overlay:Destroy() end,false).Modal=false
  local k,view=1,nil
  local saving=false
  local export
  export=button(panel,"SAVE ORIGINAL",274,5,145,27,function()
   local pose=poses[k]
   local image=pose and pose.FrameKey and photo.recent[pose.FrameKey]
   if saving or not image then return end
   saving=true;export.Text="SAVING…"
   local ok=pcall(function()
    game:GetService("CaptureService"):PromptSaveCapturesToGallery({image},function(result)
     saving=false
     if export.Parent and poses[k]==pose then
      export.Text=(result and result[image]) and "SAVED TO CAPTURES" or "SAVE ORIGINAL"
     end
    end)
   end)
   if not ok then saving=false;export.Text="SAVE UNAVAILABLE" end
  end,false)
  export.Name="SaveOriginal";export.TextSize=10;export.TextColor3=C.mint
  local function show()
   if view then view:Destroy();view=nil end
   local pose=poses[k]
   export.Visible=pose~=nil and pose.FrameKey~=nil and photo.recent[pose.FrameKey]~=nil
   export.Text="SAVE ORIGINAL"
   if pose then view=renderPose(panel,record,pose,10,37,450,213) end
  end
  show()
  if #poses>1 then button(panel,"NEXT PHOTO",343,254,117,26,function() k=k%#poses+1;show() end,false).TextSize=10 end
  label(panel,"CAPTION",12,255,180,22,10,C.mint,true)
  local input=Instance.new("TextBox");input.Position=UDim2.fromOffset(10,282);input.Size=UDim2.fromOffset(450,31)
  input.BackgroundColor3=C.bg;input.TextColor3=C.white;input.PlaceholderText="Add a caption (optional)"
  input.PlaceholderColor3=C.muted;input.Font=Enum.Font.GothamMedium;input.TextSize=12;input.Text=""
  input.ClearTextOnFocus=false;input.Parent=panel;round(input,7)
  local msg=label(panel,"",12,313,446,17,10,C.amber,false)
  local busy,confirm=false,false
  local del
  del=button(panel,"DELETE",10,333,112,26,function()
   if busy then return end
   if not confirm then confirm=true;del.Text="CONFIRM DELETE";msg.Text="Delete this draft permanently?";return end
   busy=true;galleryCall("Delete",id,nil,function(res)
    if not overlay.Parent then return end
    busy=false
    if res.Ok then overlay:Destroy();galleryCache=nil;render() else msg.Text=res.Error or "Delete failed." end
   end)
  end,false);del.Modal=false
  button(panel,"PUBLISH",330,333,130,26,function()
   if busy then return end
   busy=true;msg.Text="Publishing…"
   galleryCall("Publish",id,input.Text,function(res)
    if not overlay.Parent then return end
    busy=false
    if res.Ok then overlay:Destroy();galleryCache=nil;feedCache=nil;feedOwnerId=p.UserId;feedOwnerName=p.Name
     if opened and page=="Gallery" then render();notice.Text="Published. Open Feed from Home to view." end
    else msg.Text=res.Error or "Publish failed. Your draft is safe." end
   end)
  end,true).Modal=false
 end)
end
local previews={}
local function thumbnail(row,id)
 local function show(record)
  if not row.Parent or not record then return end
  local shots=record.Photos
  local pose=shots and (shots.Selfie or shots.Shot1 or shots.Shot2 or shots.Shot3 or shots.Shot4)
  if not pose then return end
  local v=renderPose(row,record,pose,5,4,60,41)
  if v then
   for _,o in v:GetChildren() do if o:IsA("GuiObject") and o.Name~="LocalCapture" then o.Visible=false end end
   v.Active=false
  end
 end
 if previews[id] then show(previews[id]);return end
 local cache=galleryCache
 if pendingDraft or galleryModal or galleryBusy or page~="Gallery" or not opened then return end
 galleryCall("Get",id,nil,function(r)
  if galleryCache~=cache or not r.Record then return end
  previews[id]=r.Record
  show(r.Record)
 end)
end
local function galleryPage()
 label(content,"PHOTO GALLERY",10,2,177,25,16,C.white,true)
 button(content,"NOTES  "..(p:GetAttribute("NoteCount") or 0).."/"..#Notes.List,194,1,111,26,function()
  if content:FindFirstChild("NotesPanel") then return end
  local pane=box(content,3,0,307,385,C.panel,12);pane.Name="NotesPanel";pane.Active=true;pane.ZIndex=15
  local function text(s,x,y,h,size,color)
   local l=label(pane,s,x,y,279,h,size,color,true);l.ZIndex=16;l.TextWrapped=true;return l
  end
  text((p:GetAttribute("NoteCount") or 0)>=5 and "FIELD NOTES   •   CURATOR ✓" or "FIELD NOTES",12,6,24,15,C.mint)
  text("In Camera, aim in World mode until the title appears. Tap the shutter, then publish from Gallery.",12,30,42,10,C.muted)
  local rows=Instance.new("ScrollingFrame")
  rows.Name="NoteRows";rows.BackgroundTransparency=1;rows.BorderSizePixel=0;rows.ZIndex=16
  rows.Position=UDim2.fromOffset(0,74);rows.Size=UDim2.fromOffset(301,257)
  rows.CanvasSize=UDim2.fromOffset(0,#Notes.List*42+3);rows.ScrollBarThickness=3;rows.ScrollBarImageColor3=C.mint;rows.Parent=pane
  for i,note in ipairs(Notes.List) do
   local done=p:GetAttribute("Note_"..note.Id)
   local y=(i-1)*42
   text((done and "✓  " or "0"..i.."   ")..note.Title,12,y,21,13,done and C.mint or C.white).Parent=rows
   text(note.Downtown and not p:GetAttribute("RegionUnlocked") and "Unlock the Golden Gate crossing" or note.Hint,12,y+20,18,11,C.muted).Parent=rows
  end
  button(pane,"BACK TO DRAFTS",12,339,283,34,function() pane:Destroy() end,true).ZIndex=16
 end,false).TextSize=11
 label(content,"Private drafts  /  select to preview and publish",10,29,294,20,10,C.muted,false)
 if not galleryCache and not galleryLoading then
  galleryLoading=true
  galleryCall("List",nil,nil,function(res)
   galleryLoading=false
   if not res.Error then galleryCache=res.Items or {} else galleryCache={Error=res.Error} end
   if opened and page=="Gallery" then render() end
  end)
 end
 if not galleryCache then label(content,"Loading drafts…",10,58,294,28,12,C.muted,false);return end
 if galleryCache.Error then
  label(content,galleryCache.Error,10,58,294,32,11,C.amber,false)
  button(content,"RETRY",10,96,100,30,function() galleryCache=nil;render() end,true);return
 end
 local sc=Instance.new("ScrollingFrame");sc.Position=UDim2.fromOffset(8,55);sc.Size=UDim2.fromOffset(298,325)
 sc.BackgroundColor3=C.panel;sc.BorderSizePixel=0;sc.ScrollBarThickness=4;sc.ScrollBarImageColor3=C.mint
 sc.CanvasSize=UDim2.fromOffset(0,#galleryCache*54+8);sc.Parent=content;round(sc,9)
 if #galleryCache==0 then label(sc,"No drafts yet. Capture a photo in Camera.",8,8,282,38,11,C.muted,false) end
 for i,item in ipairs(galleryCache) do
  local row=button(sc,"",4,(i-1)*54+4,288,49,function() openDraft(item.Id) end,false)
  local want=i<=(p:GetAttribute("ReducedEffects") and 1 or 3)
  if want then task.delay((i-1)*.65,function() if row.Parent then thumbnail(row,item.Id) end end) end
  local x=want and 73 or 9
  local title=label(row,item.Name or "Draft",x,3,278-x,23,12,C.white,true);title.TextTruncate=Enum.TextTruncate.AtEnd
  local hint=item.Kind=="Field" and (item.Count.." / 2 subjects") or string.upper(item.Kind or "PHOTO")
  label(row,hint.."  ·  PREVIEW  ›",x,25,278-x,20,10,C.muted,false)
 end
end

local previousApp
local function setPreview(active)
 if tool:GetAttribute("Previewing")==active then return end
 tool:SetAttribute("Previewing",active)
 remote:FireServer("Preview",active and "on" or "off")
end
switch=function(app)
 if app~="Home" and page~="Home" then return end
 if app=="Home" then tearDown();accountPicker=false end
 page=app;cameraLook();render()
end
local function launchIcon(name,x,y,tint,action)
 local tile=button(content,"",x,y,53,53,action,false)
 tile.Name="Launch"..name;tile.BackgroundColor3=C.white
 tile:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,15)
 gradient(tile,tint:Lerp(Color3.new(1,1,1),.24),tint:Lerp(rgb(2,25,34),.17),65)
 local title=label(content,name,x-10,y+56,73,17,11,C.white,true);title.TextXAlignment=Enum.TextXAlignment.Center
 local function shape(a,b,w,h,r,col) return box(tile,a,b,w,h,col or C.white,r) end
 if name=="Camera" then
  shape(10,17,33,23,7,C.bg);shape(19,13,15,8,3,C.bg)
  shape(17,19,18,18,10,C.muted);shape(20,22,12,12,8,C.bg);shape(26,23,4,4,2,C.mint)
 elseif name=="Spots" then
  shape(21,24,12,12,2).Rotation=45;shape(15,11,24,24,14);shape(22,18,10,10,8,rgb(20,101,100))
 elseif name=="Feed" then
  shape(11,14,31,23,10);shape(16,30,9,9,2).Rotation=45
  for j=0,2 do shape(18+j*7,23,4,4,3,rgb(64,55,117)) end
 elseif name=="Journal" then
  shape(14,10,26,33,5);shape(18,10,2,33,1,tint)
  for j=0,2 do shape(23,18+j*5,12,2,1,tint) end
 elseif name=="Device" then
  for j=0,2 do shape(12,15+j*10,29,3,2);shape(j==1 and 30 or 17,12+j*10,9,9,5,C.bg) end
 elseif name=="Studio" then
  shape(15,17,23,23,4).Rotation=45;shape(16,24,21,16,3);shape(23,29,7,11,1,tint)
 elseif name=="Light" then
  shape(17,11,20,18,8);shape(22,24,10,17,3);shape(24,28,6,5,2,tint)
 else
  for j=0,5 do
   local a=j*math.pi/3
   local petal=shape(20+math.cos(a)*10,17+math.sin(a)*10,13,19,8,Color3.fromHSV(j/6,.62,1))
   petal.Rotation=j*60+90;petal.BackgroundTransparency=.12
  end
  shape(21,21,11,11,6)
 end
end
local function homePage()
 local sky=box(content,1,0,312,192,C.white,23)
 local dark=RS:GetAttribute("RoamDaylight")==false
 tintGlass.Color=ColorSequence.new(dark and rgb(36,45,91) or rgb(27,103,109),rgb(7,13,29))
 gradient(sky,dark and rgb(8,16,45) or rgb(16,42,69),dark and rgb(62,70,129) or rgb(212,134,105),87)
 local rng=Random.new(72)
 for j=1,17 do
  local px=rng:NextInteger(20,293)
  box(sky,px,rng:NextInteger(10,75),2,2,C.white,1).BackgroundTransparency=rng:NextNumber(.33,.83)
 end
 box(sky,222,40,52,52,dark and rgb(210,226,251) or rgb(255,221,165),28)
 if dark then
  box(sky,232,51,8,7,rgb(189,206,238),4)
  box(sky,250,70,12,12,rgb(197,213,243),6)
 end
 local sea=box(sky,0,132,312,60,C.white,22)
 local water=dark and rgb(36,58,96) or rgb(55,106,126)
 gradient(sea,water,rgb(16,33,56))
 box(sky,0,130,312,23,water)
 for j=1,26 do box(sky,rng:NextInteger(193,266),rng:NextInteger(136,180),rng:NextInteger(4,22),1,dark and rgb(172,227,255) or rgb(255,211,166),1).BackgroundTransparency=.54 end
 local ink=rgb(16,36,53)
 for j=1,12 do local h=rng:NextInteger(6,29);box(sky,3+(j-1)*10,132-h,10,h,ink,1) end
 for _,x in {139,265} do
  for _,offset in {-5,5} do box(sky,x+offset,65,4,72,ink) end
  for j=0,3 do box(sky,x-5,67+j*14,14,3,ink) end
 end
 box(sky,86,116,226,5,ink)
 for j=0,26 do
  local x=100+j*8
  local y=x<139 and 67+(139-x)*1.25 or x>265 and 67+(x-265)*1.14 or 109-42*((x-202)/63)^2
  box(sky,x,y,1,math.max(1,117-y),ink)
  local cable=box(sky,x-4,y,10,2,ink,1)
  cable.Rotation=x<139 and -51 or x>265 and 48 or math.deg(math.atan(-84*(x-202)/3969))
 end
 if dark then
  for _,x in {136,146,262,272} do box(sky,x,63,3,3,rgb(255,120,94),2) end
  for i=1,16 do box(sky,90+i*13,116,2,2,rgb(244,211,152),1) end
  for j=0,9 do box(sky,7+j*10,128,2,2,C.amber,1) end
 end
 local routeId=p:GetAttribute("RoamGPS")
 if routeId then
  local chip=box(sky,12,151,182,29,rgb(7,25,37),14)
  chip.BackgroundTransparency=.12
  local txt=label(chip,"↗  "..(routeId=="fernTrail" and "Fern Ridge" or routeId=="home" and "Creator Studio" or display(routeId)),10,1,161,26,11,C.mint,true)
  txt.TextTruncate=Enum.TextTruncate.AtEnd
 end
 label(sky,"ROAM    /    FIELD",18,14,184,20,10,C.mint,true)
 local time=label(content,clockText(),18,30,165,54,40,C.white,true);time.Name="LocalTime"
 local current=p:GetAttribute("CurrentInterior") or ""
 local loc=current=="home" and "Creator Studio" or current=="" and (p.Character and p.Character:GetPivot().X>830 and "Downtown" or "Bayview") or display(current)
 local place=label(sky,loc,18,81,113,18,11,C.white,true);place.TextTruncate=Enum.TextTruncate.AtEnd
 local dock=box(content,0,302,314,87,C.white,23);dock.BackgroundTransparency=.92
 for j,name in {"Journal","Studio","Light","Device","Spots","Camera","Gallery","Feed"} do
  local col=({rgb(207,114,63),rgb(32,124,186),rgb(214,161,34),rgb(97,115,139),rgb(16,177,148),rgb(163,200,216),rgb(230,238,245),rgb(103,81,198)})[j]
  launchIcon(name,13+(j-1)%4*78,j<=4 and 211 or 309,col,function()
   if name=="Studio" then RS.RoamRemotes.SelectGPS:FireServer("home");openPhone(false)
   elseif name=="Light" then remote:FireServer("Light","light")
   else switch(name) end
  end)
 end
end
local function journalPage()
 local h=box(content,5,3,304,104,C.panel,16)
 local accent=Instance.new("UIGradient");accent.Color=ColorSequence.new(Color3.fromRGB(106,255,227),Color3.fromRGB(176,189,249));accent.Rotation=24;accent.Parent=h
 label(h,"FIELD JOURNAL",13,10,195,17,10,C.mint,true)
 local f=label(h,"@"..p.Name,13,28,285,32,20,C.white,true);f.TextTruncate=Enum.TextTruncate.AtEnd
 local n,total=0,0
 for _,d in catalog:GetChildren() do if d.Name~="home" then total+=1;if posted(d.Name) then n+=1 end end end
 local notes=p:GetAttribute("NoteCount") or 0
 local rank=n==total and total>0 and "CITY ARCHIVIST" or notes>=5 and "CURATOR" or n>=4 and "PATHFINDER" or n>=1 and "SCOUT" or "NEW EXPLORER"
 local title=label(h,rank,123,10,168,17,10,C.white,true);title.TextXAlignment=Enum.TextXAlignment.Right
 local percent=math.floor((notes+n)*100/math.max(1,total+#Notes.List)+.5)
 local stats=label(h,string.format("%d/%d places   •   %d/%d notes   •   %d%%",n,total,notes,#Notes.List,percent),13,61,278,19,11,C.muted,false)
 local track=box(h,13,86,278,5,C.line,3)
 if percent>0 then box(track,0,0,math.floor(278*percent/100),5,C.mint,3) end
 local list=Instance.new("ScrollingFrame");list.Name="Log";list.BackgroundTransparency=1;list.BorderSizePixel=0
 list.Position=UDim2.fromOffset(8,120);list.Size=UDim2.fromOffset(298,268);list.ScrollBarThickness=3;list.ScrollBarImageColor3=C.mint;list.Parent=content
 local y=0
 local function row(title,col)
  local line=label(list,title,7,y,282,24,12,col,true);line.TextTruncate=Enum.TextTruncate.AtEnd;y+=26
 end
 row("PLACES   /   "..n.." of "..total,C.mint)
 local places=catalog:GetChildren();table.sort(places,function(a,b)return a.Name<b.Name end)
 for _,d in places do if d.Name~="home" then row((posted(d.Name) and "✓   " or "○   ")..display(d.Name),posted(d.Name) and C.white or C.muted) end end
 y+=8;row("FIELD NOTES   /   "..notes.." of "..#Notes.List,C.mint)
 for _,note in Notes.List do local got=p:GetAttribute("Note_"..note.Id);row((got and "✓   " or "○   ")..note.Title,got and C.white or C.muted) end
 list.CanvasSize=UDim2.fromOffset(0,y+5)
end
local function devicePage()
 label(content,"Device",8,5,290,38,24,C.white,true)
 label(content,"@"..p.Name,9,47,286,28,15,C.mint,true)
 label(content,"RECORDING KIT",10,92,286,22,10,C.muted,true)
 label(content,"CONTROLS",10,154,286,24,10,C.muted,true)
 button(content,"Toggle cursor     •     "..({"Left Ctrl","C","V"})[holdIndex],8,180,296,42,function()
  holdIndex=holdIndex%#holdKeys+1;p:SetAttribute("RoamHoldIndex",holdIndex)
  cameraLook();render()
 end,false)
 local help=label(content,"Tap your chosen key to use the phone. Tap it again to look around. On touch, drag outside the phone.",10,231,288,47,11,C.muted,false)
 help.TextWrapped=true
 label(content,(p:GetAttribute("GearName") or "Phone").."   /   "..({"SD","HD","PRO"})[(p:GetAttribute("GearTier") or 0)+1].."   •   Charger "..((p:GetAttribute("ChargerTier") or 0)+1),10,116,298,28,11,C.muted,true)
 button(content,"GPS TO STUDIO",6,315,148,36,function() RS.RoamRemotes.SelectGPS:FireServer("home");openPhone(false) end,false)
 button(content,p:GetAttribute("LampOn") and "LIGHT OFF" or "FLASHLIGHT",160,315,148,36,function() remote:FireServer("Light","light") end,p:GetAttribute("LampOn"))
 local stuck
 local armed=false
 stuck=button(content,"STUCK?",6,357,148,31,function()
  if not armed then
   armed=true;stuck.Text="CONFIRM RESET"
   notice.Text="Return to this room’s entrance or the studio street. Keep all photos."
   task.delay(5,function() if stuck.Parent then armed=false;stuck.Text="STUCK?" end end)
   return
  end
  armed=false;stuck.Text="STUCK?";remote:FireServer("Recover","reset")
 end,false)
 stuck.TextSize=10
 local level=p:GetAttribute("AmbientLevel") or 1
 button(content,level==1 and "AMBIENCE   100%" or level==0 and "AMBIENCE   OFF" or "AMBIENCE   50%",160,357,148,31,function()
  p:SetAttribute("AmbientLevel",level==1 and .5 or level==.5 and 0 or 1)
 end,false).TextSize=10
end
tearDown=function()
 pendingDraft=nil
 accountPicker=false
 setPreview(false)
 for _,modal in {galleryModal,deleteDialog,photoViewer} do if modal then modal:Destroy() end end
 if photo.capturing then photo.capturing.after=nil;photo.restore(photo.capturing) end
 if photo.ui then photo.close() end
 clearContent()
end
render=function()
 if not opened then return end
 local shooting=page=="Camera" and (p:GetAttribute("Battery") or 100)>0
 if photo.ui and not shooting then photo.close() end
 setPreview(shooting)
 if shooting and photo.ui then return end
 if page~=previousApp then
  previousApp=page
  content.Position=UDim2.fromOffset(10,106)
  Tween:Create(content,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.fromOffset(10,91)}):Play()
 end
 clearContent()
 refreshStatus()
 notice.Text=p:GetAttribute("PhoneNotice") or "Explore a location to begin."
 for _,v in ipairs(nav:GetChildren()) do v:Destroy() end
 wallpaper.Visible=page=="Home"
 content.BackgroundTransparency=1
 local key=button(nav,"",47,0,220,40,function() if page~="Home" then switch("Home") end end,false)
 key.Name="HomeButton";key.BackgroundTransparency=1;key:FindFirstChildOfClass("UIStroke").Enabled=false
 key.Selectable=page~="Home"
 if page~="Home" then
  local home=label(key,"Home",0,0,220,20,11,C.muted,true);home.TextXAlignment=Enum.TextXAlignment.Center
 end
 box(key,52,25,116,5,C.white,3).Name="HomeIndicator"
 if page=="Home" then homePage() elseif page=="Journal" then journalPage() elseif page=="Device" then devicePage()
 elseif page=="Spots" then spotsPage() elseif page=="Camera" then cameraPage() elseif page=="Gallery" then galleryPage() else feedPage() end
 if UIS.PreferredInput==Enum.PreferredInput.Gamepad and not photo.ui and not (galleryModal or deleteDialog or photoViewer) then
  menu.SelectedObject=content:FindFirstChildWhichIsA("TextButton",true) or key
 end
end
local captureAction=toggle.Parent:WaitForChild("CapturePhoto")
local quickCapture=button(gui,"",0,0,260,38,function() end,true)
quickCapture.AnchorPoint=Vector2.new(.5,1); quickCapture.Position=UDim2.new(.5,0,.88,0); quickCapture.Visible=false
local function captureNow()
 photo.take(false)
end
UIS.InputBegan:Connect(function(input,processed)
 if not opened or not equipped or not windowActive or processed or menu.MenuIsOpen or UIS:GetFocusedTextBox() then return end
 if input.KeyCode==holdKeys[holdIndex] then
  interacting=not interacting
  cameraLook()
 end
end)
local function resetInteraction()
 interacting=false
 if opened then cameraLook() end
end
UIS.WindowFocusReleased:Connect(function() windowActive=false;resetInteraction() end)
UIS.WindowFocused:Connect(function() windowActive=true;resetInteraction() end)
menu.MenuOpened:Connect(resetInteraction)
menu.MenuClosed:Connect(function() task.defer(resetInteraction) end)
-- Keep cursor mode while editing captions and after leaving the text box.
UIS.TextBoxFocused:Connect(function() if opened then cameraLook() end end)
UIS.TextBoxFocusReleased:Connect(function() task.defer(function() if opened then cameraLook() end end) end)
UIS:GetPropertyChangedSignal("PreferredInput"):Connect(function()
 resize();resetInteraction()
 if not opened then return end
 if UIS.PreferredInput==Enum.PreferredInput.Gamepad then
  local group=photo.ui or photoViewer or deleteDialog or galleryModal or content
  if typeof(group)=="Instance" then menu.SelectedObject=group:FindFirstChildWhichIsA("TextButton",true) end
 elseif menu.SelectedObject and menu.SelectedObject:IsDescendantOf(gui) then menu.SelectedObject=nil end
end)
RS:GetAttributeChangedSignal("RoamDaylight"):Connect(function()
 if opened and page=="Home" then render() end
end)
local life,seat
local function trackCharacter(char)
 if life then life:Disconnect() end
 if seat then seat:Disconnect() end
 local h=char and char:FindFirstChildOfClass("Humanoid")
 if not h then return end
 life=h.Died:Connect(function() if opened then openPhone(false) end end)
 seat=h.Seated:Connect(resetInteraction)
end
p.CharacterAdded:Connect(trackCharacter);trackCharacter(p.Character)
game.Lighting:GetPropertyChangedSignal("ClockTime"):Connect(function()
 if not opened then return end
 clock.Text=clockText()
 local time=content:FindFirstChild("LocalTime")
 if time then time.Text=clock.Text end
end)
captureAction.Pressed:Connect(captureNow)
quickCapture.Activated:Connect(captureNow)
local quickElapsed=0
Run.RenderStepped:Connect(function(dt)
 if not equipped or opened then
  if quickCapture.Visible then quickCapture.Visible=false end
  return
 end
 quickElapsed+=dt; if quickElapsed<.15 then return end; quickElapsed=0
 local area=p:GetAttribute("CurrentInterior") or ""
 local t=equipped and not opened and area~="" and area~="home" and aim(area)
 quickCapture.Visible=t~=nil and t~=false
 if t then
  local taken=p:GetAttribute("Shot_"..area.."_"..t.Name)==true
  quickCapture.Text=taken and "SUBJECT ALREADY CAPTURED" or ("Q  /  CAPTURE  "..(t:GetAttribute("Label") or t.Name))
  quickCapture.BackgroundColor3=taken and C.raised or C.mint
 end
end)
local queued=false
local lastPostCount=p:GetAttribute("PostCount") or 0
p.AttributeChanged:Connect(function(attr)
 if attr=="Battery" then refreshStatus();if opened and page=="Camera" and (p:GetAttribute("Battery") or 0)<=1 then render() end;return end
 if attr=="PhoneNotice" then notice.Text=p:GetAttribute("PhoneNotice") or "";photo.message(notice.Text);return end
 if attr=="NoticeSerial" then if photo.ui then photo.message(p:GetAttribute("PhoneNotice") or "") end;return end
 if attr=="DraftRevision" then
  table.clear(previews);galleryCache=nil
  if opened and page=="Gallery" then render() end
  return
 end
 if attr=="ReducedEffects" or attr=="CameraActive" or attr=="FeedRevision" then return end
 if attr=="Stamina" or attr=="Sprinting" or attr=="SecurityLockUntil" then return end
 if attr=="PostCount" then
  local n=p:GetAttribute("PostCount") or 0
  if n>lastPostCount then
   feedOwnerId=p.UserId;feedOwnerName=p.Name;accountPicker=false;feedCache=nil
   if opened and page=="Feed" then requestPosts(0) end
  end
  lastPostCount=n
 end
 if attr=="CurrentInterior" then
  if photo.ui then photo.close() end
  local a=p:GetAttribute(attr)
  if a and a~="" and a~="home" and info(a) then selected=a end
 end
 if opened and not queued then
  queued=true; task.defer(function() queued=false; render() end)
 end
end)
tool.Equipped:Connect(function()
 page="Home";equipped=true; savedBehavior=UIS.MouseBehavior; savedIcon=UIS.MouseIconEnabled
 local context=RS:FindFirstChild("RoamInputs") and RS.RoamInputs:FindFirstChild("PhoneContext")
 if context then context.Enabled=true end
 local a=p:GetAttribute("CurrentInterior")
 if a and a~="" and a~="home" and info(a) then selected=a end
 openPhone(true)
end)
tool.Unequipped:Connect(function()
 if phoneTween then phoneTween:Cancel();phoneTween=nil end
 if tearDown then tearDown() end
 equipped=false; opened=false;releaseMouse(); tool:SetAttribute("PhoneUIOpen",false); phone.Visible=false; quick.Visible=false
 local context=RS:FindFirstChild("RoamInputs") and RS.RoamInputs:FindFirstChild("PhoneContext")
 if context then context.Enabled=false end
 if savedBehavior then UIS.MouseBehavior=savedBehavior end
 if savedIcon~=nil then UIS.MouseIconEnabled=savedIcon end
end)
toggle.Pressed:Connect(function() if equipped then openPhone(not opened) end end)
script.Destroying:Connect(function() if life then life:Disconnect() end;if seat then seat:Disconnect() end;if opened then releaseMouse() end;tearDown();gui:Destroy() end)
phone:GetPropertyChangedSignal("Visible"):Connect(function() quick.Visible=equipped and not opened and not phone.Visible end)
