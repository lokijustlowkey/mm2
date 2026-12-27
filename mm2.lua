local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetService = game:GetService("AssetService")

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

local ROLE_COLORS = {
	Murderer = Color3.fromRGB(235, 28, 38),
	Sheriff = Color3.fromRGB(28, 126, 255),
	Innocent = Color3.fromRGB(32, 235, 102),
}
local GUN_COLOR = Color3.fromRGB(32, 235, 102)
local COIN_COLOR = Color3.fromRGB(235, 214, 112)
local DEAD_CHAT_COLOR = Color3.fromRGB(175, 182, 194)
local SLEIGH_COLOR = Color3.fromRGB(210, 48, 56)

local PANEL_WIDTH = 276
local PANEL_HEIGHT = 550
local HEADER_HEIGHT = 44

local MAX_COIN_HIGHLIGHTS = 36
local COIN_MAX_DISTANCE_DEFAULT = 1500
local COIN_MAX_DISTANCE_MAX = 10000
local ROLE_SCAN_INTERVAL = 0.25
local COIN_SORT_INTERVAL = 0.25
local GUN_FALLBACK_INTERVAL = 0.75
local SLEIGH_SCAN_INTERVAL = 0.5
local SLEIGH_SPEED_MULT = 1.45

local WALK_SPEED_MIN = 16
local WALK_SPEED_MAX = 60
local WALK_SPEED_DEFAULT = 16

local DEFAULT_WALLHOP_POS = { 0.82, 0, 0.72, 0 }
local DEFAULT_WATCHER_POS = { 0.04, 0, 0.16, 0 }

local env = (getgenv and getgenv()) or _G
if type(env.UnloadAceEsp) == "function" then
	pcall(env.UnloadAceEsp)
end

local saved = type(env.AceEspSavedState) == "table" and env.AceEspSavedState or {}
local savedPos = type(saved.WallHopBtnPos) == "table" and saved.WallHopBtnPos or DEFAULT_WALLHOP_POS
local savedWatcherPos = type(saved.WatcherBtnPos) == "table" and saved.WatcherBtnPos or DEFAULT_WATCHER_POS
local savedMode = (saved.WallHopMode == "V1" or saved.WallHopMode == "V2") and saved.WallHopMode or "V2"

local State = {
	UiVisible = saved.UiVisible ~= false,
	Minimized = saved.Minimized == true,
	Terminated = false,
	Murderer = saved.Murderer ~= false,
	Sheriff = saved.Sheriff ~= false,
	Innocent = saved.Innocent ~= false,
	Chams = saved.Chams ~= false,
	Outlines = saved.Outlines ~= false,
	Names = saved.Names ~= false,
	Lines = saved.Lines == true,
	Box = saved.Box == true,
	Gun = saved.Gun ~= false,
	Coin = saved.Coin ~= false,
	CoinMaxDistance = math.clamp(tonumber(saved.CoinMaxDistance) or COIN_MAX_DISTANCE_DEFAULT, 50, COIN_MAX_DISTANCE_MAX),
	DeadChat = saved.DeadChat == true,
	Sleigh = saved.Sleigh == true,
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
}

local function persistState()
	env.AceEspSavedState = {
		UiVisible = State.UiVisible,
		Minimized = State.Minimized,
		Murderer = State.Murderer,
		Sheriff = State.Sheriff,
		Innocent = State.Innocent,
		Chams = State.Chams,
		Outlines = State.Outlines,
		Names = State.Names,
		Lines = State.Lines,
		Box = State.Box,
		Gun = State.Gun,
		Coin = State.Coin,
		CoinMaxDistance = State.CoinMaxDistance,
		DeadChat = State.DeadChat,
		Sleigh = State.Sleigh,
		WallHop = State.WallHop,
		WallHopMode = State.WallHopMode,
		WallHopBtnPos = {
			State.WallHopBtnPos[1],
			State.WallHopBtnPos[2],
			State.WallHopBtnPos[3],
			State.WallHopBtnPos[4],
		},
		WatcherBtnPos = {
			State.WatcherBtnPos[1],
			State.WatcherBtnPos[2],
			State.WatcherBtnPos[3],
			State.WatcherBtnPos[4],
		},
		WalkSpeedEnabled = State.WalkSpeedEnabled,
		WalkSpeed = State.WalkSpeed,
	}
