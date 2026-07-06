local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")

-- ==========================================
-- ЗБЕРЕЖЕННЯ ОРИГІНАЛЬНИХ НАЛАШТУВАНЬ
-- ==========================================
local originalSpeed = 16
local originalJumpPower = 50
local originalUseJumpPower = true

local function saveOriginals()
	local char = player.Character
	if char and char:FindFirstChildOfClass("Humanoid") then
		originalSpeed = char:FindFirstChildOfClass("Humanoid").WalkSpeed
		originalJumpPower = char:FindFirstChildOfClass("Humanoid").JumpPower
		originalUseJumpPower = char:FindFirstChildOfClass("Humanoid").UseJumpPower
	end
end
saveOriginals()

-- Очищення попередніх версій
if CoreGui:FindFirstChild("QuantumDeltaHub") then
	CoreGui.QuantumDeltaHub:Destroy()
elseif player:WaitForChild("PlayerGui"):FindFirstChild("QuantumDeltaHub") then
	player.PlayerGui.QuantumDeltaHub:Destroy()
end

-- ==========================================
-- ОСНОВНЕ СТВОРЕННЯ GUI
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "QuantumDeltaHub"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 9999999 
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local success, _ = pcall(function() screenGui.Parent = CoreGui end)
if not success then
	screenGui.Parent = player:WaitForChild("PlayerGui")
end

-- ЗБІЛЬШЕНО РОЗМІР ВІКНА ДЛЯ ЗРУЧНОСТІ
local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 400, 0, 240) 
mainFrame.Position = UDim2.new(0.5, -200, 0.5, -120) 
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true 

local mainCorner = Instance.new("UICorner", mainFrame)
mainCorner.CornerRadius = UDim.new(0, 5) 

local mainStroke = Instance.new("UIStroke", mainFrame)
mainStroke.Color = Color3.fromRGB(255, 170, 0)
mainStroke.Thickness = 2 

-- ==========================================
-- ВЕРХНЯ ПАНЕЛЬ (TOPBAR)
-- ==========================================
local topBar = Instance.new("Frame", mainFrame)
topBar.Size = UDim2.new(1, 0, 0, 20) 
topBar.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
topBar.BorderSizePixel = 0
local topCorner = Instance.new("UICorner", topBar)
topCorner.CornerRadius = UDim.new(0, 5)

local topFix = Instance.new("Frame", topBar)
topFix.Size = UDim2.new(1, 0, 0, 7)
topFix.Position = UDim2.new(0, 0, 1, -7)
topFix.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
topFix.BorderSizePixel = 0

local title = Instance.new("TextLabel", topBar)
title.Size = UDim2.new(0.6, 0, 1, 0)
title.Position = UDim2.new(0.04, 0, 0, 0)
title.Text = "HYPER DELTA HUB"
title.Font = Enum.Font.GothamBold
title.TextColor3 = Color3.fromRGB(255, 170, 0)
title.TextScaled = true 
title.TextXAlignment = Enum.TextXAlignment.Left
title.BackgroundTransparency = 1

local closeBtn = Instance.new("TextButton", topBar)
closeBtn.Size = UDim2.new(0, 20, 0, 20)
closeBtn.Position = UDim2.new(1, -20, 0, 0)
closeBtn.Text = "×"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextScaled = true
closeBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
closeBtn.BackgroundTransparency = 1
closeBtn.ZIndex = 5

local minBtn = Instance.new("TextButton", topBar)
minBtn.Size = UDim2.new(0, 20, 0, 20)
minBtn.Position = UDim2.new(1, -40, 0, 0)
minBtn.Text = "-"
minBtn.Font = Enum.Font.GothamBold
minBtn.TextScaled = true
minBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
minBtn.BackgroundTransparency = 1
minBtn.ZIndex = 5

local minimized = false
local contentContainer = Instance.new("Frame", mainFrame)
contentContainer.Size = UDim2.new(1, 0, 1, -20)
contentContainer.Position = UDim2.new(0, 0, 0, 20)
contentContainer.BackgroundTransparency = 1

minBtn.Activated:Connect(function()
	minimized = not minimized
	contentContainer.Visible = not minimized
	mainFrame.Size = minimized and UDim2.new(0, 400, 0, 20) or UDim2.new(0, 400, 0, 240)
end)

-- ==========================================
-- БОКОВЕ МЕНЮ ТА ВКЛАДКИ (ДВОКОЛОНКОВЕ ДЛЯ ЗРУЧНОСТІ)
-- ==========================================
local sidebar = Instance.new("ScrollingFrame", contentContainer)
sidebar.Size = UDim2.new(0, 140, 1, 0) -- РОЗШИРЕНО БОКОВЕ МЕНЮ
sidebar.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
sidebar.BorderSizePixel = 0
sidebar.ScrollBarThickness = 2
sidebar.ScrollBarImageColor3 = Color3.fromRGB(255, 170, 0)
sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)

-- ВИКОРИСТАННЯ GRID ДЛЯ 2 КОЛОНОК
local sidebarList = Instance.new("UIGridLayout", sidebar)
sidebarList.SortOrder = Enum.SortOrder.LayoutOrder
sidebarList.CellSize = UDim2.new(0.5, -4, 0, 27)
sidebarList.CellPadding = UDim2.new(0, 4, 0, 4)

sidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	sidebar.CanvasSize = UDim2.new(0, 0, 0, sidebarList.AbsoluteContentSize.Y + 10)
end)

local framesContainer = Instance.new("Frame", contentContainer)
framesContainer.Size = UDim2.new(1, -140, 1, 0)
framesContainer.Position = UDim2.new(0, 140, 0, 0)
framesContainer.BackgroundTransparency = 1

