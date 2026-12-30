local Players=game:GetService("Players")
local Pathfinding=game:GetService("PathfindingService")
local Run=game:GetService("RunService")
local RS=game:GetService("ReplicatedStorage")
local p=Players.LocalPlayer
local catalog=RS:WaitForChild("RoamCatalog")
-- Public trailhead is a direction only. It has no entrance, reward or unlock.
local trail=Instance.new("Folder")
trail:SetAttribute("GPSPosition",Vector3.new(-136,.24,52))
trail:SetAttribute("TitlePosition",Vector3.new(-144,5,48.6))
trail:SetAttribute("DisplayName","Fern Ridge trailhead")
local folder=Instance.new("Folder"); folder.Name="RoamLocalGPS"; folder.Parent=workspace
local gui=Instance.new("ScreenGui"); gui.Name="RoamGPSDisplay"; gui.ResetOnSpawn=false; gui.DisplayOrder=12; gui.Parent=p:WaitForChild("PlayerGui")
local hud=Instance.new("TextLabel"); hud.AnchorPoint=Vector2.new(1,0); hud.Position=UDim2.new(.985,0,0,42); hud.Size=UDim2.fromOffset(235,32)
hud.BackgroundColor3=Color3.fromRGB(20,32,39); hud.BackgroundTransparency=.1; hud.TextColor3=Color3.fromRGB(91,242,212); hud.Font=Enum.Font.GothamBold; hud.TextSize=12; hud.Visible=false; hud.Parent=gui
local round=Instance.new("UICorner"); round.CornerRadius=UDim.new(0,8); round.Parent=hud
local active=nil
local points={}
local mount=nil
local revision=0
local lastStart=nil
local lastRoute=0
local function clear()
 folder:ClearAllChildren(); mount=nil; points={}; lastStart=nil
end
local function part(name,size,cf,color)
 local v=Instance.new("Part"); v.Name=name; v.Anchored=true; v.CanCollide=false; v.CanTouch=false; v.CanQuery=false
 v.CastShadow=false; v.Size=size; v.CFrame=cf; v.Color=color; v.Material=Enum.Material.Neon; v.Parent=folder; return v
end
local mint=Color3.fromRGB(69,232,202)
local floorCast=RaycastParams.new()
floorCast.FilterType=Enum.RaycastFilterType.Include
floorCast.RespectCanCollide=true
floorCast.IgnoreWater=true
floorCast.FilterDescendantsInstances={workspace:WaitForChild("RoamWorld"),workspace.Terrain}
local function surfaceFrame(pos,flat)
 local hit=workspace:Raycast(pos+Vector3.yAxis*2.25,-Vector3.yAxis*7.5,floorCast)
 if not hit or hit.Normal.Y<.65 then return end
 local tangent=flat-hit.Normal*flat:Dot(hit.Normal)
 if tangent.Magnitude<.08 then return end
 local point=hit.Position+hit.Normal*.103
 return CFrame.lookAt(point,point+tangent.Unit,hit.Normal)
end
local function arrow(pos,dir)
 local flat=Vector3.new(dir.X,0,dir.Z)
 if flat.Magnitude<.1 then return end
 local cf=surfaceFrame(pos,flat)
 if not cf then return end
 part("Route",Vector3.new(.38,.045,2.7),cf*CFrame.new(0,0,.35),mint)
 for _,side in {-1,1} do
  part("Arrow",Vector3.new(.38,.045,1.9),cf*CFrame.new(side*.65,0,-.8)*CFrame.Angles(0,side*math.rad(42),0),mint)
 end
end
local function draw(root)
 for _,v in folder:GetChildren() do if v~=mount then v:Destroy() end end
 local previous=root.Position
 local used=0
 for _,q in points do
  local delta=Vector3.new(q.X-previous.X,0,q.Z-previous.Z)
  if delta.Magnitude>3 then
   local n=math.max(1,math.floor(delta.Magnitude/8))
   for i=1,n do
    local pos=previous:Lerp(q,i/n)
    if (pos-root.Position).Magnitude<65 and (pos-root.Position).Magnitude>3 and used<9 then arrow(pos,delta); used+=1 end
   end
  end
  previous=q
  if (previous-root.Position).Magnitude>75 or used>=9 then break end
 end
end
local function selectRoute()
 revision+=1; active=p:GetAttribute("RoamGPS"); clear(); hud.Visible=false
 local f=active=="fernTrail" and trail or active and catalog:FindFirstChild(active)
 if not f then return end
 local at=f:GetAttribute("TitlePosition")
 if typeof(at)~="Vector3" then return end
 mount=Instance.new("Part"); mount.Name="Destination"; mount.Anchored=true; mount.Transparency=1; mount.CanCollide=false; mount.CanTouch=false; mount.CanQuery=false; mount.Size=Vector3.one; mount.Position=at; mount.Parent=folder
 local bill=Instance.new("BillboardGui"); bill.Name="SelectedLocation"; bill.AlwaysOnTop=true; bill.MaxDistance=150; bill.Size=UDim2.fromOffset(190,37); bill.StudsOffset=Vector3.new(0,2,0); bill.Parent=mount
 local title=Instance.new("TextLabel"); title.Size=UDim2.fromScale(1,1); title.BackgroundColor3=Color3.fromRGB(20,32,39); title.BackgroundTransparency=.12
 title.TextColor3=mint; title.Font=Enum.Font.GothamBold; title.TextSize=13; title.Text=f:GetAttribute("DisplayName") or f.Name; title.Parent=bill
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=title
 lastRoute=0
