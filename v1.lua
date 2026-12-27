local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetService = game:GetService("AssetService")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	return
end

local COLOR_BG = Color3.fromRGB(6, 6, 8)
local COLOR_PANEL = Color3.fromRGB(11, 11, 14)
local COLOR_ROW = Color3.fromRGB(18, 18, 22)
local COLOR_BORDER = Color3.fromRGB(228, 232, 238)
local COLOR_WALLHOP_ACCENT = Color3.fromRGB(196, 36, 48)
local COLOR_MUTED = Color3.fromRGB(132, 138, 148)
local COLOR_TEXT = Color3.fromRGB(242, 244, 248)
local COLOR_OFF = Color3.fromRGB(30, 30, 36)
local COLOR_ON = Color3.fromRGB(238, 240, 245)
local COLOR_ON_TEXT = Color3.fromRGB(8, 8, 10)
local COLOR_WHITE = Color3.fromRGB(255, 255, 255)
local COLOR_EMOTE_BG = Color3.fromRGB(72, 76, 84)

local ROLE_COLORS = {
	Murderer = Color3.fromRGB(235, 28, 38),
	Sheriff = Color3.fromRGB(28, 126, 255),
	Innocent = Color3.fromRGB(32, 235, 102),
	Dead = Color3.fromRGB(255, 255, 255),
}
local GUN_COLOR = Color3.fromRGB(16, 255, 92)
local COIN_COLOR = Color3.fromRGB(235, 214, 112)
local DEAD_CHAT_COLOR = Color3.fromRGB(175, 182, 194)

local PANEL_WIDTH = 290
local PANEL_HEIGHT = 560
local HEADER_HEIGHT = 44

local MAX_COIN_HIGHLIGHTS = 48
local COIN_MAX_COUNT_DEFAULT = 150
local COIN_MAX_COUNT_MAX = 1000
local COIN_FULL_MAP_RANGE = 10000
local ROLE_SCAN_INTERVAL = 0.2
local COIN_SORT_INTERVAL = 0.25
local GUN_FALLBACK_INTERVAL = 0.75

local WALK_SPEED_MIN = 16
local WALK_SPEED_MAX = 60
local WALK_SPEED_DEFAULT = 16

local JUMP_HEIGHT_MIN = 7.2
local JUMP_HEIGHT_MAX = 60
local JUMP_HEIGHT_DEFAULT = 7.2

local DEFAULT_WALLHOP_POS = { 0.84, 0, 0.74, 0 }
local DEFAULT_WATCHER_POS = { 0.04, 0, 0.16, 0 }

local OriginalLighting = {
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	FogEnd = Lighting.FogEnd,
	GlobalShadows = Lighting.GlobalShadows,
}

local env = (getgenv and getgenv()) or _G
if type(env.UnloadAceEsp) == "function" then
	pcall(env.UnloadAceEsp)
end

local saved = type(env.AceEspSavedState) == "table" and env.AceEspSavedState or {}
local savedPos = type(saved.WallHopBtnPos) == "table" and saved.WallHopBtnPos or DEFAULT_WALLHOP_POS
local savedWatcherPos = type(saved.WatcherBtnPos) == "table" and saved.WatcherBtnPos or DEFAULT_WATCHER_POS
local savedMode = (saved.WallHopMode == "V1" or saved.WallHopMode == "V2") and saved.WallHopMode or "V2"

local savedEmotes = {}
if type(saved.Emotes) == "table" then
	for _, entry in ipairs(saved.Emotes) do
		if type(entry) == "table" and entry.id then
			local pos = type(entry.pos) == "table" and entry.pos or { 0.72, 0, 0.52, 0 }
			table.insert(savedEmotes, {
				id = tostring(entry.id),
				name = tostring(entry.name or ("Emote " .. tostring(entry.id))),
				pos = {
					tonumber(pos[1]) or 0.72,
					tonumber(pos[2]) or 0,
					tonumber(pos[3]) or 0.52,
					tonumber(pos[4]) or 0,
				},
			})
		end
	end
end

local savedToggleKey = Enum.KeyCode.Delete
if type(saved.UiToggleKeyName) == "string" and Enum.KeyCode[saved.UiToggleKeyName] then
	savedToggleKey = Enum.KeyCode[saved.UiToggleKeyName]
end

local State = {
	ActiveTab = (saved.ActiveTab == "ESP" or saved.ActiveTab == "Character" or saved.ActiveTab == "Settings") and saved.ActiveTab or "ESP",
	UiVisible = saved.UiVisible ~= false,
	Minimized = saved.Minimized == true,
	Terminated = false,
	ListeningForToggleKey = false,
	UiToggleKey = savedToggleKey,

	Murderer = saved.Murderer ~= false,
	Sheriff = saved.Sheriff ~= false,
	Innocent = saved.Innocent ~= false,
	Dead = saved.Dead ~= false,
	Chams = saved.Chams ~= false,
	Outlines = saved.Outlines ~= false,
	Names = saved.Names ~= false,
	Lines = saved.Lines == true,
	Box = saved.Box == true,
	Gun = saved.Gun ~= false,
	Coin = saved.Coin ~= false,
	CoinMaxCount = math.clamp(math.round(tonumber(saved.CoinMaxCount) or COIN_MAX_COUNT_DEFAULT), 0, COIN_MAX_COUNT_MAX),
	DeadChat = saved.DeadChat == true,
	GhostEsp = saved.GhostEsp ~= false,

	WallHop = saved.WallHop == true,
	WallHopMode = savedMode,
	WallHopBtnPos = {
		tonumber(savedPos[1]) or DEFAULT_WALLHOP_POS[1],
		tonumber(savedPos[2]) or DEFAULT_WALLHOP_POS[2],
		tonumber(savedPos[3]) or DEFAULT_WALLHOP_POS[3],
		tonumber(savedPos[4]) or DEFAULT_WALLHOP_POS[4],
	},
	WatcherBtnPos = {
		tonumber(savedWatcherPos[1]) or DEFAULT_WATCHER_POS[1],
		tonumber(savedWatcherPos[2]) or DEFAULT_WATCHER_POS[2],
		tonumber(savedWatcherPos[3]) or DEFAULT_WATCHER_POS[3],
		tonumber(savedWatcherPos[4]) or DEFAULT_WATCHER_POS[4],
	},
	WalkSpeedEnabled = saved.WalkSpeedEnabled == true,
	WalkSpeed = math.clamp(tonumber(saved.WalkSpeed) or WALK_SPEED_DEFAULT, WALK_SPEED_MIN, WALK_SPEED_MAX),
	JumpHeightEnabled = saved.JumpHeightEnabled == true,
	JumpHeight = math.clamp(tonumber(saved.JumpHeight) or JUMP_HEIGHT_DEFAULT, JUMP_HEIGHT_MIN, JUMP_HEIGHT_MAX),

	FullBright = saved.FullBright == true,
	NightMode = saved.NightMode == false and false or (saved.NightMode == true),
	UiTransparency = math.clamp(tonumber(saved.UiTransparency) or 0.0, 0, 0.7),

	Emotes = savedEmotes,
}

local function persistState()
	local emotesCopy = {}
	for _, e in ipairs(State.Emotes) do
		table.insert(emotesCopy, {
			id = e.id,
			name = e.name,
			pos = { e.pos[1], e.pos[2], e.pos[3], e.pos[4] },
		})
	end
	env.AceEspSavedState = {
		ActiveTab = State.ActiveTab,
		UiVisible = State.UiVisible,
		Minimized = State.Minimized,
		UiToggleKeyName = State.UiToggleKey.Name,
		Murderer = State.Murderer,
		Sheriff = State.Sheriff,
		Innocent = State.Innocent,
		Dead = State.Dead,
		Chams = State.Chams,
		Outlines = State.Outlines,
		Names = State.Names,
		Lines = State.Lines,
		Box = State.Box,
		Gun = State.Gun,
		Coin = State.Coin,
		CoinMaxCount = State.CoinMaxCount,
		DeadChat = State.DeadChat,
		GhostEsp = State.GhostEsp,
		WallHop = State.WallHop,
		WallHopMode = State.WallHopMode,
		WallHopBtnPos = { State.WallHopBtnPos[1], State.WallHopBtnPos[2], State.WallHopBtnPos[3], State.WallHopBtnPos[4] },
		WatcherBtnPos = { State.WatcherBtnPos[1], State.WatcherBtnPos[2], State.WatcherBtnPos[3], State.WatcherBtnPos[4] },
		WalkSpeedEnabled = State.WalkSpeedEnabled,
		WalkSpeed = State.WalkSpeed,
		JumpHeightEnabled = State.JumpHeightEnabled,
		JumpHeight = State.JumpHeight,
		FullBright = State.FullBright,
		NightMode = State.NightMode,
		UiTransparency = State.UiTransparency,
		Emotes = emotesCopy,
	}
end

local function getGuiParent()
	local ok, pg = pcall(function()
		return LocalPlayer:WaitForChild("PlayerGui", 10)
	end)
	if ok and pg then
		return pg
	end
	if gethui then
		local okH, hui = pcall(gethui)
		if okH and hui then
			return hui
		end
	end
	local okC, cg = pcall(function()
		return game:GetService("CoreGui")
	end)
	return okC and cg or nil
end

local guiParent = getGuiParent()
if not guiParent then
	return
end

local Connections = {}
local PlayerConnections = {}
local PlayerVisuals = {}
local CoinParts = {}
local CoinPool = {}
local GunCandidates = {}
local SeenLegacyMessages = {}
local VisualFolder = nil
local OverlayGui = nil
local GunBillboard = nil
local GunHighlight = nil
local GunSelectionBox = nil
local ToggleButtons = {}
local TabPages = {}
local TabButtons = {}
local WallHopModeBtnRef = nil
local ToggleKeyBtnRef = nil
local WalkSpeedUI = nil
local JumpHeightUI = nil
local TransparencyUI = nil
local EmoteListFrame = nil
local EmoteFloatingButtons = {}
local EmoteListRows = {}
local ActiveEmoteTrack = nil
local FloatingWallHopBtn = nil
local FloatingWallHopStroke = nil
local FloatingWatcherBtn = nil
local WatcherEyeRuntime = nil
local ScreenGuiRef = nil
local panelRef = nil
local headerRef = nil
local minBtnRef = nil
local closeBtnRef = nil
local rescanScheduled = false
local healingContainers = false
local terminateAll = nil
local ActiveDrags = {}

local function trackConn(conn)
	if conn then
		table.insert(Connections, conn)
	end
	return conn
end

local function addCorner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 6)
	c.Parent = inst
	return c
end