local tabs = {}

local function createTab(name, order)
	local btn = Instance.new("TextButton", sidebar)
	btn.Text = name
	btn.Font = Enum.Font.GothamSemibold
	btn.TextScaled = true 
	btn.TextColor3 = Color3.fromRGB(200, 200, 200)
	btn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	btn.BorderSizePixel = 0
	btn.LayoutOrder = order

	local frame = Instance.new("Frame", framesContainer)
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.BackgroundTransparency = 1
	frame.Visible = false
	
	tabs[name] = {Button = btn, Frame = frame}

	btn.Activated:Connect(function()
		for tName, tData in pairs(tabs) do
			tData.Frame.Visible = (tName == name)
			tData.Button.TextColor3 = (tName == name) and Color3.fromRGB(255, 170, 0) or Color3.fromRGB(200, 200, 200)
			tData.Button.BackgroundColor3 = (tName == name) and Color3.fromRGB(40, 40, 45) or Color3.fromRGB(30, 30, 35)
		end
	end)
	
	return frame
end

-- ==========================================
-- ДОПОМІЖНІ ФУНКЦІЇ ДЛЯ UI
-- ==========================================
local function createButton(parent, text, pos, size, color, callback)
	local btn = Instance.new("TextButton", parent)
	btn.Size = size
	btn.Position = pos
	btn.Text = text
	btn.Font = Enum.Font.GothamBold
	btn.TextScaled = true 
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.BackgroundColor3 = color
	local corner = Instance.new("UICorner", btn)
	corner.CornerRadius = UDim.new(0, 3)
	btn.Activated:Connect(callback)
	return btn
end

local function createTextBox(parent, placeholder, text, pos, size)
	local box = Instance.new("TextBox", parent)
	box.Size = size
	box.Position = pos
	box.PlaceholderText = placeholder
	box.Text = text
	box.Font = Enum.Font.Gotham
	box.TextScaled = true
	box.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
	box.TextColor3 = Color3.new(1, 1, 1)
	local corner = Instance.new("UICorner", box)
	corner.CornerRadius = UDim.new(0, 3)
	return box
end

-- ==========================================
-- СТВОРЕННЯ ВКЛАДОК
-- ==========================================
local tab1 = createTab("Light", 1)
local tab2 = createTab("Jump", 2)
local tab3 = createTab("TP WP", 3)
local tab4 = createTab("Plrs", 4)
local tab5 = createTab("Spec", 5) 
local tab6 = createTab("TP For", 6)
local tab7 = createTab("Games", 7)
local tab8 = createTab("Speed", 8)
local tab9 = createTab("J Power", 9)
local tab10 = createTab("Fly", 10)
local tab11 = createTab("Noclip", 11)
local tab12 = createTab("TP Time", 12)

tabs["Light"].Button.TextColor3 = Color3.fromRGB(255, 170, 0)
tabs["Light"].Frame.Visible = true

-- ВМІСТ ВКЛАДОК ЗАЛИШАЄТЬСЯ ТАКИМ САМИМ КРІМ ВКЛАДКИ 10 (FLY)

-- ==========================================
-- TAB 1: LIGHTING 
-- ==========================================
local originalAmbient = Lighting.Ambient
local originalOutdoorAmbient = Lighting.OutdoorAmbient
local originalFogEnd = Lighting.FogEnd

local lightFolder = rootPart:FindFirstChild("UltraZoneLights") or Instance.new("Folder")
lightFolder.Name = "UltraZoneLights"
lightFolder.Parent = rootPart
lightFolder:ClearAllChildren()

for i = 1, 6 do
	local light = Instance.new("PointLight")
	light.Range = 60
	light.Brightness = 28 * i
	light.Shadows = false
	light.Enabled = false
	light.Parent = lightFolder
end

local function toggleLight(state)
	for _, light in ipairs(lightFolder:GetChildren()) do
		if light:IsA("PointLight") then light.Enabled = state end
	end
	if state then
		Lighting.Ambient = Color3.fromRGB(255, 255, 255)
		Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
		Lighting.FogEnd = 999999
	else
		Lighting.Ambient = originalAmbient
		Lighting.OutdoorAmbient = originalOutdoorAmbient
		Lighting.FogEnd = originalFogEnd
	end
end

createButton(tab1, "ON", UDim2.new(0.1, 0, 0.38, 0), UDim2.new(0.35, 0, 0.24, 0), Color3.fromRGB(200, 120, 0), function() toggleLight(true) end)
createButton(tab1, "OFF", UDim2.new(0.55, 0, 0.38, 0), UDim2.new(0.35, 0, 0.24, 0), Color3.fromRGB(150, 30, 40), function() toggleLight(false) end)

-- ==========================================
-- TAB 2: INF JUMP 
-- ==========================================
local infJumpLabel = Instance.new("TextLabel", tab2)
infJumpLabel.Size = UDim2.new(1, 0, 0.22, 0)
infJumpLabel.Position = UDim2.new(0, 0, 0.1, 0)
infJumpLabel.Text = "Inf jump"
infJumpLabel.Font = Enum.Font.GothamBold
infJumpLabel.TextScaled = true
infJumpLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
infJumpLabel.BackgroundTransparency = 1

local infJumpState = false
local infJumpConnection = nil
local infJumpBtn = createButton(tab2, "ON", UDim2.new(0.3, 0, 0.38, 0), UDim2.new(0.4, 0, 0.28, 0), Color3.fromRGB(200, 50, 50), function() end)