end

local UI_TOGGLE_KEY = Enum.KeyCode.Delete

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
local TunedTools = {}
local VisualFolder = nil
local OverlayGui = nil
local GunBillboard = nil
local GunHighlight = nil
local ToggleButtons = {}
local WallHopModeBtnRef = nil
local WalkSpeedSliderRef = nil
local FloatingWallHopBtn = nil
local FloatingWallHopStroke = nil
local FloatingWatcherBtn = nil
local WatcherEyeRuntime = nil
local ScreenGuiRef = nil
local panelRef = nil
local listRef = nil
local layoutRef = nil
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

local function getPlayerRole(player)
	local attr = player:GetAttribute("Role")
	if type(attr) == "string" then
		local low = attr:lower()
		if low:find("murd") then
			return "Murderer"
		elseif low:find("sher") or low:find("hero") then
			return "Sheriff"
		elseif low:find("inno") then
			return "Innocent"
		end
	end

	local char = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")

	if containerHasTool(char, function(n)
		return n:find("knife") or n:find("blade") or n:find("murd")
	end) or containerHasTool(backpack, function(n)
		return n:find("knife") or n:find("blade") or n:find("murd")
	end) then
		return "Murderer"
	end

	if containerHasTool(char, function(n)
		return n:find("gun") or n:find("revolver") or n:find("pistol") or n:find("sher")
	end) or containerHasTool(backpack, function(n)
		return n:find("gun") or n:find("revolver") or n:find("pistol") or n:find("sher")
	end) then
		return "Sheriff"
	end

	if player.Team then
		local t = player.Team.Name:lower()
		if t:find("murd") then
			return "Murderer"
		elseif t:find("sher") or t:find("hero") then
			return "Sheriff"
		end
	end

	return "Innocent"
end

local function applySleighPassive()
	local isMurderer = getPlayerRole(LocalPlayer) == "Murderer"
	local active = State.Sleigh and isMurderer

	local containers = {
		LocalPlayer.Character,
		LocalPlayer:FindFirstChildOfClass("Backpack"),
	}

	for _, container in ipairs(containers) do
		if container then
			for _, item in ipairs(container:GetDescendants()) do
				if item:IsA("Tool") then
					local nameLow = item.Name:lower()
					if nameLow:find("knife") or nameLow:find("blade") or nameLow:find("throw") then
						if active then
							if not TunedTools[item] then
								TunedTools[item] = {
									cooldown = item:GetAttribute("Cooldown"),
									throwCooldown = item:GetAttribute("ThrowCooldown"),
									fireRate = item:GetAttribute("FireRate"),
								}
							end
							local base = TunedTools[item]
							pcall(function()
								if type(base.cooldown) == "number" then
									item:SetAttribute("Cooldown", base.cooldown / SLEIGH_SPEED_MULT)
								end
								if type(base.throwCooldown) == "number" then
									item:SetAttribute("ThrowCooldown", base.throwCooldown / SLEIGH_SPEED_MULT)
								end
								if type(base.fireRate) == "number" then
									item:SetAttribute("FireRate", base.fireRate * SLEIGH_SPEED_MULT)
								end
								for _, numVal in ipairs(item:GetDescendants()) do
									if numVal:IsA("NumberValue") then
										local n = numVal.Name:lower()
										if n:find("cooldown") or n:find("delay") then
											if numVal:GetAttribute("AceOrig") == nil then
												numVal:SetAttribute("AceOrig", numVal.Value)
											end
											numVal.Value = (numVal:GetAttribute("AceOrig") or numVal.Value) / SLEIGH_SPEED_MULT
										end
									end
								end
							end)
						else
							local base = TunedTools[item]
							if base then
								pcall(function()
									if type(base.cooldown) == "number" then
										item:SetAttribute("Cooldown", base.cooldown)
									end
									if type(base.throwCooldown) == "number" then
										item:SetAttribute("ThrowCooldown", base.throwCooldown)
									end
									if type(base.fireRate) == "number" then
										item:SetAttribute("FireRate", base.fireRate)
									end
									for _, numVal in ipairs(item:GetDescendants()) do
										if numVal:IsA("NumberValue") and numVal:GetAttribute("AceOrig") ~= nil then
											numVal.Value = numVal:GetAttribute("AceOrig")
										end
									end
								end)
							end
						end
					end
				end
			end
		end
	end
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

	local flickYaw = CFrame.Angles(0, math.rad(WallHop.FlickAngleDeg * sign), 0)
	local targetCF = CFrame.lookAt(Vector3.zero, away) * flickYaw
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
	local yaw = flick.StartYaw + deltaYaw * eased
	root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)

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
	local launchDir = (pushDir * 0.75 + flickDir * 0.25)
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

