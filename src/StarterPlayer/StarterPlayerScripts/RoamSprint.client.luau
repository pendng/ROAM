local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local p=Players.LocalPlayer
local action=RS:WaitForChild("RoamInputs"):WaitForChild("SprintContext"):WaitForChild("Sprint")
local remote=RS:WaitForChild("RoamRemotes"):WaitForChild("SprintRequest")
action.Pressed:Connect(function() remote:FireServer(true) end)
action.Released:Connect(function() remote:FireServer(false) end)
UIS.WindowFocusReleased:Connect(function() remote:FireServer(false) end)
local gui=Instance.new("ScreenGui"); gui.Name="RoamSprint"; gui.ResetOnSpawn=false; gui.Parent=p:WaitForChild("PlayerGui")
local function round(v,n) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,n); c.Parent=v end
local card=Instance.new("Frame"); card.AnchorPoint=Vector2.new(0,0); card.Position=UDim2.new(.02,0,.115,92); card.Size=UDim2.fromOffset(160,28)
card.BackgroundColor3=Color3.fromRGB(17,27,34); card.BackgroundTransparency=.12; card.BorderSizePixel=0; card.Parent=gui; round(card,8)
local label=Instance.new("TextLabel"); label.BackgroundTransparency=1; label.Position=UDim2.fromOffset(8,1); label.Size=UDim2.fromOffset(144,14)
label.TextColor3=Color3.fromRGB(167,205,197); label.Font=Enum.Font.GothamBold; label.TextSize=10; label.TextXAlignment=Enum.TextXAlignment.Left; label.Parent=card
local track=Instance.new("Frame"); track.Position=UDim2.fromOffset(8,19); track.Size=UDim2.fromOffset(144,4); track.BackgroundColor3=Color3.fromRGB(50,67,74); track.BorderSizePixel=0; track.Parent=card; round(track,3)
local fill=Instance.new("Frame"); fill.Size=UDim2.fromScale(1,1); fill.BackgroundColor3=Color3.fromRGB(76,236,204); fill.BorderSizePixel=0; fill.Parent=track; round(fill,3)
local function update()
 local n=p:GetAttribute("Stamina") or 100
 label.Text=(p:GetAttribute("Sprinting") and "SPRINT" or "STAMINA").."  /  "..n.."%"
 fill.Size=UDim2.fromScale(n/100,1)
 fill.BackgroundColor3=n<25 and Color3.fromRGB(255,181,77) or Color3.fromRGB(76,236,204)
end
p:GetAttributeChangedSignal("Stamina"):Connect(update); p:GetAttributeChangedSignal("Sprinting"):Connect(update); update()
if UIS.TouchEnabled and not UIS.KeyboardEnabled then
 local b=Instance.new("TextButton"); b.Name="SprintTouch"; b.AnchorPoint=Vector2.new(1,1); b.Position=UDim2.new(1,-24,1,-185); b.Size=UDim2.fromOffset(66,66)
 b.BackgroundColor3=Color3.fromRGB(24,46,49); b.BackgroundTransparency=.15; b.TextColor3=Color3.fromRGB(100,239,205)
 b.Text="RUN"; b.Font=Enum.Font.GothamBold; b.TextSize=14; b.Parent=gui; round(b,33)
 local binding=action:WaitForChild("Touch"); binding.UIButton=b
end
