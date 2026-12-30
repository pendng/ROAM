local motion=require(game.ReplicatedStorage:WaitForChild("RoamStreetMotion"))
-- Shared low-cost classic avatar rig. All bone transforms can also be frozen into a photograph.
local wardrobe=game.ReplicatedStorage:WaitForChild("RoamWardrobe")
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local skins={"F1C098","AC6644","764231","DA986D","F2CDA5","8C523A","C88557"}
local coats={"406D5E","BB7250","CCD5C9","354862","C99342","965260","4C778A","664F76","B4B899","773B3E","697A4D","52736B","C8825D","75849D","D68B43","428887","D6C19F","926B57","394864","AD5E45","52828E"}
local pants={"313847","4A566D","776758","292F38","405B71","534652"}
local function color(hex) return Color3.fromHex(hex) end
local function cycle(a,k) return a[1+(k-1)%#a] end
local M={}
function M.make(i)
 local model=Instance.new("Model");model.Name="Walker"..i
 local parts,offsets,poses={},{},{}
 local height=(.92+i*3%8*.016)
 local skin=cycle(skins,i*5)
 local coat=i==15 and "198B86" or cycle(coats,i)
 local denim=i==15 and "192D43" or cycle(pants,i)
 local accent=i%4==0 and "CFAC67" or "EBE7D9"
 local function piece(name,bone,offset,size,hex,template)
  local p=template and template:Clone() or Instance.new("Part")
  p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
  p.CollisionGroup="RoamPedestrian";p.CastShadow=not template and size.Y>.6
  if not template then p.Size=size;p.Material=Enum.Material.SmoothPlastic end
  if hex then p.Color=color(hex) end
  p.Parent=model
  table.insert(parts,p);table.insert(offsets,{bone,offset})
  return p
 end
 local body=piece("Torso",1,cf(),v(2,2,1),coat)
 model.PrimaryPart=body
 piece("Head",2,cf(),nil,skin,wardrobe.Head)
 local hair=wardrobe:FindFirstChild("Style"..(1+((i-1)*3)%8))
 if hair then piece("Hair",2,hair:GetAttribute("Offset"),nil,nil,hair) end
 for sign=-1,1,2 do
  local arm=sign<0 and 3 or 4
  local leg=arm+2
  local sleeve=(i==15 or i==16) and .52 or (i%3==2 and 1.02 or .83)
  piece("Sleeve"..arm,arm,cf(0,-sleeve/2,0),v(.94,sleeve,1),coat)
  if sleeve<1 then piece("Hem"..arm,arm,cf(0,-.5-sleeve*.5,0),v(.87,1.05-sleeve,.89),skin) end
  piece("Arm"..arm,arm+4,cf(0,-.46,0),v(.83,1.08,.87),skin)
  if i%3==2 then piece("Cuff"..arm,arm+4,cf(0,-.23,0),v(.88,.66,.91),coat) end
  local calf=leg+6
  piece("Leg"..leg,leg,cf(0,-.51*height,0),v(.97,1.02*height,.96),denim)
  piece("Calf"..leg,calf,cf(0,-.34*height,0),v(.92,.8*height,.91),i==15 and skin or denim)
  if i==15 then piece("Sock"..leg,calf,cf(0,-.61,0),v(.94,.3,.94),"F4ECDC") end
  piece("Shoe"..leg,calf,cf(0,-.86*height,-.09),v(.99,.28*height,1.16),i%2==1 and accent or "252830")
 end
 if i==15 or i==16 then
  piece("Jersey",1,cf(0,.28,-.515),v(2,.32,.04),accent)
  piece("Headband",2,cf(0,.39,-.03),v(1.31,.12,1.23),accent)
  if i==15 then
   piece("Piping",1,cf(0,-.82,0),v(2.01,.1,1.015),"FF835A")
   piece("NumberOne",1,cf(-.23,-.21,-.52),v(.09,.46,.04),accent)
   for j,y in {0,-.21,-.42} do piece("NumberBar"..j,1,cf(.12,y,-.52),v(.31,.072,.04),accent) end
   for j,x in {-.005,.245} do piece("NumberStem"..j,1,cf(x,.1-.21*j,-.52),v(.068,.21,.04),accent) end
  end
 elseif i%3==0 then
  piece("Satchel",1,cf(-.69,-.57,-.61),v(.84,.75,.27),denim)
  piece("Leather",1,cf(0,.2,-.523)*rot(0,0,-.7),v(.145,1.96,.055),"573C30")
 elseif i%3==1 then
  piece("Sweater",1,cf(0,0,-.514),v(.59,1.97,.04),accent)
  piece("Pocket",1,cf(.62,.3,-.526),v(.37,.29,.065),denim)
  if i==7 or i==10 or i==19 then
   piece("Bag",1,wardrobe.TrailPack:GetAttribute("Offset"),nil,nil,wardrobe.TrailPack)
  else
   piece("Hood",1,cf(0,.55,.69),v(1.58,.75,.49),coat)
  end
 else
  piece("Scarf",1,cf(0,.89,0),v(2.04,.26,1.07),accent)
  piece("Zip",1,cf(0,-.11,-.516),v(.065,1.74,.04),"303B44")
 end
 local cafe=i==2 or i==3 or i==28
 if i==27 then
  piece("Apron",1,cf(0,-.37,-.73),v(1.74,1.9,.09),"203E44")
  piece("Bar towel",1,cf(.55,-.83,-.8),v(.46,1.24,.1),"E7D5B7")
  piece("Name pin",1,cf(-.49,.3,-.79),v(.52,.22,.06),"DFAD75")
 elseif i==32 or i==33 then
  piece("Tie",1,cf(0,.15,-.609),v(.18,1.4,.06),i==32 and "793F42" or "39365A")
 end
 if cafe then
  piece("Takeaway",10,rot(-math.pi/2,0,0),nil,nil,wardrobe.CoffeeCup)
 elseif i==15 then
  piece("Basketball",10,cf(),nil,nil,wardrobe.CourtBall)
 elseif i==1 or i==8 or i==31 then
  piece("MarketTote",10,cf(),v(1.02,1.04,.68),i==1 and "CBA575" or "678B7B")
  piece("TopFold",10,cf(0,.47,0),v(1.06,.11,.72),"EDCA91")
  for side=-1,1,2 do piece("Handle"..side,10,cf(side*.28,.69,0),v(.06,.52,.07),"694E36") end
  piece("Patch",10,cf(0,0,-.35),v(.44,.44,.026),"F8E2BE")
 end
 if i%4==0 or i==16 then
  piece("Watch",7,cf(0,-.68,0),v(.855,.17,.89),"293B44")
  piece("Dial",7,cf(-.432,-.68,0),v(.05,.24,.24),"72DCD3")
 end
 if i==4 or i==17 then
  -- Keep the eyes clear. The previous flat visor covered both cheeks.
  for side=-1,1,2 do
   piece("Temple"..side,2,cf(side*.65,.19,-.31),v(.046,.05,.53),"382C27")
   piece("Lens"..side,2,cf(side*.302,.18,-.608),v(.52,.27,.048),"253043")
   piece("Gleam"..side,2,cf(side*.302,.263,-.637),v(.43,.026,.012),"8DA7B5")
  end
  piece("Bridge",2,cf(0,.21,-.605),v(.125,.054,.044),"75503B")
 end
 local screenParts={}
 if table.find({1,4,7,8,10,13,17,19,22,23,24,26},i) then
  local function device(name,x,y,z,sx,sy,sz,hex)
   local q=piece(name,9,cf(x,y,z),v(sx,sy,sz),hex)
   table.insert(screenParts,q)
   if name=="Display" then q.Material=Enum.Material.Neon end
  end
  device("Handset",0,0,0,.5,.85,.088,denim)
  device("Display",0,0,.05,.44,.76,.02,"46B3BF")
  device("Message",0,.1,.065,.33,.14,.016,"DAF3E7")
  device("Reply",-.05,-.09,.065,.23,.09,.016,"274F65")
  device("Lens",.13,.29,-.05,.14,.14,.028,"111C28")
 end
 local bones={}
 local actor={model=model,parts=parts,poses=poses}
 local showing
 function actor:pose(p,yaw,swing,look,read,batched,action,weight,t,cycle,amount,stand)
  t=t or 0;weight=weight or 0
  local wave=action==1 and weight or 0
  local sip=(action==2 or action==10) and weight or 0
  local shade=action==3 and weight or 0
  local cheer=(action==4 or action==9) and weight or 0
  local stretch=action==5 and weight or 0
  local watch=action==6 and weight or 0
  local run=i==16 or i==15 or i==29
  local gait=(run and .61 or .47)*swing
  local breath=math.sin(t*2.37)
  local bounce=math.abs(swing)*(run and .13 or .071)
  local pump=cheer*(.5+.5*math.sin(t*9))
  local pitch,twist,roll,scan,la,ra,ll,rl=motion.gait(i,t,cycle,amount)
  if cycle==nil then pitch,twist,roll,scan,la,ra,ll,rl=0,0,0,0,gait,-gait,-gait,gait end
  local seated=action==9 or action==10
  local sit=seated and (1-(stand or 0)) or 0
  local gather,dip,lift,jump=0,0,0,0
  if action==8 and t<44 then gather,dip,lift,jump=motion.hoop(t) end
  local seatDrop
  if seated then
   local legRoom=i==6 and (p.Z>50 and 1.683 or 1.725) or action==9 and 1.42 or 1.725
   if i==6 then seatDrop=legRoom end
   p+=rot(0,yaw,0):VectorToWorldSpace(v(0,-legRoom,-(1-sit)*1.32))
  end
  local seatDelta=sit*((seatDrop or action==9 and 1.42 or 1.725)+.48-2*height)
  local torso=cf(p+v(0,1+height*2+bounce+.016*breath+.055*pump+seatDelta-.27*dip+1.05*jump,0))*rot(0,yaw,0)
  bones[1]=torso*rot(pitch-.12*dip,twist+watch*.24,roll+.01*breath+stretch*.13)
  bones[2]=bones[1]*cf(0,1.5,0)*rot(.032*breath-.34*read-.44*watch+.14*(sip+shade+stretch),
   scan+look*(1-weight)-.46*(read+sip)+.48*watch,.052*math.sin(t*1.43)+.12*wave)
  local left=la*(cafe and .24 or 1)+watch*1.1+cheer*(2.22+pump*.35)+stretch*2.79
  local right=ra+wave*1.73+shade*1.45+cheer*(2.42+pump*.32)+stretch*2.79+read*.94
  local bend=run and .97*(1-weight) or .095
  if action==11 then
   right+=weight*(1.21+.21*math.sin(t*5));left+=weight*.72
  elseif action==12 then
   right+=weight*.82;left+=weight*.24
  end
  if cafe then right=.5+1.04*sip end
  if action==8 then
   local bouncePhase=t>=44 and (t-44)*1.75 or (t%11>10.2 and t%11-11 or t%11)*1.72
   right=.44+.19*math.cos(bouncePhase*math.pi*2)
   right=right*(1-gather)+1.03*gather+1.27*lift
   left=left*(1-gather)+1.08*gather+.92*lift
  elseif seated then left+=.72*(1-cheer)*sit end
  if action==9 then right+=.74*(1-cheer)*sit end
  bones[3]=bones[1]*cf(-1.49,.98,0)*rot(0,-.54*watch-.65*gather,0)*rot(left,0,-.048-.32*cheer-.18*stretch)
  bones[4]=bones[1]*cf(1.49,.98,0)*rot(0,.58*read+.73*sip+.43*shade+.63*gather,0)*rot(right,0,.04+.42*wave+.33*cheer+.19*stretch)
  bones[5]=torso*cf(-.5,-1,0)*rot(ll+1.57*sit+.54*dip,0,0)
  bones[6]=torso*cf(.5,-1,0)*rot(rl+1.57*sit+.54*dip,0,0)
  for k=5,6 do bones[k+6]=bones[k]*cf(0,-height,0)*rot(-1.57*sit-1.12*dip,0,0) end
  bones[7]=bones[3]*cf(0,-1,0)*rot(bend*(1-gather)+.54*gather+watch*.78,0,0)
  bones[8]=bones[4]*cf(0,-1,0)*rot(cafe and 1.06 or i==15 and (.04+.55*gather) or bend+read*1.37+wave*.99+shade*1.21,0,wave*.4*math.sin(t*8))
  local hand=(bones[8]*cf(0,-.87,0)).Position
  local aligned=cf(hand)*torso.Rotation
  local visible=read>.54
  if showing~=visible then
   showing=visible
   for _,part in screenParts do part.Transparency=visible and 0 or 1 end
  end
  if visible then bones[9]=aligned*cf(-.18,.51,-.14)*rot(-.29,-.37,.07*breath) end
  if not visible then bones[9]=aligned end
  if cafe then
   bones[10]=aligned*cf(-.16,.56,-.04+.23*sip)*rot(.08+.58*sip,0,.06)
   if action==10 then
    local rest=cf(31.55,3.944,-31.49)*torso.Rotation
    bones[10]=rest:Lerp(bones[10],sip)
   end
  elseif action==8 then
   bones[10]=cf(motion.ball(t,torso,p.Y))*rot(-t*5.1,t*.58,0)
  elseif i==15 then
   local arc=1-((t*2.68)%2-1)^2
   local h=p.Y+.59+arc*(hand.Y-p.Y-1.06)
   bones[10]=cf(hand.X,h,hand.Z)*rot(t*3,t,0)
  elseif i==1 or i==8 or i==31 then
   bones[10]=cf((bones[7]*cf(0,-.87,0)).Position)*torso.Rotation*cf(0,-.88,0)*rot(.14*swing,0,0)
  end
  -- Two-link reach in world space. Joint lengths stay fixed even when the ball is airborne.
  local function reach(arm,target,strength)
   if strength<=0 then return end
   local a=bones[arm].Position
   local d=target-a
   if d.Magnitude<.01 then return end
   local dir=d.Unit
   local distance=math.clamp(d.Magnitude,.28,1.992)
   local bias=torso:VectorToWorldSpace(v(arm==4 and .4 or -.4,-.8,.65))
   local cross=dir:Cross(bias)
   if cross.Magnitude<.01 then return end
   local side=cross.Unit:Cross(dir)
   local elbow=a+dir*distance*.5+side*math.sqrt(1-distance*distance*.25)
   local function link(u,b)
    local down=(b-u).Unit
    local axis=torso.RightVector
    if math.abs(axis:Dot(down))>.96 then axis=torso.LookVector end
    local back=axis:Cross(-down).Unit
    return CFrame.fromMatrix(u,(-down):Cross(back),-down,back)
   end
   bones[arm]=bones[arm]:Lerp(link(a,elbow),strength)
   bones[arm+4]=bones[arm+4].Rotation:Lerp(link(elbow,a+dir*distance).Rotation,strength)+(bones[arm]*cf(0,-1,0)).Position
  end
  if action==8 then
   local q=t%11
   local grip=t>=44 and 1 or math.clamp(math.max((6.14-q)/.14,(q-9.84)/.56),0,1)
   local b=bones[10].Position
   reach(4,b+torso:VectorToWorldSpace(v(.53*gather,.66-1.03*gather,.12)),grip)
   reach(3,b+torso:VectorToWorldSpace(v(-.7,-.15,.13)),grip*gather)
  elseif action==10 then
   reach(4,bones[10].Position+torso.RightVector*.47,1)
  elseif read>.02 then
   reach(3,bones[9].Position+torso:VectorToWorldSpace(v(-.45,-.08+.06*math.sin(t*9),.15)),read)
  end
  for j,part in parts do
   local off=offsets[j]
   poses[j]=bones[off[1]]*off[2]
   if not batched then part.CFrame=poses[j] end
  end
 end
 return actor
end
function M.freeze(parent,shots)
 for _,r in shots or {} do
  local a=M.make(r[1]);a:pose(v(r[2],r[3],r[4]),r[5],r[6],r[7],r[8],false,r[9],r[10],r[11],r[12],r[13],r[14]);a.model.Parent=parent
 end
end
return M