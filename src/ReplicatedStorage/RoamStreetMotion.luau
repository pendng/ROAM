-- ROAM / FIELD • street motion. Shared clock for the street, camera and archive.
-- ForgeGUI Toolbox: R6 Walk Animations, Creator Store 15872684429.
-- Retargeted joint angles in centiradians. No imported controllers or runtime asset requests.
local cf,rot,v=CFrame.new,CFrame.Angles,Vector3.new
local M={}
local Idle={
 {-6,0,0,0,-2,-7,3,-12},
 {-8,0,0,0,-2,-7,4,-10},
 {-9,0,0,0,-1,-6,6,-9},
 {-10,0,0,0,0,-5,6,-8},
 {-10,0,0,0,2,-3,6,-8},
 {-10,0,0,0,3,-2,6,-8},
 {-10,0,0,0,5,-1,4,-10},
 {-9,0,0,0,6,0,2,-12},
 {-8,0,0,0,6,1,-1,-15},
 {-7,0,0,0,6,0,-3,-17},
 {-5,0,0,0,5,0,-4,-19},
 {-5,0,0,0,4,-2,-5,-20},
 {-4,0,0,0,2,-3,-5,-20},
 {-4,0,0,0,1,-5,-4,-19},
 {-4,0,0,0,0,-6,-3,-17},
 {-5,0,0,0,-1,-7,-1,-15}
}
local WalkV2={
 {-8,-23,7,22,62,-81,-101,88},
 {-13,-28,7,28,57,-77,-112,64},
 {-16,-30,6,33,44,-58,-122,27},
 {-15,-22,3,28,23,-31,-122,18},
 {-12,-9,0,15,-4,-8,-100,8},
 {-10,5,-3,0,-33,7,-47,-19},
 {-9,16,-5,-11,-58,25,10,-40},
 {-8,21,-7,-16,-74,49,56,-57},
 {-8,23,-7,-20,-81,62,88,-101},
 {-12,28,-7,-27,-79,58,72,-120},
 {-16,31,-7,-32,-67,49,37,-127},
 {-15,26,-4,-29,-45,35,22,-126},
 {-13,14,-1,-18,-22,15,24,-117},
 {-11,0,2,-4,-2,-15,-2,-89},
 {-9,-13,4,10,18,-49,-29,-30},
 {-8,-21,6,19,41,-71,-69,29}
}
local Run={
 {-59,-22,0,27,271,-64,-112,105},
 {-62,-23,-1,29,267,-54,-125,102},
 {-65,-25,-3,30,252,-28,-138,68},
 {-62,-19,-1,21,199,42,-119,42},
 {-58,-10,1,11,138,103,-73,41},
 {-53,5,3,-5,25,176,-5,1},
 {-52,14,3,-14,-31,213,38,-60},
 {-55,20,1,-22,-62,260,97,-109},
 {-59,22,0,-25,-64,271,105,-112},
 {-63,24,0,-27,-59,269,103,-120},
 {-65,25,3,-28,-28,252,64,-135},
 {-64,22,2,-24,19,217,47,-130},
 {-58,10,-1,-9,103,138,42,-84},
 {-55,0,-3,2,151,68,17,-39},
 {-52,-14,-3,16,213,-31,-61,28},
 {-54,-19,-1,22,247,-57,-101,86}
}
local Walk={
 {-5,-23,2,22,62,-67,-50,54},
 {-7,-21,2,20,61,-65,-47,49},
 {-10,-16,1,16,53,-57,-74,15},
 {-11,-11,0,11,31,-38,-68,8},
 {-11,-4,0,5,0,-17,-49,10},
 {-11,3,-1,-1,-28,2,-31,-4},
 {-10,12,-2,-10,-50,28,1,-25},
 {-7,20,-2,-17,-63,53,47,-42},
 {-5,23,-2,-21,-67,62,54,-50},
 {-6,22,-2,-19,-66,61,50,-48},
 {-9,18,-1,-15,-61,56,22,-72},
 {-10,13,-1,-11,-45,41,6,-72},
 {-11,7,0,-6,-24,11,9,-55},
 {-11,0,1,1,-4,-20,4,-38},
 {-11,-9,1,9,18,-44,-18,-12},
 {-8,-17,2,17,45,-59,-37,43}
}

