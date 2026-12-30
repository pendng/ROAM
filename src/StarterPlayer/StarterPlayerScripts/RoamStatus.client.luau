local Players=game:GetService("Players")
local Tween=game:GetService("TweenService")
local p=Players.LocalPlayer
local gui=Instance.new("ScreenGui"); gui.Name="RoamStatus"; gui.ResetOnSpawn=false; gui.DisplayOrder=12; gui.Parent=p:WaitForChild("PlayerGui")
local function corner(obj,n)
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,n); c.Parent=obj
end
local card=Instance.new("Frame"); card.AnchorPoint=Vector2.new(0,0); card.Position=UDim2.new(.02,0,.115,0); card.Size=UDim2.fromOffset(248,85)
card.BackgroundColor3=Color3.fromRGB(17,27,34); card.BackgroundTransparency=.12; card.BorderSizePixel=0; card.Parent=gui; corner(card,12)
local stripe=Instance.new("Frame"); stripe.Position=UDim2.fromOffset(0,12); stripe.Size=UDim2.fromOffset(3,39); stripe.BackgroundColor3=Color3.fromRGB(76,236,204); stripe.BorderSizePixel=0; stripe.Parent=card; corner(stripe,3)
local function text(parent,x,y,w,h,size,color,bold)
 local l=Instance.new("TextLabel"); l.Position=UDim2.fromOffset(x,y); l.Size=UDim2.fromOffset(w,h); l.BackgroundTransparency=1
 l.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium; l.TextSize=size; l.TextColor3=color; l.TextXAlignment=Enum.TextXAlignment.Left; l.Parent=parent; return l
end
local mint=Color3.fromRGB(94,235,205); local muted=Color3.fromRGB(180,197,203)
local title=text(card,12,5,224,23,13,mint,true)
local sub=text(card,12,25,226,25,11,muted,false)
local battery=text(card,12,50,226,17,10,mint,true)
local track=Instance.new("Frame"); track.Position=UDim2.fromOffset(12,71); track.Size=UDim2.fromOffset(222,5); track.BackgroundColor3=Color3.fromRGB(48,62,69); track.BorderSizePixel=0; track.Parent=card; corner(track,3)
local fill=Instance.new("Frame"); fill.Size=UDim2.fromScale(1,1); fill.BackgroundColor3=mint; fill.BorderSizePixel=0; fill.Parent=track; corner(fill,3)
local function refresh()
 local area=p:GetAttribute("CurrentInterior") or ""
 local name=area=="home" and "CREATOR STUDIO" or area=="" and "STREET" or "FIELD LOCATION"
 if area~="" and area~="home" then
  local catalog=game:GetService("ReplicatedStorage"):FindFirstChild("RoamCatalog")
  local item=catalog and catalog:FindFirstChild(area)
  name=item and (item:GetAttribute("DisplayName") or name) or name
 end
 title.Text="ROAM  /  "..name
 sub.Text=(p:GetAttribute("Followers") or 0).." followers    •    $"..(p:GetAttribute("Cash") or 0)
 local n=p:GetAttribute("Battery") or 100
 battery.Text=(p:GetAttribute("Charging") and "CHARGING" or "EQUIPMENT BATTERY").."  /  "..n.."%"
 fill.Size=UDim2.fromScale(n/100,1); fill.BackgroundColor3=n<25 and Color3.fromRGB(255,181,77) or mint
end
local toast=Instance.new("Frame"); toast.AnchorPoint=Vector2.new(.5,1); toast.Position=UDim2.new(.5,0,.91,0); toast.Size=UDim2.new(.72,0,0,45)
local limit=Instance.new("UISizeConstraint"); limit.MaxSize=Vector2.new(470,45); limit.MinSize=Vector2.new(220,45); limit.Parent=toast
toast.BackgroundColor3=Color3.fromRGB(17,27,34); toast.BackgroundTransparency=1; toast.BorderSizePixel=0; toast.Visible=false; toast.Parent=gui; corner(toast,12)
local msg=text(toast,13,0,440,45,13,Color3.fromRGB(237,247,247),true); msg.Size=UDim2.new(1,-26,1,0); msg.TextWrapped=true; msg.TextTransparency=1
local serial=0
local function show(s)
 if not s or s=="" then return end
 serial+=1; local id=serial
 toast.Visible=true; toast.BackgroundTransparency=1; msg.Text=s; msg.TextTransparency=1
 Tween:Create(toast,TweenInfo.new(.18),{BackgroundTransparency=.08}):Play()
 Tween:Create(msg,TweenInfo.new(.18),{TextTransparency=0}):Play()
 task.delay(3.8,function()
  if serial~=id then return end
  Tween:Create(toast,TweenInfo.new(.25),{BackgroundTransparency=1}):Play()
  Tween:Create(msg,TweenInfo.new(.25),{TextTransparency=1}):Play()
  task.delay(.3,function() if serial==id then toast.Visible=false end end)
 end)
end
p:GetAttributeChangedSignal("NoticeSerial"):Connect(function() show(p:GetAttribute("PhoneNotice")) end)
p:GetAttributeChangedSignal("CurrentInterior"):Connect(refresh)
p:GetAttributeChangedSignal("Followers"):Connect(refresh)
p:GetAttributeChangedSignal("Cash"):Connect(refresh)
p:GetAttributeChangedSignal("Battery"):Connect(refresh)
p:GetAttributeChangedSignal("Charging"):Connect(refresh)
refresh()