end
p:GetAttributeChangedSignal("RoamGPS"):Connect(selectRoute)
selectRoute()
task.spawn(function()
 while true do
  task.wait(1)
  local f=active=="fernTrail" and trail or active and catalog:FindFirstChild(active)
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  local dest=f and f:GetAttribute("GPSPosition")
  local inside=p:GetAttribute("CurrentInterior") or ""
  if mount then mount.SelectedLocation.Enabled=inside=="" end
  if active=="fernTrail" and root and inside=="" and root.Position.X < -149 and root.Position.Z<66 and root.Position.Z>35 then
   p:SetAttribute("RoamGPS",nil)
   RS.RoamRemotes.SelectGPS:FireServer(nil)
  elseif root and typeof(dest)=="Vector3" and inside=="" then
   local distance=(Vector3.new(root.Position.X,0,root.Position.Z)-Vector3.new(dest.X,0,dest.Z)).Magnitude
   hud.Visible=true; hud.Text="GPS  /  "..(f:GetAttribute("DisplayName") or f.Name).."  ·  "..math.floor(distance).." studs"
   if distance<12 and math.abs(root.Position.Y-dest.Y)<8 then
    points={}; draw(root); hud.Text=active=="fernTrail" and "Follow amber posts uphill" or "GPS  /  ARRIVED"
   elseif not lastStart or (root.Position-lastStart).Magnitude>12 or os.clock()-lastRoute>8 then
    local rev=revision; local start=root.Position; lastStart=start; lastRoute=os.clock()
    local path=Pathfinding:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true,WaypointSpacing=8})
    local ok=pcall(function() path:ComputeAsync(start,dest+Vector3.new(0,2,0)) end)
    if rev==revision and (not ok or path.Status~=Enum.PathStatus.Success) then
     for _,off in {Vector3.new(-4,0,0),Vector3.new(4,0,0),Vector3.new(0,0,-4),Vector3.new(0,0,4)} do
      if revision~=rev then break end
      ok=pcall(function() path:ComputeAsync(start,dest+Vector3.new(0,2,0)+off) end)
      if ok and path.Status==Enum.PathStatus.Success then break end
     end
    end
    if rev==revision and (p:GetAttribute("CurrentInterior") or "")=="" then
     points={}
     if ok and path.Status==Enum.PathStatus.Success then
      for _,wp in path:GetWaypoints() do table.insert(points,wp.Position) end
     else
      lastRoute=os.clock()-5
      hud.Text="GPS   •   Recalculating route…"
      if workspace.StreamingEnabled then pcall(function() p:RequestStreamAroundAsync(dest,1.5) end) end
     end
     if revision==rev and root.Parent and (p:GetAttribute("CurrentInterior") or "")=="" then draw(root) end
    end
    path:Destroy()
   end
  else
   hud.Visible=false
   if #points>0 then points={}; if root then draw(root) end; lastStart=nil end
  end
 end
end)
p:GetAttributeChangedSignal("CurrentInterior"):Connect(function()
 revision+=1;points={};lastStart=nil;hud.Visible=false
 if mount then mount.SelectedLocation.Enabled=(p:GetAttribute("CurrentInterior") or "")=="" end
 for _,marker in folder:GetChildren() do if marker~=mount then marker:Destroy() end end
end)
local function gateVisibility()
 local world=workspace:FindFirstChild("RoamWorld")
 local landmarks=world and world:FindFirstChild("LandmarkSpots")
 local gate=landmarks and landmarks:FindFirstChild("GoldenGateExterior")
 local fence=gate and gate:FindFirstChild("LockedFenceVisual")
 if fence then
  for _,v in fence:GetDescendants() do if v:IsA("BasePart") then v.LocalTransparencyModifier=p:GetAttribute("RegionUnlocked") and 1 or 0 end end
 end
end
p:GetAttributeChangedSignal("RegionUnlocked"):Connect(gateVisibility)
task.defer(gateVisibility)
local function updatePrompts()
 local w=workspace:FindFirstChild("RoamWorld")
 local spots=w and w:FindFirstChild("Spots")
 if not spots then return end
 for _,spot in spots:GetChildren() do
  if spot.Name~="home" then
   local entry=spot:FindFirstChild("Entry")
   local prompt=entry and entry:FindFirstChildWhichIsA("ProximityPrompt")
   if prompt then prompt.Enabled=p:GetAttribute("RoamGPS")==spot.Name end
  end
 end
end
p:GetAttributeChangedSignal("RoamGPS"):Connect(updatePrompts)
task.defer(updatePrompts)
workspace.DescendantAdded:Connect(function(child)
 if child:IsA("ProximityPrompt") and child.Name=="EnterPrompt" then task.defer(updatePrompts) end
 if child.Name=="LockedFenceVisual" then task.defer(gateVisibility) end
end)

