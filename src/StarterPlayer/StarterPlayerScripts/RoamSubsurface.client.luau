local p=game:GetService("Players").LocalPlayer
local sound=game:GetService("SoundService")
local collection=game:GetService("CollectionService")
local out=Instance.new("AudioDeviceOutput");out.Name="Underground";out.Parent=sound
local function wire(a,b)
 local w=Instance.new("Wire");w.SourceInstance=a;w.TargetInstance=b;w.Parent=a
end
local echo=Instance.new("AudioReverb");echo.Parent=out;local mix=Instance.new("AudioFader");mix.Name="Ambience";mix.Parent=out;wire(echo,mix);wire(mix,out)
local function adjust() mix.Volume=math.clamp(p:GetAttribute("AmbientLevel") or 1,0,1) end
p:GetAttributeChangedSignal("AmbientLevel"):Connect(adjust);adjust()
local function sample(name,id,level,repeating)
 local a=Instance.new("AudioPlayer");a.Name=name;a.Asset="rbxassetid://"..id;a.Volume=level;a.Looping=repeating;a.Parent=out;wire(a,echo);return a
end
local flow=sample("Flow",9113996221,.18,true)
local drip=sample("Drips",9126190654,.26,false)
local creak=sample("Pipe strain",9126148804,.09,false)
local step=sample("Footfall",87061775498714,.13,false)
local rng=Random.new()
local function pulse(a)
 if a.IsPlaying then a:Stop() end
 a.PlaybackSpeed=rng:NextNumber(.83,1.07)
 a:Play()
end
local visible={}
local function clear()
 flow:Stop();drip:Stop();creak:Stop();step:Stop()
 for _,items in pairs(visible) do for _,v in items do v:Destroy() end end
 table.clear(visible)
end
local function animate(r,now)
 local near={}
 if p:GetAttribute("ReducedEffects") then
  for _,items in pairs(visible) do for _,item in items do item:Destroy() end end
  table.clear(visible)
  return
 end
 for _,channel in collection:GetTagged("RoamSewerFlow") do
  if channel:IsDescendantOf(workspace) then
   local delta=channel.CFrame:PointToObjectSpace(r.Position)
   if math.abs(delta.X)<channel.Size.X/2+35 and math.abs(delta.Z)<channel.Size.Z/2+35 and math.abs(delta.Y)<15 then
    near[channel]=true
    if not visible[channel] then
     local items={}
     for i=1,math.clamp(math.floor(channel.Size.Z*.23),4,18) do
      local ripple=Instance.new("Part");ripple.Name="Eddy";ripple.Size=Vector3.new(.075,.032,rng:NextNumber(.3,1.65))
      ripple.Color=Color3.fromRGB(151,177,167);ripple.Transparency=.59;ripple.CanQuery=false;ripple.CanCollide=false;ripple.CanTouch=false;ripple.Anchored=true;ripple.CastShadow=false
      ripple.Parent=workspace.CurrentCamera;items[i]=ripple
     end
     visible[channel]=items
    end
   end
  end
 end
 for channel,items in pairs(visible) do
  if not near[channel] then for _,item in items do item:Destroy() end;visible[channel]=nil
  else
   local l=channel.Size.Z-1
   for i,item in items do
    item.CFrame=channel.CFrame*CFrame.new(math.sin(i*4.17)*channel.Size.X*.42,.125,(i*17.09+now*2.44)%l-l/2)
   end
  end
 end
end
local running=false
local function change()
 if running or p:GetAttribute("CurrentInterior")~="sewer" then return end
 running=true;flow:Play()
 local dripAt,creakAt,stepAt=0,os.clock()+5,0
 while p:GetAttribute("CurrentInterior")=="sewer" do
  local now=os.clock();local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local hum=c and c:FindFirstChildOfClass("Humanoid")
  if r and hum then
   animate(r,now)
   flow.Volume=r.Position.Y< -29 and .06 or (r.Position-Vector3.new(155,-22,30)).Magnitude<25 and .3 or .15
   local inHall=math.abs(r.Position.X-125)<24 and math.abs(r.Position.Z+17)<11 and r.Position.Y> -28
   if inHall then flow.Volume=.091 end
   creak.Volume=inHall and .153 or .09
   if now>dripAt then pulse(drip);dripAt=now+rng:NextNumber(4,10) end
   if now>creakAt then pulse(creak);creakAt=now+(inHall and rng:NextNumber(7,14) or rng:NextNumber(16,36)) end
   if now>stepAt and hum.MoveDirection.Magnitude>.2 and hum.FloorMaterial~=Enum.Material.Air then pulse(step);stepAt=now+math.clamp(6/hum.WalkSpeed,.25,.53) end
  end
  task.wait(.11)
 end
 clear();running=false
end
p:GetAttributeChangedSignal("CurrentInterior"):Connect(change);task.defer(change)