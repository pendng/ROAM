local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local p=Players.LocalPlayer
local rig=Instance.new("Part"); rig.Name="RoamStudioFill"; rig.Size=Vector3.new(.1,.1,.1); rig.Transparency=1
rig.Anchored=true; rig.CanCollide=false; rig.CanTouch=false; rig.CanQuery=false; rig.Parent=workspace
local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(255,232,199); light.Brightness=1.25; light.Range=30; light.Shadows=false; light.Enabled=false; light.Parent=rig
local connection
local function updateLight()
 local c=p.Character
 local root=c and c:FindFirstChild("HumanoidRootPart")
 if root then
  local at=root.Position+Vector3.new(0,5,0)
  if (rig.Position-at).Magnitude>.02 then rig.CFrame=CFrame.new(at) end
 end
 if light.Enabled~=(root~=nil) then light.Enabled=root~=nil end
end
local function updateRoom()
 if p:GetAttribute("CurrentInterior")=="home" then
  if not connection then connection=Run.Heartbeat:Connect(updateLight) end
  updateLight()
 elseif connection then
  connection:Disconnect()
  connection=nil
  light.Enabled=false
 end
end
p:GetAttributeChangedSignal("CurrentInterior"):Connect(updateRoom)
script.Destroying:Connect(function()
 if connection then connection:Disconnect() end
 rig:Destroy()
end)
updateRoom()
