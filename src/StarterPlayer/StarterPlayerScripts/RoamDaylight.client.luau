local RS=game:GetService("ReplicatedStorage")
local Collection=game:GetService("CollectionService")
local clock=require(RS:WaitForChild("RoamClockSettings"))
local player=game.Players.LocalPlayer
local function muted() return player:GetAttribute("ReducedEffects")==true end
local function effects()
 local light=game:GetService("Lighting")
 local simple=muted()
 for _,name in {"RoamBloom","SunRays","DepthOfField"} do
  local e=light:FindFirstChild(name)
  if e and e:IsA("PostEffect") then e.Enabled=not simple end
 end
 for _,e in Collection:GetTagged("RoamNightMist") do
  if e:IsA("ParticleEmitter") then e.Enabled=not simple and RS:GetAttribute("RoamDaylight")==false end
 end
end
player:GetAttributeChangedSignal("ReducedEffects"):Connect(effects)
local function apply(animate)
 clock.Apply(RS:GetAttribute("RoamDaylight")==true,animate and not muted())
 effects()
end
RS:GetAttributeChangedSignal("RoamDaylight"):Connect(function() apply(true) end)
Collection:GetInstanceAddedSignal("RoamNightMist"):Connect(function(v)
 if v:IsA("ParticleEmitter") then v.Enabled=not muted() and RS:GetAttribute("RoamDaylight")==false end
end)
apply(false)
