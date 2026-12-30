-- Near-shore turbulence only. Terrain continues to handle depth, swell and swimming.
local player=game.Players.LocalPlayer
local v,cf=Vector3.new,CFrame.new
local key=NumberSequenceKeypoint.new
local rng=Random.new(29513)
local sites={}
local function breakwater(x,z,width,depth,strength)
 sites[#sites+1]={pos=v(x,.056,z),size=v(width,.07,depth),power=strength,seed=rng:NextNumber(0,6.28)}
end
-- Prevailing swell splits against the upstream face, curls around the two shoulders
-- and leaves a pair of thinning foam trails downstream.
local function pier(x,z,a,b)
 breakwater(x,z-b-.55,2*a,.88,1)
 for _,side in {-1,1} do
  breakwater(x+side*(a+.44),z-b+1,1,3.2,.92)
  breakwater(x+side*(a+.57),z+1,1,b*1.55,.49)
  breakwater(x+side*(a+.96),z+b+2,1.68,6,.61)
  breakwater(x+side*(a+1.81),z+b+8,2.18,5,.27)
 end
end
for _,x in {440,690} do pier(x,0,7.5,19) end
for _,x in {1195,1295} do pier(x,180,3,9) end
for _,z in {-161,124} do
 breakwater(304.6,z,2,4.3,1.27)
 breakwater(308.9,z+.5,4,4,.58)
end
for _,bank in {304.7,825} do
 for z=-248,262,14 do
  if math.abs(z)>29 and math.abs(z+161)>10 and math.abs(z-124)>10 then
   breakwater(bank+rng:NextNumber(-.46,.45),z+rng:NextNumber(-3,3),1.26,rng:NextNumber(5,11),rng:NextNumber(.34,.64))
  end
 end
end
for _,x in {1181,1220,1254,1326,1352,1391,1427} do breakwater(x,248,9,1,.38) end
local folder=Instance.new("Folder")
folder.Name="RoamShoreFX";folder.Parent=workspace
local function make(site)
 local p=Instance.new("Part")
 p.Name="Surf";p.Size=site.size;p.CFrame=cf(site.pos)
 p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;p.Transparency=1
 local f=Instance.new("ParticleEmitter")
 f.Name="Spindrift";f.Texture="rbxasset://textures/particles/smoke_main.dds"
 f.Enabled=false;f.Rate=0;f.LightInfluence=.92;f.LightEmission=.035
 f.Orientation=Enum.ParticleOrientation.VelocityPerpendicular
 f.Color=ColorSequence.new(Color3.fromRGB(235,250,246),Color3.fromRGB(129,178,174))
 f.Speed=NumberRange.new(.018,.049);f.Lifetime=NumberRange.new(1.55,2.72)
 f.Size=NumberSequence.new({key(0,.62),key(.27,2.35,.58),key(1,4.55,1.1)})
 f.Transparency=NumberSequence.new({key(0,1),key(.17,.26),key(.51,.52),key(1,1)})
 f.Rotation=NumberRange.new(0,360);f.RotSpeed=NumberRange.new(-26,26);f.Parent=p
 if site.power>.84 then
  local spray=f:Clone();spray.Name="Spray"
  spray.Orientation=Enum.ParticleOrientation.FacingCamera
  spray.Lifetime=NumberRange.new(.42,.78);spray.Speed=NumberRange.new(1.6,3.2)
  spray.SpreadAngle=Vector2.new(44,42);spray.Acceleration=v(.32,-7,1.3)
  spray.Size=NumberSequence.new({key(0,.21),key(.43,.73,.21),key(1,1.25)})
  spray.Transparency=NumberSequence.new({key(0,.78),key(.32,.44),key(1,1)})
  spray.Parent=p
 end
 p.Parent=folder
 return p
end
local accum=0
local conn=game:GetService("RunService").Heartbeat:Connect(function(dt)
 accum+=dt
 if accum<.28 then return end
 accum=0
 local cam=workspace.CurrentCamera
 if not cam then return end
 local eye=cam.CFrame.Position
 local reduced=player:GetAttribute("ReducedEffects")==true
 local cutoff=reduced and 63 or 129
 local offshore=eye.Y<-.6 or eye.Y>125 or eye.X<170 or eye.X>1590
 local now=workspace:GetServerTimeNow()
 for _,site in sites do
  local distance=offshore and math.huge or (eye-site.pos).Magnitude
  if distance<=cutoff and (not reduced or site.power>=.55) then
   local node=site.node or make(site);site.node=node
   local swell=math.sin(now*1.72-site.pos.Z*.107+site.seed*.37)
   local rate=math.clamp((cutoff-distance)/28,0,1)*site.power*(reduced and 1.45 or 3.05)
   node.Spindrift:Emit(math.floor(rate*(.76+.52*swell)+rng:NextNumber()))
   if swell>.87 and node:FindFirstChild("Spray") and not reduced and distance<74 then
    node.Spray:Emit(rng:NextInteger(2,5))
   end
  elseif site.node and (reduced or distance>cutoff+18) then
   site.node:Destroy();site.node=nil
  end
 end
end)
script.Destroying:Connect(function() conn:Disconnect();folder:Destroy() end)