local function addStroke(inst, thickness, transparency, color)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.Color = color or COLOR_BORDER
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function getInsetMouse()
	local m = UserInputService:GetMouseLocation()
	local inset = Vector2.zero
	if ScreenGuiRef and not ScreenGuiRef.IgnoreGuiInset then
		local ok, topLeft = pcall(function()
			return GuiService:GetGuiInset()
		end)
		if ok and typeof(topLeft) == "Vector2" then
			inset = topLeft
		end
	end
	return m - inset
end

local function attachDrag(id, handle, target, opts)
	opts = opts or {}
	local dragThreshold = opts.threshold or 4
	local state = {
		target = target,
		threshold = dragThreshold,
		active = false,
		moved = false,
		startMouse = Vector2.zero,
		startPos = target.Position,
		onPress = opts.onPress,
		onMoveStart = opts.onMoveStart,
		onRelease = opts.onRelease,
	}
	ActiveDrags[id] = state

	local function beginDrag(input)
		if State.Terminated then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			state.active = true
			state.moved = false
			state.startMouse = getInsetMouse()
			state.startPos = target.Position
			if state.onPress then
				state.onPress(state)
			end
		end
	end

	trackConn(handle.InputBegan:Connect(beginDrag))
	for _, desc in ipairs(handle:GetDescendants()) do
		if desc:IsA("GuiObject") and desc ~= minBtnRef and desc ~= closeBtnRef then
			trackConn(desc.InputBegan:Connect(beginDrag))
		end
	end

	trackConn(UserInputService.InputEnded:Connect(function(input)
		if not state.active then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			state.active = false
			if state.onRelease then
				state.onRelease(state)
			end
		end
	end))
end

local function stepDrags()
	for id, state in pairs(ActiveDrags) do
		if state.active then
			local target = state.target
			if target and target.Parent then
				local mouseLoc = getInsetMouse()
				local delta = mouseLoc - state.startMouse
				if delta.Magnitude > state.threshold then
					if not state.moved then
						state.moved = true
						if state.onMoveStart then
							state.onMoveStart(state)
						end
					end
					target.Position = UDim2.new(
						state.startPos.X.Scale,
						state.startPos.X.Offset + delta.X,
						state.startPos.Y.Scale,
						state.startPos.Y.Offset + delta.Y
					)
				end
			else
				state.active = false
				ActiveDrags[id] = nil
			end
		end
	end
end

local function applyLighting()
	if State.Terminated then
		Lighting.Ambient = OriginalLighting.Ambient
		Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
		Lighting.Brightness = OriginalLighting.Brightness
		Lighting.ClockTime = OriginalLighting.ClockTime
		Lighting.FogEnd = OriginalLighting.FogEnd
		Lighting.GlobalShadows = OriginalLighting.GlobalShadows
		return
	end
	if State.FullBright then
		Lighting.Ambient = Color3.fromRGB(220, 220, 220)
		Lighting.OutdoorAmbient = Color3.fromRGB(220, 220, 220)
		Lighting.Brightness = 3
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
		if not State.NightMode then
			Lighting.ClockTime = 14
		end
	elseif State.NightMode then
		Lighting.Ambient = Color3.fromRGB(24, 28, 44)
		Lighting.OutdoorAmbient = Color3.fromRGB(18, 22, 36)
		Lighting.Brightness = 0.55
		Lighting.ClockTime = 0
		Lighting.GlobalShadows = true
	else
		Lighting.Ambient = OriginalLighting.Ambient
		Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
		Lighting.Brightness = OriginalLighting.Brightness
		Lighting.ClockTime = OriginalLighting.ClockTime
		Lighting.FogEnd = OriginalLighting.FogEnd
		Lighting.GlobalShadows = OriginalLighting.GlobalShadows
	end
end

local function isPlayerDead(player)
	if not player then
		return false
	end
	local char = player.Character
	if not char or not char.Parent then
		return true
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return not hum or hum.Health <= 0
end

local function hookChatListeners()
	local hookedChannels = {}
	local function bindChannel(channel)
		if not channel or not channel:IsA("TextChannel") or hookedChannels[channel] then
			return
		end
		hookedChannels[channel] = true
		trackConn(channel.MessageReceived:Connect(function(textChatMessage)
			if State.Terminated or not State.DeadChat or not textChatMessage then
				return
			end
			local source = textChatMessage.TextSource
			local sender = source and Players:GetPlayerByUserId(source.UserId)
			local chName = channel.Name:lower()
			local isDeadChannel = chName:find("dead") or chName:find("spec") or chName:find("ghost")
			if (sender and isPlayerDead(sender)) or isDeadChannel then
				local who = sender and sender.DisplayName or "Unknown"
				local key = tostring(textChatMessage.MessageId or "") .. "|" .. who .. "|" .. tostring(textChatMessage.Text or "")
				if not SeenLegacyMessages[key] then
					SeenLegacyMessages[key] = true
					print("[THE WATCHER][DEAD CHAT][" .. channel.Name .. "] " .. who .. ": " .. tostring(textChatMessage.Text))
				end
			end
		end))
	end

	pcall(function()
		for _, desc in ipairs(TextChatService:GetDescendants()) do
			bindChannel(desc)
		end
		trackConn(TextChatService.DescendantAdded:Connect(function(desc)
			if not State.Terminated then
				bindChannel(desc)
			end
		end))
	end)

	task.spawn(function()
		local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
		local onMsg = events and events:FindFirstChild("OnMessageDoneFiltering")
		if onMsg and onMsg:IsA("RemoteEvent") then
			trackConn(onMsg.OnClientEvent:Connect(function(data)
				if State.Terminated or not State.DeadChat or type(data) ~= "table" then
					return
				end
				local speaker = tostring(data.FromSpeaker or "")
				local msg = tostring(data.Message or "")
				local plr = Players:FindFirstChild(speaker)
				if plr and isPlayerDead(plr) and msg ~= "" then
					local key = speaker .. "|" .. msg .. "|" .. tostring(data.ID or "")
					if not SeenLegacyMessages[key] then
						SeenLegacyMessages[key] = true
						print("[THE WATCHER][DEAD CHAT] " .. plr.DisplayName .. ": " .. msg)
					end
				end
			end))
		end
	end)
end

local function containerHasTool(container, matcher)
	if not container then
		return false
	end
	for _, item in ipairs(container:GetChildren()) do
		if item:IsA("Tool") and matcher(item.Name:lower()) then
			return true
		end
	end
	return false
end

local function playerHasKnife(player)
	local char = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")
	local m = function(n)
		return n:find("knife") or n:find("blade") or n:find("murd")
	end
	return containerHasTool(char, m) or containerHasTool(backpack, m)
end

local function playerHasGun(player)
	local char = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")
	local m = function(n)
		return n:find("gun") or n:find("revolver") or n:find("pistol") or n:find("sher")
	end
	return containerHasTool(char, m) or containerHasTool(backpack, m)
end

local function isCharacterGhosted(char)
	if not char then
		return false
	end
	local total = 0
	local ghostParts = 0
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			total += 1
			if part.LocalTransparencyModifier >= 0.7 or part.Transparency >= 0.78 then
				ghostParts += 1
			end
		end
	end
	return total > 0 and (ghostParts / total) >= 0.55
end

local function getPlayerRole(player)
	if isPlayerDead(player) then
		return "Dead", false
	end
	if playerHasKnife(player) then
		return "Murderer", false
	end
	if playerHasGun(player) then
		return "Sheriff", false
	end

	local attr = player:GetAttribute("Role")
	if type(attr) == "string" then
		local low = attr:lower()
		if low:find("murd") then
			return "Murderer", false
		elseif low:find("sher") or low:find("hero") then
			return "Sheriff", true
		end
	end

	if player.Team then
		local t = player.Team.Name:lower()
		if t:find("murd") then
			return "Murderer", false
		elseif t:find("sher") or t:find("hero") then
			return "Sheriff", true
		end
	end

	return "Innocent", false
end

local function countKnifeHolders()
	local count = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and not isPlayerDead(plr) and playerHasKnife(plr) then
			count += 1
		end
	end
	return count
end

local WallHop = {
	Enabled = false,
	HoldingButton = false,
	RayDistance = 3.8,
	HopPower = 58,
	PushSpeed = 14,
	FlickAngleDeg = 76,
	FlickTurnTime = 0.11,
	FlickHoldTime = 0.16,
	Cooldown = 0.18,
	LastHop = 0,
	FlickToken = 0,
	ActiveFlick = nil,
	Conn = nil,
}

local function getWallNormal(rootPart)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { LocalPlayer.Character }
	local dirs = {
		rootPart.CFrame.LookVector,
		rootPart.CFrame.RightVector,
		-rootPart.CFrame.RightVector,
		(rootPart.CFrame.LookVector + rootPart.CFrame.RightVector).Unit,
		(rootPart.CFrame.LookVector - rootPart.CFrame.RightVector).Unit,
	}
	for _, dir in ipairs(dirs) do
		local hit = Workspace:Raycast(rootPart.Position, dir * WallHop.RayDistance, params)
		if hit and hit.Normal.Y < 0.35 then
			return hit.Normal
		end
	end
	return nil
end

local function computeFlickTargetYaw(rootPart, wallNormal)
	local _, startYaw, _ = rootPart.CFrame:ToEulerAnglesYXZ()
	if not wallNormal then
		return startYaw + math.rad(WallHop.FlickAngleDeg), -rootPart.CFrame.LookVector
	end
	local away = Vector3.new(wallNormal.X, 0, wallNormal.Z)
	if away.Magnitude < 0.01 then
		away = -Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z)
	end
	away = away.Unit
	local lookFlat = Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z)
	local sign = 1
	if lookFlat.Magnitude > 0.01 then
		sign = (away:Cross(lookFlat.Unit).Y >= 0) and 1 or -1
	end
	local targetCF = CFrame.lookAt(Vector3.zero, away) * CFrame.Angles(0, math.rad(WallHop.FlickAngleDeg * sign), 0)
	local _, targetY, _ = targetCF:ToEulerAnglesYXZ()
	return targetY, away
end

local function stepWallHopFlick(dt)
	local flick = WallHop.ActiveFlick
	if not flick then
		return
	end
	if State.Terminated or flick.Token ~= WallHop.FlickToken then
		WallHop.ActiveFlick = nil
		return
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root or hum.Health <= 0 then
		WallHop.ActiveFlick = nil
		return
	end
	flick.Elapsed += dt
	local turnAlpha = math.clamp(flick.Elapsed / math.max(WallHop.FlickTurnTime, 0.01), 0, 1)
	local eased = 1 - ((1 - turnAlpha) ^ 3)
	local deltaYaw = ((flick.TargetYaw - flick.StartYaw + math.pi) % (math.pi * 2)) - math.pi
	root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, flick.StartYaw + deltaYaw * eased, 0)
	if flick.Elapsed >= WallHop.FlickHoldTime then
		hum.AutoRotate = flick.PrevAutoRotate
		WallHop.ActiveFlick = nil
	end
