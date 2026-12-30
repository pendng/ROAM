local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Run = game:GetService("RunService")
local Http = game:GetService("HttpService")
local DSS = game:GetService("DataStoreService")
local world = workspace:WaitForChild("RoamWorld")
local spots = world:WaitForChild("Spots")
local rooms = workspace:WaitForChild("RoamInteriors")
local template = SS:WaitForChild("RoamHomeTemplate")
local function folder(parent, name)
 local f = parent:FindFirstChild(name)
 if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = parent end
 return f
end
local homesFolder = folder(workspace, "RoamPlayerHomes")
local remotes = folder(RS, "RoamRemotes")
local remote = remotes:FindFirstChild("PhoneAction") or Instance.new("RemoteEvent")
remote.Name = "PhoneAction"; remote.Parent = remotes
local catalog = folder(RS, "RoamCatalog")
local descriptions = {
 maple="A quiet duplex with forgotten furniture.",
 rainier="An abandoned house full of personal belongings.",
 cedar="A worn workshop behind Cedar Court.",
 arcade="A shuttered arcade with old game equipment.",
 motel="A faded roadside motel with a lounge and lost luggage.",
 railyard="A guarded rail depot. Watch for the security patrol.",
 sewer="Shoot the central pump and either Low Tide or the flooded valves. Find the journal for a bonus.",
 salesforce="Explore the tower and its observation levels.",
 baybridge="Document the bridge approach and its engineering.",
 goldengate="Explore the suspension structure and its lookout platforms."
}
for _, spot in ipairs(spots:GetChildren()) do
 if spot:IsA("Model") then
  local info = folder(catalog, spot.Name)
  for k,v in pairs(spot:GetAttributes()) do info:SetAttribute(k,v) end
  info:SetAttribute("Description", descriptions[spot.Name] or "Field location")
 end
end
local profiles, areas, returns, homes, shots, cooldown, transitions = {}, {}, {}, {}, {}, {}, {}
local nextSlot = 0
local store = not Run:IsStudio() and DSS:GetDataStore("RoamProfilesV1") or nil
local session = Http:GenerateGUID(false)
local function notice(p, message)
 p:SetAttribute("PhoneNotice", message)
 p:SetAttribute("NoticeSerial", (p:GetAttribute("NoticeSerial") or 0)+1)
end
local function root(p)
 local c = p.Character
 return c and c:FindFirstChild("HumanoidRootPart")
end
local function near(p, part, distance)
 local r = root(p)
 return r and part and (r.Position-part.Position).Magnitude <= distance
end
local Notes=require(RS:WaitForChild("RoamFieldNotes"))
local function clean(raw)
 raw = type(raw)=="table" and raw or {}
 return {Followers=math.max(0,tonumber(raw.Followers) or 0), Cash=math.max(0,tonumber(raw.Cash) or 0),
  Tutorial=raw.Tutorial==true,Suite=raw.Suite==true,
  FieldNotes=type(raw.FieldNotes)=="table" and raw.FieldNotes or {},
  GearTier=math.clamp(math.floor(tonumber(raw.GearTier) or 0),0,2),
  RegionUnlocked=raw.RegionUnlocked==true, Battery=math.clamp(tonumber(raw.Battery) or 100,0,100), ChargerTier=math.clamp(math.floor(tonumber(raw.ChargerTier) or 0),0,2),
  Drafts=type(raw.Drafts)=="table" and raw.Drafts or {}, NextDraft=math.max(0,math.floor(tonumber(raw.NextDraft) or 0)),
  Posted=type(raw.Posted)=="table" and raw.Posted or {}, Photos=type(raw.Photos)=="table" and raw.Photos or {}, PostCount=math.max(0,tonumber(raw.PostCount) or 0),
  LastPost=type(raw.LastPost)=="string" and raw.LastPost or "", LastPostId=type(raw.LastPostId)=="string" and raw.LastPostId or ""}
end
local function draftChanged(p)
 p:SetAttribute("DraftRevision",(p:GetAttribute("DraftRevision") or 0)+1)
end
local function fitsGallery(d)
 local ok,encoded=pcall(Http.JSONEncode,Http,d.Drafts)
 return ok and #encoded<=3200000
end
local function addDraft(p,record)
 local d=profiles[p]; if not d then return nil end
 if #d.Drafts>=(d.Suite and 12 or 8) then notice(p,"Gallery full. Delete or publish a draft first.");return nil end
 d.NextDraft+=1
 local item={Id=d.NextDraft,Record=record,Time=os.time()}
 table.insert(d.Drafts,item)
 if not fitsGallery(d) then
  table.remove(d.Drafts);notice(p,"Gallery storage full. Publish an existing draft first.");return nil
 end
 draftChanged(p)
 return item
end
local function loadProfile(p)
 if not store then return clean(nil) end
 local result
 for attempt=1,3 do
  local ok = pcall(function()
   result=store:UpdateAsync("User_"..p.UserId,function(old)
    if type(old)=="table" and old.Lock and old.Lock.Id~=session and (old.Lock.Expires or 0)>os.time() then return nil end
    local data=clean(old); data.Lock={Id=session,Expires=os.time()+300}; return data,{p.UserId}
   end)
  end)
  if ok and result then return clean(result) end
  task.wait(attempt)
 end
 return nil
end
local saving,closing,posting={},{},{}
local function saveProfile(p, release)
 local data=profiles[p]
 if not data then return false end
 if not store then return true end
 if release then
  if closing[p] then while closing[p]==1 do task.wait(.1) end;return closing[p]==2 end
  closing[p]=1
  local deadline=os.clock()+16
  while posting[p] and os.clock()<deadline do task.wait(.08) end
 end
 while saving[p] do task.wait(.1) end
 if profiles[p]~=data or (not release and closing[p] and not posting[p]) then
  if release then closing[p]=3 end
  return false
 end
 saving[p]=true
 local ok,err
 for attempt=1,3 do
 ok,err=pcall(function()
  return store:UpdateAsync("User_"..p.UserId,function(old)
   if type(old)~="table" or not old.Lock or old.Lock.Id~=session then return nil end
   local copy=clean(data)
   if not release then copy.Lock={Id=session,Expires=os.time()+300} end
   return copy,{p.UserId}
  end)
 end)
 if ok and err then break end
 if attempt<3 then task.wait(attempt) end
 end
 saving[p]=nil
 local committed=ok and err~=nil
 if release then closing[p]=committed and 2 or 3 end
 if not committed then warn("ROAM profile save failed for",p.UserId) end
 return committed
