local Players=game:GetService("Players")
local remote=game:GetService("ReplicatedStorage"):WaitForChild("RoamRemotes"):WaitForChild("SprintRequest")
local state={}
local function setup(p)
 state[p]={Stamina=100,Want=false,Exhausted=false,LastUse=0}
 p:SetAttribute("Stamina",100); p:SetAttribute("Sprinting",false)
 p.CharacterAdded:Connect(function(c)
  local s=state[p]; if not s then return end
  s.Want=false; s.Exhausted=false; s.Stamina=100; s.LastUse=0
  p:SetAttribute("Stamina",100); p:SetAttribute("Sprinting",false)
 end)
end
Players.PlayerAdded:Connect(setup)
for _,p in ipairs(Players:GetPlayers()) do setup(p) end
Players.PlayerRemoving:Connect(function(p) state[p]=nil end)
remote.OnServerEvent:Connect(function(p,want)
 local s=state[p]; if not s or typeof(want)~="boolean" then return end
 s.Want=want
 if not want then s.Exhausted=false end
end)
task.spawn(function()
 local last=os.clock()
 while task.wait(.2) do
  local now=os.clock(); local dt=math.min(.5,now-last); last=now
  for p,s in pairs(state) do
   local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); local r=c and c:FindFirstChild("HumanoidRootPart")
   local active=s.Want and not s.Exhausted and s.Stamina>0 and h and h.Health>0 and not h.Sit
   if active and r then
    local v=r.AssemblyLinearVelocity
    if Vector3.new(v.X,0,v.Z).Magnitude>2 then
     s.Stamina=math.max(0,s.Stamina-18*dt); s.LastUse=now
     if s.Stamina<=0 then s.Exhausted=true; active=false end
    end
   elseif now-s.LastUse>1.2 then s.Stamina=math.min(100,s.Stamina+15*dt) end
   if h and h.Health>0 then
    local speed=active and 25 or 16
    if h.WalkSpeed~=speed then h.WalkSpeed=speed end
   end
   local stamina=math.floor(s.Stamina+.5)
   if p:GetAttribute("Stamina")~=stamina then p:SetAttribute("Stamina",stamina) end
   if p:GetAttribute("Sprinting")~=(active==true) then p:SetAttribute("Sprinting",active==true) end
  end
 end
end)