end

local function triggerFlickAnimation(hum, root, normal)
	WallHop.FlickToken += 1
	local token = WallHop.FlickToken
	local _, startYaw, _ = root.CFrame:ToEulerAnglesYXZ()
	local targetYaw, away = computeFlickTargetYaw(root, normal)
	local prevAutoRotate = hum.AutoRotate
	hum.AutoRotate = false
	WallHop.ActiveFlick = {
		Token = token,
		StartYaw = startYaw,
		TargetYaw = targetYaw,
		Elapsed = 0,
		PrevAutoRotate = prevAutoRotate,
	}
	local flickDir = (CFrame.Angles(0, targetYaw, 0)).LookVector
	local pushDir = normal and away or flickDir
	local launchDir = pushDir * 0.75 + flickDir * 0.25
	if launchDir.Magnitude > 0.01 then
		launchDir = launchDir.Unit
	end
	root.AssemblyLinearVelocity = Vector3.new(
		launchDir.X * WallHop.PushSpeed,
		math.max(root.AssemblyLinearVelocity.Y, WallHop.HopPower),
		launchDir.Z * WallHop.PushSpeed
	)
	hum:ChangeState(Enum.HumanoidStateType.Jumping)
end

local function performWallHop(allowAirFallback)
	if State.Terminated then
		return false
	end
	local now = os.clock()
	if (now - WallHop.LastHop) < WallHop.Cooldown then
		return false
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root or hum.Health <= 0 then
		return false
	end
	local state = hum:GetState()
	if state == Enum.HumanoidStateType.Seated or state == Enum.HumanoidStateType.Dead then
		return false
	end
	local normal = getWallNormal(root)
	if not normal and not allowAirFallback then
		return false
	end
	WallHop.LastHop = now
	triggerFlickAnimation(hum, root, normal)
	return true
end

local function setWallHopEnabled(enabled)
	WallHop.Enabled = enabled == true
	if not WallHop.Enabled then
		WallHop.HoldingButton = false
		WallHop.FlickToken += 1
		if WallHop.ActiveFlick then
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Parent then
				hum.AutoRotate = WallHop.ActiveFlick.PrevAutoRotate
			end
			WallHop.ActiveFlick = nil
		end
	end
	if WallHop.Enabled and not WallHop.Conn then
		WallHop.Conn = trackConn(UserInputService.JumpRequest:Connect(function()
			if not WallHop.Enabled or State.Terminated then
				return
			end
			performWallHop(State.WallHopMode == "V1")
		end))
	elseif not WallHop.Enabled and WallHop.Conn then
		if WallHop.Conn.Connected then
			pcall(function()
				WallHop.Conn:Disconnect()
			end)
		end
		WallHop.Conn = nil
	end
end

local function syncCharacterStats(forceRestore)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	if forceRestore or State.Terminated then
		hum.WalkSpeed = WALK_SPEED_DEFAULT
		hum.JumpHeight = JUMP_HEIGHT_DEFAULT
		return
	end
	local targetSpeed = State.WalkSpeedEnabled and State.WalkSpeed or WALK_SPEED_DEFAULT
	if hum.WalkSpeed ~= targetSpeed then
		hum.WalkSpeed = targetSpeed
	end
	local targetJump = State.JumpHeightEnabled and State.JumpHeight or JUMP_HEIGHT_DEFAULT
	if hum.JumpHeight ~= targetJump then
		hum.JumpHeight = targetJump
	end
end

local function resolveEmoteName(assetIdStr)
	local idNum = tonumber(assetIdStr)
	if not idNum then
		return "Emote " .. tostring(assetIdStr)
	end
	local name = "Emote " .. tostring(idNum)
	pcall(function()
		local info = MarketplaceService:GetProductInfo(idNum)
		if info and type(info.Name) == "string" and info.Name ~= "" then
			name = info.Name
		end
	end)
	return name
end

local function playEmoteById(assetIdStr)
	local clean = tostring(assetIdStr or ""):match("%d+")
	if not clean then
		return
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end
	if ActiveEmoteTrack then
		pcall(function()
			ActiveEmoteTrack:Stop(0.1)
			ActiveEmoteTrack:Destroy()
		end)
		ActiveEmoteTrack = nil
	end
	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://" .. clean
	local ok, track = pcall(function()
		return animator:LoadAnimation(anim)
	end)
	if ok and track then
		track.Priority = Enum.AnimationPriority.Action
		track:Play(0.12)
		ActiveEmoteTrack = track
	end
end

local function clearPlayerVisual(player)
	local v = PlayerVisuals[player]
	if not v then
		return
	end
	if v.highlight then v.highlight:Destroy() end
	if v.billboard then v.billboard:Destroy() end
	if v.boxFrame then v.boxFrame:Destroy() end
	if v.lineFrame then v.lineFrame:Destroy() end
	PlayerVisuals[player] = nil
end

local function disconnectPlayerHooks(player)
	local list = PlayerConnections[player]
	if list then
		for _, conn in ipairs(list) do
			if conn.Connected then
				pcall(function()
					conn:Disconnect()
				end)
			end
		end
		PlayerConnections[player] = nil
	end
end

local function ensureVisualFolder()
	if VisualFolder and VisualFolder.Parent == guiParent then
		return VisualFolder
	end
	local old = guiParent:FindFirstChild("TheWatcherVisuals")
	if old and old ~= VisualFolder then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "TheWatcherVisuals"
	folder.Parent = guiParent
	VisualFolder = folder
	table.clear(CoinPool)
	GunBillboard = nil
	GunHighlight = nil
	GunSelectionBox = nil
	return folder
end

local function ensureOverlayGui()
	if OverlayGui and OverlayGui.Parent == guiParent then
		return OverlayGui
	end
	local old = guiParent:FindFirstChild("TheWatcherOverlay")
	if old and old ~= OverlayGui then
		old:Destroy()
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "TheWatcherOverlay"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = guiParent
	OverlayGui = gui
	return gui
end

local function ensurePlayerVisual(player)
	if player == LocalPlayer or State.Terminated then
		return nil
	end
	local folder = ensureVisualFolder()
	local overlay = ensureOverlayGui()
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not head or not root then
		return nil
	end
	local v = PlayerVisuals[player]
	if v
		and v.highlight and v.highlight.Parent == folder and v.highlight.Adornee == char
		and v.billboard and v.billboard.Parent == folder and v.billboard.Adornee == head
		and v.boxFrame and v.boxFrame.Parent == overlay
		and v.lineFrame and v.lineFrame.Parent == overlay
	then
		return v
	end
	clearPlayerVisual(player)

	local hl = Instance.new("Highlight")
	hl.Name = "RoleHL_" .. player.Name
	hl.Adornee = char
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.FillTransparency = 0.42
	hl.OutlineTransparency = 0.0
	hl.OutlineColor = ROLE_COLORS.Innocent
	hl.Enabled = false
	hl.Parent = folder

	local bb = Instance.new("BillboardGui")
	bb.Name = "RoleTag_" .. player.Name
	bb.Adornee = head
	bb.AlwaysOnTop = true
	bb.MaxDistance = 10000
	bb.Size = UDim2.fromOffset(170, 28)
	bb.StudsOffset = Vector3.new(0, 2.5, 0)
	bb.Enabled = false
	bb.Parent = folder

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.BorderSizePixel = 0
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextStrokeColor3 = COLOR_BG
	lbl.TextStrokeTransparency = 0.1
	lbl.TextColor3 = COLOR_TEXT
	lbl.Parent = bb

	local boxFrame = Instance.new("Frame")
	boxFrame.Name = "RoleBox_" .. player.Name
	boxFrame.BackgroundTransparency = 1
	boxFrame.BorderSizePixel = 0
	boxFrame.Visible = false
	boxFrame.Parent = overlay

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Thickness = 1.5
	boxStroke.Transparency = 0.05
	boxStroke.Color = ROLE_COLORS.Innocent
	boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	boxStroke.Parent = boxFrame

	local lineFrame = Instance.new("Frame")
	lineFrame.Name = "RoleLine_" .. player.Name
	lineFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	lineFrame.BorderSizePixel = 0
	lineFrame.Visible = false
	lineFrame.Parent = overlay

	local role, lostGun = getPlayerRole(player)
	v = {
		highlight = hl,
		billboard = bb,
		label = lbl,
		boxFrame = boxFrame,
		boxStroke = boxStroke,
		lineFrame = lineFrame,
		role = role,
		lostGun = lostGun,
		lastRoleCheck = os.clock(),
	}
	PlayerVisuals[player] = v
	return v
end

local function hookPlayer(player)
	if player == LocalPlayer or State.Terminated then
		return
	end
	disconnectPlayerHooks(player)
	local conns = {}
	table.insert(conns, player.CharacterAdded:Connect(function()
		clearPlayerVisual(player)
		task.defer(function()
			if not State.Terminated then
				ensurePlayerVisual(player)
			end
		end)
	end))
	table.insert(conns, player.CharacterRemoving:Connect(function()
		clearPlayerVisual(player)
	end))
	PlayerConnections[player] = conns
	if player.Character then
		ensurePlayerVisual(player)
	end
end

local function getAdorneePart(inst)
	if not inst or not inst.Parent then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst
	end
	if inst:IsA("Model") then
		return inst.PrimaryPart
			or inst:FindFirstChild("Handle", true)
			or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	if inst:IsA("Tool") then
		return inst:FindFirstChild("Handle", true)
			or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function isCoinInstance(inst)
	if not inst:IsA("BasePart") and not inst:IsA("Model") then
		return false
	end
	if VisualFolder and inst:IsDescendantOf(VisualFolder) then
		return false
	end
	local n = inst.Name:lower()
	if n == "coin" or n:find("coinserver") or n:find("coin_part") then
		return true
	end
	local parent = inst.Parent
	return parent and parent.Name:lower():find("coin") ~= nil
end

local function trackCoin(inst)
	if State.Terminated or CoinParts[inst] or not isCoinInstance(inst) then
		return
	end
	local part = getAdorneePart(inst)
	if part then
		CoinParts[inst] = part
	end
end

