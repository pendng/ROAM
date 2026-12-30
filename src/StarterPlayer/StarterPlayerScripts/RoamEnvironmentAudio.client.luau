local p=game:GetService("Players").LocalPlayer
local RS=game:GetService("ReplicatedStorage")
local SoundService=game:GetService("SoundService")
local out=Instance.new("AudioDeviceOutput")
out.Name="RoamEnvironment";out.Parent=SoundService
local tracks={}
-- Creator Store / Pro Sound Effects. All levels are local to this experience.
local function loop(key,id)
 local a=Instance.new("AudioPlayer")
 a.Name=key;a.Asset="rbxassetid://"..id;a.Volume=0;a.Looping=true;a.Parent=out
 local w=Instance.new("Wire");w.SourceInstance=a;w.TargetInstance=out;w.Parent=a
 tracks[key]=a
end
loop("Breeze",9116258071)
loop("Birds",9112811947)
loop("Insects",9112764040)
loop("Traffic",9112784654)
loop("Tide",9120572331)
loop("Plant",9125674129)
local function mix(root,room)
 if not root or room=="sewer" or room=="home" or root.Position.Y< -3 then return {} end
 local day=RS:GetAttribute("RoamDaylight")~=false
 if room~="" then
  if room=="goldengate" or room=="baybridge" then return {Tide=.075,Breeze=.058} end
  if room=="railyard" or room=="arcade" or room=="cedar" then return {Plant=.023} end
  return {Breeze=.016}
 end
 local x,z=root.Position.X,root.Position.Z
 local bank=math.clamp(1-math.min(math.abs(x-300),math.abs(x-830))/82,0,1)
 local quay=Vector2.new(x-math.clamp(x,1156,1452),z-math.clamp(z,144,252)).Magnitude
 bank=math.max(bank,1-math.clamp(quay/74,0,1))
 local bridge=x>=300 and x<=830
 local road=math.clamp(1-math.abs(z)/68,0,1)
 if x>=830 and x<=1350 then
  local blocks=math.min(math.abs(x-900),math.abs(x-1135),math.abs(z-105),math.abs(z+240),math.abs(z+360))
  road=math.max(road,.84*math.clamp(1-blocks/58,0,1))
 end
 if bridge then return {Tide=.087,Breeze=.071,Traffic=.017*road} end
 return {Tide=.108*bank,Traffic=(day and .034 or .014)*road,Breeze=day and .047 or .011,
  Birds=day and .043*(1-road*.8)*(1-bank) or 0,Insects=not day and .06*(1-road*.65)*(1-bank) or 0}
end
-- A single local one-shot in the existing environmental bus. The moving ball
-- is sampled near the court only. Never replay missed contacts on stream-in.
local hit=Instance.new("AudioPlayer");hit.Name="BayviewBounce";hit.Asset="rbxassetid://9113337926"
hit.Volume=0;hit.Parent=out
local cable=Instance.new("Wire");cable.SourceInstance=hit;cable.TargetInstance=out;cable.Parent=hit
local lastY,prev,at=nil,nil,0
local accum=0
local bounceConnection=game:GetService("RunService").Heartbeat:Connect(function(dt)
 accum+=dt;if accum<.043 then return end
 accum=0
 local cam=workspace.CurrentCamera
 if not cam or (cam.CFrame.Position-Vector3.new(169,3,65)).Magnitude>83 then lastY=nil;prev=nil;accum=-.41;return end
 local pool=workspace:FindFirstChild("RoamPedestrians")
 local player=pool and pool:FindFirstChild("Walker15")
 local ball=player and player:FindFirstChild("Basketball")
 if not ball then lastY=nil;prev=nil;return end
 local y=ball.Position.Y
 if prev and lastY and lastY<1.78 and lastY<=prev and y>lastY and os.clock()-at>.32 and hit.IsReady then
  at=os.clock()
  local factor=math.clamp(1-(ball.Position-cam.CFrame.Position).Magnitude/52,0,1)
  hit.Volume=.19*factor*factor*(p:GetAttribute("AmbientLevel") or 1)
  if hit.Volume>.001 then
   if hit.IsPlaying then hit:Stop() end
   hit.PlaybackSpeed=1.07+.047*math.sin(at*2.31)
   hit.TimePosition=0;hit:Play()
  end
 end
 if y~=lastY then prev=lastY;lastY=y end
end)
script.Destroying:Connect(function() bounceConnection:Disconnect();out:Destroy() end)
while out.Parent do
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 local values=mix(root,p:GetAttribute("CurrentInterior") or "")
 local scale=p:GetAttribute("AmbientLevel") or 1
 for k,a in tracks do
  local target=(values[k] or 0)*scale
  local vol=a.Volume+(target-a.Volume)*.31
  if vol<.002 and target<.002 then
   a.Volume=0
   if a.IsPlaying then a:Stop() end
  else
   if a.IsReady and not a.IsPlaying then a:Play() end
   a.Volume=vol
  end
 end
 task.wait(.35)
end