local function syncWalkSpeed(forceRestore)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	if forceRestore or not State.WalkSpeedEnabled or State.Terminated then
		if hum.WalkSpeed ~= WALK_SPEED_DEFAULT then
			hum.WalkSpeed = WALK_SPEED_DEFAULT
		end
		return
	end
	if hum.WalkSpeed ~= State.WalkSpeed then
		hum.WalkSpeed = State.WalkSpeed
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

	v = {
		highlight = hl,
		billboard = bb,
		label = lbl,
		boxFrame = boxFrame,
		boxStroke = boxStroke,
		lineFrame = lineFrame,
		role = getPlayerRole(player),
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
		local hl = CoinPool[i]
		if hl then
			hl:Destroy()
		end
		CoinPool[i] = nil
	end
end

local function clearGunVisuals()
	if GunHighlight then
		GunHighlight:Destroy()
		GunHighlight = nil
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
		bb.Size = UDim2.fromOffset(80, 26)
		bb.StudsOffset = Vector3.new(0, 1.6, 0)
		bb.Parent = folder

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.BorderSizePixel = 0
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 13
		lbl.Text = "GUN"
		lbl.TextColor3 = GUN_COLOR
		lbl.TextStrokeColor3 = COLOR_BG
		lbl.TextStrokeTransparency = 0.05
		lbl.Parent = bb
		GunBillboard = bb
	end
	GunBillboard.Adornee = adorneePart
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
		hl.FillTransparency = 0.25
		hl.OutlineTransparency = 0.0
		hl.Parent = folder
		GunHighlight = hl
	end
	GunHighlight.Adornee = target
	GunHighlight.Enabled = true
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
		local ny = (y - cy) / ry
		for x = 0, w - 1 do
			local nx = (x - cx) / rx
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

		local okContent = pcall(function()
			imgLabel.ImageContent = Content.fromObject(editable)
		end)
		if okContent then
			rasterizeSmokeEye(editable, W, H, 0, 0)
			WatcherEyeRuntime = {
				mode = "editable",
				editable = editable,
				w = W,
				h = H,
				lastRedraw = 0,
			}
			return
		end
		pcall(function()
			editable:Destroy()
		end)
	end

	local box = Instance.new("Frame")
	box.Name = "WatcherSmokeEyeFallback"
	box.Size = UDim2.fromScale(1, 1)
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Active = false
	box.Parent = parent

	local mist = Instance.new("Frame")
	mist.AnchorPoint = Vector2.new(0.5, 0.5)
	mist.Position = UDim2.fromScale(0.5, 0.5)
	mist.Size = UDim2.new(0.98, 0, 0.64, 0)
	mist.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
	mist.BackgroundTransparency = 0.25
	mist.BorderSizePixel = 0
	mist.Active = false
	mist.Parent = box
	addCorner(mist, 999)
	local mistStroke = addStroke(mist, 2.2, 0.25, Color3.fromRGB(220, 224, 232))

	local iris = Instance.new("Frame")
	iris.AnchorPoint = Vector2.new(0.5, 0.5)
	iris.Position = UDim2.fromScale(0.5, 0.5)
	iris.Size = UDim2.fromOffset(30, 30)
	iris.BackgroundColor3 = Color3.fromRGB(4, 4, 6)
	iris.BorderSizePixel = 0
	iris.Active = false
	iris.Parent = mist
	addCorner(iris, 999)
	addStroke(iris, 1.5, 0.35, Color3.fromRGB(190, 196, 206))

	WatcherEyeRuntime = {
		mode = "fallback",
		mist = mist,
		mistStroke = mistStroke,
		iris = iris,
	}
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
	if FloatingWallHopBtn then
		local active = State.WallHop == true
		FloatingWallHopBtn.Text = active and ("WALL HOP\n" .. State.WallHopMode .. " · ON") or ("WALL HOP\n" .. State.WallHopMode)
		FloatingWallHopBtn.BackgroundColor3 = active and Color3.fromRGB(28, 10, 13) or COLOR_BG
		FloatingWallHopBtn.BackgroundTransparency = active and 0.34 or 0.48
		FloatingWallHopBtn.TextColor3 = active and COLOR_WALLHOP_ACCENT or COLOR_TEXT
		if FloatingWallHopStroke then
			FloatingWallHopStroke.Color = active and COLOR_WALLHOP_ACCENT or COLOR_BORDER
			FloatingWallHopStroke.Transparency = active and 0.12 or 0.45
		end
	end
end

local function setToggle(key, val)
	if State.Terminated then
		return
	end
	State[key] = val
	if key == "Coin" then
		if val then
			ensureCoinPool()
		else
			for _, hl in ipairs(CoinPool) do
				hl.Enabled = false
				hl.Adornee = nil
			end
		end
	elseif key == "Sleigh" then
		applySleighPassive()
	elseif key == "WallHop" then
		setWallHopEnabled(val)
	elseif key == "WalkSpeedEnabled" then
		syncWalkSpeed(not val)
	end
	refreshToggleButtons()
	persistState()
end

local function cycleWallHopMode()
	if State.Terminated then
		return
	end
	State.WallHopMode = (State.WallHopMode == "V1") and "V2" or "V1"
	refreshToggleButtons()
	persistState()
end

local function applyPanelLayout()
	if State.Terminated or not panelRef or not listRef or not minBtnRef then
		return
	end
	local showMini = State.UiVisible and State.Minimized
	local showPanel = State.UiVisible and not State.Minimized

	panelRef.Visible = showPanel
	listRef.Visible = showPanel
	if FloatingWatcherBtn then
		FloatingWatcherBtn.Visible = showMini
	end

	if showPanel and layoutRef then
		task.defer(function()
			if not State.Terminated and listRef and layoutRef then
				listRef.CanvasSize = UDim2.fromOffset(0, math.max(layoutRef.AbsoluteContentSize.Y + 12, listRef.AbsoluteSize.Y + 1))
			end
		end)
	end
end

local function buildUi()
	if ScreenGuiRef and ScreenGuiRef.Parent == guiParent then
		return
	end
	table.clear(ToggleButtons)
	table.clear(ActiveDrags)
	WallHopModeBtnRef = nil
	WalkSpeedSliderRef = nil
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
	watcherBtn.Position = UDim2.new(
		State.WatcherBtnPos[1],
		State.WatcherBtnPos[2],
		State.WatcherBtnPos[3],
		State.WatcherBtnPos[4]
	)
	watcherBtn.BackgroundTransparency = 1
	watcherBtn.BorderSizePixel = 0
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
	wallBtn.Size = UDim2.fromOffset(78, 62)
	wallBtn.Position = UDim2.new(
		State.WallHopBtnPos[1],
		State.WallHopBtnPos[2],
		State.WallHopBtnPos[3],
		State.WallHopBtnPos[4]
	)
	wallBtn.BackgroundColor3 = COLOR_BG
	wallBtn.BackgroundTransparency = 0.48
	wallBtn.BorderSizePixel = 0
	wallBtn.Text = "WALL HOP\n" .. State.WallHopMode
	wallBtn.Font = Enum.Font.GothamBold
	wallBtn.TextSize = 11
	wallBtn.TextColor3 = COLOR_TEXT
	wallBtn.Active = true
	wallBtn.AutoButtonColor = false
	wallBtn.ZIndex = 20
	wallBtn.Parent = gui
	addCorner(wallBtn, 12)
	FloatingWallHopStroke = addStroke(wallBtn, 1.25, 0.45, COLOR_BORDER)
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

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -78, 1, 0)
	title.Position = UDim2.fromOffset(10, 0)
	title.BackgroundTransparency = 1
	title.Text = "THE WATCHER"
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 13
	title.TextColor3 = COLOR_TEXT
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Parent = header

	local minBtn = Instance.new("TextButton")
	minBtn.Name = "MinimizeButton"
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
	addStroke(minBtn, 1, 0.45, COLOR_BORDER)
	minBtnRef = minBtn

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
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
	addStroke(closeBtn, 1, 0.45, COLOR_BORDER)
	closeBtnRef = closeBtn

	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, -16, 1, -62)
	list.Position = UDim2.fromOffset(8, 56)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 5
	list.ScrollBarImageColor3 = COLOR_BORDER
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.fromOffset(0, 0)
	list.ClipsDescendants = true
	list.Parent = panel
	listRef = list

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	layoutRef = layout

	local listPad = Instance.new("UIPadding")
	listPad.PaddingRight = UDim.new(0, 4)
	listPad.PaddingBottom = UDim.new(0, 6)
	listPad.Parent = list

	trackConn(layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if not State.Terminated and not State.Minimized and listRef and layoutRef then
			listRef.CanvasSize = UDim2.fromOffset(0, math.max(layoutRef.AbsoluteContentSize.Y + 12, listRef.AbsoluteSize.Y + 1))
		end
	end))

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

	local function addToggleRow(labelText, key, accentColor, order)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BackgroundColor3 = COLOR_ROW
		row.BorderSizePixel = 0
		row.LayoutOrder = order
		row.Parent = list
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

	addToggleRow("Murderer", "Murderer", ROLE_COLORS.Murderer, 1)
	addToggleRow("Sheriff", "Sheriff", ROLE_COLORS.Sheriff, 2)
	addToggleRow("Innocent", "Innocent", ROLE_COLORS.Innocent, 3)
	addToggleRow("Chams", "Chams", COLOR_BORDER, 4)
	addToggleRow("Outlines", "Outlines", COLOR_BORDER, 5)
	addToggleRow("Names", "Names", COLOR_BORDER, 6)
	addToggleRow("Lines", "Lines", COLOR_BORDER, 7)
	addToggleRow("Box", "Box", COLOR_BORDER, 8)
	addToggleRow("GUN", "Gun", GUN_COLOR, 9)
	addToggleRow("Coin", "Coin", COIN_COLOR, 10)

	do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BackgroundColor3 = COLOR_ROW
		row.BorderSizePixel = 0
		row.LayoutOrder = 11
		row.Parent = list
		addCorner(row, 5)
		addStroke(row, 1, 0.72, COLOR_BORDER)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.56, -10, 1, 0)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = "Coin Cap (studs)"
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
		box.Text = tostring(State.CoinMaxDistance)
		box.Font = Enum.Font.GothamBold
		box.TextSize = 12
		box.TextColor3 = COLOR_TEXT
		box.Parent = row
		addCorner(box, 4)
		addStroke(box, 1, 0.55, COLOR_BORDER)

		trackConn(box.FocusLost:Connect(function()
			local n = tonumber(box.Text)
			if n and n > 0 then
				State.CoinMaxDistance = math.clamp(math.round(n), 50, COIN_MAX_DISTANCE_MAX)
			end
			box.Text = tostring(State.CoinMaxDistance)
			persistState()
		end))
	end

	addToggleRow("Dead Chat", "DeadChat", DEAD_CHAT_COLOR, 12)
	addToggleRow("Sleigh (Passive)", "Sleigh", SLEIGH_COLOR, 13)
	addToggleRow("Wall Hop", "WallHop", COLOR_WALLHOP_ACCENT, 14)

	do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 34)
		row.BackgroundColor3 = COLOR_ROW
		row.BorderSizePixel = 0
		row.LayoutOrder = 15
		row.Parent = list
		addCorner(row, 5)
		addStroke(row, 1, 0.72, COLOR_BORDER)

		local pip = Instance.new("Frame")
		pip.Size = UDim2.fromOffset(6, 16)
		pip.Position = UDim2.new(0, 8, 0.5, -8)
		pip.BackgroundColor3 = COLOR_WALLHOP_ACCENT
		pip.BorderSizePixel = 0
		pip.Parent = row
		addCorner(pip, 3)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -96, 1, 0)
		lbl.Position = UDim2.fromOffset(22, 0)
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
		addStroke(modeBtn, 1, 0.45, COLOR_BORDER)
		WallHopModeBtnRef = modeBtn

		trackConn(modeBtn.MouseButton1Click:Connect(cycleWallHopMode))
	end

	addToggleRow("WalkSpeed", "WalkSpeedEnabled", COLOR_BORDER, 16)

	do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 46)
		row.BackgroundColor3 = COLOR_ROW
		row.BorderSizePixel = 0
		row.LayoutOrder = 17
		row.Parent = list
		addCorner(row, 5)
		addStroke(row, 1, 0.72, COLOR_BORDER)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -16, 0, 18)
		lbl.Position = UDim2.fromOffset(10, 4)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextColor3 = COLOR_TEXT
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = "WalkSpeed: " .. tostring(State.WalkSpeed)
		lbl.Parent = row

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -20, 0, 8)
		track.Position = UDim2.fromOffset(10, 28)
		track.BackgroundColor3 = COLOR_BG
		track.BorderSizePixel = 0
		track.Parent = row
		addCorner(track, 4)
		addStroke(track, 1, 0.5, COLOR_BORDER)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new((State.WalkSpeed - WALK_SPEED_MIN) / (WALK_SPEED_MAX - WALK_SPEED_MIN), 0, 1, 0)
		fill.BackgroundColor3 = COLOR_ON
		fill.BorderSizePixel = 0
		fill.Parent = track
		addCorner(fill, 4)

		local sliding = false
		local function updateFromX(x)
			local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			local val = math.round(WALK_SPEED_MIN + alpha * (WALK_SPEED_MAX - WALK_SPEED_MIN))
			State.WalkSpeed = val
			local norm = (val - WALK_SPEED_MIN) / (WALK_SPEED_MAX - WALK_SPEED_MIN)
			fill.Size = UDim2.new(norm, 0, 1, 0)
			lbl.Text = "WalkSpeed: " .. tostring(val)
			syncWalkSpeed(false)
			persistState()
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

		WalkSpeedSliderRef = { label = lbl, fill = fill }
	end

	refreshToggleButtons()
	applyPanelLayout()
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
		if State.Coin then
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
	State.Sleigh = false
	applySleighPassive()
	setWallHopEnabled(false)
	syncWalkSpeed(true)
	table.clear(ActiveDrags)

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
	table.clear(TunedTools)
	clearCoinPool()
	clearGunVisuals()
	if WatcherEyeRuntime and WatcherEyeRuntime.editable then
		pcall(function()
			WatcherEyeRuntime.editable:Destroy()
		end)
	end
	WatcherEyeRuntime = nil
	if VisualFolder then
		VisualFolder:Destroy()
		VisualFolder = nil
	end
	if OverlayGui then
		OverlayGui:Destroy()
		OverlayGui = nil
	end
	if ScreenGuiRef then
		ScreenGuiRef:Destroy()
		ScreenGuiRef = nil
	end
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
applySleighPassive()
setWallHopEnabled(State.WallHop)
syncWalkSpeed(false)
if State.Coin then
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
	applySleighPassive()
	task.defer(function()
		if not State.Terminated then
			syncWalkSpeed(false)
		end
	end)
