local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local prompts=game:GetService("ProximityPromptService")
local p=Players.LocalPlayer
local remote=RS:WaitForChild("RoamRemotes"):WaitForChild("RestRequest")
local gui=Instance.new("ScreenGui"); gui.Name="RoamRestMenu"; gui.ResetOnSpawn=false; gui.DisplayOrder=55; gui.Parent=p:WaitForChild("PlayerGui")
local panel=Instance.new("Frame"); panel.AnchorPoint=Vector2.new(.5,.5); panel.Position=UDim2.fromScale(.5,.5); panel.Size=UDim2.fromOffset(330,185)
panel.BackgroundColor3=Color3.fromRGB(20,31,37); panel.BorderSizePixel=0; panel.Visible=false; panel.Parent=gui
local function round(v,n) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,n); c.Parent=v end
round(panel,16)
local scale=Instance.new("UIScale"); scale.Parent=panel
local function resize() local cam=workspace.CurrentCamera; if cam then scale.Scale=math.min(1,cam.ViewportSize.X/360,cam.ViewportSize.Y/220) end end
resize(); if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
local function txt(s,x,y,w,h,n,c)
 local t=Instance.new("TextLabel"); t.BackgroundTransparency=1; t.Position=UDim2.fromOffset(x,y); t.Size=UDim2.fromOffset(w,h)
 t.Text=s; t.TextColor3=c; t.Font=Enum.Font.GothamBold; t.TextSize=n; t.TextXAlignment=Enum.TextXAlignment.Left; t.Parent=panel; return t
end
local mint=Color3.fromRGB(87,227,194); local white=Color3.fromRGB(232,242,240)
txt("REST  /  TIME CONTROL",16,10,260,28,16,mint)
txt("Choose when to wake up.",16,42,294,27,12,white)
local function btn(s,x,y,w,h,c,fn)
 local b=Instance.new("TextButton"); b.Position=UDim2.fromOffset(x,y); b.Size=UDim2.fromOffset(w,h); b.BackgroundColor3=c
 b.TextColor3=white; b.Text=s; b.Font=Enum.Font.GothamBold; b.TextSize=13; b.Modal=true; b.Parent=panel; round(b,9)
 b.Activated:Connect(fn); return b
end
btn("SLEEP UNTIL DAY",14,82,146,43,Color3.fromRGB(139,91,47),function() remote:FireServer(true); panel.Visible=false end)
btn("SLEEP UNTIL NIGHT",170,82,146,43,Color3.fromRGB(54,78,113),function() remote:FireServer(false); panel.Visible=false end)
btn("CLOSE",111,137,108,32,Color3.fromRGB(44,58,64),function() panel.Visible=false end)
prompts.PromptTriggered:Connect(function(q,who)
 if q.Name=="RestPrompt" and (not who or who==p) then panel.Visible=true end
end)
p:GetAttributeChangedSignal("CurrentInterior"):Connect(function() if p:GetAttribute("CurrentInterior")~="home" then panel.Visible=false end end)
