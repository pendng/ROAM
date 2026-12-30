local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local tool = script.Parent
local phoneAction = ReplicatedStorage:WaitForChild("RoamRemotes"):WaitForChild("PhoneAction")
local UserInputService = game:GetService("UserInputService")
local inputContext = ReplicatedStorage:WaitForChild("RoamInputs"):WaitForChild("PhoneContext")
local togglePhone = inputContext:WaitForChild("TogglePhone")

local spots = {
	{
		id = "maple",
		name = "Maple Row Duplex",
		tier = 1,
		requiredFollowers = 0,
		rewardFollowers = 60,
		rewardCash = 35,
		description = "A quiet starter spot on the edge of town.",
	},
	{
		id = "arcade",
		name = "Pixel Pier Arcade",
		tier = 2,
		requiredFollowers = 50,
		rewardFollowers = 125,
		rewardCash = 90,
		description = "A shuttered arcade with a bright old sign.",
	},
	{
		id = "railyard",
		name = "Northline Rail Depot",
		tier = 3,
		requiredFollowers = 175,
		rewardFollowers = 260,
		rewardCash = 180,
		description = "High risk: security patrols the depot.",
	},
}

local colors = {
	ink = Color3.fromRGB(11, 17, 23),
	panel = Color3.fromRGB(19, 28, 36),
	panel2 = Color3.fromRGB(28, 40, 48),
	teal = Color3.fromRGB(47, 223, 207),
	white = Color3.fromRGB(238, 246, 249),
	muted = Color3.fromRGB(154, 171, 180),
	amber = Color3.fromRGB(255, 181, 77),
	red = Color3.fromRGB(255, 86, 108),
}

local gui
local root
local statsLabel
local noticeLabel
local body
local actionButton
local exploreTab
local feedTab
local selectedId = "maple"
local currentPage = "Explore"
local equipped = false
local phoneOpen = false
local openButton
local savedMouseBehavior
local savedMouseIconEnabled

local function setPhoneOpen(open)
	phoneOpen = equipped and open
	if root then
		root.Visible = phoneOpen
	end
	if openButton then
		openButton.Visible = not phoneOpen
	end
	if phoneOpen then
		UserInputService.MouseIconEnabled = true
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	elseif equipped then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		UserInputService.MouseIconEnabled = false
	end
end

local function getSpot(id)
	for _, spot in ipairs(spots) do
		if spot.id == id then
			return spot
		end
	end
	return spots[1]
end