end))

trackConn(UserInputService.InputBegan:Connect(function(input)
	if State.Terminated or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if input.KeyCode == UI_TOGGLE_KEY then
		State.UiVisible = not State.UiVisible
		applyPanelLayout()
		persistState()
	end
end))

scheduleWorldRescan(true)

local coinSortTimer = 0
local gunFallbackTimer = 0
local healTimer = 0
local sleighTimer = 0
local watcherClock = 0

trackConn(RunService.RenderStepped:Connect(function(dt)
	if State.Terminated then
		return
	end

	stepDrags()

	watcherClock += dt
	if FloatingWatcherBtn and FloatingWatcherBtn.Visible and WatcherEyeRuntime then
		local cycle = watcherClock % 4.8
		local blink = 0
		if cycle < 0.14 then
			blink = math.sin((cycle / 0.14) * math.pi)
		end
		if WatcherEyeRuntime.mode == "editable" and (watcherClock - WatcherEyeRuntime.lastRedraw) >= 0.08 then
			WatcherEyeRuntime.lastRedraw = watcherClock
			rasterizeSmokeEye(
				WatcherEyeRuntime.editable,
				WatcherEyeRuntime.w,
				WatcherEyeRuntime.h,
				watcherClock,
				blink
			)
		elseif WatcherEyeRuntime.mode == "fallback" then
			local pulse = 0.5 + 0.5 * math.sin(watcherClock * 1.8)
			WatcherEyeRuntime.mistStroke.Transparency = 0.18 + pulse * 0.25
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

	sleighTimer += dt
	if sleighTimer >= SLEIGH_SCAN_INTERVAL then
		sleighTimer = 0
		applySleighPassive()
	end

	syncWalkSpeed(false)

	local now = os.clock()
	local camera = Workspace.CurrentCamera
	local viewportSize = camera and camera.ViewportSize or Vector2.new(1920, 1080)
	local origin = Vector2.new(viewportSize.X * 0.5, viewportSize.Y)

	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local myPos = myRoot and myRoot.Position

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local v = ensurePlayerVisual(plr)
			if v then
				if (now - v.lastRoleCheck) >= ROLE_SCAN_INTERVAL then
					v.lastRoleCheck = now
					v.role = getPlayerRole(plr)
				end
				local isAlive = hum ~= nil and hum.Health > 0 and char.Parent ~= nil and root ~= nil
				local enabledForRole = State[v.role] == true
				local active = isAlive and enabledForRole
				local color = ROLE_COLORS[v.role] or ROLE_COLORS.Innocent

				local showChams = active and State.Chams
				local showOutlines = active and State.Outlines
				v.highlight.Enabled = showChams or showOutlines
				v.highlight.FillColor = color
				v.highlight.OutlineColor = color
				v.highlight.FillTransparency = showChams and 0.42 or 1
				v.highlight.OutlineTransparency = showOutlines and 0.0 or 1

				v.billboard.Enabled = active and State.Names
				if active and State.Names then
					v.label.TextColor3 = color
					v.label.Text = plr.DisplayName
				end

				local screenPos, onScreen = nil, false
				if active and camera and (State.Box or State.Lines) then
					screenPos, onScreen = camera:WorldToViewportPoint(root.Position)
					onScreen = onScreen and screenPos.Z > 0
				end

				if active and State.Box and onScreen and camera then
					local topPos, topOk = camera:WorldToViewportPoint(root.Position + Vector3.new(0, 2.8, 0))
					local botPos, botOk = camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
					if topOk and botOk then
						local height = math.clamp(math.abs(botPos.Y - topPos.Y), 18, 420)
						local width = math.clamp(height * 0.62, 14, 300)
						v.boxFrame.Position = UDim2.fromOffset(screenPos.X - width * 0.5, topPos.Y)
						v.boxFrame.Size = UDim2.fromOffset(width, height)
						v.boxStroke.Color = color
						v.boxFrame.Visible = true
					else
						v.boxFrame.Visible = false
					end
				else
					v.boxFrame.Visible = false
				end

				if active and State.Lines and onScreen then
					local target = Vector2.new(screenPos.X, screenPos.Y)
					local delta = target - origin
					local dist = delta.Magnitude
					local mid = (origin + target) * 0.5
					v.lineFrame.Size = UDim2.fromOffset(math.max(dist, 1), 1.5)
					v.lineFrame.Position = UDim2.fromOffset(mid.X, mid.Y)
					v.lineFrame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
					v.lineFrame.BackgroundColor3 = color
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

	if State.Coin and myPos then
		ensureCoinPool()
		coinSortTimer += dt
		if coinSortTimer >= COIN_SORT_INTERVAL then
			coinSortTimer = 0
			local nearest = {}
			local maxDistSq = State.CoinMaxDistance * State.CoinMaxDistance

			for inst, part in pairs(CoinParts) do
				if not inst.Parent or not part or not part.Parent then
					CoinParts[inst] = nil
				else
					local d = part.Position - myPos
					local distSq = d.X * d.X + d.Y * d.Y + d.Z * d.Z
					if distSq <= maxDistSq then
						table.insert(nearest, { inst = inst, distSq = distSq })
					end
				end
			end

			table.sort(nearest, function(a, b)
				return a.distSq < b.distSq
			end)

			for i, hl in ipairs(CoinPool) do
				local entry = nearest[i]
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