infJumpBtn.Activated:Connect(function()
	infJumpState = not infJumpState
	if infJumpState then
		infJumpBtn.Text = "OFF"
		infJumpBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
		infJumpConnection = UserInputService.JumpRequest:Connect(function()
			if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
				player.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end)
	else
		infJumpBtn.Text = "ON"
		infJumpBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
		if infJumpConnection then infJumpConnection:Disconnect() infJumpConnection = nil end
	end
end)

-- ==========================================
-- TAB 3: WAYPOINTS (TELEPORT)
-- ==========================================
local wpNameInput = createTextBox(tab3, "Name", "", UDim2.new(0.05, 0, 0.05, 0), UDim2.new(0.6, 0, 0.16, 0))
local wpSaveBtn = createButton(tab3, "Save", UDim2.new(0.7, 0, 0.05, 0), UDim2.new(0.25, 0, 0.16, 0), Color3.fromRGB(50, 150, 200), function() end)

local wpScroll = Instance.new("ScrollingFrame", tab3)
wpScroll.Size = UDim2.new(0.9, 0, 0.5, 0)
wpScroll.Position = UDim2.new(0.05, 0, 0.26, 0)
wpScroll.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
wpScroll.ScrollBarThickness = 3 
local wpListLayout = Instance.new("UIListLayout", wpScroll)
wpListLayout.Padding = UDim.new(0, 3)

local wpTeleportBtn = createButton(tab3, "Teleport", UDim2.new(0.05, 0, 0.8, 0), UDim2.new(0.9, 0, 0.16, 0), Color3.fromRGB(200, 120, 0), function() end)

local savedWaypoints = {}
local selectedWaypoint = nil
local wpUIElements = {}

local confirmFrame = Instance.new("Frame", tab3)
confirmFrame.Size = UDim2.new(0.8, 0, 0.6, 0)
confirmFrame.Position = UDim2.new(0.1, 0, 0.2, 0)
confirmFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
confirmFrame.Visible = false
confirmFrame.ZIndex = 10
local confirmLabel = Instance.new("TextLabel", confirmFrame)
confirmLabel.Size = UDim2.new(1, 0, 0.4, 0)
confirmLabel.Text = "Are you sure?"
confirmLabel.Font = Enum.Font.GothamBold
confirmLabel.TextColor3 = Color3.new(1,1,1)
confirmLabel.TextScaled = true
confirmLabel.BackgroundTransparency = 1
confirmLabel.ZIndex = 10

local confirmTarget = nil
local btnYes = createButton(confirmFrame, "Yes", UDim2.new(0.1, 0, 0.55, 0), UDim2.new(0.35, 0, 0.3, 0), Color3.fromRGB(50, 200, 50), function()
	if confirmTarget and wpUIElements[confirmTarget] then
		wpUIElements[confirmTarget]:Destroy()
		savedWaypoints[confirmTarget] = nil
		if selectedWaypoint == confirmTarget then selectedWaypoint = nil end
	end
	confirmFrame.Visible = false
end)
btnYes.ZIndex = 10

local btnNo = createButton(confirmFrame, "No", UDim2.new(0.55, 0, 0.55, 0), UDim2.new(0.35, 0, 0.3, 0), Color3.fromRGB(200, 50, 50), function() confirmFrame.Visible = false end)
btnNo.ZIndex = 10

local function refreshWaypointSelection()
	for name, item in pairs(wpUIElements) do
		item.BackgroundColor3 = (name == selectedWaypoint) and Color3.fromRGB(60, 60, 70) or Color3.fromRGB(35, 35, 40)
	end
end

wpSaveBtn.Activated:Connect(function()
	local name = wpNameInput.Text
	if name ~= "" and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
		if savedWaypoints[name] then return end
		savedWaypoints[name] = player.Character.HumanoidRootPart.CFrame
		
		local item = Instance.new("TextButton", wpScroll)
		item.Size = UDim2.new(1, -8, 0, 24) 
		item.Text = " " .. name
		item.TextXAlignment = Enum.TextXAlignment.Left
		item.Font = Enum.Font.Gotham
		item.TextScaled = true
		item.TextColor3 = Color3.new(1, 1, 1)
		item.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
		
		local delBtn = Instance.new("TextButton", item)
		delBtn.Size = UDim2.new(0, 24, 1, 0)
		delBtn.Position = UDim2.new(1, -24, 0, 0)
		delBtn.Text = "×"
		delBtn.Font = Enum.Font.GothamBold
		delBtn.TextScaled = true
		delBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
		delBtn.BackgroundTransparency = 1
		
		wpUIElements[name] = item
		wpScroll.CanvasSize = UDim2.new(0, 0, 0, wpListLayout.AbsoluteContentSize.Y)
		
		item.Activated:Connect(function() selectedWaypoint = name refreshWaypointSelection() end)
		delBtn.Activated:Connect(function() confirmTarget = name confirmFrame.Visible = true end)
		wpNameInput.Text = ""
	end
end)

wpTeleportBtn.Activated:Connect(function()
	if selectedWaypoint and savedWaypoints[selectedWaypoint] and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
		player.Character.HumanoidRootPart.CFrame = savedWaypoints[selectedWaypoint]
	end
end)

-- ==========================================
-- TAB 4 (PLAYERS) & TAB 5 (SPECTATE)
-- ==========================================
local plrScroll = Instance.new("ScrollingFrame", tab4)
plrScroll.Size = UDim2.new(0.9, 0, 0.48, 0)
plrScroll.Position = UDim2.new(0.05, 0, 0.05, 0)
plrScroll.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
plrScroll.ScrollBarThickness = 3
local plrListLayout = Instance.new("UIListLayout", plrScroll)
plrListLayout.Padding = UDim.new(0, 3)

