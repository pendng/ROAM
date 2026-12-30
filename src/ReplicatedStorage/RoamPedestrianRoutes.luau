local motion=require(game.ReplicatedStorage:WaitForChild("RoamStreetMotion"))
-- Waypoints are surveyed walking surfaces in world X,Z. Third field marks a possible stop.
local routes={
 {"Grocer",true,{-61,-17,1},{10,-17},{10,-46},{6,-48,2},{10,-46},{10,-18},{54,-18,1}},
 {"Coffee",false,{67,-17.6,1},{26,-17.6},{26,-45},{35,-47,2},{26,-45},{26,-17.6},{-20,-17.6,1}},
 {"Terrace",false,{7,-47,2},{14,-47},{14,-43},{26,-43},{26,-26},{30,-24,3}},
 {"Commute",true,{-58,18,1},{10,18},{10,-18},{61,-18,1}},
 {"Fern",false,{-108,23.5,1},{-90,23.5},{-89,18},{-24,18,2}},
 {"Playground",false,{-92,40.5,1},{-115,40.5},{-118,45},{-118,58},{-97,58,2}},
 {"School",false,{-89.5,27,2},{-89,70},{-80,115,1}},
 {"Resident",true,{-8.5,84,1},{-8.6,23},{-8.6,17.4},{59,17.4,1}},
 {"Walk",false,{6,89,1},{5,58},{5,23},{5,16.1},{55,16.1,1}},
 {"Eastbound",false,{52,18,2},{99,18},{99,-18},{147,-17,1}},
 {"Fountain",false,{119,-61,1},{119,-41},{130,-41},{130,-32},{133,-29},{142,-29,3},{151,-29,1}},
 {"Park",true,{81,-18,1},{120,-18},{120,-41},{130,-41},{127,-45},{127,-53},{135,-53},{142,-51,2}},
 {"Gardens",false,{138,18,1},{194,18},{194,37},{170,37,3}},
 {"Spectator",false,{194,26,1},{194,64,3},{194,98},{163,98,2}},
 {"Practice",false,{169,38,1},{169,63},{160,72,3},{177,77,3},{174,55,1}},
 {"Runner",false,{155,-18,1},{199,-18},{199,18},{241,18,1}},
 {"Local",true,{214.5,-101,1},{208,-46},{205,-22},{211,-18},{245,-18,2}},
 {"Promenade",true,{289,-72,1},{289,-128,3},{289,-176},{281,-176,3}},
 {"Harbor",false,{289,62,3},{289,110},{289,167,3}},
 {"Span",false,{327,11.8,3},{412,11.8},{430,11.8,3}},
 {"Lookout",false,{572,-11.8,3},{670,-11.8},{679,-11.8,3}},
 {"CityLine",true,{922,-18,1},{1006,-18},{1020,-18},{1020,18},{1068,18,2}},
 {"Books",false,{1107,18,2},{1052,18,2},{1020,18},{1020,80,1}},
 {"Office",false,{1115,-18,1},{1020,-18},{1013,-36},{1013,-61,2}},
 {"Waterfront",false,{1156,18,1},{1200,18,2},{1246,18,1}},
 {"Newsstand",false,{919,18,1},{949,18},{978,18,2},{1016,18,1}}
}

