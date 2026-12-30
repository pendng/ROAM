
local Players=game:GetService("Players")
local M={}
local function num(n) return math.round(n*100)/100 end
local function xyz(v) return {num(v.X),num(v.Y),num(v.Z)} end
local function rgb(c) return {num(c.R),num(c.G),num(c.B)} end
local function components(cf) local a={cf:GetComponents()};for i,v in a do a[i]=num(v) end;return a end
local function playerPart(p)
 for _,pl in Players:GetPlayers() do if pl.Character and p:IsDescendantOf(pl.Character) then return true end end
 return false
end
local function describe(p)
 local d={C=components(p.CFrame),S=xyz(p.Size),Color=rgb(p.Color),Mat=p.Material.Name,T=num(p.Transparency),R=num(p.Reflectance)}
 if p:IsA("WedgePart") then d.Shape="Wedge"
 elseif p:IsA("CornerWedgePart") then d.Shape="Corner"
 elseif p:IsA("Part") then d.Shape=p.Shape.Name
 else d.Shape="Block" end
 local mesh=p:FindFirstChildOfClass("SpecialMesh")
 if mesh then d.Mesh={Type=mesh.MeshType.Name,Id=mesh.MeshId,Tex=mesh.TextureId,Scale=xyz(mesh.Scale),Offset=xyz(mesh.Offset)} end
 if p:IsA("MeshPart") and p.MeshId~="" then d.Mesh={Type="FileMesh",Id=p.MeshId,Tex=p.TextureID,Scale={1,1,1},Offset={0,0,0}} end
 local decals={}
 for _,v in p:GetChildren() do
  if (v:IsA("Decal") or v:IsA("Texture")) and #decals<6 then
   decals[#decals+1]={Id=v.Texture,Face=v.Face.Name,T=num(v.Transparency)}
  end
 end
 if #decals>0 then d.Decals=decals end
 local text=p:GetAttribute("SignText");local pos=p:GetAttribute("SignPosition");local normal=p:GetAttribute("SignNormal");local size=p:GetAttribute("SignSize")
 if type(text)=="string" and typeof(pos)=="Vector3" and typeof(normal)=="Vector3" and typeof(size)=="Vector3" then
  d.Sign={Text=text,Pos=xyz(pos),Normal=xyz(normal),Size=xyz(size),Ink=rgb(p:GetAttribute("SignColor") or Color3.new(1,1,1)),Mural=p.Name=="Stencil"}
 end
 return d
end
function M.Take(pos,dir,character)
 local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances=character and {character} or {}
 local candidates={}
 for _,v in workspace:GetPartBoundsInRadius(pos,85,params) do
  if (v.Transparency<.85 or v:GetAttribute("SignText")) and v.Size.Magnitude>.65 and not playerPart(v) and not v:FindFirstAncestorOfClass("Tool") then
   local q=v.CFrame:PointToObjectSpace(pos);local h=v.Size/2
   local closest=v.CFrame:PointToWorldSpace(Vector3.new(math.clamp(q.X,-h.X,h.X),math.clamp(q.Y,-h.Y,h.Y),math.clamp(q.Z,-h.Z,h.Z)))
   local delta=closest-pos;local dist=delta.Magnitude
   local dot=dist>.1 and dir:Dot(delta.Unit) or 1
   if dist<8 or dot>-.12 or v.Size.Magnitude>32 then
    local importance=math.min(v.Size.Magnitude,30)
    local score=dist+(1-dot)*12-importance*.35
    if v:GetAttribute("SignText") or v.Size.Magnitude>34 then score-=14 end
    candidates[#candidates+1]={v,score}
   end
  end
 end
 table.sort(candidates,function(a,b) return a[2]<b[2] end)
 local result={}
 for i=1,math.min(300,#candidates) do result[#result+1]=describe(candidates[i][1]) end
 -- Terrain is not rendered by ViewportFrames. Save a coarse, bounded surface sample.
 local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Include;ray.FilterDescendantsInstances={workspace.Terrain};ray.IgnoreWater=true
 for x=-3,3 do for z=-3,3 do
  local at=pos+Vector3.new(x*12,0,z*12)
  if (at-pos).Magnitude<44 then
   local hit=workspace:Raycast(Vector3.new(at.X,pos.Y+80,at.Z),Vector3.new(0,-180,0),ray)
   if hit then
    local col=workspace.Terrain:GetMaterialColor(hit.Material)
    result[#result+1]={C=components(CFrame.new(hit.Position-Vector3.new(0,2.2,0))),S={12,4,12},Color=rgb(col),Mat=hit.Material.Name,T=0,R=0,Shape="Block"}
   end
  end
 end end
 return result
end
return M
