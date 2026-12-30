local Players=game:GetService("Players")
local active={}
local function clear(char)
 local state=active[char];if not state then return end
 active[char]=nil
 if state.connection then state.connection:Disconnect() end
 for _,v in state.objects do if v.Parent then v:Destroy() end end
 if state.shoulder and state.shoulder.Parent then state.shoulder.C0=state.oldC0 end
end
local function hold(char,tool)
 clear(char)
 local root=char:FindFirstChild("HumanoidRootPart");local hum=char:FindFirstChildOfClass("Humanoid");local handle=tool:FindFirstChild("Handle")
 if not root or not hum or not handle then return end
 local state={objects={}};active[char]=state
 local function own(v) table.insert(state.objects,v);return v end
 local function removeGrip(v)
  if v.Name=="RightGrip" and (v:IsA("JointInstance") or v:IsA("WeldConstraint")) then v:Destroy() end
 end
 for _,v in char:GetDescendants() do removeGrip(v) end
 state.connection=char.DescendantAdded:Connect(function(v) if active[char]==state and tool.Parent==char then removeGrip(v) end end)
 local motor=own(Instance.new("Motor6D"));motor.Name="RoamPhoneHold";motor.Part0=root;motor.Part1=handle
 motor.C0=CFrame.new(.78,.88,-1.95)*CFrame.Angles(math.rad(-15),math.pi,0);motor.C1=CFrame.identity;motor.Parent=root
 if hum.RigType==Enum.HumanoidRigType.R15 then
  local upper=char:FindFirstChild("RightUpperArm");local hand=char:FindFirstChild("RightHand")
  if upper and hand then
   local target=own(Instance.new("Attachment"));target.Name="RoamGripTarget";target.Position=Vector3.new(1.03,.22,-1.78);target.Parent=root
   local pole=own(Instance.new("Attachment"));pole.Name="RoamElbowHint";pole.Position=Vector3.new(1.9,-.45,.3);pole.Parent=root
   local ik=own(Instance.new("IKControl"));ik.Name="RoamPhoneArm";ik.Type=Enum.IKControlType.Position
   ik.ChainRoot=upper;ik.EndEffector=hand;ik.Target=target;ik.Pole=pole;ik.Weight=1;ik.SmoothTime=.08;ik.Parent=hum
  end
 else
  local torso=char:FindFirstChild("Torso");local shoulder=torso and torso:FindFirstChild("Right Shoulder")
  if shoulder and shoulder:IsA("Motor6D") then
   state.shoulder=shoulder;state.oldC0=shoulder.C0
   local at=shoulder.C0.Position;local goal=torso.CFrame:PointToObjectSpace(root.CFrame:PointToWorldSpace(Vector3.new(1.03,.22,-1.78)))
   shoulder.C0=CFrame.lookAt(at,goal)*CFrame.Angles(math.pi/2,0,0)
  end
 end
end
local function character(char)
 char.ChildAdded:Connect(function(v) if v:IsA("Tool") and v.Name=="RoamPhone" then task.defer(function() if v.Parent==char then hold(char,v) end end) end end)
 char.ChildRemoved:Connect(function(v) if v:IsA("Tool") and v.Name=="RoamPhone" then clear(char) end end)
 local tool=char:FindFirstChild("RoamPhone");if tool and tool:IsA("Tool") then task.defer(hold,char,tool) end
end
local function player(p) p.CharacterAdded:Connect(character);p.CharacterRemoving:Connect(clear);if p.Character then character(p.Character) end end
Players.PlayerAdded:Connect(player)
for _,p in Players:GetPlayers() do player(p) end