-- Surface samples baked at edit time. No pathfinding or physics bodies at runtime.
local grades={
 {"SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS","SSSSLLLLLLLLLLLLLLLLLLRR","RRRRR","RRRRR","RRLLLLLLLLLLLLLLLLLSSSS","SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS"},
 {"SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS","SSSSPPPPPPPPPPPPPPPPPPR","RRRRRRRRR","RRRRRRRRR","RPPPPPPPPPPPPPPPPPPSSSS","SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS"},
 {"RRRRRRR","RRRLL","LLLLLLLLLPP","PPPPPPPPPPPPPPP","PPPPP"},
 {"SSSSSSSSSSSSSUUUUUUUUUUUSSSSSSSSSSSSSSSSSKKKKKKKKKSSSS","SSSUOKKKKKKKKKKKKKKKKKKKOUSSS","SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS"},
 {"RRRRRRRRRRRRRRS","SSSSSS","SSKKKKKKKKKSSSSSSSSSSSSSSSSSSSSSSSSSSUUUUUUUUUUSSSS"},
 {"RRRRRRRRRRRRRRRRRRR","RKKKKK","KKKKKKKKKKK","KKJJJJJJJJJJJJJJJJ"},
 {"SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS","SSKKKKKKSSSSSSSSSSSSSSSSSSSSSSSSSSSSS"},
 {"SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS","SSSSSS","SSKKKKKKKKKSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS"},
 {"SSSSSSSSSSSSSSSSSSSSSSSSS","SSSSSSSSSSSSSSSSSSSSSSSSSSSS","SSSSKKK","KSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS"},
 {"SSSSSSSSSSSSSSSSSSSSSKKKKKKKKKSSSSSSSS","SSSUOKKKKKKKKKKKKKKKKKKKOUSSS","SSSSSKKKKKKKKKSSSSSSSSSSSSSSSSSSSSSSSS"},
 {"SSSSSSSSSSSSSSSSS","SSBBBBBBBB","BBBBBBBB","BBBBB","BBBBBBBB","BBBBBBBB"},
 {"SSSSSSSSSSSSSSSSSSSKKKKKKKKKSSS","SSSSBBBBBBBSSSSSSSS","SBBBBBBBB","BBBBB","BBBBBBBB","BBBBBBBB","BBBBBBB"},
 {"SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS","SSSSMMMMMMMMMMMM","MMMKKKKKKKKKKKKKKKKK"},
 {"MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMM","MMMMMMMMMMMMMMMMMMMMMMMMMMMM","MMMJJJJJJJJJJJJJJJJJJJJJJ"},
 {"KKKKKKKKKKKKKKKKKKKKK","KKKKKKKKKKK","KKKKKKKKKKKKKKK","KKKKKKKKKKKKKKKKKKK"},
 {"SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS","SSSUOKKKKKKKKKKKKKKKKKKKOUSSS","SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS"},
 {"KKKKKKSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS","SSSSSSSSSSSSSSSSSSSS","SKKKKKK","KKKKKSSSSSSSSSSSSSSSSSSSSSSS"},
 {"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO","OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO","OOONNNNN"},
 {"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO","OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO"},
 {"NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN","NNNNNNNNNNNNNNN"},
 {"NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN","NNNNNNNN"},
 {"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO","OOOORRRRRRRR","RRRRRRRRRRRRRRIIIIIIIIIIIOOOO","OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO"},
 {"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO","OOOOOOOOOOOOOOOOOOOOOOOOOO","OOOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN"},
 {"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOORRRRRRRR","RRRRRRRRRRRRRRRP","PPPPPPPPPPPPPPPPPPPPP"},
 {"OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO","OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO"},
 {"OOOOOOOOOOOOOOOOOOOOOOOOO","OOOOOOOOOOOOOOOOOOOOOOOO","OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO"},
}
local M={DayLimit=33,NightLimit=7,Range=215,Routes=routes}
local tracks={}
local function point(p) return Vector3.new(p[1],0,p[2]) end
local function heading(d) return math.atan2(-d.X,-d.Z) end
local function turn(a,b,k) return a+math.atan2(math.sin(b-a),math.cos(b-a))*k end
-- Deterministic street routines keep each viewer and the photo archive in step.
-- 1 greeting, 2 sip, 3 shade eyes, 4 cheer, 5 stretch, 6 check watch, 7 phone.
local routines={{1,6,7},{2,2,1},{2,6,2},{6,7,1},{1,3,6},{4,1,3},{1,6,7},
 {7,1,3},{5,1,6},{6,7,1},{3,1,6},{1,5,3},{3,1,7},{4,4,1},{6,1,3},{5,6,5},
 {1,7,6},{3,3,1},{1,3,7},{3,6,1},{3,1,3},{6,1,7},{1,7,6},{7,6,1},{3,1,6},{1,6,7}}
local count=0
for i,path in routes do
 local random=Random.new(13087*i)
 local t={duration=0,offset=random:NextNumber(0,217),segments={}}
 tracks[i]=t
 if path[2] then count+=1;t.night=count end
 local function add(len,data)
  data.start=t.duration;t.duration+=len;data.finish=t.duration
  table.insert(t.segments,data)
 end
 local pauseIndex=i
 local last=heading(point(path[4])-point(path[3]))
 local from=3
 for lap=1,6 do
  local goal=lap%2==1 and #path or 3
  if lap==3 and #path>6 then goal=random:NextInteger(5,#path-1) end
  local delta=from<goal and 1 or -1
  local speed=(i==16 or i==15) and random:NextNumber(7.3,9) or random:NextNumber(4,6.25)
  for k=from,goal-delta,delta do
   local a=point(path[k]);local d=point(path[k+delta])-a
   local yaw=heading(d);local stop=path[k][3]
   local grade=grades[i][math.min(k,k+delta)-2]
   if k==from or (stop and random:NextNumber()<.73) then
    pauseIndex+=1
    local action=routines[i][1+pauseIndex%3]
    add(random:NextNumber(2.8,stop==3 and 14 or 7),{a=a,yaw=last,action=action,grade=grade,back=delta<0})
   end
   add(d.Magnitude/speed,{a=a,d=d,yaw=yaw,prev=last,grade=grade,back=delta<0})
   last=yaw
  end
  from=goal
 end
