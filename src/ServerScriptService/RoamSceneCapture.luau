
local Players=game:GetService("Players")
local M={}
local function num(n) return math.round(n*100)/100 end
local function xyz(v) return {num(v.X),num(v.Y),num(v.Z)} end
local function rgb(c) return {num(c.R),num(c.G),num(c.B)} end
local function components(cf) local a={cf:GetComponents()};for i,v in a do a[i]=num(v) end;return a end
local function describe(p)
 local d={C=components(p.CFrame),S=xyz(p.Size),Color=rgb(p.Color),Mat=p.Material.Name,T=num(p.Transparency),R=num(p.Reflectance)}
 if p:IsA("WedgePart") then d.Shape="Wedge"
 elseif p:IsA("CornerWedgePart") then d.Shape="Corner"
 elseif p:IsA("Part") then d.Shape=p.Shape.Name
 else d.Shape="Block" end
 local mesh=p:FindFirstChildOfClass("SpecialMesh")
 if mesh then d.Mesh={Type=mesh.MeshType.Name,Id=mesh.MeshId,Tex=mesh.TextureId,Scale=xyz(mesh.Scale),Offset=xyz(mesh.Offset)} end
 if p:IsA("MeshPart") and p.MeshId~="" then
  local size=p.MeshSize
  local scale=size.X>0 and size.Y>0 and size.Z>0 and p.Size/size or Vector3.one
  d.Mesh={Type="FileMesh",Id=p.MeshId,Tex=p.TextureID,Scale=xyz(scale),Offset={0,0,0}}
 end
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
-- Only the server chooses geometry. Sample the lens at shutter time, never per frame.
function M.Take(pos,dir,character,fov,aspect,outdoors)
 local exclude={}
 for _,other in Players:GetPlayers() do
  if other.Character then table.insert(exclude,other.Character) end
 end
 local params=OverlapParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances=exclude
 local cast=RaycastParams.new()
 cast.FilterType=Enum.RaycastFilterType.Exclude
 cast.FilterDescendantsInstances=exclude
 local lens=CFrame.lookAt(pos,pos+dir)
 local ty=math.tan(math.rad(fov or 65)/2)
 local tx=ty*(aspect or 298/158)
 local result,seen={},{}
 local function keep(v)
  if not v or seen[v] or v:IsA("Terrain") then return end
  seen[v]=true
  if (v.Transparency<.85 or v:GetAttribute("SignText")) and not v:FindFirstAncestorOfClass("Tool") then
   table.insert(result,describe(v))
  end
 end
 -- Reserve part of the existing budget for surfaces actually visible across the frame,
 -- including landmarks beyond the nearby detail query.
 for y=-3,3 do
  for x=-6,6 do
   local ray=lens:VectorToWorldSpace(Vector3.new(tx*x/6.5,ty*y/3.5,-1))
   local hit=workspace:Raycast(pos,ray.Unit*(outdoors and 850 or 100),cast)
   if hit then keep(hit.Instance) end
  end
 end
 local candidates={}
 for _,v in workspace:GetPartBoundsInRadius(pos,outdoors and 115 or 85,params) do
  if seen[v] or v.Transparency>=.85 and not v:GetAttribute("SignText") then continue end
  local size=v.Size.Magnitude
  if size<.45 then continue end
  local c=lens:PointToObjectSpace(v.Position)
  local depth=-c.Z
  local radius=size*.5
  if depth+radius<=0 or math.abs(c.X)>math.max(depth,0)*tx+radius*(1+tx)
    or math.abs(c.Y)>math.max(depth,0)*ty+radius*(1+ty) then continue end
  local q=v.CFrame:PointToObjectSpace(pos)
  local h=v.Size/2
  local offset=q-Vector3.new(math.clamp(q.X,-h.X,h.X),math.clamp(q.Y,-h.Y,h.Y),math.clamp(q.Z,-h.Z,h.Z))
  local distance=offset.Magnitude
  local score=distance/math.clamp(size/9,.42,1.4)
  if v:GetAttribute("SignText") or size>34 then score-=14 end
  candidates[#candidates+1]={v,score}
 end
 table.sort(candidates,function(a,b) return a[2]<b[2] end)
 for _,entry in candidates do
  if #result>=300 then break end
  keep(entry[1])
 end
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