local specScroll = Instance.new("ScrollingFrame", tab5)
specScroll.Size = UDim2.new(0.9, 0, 0.65, 0)
specScroll.Position = UDim2.new(0.05, 0, 0.05, 0)
specScroll.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
specScroll.ScrollBarThickness = 3
local specListLayout = Instance.new("UIListLayout", specScroll)
specListLayout.Padding = UDim.new(0, 3)

local selectedTpPlayer = nil
local selectedSpecPlayer = nil
local tpUIElements = {}
local specUIElements = {}

local function refreshTpSelection()
	for name, item in pairs(tpUIElements) do
		item.BackgroundColor3 = (name == selectedTpPlayer) and Color3.fromRGB(60, 60, 70) or Color3.fromRGB(35, 35, 40)
	end
end

local function refreshSpecSelection()
	for name, item in pairs(specUIElements) do
		item.BackgroundColor3 = (name == selectedSpecPlayer) and Color3.fromRGB(60, 60, 70) or Color3.fromRGB(35, 35, 40)
	end
end

local function updatePlayerLists()
	for _, child in ipairs(plrScroll:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
	for _, child in ipairs(specScroll:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
	
	tpUIElements = {}
	specUIElements = {}
	
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			local tpItem = Instance.new("TextButton", plrScroll)
			tpItem.Size = UDim2.new(1, -8, 0, 24)
			tpItem.Text = " " .. p.Name
			tpItem.TextXAlignment = Enum.TextXAlignment.Left
			tpItem.Font = Enum.Font.Gotham
			tpItem.TextScaled = true
			tpItem.TextColor3 = Color3.new(1, 1, 1)
			tpItem.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
			tpUIElements[p.Name] = tpItem
			tpItem.Activated:Connect(function() selectedTpPlayer = p.Name refreshTpSelection() end)
			
			local specItem = Instance.new("TextButton", specScroll)
			specItem.Size = UDim2.new(1, -8, 0, 24)
			specItem.Text = " " .. p.Name
			specItem.TextXAlignment = Enum.TextXAlignment.Left
			specItem.Font = Enum.Font.Gotham
			specItem.TextScaled = true
			specItem.TextColor3 = Color3.new(1, 1, 1)
			specItem.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
			specUIElements[p.Name] = specItem
			specItem.Activated:Connect(function() selectedSpecPlayer = p.Name refreshSpecSelection() end)
		end
	end
	plrScroll.CanvasSize = UDim2.new(0, 0, 0, plrListLayout.AbsoluteContentSize.Y)
	specScroll.CanvasSize = UDim2.new(0, 0, 0, specListLayout.AbsoluteContentSize.Y)
end

Players.PlayerAdded:Connect(updatePlayerLists)
Players.PlayerRemoving:Connect(updatePlayerLists)
updatePlayerLists()

local tpBehindBtn, tpFarBehindBtn, tpAboveBtn, tpUnderBtn, focusHeadBtn
local activeTeleport = nil
local teleportConnection = nil
local isFocusingHead = false
local focusHeadConnection = nil

local function stopFocusingHead()
	isFocusingHead = false
	if focusHeadBtn then focusHeadBtn.Text = "Focus Head" focusHeadBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80) end
	if focusHeadConnection then focusHeadConnection:Disconnect() focusHeadConnection = nil end
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
		workspace.CurrentCamera.CameraSubject = player.Character:FindFirstChildOfClass("Humanoid")
	end
end

local function stopTeleporting()
	if teleportConnection then teleportConnection:Disconnect() teleportConnection = nil end
	activeTeleport = nil
	if tpBehindBtn then tpBehindBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80) end
	if tpFarBehindBtn then tpFarBehindBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80) end
	if tpAboveBtn then tpAboveBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80) end
	if tpUnderBtn then tpUnderBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80) end
end

local function startTeleporting(mode, btn)
	stopTeleporting() 
	activeTeleport = mode
	btn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)

	teleportConnection = RunService.Heartbeat:Connect(function()
		local target = Players:FindFirstChild(selectedTpPlayer or "")
		if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			local targetCFrame = target.Character.HumanoidRootPart.CFrame
			if mode == "Behind" then player.Character.HumanoidRootPart.CFrame = targetCFrame * CFrame.new(0, 0, 2.5)
			elseif mode == "FarBehind" then player.Character.HumanoidRootPart.CFrame = targetCFrame * CFrame.new(0, 0, 15)
			elseif mode == "Above" then player.Character.HumanoidRootPart.CFrame = targetCFrame * CFrame.new(0, 10, 0)
			elseif mode == "Under" then
				player.Character.HumanoidRootPart.CFrame = targetCFrame * CFrame.new(0, -3.5, 0)
				for _, part in ipairs(player.Character:GetChildren()) do
					if part:IsA("BasePart") then part.CanCollide = true end
				end
			end
		end
	end)
end

tpBehindBtn = createButton(tab4, "Behind", UDim2.new(0.05, 0, 0.56, 0), UDim2.new(0.42, 0, 0.13, 0), Color3.fromRGB(70, 70, 80), function() if activeTeleport == "Behind" then stopTeleporting() else startTeleporting("Behind", tpBehindBtn) end end)
tpFarBehindBtn = createButton(tab4, "Far Away", UDim2.new(0.53, 0, 0.56, 0), UDim2.new(0.42, 0, 0.13, 0), Color3.fromRGB(70, 70, 80), function() if activeTeleport == "FarBehind" then stopTeleporting() else startTeleporting("FarBehind", tpFarBehindBtn) end end)
tpAboveBtn = createButton(tab4, "Above", UDim2.new(0.05, 0, 0.71, 0), UDim2.new(0.42, 0, 0.13, 0), Color3.fromRGB(70, 70, 80), function() if activeTeleport == "Above" then stopTeleporting() else startTeleporting("Above", tpAboveBtn) end end)
tpUnderBtn = createButton(tab4, "Under", UDim2.new(0.53, 0, 0.71, 0), UDim2.new(0.42, 0, 0.13, 0), Color3.fromRGB(70, 70, 80), function() if activeTeleport == "Under" then stopTeleporting() else startTeleporting("Under", tpUnderBtn) end end)