local function isGunCandidate(inst)
	if VisualFolder and inst:IsDescendantOf(VisualFolder) then
		return false
	end
	local n = inst.Name:lower()
	if inst.Name == "GunDrop" or n:find("gundrop") then
		return true
	end
	if inst:IsA("Tool") and (n:find("gun") or n:find("revolver") or n:find("pistol")) then
		return true
	end
	if (inst:IsA("Model") or inst:IsA("BasePart"))
		and (n:find("drop") or n:find("revolver") or n:find("pistol") or n:find("weapon"))
	then
		return true
	end
	return false
end

local function isPlayerOwnedInstance(inst)
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		if char and inst:IsDescendantOf(char) then
			return true
		end
		local bp = plr:FindFirstChildOfClass("Backpack")
		if bp and inst:IsDescendantOf(bp) then
			return true
		end
	end
	return false
end

local function scheduleWorldRescan(clearExisting)
	if State.Terminated then
		return
	end
	if clearExisting then
		table.clear(CoinParts)
		table.clear(GunCandidates)
	end
	if rescanScheduled then
		return
	end
	rescanScheduled = true
	task.delay(0.5, function()
		rescanScheduled = false
		if State.Terminated then
			return
		end
		for _, desc in ipairs(Workspace:GetDescendants()) do
			trackCoin(desc)
			if isGunCandidate(desc) then
				GunCandidates[desc] = true
			end
		end
	end)
end

local function ensureCoinPool()
	local folder = ensureVisualFolder()
	if #CoinPool == MAX_COIN_HIGHLIGHTS and CoinPool[1] and CoinPool[1].Parent == folder then
		return
	end
	table.clear(CoinPool)
	for i = 1, MAX_COIN_HIGHLIGHTS do
		local hl = Instance.new("Highlight")
		hl.Name = "CoinHL_" .. i
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillColor = COIN_COLOR
		hl.OutlineColor = COIN_COLOR
		hl.FillTransparency = 0.35
		hl.OutlineTransparency = 0.0
		hl.Enabled = false
		hl.Parent = folder
		CoinPool[i] = hl
	end
end

local function clearCoinPool()
	for i = #CoinPool, 1, -1 do
		if CoinPool[i] then
			CoinPool[i]:Destroy()
		end
		CoinPool[i] = nil
	end
end

local function clearGunVisuals()
	if GunHighlight then
		GunHighlight:Destroy()
		GunHighlight = nil
	end
	if GunSelectionBox then
		GunSelectionBox:Destroy()
		GunSelectionBox = nil
	end
	if GunBillboard then
		GunBillboard:Destroy()
		GunBillboard = nil
	end
end

local function ensureGunVisuals(gunInst, adorneePart)
	local folder = ensureVisualFolder()
	if not adorneePart or not adorneePart.Parent then
		clearGunVisuals()
		return
	end
	if not GunBillboard or not GunBillboard.Parent then
		local bb = Instance.new("BillboardGui")
		bb.Name = "WatcherGunTag"
		bb.AlwaysOnTop = true
		bb.MaxDistance = 10000
		bb.Size = UDim2.fromOffset(92, 30)
		bb.StudsOffset = Vector3.new(0, 1.9, 0)
		bb.Parent = folder

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.BorderSizePixel = 0
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 15
		lbl.Text = "GUN"
		lbl.TextColor3 = GUN_COLOR
		lbl.TextStrokeColor3 = COLOR_BG
		lbl.TextStrokeTransparency = 0.0
		lbl.Parent = bb
		GunBillboard = bb
	end
	GunBillboard.Adornee = adorneePart
	GunBillboard.StudsOffset = Vector3.new(0, 1.85 + 0.22 * math.sin(os.clock() * 6), 0)
	GunBillboard.Enabled = true

	local target = (gunInst and gunInst:IsA("Model") and gunInst ~= Workspace and gunInst) or adorneePart
	if target == Workspace or target == guiParent then
		clearGunVisuals()
		return
	end
	if not GunHighlight or not GunHighlight.Parent then
		local hl = Instance.new("Highlight")
		hl.Name = "WatcherGunHL"
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillColor = GUN_COLOR
		hl.OutlineColor = GUN_COLOR
		hl.FillTransparency = 0.08
		hl.OutlineTransparency = 0.0
		hl.Parent = folder
		GunHighlight = hl
	end
	GunHighlight.Adornee = target
	GunHighlight.Enabled = true

	if not GunSelectionBox or not GunSelectionBox.Parent then
		local sb = Instance.new("SelectionBox")
		sb.Name = "WatcherGunBox"
		sb.Color3 = GUN_COLOR
		sb.LineThickness = 0.14
		sb.SurfaceTransparency = 0.65
		sb.SurfaceColor3 = GUN_COLOR
		sb.Parent = folder
		GunSelectionBox = sb
	end
	GunSelectionBox.Adornee = adorneePart
end

local function findDroppedGunPart(allowFallback)
	for inst in pairs(GunCandidates) do
		if not inst.Parent then
			GunCandidates[inst] = nil
		elseif not isPlayerOwnedInstance(inst) then
			local part = getAdorneePart(inst)
			if part then
				return inst, part
			end
		end
	end
	if allowFallback then
		local direct = Workspace:FindFirstChild("GunDrop", true)
		if direct and not isPlayerOwnedInstance(direct) then
			GunCandidates[direct] = true
			local part = getAdorneePart(direct)
			if part then
				return direct, part
			end
		end
	end
	return nil, nil
end

local function hash2(x, y, seed)
	local n = math.sin(x * 127.1 + y * 311.7 + seed * 74.7) * 43758.5453123
	return n - math.floor(n)
end

local function valueNoise2(x, y, seed)
	local ix = math.floor(x)
	local iy = math.floor(y)
	local fx = x - ix
	local fy = y - iy
	local ux = fx * fx * (3 - 2 * fx)
	local uy = fy * fy * (3 - 2 * fy)
	local a = hash2(ix, iy, seed)
	local b = hash2(ix + 1, iy, seed)
	local c = hash2(ix, iy + 1, seed)
	local d = hash2(ix + 1, iy + 1, seed)
	return a + (b - a) * ux + (c - a) * uy + (a - b - c + d) * ux * uy
end

local function fbm2(x, y, seed)
	local val = 0
	local amp = 0.55
	local freq = 1
	for _ = 1, 3 do
		val += valueNoise2(x * freq, y * freq, seed) * amp
		freq *= 2.05
		amp *= 0.5
	end
	return val
end

local function rasterizeSmokeEye(editable, w, h, timeSec, blinkAmt)
	local buf = buffer.create(w * h * 4)
	local cx = (w - 1) * 0.5
	local cy = (h - 1) * 0.5
	local rx = w * 0.43
	local ry = h * 0.27
	local irisR = math.min(rx, ry) * 0.88

	for y = 0, h - 1 do
		for x = 0, w - 1 do
			local xAbs = math.abs(x - cx) / rx
			local lidHalf = 0
			if xAbs < 1.04 then
				local pinch = (1 - math.min(xAbs, 1) ^ 2) ^ 0.88
				lidHalf = ry * pinch * (1 - blinkAmt * 0.94)
			end
			local dy = math.abs(y - cy)
			local lidDist = math.abs(dy - lidHalf)
			local insideEye = (xAbs < 1) and (dy < lidHalf)
			local n1 = fbm2(x * 0.085 + timeSec * 0.35, y * 0.085 - timeSec * 0.22, 1.3)
			local n2 = fbm2(x * 0.16 - timeSec * 0.25, y * 0.16 + timeSec * 0.31, 4.7)
			local wisp = (n1 * 0.65 + n2 * 0.35)
			local cornerMask = math.exp(-((xAbs - 0.96) * 7.5) ^ 2) * math.exp(-((y - cy) * 0.22) ^ 2)
			local lidGlow = math.exp(-(lidDist / 3.4) ^ 2) * (0.45 + wisp * 0.95)
			local outerSmoke = math.exp(-((dy - lidHalf) / 9.5) ^ 2) * math.max(0, wisp - 0.38) * 1.35
			if y > cy then
				outerSmoke *= 0.65
			end
			local dxIris = x - cx
			local dyIris = y - cy
			local distIris = math.sqrt(dxIris * dxIris + dyIris * dyIris)
			local irisRing = math.exp(-((distIris - irisR * 0.82) / 2.2) ^ 2) * (0.4 + wisp * 0.7)
			local irisMask = 1 - math.clamp((distIris - irisR * 0.68) / 5.5, 0, 1)
			local lum = lidGlow * 0.95 + cornerMask * 0.85 + outerSmoke * 0.75 + irisRing * 0.55
			if insideEye then
				lum = lum * 0.55 + (wisp * 0.24) * (1 - irisMask * 0.85)
			end
			lum = math.clamp(lum, 0, 1)
			local alpha = math.clamp(lum * 1.15, 0, 0.98)
			if distIris < irisR * 0.62 and insideEye then
				lum = 0.02
				alpha = 0.96
			end
			local idx = (y * w + x) * 4
			local v = math.clamp(math.floor(lum * 245 + 0.5), 0, 255)
			local a = math.clamp(math.floor(alpha * 255 + 0.5), 0, 255)
			buffer.writeu8(buf, idx, v)
			buffer.writeu8(buf, idx + 1, v)
			buffer.writeu8(buf, idx + 2, math.min(255, v + 4))
			buffer.writeu8(buf, idx + 3, a)
		end
	end
	pcall(function()
		editable:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), buf)
	end)
end

local function buildWatcherEyeLogo(parent)
	local W, H = 128, 84
	local editable = nil
	if AssetService and AssetService.CreateEditableImage then
		local ok, img = pcall(function()
			return AssetService:CreateEditableImage({ Size = Vector2.new(W, H) })
		end)
		if ok and img then
			editable = img
		end
	end
	if editable then
		local imgLabel = Instance.new("ImageLabel")
		imgLabel.Name = "WatcherSmokeEye"
		imgLabel.Size = UDim2.fromScale(1, 1)
		imgLabel.BackgroundTransparency = 1
		imgLabel.BorderSizePixel = 0
		imgLabel.Active = false
		imgLabel.ZIndex = 2
		imgLabel.Parent = parent
		if pcall(function()
			imgLabel.ImageContent = Content.fromObject(editable)
		end) then
			rasterizeSmokeEye(editable, W, H, 0, 0)
			WatcherEyeRuntime = { mode = "editable", editable = editable, w = W, h = H, lastRedraw = 0 }
			return
		end
		pcall(function()
			editable:Destroy()
		end)
	end
	local box = Instance.new("Frame")
	box.Size = UDim2.fromScale(1, 1)
	box.BackgroundTransparency = 1
	box.Active = false
	box.Parent = parent
	local mist = Instance.new("Frame")
	mist.AnchorPoint = Vector2.new(0.5, 0.5)
	mist.Position = UDim2.fromScale(0.5, 0.5)
	mist.Size = UDim2.new(0.98, 0, 0.64, 0)
	mist.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
	mist.BackgroundTransparency = 0.25
	mist.Active = false
	mist.Parent = box
	addCorner(mist, 999)
	local mistStroke = addStroke(mist, 2.2, 0.25, Color3.fromRGB(220, 224, 232))
	local iris = Instance.new("Frame")
	iris.AnchorPoint = Vector2.new(0.5, 0.5)
	iris.Position = UDim2.fromScale(0.5, 0.5)
	iris.Size = UDim2.fromOffset(30, 30)
	iris.BackgroundColor3 = Color3.fromRGB(4, 4, 6)
	iris.Active = false
	iris.Parent = mist
	addCorner(iris, 999)
	WatcherEyeRuntime = { mode = "fallback", mist = mist, mistStroke = mistStroke, iris = iris }
