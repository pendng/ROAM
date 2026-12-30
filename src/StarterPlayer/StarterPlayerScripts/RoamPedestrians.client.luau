local rs=game:GetService("ReplicatedStorage")
local routes=require(rs:WaitForChild("RoamPedestrianRoutes"))
local rig=require(rs:WaitForChild("RoamPedestrianRig"))
local player=game.Players.LocalPlayer
local folder=Instance.new("Folder");folder.Name="RoamPedestrians";folder.Parent=workspace
local people={}
local nextTick={}
local function release(i)
 local a=people[i]
 if a then a.model:Destroy();people[i]=nil end
end
local elapsed=0
local connection
local nextCheck=0
-- Amber crossing beacons respond to people approaching the marked civic crossing.
local collection=game:GetService("CollectionService")
local nextBeacon=0
local function beacons(eye,now,simple)
 if now<nextBeacon then return end
 local away=(eye-Vector3.new(1020,4,0)).Magnitude>148
 nextBeacon=now+(away and 1 or .2)
 local function crossing(q)
  return math.abs(q.X-1020)<5.6 and math.abs(q.Z)<19 and math.abs(q.Y)<12
 end
 local occupied=not away and crossing(eye)
 if not away and not occupied then
  for _,a in people do if crossing(a.model:GetPivot().Position) then occupied=true;break end end
 end
 for _,lamp in collection:GetTagged("RoamCaution") do
  local on=occupied and (simple or lamp:GetAttribute("Side")==1 and now%1.6<.8 or lamp:GetAttribute("Side")==-1 and now%1.6>=.8)
  local mat=on and Enum.Material.Neon or Enum.Material.SmoothPlastic
  if lamp.Material~=mat then lamp.Material=mat;lamp.Color=on and Color3.fromRGB(255,172,47) or Color3.fromRGB(129,97,66) end
 end
end
local function step(dt)
 elapsed+=dt
 local cam=workspace.CurrentCamera
 if not cam or elapsed<1/32 then return end
 elapsed=0
 local now=workspace:GetServerTimeNow()
 if now<nextCheck then return end
 local eye=cam.CFrame.Position
 beacons(eye,now,player:GetAttribute("ReducedEffects")==true)
 local inside=player:GetAttribute("CurrentInterior")
 if (inside and inside~="") or eye.Y< -5 or eye.Y>200 then
  for i in people do release(i) end
  nextCheck=now+.45
  return
 end
 local simple=player:GetAttribute("ReducedEffects")==true
 local range=simple and 126 or routes.Range
 local day=rs:GetAttribute("RoamDaylight")~=false
 -- Stagger rig creation when a whole neighborhood enters range at once.
 local spawned=0
 for i in routes.Routes do
  if now<(nextTick[i] or 0) then continue end
  local a=people[i]
  local wanted=routes.enabled(i,day)
  if not a and not wanted then nextTick[i]=now+.55;continue end
  local p,y,s,l,f,g,w,h,c,amount,stand=routes.sample(i,now)
  local distance=(p-eye).Magnitude
  local _,visible=cam:WorldToViewportPoint(p+Vector3.new(0,2.5,0))
  -- Walk off camera before retiring. Long-range fades hide streaming boundaries.
  if distance>range+24 or (not wanted and (not visible or distance>range)) then
   release(i);nextTick[i]=now+.4;continue
  end
  if not a then
   if distance>range or (distance<68 and visible) then nextTick[i]=now+.21;continue end
   if spawned>=2 then continue end
   spawned+=1
   a=rig.make(i);a.model:SetAttribute("Role",routes.Routes[i][1]);a.born=now;people[i]=a
  end
  local delay=distance>145 and .12 or distance>78 and .061 or simple and .048 or 0
  nextTick[i]=now+(visible and delay or .17)
  a:pose(p,y,s,l,f,true,g,w,h,c,amount,stand)
  if not a.model.Parent then
   for j,part in a.parts do part.CFrame=a.poses[j] end
  else workspace:BulkMoveTo(a.parts,a.poses,Enum.BulkMoveMode.FireCFrameChanged) end
  local fade=math.clamp(math.max(1-(now-a.born)*1.8,(distance-range+30)/30),0,1)
  if fade~=a.fade then
   for _,part in a.parts do part.LocalTransparencyModifier=fade end
   a.fade=fade
  end
  if not a.model.Parent then a.model.Parent=folder end
 end
end
connection=game:GetService("RunService").Heartbeat:Connect(step)
script.Destroying:Connect(function() connection:Disconnect();folder:Destroy();table.clear(people) end)