focusHeadBtn = createButton(tab4, "Focus", UDim2.new(0.05, 0, 0.86, 0), UDim2.new(0.9, 0, 0.13, 0), Color3.fromRGB(70, 70, 80), function()
	if isFocusingHead then stopFocusingHead() else
		local target = Players:FindFirstChild(selectedTpPlayer or "")
		if target then
			isFocusingHead = true focusHeadBtn.Text = "Stop" focusHeadBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50) 
			focusHeadConnection = RunService.RenderStepped:Connect(function()
				local t = Players:FindFirstChild(selectedTpPlayer or "")
				local localHead = player.Character and player.Character:FindFirstChild("Head")
				if t and t.Character and t.Character:FindFirstChild("Head") and localHead then
					workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
					workspace.CurrentCamera.CFrame = CFrame.lookAt(localHead.Position, t.Character.Head.Position)
				else
					workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
					if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then workspace.CurrentCamera.CameraSubject = player.Character:FindFirstChildOfClass("Humanoid") end
				end
			end)
		end
	end
end)

-- ==========================================
-- TAB 5: SPECTATE
-- ==========================================
local spectateBtn = createButton(tab5, "Spectate", UDim2.new(0.05, 0, 0.74, 0), UDim2.new(0.9, 0, 0.22, 0), Color3.fromRGB(150, 100, 200), function() end)
local isSpectating = false
local spectateConnection = nil

local function stopSpectating()
	isSpectating = false spectateBtn.Text = "Spectate" spectateBtn.BackgroundColor3 = Color3.fromRGB(150, 100, 200)
	if spectateConnection then spectateConnection:Disconnect() spectateConnection = nil end
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then workspace.CurrentCamera.CameraSubject = player.Character:FindFirstChildOfClass("Humanoid") end
end

spectateBtn.Activated:Connect(function()
	if isSpectating then stopSpectating() else
		local target = Players:FindFirstChild(selectedSpecPlayer or "")
		if target then
			isSpectating = true spectateBtn.Text = "Stop Spectating" spectateBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50) 
			spectateConnection = RunService.Heartbeat:Connect(function()
				local t = Players:FindFirstChild(selectedSpecPlayer or "")
				if t and t.Character then
					local humanoid = t.Character:FindFirstChildOfClass("Humanoid")
					if humanoid then
						workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
						if workspace.CurrentCamera.CameraSubject ~= humanoid then workspace.CurrentCamera.CameraSubject = humanoid end
					end
				else stopSpectating() end
			end)
		end
	end
end)

-- ==========================================
-- TAB 6: TP FORWARD
-- ==========================================
local tpForLabel = Instance.new("TextLabel", tab6)
tpForLabel.Size = UDim2.new(0.9, 0, 0.22, 0)
tpForLabel.Position = UDim2.new(0.05, 0, 0.08, 0)
tpForLabel.Text = "Teleport Forward"
tpForLabel.Font = Enum.Font.GothamBold
tpForLabel.TextScaled = true
tpForLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
tpForLabel.BackgroundTransparency = 1

local studsInput = createTextBox(tab6, "Enter studs...", "", UDim2.new(0.05, 0, 0.35, 0), UDim2.new(0.9, 0, 0.22, 0))

createButton(tab6, "Teleport", UDim2.new(0.05, 0, 0.68, 0), UDim2.new(0.9, 0, 0.24, 0), Color3.fromRGB(200, 120, 0), function()
	local studs = tonumber(studsInput.Text)
	if studs and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
		local hrp = player.Character.HumanoidRootPart
		hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -studs)
	end
end)

-- ==========================================
-- TAB 7: GAMES & AUTOSHOT RIVALS
-- ==========================================
local gamesScroll = Instance.new("ScrollingFrame", tab7)
gamesScroll.Size = UDim2.new(0.94, 0, 0.9, 0)
gamesScroll.Position = UDim2.new(0.03, 0, 0.05, 0)
gamesScroll.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
gamesScroll.BackgroundTransparency = 1
gamesScroll.ScrollBarThickness = 3
local gamesListLayout = Instance.new("UIListLayout", gamesScroll)
gamesListLayout.Padding = UDim.new(0, 4)
gamesListLayout.SortOrder = Enum.SortOrder.LayoutOrder

local autoshotBtn = Instance.new("TextButton", gamesScroll)
autoshotBtn.Size = UDim2.new(1, -6, 0, 36) 
autoshotBtn.Text = "Autoshot Rivals: OFF"
autoshotBtn.Font = Enum.Font.GothamBold
autoshotBtn.TextScaled = true
autoshotBtn.TextColor3 = Color3.new(1, 1, 1)
autoshotBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
autoshotBtn.LayoutOrder = 1
local autoCorner = Instance.new("UICorner", autoshotBtn)
autoCorner.CornerRadius = UDim.new(0, 4)