local function addCorner(target, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = target
end

local function makeLabel(parent, text, size, position, textSize, color, font)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = size
	label.Position = position
	label.Font = font or Enum.Font.GothamMedium
	label.Text = text
	label.TextColor3 = color or colors.white
	label.TextSize = textSize or 14
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

local function makeButton(parent, text, size, position, background, textColor)
	local button = Instance.new("TextButton")
	button.Size = size
	button.Position = position
	button.BackgroundColor3 = background
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Font = Enum.Font.GothamBold
	button.Text = text
	button.TextColor3 = textColor or colors.white
	button.TextSize = 13
	button.TextWrapped = true
	button.Parent = parent
	addCorner(button, 10)
	return button
end

local function clearBody()
	for _, child in ipairs(body:GetChildren()) do
		child:Destroy()
	end
end

local function render()
	if not gui or not gui.Parent then
		return
	end

	local followerCount = player:GetAttribute("Followers") or 0
	local cashCount = player:GetAttribute("Cash") or 0
	statsLabel.Text = string.format("%d FOLLOWERS     $%d CASH", followerCount, cashCount)
	noticeLabel.Text = player:GetAttribute("PhoneNotice") or "Walk to a spot and check in."
	exploreTab.BackgroundColor3 = currentPage == "Explore" and colors.teal or colors.panel2
	exploreTab.TextColor3 = currentPage == "Explore" and colors.ink or colors.white
	feedTab.BackgroundColor3 = currentPage == "Feed" and colors.teal or colors.panel2
	feedTab.TextColor3 = currentPage == "Feed" and colors.ink or colors.white
	clearBody()

	if currentPage == "Feed" then
		local postCount = player:GetAttribute("PostCount") or 0
		local lastPost = player:GetAttribute("LastPost") or "No field posts yet."
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -12, 0, 170)
		card.Position = UDim2.fromOffset(6, 8)
		card.BackgroundColor3 = colors.panel2
		card.BorderSizePixel = 0
		card.Parent = body
		addCorner(card, 12)

		local photo = Instance.new("Frame")
		photo.Size = UDim2.new(1, -16, 0, 92)
		photo.Position = UDim2.fromOffset(8, 8)
		photo.BackgroundColor3 = Color3.fromRGB(45, 68, 76)
		photo.BorderSizePixel = 0
		photo.Parent = card
		addCorner(photo, 8)
		local photoLabel = makeLabel(photo, postCount > 0 and "FIELD PHOTO  /  " .. string.upper(lastPost) or "YOUR FIRST FIELD PHOTO GOES HERE", UDim2.new(1, -16, 1, -12), UDim2.fromOffset(8, 6), 14, colors.teal, Enum.Font.GothamBlack)
		photoLabel.TextXAlignment = Enum.TextXAlignment.Center
		local caption = makeLabel(card, postCount > 0 and ("Posted to your ROAM feed\n" .. lastPost) or "No posts yet. Explore Maple Row and check in.", UDim2.new(1, -18, 0, 52), UDim2.fromOffset(9, 108), 13, colors.white)
		caption.TextYAlignment = Enum.TextYAlignment.Top
		makeLabel(body, string.format("POSTS  %d     •     FOLLOWERS  %d", postCount, followerCount), UDim2.new(1, -12, 0, 28), UDim2.fromOffset(6, 188), 12, colors.muted, Enum.Font.GothamBold)

		actionButton.Text = "BACK TO SPOTS"
		actionButton.BackgroundColor3 = colors.teal
		actionButton.TextColor3 = colors.ink
		actionButton.Active = true
		return
	end

	makeLabel(body, "FIELD GUIDE  /  SELECT A LOCATION", UDim2.new(1, -12, 0, 22), UDim2.fromOffset(6, 2), 11, colors.muted, Enum.Font.GothamBold)

	for index, spot in ipairs(spots) do
		local unlocked = followerCount >= spot.requiredFollowers
		local alreadyPosted = player:GetAttribute("Posted_" .. spot.id) == true
		local isSelected = selectedId == spot.id
		local state = alreadyPosted and "POSTED" or (unlocked and "OPEN" or (tostring(spot.requiredFollowers) .. " FOLLOWERS"))
		local row = makeButton(
			body,
			string.format("%s\nTIER %d   •   %s", spot.name, spot.tier, state),
			UDim2.new(1, -12, 0, 52),
			UDim2.fromOffset(6, 27 + (index - 1) * 58),
			isSelected and Color3.fromRGB(36, 72, 76) or colors.panel2,
			colors.white
		)
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.TextSize = 12
		row.Activated:Connect(function()
			selectedId = spot.id
			render()
		end)
	end

	local selected = getSpot(selectedId)
	local unlocked = followerCount >= selected.requiredFollowers
	local alreadyPosted = player:GetAttribute("Posted_" .. selected.id) == true
	local checkedIn = player:GetAttribute("CurrentCheckIn") == selected.id
	local requirement = makeLabel(
		body,
		selected.description,
		UDim2.new(1, -12, 0, 34),
		UDim2.fromOffset(6, 204),
		11,
		unlocked and colors.muted or colors.amber
	)
	requirement.TextYAlignment = Enum.TextYAlignment.Top

	if not unlocked then
		actionButton.Text = string.format("UNLOCK AT %d FOLLOWERS", selected.requiredFollowers)
		actionButton.BackgroundColor3 = colors.panel2
		actionButton.TextColor3 = colors.muted
		actionButton.Active = false
	elseif alreadyPosted then
		actionButton.Text = "ALREADY POSTED"
		actionButton.BackgroundColor3 = colors.panel2
		actionButton.TextColor3 = colors.muted
		actionButton.Active = false
	elseif checkedIn then
		actionButton.Text = string.format("POST PHOTO  •  +%d FOLLOWERS  •  +$%d", selected.rewardFollowers, selected.rewardCash)
		actionButton.BackgroundColor3 = colors.teal
		actionButton.TextColor3 = colors.ink
		actionButton.Active = true
	else
		actionButton.Text = "CHECK IN AT THIS SPOT"
		actionButton.BackgroundColor3 = colors.teal
		actionButton.TextColor3 = colors.ink
		actionButton.Active = true
	end
end