end
for _,city in motion.city do table.insert(routes,{city[1],false}) end
function M.enabled(i,day)
 if i>26 then return day and i<=M.DayLimit and game.ReplicatedStorage:GetAttribute("RoamSeat"..i)==true end
 local t=tracks[i]
 if day then return i<=M.DayLimit end
 return t.night~=nil and t.night<=M.NightLimit
end
function M.sample(i,now)
 if i>26 then return motion.downtown(i,now) end
 if (i==3 or i==6 or i==14 or i==15) and game.ReplicatedStorage:GetAttribute("RoamSeat"..i)==true then
  return motion.special(i,now)
 end
 local t=tracks[i];local tick=(now+t.offset)%t.duration
 local k=1
 while t.segments[k].finish<=tick do k+=1 end
 local s=t.segments[k];local dt=tick-s.start;local u=dt/(s.finish-s.start)
 -- Ease over the first and last fraction of each segment without
 -- changing scheduled arrivals. Foot phase follows actual displacement.
 local edge=math.min(.14,.18/(s.finish-s.start))
 if s.d then
  if u<edge then u=u*u/(2*edge*(1-edge))
  elseif u>1-edge then u=1-(1-u)^2/(2*edge*(1-edge))
  else u=(u-edge*.5)/(1-edge) end
 end
 local f=s.d and u or 0
 local sample=1+(s.back and 1-f or f)*(#s.grade-1)
 local a=math.floor(sample);local b=math.min(#s.grade,a+1)
 local y=(string.byte(s.grade,a)*(b==a and 1 or b-sample)+(b==a and 0 or string.byte(s.grade,b)*(sample-a))-65)*.05
 if i==20 or i==21 then y+=10 end
 local p=s.a+Vector3.new(0,y,0)
 local yaw=s.yaw;local swing,look,phone=0,0,0
 local action,strength=0,0
 local cycle,amount=0,0
 local phase=(now%10000)+i*3.9
 if s.d then
  p+=s.d*u
  local ramp=math.min(1,dt*5,(s.finish-tick)*5)
  cycle=u*s.d.Magnitude/(i==16 and 5.4 or 3.86+.09*(i%4));amount=ramp
  swing=math.sin(cycle*math.pi*2)*ramp
  look=.16*math.sin(phase*1.28)*ramp
  yaw=turn(s.prev,yaw,math.min(1,dt*3.5))
 else
  local ramp=math.min(1,dt*2,(s.finish-tick)*2)
  look=(.46*math.sin(dt*1.17)+.16*math.sin(phase*1.81))*ramp
  local hold=s.finish-s.start
  local span=math.min(hold-.45,s.action==7 and 4 or s.action==3 and 3.4 or 2.3)
  local t=dt-math.min(1,(hold-span)*.5)
  local u=math.clamp(math.min(t,span-t)*2.25,0,1)
  strength=u*u*(3-2*u)
  action=s.action
  if action==7 then phone=strength end
  if i==14 then yaw=turn(yaw,math.pi/2,ramp)
  elseif i==18 or i==19 then yaw=turn(yaw,-math.pi/2,ramp)
  elseif i==20 or i==21 then yaw=turn(yaw,i==20 and math.pi or 0,ramp)
  else yaw+=look*.45 end
 end
 return p,yaw,swing,look,phone,action,strength,phase,cycle,amount,0
end
-- Only server-generated pose data goes into the archive. No instances or arbitrary client assets.
function M.frame(pos,dir,visible)
 if pos.Y>30 or pos.Y<0 then return nil end
 local day=game.ReplicatedStorage:GetAttribute("RoamDaylight")~=false
 local now=workspace:GetServerTimeNow()
 local out={}
 for i in routes do
  if M.enabled(i,day) and (type(visible)~="table" or visible["Walker"..i]==true) then
   local p,y,s,l,f,g,w,h,c,a,b=M.sample(i,now)
   local d=p+Vector3.new(0,2.7,0)-pos
   if d.Magnitude<48 and d:Dot(dir)>d.Magnitude*.56 then
    table.insert(out,{i,p.X,p.Y,p.Z,y,s,l,f,g,w,h,c,a,b})
    if #out==5 then break end
   end
  end
 end
 return #out>0 and out or nil
end
return M