for i = 1, 4 do
	local extraBtn = Instance.new("TextButton", gamesScroll)
	extraBtn.Size = UDim2.new(1, -6, 0, 26)
	extraBtn.Text = "Game Mod " .. i .. " (Soon)"
	extraBtn.Font = Enum.Font.Gotham
	extraBtn.TextScaled = true
	extraBtn.TextColor3 = Color3.fromRGB(160, 160, 160)
	extraBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	extraBtn.LayoutOrder = i + 1
	local exCorner = Instance.new("UICorner", extraBtn)
	exCorner.CornerRadius = UDim.new(0, 3)
end

local autoshotState = false
local autoshotConnection = nil

local function stopAutoshot()
	autoshotState = false autoshotBtn.Text = "Autoshot Rivals: OFF" autoshotBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	if autoshotConnection then autoshotConnection:Disconnect() autoshotConnection = nil end
end

autoshotBtn.Activated:Connect(function()
	autoshotState = not autoshotState
	if autoshotState then
		autoshotBtn.Text = "Autoshot Rivals: ON" autoshotBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
		autoshotConnection = RunService.RenderStepped:Connect(function()
			local cam = workspace.CurrentCamera if not cam then return end
			local viewportCenter = cam.ViewportSize / 2
			local ray = cam:ViewportPointToRay(viewportCenter.X, viewportCenter.Y)
			local raycastParams = RaycastParams.new()
			raycastParams.FilterDescendantsInstances = {player.Character or character, cam}
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			
			local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
			if result and result.Instance then
				local hitObj = result.Instance local model = hitObj:FindFirstAncestorOfClass("Model")
				if model and model:FindFirstChildOfClass("Humanoid") and model:FindFirstChild("Head") then
					local targetPlr = Players:GetPlayerFromCharacter(model)
					if targetPlr and targetPlr ~= player then
						if not player.Team or not targetPlr.Team or player.Team ~= targetPlr.Team then
							local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
							if tool then tool:Activate() end
							local targetX = cam.ViewportSize.X * 0.75
							local targetY = cam.ViewportSize.Y * 0.60
							VirtualInputManager:SendMouseButtonEvent(targetX, targetY, 0, true, game, 0)
							task.wait(0.01)
							VirtualInputManager:SendMouseButtonEvent(targetX, targetY, 0, false, game, 0)
						end
					end
				end
			end
		end)
	else stopAutoshot() end
end)

-- ==========================================
-- TAB 8 & 9: SPEED & JUMP PWR
-- ==========================================
local Config = { WalkSpeed = originalSpeed, JumpPower = originalJumpPower, ForceSpeed = false, ForceJump = false }

RunService.RenderStepped:Connect(function()
	local char = player.Character
	if char and char:FindFirstChildOfClass("Humanoid") then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if Config.ForceSpeed then hum.WalkSpeed = Config.WalkSpeed end
		if Config.ForceJump then hum.UseJumpPower = true hum.JumpPower = Config.JumpPower end
	end
end)

local speedInput = createTextBox(tab8, "Enter WalkSpeed", "100", UDim2.new(0.1, 0, 0.15, 0), UDim2.new(0.8, 0, 0.25, 0))
local speedSetBtn = createButton(tab8, "Set Speed", UDim2.new(0.1, 0, 0.5, 0), UDim2.new(0.8, 0, 0.3, 0), Color3.fromRGB(50, 150, 200), function()
	local val = tonumber(speedInput.Text)
	if val then
		Config.WalkSpeed = val
		Config.ForceSpeed = true
	end
end)

local jumpInput = createTextBox(tab9, "Enter JumpPower", "150", UDim2.new(0.1, 0, 0.15, 0), UDim2.new(0.8, 0, 0.25, 0))
local jumpSetBtn = createButton(tab9, "Set Jump Power", UDim2.new(0.1, 0, 0.5, 0), UDim2.new(0.8, 0, 0.3, 0), Color3.fromRGB(50, 150, 200), function()
	local val = tonumber(jumpInput.Text)
	if val then
		Config.JumpPower = val
		Config.ForceJump = true
	end
end)

-- ==========================================
-- TAB 10: FLY (ОНОВЛЕНО ДЛЯ BUILD A BOAT - ПОТУЖНИЙ POLІТ БЕЗ SEATPART)
-- ==========================================
local flySpeed = 1
local isFlying, upPressed, downPressed = false, false, false
local bv, bg, flyConnection

local function stopFlying()
	isFlying = false 
	if bv then bv:Destroy() bv = nil end 
	if bg then bg:Destroy() bg = nil end
	if flyConnection then flyConnection:Disconnect() flyConnection = nil end
	local char = player.Character
	if char and char:FindFirstChildOfClass("Humanoid") then 
		char:FindFirstChildOfClass("Humanoid").PlatformStand = false 
	end
end

local flyToggleBtn = createButton(tab10, "Fly: OFF", UDim2.new(0.1, 0, 0.1, 0), UDim2.new(0.8, 0, 0.2, 0), Color3.fromRGB(200, 50, 50), function() end)