end

local function refreshToggleButtons()
	for key, btn in pairs(ToggleButtons) do
		local active = State[key] == true
		btn.Text = active and "ON" or "OFF"
		btn.BackgroundColor3 = active and COLOR_ON or COLOR_OFF
		btn.TextColor3 = active and COLOR_ON_TEXT or COLOR_TEXT
	end
	if WallHopModeBtnRef then
		local isV2 = State.WallHopMode == "V2"
		WallHopModeBtnRef.Text = State.WallHopMode
		WallHopModeBtnRef.BackgroundColor3 = isV2 and Color3.fromRGB(42, 12, 16) or COLOR_OFF
		WallHopModeBtnRef.TextColor3 = isV2 and COLOR_WALLHOP_ACCENT or COLOR_TEXT
	end
	if ToggleKeyBtnRef then
		ToggleKeyBtnRef.Text = State.ListeningForToggleKey and "..." or State.UiToggleKey.Name
	end
	if FloatingWallHopBtn then
		local active = State.WallHop == true
		FloatingWallHopBtn.Text = active and ("WH " .. State.WallHopMode .. "\nON") or ("WH\n" .. State.WallHopMode)
		FloatingWallHopBtn.BackgroundColor3 = COLOR_WHITE
		FloatingWallHopBtn.BackgroundTransparency = active and 0.08 or 0.22
		FloatingWallHopBtn.TextColor3 = active and COLOR_WALLHOP_ACCENT or COLOR_ON_TEXT
		if FloatingWallHopStroke then
			FloatingWallHopStroke.Color = active and COLOR_WALLHOP_ACCENT or COLOR_BG
			FloatingWallHopStroke.Transparency = 0.1
		end
	end
end

local function applyUiTransparency()
	if not panelRef or not headerRef then
		return
	end
	local t = State.UiTransparency
	panelRef.BackgroundTransparency = math.clamp(0.04 + t * 0.85, 0, 0.92)
	headerRef.BackgroundTransparency = math.clamp(0.08 + t * 0.8, 0, 0.92)
end

local function setTab(tabName)
	State.ActiveTab = tabName
	for name, page in pairs(TabPages) do
		page.Visible = (name == tabName)
	end
	for name, btn in pairs(TabButtons) do
		local active = (name == tabName)
		btn.BackgroundColor3 = active and COLOR_ON or COLOR_OFF
		btn.TextColor3 = active and COLOR_ON_TEXT or COLOR_TEXT
	end
	persistState()
end

local function setToggle(key, val)
	if State.Terminated then
		return
	end
	State[key] = val
	if key == "Coin" then
		if val and State.CoinMaxCount > 0 then
			ensureCoinPool()
		else
			for _, hl in ipairs(CoinPool) do
				hl.Enabled = false
				hl.Adornee = nil
			end
		end
	elseif key == "WallHop" then
		setWallHopEnabled(val)
	elseif key == "WalkSpeedEnabled" or key == "JumpHeightEnabled" then
		syncCharacterStats(false)
	elseif key == "FullBright" or key == "NightMode" then
		applyLighting()
	end
	refreshToggleButtons()
	persistState()
end

local function applyPanelLayout()
	if State.Terminated or not panelRef or not minBtnRef then
		return
	end
	local showMini = State.UiVisible and State.Minimized
	local showPanel = State.UiVisible and not State.Minimized
	panelRef.Visible = showPanel
	if FloatingWatcherBtn then
		FloatingWatcherBtn.Visible = showMini
	end
end

local function rebuildEmoteWidgets()
	for _, btn in pairs(EmoteFloatingButtons) do
		if btn and btn.Parent then
			btn:Destroy()
		end
	end
	table.clear(EmoteFloatingButtons)
	for _, row in pairs(EmoteListRows) do
		if row and row.Parent then
			row:Destroy()
		end
	end
	table.clear(EmoteListRows)

	if not ScreenGuiRef or not EmoteListFrame then
		return
	end

	for idx, entry in ipairs(State.Emotes) do
		local key = tostring(idx) .. "_" .. tostring(entry.id)

		local fBtn = Instance.new("TextButton")
		fBtn.Name = "EmoteBtn_" .. key
		fBtn.Size = UDim2.fromOffset(64, 34)
		fBtn.Position = UDim2.new(entry.pos[1], entry.pos[2], entry.pos[3], entry.pos[4])
		fBtn.BackgroundColor3 = COLOR_EMOTE_BG
		fBtn.BackgroundTransparency = 0.16
		fBtn.BorderSizePixel = 0
		fBtn.Text = entry.name
		fBtn.TextTruncate = Enum.TextTruncate.AtEnd
		fBtn.Font = Enum.Font.GothamBold
		fBtn.TextSize = 10
		fBtn.TextColor3 = COLOR_TEXT
		fBtn.Active = true
		fBtn.AutoButtonColor = false
		fBtn.ZIndex = 22
		fBtn.Parent = ScreenGuiRef
		addCorner(fBtn, 8)
		addStroke(fBtn, 1, 0.25, COLOR_BORDER)
		EmoteFloatingButtons[key] = fBtn

		attachDrag("Emote_" .. key, fBtn, fBtn, {
			threshold = 5,
			onRelease = function(dragState)
				if dragState.moved then
					local p = fBtn.Position
					entry.pos = { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
					persistState()
				else
					playEmoteById(entry.id)
				end
			end,
		})

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 32)
		row.BackgroundColor3 = COLOR_ROW
		row.BorderSizePixel = 0
		row.LayoutOrder = idx
		row.Parent = EmoteListFrame
		addCorner(row, 5)
		addStroke(row, 1, 0.72, COLOR_BORDER)
		EmoteListRows[key] = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -74, 1, 0)
		lbl.Position = UDim2.fromOffset(8, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = entry.name .. " (" .. entry.id .. ")"
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextColor3 = COLOR_TEXT
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row

		local remBtn = Instance.new("TextButton")
		remBtn.Size = UDim2.fromOffset(60, 22)
		remBtn.Position = UDim2.new(1, -66, 0.5, -11)
		remBtn.BackgroundColor3 = Color3.fromRGB(72, 18, 22)
		remBtn.BorderSizePixel = 0
		remBtn.Text = "Remove"
		remBtn.Font = Enum.Font.GothamBold
		remBtn.TextSize = 10
		remBtn.TextColor3 = COLOR_TEXT
		remBtn.Parent = row
		addCorner(remBtn, 4)

		trackConn(remBtn.MouseButton1Click:Connect(function()
			table.remove(State.Emotes, idx)
			persistState()
			rebuildEmoteWidgets()
		end))
	end
end

local function makeSliderWithBox(parent, labelText, minVal, maxVal, initialVal, order, onChanged)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 56)
	row.BackgroundColor3 = COLOR_ROW
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent
	addCorner(row, 5)
	addStroke(row, 1, 0.72, COLOR_BORDER)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -92, 0, 20)
	lbl.Position = UDim2.fromOffset(10, 4)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextColor3 = COLOR_TEXT
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = labelText
	lbl.Parent = row

	local box = Instance.new("TextBox")
	box.Size = UDim2.fromOffset(74, 22)
	box.Position = UDim2.new(1, -82, 0, 4)
	box.BackgroundColor3 = COLOR_BG
	box.BorderSizePixel = 0
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.GothamBold
	box.TextSize = 11
	box.TextColor3 = COLOR_TEXT
	box.Text = tostring(initialVal)
	box.Parent = row
	addCorner(box, 4)
	addStroke(box, 1, 0.5, COLOR_BORDER)

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -20, 0, 8)
	track.Position = UDim2.fromOffset(10, 36)
	track.BackgroundColor3 = COLOR_BG
	track.BorderSizePixel = 0
	track.Parent = row
	addCorner(track, 4)
	addStroke(track, 1, 0.5, COLOR_BORDER)

	local fill = Instance.new("Frame")
	local initNorm = math.clamp((initialVal - minVal) / math.max(maxVal - minVal, 1e-6), 0, 1)
	fill.Size = UDim2.new(initNorm, 0, 1, 0)
	fill.BackgroundColor3 = COLOR_ON
	fill.BorderSizePixel = 0
	fill.Parent = track
	addCorner(fill, 4)

	local function setValue(val, fromBox)
		local clamped = math.clamp(val, minVal, maxVal)
		local norm = (clamped - minVal) / math.max(maxVal - minVal, 1e-6)
		fill.Size = UDim2.new(norm, 0, 1, 0)
		if not fromBox then
			box.Text = tostring(math.round(clamped * 100) / 100)
		end
		onChanged(clamped)
	end

	local sliding = false
	local function updateFromX(x)
		local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local raw = minVal + alpha * (maxVal - minVal)
		setValue(math.round(raw * 10) / 10, false)
	end

	trackConn(track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromX(input.Position.X)
		end
	end))
	trackConn(UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end))
	trackConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end))

	trackConn(box.FocusLost:Connect(function()
		local n = tonumber(box.Text)
		if n then
			setValue(n, true)
			box.Text = tostring(math.clamp(math.round(n * 10) / 10, minVal, maxVal))
		else
			box.Text = tostring(initialVal)
		end
	end))

	return { setValue = setValue, box = box, fill = fill }
end

