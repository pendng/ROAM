local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local p=Players.LocalPlayer
local rig=Instance.new("Part"); rig.Name="RoamStudioFill"; rig.Size=Vector3.new(.1,.1,.1); rig.Transparency=1
rig.Anchored=true; rig.CanCollide=false; rig.CanTouch=false; rig.CanQuery=false; rig.Parent=workspace
local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(255,232,199); light.Brightness=1.25; light.Range=30; light.Shadows=false; light.Enabled=false; light.Parent=rig
Run.RenderStepped:Connect(function()
 local home=p:GetAttribute("CurrentInterior")=="home"
 local c=p.Character; local root=c and c:FindFirstChild("HumanoidRootPart")
 if home and root then rig.CFrame=CFrame.new(root.Position+Vector3.new(0,5,0)); light.Enabled=true
 else light.Enabled=false end
end)