local function createPhoneGui()
	if gui then
		gui:Destroy()
	end

	gui = Instance.new("ScreenGui")
	gui.Name = "RoamPhoneGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20
	gui.Parent = player:WaitForChild("PlayerGui")

	openButton = makeButton(gui, "M / OPEN ROAM", UDim2.fromOffset(166, 40), UDim2.new(1, -188, 1, -62), colors.ink, colors.teal)
	openButton.Activated:Connect(function()
		setPhoneOpen(true)
	end)

	root = Instance.new("Frame")
	root.Name = "PhoneShell"
	root.AnchorPoint = Vector2.new(1, 1)
	root.Position = UDim2.new(1, -22, 1, -22)
	root.Size = UDim2.fromOffset(330, 460)
	root.BackgroundColor3 = colors.ink
	root.BorderSizePixel = 0
	root.Parent = gui
	addCorner(root, 20)
	local shellStroke = Instance.new("UIStroke")
	shellStroke.Color = colors.teal
	shellStroke.Thickness = 2
	shellStroke.Transparency = 0.15
	shellStroke.Parent = root

	local scale = Instance.new("UIScale")
	scale.Parent = root
	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	scale.Scale = math.clamp(math.min(viewport.X / 480, viewport.Y / 690), 0.72, 1)

	local brand = makeLabel(root, "ROAM", UDim2.new(0.54, 0, 0, 30), UDim2.fromOffset(16, 10), 22, colors.teal, Enum.Font.GothamBlack)
	local closeButton = makeButton(root, "M / CLOSE", UDim2.fromOffset(92, 27), UDim2.new(1, -106, 0, 11), colors.panel2, colors.white)
	closeButton.TextSize = 10
	closeButton.Modal = true
	closeButton.Activated:Connect(function()
		setPhoneOpen(false)
	end)

	statsLabel = makeLabel(root, "0 FOLLOWERS     $0 CASH", UDim2.new(1, -32, 0, 24), UDim2.fromOffset(16, 43), 11, colors.white, Enum.Font.GothamBold)

	exploreTab = makeButton(root, "SPOTS", UDim2.new(0.5, -22, 0, 34), UDim2.fromOffset(16, 74), colors.teal, colors.ink)
	feedTab = makeButton(root, "MY FEED", UDim2.new(0.5, -22, 0, 34), UDim2.new(0.5, 6, 0, 74), colors.panel2, colors.white)
	exploreTab.Activated:Connect(function()
		currentPage = "Explore"
		render()
	end)
	feedTab.Activated:Connect(function()
		currentPage = "Feed"
		render()
	end)

	noticeLabel = makeLabel(root, "", UDim2.new(1, -32, 0, 46), UDim2.fromOffset(16, 116), 11, colors.amber, Enum.Font.GothamMedium)
	noticeLabel.TextYAlignment = Enum.TextYAlignment.Center

	body = Instance.new("Frame")
	body.Name = "PhoneContent"
	body.Position = UDim2.fromOffset(12, 166)
	body.Size = UDim2.new(1, -24, 1, -226)
	body.BackgroundColor3 = colors.panel
	body.BorderSizePixel = 0
	body.Parent = root
	addCorner(body, 12)

	actionButton = makeButton(root, "CHECK IN AT THIS SPOT", UDim2.new(1, -24, 0, 44), UDim2.new(0, 12, 1, -52), colors.teal, colors.ink)
	actionButton.TextSize = 11
	actionButton.Activated:Connect(function()
		if currentPage == "Feed" then
			currentPage = "Explore"
			render()
			return
		end

		local selected = getSpot(selectedId)
		local followerCount = player:GetAttribute("Followers") or 0
		if followerCount < selected.requiredFollowers or player:GetAttribute("Posted_" .. selected.id) == true then
			return
		end
		if player:GetAttribute("CurrentCheckIn") == selected.id then
			phoneAction:FireServer("Post", selected.id)
		else
			phoneAction:FireServer("CheckIn", selected.id)
		end
	end)

	render()
end

togglePhone.Pressed:Connect(function()
	if equipped then
		setPhoneOpen(not phoneOpen)
	end
end)

tool.Equipped:Connect(function()
	equipped = true
	savedMouseBehavior = UserInputService.MouseBehavior
	savedMouseIconEnabled = UserInputService.MouseIconEnabled
	inputContext.Enabled = true
	createPhoneGui()
	setPhoneOpen(true)
end)

tool.Unequipped:Connect(function()
	equipped = false
	phoneOpen = false
	inputContext.Enabled = false
	if gui then
		gui:Destroy()
		gui = nil
		root = nil
		openButton = nil
	end
	if savedMouseBehavior then
		UserInputService.MouseBehavior = savedMouseBehavior
	end
	if savedMouseIconEnabled ~= nil then
		UserInputService.MouseIconEnabled = savedMouseIconEnabled
	end
end)

for _, attributeName in ipairs({
	"Followers",
	"Cash",
	"CurrentCheckIn",
	"PhoneNotice",
	"LastPost",
	"PostCount",
	"Posted_maple",
	"Posted_arcade",
	"Posted_railyard",
}) do
	player:GetAttributeChangedSignal(attributeName):Connect(render)
end
