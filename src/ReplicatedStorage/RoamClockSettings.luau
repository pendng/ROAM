local L=game:GetService("Lighting")
local Tween=game:GetService("TweenService")
local Collection=game:GetService("CollectionService")
local M={}
local active={}
function M.Apply(day,animate)
 for _,t in ipairs(active) do t:Cancel() end; table.clear(active)
 local at=L:FindFirstChildOfClass("Atmosphere")
 local function set(obj,props)
  if not obj then return end
  if animate then
   local t=Tween:Create(obj,TweenInfo.new(2.2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),props)
   table.insert(active,t); t:Play()
  else for k,v in pairs(props) do obj[k]=v end end
 end
 set(workspace.Terrain,day and {WaterColor=Color3.fromRGB(31,83,91),WaterReflectance=.395,WaterTransparency=.39,WaterWaveSize=.325,WaterWaveSpeed=13}
  or {WaterColor=Color3.fromRGB(18,47,59),WaterReflectance=.29,WaterTransparency=.32,WaterWaveSize=.235,WaterWaveSpeed=9.5})
 L.GlobalShadows=true
 local rgb=Color3.fromRGB
 set(L,day and {EnvironmentDiffuseScale=.86,EnvironmentSpecularScale=.92,ShadowSoftness=.21,ClockTime=17,Brightness=2.1,ExposureCompensation=-.06,
  Ambient=rgb(84,94,112),OutdoorAmbient=rgb(119,132,151),ColorShift_Top=rgb(38,19,5),
  FogStart=115,FogEnd=820,FogColor=rgb(193,205,218)}
  or {EnvironmentDiffuseScale=.69,EnvironmentSpecularScale=.78,ShadowSoftness=.24,ClockTime=21,Brightness=1.65,ExposureCompensation=-.09,
  Ambient=rgb(56,66,86),OutdoorAmbient=rgb(68,80,104),ColorShift_Top=rgb(8,13,27),
  FogStart=26,FogEnd=235,FogColor=rgb(82,98,121)})
 set(L:FindFirstChild("RoamColor"),day and {TintColor=rgb(255,248,239),Brightness=.005,Contrast=.095,Saturation=.05}
  or {TintColor=rgb(233,242,255),Brightness=.02,Contrast=.065,Saturation=-.035})
 set(L:FindFirstChild("RoamBloom"),{Intensity=day and .245 or .28,Threshold=day and .96 or .92,Size=19})
 set(L:FindFirstChild("SunRays"),{Intensity=day and .045 or 0,Spread=.71})
 set(L:FindFirstChild("DepthOfField"),{NearIntensity=0,FarIntensity=day and .064 or .078,FocusDistance=72,InFocusRadius=84})
 set(at,day and {Density=.29,Haze=.94,Offset=.2,Color=rgb(202,216,230),Decay=rgb(154,125,105),Glare=.15,StartDistance=26}
  or {Density=.395,Haze=1.65,Offset=.115,Color=rgb(114,132,156),Decay=rgb(54,65,91),Glare=.025,StartDistance=9})
 for _,e in ipairs(Collection:GetTagged("RoamNightMist")) do if e:IsA("ParticleEmitter") then e.Enabled=not day end end
end
return M
