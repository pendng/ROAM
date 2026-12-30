-- One exclusive occupant per physical interaction station. Never assume a
-- streaming client can see the other side of a park. Validate on the server.
local rs=game:GetService("ReplicatedStorage")
local market=workspace:WaitForChild("RoamWorld"):WaitForChild("Neighborhood"):WaitForChild("MarketAndCourts")
local v=Vector3.new
local gardens=market.Parent:WaitForChild("PlayGarden")
local loop=market.Parent:WaitForChild("FernLoop")
local stations={
 [6]={{"Seat",v(-102.9,2.38,44.5)},{"Rest bench",v(-141,1.75,55.51)}},
 [3]={{"Cafe stool",v(29.92,2.34,-32.23)},{"Cafe table",v(33,3.43,-31)}},
 [14]={{"SeatSlat",v(189.4,1.92,63)}},
 [15]={{"Playing surface",v(169,.49,64)},{"Net",v(169,9.88,80.78)},{"Backboard",v(169,12.47,81.69)}}
}
local links={}
local pending=false
local function check()
 pending=false
 for _,l in links do l:Disconnect() end
 table.clear(links)
 local taken={}
 local parts=market:GetDescendants()
 for _,f in {gardens,loop} do for _,p in f:GetChildren() do parts[#parts+1]=p end end
 for i,requirements in stations do
  local good=true
  for _,requirement in requirements do
   local found
   for _,part in parts do
    if part.Name==requirement[1] and part:IsA("BasePart") and (part.Position-requirement[2]).Magnitude<.16 then
     found=part;break
    end
   end
   if not found or taken[found] then good=false;break end
   taken[found]=true
  end
  rs:SetAttribute("RoamSeat"..i,good)
 end
 for part in taken do table.insert(links,part:GetPropertyChangedSignal("CFrame"):Connect(function()
  if not pending then pending=true;task.delay(.35,check) end
 end)) end
end
local function changed()
 if not pending then pending=true;task.delay(.35,check) end
end
for _,f in {market,gardens,loop} do f.DescendantAdded:Connect(changed);f.DescendantRemoving:Connect(changed) end
check()
local lm=market.Parent.Parent:WaitForChild("LandmarkSpots")
local motion=require(rs:WaitForChild("RoamStreetMotion"))
local function cityCheck()
 for n,entry in motion.city do
  local group=lm:FindFirstChild(entry[2]=="Promenade" and "AvenueConnections" or "QuayMarket")
  local anchor=group and group:FindFirstChild(entry[2])
  rs:SetAttribute("RoamSeat"..(n+26),anchor~=nil and (anchor.Position-v(table.unpack(entry[3]))).Magnitude<.18)
 end
end
cityCheck()
for _,group in {lm.QuayMarket,lm.AvenueConnections} do
 group.ChildRemoved:Connect(cityCheck)
 group.ChildAdded:Connect(cityCheck)
 for _,part in group:GetChildren() do
  if part.Name=="Counter" or part.Name=="Transit pad" or part.Name=="Market paving" or part.Name=="Promenade" then
   part:GetPropertyChangedSignal("CFrame"):Connect(cityCheck)
  end
 end
end