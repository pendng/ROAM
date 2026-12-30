-- Subject markers are invisible. Server and client use the same framing rules.
local notes={}
notes.List={
 {Id="juniper",Title="Market morning",Hint="Green sign on Bay Avenue",Pos=Vector3.new(5,13,-51.52),Normal=Vector3.zAxis},
 {Id="bayview",Title="Sunset in paint",Hint="Mural behind the basketball court",Pos=Vector3.new(133,9.2,113.69),Normal=-Vector3.zAxis},
 {Id="chassis",Title="Special delivery",Hint="Rear of the market van",Pos=Vector3.new(-.5,3.4,-28.76),Normal=Vector3.zAxis},
 {Id="highscore",Title="Last quarter",Hint="High scores inside Pixel Pier",Room="arcade",Pos=Vector3.new(419.04,1205.3,10),Normal=Vector3.xAxis},
 {Id="tide",Title="Night shift",Hint="Tide Coffee sign after dark",Night=true,Pos=Vector3.new(36,12.54,-51.46),Normal=Vector3.zAxis},
 {Id="press",Title="The last edition",Hint="Proof wall inside Bay Print Works",Downtown=true,Pos=Vector3.new(954,8.8,76.73),Normal=-Vector3.zAxis},
 {Id="pressroof",Title="Above the ink",Hint="Find the rooftop sign via the alley stairs",Downtown=true,Pos=Vector3.new(954,23.4,36.37),Normal=Vector3.zAxis},
 {Id="ridge",Title="Survey of 1908",Hint="Old camera at the Fern Ridge lookout",Pos=Vector3.new(-237.12,33.11,-68.39),Normal=Vector3.new(.9326,0,.3609)}
}
function notes.match(area,pos,dir,character,day)
 for _,d in ipairs(notes.List) do
  if (not d.Downtown or pos.Y>2 and pos.X>890) and (d.Room or "street")==area and (not d.Night or not day) then
   local ray=d.Pos-pos
   if ray.Magnitude>2 and ray.Magnitude<42 and dir:Dot(ray.Unit)>.963 and d.Normal:Dot(-ray.Unit)>.42 then
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances=character and {character} or {}
    local hit=workspace:Raycast(pos,ray,params)
    if not hit or (hit.Position-d.Pos).Magnitude<1.1 then return d end
   end
  end
 end
end
return notes