local function startFlying()
	local char = player.Character
	if not char or not char:FindFirstChild("HumanoidRootPart") then return end
	
	isFlying = true 
	flyToggleBtn.Text = "Fly: ON" 
	flyToggleBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
	
	local hrp = char.HumanoidRootPart 
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	
	-- У Build A Boat гравець прикріплюється (weld) до блоку, а не сідає. 
	-- Знаходимо головний блок конструкції, до якого прикріплений гравець.
	local flyRoot = hrp.AssemblyRootPart or hrp
	humanoid.PlatformStand = true

	bv = Instance.new("BodyVelocity", flyRoot) 
	bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge) 
	bv.Velocity = Vector3.new(0, 0, 0)
	
	bg = Instance.new("BodyGyro", flyRoot) 
	bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge) 
	bg.P = 1000000 
	bg.D = 500
	bg.CFrame = workspace.CurrentCamera.CFrame

	flyConnection = RunService.RenderStepped:Connect(function()
		if not isFlying or not char or not char:FindFirstChild("HumanoidRootPart") then stopFlying() return end
		
		local cam = workspace.CurrentCamera 
		bg.CFrame = cam.CFrame
		local moveDir = humanoid.MoveDirection 
		local baseVel = Vector3.new(0, 0, 0)
		
		-- Значно збільшено множник швидкості (150 замість 50) для потужної тяги
		if moveDir.Magnitude > 0.01 then
			local _, camY, _ = cam.CFrame:ToOrientation()
			local flatCamCFrame = CFrame.Angles(0, camY, 0)
			local localMove = flatCamCFrame:VectorToObjectSpace(moveDir)
			local flyDir = (cam.CFrame.LookVector * -localMove.Z) + (cam.CFrame.RightVector * localMove.X)
			baseVel = flyDir.Unit * (flySpeed * 150)
		end
		
		local upDownVel = Vector3.new(0, 0, 0)
		if upPressed then upDownVel = cam.CFrame.UpVector * (flySpeed * 150)
		elseif downPressed then upDownVel = -cam.CFrame.UpVector * (flySpeed * 150) end
		
		bv.Velocity = baseVel + upDownVel
	end)
end

flyToggleBtn.Activated:Connect(function()
	if isFlying then stopFlying() flyToggleBtn.Text = "Fly: OFF" flyToggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	else startFlying() end
end)

local upBtn = createButton(tab10, "UP", UDim2.new(0.1, 0, 0.35, 0), UDim2.new(0.35, 0, 0.25, 0), Color3.fromRGB(50, 150, 200), function() end)
local downBtn = createButton(tab10, "DOWN", UDim2.new(0.55, 0, 0.35, 0), UDim2.new(0.35, 0, 0.25, 0), Color3.fromRGB(200, 120, 0), function() end)
local minusBtn = createButton(tab10, "-", UDim2.new(0.1, 0, 0.65, 0), UDim2.new(0.2, 0, 0.2, 0), Color3.fromRGB(150, 50, 200), function() end)
local plusBtn = createButton(tab10, "+", UDim2.new(0.7, 0, 0.65, 0), UDim2.new(0.2, 0, 0.2, 0), Color3.fromRGB(150, 50, 200), function() end)

local speedDisplay = Instance.new("TextLabel", tab10)
speedDisplay.Size = UDim2.new(0.3, 0, 0.2, 0)
speedDisplay.Position = UDim2.new(0.35, 0, 0.65, 0)
speedDisplay.Text = "Spd: " .. tostring(flySpeed)
speedDisplay.Font = Enum.Font.GothamBold
speedDisplay.TextScaled = true
speedDisplay.TextColor3 = Color3.new(1, 1, 1)
speedDisplay.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
local sdCorner = Instance.new("UICorner", speedDisplay)
sdCorner.CornerRadius = UDim.new(0, 3)

minusBtn.Activated:Connect(function() 
	if flySpeed > 1 then 
		flySpeed = flySpeed - 1 
	elseif flySpeed <= 1 and flySpeed > 0.1 then 
		flySpeed = flySpeed - 0.1 
	end 
	flySpeed = math.floor(flySpeed * 10 + 0.5) / 10 
	speedDisplay.Text = "Spd: " .. tostring(flySpeed) 
end)

plusBtn.Activated:Connect(function() 
	if flySpeed >= 1 then 
		flySpeed = flySpeed + 1 
	else 
		flySpeed = flySpeed + 0.1 
	end 
	flySpeed = math.floor(flySpeed * 10 + 0.5) / 10
	speedDisplay.Text = "Spd: " .. tostring(flySpeed) 
end)

upBtn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then upPressed = true end end)
upBtn.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then upPressed = false end end)
downBtn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then downPressed = true end end)
downBtn.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then downPressed = false end end)

-- ==========================================
-- TAB 11: NOCLIP 
-- ==========================================
local globalNoclipConnection, forwardNoclipConnection
local isGlobalNoclip, isForwardNoclip = false, false

local globalNoclipBtn = createButton(tab11, "Global Noclip: OFF", UDim2.new(0.1, 0, 0.2, 0), UDim2.new(0.8, 0, 0.25, 0), Color3.fromRGB(70, 70, 80), function() end)
local forwardNoclipBtn = createButton(tab11, "Forward Noclip: OFF", UDim2.new(0.1, 0, 0.55, 0), UDim2.new(0.8, 0, 0.25, 0), Color3.fromRGB(70, 70, 80), function() end)

local function stopGlobalNoclip()
	isGlobalNoclip = false globalNoclipBtn.Text = "Global Noclip: OFF" globalNoclipBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
	if globalNoclipConnection then globalNoclipConnection:Disconnect() globalNoclipConnection = nil end
end

local function stopForwardNoclip()
	isForwardNoclip = false forwardNoclipBtn.Text = "Forward Noclip: OFF" forwardNoclipBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
	if forwardNoclipConnection then forwardNoclipConnection:Disconnect() forwardNoclipConnection = nil end
end