local function buildUi()
	if ScreenGuiRef and ScreenGuiRef.Parent == guiParent then
		return
	end
	table.clear(ToggleButtons)
	table.clear(TabPages)
	table.clear(TabButtons)
	table.clear(ActiveDrags)
	WallHopModeBtnRef = nil
	ToggleKeyBtnRef = nil
	WalkSpeedUI = nil
	JumpHeightUI = nil
	TransparencyUI = nil
	EmoteListFrame = nil
	FloatingWallHopBtn = nil
	FloatingWallHopStroke = nil
	FloatingWatcherBtn = nil
	WatcherEyeRuntime = nil

	local gui = Instance.new("ScreenGui")
	gui.Name = "TheWatcherGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = guiParent
	ScreenGuiRef = gui

	local watcherBtn = Instance.new("TextButton")
	watcherBtn.Name = "WatcherFloatingEye"
	watcherBtn.Size = UDim2.fromOffset(128, 84)
	watcherBtn.Position = UDim2.new(State.WatcherBtnPos[1], State.WatcherBtnPos[2], State.WatcherBtnPos[3], State.WatcherBtnPos[4])
	watcherBtn.BackgroundTransparency = 1
	watcherBtn.Text = ""
	watcherBtn.Active = true
	watcherBtn.AutoButtonColor = false
	watcherBtn.Visible = false
	watcherBtn.ZIndex = 25
	watcherBtn.Parent = gui
	buildWatcherEyeLogo(watcherBtn)
	FloatingWatcherBtn = watcherBtn

	attachDrag("WatcherEye", watcherBtn, watcherBtn, {
		threshold = 5,
		onRelease = function(dragState)
			if dragState.moved then
				local p = watcherBtn.Position
				State.WatcherBtnPos = { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
				persistState()
			else
				State.Minimized = false
				applyPanelLayout()
				persistState()
			end
		end,
	})

	local wallBtn = Instance.new("TextButton")
	wallBtn.Name = "WallHopFloatingBtn"
	wallBtn.Size = UDim2.fromOffset(58, 44)
	wallBtn.Position = UDim2.new(State.WallHopBtnPos[1], State.WallHopBtnPos[2], State.WallHopBtnPos[3], State.WallHopBtnPos[4])
	wallBtn.BackgroundColor3 = COLOR_WHITE
	wallBtn.BackgroundTransparency = 0.22
	wallBtn.BorderSizePixel = 0
	wallBtn.Text = "WH\n" .. State.WallHopMode
	wallBtn.Font = Enum.Font.GothamBlack
	wallBtn.TextSize = 10
	wallBtn.TextColor3 = COLOR_ON_TEXT
	wallBtn.Active = true
	wallBtn.AutoButtonColor = false
	wallBtn.ZIndex = 20
	wallBtn.Parent = gui
	addCorner(wallBtn, 9)
	FloatingWallHopStroke = addStroke(wallBtn, 1.2, 0.1, COLOR_BG)
	FloatingWallHopBtn = wallBtn

	local wallWasOnAtPress = false
	attachDrag("WallHopBox", wallBtn, wallBtn, {
		threshold = 5,
		onPress = function()
			wallWasOnAtPress = State.WallHop == true
			if wallWasOnAtPress then
				WallHop.HoldingButton = true
				performWallHop(State.WallHopMode == "V1")
			end
		end,
		onMoveStart = function()
			WallHop.HoldingButton = false
		end,
		onRelease = function(dragState)
			WallHop.HoldingButton = false
			if dragState.moved then
				local p = wallBtn.Position
				State.WallHopBtnPos = { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
				persistState()
			elseif not wallWasOnAtPress then
				setToggle("WallHop", true)
			end
		end,
	})

	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Size = UDim2.fromOffset(PANEL_WIDTH, PANEL_HEIGHT)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.BackgroundColor3 = COLOR_PANEL
	panel.BorderSizePixel = 0
	panel.Active = true
	panel.Parent = gui
	addCorner(panel, 8)
	addStroke(panel, 1.25, 0.18, COLOR_BORDER)
	panelRef = panel

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, -16, 0, HEADER_HEIGHT)
	header.Position = UDim2.fromOffset(8, 8)
	header.BackgroundColor3 = COLOR_BG
	header.BorderSizePixel = 0
	header.Active = true
	header.Parent = panel
	addCorner(header, 6)
	addStroke(header, 1, 0.45, COLOR_BORDER)
	headerRef = header

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -78, 1, 0)
	title.Position = UDim2.fromOffset(10, 0)
	title.BackgroundTransparency = 1
	title.Text = "THE WATCHER"
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 13
	title.TextColor3 = COLOR_TEXT
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = header

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(26, 26)
	minBtn.Position = UDim2.new(1, -64, 0.5, -13)
	minBtn.BackgroundColor3 = COLOR_OFF
	minBtn.BorderSizePixel = 0
	minBtn.Text = "-"
	minBtn.Font = Enum.Font.GothamBlack
	minBtn.TextSize = 15
	minBtn.TextColor3 = COLOR_TEXT
	minBtn.Parent = header
	addCorner(minBtn, 4)
	minBtnRef = minBtn

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(26, 26)
	closeBtn.Position = UDim2.new(1, -34, 0.5, -13)
	closeBtn.BackgroundColor3 = COLOR_OFF
	closeBtn.BorderSizePixel = 0
	closeBtn.Text = "X"
	closeBtn.Font = Enum.Font.GothamBlack
	closeBtn.TextSize = 12
	closeBtn.TextColor3 = COLOR_TEXT
	closeBtn.Parent = header
	addCorner(closeBtn, 4)
	closeBtnRef = closeBtn

	trackConn(minBtn.MouseButton1Click:Connect(function()
		State.Minimized = true
		applyPanelLayout()
		persistState()
	end))
	trackConn(closeBtn.MouseButton1Click:Connect(function()
		if type(terminateAll) == "function" then
			terminateAll()
		end
	end))
	attachDrag("MainPanel", header, panel, { threshold = 2 })

	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, -16, 0, 30)
	tabBar.Position = UDim2.fromOffset(8, 56)
	tabBar.BackgroundTransparency = 1
	tabBar.Parent = panel

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.Parent = tabBar

	local function makeTabPage(name)
		local page = Instance.new("ScrollingFrame")
		page.Name = name .. "Page"
		page.Size = UDim2.new(1, -16, 1, -98)
		page.Position = UDim2.fromOffset(8, 92)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 5
		page.ScrollBarImageColor3 = COLOR_BORDER
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.CanvasSize = UDim2.fromOffset(0, 0)
		page.ClipsDescendants = true
		page.Visible = false
		page.Parent = panel

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 6)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = page

		local pad = Instance.new("UIPadding")
		pad.PaddingRight = UDim.new(0, 4)
		pad.PaddingBottom = UDim.new(0, 8)
		pad.Parent = page

		TabPages[name] = page
		return page
	end

	for i, tabName in ipairs({ "ESP", "Character", "Settings" }) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1 / 3, -4, 1, 0)
		btn.LayoutOrder = i
		btn.BackgroundColor3 = COLOR_OFF
		btn.BorderSizePixel = 0
		btn.Text = tabName
		btn.Font = Enum.Font.GothamBlack
		btn.TextSize = 11
		btn.TextColor3 = COLOR_TEXT
		btn.Parent = tabBar
		addCorner(btn, 5)
		addStroke(btn, 1, 0.5, COLOR_BORDER)
		TabButtons[tabName] = btn
		makeTabPage(tabName)
		trackConn(btn.MouseButton1Click:Connect(function()
			setTab(tabName)
		end))
	end

	local function addToggleRow(parent, labelText, key, accentColor, order)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BackgroundColor3 = COLOR_ROW
		row.BorderSizePixel = 0
		row.LayoutOrder = order
		row.Parent = parent
		addCorner(row, 5)
		addStroke(row, 1, 0.72, COLOR_BORDER)

		local pip = Instance.new("Frame")
		pip.Size = UDim2.fromOffset(6, 16)
		pip.Position = UDim2.new(0, 8, 0.5, -8)
		pip.BackgroundColor3 = accentColor
		pip.BorderSizePixel = 0
		pip.Parent = row
		addCorner(pip, 3)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -96, 1, 0)
		lbl.Position = UDim2.fromOffset(22, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextColor3 = COLOR_TEXT
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(66, 24)
		btn.Position = UDim2.new(1, -74, 0.5, -12)
		btn.BackgroundColor3 = COLOR_OFF
		btn.BorderSizePixel = 0
		btn.Text = "OFF"
		btn.Font = Enum.Font.GothamBlack
		btn.TextSize = 11
		btn.TextColor3 = COLOR_TEXT
		btn.Parent = row
		addCorner(btn, 4)

		ToggleButtons[key] = btn
		trackConn(btn.MouseButton1Click:Connect(function()
			setToggle(key, not State[key])
		end))
	end

	local espPage = TabPages.ESP
	addToggleRow(espPage, "Murderer", "Murderer", ROLE_COLORS.Murderer, 1)
	addToggleRow(espPage, "Sheriff", "Sheriff", ROLE_COLORS.Sheriff, 2)
	addToggleRow(espPage, "Innocent", "Innocent", ROLE_COLORS.Innocent, 3)
	addToggleRow(espPage, "Dead", "Dead", ROLE_COLORS.Dead, 4)
	addToggleRow(espPage, "Ghost ESP", "GhostEsp", ROLE_COLORS.Murderer, 5)
	addToggleRow(espPage, "Chams", "Chams", COLOR_BORDER, 6)
	addToggleRow(espPage, "Outlines", "Outlines", COLOR_BORDER, 7)
	addToggleRow(espPage, "Names", "Names", COLOR_BORDER, 8)
	addToggleRow(espPage, "Lines", "Lines", COLOR_BORDER, 9)
	addToggleRow(espPage, "Box", "Box", COLOR_BORDER, 10)
	addToggleRow(espPage, "GUN", "Gun", GUN_COLOR, 11)
	addToggleRow(espPage, "Coin (Farthest)", "Coin", COIN_COLOR, 12)

	do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BackgroundColor3 = COLOR_ROW
		row.BorderSizePixel = 0
		row.LayoutOrder = 13
		row.Parent = espPage
		addCorner(row, 5)
		addStroke(row, 1, 0.72, COLOR_BORDER)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.58, -10, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = "Max Coins"
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextColor3 = COLOR_MUTED
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row

		local box = Instance.new("TextBox")
		box.Size = UDim2.fromOffset(88, 24)
		box.Position = UDim2.new(1, -96, 0.5, -12)
		box.BackgroundColor3 = COLOR_BG
		box.BorderSizePixel = 0
		box.ClearTextOnFocus = false
		box.Text = tostring(State.CoinMaxCount)
		box.Font = Enum.Font.GothamBold
		box.TextSize = 12
		box.TextColor3 = COLOR_TEXT
		box.Parent = row
		addCorner(box, 4)
		addStroke(box, 1, 0.55, COLOR_BORDER)

		trackConn(box.FocusLost:Connect(function()
			local n = tonumber(box.Text)
			if n then
				State.CoinMaxCount = math.clamp(math.round(n), 0, COIN_MAX_COUNT_MAX)
			end
			box.Text = tostring(State.CoinMaxCount)
			persistState()
		end))
	end

	addToggleRow(espPage, "Dead Chat", "DeadChat", DEAD_CHAT_COLOR, 14)

	local charPage = TabPages.Character
	addToggleRow(charPage, "Wall Hop", "WallHop", COLOR_WALLHOP_ACCENT, 1)

	do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BackgroundColor3 = COLOR_ROW
		row.BorderSizePixel = 0
		row.LayoutOrder = 2
		row.Parent = charPage
		addCorner(row, 5)
		addStroke(row, 1, 0.72, COLOR_BORDER)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -96, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = "Wall Hop Mode"
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextColor3 = COLOR_TEXT
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row

		local modeBtn = Instance.new("TextButton")
		modeBtn.Size = UDim2.fromOffset(66, 24)
		modeBtn.Position = UDim2.new(1, -74, 0.5, -12)
		modeBtn.BackgroundColor3 = COLOR_OFF
		modeBtn.BorderSizePixel = 0
		modeBtn.Text = State.WallHopMode
		modeBtn.Font = Enum.Font.GothamBlack
		modeBtn.TextSize = 11
		modeBtn.TextColor3 = COLOR_TEXT
		modeBtn.Parent = row
		addCorner(modeBtn, 4)
		WallHopModeBtnRef = modeBtn

		trackConn(modeBtn.MouseButton1Click:Connect(function()
			State.WallHopMode = (State.WallHopMode == "V1") and "V2" or "V1"
			refreshToggleButtons()
			persistState()
		end))
	end

	addToggleRow(charPage, "WalkSpeed", "WalkSpeedEnabled", COLOR_BORDER, 3)
	WalkSpeedUI = makeSliderWithBox(charPage, "WalkSpeed", WALK_SPEED_MIN, WALK_SPEED_MAX, State.WalkSpeed, 4, function(val)
		State.WalkSpeed = val
		syncCharacterStats(false)
		persistState()
	end)

	addToggleRow(charPage, "Jump Height", "JumpHeightEnabled", COLOR_BORDER, 5)
	JumpHeightUI = makeSliderWithBox(charPage, "Jump Height", JUMP_HEIGHT_MIN, JUMP_HEIGHT_MAX, State.JumpHeight, 6, function(val)
		State.JumpHeight = val
		syncCharacterStats(false)
		persistState()
	end)

	do
		local emoteBoxRow = Instance.new("Frame")
		emoteBoxRow.Size = UDim2.new(1, -6, 0, 72)
		emoteBoxRow.BackgroundColor3 = COLOR_ROW
		emoteBoxRow.BorderSizePixel = 0
		emoteBoxRow.LayoutOrder = 7
		emoteBoxRow.Parent = charPage
		addCorner(emoteBoxRow, 5)
		addStroke(emoteBoxRow, 1, 0.72, COLOR_BORDER)

		local idInput = Instance.new("TextBox")
		idInput.Size = UDim2.new(1, -16, 0, 26)
		idInput.Position = UDim2.fromOffset(8, 8)
		idInput.BackgroundColor3 = COLOR_BG
		idInput.BorderSizePixel = 0
		idInput.ClearTextOnFocus = false
		idInput.PlaceholderText = "Emote Animation ID..."
		idInput.Text = ""
		idInput.Font = Enum.Font.GothamBold
		idInput.TextSize = 11
		idInput.TextColor3 = COLOR_TEXT
		idInput.Parent = emoteBoxRow
		addCorner(idInput, 4)
		addStroke(idInput, 1, 0.5, COLOR_BORDER)

		local useBtn = Instance.new("TextButton")
		useBtn.Size = UDim2.new(0.5, -12, 0, 24)
		useBtn.Position = UDim2.fromOffset(8, 40)
		useBtn.BackgroundColor3 = COLOR_OFF
		useBtn.BorderSizePixel = 0
		useBtn.Text = "Use"
		useBtn.Font = Enum.Font.GothamBlack
		useBtn.TextSize = 11
		useBtn.TextColor3 = COLOR_TEXT
		useBtn.Parent = emoteBoxRow
		addCorner(useBtn, 4)
		addStroke(useBtn, 1, 0.5, COLOR_BORDER)

		local addBtn = Instance.new("TextButton")
		addBtn.Size = UDim2.new(0.5, -12, 0, 24)
		addBtn.Position = UDim2.new(0.5, 4, 0, 40)
		addBtn.BackgroundColor3 = COLOR_ON
		addBtn.BorderSizePixel = 0
		addBtn.Text = "Add"
		addBtn.Font = Enum.Font.GothamBlack
		addBtn.TextSize = 11
		addBtn.TextColor3 = COLOR_ON_TEXT
		addBtn.Parent = emoteBoxRow
		addCorner(addBtn, 4)

		trackConn(useBtn.MouseButton1Click:Connect(function()
			playEmoteById(idInput.Text)
		end))

		trackConn(addBtn.MouseButton1Click:Connect(function()
			local clean = tostring(idInput.Text or ""):match("%d+")
			if not clean then
				return
			end
			local emoteName = resolveEmoteName(clean)
			local slotIdx = #State.Emotes + 1
			table.insert(State.Emotes, {
				id = clean,
				name = emoteName,
				pos = { 0.72, 0, 0.35 + ((slotIdx - 1) * 0.07) % 0.45, 0 },
			})
			idInput.Text = ""
			persistState()
			rebuildEmoteWidgets()
		end))

		local listHolder = Instance.new("Frame")
		listHolder.Size = UDim2.new(1, -6, 0, 0)
		listHolder.AutomaticSize = Enum.AutomaticSize.Y
		listHolder.BackgroundTransparency = 1
		listHolder.LayoutOrder = 8
		listHolder.Parent = charPage
		EmoteListFrame = listHolder

		local eLayout = Instance.new("UIListLayout")
		eLayout.Padding = UDim.new(0, 4)
		eLayout.SortOrder = Enum.SortOrder.LayoutOrder
		eLayout.Parent = listHolder
	end

	local setPage = TabPages.Settings
	do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BackgroundColor3 = COLOR_ROW
		row.BorderSizePixel = 0
		row.LayoutOrder = 1
		row.Parent = setPage
		addCorner(row, 5)
		addStroke(row, 1, 0.72, COLOR_BORDER)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -110, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = "UI Toggle Key"
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextColor3 = COLOR_TEXT
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row

		local keyBtn = Instance.new("TextButton")
		keyBtn.Size = UDim2.fromOffset(92, 24)
		keyBtn.Position = UDim2.new(1, -100, 0.5, -12)
		keyBtn.BackgroundColor3 = COLOR_OFF
		keyBtn.BorderSizePixel = 0
		keyBtn.Text = State.UiToggleKey.Name
		keyBtn.Font = Enum.Font.GothamBlack
		keyBtn.TextSize = 11
		keyBtn.TextColor3 = COLOR_TEXT
		keyBtn.Parent = row
		addCorner(keyBtn, 4)
		addStroke(keyBtn, 1, 0.5, COLOR_BORDER)
		ToggleKeyBtnRef = keyBtn

		trackConn(keyBtn.MouseButton1Click:Connect(function()
			State.ListeningForToggleKey = true
			refreshToggleButtons()
		end))
	end

	addToggleRow(setPage, "FullBright", "FullBright", COLOR_BORDER, 2)
	addToggleRow(setPage, "Night Mode", "NightMode", COLOR_BORDER, 3)

	TransparencyUI = makeSliderWithBox(setPage, "UI Transparency", 0, 0.7, State.UiTransparency, 4, function(val)
		State.UiTransparency = math.clamp(val, 0, 0.7)
		applyUiTransparency()
		persistState()
	end)

	do
		local rescanBtn = Instance.new("TextButton")
		rescanBtn.Size = UDim2.new(1, -6, 0, 32)
		rescanBtn.LayoutOrder = 5
		rescanBtn.BackgroundColor3 = COLOR_ROW
		rescanBtn.BorderSizePixel = 0
		rescanBtn.Text = "Re-scan Map (Coins & Gun)"
		rescanBtn.Font = Enum.Font.GothamBold
		rescanBtn.TextSize = 11
		rescanBtn.TextColor3 = COLOR_TEXT
		rescanBtn.Parent = setPage
		addCorner(rescanBtn, 5)
		addStroke(rescanBtn, 1, 0.65, COLOR_BORDER)
		trackConn(rescanBtn.MouseButton1Click:Connect(function()
			scheduleWorldRescan(true)
		end))

		local unloadBtn = Instance.new("TextButton")
		unloadBtn.Size = UDim2.new(1, -6, 0, 32)
		unloadBtn.LayoutOrder = 6
		unloadBtn.BackgroundColor3 = Color3.fromRGB(68, 16, 20)
		unloadBtn.BorderSizePixel = 0
		unloadBtn.Text = "Unload Script"
		unloadBtn.Font = Enum.Font.GothamBlack
		unloadBtn.TextSize = 11
		unloadBtn.TextColor3 = COLOR_TEXT
		unloadBtn.Parent = setPage
		addCorner(unloadBtn, 5)
		addStroke(unloadBtn, 1, 0.5, COLOR_WALLHOP_ACCENT)
		trackConn(unloadBtn.MouseButton1Click:Connect(function()
			if type(terminateAll) == "function" then
				terminateAll()
			end
		end))
	end

	setTab(State.ActiveTab)
	refreshToggleButtons()
	applyUiTransparency()
	applyPanelLayout()
	rebuildEmoteWidgets()
end

local function healContainersIfWiped()
	if State.Terminated or healingContainers then
		return
	end
	local needGui = not ScreenGuiRef or ScreenGuiRef.Parent ~= guiParent
	local needFolder = not VisualFolder or VisualFolder.Parent ~= guiParent
	local needOverlay = not OverlayGui or OverlayGui.Parent ~= guiParent
	if not needGui and not needFolder and not needOverlay then
		return
	end
	healingContainers = true
	if needFolder or needOverlay then
		table.clear(PlayerVisuals)
		ensureVisualFolder()
		ensureOverlayGui()
		if State.Coin and State.CoinMaxCount > 0 then
			ensureCoinPool()
		end
	end
	if needGui then
		buildUi()
	end
	healingContainers = false
end

terminateAll = function()
	if State.Terminated then
		return
	end
	State.Terminated = true
	setWallHopEnabled(false)
	syncCharacterStats(true)
	applyLighting()
	table.clear(ActiveDrags)
	if ActiveEmoteTrack then
		pcall(function()
			ActiveEmoteTrack:Stop()
			ActiveEmoteTrack:Destroy()
		end)
		ActiveEmoteTrack = nil
	end
	for _, conn in ipairs(Connections) do
		if conn.Connected then
			pcall(function()
				conn:Disconnect()
			end)
		end
	end
	table.clear(Connections)
	for plr in pairs(PlayerConnections) do
		disconnectPlayerHooks(plr)
	end
	for plr in pairs(PlayerVisuals) do
		clearPlayerVisual(plr)
	end
	table.clear(CoinParts)
	table.clear(GunCandidates)
	clearCoinPool()
	clearGunVisuals()
	if WatcherEyeRuntime and WatcherEyeRuntime.editable then
		pcall(function()
			WatcherEyeRuntime.editable:Destroy()
		end)
	end
	WatcherEyeRuntime = nil
	if VisualFolder then VisualFolder:Destroy() VisualFolder = nil end
	if OverlayGui then OverlayGui:Destroy() OverlayGui = nil end
	if ScreenGuiRef then ScreenGuiRef:Destroy() ScreenGuiRef = nil end
	if env.UnloadAceEsp == terminateAll then
		env.UnloadAceEsp = nil
	end
end

env.UnloadAceEsp = terminateAll

for _, name in ipairs({ "TheWatcherGui", "AceEspGui", "TheWatcherVisuals", "AceEspVisuals", "TheWatcherOverlay", "AceEspOverlay" }) do
	local old = guiParent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

ensureVisualFolder()
ensureOverlayGui()
buildUi()
persistState()
hookChatListeners()
setWallHopEnabled(State.WallHop)
syncCharacterStats(false)
applyLighting()
if State.Coin and State.CoinMaxCount > 0 then
	ensureCoinPool()
end

for _, plr in ipairs(Players:GetPlayers()) do
	hookPlayer(plr)
end

trackConn(Players.PlayerAdded:Connect(hookPlayer))
trackConn(Players.PlayerRemoving:Connect(function(plr)
	disconnectPlayerHooks(plr)
	clearPlayerVisual(plr)
end))

trackConn(Workspace.ChildAdded:Connect(function(child)
	if State.Terminated then
		return
	end
	local n = child.Name:lower()
	if n:find("map") or n:find("coin") or n == "gundrop" or n:find("lobby") then
		scheduleWorldRescan(false)
	end
end))

trackConn(Workspace.ChildRemoved:Connect(function(child)
	if State.Terminated then
		return
	end
	local n = child.Name:lower()
	if n:find("map") or n:find("coin") or n == "gundrop" or n:find("lobby") then
		scheduleWorldRescan(true)
	end
end))

trackConn(Workspace.DescendantAdded:Connect(function(desc)
	if State.Terminated then
		return
	end
	trackCoin(desc)
	if isGunCandidate(desc) then
		GunCandidates[desc] = true
	end
end))

trackConn(Workspace.DescendantRemoving:Connect(function(desc)
	CoinParts[desc] = nil
	GunCandidates[desc] = nil
end))

trackConn(LocalPlayer.CharacterAdded:Connect(function()
	healContainersIfWiped()
	scheduleWorldRescan(false)
	task.defer(function()
		if not State.Terminated then
			syncCharacterStats(false)
		end
	end)
end))

trackConn(UserInputService.InputBegan:Connect(function(input, processed)
	if State.Terminated or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if State.ListeningForToggleKey then
		State.ListeningForToggleKey = false
		State.UiToggleKey = input.KeyCode
		refreshToggleButtons()
		persistState()
		return
	end
	if not processed and input.KeyCode == State.UiToggleKey then
		State.UiVisible = not State.UiVisible
		applyPanelLayout()
		persistState()
	end
end))

scheduleWorldRescan(true)

local coinSortTimer = 0
local gunFallbackTimer = 0
local healTimer = 0
local watcherClock = 0

trackConn(RunService.RenderStepped:Connect(function(dt)
	if State.Terminated then
		return
	end
	stepDrags()

	watcherClock += dt
	if FloatingWatcherBtn and FloatingWatcherBtn.Visible and WatcherEyeRuntime then
		local cycle = watcherClock % 4.8
		local blink = (cycle < 0.14) and math.sin((cycle / 0.14) * math.pi) or 0
		if WatcherEyeRuntime.mode == "editable" and (watcherClock - WatcherEyeRuntime.lastRedraw) >= 0.08 then
			WatcherEyeRuntime.lastRedraw = watcherClock
			rasterizeSmokeEye(WatcherEyeRuntime.editable, WatcherEyeRuntime.w, WatcherEyeRuntime.h, watcherClock, blink)
		elseif WatcherEyeRuntime.mode == "fallback" then
			WatcherEyeRuntime.iris.Size = UDim2.fromOffset(30, math.max(4, 30 * (1 - blink * 0.85)))
		end
	end

	if State.WallHop and WallHop.HoldingButton then
		performWallHop(State.WallHopMode == "V1")
	end
	stepWallHopFlick(dt)

	healTimer += dt
	if healTimer >= 0.5 then
		healTimer = 0
		healContainersIfWiped()
	end

	syncCharacterStats(false)

	local now = os.clock()
	local camera = Workspace.CurrentCamera
	local viewportSize = camera and camera.ViewportSize or Vector2.new(1920, 1080)
	local origin = Vector2.new(viewportSize.X * 0.5, viewportSize.Y)

	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local myPos = myRoot and myRoot.Position

	local knifeHolders = countKnifeHolders()
	local multiKnife = knifeHolders >= 2

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local v = ensurePlayerVisual(plr)
			if v then
				if (now - v.lastRoleCheck) >= ROLE_SCAN_INTERVAL then
					v.lastRoleCheck = now
					local r, lg = getPlayerRole(plr)
					v.role = r
					v.lostGun = lg
				end

				local isDead = (v.role == "Dead") or not hum or hum.Health <= 0 or not char or not char.Parent or not root
				local ghosted = State.GhostEsp and not isDead and isCharacterGhosted(char)

				local enabledForRole = false
				local color = ROLE_COLORS.Innocent
				if isDead then
					enabledForRole = State.Dead
					color = ROLE_COLORS.Dead
				elseif v.role == "Murderer" then
					enabledForRole = State.Murderer
					color = multiKnife and COLOR_WHITE or ROLE_COLORS.Murderer
				elseif v.role == "Sheriff" then
					enabledForRole = State.Sheriff
					color = v.lostGun and COLOR_WHITE or ROLE_COLORS.Sheriff
				else
					enabledForRole = State.Innocent
					color = ROLE_COLORS.Innocent
				end

				local showChams = enabledForRole and State.Chams
				local showOutlines = enabledForRole and State.Outlines
				v.highlight.Enabled = showChams or showOutlines
				v.highlight.FillColor = color
				v.highlight.OutlineColor = color
				v.highlight.FillTransparency = showChams and (ghosted and 0.78 or 0.42) or 1
				v.highlight.OutlineTransparency = showOutlines and 0.0 or 1

				v.billboard.Enabled = enabledForRole and State.Names
				if enabledForRole and State.Names then
					v.label.TextColor3 = color
					v.label.Text = isDead and (plr.DisplayName .. " [DEAD]") or plr.DisplayName
				end

				local screenPos, onScreen = nil, false
				if enabledForRole and camera and (State.Box or State.Lines) then
					screenPos, onScreen = camera:WorldToViewportPoint(root.Position)
					onScreen = onScreen and screenPos.Z > 0
				end

				if enabledForRole and State.Box and onScreen and camera then
					local topPos, topOk = camera:WorldToViewportPoint(root.Position + Vector3.new(0, 2.8, 0))
					local botPos, botOk = camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
					if topOk and botOk then
						local height = math.clamp(math.abs(botPos.Y - topPos.Y), 18, 420)
						local width = math.clamp(height * 0.62, 14, 300)
						v.boxFrame.Position = UDim2.fromOffset(screenPos.X - width * 0.5, topPos.Y)
						v.boxFrame.Size = UDim2.fromOffset(width, height)
						v.boxStroke.Color = color
						v.boxStroke.Transparency = ghosted and 0.45 or 0.05
						v.boxFrame.Visible = true
					else
						v.boxFrame.Visible = false
					end
				else
					v.boxFrame.Visible = false
				end

				if enabledForRole and State.Lines and onScreen then
					local target = Vector2.new(screenPos.X, screenPos.Y)
					local delta = target - origin
					local dist = delta.Magnitude
					local mid = (origin + target) * 0.5
					v.lineFrame.Size = UDim2.fromOffset(math.max(dist, 1), 1.5)
					v.lineFrame.Position = UDim2.fromOffset(mid.X, mid.Y)
					v.lineFrame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
					v.lineFrame.BackgroundColor3 = color
					v.lineFrame.BackgroundTransparency = ghosted and 0.55 or 0
					v.lineFrame.Visible = true
				else
					v.lineFrame.Visible = false
				end
			end
		end
	end

	if State.Gun then
		gunFallbackTimer += dt
		local allowFallback = gunFallbackTimer >= GUN_FALLBACK_INTERVAL
		if allowFallback then
			gunFallbackTimer = 0
		end
		local gunInst, gunPart = findDroppedGunPart(allowFallback)
		if gunInst and gunPart then
			ensureGunVisuals(gunInst, gunPart)
		else
			clearGunVisuals()
		end
	else
		gunFallbackTimer = 0
		clearGunVisuals()
	end

	if State.Coin and State.CoinMaxCount > 0 and myPos then
		ensureCoinPool()
		coinSortTimer += dt
		if coinSortTimer >= COIN_SORT_INTERVAL then
			coinSortTimer = 0
			local candidates = {}
			local maxDistSq = COIN_FULL_MAP_RANGE * COIN_FULL_MAP_RANGE

			for inst, part in pairs(CoinParts) do
				if not inst.Parent or not part or not part.Parent then
					CoinParts[inst] = nil
				else
					local d = part.Position - myPos
					local distSq = d.X * d.X + d.Y * d.Y + d.Z * d.Z
					if distSq <= maxDistSq then
						table.insert(candidates, { inst = inst, distSq = distSq })
					end
				end
			end

			table.sort(candidates, function(a, b)
				return a.distSq > b.distSq
			end)

			local limit = math.min(State.CoinMaxCount, #CoinPool)
			for i, hl in ipairs(CoinPool) do
				local entry = (i <= limit) and candidates[i] or nil
				if entry then
					hl.Adornee = entry.inst
					hl.Enabled = true
				else
					hl.Adornee = nil
					hl.Enabled = false
				end
			end
		end
	else
		for _, hl in ipairs(CoinPool) do
			hl.Enabled = false
			hl.Adornee = nil
		end
	end
end))