end
local function refreshJournal(home,data)
 if not home then return end
 local wall=home:FindFirstChild("FieldJournal",true)
 if not wall then return end
 local total=0
 local nextTitle,mask=nil,0
 for i,entry in ipairs(Notes.List) do
  if data.FieldNotes[entry.Id]==true then
   total+=1;mask+=2^(i-1)
  elseif not nextTitle and (not entry.Downtown or data.RegionUnlocked) then
   nextTitle=entry.Title
  end
 end
 local key=mask*2+(data.RegionUnlocked and 1 or 0)
 if wall:GetAttribute("JournalKey")==key then return end
 wall:SetAttribute("JournalKey",key)
 local function legend(board,title,fg,bg)
  if not board then return end
  board.Color=Color3.fromHex(bg)
  local ink=Color3.fromHex(fg)
  board:SetAttribute("SignText",title)
  board:SetAttribute("SignColor",ink)
  board:SetAttribute("SignBackground",board.Color)
  local label=board:FindFirstChildWhichIsA("TextLabel",true)
  if label then label.Text=title;label.TextColor3=ink end
 end
 for i,entry in ipairs(Notes.List) do
  local saved=data.FieldNotes[entry.Id]==true
  legend(wall:FindFirstChild("Stamp"..i),saved and "✓" or string.format("%02d",i),saved and "103937" or "ffecd1",saved and "66e3bf" or "344148")
 end
 legend(wall:FindFirstChild("Tally"),"FIELD   NOTES     /     "..total.."   OF   "..#Notes.List,"a9e9ce","29383c")
 local text=nextTitle and "NEXT    /    "..string.upper(nextTitle) or (total==#Notes.List and "COLLECTION    COMPLETE" or "NEXT    /    UNLOCK THE BRIDGE")
 legend(wall:FindFirstChild("NextPrint"),text,"fff2ce",total==#Notes.List and "884327" or "375957")
end
local function sync(p)
 local d=profiles[p]; if not d then return end
 p:SetAttribute("Followers",d.Followers); p:SetAttribute("Cash",d.Cash)
 p:SetAttribute("GearTier",d.GearTier);p:SetAttribute("TutorialSeen",d.Tutorial);p:SetAttribute("EditSuite",d.Suite)
 p:SetAttribute("Battery",math.floor(d.Battery+.5)); p:SetAttribute("ChargerTier",d.ChargerTier)
 p:SetAttribute("RegionUnlocked",d.RegionUnlocked)
 local totalNotes=0
 for _,note in ipairs(Notes.List) do
  if d.FieldNotes[note.Id]==true then totalNotes+=1;p:SetAttribute("Note_"..note.Id,true) end
 end
 p:SetAttribute("NoteCount",totalNotes)
 refreshJournal(homes[p],d)
 p:SetAttribute("GearName",({"Phone","Action Cam","Smart Glasses"})[d.GearTier+1])
 p:SetAttribute("PostCount",d.PostCount); p:SetAttribute("LastPost",d.LastPost); p:SetAttribute("LastPostId",d.LastPostId)
 for _,spot in ipairs(spots:GetChildren()) do
  p:SetAttribute("Posted_"..spot.Name,d.Posted[spot.Name]==true)
  for shot,pose in pairs(d.Photos[spot.Name] or {}) do
   if type(pose)=="table" and type(pose.Pos)=="table" and type(pose.Dir)=="table" then
    p:SetAttribute("PhotoPos_"..spot.Name.."_"..shot,Vector3.new(table.unpack(pose.Pos)))
    p:SetAttribute("PhotoDir_"..spot.Name.."_"..shot,Vector3.new(table.unpack(pose.Dir)))
   end
  end
 end
 local ls=p:FindFirstChild("leaderstats")
 if not ls then ls=Instance.new("Folder"); ls.Name="leaderstats"; ls.Parent=p end
 for _,name in ipairs({"Followers","Cash"}) do
  local v=ls:FindFirstChild(name) or Instance.new("IntValue")
  v.Name=name; v.Value=d[name]; v.Parent=ls
 end
end
local function move(p, cf)
 local c=p.Character
 if c and c:FindFirstChild("HumanoidRootPart") then
  if workspace.StreamingEnabled then pcall(function() p:RequestStreamAroundAsync(cf.Position,2) end) end
  if not c.Parent or c~=p.Character then return false end
  c:PivotTo(cf)
  local r=c:FindFirstChild("HumanoidRootPart")
  if r then r.AssemblyLinearVelocity=Vector3.zero; r.AssemblyAngularVelocity=Vector3.zero end
  return true
 end
 return false
end
local function setArea(p, id)
 areas[p]=id
 p:SetAttribute("CurrentInterior",id or "")
end
local function streetCF()
 return CFrame.lookAt(Vector3.new(-35,3.5,20),Vector3.new(-25,3.5,0))
end
local tween=game:GetService("TweenService")
local traversing={}
for _,pt in rooms.sewer.ServiceAccess:GetChildren() do
 local q=pt:FindFirstChild("Climb")
 if q then q.Triggered:Connect(function(p)
  if areas[p]~="sewer" or traversing[p] or not near(p,pt,8) or os.clock()-(transitions[p] or -10)<.75 then return end
  local r=root(p);local hum=r and r.Parent:FindFirstChildOfClass("Humanoid")
  if not hum or hum.Health<=0 or r.Anchored then return end
  traversing[p]=true
  local dst=pt:GetAttribute("End");local shaft=pt:GetAttribute("Shaft");local face=Vector3.xAxis*pt:GetAttribute("Facing")
  local function slide(v,t)
   if r~=root(p) or hum.Health<=0 then error("Climb interrupted") end
   local move=tween:Create(r,TweenInfo.new(t,Enum.EasingStyle.Linear),{CFrame=CFrame.lookAt(v,v+face)})
   move:Play();task.wait(t+.04)
  end
  local old=hum.AutoRotate;hum.AutoRotate=false;r.Anchored=true
  local ok=pcall(function()
   slide(shaft+Vector3.yAxis*pt.Position.Y,.36)
   slide(shaft+Vector3.yAxis*dst.Y,1.9)
   slide(dst,.38)
  end)
  if r.Parent then r.AssemblyLinearVelocity=Vector3.zero;r.Anchored=false end
  if hum.Parent then hum.AutoRotate=old end
  if p.Parent then transitions[p]=os.clock();if ok then notice(p,dst.Y>pt.Position.Y and "Ladder • upper landing" or "Ladder • lower landing") end end
  traversing[p]=nil
 end) end
end
local function exitArea(p, id)
 if traversing[p] then return end
 if areas[p]~=id or not root(p) then return end
 local now=os.clock()
 if now-(transitions[p] or -10)<.7 then return end
 local cf=returns[p] or streetCF()
 transitions[p]=now; setArea(p,nil); returns[p]=nil
 move(p,cf);transitions[p]=os.clock()
 notice(p,id=="home" and "Welcome to the street. Find a location to explore." or "Back on the street. Open your phone to post your photos.")
end
local completed
local function wireExit(model, id, owner)
 local door=model:FindFirstChild("ExitDoor")
 local prompt=door and door:FindFirstChildWhichIsA("ProximityPrompt")
 if prompt then
  prompt.Triggered:Connect(function(p)
   if owner and p~=owner then return end
   if near(p,door,10) then exitArea(p,id) end
  end)
 end
end
local gpsRemote=remotes:WaitForChild("SelectGPS")
local recentGPS={}
local homeInfo=folder(catalog,"home")
homeInfo:SetAttribute("DisplayName","Creator Studio")
homeInfo:SetAttribute("GPSPosition",world.Expansion.CreatorStudioExterior.HomeEntry.Position)
homeInfo:SetAttribute("TitlePosition",world.Expansion.CreatorStudioExterior.Roof.Position+Vector3.new(0,4,0))
gpsRemote.OnServerEvent:Connect(function(p,id)
 local t=os.clock();if t-(recentGPS[p] or -1)<.18 then return end;recentGPS[p]=t
 if id==nil then p:SetAttribute("RoamGPS",nil);return end
 local d=profiles[p];if not d or type(id)~="string" or #id>32 or (id~="fernTrail" and not catalog:FindFirstChild(id)) then return end
 if id~="home" and d.Battery<1 then p:SetAttribute("RoamGPS","home");notice(p,"Battery empty. Route home active.");return end
 p:SetAttribute("RoamGPS",id)
end)
for _,spot in ipairs(spots:GetChildren()) do
 local id=spot.Name
 local room=rooms:FindFirstChild(id)
 local entry=spot:FindFirstChild("Entry")
 local prompt=entry and entry:FindFirstChildWhichIsA("ProximityPrompt")
 if room and prompt then
  prompt.Triggered:Connect(function(p)
   local d=profiles[p]
   if not d or areas[p] or os.clock()-(transitions[p] or -10)<1.2 or not near(p,entry,14) then return end
   if p:GetAttribute("RoamGPS")~=id then return end
   if spot:GetAttribute("Region")=="Downtown" and not d.RegionUnlocked then
    notice(p,"Unlock the Golden Gate crossing to reach downtown."); return
   end
   local required=spot:GetAttribute("CompletionRequired")
   if required and completed(d)<required then
    notice(p,"Post "..required.." starter locations to unlock this spot."); return
   end
   if d.Followers < (spot:GetAttribute("RequiredFollowers") or 0) then
    notice(p,"Locked: earn more followers to enter this location."); return
   end
   local r=root(p); local spawn=room:FindFirstChild("Spawn")
   if not r or not spawn then return end
   returns[p]=r.CFrame; transitions[p]=os.clock(); setArea(p,id)
   move(p,spawn.CFrame);transitions[p]=os.clock()
   notice(p,id=="sewer" and "Descend the ladder. Follow red pipes to pumps. Photograph the mural or flood valves too." or "Aim at PHOTO markers and capture two subjects.")
  end)
  wireExit(room,id,nil)
 end
end
local maintenance=rooms.sewer.ServiceAccess.MaintenanceExit
maintenance.ServiceReturn.Triggered:Connect(function(p)
 if areas[p]~="sewer" or not near(p,maintenance,9) then return end
 if not p:GetAttribute("Shot_sewer_Shot1") and not p:GetAttribute("Posted_sewer") then notice(p,"Photograph the central pump to activate the lift.");return end
 exitArea(p,"sewer")
end)
local clock=require(RS:WaitForChild("RoamClockSettings"))
if RS:GetAttribute("RoamDaylight")==nil then RS:SetAttribute("RoamDaylight",true) end
clock.Apply(RS:GetAttribute("RoamDaylight"),false)
local charging={}
local lastSleep=-200
local restRemote=remotes:WaitForChild("RestRequest")
restRemote.OnServerEvent:Connect(function(p,day)
 if typeof(day)~="boolean" or areas[p]~="home" or not homes[p] then return end
 local panel=homes[p]:FindFirstChild("RestPanel",true)
 if not near(p,panel,10) then return end
 if os.clock()-lastSleep<(#Players:GetPlayers()>1 and 120 or 4) then notice(p,"The time just changed. Try again in a moment."); return end
 if RS:GetAttribute("RoamDaylight")==day then notice(p,day and "It is already day." or "It is already night."); return end
 lastSleep=os.clock(); RS:SetAttribute("RoamDaylight",day); clock.Apply(day,true)
 notice(p,day and "Morning arrives. The fog clears." or "Night falls. The fog returns.")
end)
local function setBattery(p,value)
 local d=profiles[p]; if not d then return end
 local prior=d.Battery;d.Battery=math.clamp(value,0,100)
 if prior>15 and d.Battery<=15 then task.defer(function() if p.Parent then notice(p,"Low battery. Tap Home, then GPS TO STUDIO to charge.") end end) end
 local n=math.floor(d.Battery+.5)
 if p:GetAttribute("Battery")~=n then p:SetAttribute("Battery",n) end
end
local function canCapture(p,amount)
 local d=profiles[p]; if not d then return false end
 if charging[p] then notice(p,"Finish charging before using your camera."); return false end
 if d.Battery<amount then notice(p,"Battery low. Charge your equipment at the creator studio."); return false end
 return true
end
local function startCharge(p,dock)
 local d=profiles[p]
 if not d or areas[p]~="home" or not near(p,dock,10) or charging[p] then return end
 if d.Battery>=99.5 then setBattery(p,100); notice(p,"Your equipment is fully charged."); return end
 local token={}; charging[p]=token; p:SetAttribute("Charging",true)
 local duration=({8,4,2})[d.ChargerTier+1]
 notice(p,"Charging equipment… stay near the dock.")
 task.spawn(function()
  local last=os.clock()
  while charging[p]==token do
   task.wait(.2)
   if not p.Parent or not profiles[p] or areas[p]~="home" or not near(p,dock,10) then break end
   local now=os.clock(); setBattery(p,d.Battery+(now-last)*100/duration); last=now
   if d.Battery>=100 then break end
  end
  if charging[p]==token then
   charging[p]=nil
   if p.Parent then p:SetAttribute("Charging",false); notice(p,d.Battery>=100 and "Equipment fully charged." or "Charging stopped.") end
  end
 end)
end
local function refreshStation(p,home)
 local d=profiles[p]; if not d then return end
 local charge=home:FindFirstChild("ChargePrompt",true)
 if charge then charge.ObjectText="Full charge / "..(({8,4,2})[d.ChargerTier+1]).."s" end
 local shop=home:FindFirstChild("ChargerUpgradePrompt",true)
 if shop then
  local cost=({90,250})[d.ChargerTier+1]
  shop.ObjectText=cost and ("Next charger / $"..cost) or "Charger fully upgraded"
  shop.Enabled=cost~=nil
 end
 local gear=home:FindFirstChild("UpgradePrompt",true)
 if gear then
  local cost=({75,200})[d.GearTier+1]
  gear.ObjectText=cost and ("Next camera / $"..cost) or "Camera fully upgraded"
  gear.Enabled=cost~=nil
 end
end
local function wirePowerAndRest(p,home)
 local dock=home:FindFirstChild("ChargePrompt",true)
 if dock then dock.Triggered:Connect(function(who) if who==p then startCharge(p,dock.Parent) end end) end
 local upgrade=home:FindFirstChild("ChargerUpgradePrompt",true)
 if upgrade then upgrade.Triggered:Connect(function(who)
  if who~=p or areas[p]~="home" or not near(p,upgrade.Parent,10) then return end
  local d=profiles[p]; if not d then return end
  local nextTier=d.ChargerTier+1; local cost=({90,250})[nextTier]
  if not cost then notice(p,"Your charger is fully upgraded."); return end
  if d.GearTier<nextTier then notice(p,"Buy the matching camera upgrade before this charger."); return end
  if d.Cash<cost then notice(p,"Charger upgrade costs $"..cost.."."); return end
  d.Cash-=cost; d.ChargerTier=nextTier; sync(p); refreshStation(p,home); task.spawn(saveProfile,p,false)
  notice(p,"Charger upgraded. Full charge now takes "..(({8,4,2})[nextTier+1]).." seconds.")
 end) end
 for _,v in ipairs({{"SleepDay",true},{"SleepNight",false}}) do
  local prompt=home:FindFirstChild(v[1],true); local day=v[2]
  if prompt then prompt.Triggered:Connect(function(who)
   if who~=p or areas[p]~="home" or not near(p,prompt.Parent,10) then return end
   if os.clock()-lastSleep<15 then notice(p,"The world just changed time. Try again in a moment."); return end
   if RS:GetAttribute("RoamDaylight")==day then notice(p,day and "It is already day." or "It is already night."); return end
   lastSleep=os.clock(); RS:SetAttribute("RoamDaylight",day); clock.Apply(day,true)
   notice(p,day and "Morning arrives. The fog clears." or "Night falls. The fog returns.")
  end) end
 end
end
local function switchLight(p,on)
 local head=p.Character and p.Character:FindFirstChild("Head")
 if not head then return end
 local l=head:FindFirstChild("FieldTorch")
 if not l and on then
  l=Instance.new("SpotLight");l.Name="FieldTorch";l.Face=Enum.NormalId.Front;l.Angle=72;l.Shadows=false;l.Color=Color3.fromRGB(255,239,204);l.Parent=head
 end
 if l then l.Enabled=on;l.Range=32+8*(p:GetAttribute("GearTier") or 0);l.Brightness=2.4+.8*(p:GetAttribute("GearTier") or 0) end
 p:SetAttribute("LampOn",on)
end
local draftWrite=setmetatable({},{__mode="k"})
local function finishCapture(p,d,cost)
 setBattery(p,d.Battery-cost)
 if d.Battery<.5 then
  setBattery(p,0);switchLight(p,false);p:SetAttribute("RoamGPS","home")
  task.defer(function()
   if profiles[p]==d and d.Battery==0 then notice(p,"Photo saved. Battery empty. Follow GPS to your studio.") end
  end)
 end
 if not store or draftWrite[p] then return end
 -- Batch a burst of captures. Publishing or deleting already saves the profile.
 draftWrite[p]=true
 task.delay(12,function()
  draftWrite[p]=nil
  if profiles[p]~=d or closing[p] or posting[p] or #d.Drafts==0 then return end
  if not saveProfile(p,false) and profiles[p]==d and not closing[p] then
   notice(p,"Draft sync delayed. Keep this session open while autosave retries.")
  end
 end)
end
task.spawn(function()
 while task.wait(1) do
  for p,d in pairs(profiles) do
   if not charging[p] and d.Battery>0 then
    local held=p.Character and p.Character:FindFirstChild("RoamPhone")
    local cost=held and (p:GetAttribute("CameraActive") and .17 or .025) or 0
    if p:GetAttribute("LampOn") then cost+=.075 end
    if not areas[p] and p:GetAttribute("RoamGPS") and p:GetAttribute("RoamGPS")~="home" then cost+=.045 end
    if cost>0 then setBattery(p,d.Battery-cost*({1,.73,.55})[d.GearTier+1]) end
    if d.Battery<.5 then
     setBattery(p,0);switchLight(p,false);p:SetAttribute("RoamGPS","home");notice(p,"Battery empty. Follow the home route outside.")
    end
   end
  end
 end
end)
local Physics=game:GetService("PhysicsService")
for _,group in ipairs({"BridgeGate","TownPlayer","DowntownPlayer"}) do pcall(function() Physics:RegisterCollisionGroup(group) end) end
Physics:CollisionGroupSetCollidable("BridgeGate","TownPlayer",true)
Physics:CollisionGroupSetCollidable("BridgeGate","DowntownPlayer",false)
local gate=world:WaitForChild("LandmarkSpots"):WaitForChild("GoldenGateExterior")
gate.RegionBarrier.CollisionGroup="BridgeGate"
local starters={"maple","rainier","cedar","arcade","motel","railyard"}
for _,id in starters do if catalog:FindFirstChild(id) then catalog[id]:SetAttribute("StarterCredit",true) end end
completed=function(d)
 local n=0; for _,id in ipairs(starters) do if d.Posted[id] then n+=1 end end; return n
end
local function setCharacterGroup(p,c)
 local function assign(v)
  if v:IsA("BasePart") then v.CollisionGroup=(profiles[p] and profiles[p].RegionUnlocked) and "DowntownPlayer" or "TownPlayer" end
 end
 for _,v in ipairs(c:GetDescendants()) do assign(v) end
 if not c:GetAttribute("RoamCollisionBound") then
  c:SetAttribute("RoamCollisionBound",true); c.DescendantAdded:Connect(assign)
 end
end
gate.CrossingControl.CrossBridgePrompt.Triggered:Connect(function(p)
 local d=profiles[p]
 if not d or areas[p] or not near(p,gate.CrossingControl,13) then return end
 if d.RegionUnlocked then notice(p,"Downtown crossing is already unlocked."); return end
 local n=completed(d)
 if n<4 or d.Followers<260 then
  notice(p,"Crossing locked: post 4 starter locations and reach 260 followers ("..n.."/4 posted)."); return
 end
 d.RegionUnlocked=true; p:SetAttribute("RegionUnlocked",true);refreshJournal(homes[p],d)
 if p.Character then setCharacterGroup(p,p.Character) end
 notice(p,"Golden Gate unlocked. Walk across to downtown."); task.spawn(saveProfile,p,false)
end)
local function furnishDesk(p,home,d)
 local desk=home:FindFirstChild("DeskTop",true)
 local q=home:FindFirstChild("StudioUpgrade",true)
 if not desk or not q then return end
 q.Enabled=not d.Suite
 if not d.Suite or home:FindFirstChild("EditSuite") then return end
 local f=Instance.new("Folder");f.Name="EditSuite";f.Parent=home
 local function make(n,x,y,z,w,h,l,col)
  local b=Instance.new("Part");b.Name=n;b.Anchored=true;b.CanCollide=false;b.CanTouch=false;b.Size=Vector3.new(w,h,l)
  b.CFrame=home:GetPivot()*CFrame.new(x,y,z);b.Color=Color3.fromHex(col);b.Material=Enum.Material.Metal;b.Parent=f;return b
 end
 for _,x in {-17.33,-5.4} do
  make("Monitor speaker",x,4.89,-11.24,1.26,2.46,1.24,"273033")
  for i=1,2 do local cone=make("Driver",x,4.36+(i-1)*1.02,-10.59,.15,.94/i,.94/i,"b8814a");cone.Shape=Enum.PartType.Cylinder;cone.CFrame*=CFrame.Angles(0,math.pi/2,0) end
 end
 local bar=make("Desk light",-11,8.16,-13.21,12,.16,.35,"ffe6b1");bar.Material=Enum.Material.Neon
 local a=Instance.new("PointLight");a.Color=bar.Color;a.Brightness=.55;a.Range=11;a.Parent=bar
end
local function setupHome(p)
 nextSlot+=1
 local home=template:Clone()
 home.Name="Studio_"..p.UserId
 home:PivotTo(CFrame.new(-nextSlot*110,1200,0))
 home.Parent=homesFolder
 if workspace.StreamingEnabled then
  home.ModelStreamingMode=Enum.ModelStreamingMode.PersistentPerPlayer
  home:AddPersistentPlayer(p)
 end
 homes[p]=home
 refreshJournal(home,profiles[p])
 furnishDesk(p,home,profiles[p])
 local upgrade=home:FindFirstChild("StudioUpgrade",true)
 if upgrade then upgrade.Triggered:Connect(function(who)
  local d=profiles[p]
  if p~=who or not d or d.Suite or areas[p]~="home" or not near(p,upgrade.Parent,9) then return end
  if d.Cash<110 then notice(p,"Editing suite • $110 for speakers, desk light and 12 draft slots.");return end
  d.Cash-=110;d.Suite=true;furnishDesk(p,home,d);sync(p);task.spawn(saveProfile,p,false);notice(p,"Editing suite installed. Gallery now holds 12 drafts.")
 end) end
 refreshStation(p,home)
 wireExit(home,"home",p)
 wirePowerAndRest(p,home)
 local prompt=home:FindFirstChild("UpgradePrompt",true)
 if prompt and prompt:IsA("ProximityPrompt") then
  prompt.Triggered:Connect(function(who)
   if who~=p or areas[p]~="home" or not profiles[p] or not near(p,prompt.Parent,15) then return end
   local d=profiles[p]; local cost=({75,200})[d.GearTier+1]
   if not cost then notice(p,"Your recording gear is fully upgraded."); return end
   if d.Cash<cost then notice(p,"Upgrade costs $"..cost..". Post more photos to earn cash."); return end
   d.Cash-=cost; d.GearTier+=1; sync(p); refreshStation(p,home);task.spawn(saveProfile,p,false)
   notice(p,"Recording gear upgraded to "..p:GetAttribute("GearName")..".")
  end)
 end
end
local function spawnHome(p,c)
 local r=c:WaitForChild("HumanoidRootPart",15)
 if not r or not homes[p] or p.Character~=c then return end
 p:SetAttribute("LampOn",false);p:SetAttribute("CameraActive",false)
 setCharacterGroup(p,c)
 local spawn=homes[p]:FindFirstChild("Spawn")
 if not spawn then return end
 returns[p]=streetCF(); transitions[p]=os.clock(); setArea(p,"home")
 move(p,spawn.CFrame)
 notice(p,"Welcome to your creator studio. Walk to the door to reach the street.")
end
local homeEntry=world:FindFirstChild("HomePrompt",true)
if homeEntry and homeEntry:IsA("ProximityPrompt") then
 homeEntry.Triggered:Connect(function(p)
  local home=homes[p]
  if not home or areas[p] or os.clock()-(transitions[p] or -10)<1.2 or not near(p,homeEntry.Parent,14) then return end
  local r=root(p); local spawn=home:FindFirstChild("Spawn")
  if not r or not spawn then return end
  returns[p]=r.CFrame; transitions[p]=os.clock(); setArea(p,"home")
  move(p,spawn.CFrame); notice(p,"Welcome back to your creator studio.")
 end)
end
task.spawn(function()
 local room=rooms:FindFirstChild("railyard")
 local guard=room and room:FindFirstChild("SecurityGuard")
 if not guard or not guard.PrimaryPart then return end
 local floor=room.PrimaryPart.Position
 local pos=guard:GetPivot().Position
 local direction=1
 local caughtUntil=setmetatable({}, {__mode="k"})
 while task.wait(.2) do
  local target,nearest=nil,17
  for p,area in pairs(areas) do
   local r=root(p)
   if area=="railyard" and r and os.clock()>=(caughtUntil[p] or 0) then
    local dist=(r.Position-pos).Magnitude
    if dist<nearest then target=p; nearest=dist end
   end
  end
  local goal
  if target then
   local r=root(target)
   goal=Vector3.new(r.Position.X,pos.Y,r.Position.Z)
  else
   if pos.X>floor.X+12 then direction=-1 elseif pos.X<floor.X-12 then direction=1 end
   goal=Vector3.new(floor.X+direction*13,pos.Y,floor.Z-10)
  end
  local delta=goal-pos
  if delta.Magnitude>.1 then
   local step=math.min(delta.Magnitude,target and 1.9 or .9)
   local dir=delta.Unit; pos+=dir*step
   guard:PivotTo(CFrame.lookAt(pos,pos+dir))
  end
  if target and nearest<4 then
   -- A guard interrupts shooting. Keep the field checklist and its private draft together.
   caughtUntil[target]=os.clock()+12
   target:SetAttribute("SecurityLockUntil",os.time()+12)
   notice(target,"Security spotted you. Camera locked for 12s. Photos kept.")
  end
 end
end)
local fieldDrafts={}
local function setup(p)
 local d=loadProfile(p)
 if not d then if p.Parent then p:Kick("Your creator profile could not be loaded. Please rejoin.") end; return end
 if not p.Parent then return end
 profiles[p]=d; shots[p]={};fieldDrafts[p]={}
 for _,item in ipairs(d.Drafts) do
  local rec=item.Record
  if rec and rec.Kind=="Field" and spots:FindFirstChild(rec.Location) then
   fieldDrafts[p][rec.Location]=item.Id;shots[p][rec.Location]=rec.Photos
   local n=0
   for key in pairs(rec.Photos) do n+=1;p:SetAttribute("Shot_"..rec.Location.."_"..key,true) end
   p:SetAttribute("PhotoCount_"..rec.Location,n)
  end
 end
 sync(p); setupHome(p)
 p.CharacterAdded:Connect(function(c) task.spawn(spawnHome,p,c) end)
 if p.Character then task.spawn(spawnHome,p,p.Character) end
end
Players.PlayerAdded:Connect(function(p) task.spawn(setup,p) end)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(setup,p) end
local Archive=require(script.Parent:WaitForChild("RoamPostArchive"))
local pedestrianRoutes=require(RS:WaitForChild("RoamPedestrianRoutes"))
local SceneCapture=require(script.Parent:WaitForChild("RoamSceneCapture"))
local selfies,sceneCooldown={},{} 
local AvatarSnapshot=require(RS:WaitForChild("RoamAvatarSnapshot"))
local function personPose(char,root)
 local out={}
 for _,v in char:GetDescendants() do
  if v:IsA("BasePart") and not v:FindFirstAncestorOfClass("Tool") and #out<90 then
   local path={};local at=v
   while at and at~=char do table.insert(path,1,at.Name);at=at.Parent end
   local cf=root.CFrame:ToObjectSpace(v.CFrame)
   out[#out+1]={Path=path,CF={cf:GetComponents()}}
  end
 end
 return out
end
local function peopleInFrame(viewer,pos,dir,range)
 local people={}
 local viewerCharacter=viewer.Character
 for _,other in ipairs(Players:GetPlayers()) do
  if other~=viewer and areas[other]==areas[viewer] and other.Character then
   local c=other.Character; local r=c:FindFirstChild("HumanoidRootPart"); local h=c:FindFirstChild("Head")
   local hum=c:FindFirstChildOfClass("Humanoid")
   if r and h and hum and hum.Health>0 then
    local delta=h.Position-pos
    if delta.Magnitude>1 and delta.Magnitude<=range and dir:Dot(delta.Unit)>.55 then
     local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude
     params.FilterDescendantsInstances={viewerCharacter,c}
     if not workspace:Raycast(pos,delta,params) then
      local v=r.CFrame.LookVector
      table.insert(people,{Pos={r.Position.X,r.Position.Y,r.Position.Z},Dir={v.X,v.Y,v.Z},Appearance=AvatarSnapshot.Encode(hum),Parts=personPose(c,r),UserId=other.UserId})
      if #people>=8 then break end
     end
    end
   end
  end
 end
 return people
end
local function cleanAvatarPose(p,raw)
 if type(raw)~="table" or not p.Character then return {} end
 local out={};local seen={}
 for _,entry in ipairs(raw) do
  if #out>=90 then break end
  if type(entry)=="table" and type(entry.Path)=="table" and #entry.Path>0 and #entry.Path<=8 and type(entry.CF)=="table" and #entry.CF==12 then
   local at=p.Character;local path={};local valid=true
   for _,name in ipairs(entry.Path) do
    if type(name)~="string" or #name>80 or not at then valid=false;break end
    path[#path+1]=name;at=at:FindFirstChild(name)
   end
   if valid and at and at:IsA("BasePart") and not at:FindFirstAncestorOfClass("Tool") then
    local cf={};local ok=true
    for i=1,12 do
     local v=entry.CF[i]
     if type(v)~="number" or v~=v or math.abs(v)>(i<=3 and 14 or 1.01) then ok=false;break end
     cf[i]=v
    end
    local key=table.concat(path,"/")
    if ok and not seen[key] and Vector3.new(cf[1],cf[2],cf[3]).Magnitude<14 then
     seen[key]=true;out[#out+1]={Path=path,CF=cf}
    end
   end
  end
 end
 return out
end

local Gallery=remotes:FindFirstChild("GalleryAction") or Instance.new("RemoteFunction")
Gallery.Name="GalleryAction";Gallery.Parent=remotes
local galleryRate={}
local TextService=game:GetService("TextService")
local function findDraft(d,id)
 for i,item in ipairs(d.Drafts) do if item.Id==id then return item,i end end
end
local function removeDraft(p,d,item,index)
 table.remove(d.Drafts,index)
 local id=item.Record.Location
 if item.Record.Kind=="Field" and fieldDrafts[p] and fieldDrafts[p][id]==item.Id then
  fieldDrafts[p][id]=nil
  if shots[p] then shots[p][id]=nil end
  for i=1,4 do
   p:SetAttribute("Shot_"..id.."_Shot"..i,false)
   p:SetAttribute("PhotoPos_"..id.."_Shot"..i,nil);p:SetAttribute("PhotoDir_"..id.."_Shot"..i,nil)
  end
  p:SetAttribute("PhotoCount_"..id,0)
 end
 draftChanged(p)
end
Gallery.OnServerInvoke=function(p,action,id,caption)
 local d=profiles[p]
 if closing[p] or not d or type(action)~="string" then return {Error="Profile unavailable."} end
 local now=os.clock()
 if now-(galleryRate[p] or -10)<.35 then return {Error="Please wait a moment."} end
 galleryRate[p]=now
 if action=="List" then
  local list={}
  for _,item in ipairs(d.Drafts) do
   local count=0;for _ in pairs(item.Record.Photos or {}) do count+=1 end
   list[#list+1]={Id=item.Id,Kind=item.Record.Kind,Name=item.Record.Name,Location=item.Record.Location,Time=item.Time,Count=count}
  end
  return {Items=list}
 end
 if type(id)~="number" or id~=math.floor(id) then return {Error="Invalid draft."} end
 local item,index=findDraft(d,id)
 if not item then return {Error="Draft not found."} end
 if action=="Get" then return {Record=item.Record} end
 if posting[p] then return {Error="A post is already being processed."} end
 if action=="Delete" then
  if item.Sequence then return {Error="Publish this pending post before deleting it from Feed."} end
  removeDraft(p,d,item,index);task.spawn(saveProfile,p,false);return {Ok=true}
 end
 if action~="Publish" then return {Error="Unknown action."} end
 local record=item.Record
 if record.Kind=="Field" then
  local count=0;for _ in pairs(record.Photos or {}) do count+=1 end
  if count<2 then return {Error="Capture two subjects before publishing."} end
  if record.Location=="sewer" and not (record.Photos.Shot1 and (record.Photos.Shot2 or record.Photos.Shot3)) then
   return {Error="Capture the pump plus the mural or flood valves."}
  end
 end
 if type(caption)~="string" or #caption>240 or not utf8.len(caption) or utf8.len(caption)>120 then return {Error="Caption must be at most 120 characters."} end
 posting[p]=true
 local filtered=""
 if caption:match("%S") then
  local ok,result=pcall(function()
   return TextService:FilterStringAsync(caption,p.UserId):GetNonChatStringForBroadcastAsync()
  end)
  if not ok then posting[p]=nil;return {Error="Caption filtering failed. Try again."} end
  filtered=result
 end
 -- Do not lose an acknowledged photo if the server shuts down mid-publication.
 for _,pending in ipairs(d.Drafts) do
  if pending~=item and pending.Sequence then
   posting[p]=nil;return {Error="Retry publishing "..(pending.Record.Name or "the pending draft").." first."}
  end
 end
 if not Archive.Prepare(p,item) or not saveProfile(p,false) then
  posting[p]=nil;return {Error="Unable to confirm your save. Keep this draft and retry."}
 end
 local copy=table.clone(record);copy.Caption=filtered
 local seq=Archive.Append(p,copy,item)
 if not seq or profiles[p]~=d then posting[p]=nil;return {Error="Could not save the post. Your draft is still here."} end
 local followers,cash=0,0
 if record.Kind=="Field" then
  local spot=spots:FindFirstChild(record.Location)
  if spot and not d.Posted[record.Location] then
   followers=math.floor((spot:GetAttribute("RewardFollowers") or 0)*(1+.25*d.GearTier))
   cash=(spot:GetAttribute("RewardCash") or 0)+(record.Location=="sewer" and record.Photos.Shot4 and 20 or 0)
   d.Posted[record.Location]=true;d.Followers+=followers;d.Cash+=cash
  end
 end
 local discovered=false
 if record.Kind=="World" and type(record.Note)=="string" and not d.FieldNotes[record.Note] then
  for _,entry in ipairs(Notes.List) do if record.Note==entry.Id and (not entry.Downtown or d.RegionUnlocked) then
   d.FieldNotes[entry.Id]=true;discovered=true;break
  end end
 end
 d.PostCount+=1;d.LastPost=record.Name or "ROAM post";d.LastPostId=record.Location or "street"
 removeDraft(p,d,item,index);sync(p);p:SetAttribute("FeedRevision",(p:GetAttribute("FeedRevision") or 0)+1);posting[p]=nil
 task.spawn(saveProfile,p,false)
 notice(p,discovered and ("Field note collected! "..p:GetAttribute("NoteCount").."/"..#Notes.List) or followers>0 and ("Posted! +"..followers.." followers / $"..cash) or "Post published.")
 return {Ok=true,Sequence=seq}
end

local recoveryAt=setmetatable({},{__mode="k"})
local function recover(p)
 local now=os.clock()
 local r=root(p)
 if not profiles[p] or not r or not r.Parent:FindFirstChild("RoamPhone") then return end
 if now-(recoveryAt[p] or -60)<30 then notice(p,"Recovery is cooling down.");return end
 if traversing[p] or charging[p] or posting[p] or now-(transitions[p] or -10)<2 then return end
 if (p:GetAttribute("SecurityLockUntil") or 0)>os.time() then notice(p,"Wait until security clears.");return end
 local id=areas[p]
 local origin=r.Position
 local last=transitions[p]
 recoveryAt[p]=now
 notice(p,"Stand still for 3 seconds to return to a safe point.")
 task.delay(3,function()
  if not profiles[p] or root(p)~=r or areas[p]~=id or transitions[p]~=last then return end
  if (origin-r.Position).Magnitude>3 or traversing[p] or charging[p] or posting[p] or (p:GetAttribute("SecurityLockUntil") or 0)>os.time() then
   notice(p,"Recovery cancelled.");return
  end
  local zone=id=="home" and homes[p] or id and rooms:FindFirstChild(id)
  local spawn=zone and zone:FindFirstChild("Spawn")
  if id and not spawn then return end
  transitions[p]=os.clock()
  if move(p,spawn and spawn.CFrame or streetCF()) then notice(p,"Returned to safety. Gallery unchanged.") end
 end)
end
local function framing(p,frame,origin)
 local fov,aspect=65,298/158
 if type(frame)=="table" then
  if type(frame.Fov)=="number" and frame.Fov>=1 and frame.Fov<=120 then fov=frame.Fov end
  if type(frame.Aspect)=="number" and frame.Aspect>=.25 and frame.Aspect<=5 then aspect=frame.Aspect end
  -- Only allow the small first-person camera offset. Never accept a client camera teleport.
  local eye=frame.Eye
  if typeof(eye)=="Vector3" and (eye-origin).Magnitude<=1.6 and (eye-origin).Magnitude>.001 then
   local params=RaycastParams.new()
   params.FilterType=Enum.RaycastFilterType.Exclude
   params.FilterDescendantsInstances={p.Character}
   if not workspace:Raycast(origin,eye-origin,params) then origin=eye end
  end
 end
 return origin,fov,aspect
end
local function accepted(p,frame,pose)
 if type(frame)=="table" and type(frame.Number)=="number" and frame.Number>0 and frame.Number<1e9 then
  remote:FireClient(p,"PhotoSaved",frame.Number,pose.FrameKey)
 end
end
remote.OnServerEvent:Connect(function(p, action, id, shot, look, visibleWalkers, frame)
 if action=="Recover" then recover(p);return end
 if type(action)~="string" or type(id)~="string" or #id>32 then return end
 if action=="Guide" and profiles[p] then profiles[p].Tutorial=true;p:SetAttribute("TutorialSeen",true);return end
 if action=="Light" or action=="Preview" then
  local d=profiles[p];if not d then return end
  if action=="Preview" then p:SetAttribute("CameraActive",id=="on" and p.Character and p.Character:FindFirstChild("RoamPhone")~=nil or false);return end
  if os.clock()-(cooldown[p] or -1)<.3 then return end
  cooldown[p]=os.clock()
  if d.Battery<.5 then notice(p,"Charge your phone at home.");return end
  switchLight(p,not p:GetAttribute("LampOn"));return
 end
 if action~="Capture" and action~="Post" and action~="Selfie" and action~="PostSelfie" and action~="Scene" then return end
 local d=profiles[p]; if not d or not p.Character or not p.Character:FindFirstChild("RoamPhone") or posting[p] then return end
 local now=os.clock(); if now-(cooldown[p] or -10)<.48 then return end; cooldown[p]=now
 if areas[p]=="railyard" and (action=="Capture" or action=="Selfie" or action=="Scene") then
  local left=(p:GetAttribute("SecurityLockUntil") or 0)-os.time()
  if left>0 then notice(p,"Security nearby. Camera unlocks in "..left.."s.");return end
 end
 if (action=="Scene" or action=="Selfie") and #d.Drafts>=(d.Suite and 12 or 8) then notice(p,"Gallery full. Delete or publish a draft first.");return end
 if action=="Scene" then
  if typeof(look)~="Vector3" or look.Magnitude~=look.Magnitude or look.Magnitude<.9 or look.Magnitude>1.1 then return end
  local head=p.Character:FindFirstChild("Head");if not head then return end
  if now-(sceneCooldown[p] or -10)<3 then notice(p,"Wait a moment before saving another scene.");return end
  local cost=({5,4,3})[d.GearTier+1]
  if not canCapture(p,cost) then return end
  local pos,fov,aspect=framing(p,frame,head.Position);local dir=look.Unit;local area=areas[p] or "street"
  local pose={Pos={pos.X,pos.Y,pos.Z},Dir={dir.X,dir.Y,dir.Z},Quality=d.GearTier,People=peopleInFrame(p,pos,dir,38),Walkers=pedestrianRoutes.frame(pos,dir,visibleWalkers),
   FrameKey=Http:GenerateGUID(false),Fov=fov,Aspect=aspect,Scene=SceneCapture.Take(pos,dir,p.Character,fov,aspect,area=="street"),Daylight=RS:GetAttribute("RoamDaylight")}
  if area=="home" and homes[p] and homes[p].PrimaryPart then
   local o=homes[p].PrimaryPart.Position;pose.Origin={o.X,o.Y,o.Z}
  end
  local note=Notes.match(area,head.Position,dir,p.Character,RS:GetAttribute("RoamDaylight"))
  if note and note.Downtown and not d.RegionUnlocked then note=nil end
  local draft=addDraft(p,{Kind="World",Location=area,Name=note and note.Title or "Street scene",Note=note and note.Id or nil,Photos={Shot1=pose}})
  if draft then accepted(p,frame,pose);sceneCooldown[p]=now; finishCapture(p,d,cost);notice(p,note and (note.Title.." saved. Publish to collect.") or "Scene saved to your gallery.") end
  return
 end
 if action=="Selfie" then
  local r=root(p); local head=p.Character:FindFirstChild("Head")
  if not r or not head then return end
  local cost=({6,4,3})[d.GearTier+1]
  if not canCapture(p,cost) then return end
  local pos=r.Position+r.CFrame.LookVector*7+Vector3.new(0,2.2,0)
  local _,fov,aspect=framing(p,frame,pos)
  local dir=(head.Position-pos).Unit; local av=r.CFrame.LookVector
  selfies[p]={Pos={pos.X,pos.Y,pos.Z},Dir={dir.X,dir.Y,dir.Z},
   AvatarPos={r.Position.X,r.Position.Y,r.Position.Z},AvatarDir={av.X,av.Y,av.Z},
   Quality=d.GearTier,Appearance=AvatarSnapshot.Encode(p.Character:FindFirstChildOfClass("Humanoid")),
   FrameKey=Http:GenerateGUID(false),Fov=fov,Aspect=aspect,
   Walkers=pedestrianRoutes.frame(pos,dir,visibleWalkers),Scene=SceneCapture.Take(pos,dir,p.Character,fov,aspect,not areas[p]),Daylight=RS:GetAttribute("RoamDaylight"),
   Parts=cleanAvatarPose(p,shot),Location=areas[p] or "street",People=peopleInFrame(p,pos,dir,32)}
  if areas[p]=="home" and homes[p] and homes[p].PrimaryPart then
   local o=homes[p].PrimaryPart.Position; selfies[p].Origin={o.X,o.Y,o.Z}
  end
  local draft=addDraft(p,{Kind="Selfie",Location=selfies[p].Location,Name="Field selfie",Photos={Selfie=selfies[p]}})
  if draft then accepted(p,frame,selfies[p]) end
  selfies[p]=nil
  if draft then finishCapture(p,d,cost);notice(p,"Selfie saved to your gallery.") end
  return
 end
 if action=="PostSelfie" then notice(p,"Open Gallery to publish your saved selfie.");return end
 local spot=spots:FindFirstChild(id); local room=rooms:FindFirstChild(id)
 if not spot or not room then return end
 if action=="Capture" then
  if areas[p]~=id or type(shot)~="string" or not shot:match("^Shot[1234]$") or typeof(look)~="Vector3" then return end
  local target=room:FindFirstChild("PhotoTargets") and room.PhotoTargets:FindFirstChild(shot)
  local head=p.Character:FindFirstChild("Head")
  if not target or not head or look.Magnitude~=look.Magnitude or look.Magnitude<.9 or look.Magnitude>1.1 then return end
  local delta=target.Position-head.Position
  if delta.Magnitude>({22,30,38})[d.GearTier+1] or delta.Magnitude<1 or look.Unit:Dot(delta.Unit)<.55 then
   notice(p,"Move closer or upgrade your camera for more range."); return
  end
  local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude
  params.FilterDescendantsInstances={p.Character,room.PhotoTargets}
  local hit=workspace:Raycast(head.Position,delta,params)
  if hit and (hit.Position-target.Position).Magnitude>5.5 then notice(p,"The subject is blocked. Move to a clear view."); return end
  shots[p][id]=shots[p][id] or {}
  fieldDrafts[p]=fieldDrafts[p] or {}
  local draftId=fieldDrafts[p][id]
  local draft
  for _,item in ipairs(d.Drafts) do if item.Id==draftId then draft=item;break end end
  if draft and draft.Sequence then notice(p,"Finish publishing this draft before adding photos.");return end
  if not draft and #d.Drafts>=(d.Suite and 12 or 8) then notice(p,"Gallery full. Delete or publish a draft first.");return end
  if shots[p][id][shot] then notice(p,"You already photographed this subject."); return end
  local cost=({6,4,3})[d.GearTier+1]
  if not canCapture(p,cost) then return end
  local eye,fov,aspect=framing(p,frame,head.Position)
  shots[p][id][shot]={Pos={eye.X,eye.Y,eye.Z},FrameKey=Http:GenerateGUID(false),Fov=fov,Aspect=aspect,Dir={look.Unit.X,look.Unit.Y,look.Unit.Z},Quality=d.GearTier,People=peopleInFrame(p,head.Position,look.Unit,({22,30,38})[d.GearTier+1]),
   Scene=SceneCapture.Take(eye,look.Unit,p.Character,fov,aspect,false),Daylight=RS:GetAttribute("RoamDaylight")}
  if not draft then
   draft=addDraft(p,{Kind="Field",Location=id,Name=spot:GetAttribute("DisplayName") or id,Photos=shots[p][id]})
   if not draft then shots[p][id][shot]=nil;return end
   fieldDrafts[p][id]=draft.Id
  else
   draft.Record.Photos=shots[p][id]
   if not fitsGallery(d) then shots[p][id][shot]=nil;notice(p,"Gallery storage full. Publish another draft first.");return end
   draftChanged(p)
  end
  accepted(p,frame,shots[p][id][shot])
  finishCapture(p,d,cost)
  p:SetAttribute("PhotoPos_"..id.."_"..shot,head.Position)
  p:SetAttribute("PhotoDir_"..id.."_"..shot,look.Unit)
  local count=0; for _ in pairs(shots[p][id]) do count+=1 end
  p:SetAttribute("Shot_"..id.."_"..shot,true); p:SetAttribute("PhotoCount_"..id,count)
  local pics=shots[p][id]
  notice(p,id=="sewer" and (pics.Shot1 and (pics.Shot2 or pics.Shot3) and "Ready for Gallery. Service lift unlocked." or pics.Shot1 and "Find the mural or flood valves. Lift unlocked." or "Find the pump, then the mural or valves.") or ("Saved to Gallery. "..count.." subjects captured."))
 else
  notice(p,"Publish your captured subjects from Gallery.");return
 end
end)
Players.PlayerRemoving:Connect(function(p)
 saveProfile(p,true)
 if homes[p] then homes[p]:Destroy() end
 closing[p]=nil;posting[p]=nil;recentGPS[p]=nil;galleryRate[p]=nil; fieldDrafts[p]=nil; profiles[p]=nil; areas[p]=nil; returns[p]=nil; homes[p]=nil; shots[p]=nil; cooldown[p]=nil; transitions[p]=nil; selfies[p]=nil; sceneCooldown[p]=nil
end)
task.spawn(function()
 while task.wait(90) do for p in pairs(profiles) do task.spawn(saveProfile,p,false) end end
end)
game:BindToClose(function()
 local pending=0
 for p in pairs(profiles) do
  pending+=1
  task.spawn(function() saveProfile(p,true); pending-=1 end)
 end
 local deadline=os.clock()+25
 while pending>0 and os.clock()<deadline do task.wait(.1) end
end)