globalNoclipBtn.Activated:Connect(function()
	if isGlobalNoclip then stopGlobalNoclip() else
		if isForwardNoclip then stopForwardNoclip() end
		isGlobalNoclip = true globalNoclipBtn.Text = "Global Noclip: ON" globalNoclipBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
		globalNoclipConnection = RunService.Stepped:Connect(function()
			local char = player.Character
			if char then for _, part in pairs(char:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end end
		end)
	end
end)

forwardNoclipBtn.Activated:Connect(function()
	if isForwardNoclip then stopForwardNoclip() else
		if isGlobalNoclip then stopGlobalNoclip() end
		isForwardNoclip = true forwardNoclipBtn.Text = "Forward Noclip: ON" forwardNoclipBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
		forwardNoclipConnection = RunService.Stepped:Connect(function()
			local char = player.Character if not char then return end
			local hrp = char:FindFirstChild("HumanoidRootPart") local hum = char:FindFirstChildOfClass("Humanoid")
			if not hrp or not hum then return end
			local moveDir = hum.MoveDirection local insideWall = false
			if moveDir.Magnitude > 0.1 then
				local rayParams = RaycastParams.new() rayParams.FilterDescendantsInstances = {char} rayParams.FilterType = Enum.RaycastFilterType.Exclude
				local origins = { hrp.Position, hrp.Position + Vector3.new(0, 1.5, 0) }
				for _, origin in ipairs(origins) do
					local result = workspace:Raycast(origin, moveDir * 2.5, rayParams)
					if result and result.Instance and result.Instance:IsA("BasePart") and result.Instance.CanCollide then insideWall = true break end
				end
			end
			if insideWall then for _, part in pairs(char:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end end
		end)
	end
end)

-- ==========================================
-- TAB 12: TIME TELEPORT 
-- ==========================================
local savedCFrameNormal = nil
local savedCFrameTemp = nil
local isTimeTeleporting = false 

local tpSaveNormalBtn = createButton(tab12, "Save Normal", UDim2.new(0.05, 0, 0.1, 0), UDim2.new(0.42, 0, 0.2, 0), Color3.fromRGB(50, 50, 60), function()
	local char = player.Character
	if char and char:FindFirstChild("HumanoidRootPart") then savedCFrameNormal = char.HumanoidRootPart.CFrame end
end)

local tpGoNormalBtn = createButton(tab12, "TP Normal", UDim2.new(0.53, 0, 0.1, 0), UDim2.new(0.42, 0, 0.2, 0), Color3.fromRGB(50, 150, 200), function()
	local char = player.Character
	if char and char:FindFirstChild("HumanoidRootPart") and savedCFrameNormal then char.HumanoidRootPart.CFrame = savedCFrameNormal end
end)

local tpSaveTempBtn = createButton(tab12, "Save Temp", UDim2.new(0.05, 0, 0.38, 0), UDim2.new(0.42, 0, 0.2, 0), Color3.fromRGB(50, 50, 60), function()
	local char = player.Character
	if char and char:FindFirstChild("HumanoidRootPart") then savedCFrameTemp = char.HumanoidRootPart.CFrame end
end)

local tpTimeInput = createTextBox(tab12, "Secs", "5", UDim2.new(0.53, 0, 0.38, 0), UDim2.new(0.42, 0, 0.2, 0))

local tpGoTimeBtn = createButton(tab12, "Time Teleport", UDim2.new(0.05, 0, 0.66, 0), UDim2.new(0.9, 0, 0.25, 0), Color3.fromRGB(200, 100, 50), function() end)

tpGoTimeBtn.Activated:Connect(function()
	if isTimeTeleporting then return end 
	local char = player.Character
	if char and char:FindFirstChild("HumanoidRootPart") and savedCFrameTemp then
		local timeToWait = tonumber(tpTimeInput.Text)
		if timeToWait and timeToWait > 0 then
			isTimeTeleporting = true
			local originalPos = char.HumanoidRootPart.CFrame 
			char.HumanoidRootPart.CFrame = savedCFrameTemp 
			
			tpGoTimeBtn.Text = "Wait " .. timeToWait .. "s..."
			tpGoTimeBtn.BackgroundColor3 = Color3.fromRGB(150, 150, 0)
			
			task.delay(timeToWait, function()
				local currentChar = player.Character
				if currentChar and currentChar:FindFirstChild("HumanoidRootPart") then
					currentChar.HumanoidRootPart.CFrame = originalPos
				end
				tpGoTimeBtn.Text = "Time Teleport"
				tpGoTimeBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 50)
				isTimeTeleporting = false
			end)
		end
	end
end)

-- ==========================================
-- СИСТЕМА ПОВНОГО І БЕЗПЕЧНОГО ОЧИЩЕННЯ
-- ==========================================
player.CharacterAdded:Connect(function(newChar)
	character = newChar
	stopFlying()
	stopGlobalNoclip()
	stopForwardNoclip()
	task.wait(1)
	saveOriginals()
end)

closeBtn.Activated:Connect(function()
	pcall(stopTeleporting)
	pcall(stopSpectating)
	pcall(stopFocusingHead)
	pcall(stopAutoshot)
	pcall(function() toggleLight(false) end)
	if infJumpConnection then pcall(function() infJumpConnection:Disconnect() end) end
	
	Config.ForceSpeed = false
	Config.ForceJump = false
	pcall(stopFlying)
	pcall(stopGlobalNoclip)
	pcall(stopForwardNoclip)
	
	local c = player.Character
	if c and c:FindFirstChildOfClass("Humanoid") then
		c:FindFirstChildOfClass("Humanoid").WalkSpeed = originalSpeed
		c:FindFirstChildOfClass("Humanoid").JumpPower = originalJumpPower
		c:FindFirstChildOfClass("Humanoid").UseJumpPower = originalUseJumpPower
		c:FindFirstChildOfClass("Humanoid").PlatformStand = false
	end
	
	if screenGui then screenGui:Destroy() end
end)
