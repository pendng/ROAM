local Players=game:GetService("Players")
local M={}
local props={"Head","Face","Torso","LeftArm","RightArm","LeftLeg","RightLeg","Shirt","Pants","GraphicTShirt",
 "BodyTypeScale","DepthScale","HeadScale","HeightScale","ProportionScale","WidthScale"}
local colors={"HeadColor","TorsoColor","LeftArmColor","RightArmColor","LeftLegColor","RightLegColor"}
function M.Encode(h)
 local ok,result=pcall(function()
  local d=h:GetAppliedDescription()
  local out={Rig=h.RigType.Name,Properties={},Colors={},Accessories={}}
  for _,k in ipairs(props) do out.Properties[k]=d[k] end
  for _,k in ipairs(colors) do local c=d[k]; out.Colors[k]={c.R,c.G,c.B} end
  for _,a in ipairs(d:GetAccessories(true)) do
   table.insert(out.Accessories,{AssetId=a.AssetId,Type=a.AccessoryType.Name,Order=a.Order or 0,
    Puffiness=a.Puffiness or 0,IsLayered=a.IsLayered==true})
  end
  return out
 end)
 return ok and result or nil
end
function M.Build(data)
 if type(data)~="table" then return nil end
 local d=Instance.new("HumanoidDescription")
 local ok,model=pcall(function()
  for _,k in ipairs(props) do if data.Properties and data.Properties[k]~=nil then d[k]=data.Properties[k] end end
  for _,k in ipairs(colors) do local c=data.Colors and data.Colors[k]; if c then d[k]=Color3.new(c[1],c[2],c[3]) end end
  local accessories={}
  for _,a in ipairs(data.Accessories or {}) do
   local t=Enum.AccessoryType[a.Type]
   if t then
    local item={AssetId=a.AssetId,AccessoryType=t,IsLayered=a.IsLayered==true}
    if item.IsLayered then item.Order=a.Order or 0;item.Puffiness=a.Puffiness or 0 end
    accessories[#accessories+1]=item
   end
  end
  if #accessories>0 then d:SetAccessories(accessories,true) end
  local rig=data.Rig=="R6" and Enum.HumanoidRigType.R6 or Enum.HumanoidRigType.R15
  return Players:CreateHumanoidModelFromDescriptionAsync(d,rig)
 end)
 d:Destroy()
 return ok and model or nil
end
return M
