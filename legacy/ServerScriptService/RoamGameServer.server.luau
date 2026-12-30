local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local world = Workspace:WaitForChild("RoamWorld")
local spotFolder = world:WaitForChild("Spots")
local remoteFolder = ReplicatedStorage:FindFirstChild("RoamRemotes")
if not remoteFolder then
	remoteFolder = Instance.new("Folder")
	remoteFolder.Name = "RoamRemotes"
	remoteFolder.Parent = ReplicatedStorage
end

local phoneAction = remoteFolder:FindFirstChild("PhoneAction")
if not phoneAction then
	phoneAction = Instance.new("RemoteEvent")
	phoneAction.Name = "PhoneAction"
	phoneAction.Parent = remoteFolder
end

local pendingCheckIn = {}
local postedSpots = {}
local lastActionAt = {}

local function getStat(player, statName)
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"
		leaderstats.Parent = player
	end

	local stat = leaderstats:FindFirstChild(statName)
	if not stat then
		stat = Instance.new("IntValue")
		stat.Name = statName
		stat.Value = 0
		stat.Parent = leaderstats
	end
	return stat
end

local function setupPlayer(player)
	local followers = getStat(player, "Followers")
	local cash = getStat(player, "Cash")
	player:SetAttribute("Followers", followers.Value)
	player:SetAttribute("Cash", cash.Value)
	player:SetAttribute("CurrentCheckIn", "")
	player:SetAttribute("LastPost", "No field posts yet.")
	player:SetAttribute("PostCount", 0)
	player:SetAttribute("PhoneNotice", "Walk to Maple Row Duplex, then check in with your ROAM phone.")
	pendingCheckIn[player.UserId] = nil
	postedSpots[player.UserId] = {}
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
	pendingCheckIn[player.UserId] = nil
	postedSpots[player.UserId] = nil
	lastActionAt[player.UserId] = nil
end)
for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end

local function getEquippedPhone(player)
	local character = player.Character
	return character and character:FindFirstChild("RoamPhone")
end

local function getRoot(player)
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function getSpot(spotId)
	if typeof(spotId) ~= "string" or #spotId > 32 then
		return nil
	end
	local spot = spotFolder:FindFirstChild(spotId)
	if spot and spot:IsA("Model") then
		return spot
	end
	return nil
end

local function setNotice(player, message)
	player:SetAttribute("PhoneNotice", message)
end

phoneAction.OnServerEvent:Connect(function(player, actionName, spotId)
	if typeof(actionName) ~= "string" or typeof(spotId) ~= "string" then
		return
	end
	if actionName ~= "CheckIn" and actionName ~= "Post" then
		return
	end

	local now = os.clock()
	local lastAt = lastActionAt[player.UserId] or 0
	if now - lastAt < 0.2 then
		return
	end
	lastActionAt[player.UserId] = now

	if not getEquippedPhone(player) then
		setNotice(player, "Equip your ROAM phone to use the app.")
		return
	end

	local spot = getSpot(spotId)
	if not spot then
		setNotice(player, "That location is not in the field guide.")
		return
	end

	local requiredFollowers = spot:GetAttribute("RequiredFollowers") or 0
	local rewardFollowers = spot:GetAttribute("RewardFollowers") or 0
	local rewardCash = spot:GetAttribute("RewardCash") or 0
	local displayName = spot:GetAttribute("DisplayName") or spot.Name
	local followers = getStat(player, "Followers")
	local cash = getStat(player, "Cash")
	local alreadyPosted = postedSpots[player.UserId] and postedSpots[player.UserId][spotId]

	if followers.Value < requiredFollowers then
		setNotice(player, string.format("Locked: reach %d followers to unlock this spot.", requiredFollowers))
		return
	end

	if actionName == "CheckIn" then
		if alreadyPosted then
			setNotice(player, "You already posted this location. Find another spot.")
			return
		end

		local anchor = spot:FindFirstChild("Anchor")
		local root = getRoot(player)
		if not anchor or not root then
			setNotice(player, "The spot could not be verified. Try again.")
			return
		end
		if (root.Position - anchor.Position).Magnitude > 38 then
			setNotice(player, "Get closer to the location before checking in.")
			return
		end

		pendingCheckIn[player.UserId] = spotId
		player:SetAttribute("CurrentCheckIn", spotId)
		setNotice(player, string.format("%s verified. Post your field photo.", displayName))
		return
	end

	if pendingCheckIn[player.UserId] ~= spotId then
		setNotice(player, "Check in at this location before posting.")
		return
	end
	if alreadyPosted then
		setNotice(player, "You already posted this location. Find another spot.")
		return
	end

	postedSpots[player.UserId][spotId] = true
	followers.Value += rewardFollowers
	cash.Value += rewardCash
	player:SetAttribute("Followers", followers.Value)
	player:SetAttribute("Cash", cash.Value)
	player:SetAttribute("LastPost", displayName)
	player:SetAttribute("PostCount", (player:GetAttribute("PostCount") or 0) + 1)
	player:SetAttribute("Posted_" .. spotId, true)
	player:SetAttribute("CurrentCheckIn", "")
	pendingCheckIn[player.UserId] = nil
	setNotice(player, string.format("Posted: %s  •  +%d followers  •  +$%d", displayName, rewardFollowers, rewardCash))
end)