local function smooth(x)
 x=math.clamp(x,0,1)
 return x*x*(3-2*x)
end
local function rise(t,a,b) return smooth((t-a)/(b-a)) end
local function face(d) return math.atan2(-d.X,-d.Z) end
local function turn(a,b,u) return a+math.atan2(math.sin(b-a),math.cos(b-a))*u end
local function channel(clip,t,n)
 local f=t%1*#clip
 local k=math.floor(f)
 local a=clip[k+1][n]
 return (a+(clip[(k+1)%#clip+1][n]-a)*(f-k))*.01
end
function M.gait(i,t,cycle,amount)
 local speed=i==16 or i==15 or i==29
 local clip=speed and Run or i%3==1 and WalkV2 or Walk
 local w=amount or 0
 local idle=t*(.24+.02*(i%5))
 local function mix(n,scale)
  return channel(Idle,idle,n)*(1-w)+channel(clip,cycle or 0,n)*scale*w
 end
 local legs=speed and .49 or clip==Walk and .69 or .41
 local arms=speed and .44 or .65
 return mix(1,.45),mix(2,.48),mix(3,.62),mix(4,.48),
  mix(5,arms)-(speed and .47*w or 0),mix(6,arms)-(speed and .47*w or 0),mix(7,legs),mix(8,legs)
end
-- Surveyed Bayview Rec geometry. One basket on the south baseline.
local rim=v(169,10.61,79.93)
local spots={v(158.3,.54,70.5),v(169,.54,62),v(178.3,.54,68.6),v(164.5,.54,66)}
local pickup=v(169,.54,75)
local function court(time)
 local index=1+math.floor(time/11)%4
 local t=time%11
 local spot=spots[index]
 local aim=face(rim-spot)
 local travel=spot-pickup
 local out=face(travel)
 local back=face(-travel)
 local u=rise(t,.52,3.87)
 local chase=rise(t,7.45,10.49)
 local p=pickup:Lerp(spot,u-chase)
 local yaw=turn(math.pi,out,rise(t,.1,.88))
 yaw=turn(yaw,aim,rise(t,3.48,4.15))
 yaw=turn(yaw,back,rise(t,7.39,7.85))
 yaw=turn(yaw,math.pi,rise(t,9.92,10.7))
 local step=math.clamp(5*(u*(1-u)+chase*(1-chase)),0,1)
 local cycle=(u+chase)*travel.Magnitude/5.13
 return p,yaw,math.sin(cycle*math.pi*2)*step,0,0,8,0,time,cycle,step
end
-- Both locations have real seats. This track hands the existing sitter pose
-- back to the walking pose exactly 1.32 studs ahead of the seat.
local fern={
 {0,v(-102.9,.795,43.18),0},{8,v(-102.9,.795,43.18),0},
 {8.86,v(-102.9,.865,40.35),math.pi/2},{12.52,v(-117.7,.68,40.35),math.pi/2},
 {13.1,v(-118,.51,42.2),math.pi},{15.42,v(-118,.51,51.65),math.pi},
 {16,v(-119.5,.32,52),math.pi/2},{21.2,v(-140.6,.207,52),math.pi/2},
 {22.1,v(-141,.207,54.19),0},{34,v(-141,.207,54.19),0},
 {34.8,v(-141,.207,52),-math.pi/2},{40.13,v(-119.5,.29,52),-math.pi/2},
 {40.75,v(-118,.5,51.28),0},{43.25,v(-118,.51,41.45),0},
 {43.9,v(-116.9,.86,40.35),-math.pi/2},{47.42,v(-102.9,.865,40.35),-math.pi/2},
 {48.57,v(-102.9,.795,43.18),0},{50,v(-102.9,.795,43.18),0}}
local function fernStop(now)
 local q=now%50
 if q<=8 or q>=48.57 or (q>=22.1 and q<=34) then
  local park=q>=22.1 and q<=34
  local t=park and q-22.1 or (q>=48.57 and q-48.57 or q+1.43)
  local sit=rise(t,.18,1.16)-rise(t,park and 10.46 or 8,park and 11.62 or 9.14)
  local glance=.44*math.sin(t*.93)*sit
  return park and v(-141,1.89,55.51) or v(-102.9,2.52,44.5),0,0,glance,0,9,0,now%500,0,0,1-sit
 end
 local dist=0
 for j=2,#fern do
  local a,b=fern[j-1],fern[j]
  local d=b[2]-a[2]
  if q<=b[1] then
   local t=q-a[1];local u=t/(b[1]-a[1]);local yaw=face(d)
   yaw=turn(a[3],yaw,rise(t,0,.36))
   yaw=turn(yaw,b[3],rise(t,b[1]-a[1]-.35,b[1]-a[1]))
   local pace=math.clamp(math.min(q-8,math.abs(q-22.1),math.abs(q-34),48.57-q)*3.25,0,1)
   local cycle=(dist+d.Magnitude*u)/3.88
   return a[2]+d*u,yaw,math.sin(cycle*6.283)*pace,.13*math.sin(q),0,0,0,q,cycle,pace,0
  end
  dist+=d.Magnitude
 end
end
function M.special(i,now)
 if i==6 then return fernStop(now) end
 local time=now%64
 -- Vary setup tempo only. Keep release, rim and rebound timing in sync.
 if time<44 then
  local q=time%11
  if q<4.35 then time+=.29*math.sin(now*.166)*math.sin(q*math.pi/4.35)^2 end
 end
 local t=time%11
 if i==15 then
  if time<44 then return court(time) end
  -- Walk out to the gate, reset, then jog back in with the next possession.
  local u=rise(time,44.45,52.3)-rise(time,55.08,63.45)
  local pace=math.min(1,5*u*(1-u))
  local yaw=math.pi*(1-rise(time,44,45)+rise(time,53,55))
  local cycle=(time>54 and 2-u or u)*7
  return pickup:Lerp(v(169,.52,38),u),yaw,math.sin(cycle*6.283)*pace,0,0,8,0,time,cycle,pace
 end
 if i==14 then
  local pos=v(189.36,2.01,63)
  local p=time<44 and court(time) or v(169,.52,45)
  local target=p:Lerp(rim,rise(t,6,7.1)-rise(t,7.65,9.4))
  local cheer=(rise(t,7.22,7.65)-rise(t,8.62,9.15))*(time<22 and 1 or .68)
  local stand=rise(time,44.1,45.2)-rise(time,62,63.3)
  return pos,math.pi/2,0,math.clamp(face(target-pos)-math.pi/2,-.72,.72),0,9,(time>=44 or time>=22 and time<33) and 0 or cheer,time,0,0,stand
 end
 if i==3 then
  local q=now%19
  local sip=rise(q,4.6,6.4)-rise(q,7.52,9.5)
  return v(29.92,2.455,-32.23),face(v(3.08,0,1.23)),0,.49*math.sin(q*math.pi*4/19),0,10,sip,q,0,0,0
 end
end
-- Hands and ball use one timeline. Gather, dip, jump, follow through, then chase the rebound.
function M.hoop(t)
 local spot=spots[1+math.floor(t/11)%4]
 t=t%11
 local gather=rise(t,4.35,5.15)
 local dip=rise(t,5.06,5.39)-rise(t,5.39,5.71)
 local lift=rise(t,5.39,5.98)
 local jump=math.max(0,1-((t-5.99)/.36)^2)
 local hold=1-rise(t,6.4,7.42)
 return gather*hold,dip,lift*hold,jump,spot
end
function M.ball(time,torso,ground)
 local gather,dip,lift,jump,spot=M.hoop(time)
 local miss=time>=22 and time<33
 local t=time%11
 local function carry(frame,phase)
  local u=1-(2*(phase%1)-1)^2
  local base=(frame*cf(1.54,0,-1.03)).Position
  return v(base.X,ground+.59+u*1.59,base.Z)
 end
 local release=(cf(spot)*rot(0,face(rim-spot),0)*cf(.3,6.44,-1.56)).Position
 local recover=carry(cf(pickup)*rot(0,math.pi,0),.5)
 if time>=44 then return carry(torso,.5+(time-44)*1.75) end
 if t<6 then
  local dribble=carry(torso,.5+t*1.72)
  local cradle=(torso*cf(.32,.44,-1.58)).Position
  local overhead=(torso*cf(.30,2.42,-1.56)).Position
  local held=dribble:Lerp(cradle,gather):Lerp(overhead,lift)
  return held:Lerp(release,rise(t,5.86,6))
 elseif t<7.18 then
  local u=(t-6)/1.18
  return release:Lerp(miss and rim+v(0,.57,-.86) or rim,u)+v(0,21*u*(1-u),0)
 elseif t<7.84 then
  local u=(t-7.18)/.66
  if miss then return rim+v(0,.57+2.6*u-12.65*u*u,-.86-1.13*u) end
  return rim+v(0,-6.85*u-2.63*u*u,.14*u)
 elseif t<8.89 then
  local u=(t-7.84)/1.05
  return v(169,1.13,miss and 77.94 or 80.07):Lerp(v(168.1,1.13,77.76),u)+v(0,11.2*u*(1-u),0)
 elseif t<9.62 then
  local u=(t-8.89)/.73
  return v(168.1,1.13,77.76):Lerp(v(167.62,1.13,76.54),u)+v(0,5.8*u*(1-u),0)
 else
  local u=math.min(1,(t-9.62)/.98)
  local loose=v(167.62,1.13,76.54):Lerp(recover,u)+v(0,2.95*u*(1-u),0)
  return loose:Lerp(carry(torso,.5+(t-11)*1.72),rise(t,10.2,10.67))
 end
end
-- Independent schedules, with shared service and conversation windows.
local city={
 {"Barista","Counter",{1058,2.33,-57.9},1053,1058,.8,-60.5,36,math.pi},
 {"Regular","Counter",{1058,2.33,-57.9},1044,1058,.8,-54.4,36,0},
 {"Pier runner","Promenade",{1254,.37,139.4},1168,1326,.735,139.2,62,math.pi},
 {"Harbor visitor","Promenade",{1254,.37,139.4},1188,1307,.735,141.7,77,math.pi},
 {"Market shopper","Market paving",{949,.265,136},931,965,.53,140,37,math.pi},
 {"Transit rider","Transit pad",{1103,.29,128},1093,1103,.58,126.3,49,0},
 {"Commuter","Transit pad",{1103,.29,128},1115,1107,.58,126.7,49,0},
}
M.city=city
function M.downtown(i,now)
 local r=city[i-26]
 local period=r[8]
 local t=now%period
 local x0,x1=r[4],r[5]
 local stride=math.abs(x1-x0)
 local duration=math.min(period*.415,stride/(i==29 and 6.45 or 4.1)+.35)
 local arrive=period*.46
 local depart=i==29 and period*.54 or i==30 and period*.54 or period*.72
 local a=rise(t,arrive-duration,arrive)
 local b=rise(t,depart,math.min(period-.4,depart+duration))
 if i==29 or i==30 or i==31 then
  local long=math.min(duration,period*.41)
  local function cruise(q)
   q=math.clamp(q,0,1)
   local e=.1
   if q<e then return q*q/(2*e*(1-e)) end
   if q>1-e then return 1-(1-q)^2/(2*e*(1-e)) end
   return (q-e*.5)/(1-e)
  end
  a=cruise((t-arrive+long)/long);b=cruise((t-depart)/long)
 end
 local u=a-b
 local p=v(x0+(x1-x0)*u,r[6],r[7])
 local yaw=r[9]
 local pace=math.clamp(math.min(u,1-u)*stride/1.5,0,1)
 local go=x0<x1 and -math.pi/2 or math.pi/2
 local away=t>depart
 if i~=27 then yaw=turn(yaw,away and -go or go,pace) end
 local cycle=(a+b)*stride/(i==29 and 5.15 or 3.82)
 local act,strength=0,0
 local waiting=rise(t,arrive+.2,arrive+.75)-rise(t,depart-.6,depart)
 if i==27 or i==28 then
  act=i==27 and 11 or 1
  strength=waiting*(rise(t,17,17.8)-rise(t,i==27 and 23 or 18.8,i==27 and 24 or 19.6))
 elseif i==32 or i==33 then
  yaw=turn(yaw,i==32 and -1.27 or 1.27,waiting)
  act=12
  strength=waiting*(.5+.5*math.sin(t*1.95+(i==32 and 0 or math.pi)))
 elseif i==31 then act=11;strength=waiting*(.5+.45*math.cos(2*t))
 elseif i==30 then act=3;strength=waiting*(.76+.23*math.sin(t*1.34)) end
 return p,yaw,math.sin(cycle*math.pi*2)*pace,.16*math.sin(t*1.2),0,act,strength,t,cycle,pace,0
end
return M