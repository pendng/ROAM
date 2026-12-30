local Players=game:GetService("Players")
local prompts=game:GetService("ProximityPromptService")
local p=Players.LocalPlayer
local gui=Instance.new("ScreenGui"); gui.Name="RoamFieldGuide"; gui.ResetOnSpawn=false; gui.DisplayOrder=40; gui.Parent=p:WaitForChild("PlayerGui")
local panel=Instance.new("Frame"); panel.AnchorPoint=Vector2.new(.5,.5); panel.Position=UDim2.fromScale(.5,.5); panel.Size=UDim2.fromOffset(340,371)
panel.BackgroundColor3=Color3.fromRGB(18,28,35); panel.BorderSizePixel=0; panel.Visible=false; panel.Parent=gui
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,18); corner.Parent=panel
local scale=Instance.new("UIScale"); scale.Parent=panel
local function resize() local s=gui.AbsoluteSize; if s.Y>0 then scale.Scale=math.min(1,s.X/352,s.Y/385) end end
resize(); gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
local function text(s,x,y,w,h,n,c,bold)
 local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.Position=UDim2.fromOffset(x,y); l.Size=UDim2.fromOffset(w,h)
 l.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium; l.TextSize=n; l.TextColor3=c; l.Text=s
 l.TextWrapped=true; l.TextXAlignment=Enum.TextXAlignment.Left; l.Parent=panel
end
local mint=Color3.fromRGB(86,232,197); local white=Color3.fromRGB(225,237,238)
text("ROAM  /  FIELD GUIDE",18,12,270,29,16,mint,true)
for i,s in ipairs({"Find a forgotten place and tell its story. Equip the phone. M opens Home or puts it away.",
 "In Spots, choose Maple Road Duplex. Start GPS and follow the arrows. Hold E at the entrance.",
 "Hold Ctrl to interact. Release to look around. In Camera, press Q at two PHOTO markers. On touch, drag outside the phone.",
 "Tap Home, then Gallery. Choose the draft and publish. Followers unlock spots. Cash upgrades your gear.",
 "Hold E to leave. GPS TO STUDIO leads to your charger. Find bonus photo clues in Gallery → Notes."}) do
 text("0"..i,18,48+(i-1)*54,30,48,12,mint,true)
 text(s,54,48+(i-1)*54,268,48,12,white,false)
end
local close=Instance.new("TextButton"); close.Position=UDim2.fromOffset(291,12); close.Size=UDim2.fromOffset(35,30)
close.Text="×"; close.TextSize=20; close.Font=Enum.Font.GothamBold; close.TextColor3=white; close.BackgroundColor3=Color3.fromRGB(43,58,65); close.Modal=true; close.Parent=panel
local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=close
close.Activated:Connect(function() panel.Visible=false;game.ReplicatedStorage.RoamRemotes.PhoneAction:FireServer("Guide","dismiss") end)
local fx=close:Clone()
fx.Name="Effects"; fx.Modal=false; fx.Size=UDim2.fromOffset(304,36);fx.Position=UDim2.fromOffset(18,321);fx.TextSize=13;fx.TextColor3=mint;fx.Parent=panel
local function refresh()
 fx.Text=p:GetAttribute("ReducedEffects") and "Visual effects   /   Reduced" or "Visual effects   /   Full"
end
fx.Activated:Connect(function() p:SetAttribute("ReducedEffects",not p:GetAttribute("ReducedEffects"));refresh() end)
refresh()
local guide=Instance.new("TextButton"); guide.AnchorPoint=Vector2.new(1,0); guide.Position=UDim2.new(.98,0,.115,0); guide.Size=UDim2.fromOffset(80,28)
guide.BackgroundColor3=Color3.fromRGB(27,43,48); guide.TextColor3=mint; guide.Font=Enum.Font.GothamBold; guide.TextSize=11; guide.Text="GUIDE"; guide.Parent=gui
local gc=Instance.new("UICorner"); gc.CornerRadius=UDim.new(0,8); gc.Parent=guide
local function layer()
 gui.DisplayOrder=panel.Visible and 40 or 18
end
panel:GetPropertyChangedSignal("Visible"):Connect(layer)
layer()
guide.Activated:Connect(function() panel.Visible=true end)
if p:GetAttribute("TutorialSeen")==nil then p:GetAttributeChangedSignal("TutorialSeen"):Wait() end
panel.Visible=p:GetAttribute("TutorialSeen")~=true
