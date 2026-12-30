local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local p=Players.LocalPlayer
local lastTool,lastArms=nil,{}
local tracked={}
local added,removed
local function track(v)
 if v:IsA("BasePart") then tracked[v]=true end
end
local function reset()
 if added then added:Disconnect();removed:Disconnect();added=nil;removed=nil end
 for v in tracked do v.LocalTransparencyModifier=0 end
 table.clear(tracked)
 for _,v in lastArms do if v.Parent then v.LocalTransparencyModifier=0 end end
 lastTool=nil;lastArms={}
end
Run:BindToRenderStep("RoamPhoneHoldingView",Enum.RenderPriority.Camera.Value+2,function()
 local char=p.Character;local cam=workspace.CurrentCamera
 local tool=char and char:FindFirstChild("RoamPhone")
 if lastTool~=tool then
  reset();lastTool=tool
  if tool then
   for _,part in tool:GetDescendants() do track(part) end
   added=tool.DescendantAdded:Connect(track)
   removed=tool.DescendantRemoving:Connect(function(part)
    if tracked[part] then part.LocalTransparencyModifier=0;tracked[part]=nil end
   end)
  end
 end
 if not tool or not cam then return end
 local open=tool:GetAttribute("PhoneUIOpen")==true
 local alpha=open and 1 or 0
 for v in tracked do if v.LocalTransparencyModifier~=alpha then v.LocalTransparencyModifier=alpha end end
 local head=char:FindFirstChild("Head")
 if not head or (cam.CFrame.Position-head.Position).Magnitude>1.6 then return end
 table.clear(lastArms)
 for _,name in {"RightUpperArm","RightLowerArm","RightHand","Right Arm"} do
  local arm=char:FindFirstChild(name)
  if arm and arm:IsA("BasePart") then arm.LocalTransparencyModifier=open and 1 or 0;table.insert(lastArms,arm) end
 end
end)
script.Destroying:Connect(function()
 Run:UnbindFromRenderStep("RoamPhoneHoldingView");reset()
end)
