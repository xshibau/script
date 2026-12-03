local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xshibau/script/refs/heads/main/kinghub.lua", true))()

local Window = Library:CreateWindow({
    Logo = "rbxassetid://137089341393891", -- Thay ID nh Logo ca mày vào ây
    ToggleKey = Enum.KeyCode.RightControl
})

Library:Notify("King Hub", "The rose gold theme has been successfully downloaded.!", 3)

local Main = Window:CreateTab("Main")
local Tree = Window:CreateTab("Tree & Player's")



local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local COOK_POS = CFrame.new(0.5406733, 12.499372, -0.7186632)

local function getNearestMorsel(rootPos)
    local nearest, minDist = nil, math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name == "Morsel" then
            local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            if part then
                local dist = (part.Position - rootPos).Magnitude
                if dist < minDist then
                    minDist = dist
                    nearest = { model = obj, part = part }
                end
            end
        end
    end
    return nearest
end

local Toggle = Main:Toggle("Auto Cooked", false, function(state)
    _G.AutoMorsel = state
    if not state then return end

    task.spawn(function()
        local originalPos = nil
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            originalPos = hrp.CFrame
        end

        while _G.AutoMorsel do
            char = LocalPlayer.Character
            hrp = char and char:FindFirstChild("HumanoidRootPart")

            if hrp then
                if not originalPos then
                    originalPos = hrp.CFrame
                end

                local target = getNearestMorsel(hrp.Position)
                if target then
                    hrp.CFrame = target.part.CFrame * CFrame.new(0, 2, 0)
                    if target.model.PrimaryPart then
                        target.model:PivotTo(COOK_POS)
                    else
                        target.part.CFrame = COOK_POS
                    end
                    task.wait(0.35)
                else
                    task.wait(0.25)
                end
            else
                task.wait(0.25)
            end

            task.wait(0.05)
        end

        local endChar = LocalPlayer.Character
        local endHRP = endChar and endChar:FindFirstChild("HumanoidRootPart")
        if endHRP and originalPos then
            endHRP.CFrame = originalPos
        end
    end)
end)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local FIRE_POS = CFrame.new(0.5406733, 12.499372, -0.7186632)

local broughtCache = setmetatable({}, { __mode = "k" })

local function getHRP()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function moveModelTo(model, targetCFrame)
    if not model or not model.Parent then return end
    if model.PrimaryPart then
        model:PivotTo(targetCFrame)
    else
        local part = model:FindFirstChildWhichIsA("BasePart")
        if part then
            part.CFrame = targetCFrame
        end
    end
end

local function getNearestModelByNames(rootPos, allowedNames)
    local bestModel, bestPart, minDist = nil, nil, math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and table.find(allowedNames, obj.Name) then
            local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            if part then
                local dist = (part.Position - rootPos).Magnitude
                if dist < minDist then
                    minDist = dist
                    bestModel = obj
                    bestPart = part
                end
            end
        end
    end
    return bestModel, bestPart
end

local AutoFireToggle = Main:Toggle("Auto Fire", false, function(state)
    _G.AutoLog = state
    if not state then return end

    task.spawn(function()
        local hrp = getHRP() or (LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
        local originalPos = hrp and hrp.CFrame

        while _G.AutoLog do
            hrp = getHRP()
            if hrp then
                originalPos = originalPos or hrp.CFrame
                local targetModel, targetPart = getNearestModelByNames(hrp.Position, { "Log" })

                if targetModel and targetPart then
                    hrp.CFrame = targetPart.CFrame * CFrame.new(0, 2, 0)
                    moveModelTo(targetModel, FIRE_POS)
                    task.wait(0.12)
                else
                    task.wait(0.2)
                end
            else
                task.wait(0.2)
            end
            task.wait(0.05)
        end

        local endHRP = getHRP()
        if endHRP and originalPos then
            endHRP.CFrame = originalPos
        end
    end)
end)

local AutoFireBringToggle = Main:Toggle("Auto Fire (Bring)", false, function(state)
    _G.AutoLogBring = state
    if not state then return end

    task.spawn(function()
        local fuelNames = { "Log", "Fuel", "Coal" }

        while _G.AutoLogBring do
            for _, obj in ipairs(workspace:GetDescendants()) do
                if not _G.AutoLogBring then break end
                if obj:IsA("Model") and table.find(fuelNames, obj.Name) and not broughtCache[obj] then
                    local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                    if part then
                        broughtCache[obj] = true
                        moveModelTo(obj, FIRE_POS * CFrame.new(math.random(-2, 2), 0, math.random(-2, 2)))
                        task.wait(0.08)
                    end
                end
            end
            task.wait(0.15)
        end
    end)
end)


Main:Section("Time")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local FLY_HEIGHT = 30

local stateAllTime = false
local stateNightOnly = false
local connAllTime = nil
local connNightOnly = nil

local function getCharacterParts()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    return char, hrp, hum
end

local function getSafeTargetY(char, hrp)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char }

    local result = workspace:Raycast(hrp.Position, Vector3.new(0, -1500, 0), params)
    local baseY = result and result.Position.Y or hrp.Position.Y
    return baseY + FLY_HEIGHT
end

local function isNightTime()
    local t = Lighting.ClockTime
    return t >= 18 or t < 6
end

local function disconnectConn(conn)
    if conn then
        conn:Disconnect()
    end
    return nil
end

local FlyAllTimeToggle = Main:Toggle("Fly Up All Time", false, function(value)
    stateAllTime = value
    connAllTime = disconnectConn(connAllTime)

    local char, hrp, hum = getCharacterParts()
    if not char or not hrp or not hum then return end

    if value then
        local targetY = getSafeTargetY(char, hrp)
        local originPos = hrp.Position
        hum.PlatformStand = true

        connAllTime = RunService.Heartbeat:Connect(function()
            local c, root, h = getCharacterParts()
            if not stateAllTime or not c or not root or not h then
                connAllTime = disconnectConn(connAllTime)
                return
            end
            h.PlatformStand = true
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.CFrame = CFrame.new(root.Position.X, targetY, root.Position.Z)
        end)
    else
        hum.PlatformStand = false
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
end)

local FlyNightOnlyToggle = Main:Toggle("Fly Up Only Night", false, function(value)
    stateNightOnly = value
    connNightOnly = disconnectConn(connNightOnly)

    local char, hrp, hum = getCharacterParts()
    if not char or not hrp or not hum then return end

    if value then
        local targetY = getSafeTargetY(char, hrp)
        local wasFloating = false

        connNightOnly = RunService.Heartbeat:Connect(function()
            local c, root, h = getCharacterParts()
            if not stateNightOnly or not c or not root or not h then
                connNightOnly = disconnectConn(connNightOnly)
                return
            end

            if isNightTime() then
                if not wasFloating then
                    targetY = getSafeTargetY(c, root)
                    wasFloating = true
                end
                h.PlatformStand = true
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                root.CFrame = CFrame.new(root.Position.X, targetY, root.Position.Z)
            elseif wasFloating then
                h.PlatformStand = false
                root.AssemblyLinearVelocity = Vector3.zero
                wasFloating = false
            end
        end)
    else
        hum.PlatformStand = false
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
end)



Tree:Section("Tree")


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local FarmingTree = false
local FlySpeed = 160
local LastFireTime = 0

local function GetHRP()
	local char = LP.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

-- Tìm "Small Tree" trong toàn b workspace
local function FindSmallTree()
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj.Name == "Small Tree" then
			if obj:IsA("BasePart") then
				return obj.Position, obj
			elseif obj:IsA("Model") then
				local root = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
				if root then
					return root.Position, obj
				end
			end
		end
	end
	return nil
end

-- Tìm mc Inventory trong Player (hoc Backpack nu game dùng tên ó)
local function GetInventoryContainer()
	return LP:FindFirstChild("Inventory") or LP:FindFirstChild("Backpack")
end

-- Cm công c u tiên trong Inventory
local function EquipFirstTool()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local inv = GetInventoryContainer()
	if not char or not hum or not inv then return nil end

	local equipped = char:FindFirstChildOfClass("Tool")
	if equipped then
		return equipped
	end

	for _, item in ipairs(inv:GetChildren()) do
		if item:IsA("Tool") then
			hum:EquipTool(item)
			task.wait(0.05)
			if item.Parent ~= char then
				item.Parent = char
			end
			return char:FindFirstChildOfClass("Tool") or item
		end
	end
	return nil
end

-- Kích hot toàn b RemoteEvent (hoc RemoteFunction) bên trong Tool ó mi 1 giây
local function FireToolRemotesEverySecond(tool, targetPos)
	if not tool then return end
	local now = os.clock()
	if now - LastFireTime < 1 then return end
	LastFireTime = now

	for _, desc in ipairs(tool:GetDescendants()) do
		if desc:IsA("RemoteEvent") then
			pcall(function()
				desc:FireServer(targetPos)
			end)
		elseif desc:IsA("RemoteFunction") then
			pcall(function()
				desc:InvokeServer(targetPos)
			end)
		end
	end
end

local Toggle = Tree:Toggle("Auto Chop Tree", false, function(state)
	FarmingTree = state
	if not FarmingTree then return end

	task.spawn(function()
		while FarmingTree do
			local targetPos = FindSmallTree()
			local hrp = GetHRP()

			if targetPos and hrp then
				local standPos = targetPos + Vector3.new(0, 3, 4)
				local diff = standPos - hrp.Position
				local dist = diff.Magnitude

				if dist > 4.5 then
					local dt = RunService.Heartbeat:Wait()
					local step = math.min(dist, FlySpeed * dt)
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = CFrame.new(hrp.Position + diff.Unit * step)
				else
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = CFrame.lookAt(standPos, targetPos)

					local tool = EquipFirstTool()
					FireToolRemotesEverySecond(tool, targetPos)
				end
			end

			task.wait()
		end
	end)
end)
Tree:Section("Item")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local selectedItemName = nil
local itemMap = {}

local function isItemsFolder(inst)
    if not inst then return false end
    local nameLower = string.lower(inst.Name)
    return nameLower == "items" or nameLower == "item"
end

local function getAllItemContainers()
    local containers = {}
    for _, child in ipairs(workspace:GetChildren()) do
        if isItemsFolder(child) then
            table.insert(containers, child)
        end
    end
    for _, desc in ipairs(workspace:GetDescendants()) do
        if isItemsFolder(desc) and not table.find(containers, desc) then
            table.insert(containers, desc)
        end
    end
    return containers
end

local function scanWorkspaceItems()
    table.clear(itemMap)
    local list = {}
    local seenNames = {}

    for _, container in ipairs(getAllItemContainers()) do
        for _, obj in ipairs(container:GetDescendants()) do
            if obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("Tool") then
                if obj.Name ~= "" and not seenNames[obj.Name] then
                    seenNames[obj.Name] = true
                    table.insert(list, obj.Name)
                end
                itemMap[obj.Name] = itemMap[obj.Name] or {}
                table.insert(itemMap[obj.Name], obj)
            end
        end
    end

    table.sort(list)
    if #list == 0 then
        table.insert(list, "Không tìm thy item")
    end
    return list
end

local function getTargetPart(inst)
    if not inst or not inst.Parent then return nil end
    if inst:IsA("BasePart") then
        return inst
    elseif inst:IsA("Model") then
        return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
    elseif inst:IsA("Tool") then
        return inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function bringSingleItemToFront(itemName)
    if not itemName or itemName == "Không tìm thy item" then return false end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    local candidates = itemMap[itemName]
    if not candidates then return false end

    for _, inst in ipairs(candidates) do
        if inst and inst.Parent then
            local targetCFrame = hrp.CFrame * CFrame.new(0, 0, -4)
            if inst:IsA("Model") then
                inst:PivotTo(targetCFrame)
                return true
            else
                local part = getTargetPart(inst)
                if part then
                    part.CFrame = targetCFrame
                    return true
                end
            end
        end
    end

    return false
end

local initialItems = scanWorkspaceItems()

local Drop = Tree:Drop("Select Item", initialItems, function(selected)
    selectedItemName = selected
end)

local TeleportBtn = Tree:Button("Bring Item", function()
    if not selectedItemName then return end
    bringSingleItemToFront(selectedItemName)
end)

local ResetListBtn = Tree:Button("Reset List", function()
    local refreshed = scanWorkspaceItems()
    selectedItemName = nil
    if Drop and Drop.Refresh then
        Drop:Refresh(refreshed, true)
    elseif Drop and Drop.Update then
        Drop:Update(refreshed)
    elseif Main.Drop then
        Drop = Tree:Drop("Chn V Khí", refreshed, function(selected)
            selectedItemName = selected
        end)
    end
end)
Tree:Section("Player")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local targetSpeed = 16
local speedEnabled = false
local speedConn = nil
local charAddedConn = nil

local function getCharComponents()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    return char, hum, hrp
end

local function applyVelocityStep(dt)
    if not speedEnabled then return end
    local char, hum, hrp = getCharComponents()
    if not char or not hum or not hrp then return end
    if hum.Health <= 0 or hum.Sit or hum.PlatformStand then return end

    local moveDir = hum.MoveDirection
    if moveDir.Magnitude > 0.01 then
        local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z)
        if flatDir.Magnitude > 0.001 then
            flatDir = flatDir.Unit
            local currentVel = hrp.AssemblyLinearVelocity
            hrp.AssemblyLinearVelocity = Vector3.new(
                flatDir.X * targetSpeed,
                currentVel.Y,
                flatDir.Z * targetSpeed
            )
        end
    end

    if hum.WalkSpeed ~= targetSpeed then
        hum.WalkSpeed = targetSpeed
    end
end

local function stopSpeedEngine()
    if speedConn then
        speedConn:Disconnect()
        speedConn = nil
    end
    if charAddedConn then
        charAddedConn:Disconnect()
        charAddedConn = nil
    end

    local _, hum, hrp = getCharComponents()
    if hum then
        hum.WalkSpeed = 16
    end
    if hrp then
        local v = hrp.AssemblyLinearVelocity
        if Vector3.new(v.X, 0, v.Z).Magnitude > 20 then
            hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
        end
    end
end

local function startSpeedEngine()
    stopSpeedEngine()

    speedConn = RunService.Heartbeat:Connect(applyVelocityStep)
    charAddedConn = LocalPlayer.CharacterAdded:Connect(function(char)
        if not speedEnabled then return end
        local hum = char:WaitForChild("Humanoid", 10)
        if hum and speedEnabled then
            hum.WalkSpeed = targetSpeed
        end
    end)

    local _, hum = getCharComponents()
    if hum then
        hum.WalkSpeed = targetSpeed
    end
end

local WalkSpeedSlider = Tree:Slider("WalkSpeed", 16, 300, 16, function(val)
    targetSpeed = tonumber(val) or 16
    if speedEnabled then
        local _, hum = getCharComponents()
        if hum then
            hum.WalkSpeed = targetSpeed
        end
    end
end)

local WalkSpeedToggle = Tree:Toggle("Auto WalkSpeed", false, function(state)
    speedEnabled = state
    if state then
        startSpeedEngine()
    else
        stopSpeedEngine()
    end
end)
local Lighting = game:GetService("Lighting")

local fullLightEnabled = false
local infraredEnabled = false

local originalLighting = nil
local lightingChangedConn = nil
local infraredEffects = {}

local function captureOriginalLighting()
    if originalLighting then return end
    originalLighting = {
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Brightness = Lighting.Brightness,
        GlobalShadows = Lighting.GlobalShadows,
        FogEnd = Lighting.FogEnd,
        FogStart = Lighting.FogStart,
        ClockTime = Lighting.ClockTime,
        ExposureCompensation = Lighting.ExposureCompensation,
    }
end

local function clearInfraredEffects()
    for _, inst in ipairs(infraredEffects) do
        if inst and inst.Parent then
            inst:Destroy()
        end
    end
    table.clear(infraredEffects)
end

local function applyLightingState()
    if not fullLightEnabled and not infraredEnabled then
        if lightingChangedConn then
            lightingChangedConn:Disconnect()
            lightingChangedConn = nil
        end
        clearInfraredEffects()

        if originalLighting then
            Lighting.Ambient = originalLighting.Ambient
            Lighting.OutdoorAmbient = originalLighting.OutdoorAmbient
            Lighting.Brightness = originalLighting.Brightness
            Lighting.GlobalShadows = originalLighting.GlobalShadows
            Lighting.FogEnd = originalLighting.FogEnd
            Lighting.FogStart = originalLighting.FogStart
            Lighting.ExposureCompensation = originalLighting.ExposureCompensation
            originalLighting = nil
        end
        return
    end

    captureOriginalLighting()
    clearInfraredEffects()

    -- Sáng va , gi chiu sâu ch không b lóa trng xóa
    if fullLightEnabled then
        Lighting.Ambient = Color3.fromRGB(115, 115, 115)
        Lighting.OutdoorAmbient = Color3.fromRGB(135, 135, 135)
        Lighting.Brightness = 1.6
        Lighting.GlobalShadows = false
        Lighting.FogStart = 100000
        Lighting.FogEnd = 100000
        Lighting.ExposureCompensation = 0.05
    elseif originalLighting then
        Lighting.Ambient = originalLighting.Ambient
        Lighting.OutdoorAmbient = originalLighting.OutdoorAmbient
        Lighting.Brightness = originalLighting.Brightness
        Lighting.GlobalShadows = originalLighting.GlobalShadows
        Lighting.FogStart = originalLighting.FogStart
        Lighting.FogEnd = originalLighting.FogEnd
        Lighting.ExposureCompensation = originalLighting.ExposureCompensation
    end

    -- Góc nhìn hng ngoi: tông -cam nhit, tng tng phn và  sáng va tm
    if infraredEnabled then
        Lighting.GlobalShadows = false
        Lighting.FogStart = 100000
        Lighting.FogEnd = 100000

        local colorCorr = Instance.new("ColorCorrectionEffect")
        colorCorr.Name = "InfraredColorCorrection"
        colorCorr.TintColor = Color3.fromRGB(255, 95, 75)
        colorCorr.Contrast = 0.25
        colorCorr.Saturation = 0.35
        colorCorr.Brightness = fullLightEnabled and 0.04 or 0.14
        colorCorr.Parent = Lighting
        table.insert(infraredEffects, colorCorr)

        local bloom = Instance.new("BloomEffect")
        bloom.Name = "InfraredBloom"
        bloom.Intensity = 0.35
        bloom.Size = 18
        bloom.Threshold = 0.85
        bloom.Parent = Lighting
        table.insert(infraredEffects, bloom)
    end

    if not lightingChangedConn then
        lightingChangedConn = Lighting.LightingChanged:Connect(function()
            if fullLightEnabled or infraredEnabled then
                task.defer(applyLightingState)
            end
        end)
    end
end

local FullLightToggle = Tree:Toggle("Full Light", false, function(state)
    fullLightEnabled = state
    applyLightingState()
end)

local InfraredToggle = Tree:Toggle("Infrared Vision", false, function(state)
    infraredEnabled = state
    applyLightingState()
end)

Tree:Section("Esp Kid")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local BEAM_HEIGHT = 2500
local BEAM_WIDTH = 1.6

local locateEnabled = false
local updateConn = nil
local activeBeams = {} -- [instance] = { beam = Beam, a0 = Attachment, a1 = Attachment, part = BasePart }

local function isTargetFolderName(name)
    local lower = string.lower(name)
    return lower == "characters" or lower == "character"
end

local function isLostChildName(name)
    return string.lower(name) == "lost child"
end

local function getCharacterContainers()
    local containers = {}
    for _, child in ipairs(workspace:GetChildren()) do
        if isTargetFolderName(child.Name) then
            table.insert(containers, child)
        end
    end
    for _, desc in ipairs(workspace:GetDescendants()) do
        if isTargetFolderName(desc.Name) and not table.find(containers, desc) then
            table.insert(containers, desc)
        end
    end
    return containers
end

local function getAnchorPart(obj)
    if not obj or not obj.Parent then return nil end
    if obj:IsA("BasePart") then
        return obj
    elseif obj:IsA("Model") then
        return obj:FindFirstChild("HumanoidRootPart")
            or obj:FindFirstChild("Head")
            or obj.PrimaryPart
            or obj:FindFirstChildWhichIsA("BasePart")
    end
    return nil
end

local function createSkyBeam(anchorPart)
    local a0 = Instance.new("Attachment")
    a0.Name = "LostChildBeamBottom"
    a0.Position = Vector3.new(0, 0, 0)
    a0.Parent = anchorPart

    local a1 = Instance.new("Attachment")
    a1.Name = "LostChildBeamTop"
    a1.WorldPosition = anchorPart.Position + Vector3.new(0, BEAM_HEIGHT, 0)
    a1.Parent = workspace.Terrain

    local beam = Instance.new("Beam")
    beam.Name = "LostChildSkyBeam"
    beam.Attachment0 = a0
    beam.Attachment1 = a1
    beam.FaceCamera = true
    beam.Width0 = BEAM_WIDTH
    beam.Width1 = BEAM_WIDTH
    beam.LightEmission = 1
    beam.LightInfluence = 0
    beam.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.15),
        NumberSequenceKeypoint.new(0.8, 0.45),
        NumberSequenceKeypoint.new(1, 0.95),
    })
    beam.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 140, 40)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 230, 90)),
    })
    beam.Parent = anchorPart

    return {
        beam = beam,
        a0 = a0,
        a1 = a1,
        part = anchorPart,
    }
end

local function removeBeamEntry(key)
    local entry = activeBeams[key]
    if not entry then return end
    if entry.beam and entry.beam.Parent then entry.beam:Destroy() end
    if entry.a0 and entry.a0.Parent then entry.a0:Destroy() end
    if entry.a1 and entry.a1.Parent then entry.a1:Destroy() end
    activeBeams[key] = nil
end

local function clearAllBeams()
    for key in pairs(activeBeams) do
        removeBeamEntry(key)
    end
end

local function findLostChildTargets()
    local found = {}
    for _, container in ipairs(getCharacterContainers()) do
        for _, obj in ipairs(container:GetDescendants()) do
            if isLostChildName(obj.Name) and not obj:IsDescendantOf(LocalPlayer.Character or script) then
                local part = getAnchorPart(obj)
                if part then
                    found[obj] = part
                end
            end
        end
    end
    return found
end

local function stepSkyLocator()
    if not locateEnabled then return end

    local targets = findLostChildTargets()

    -- Xóa cột của mục tiêu đã biến mất hoặc không còn hợp lệ
    for key, entry in pairs(activeBeams) do
        local currentPart = targets[key]
        if not currentPart or not currentPart.Parent or entry.part ~= currentPart then
            removeBeamEntry(key)
        end
    end

    -- Tạo mới và cập nhật đầu cột luôn thẳng đứng lên trời theo vị trí hiện tại
    for key, part in pairs(targets) do
        local entry = activeBeams[key]
        if not entry then
            entry = createSkyBeam(part)
            activeBeams[key] = entry
        end
        if entry.a1 and entry.a1.Parent then
            entry.a1.WorldPosition = part.Position + Vector3.new(0, BEAM_HEIGHT, 0)
        end
    end
end

local LocateLostChildToggle = Tree:Toggle("Esp Kid", false, function(state)
    locateEnabled = state

    if updateConn then
        updateConn:Disconnect()
        updateConn = nil
    end

    if state then
        stepSkyLocator()
        updateConn = RunService.Heartbeat:Connect(stepSkyLocator)
    else
        clearAllBeams()
    end
end)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local playerEspEnabled = false
local itemEspEnabled = false

local playerConn = nil
local itemConn = nil

local playerVisuals = {} -- [Player] = { highlight = Highlight, billboard = BillboardGui, label = TextLabel }
local itemVisuals = {}   -- [Instance] = { billboard = BillboardGui, label = TextLabel, part = BasePart }

local function isItemsFolderName(name)
    local lower = string.lower(name)
    return lower == "items" or lower == "item"
end

local function getItemContainers()
    local containers = {}
    for _, child in ipairs(workspace:GetChildren()) do
        if isItemsFolderName(child.Name) then
            table.insert(containers, child)
        end
    end
    for _, desc in ipairs(workspace:GetDescendants()) do
        if isItemsFolderName(desc.Name) and not table.find(containers, desc) then
            table.insert(containers, desc)
        end
    end
    return containers
end

local function getPrimaryPart(inst)
    if not inst or not inst.Parent then return nil end
    if inst:IsA("BasePart") then
        return inst
    elseif inst:IsA("Model") then
        return inst.PrimaryPart
            or inst:FindFirstChild("HumanoidRootPart")
            or inst:FindFirstChildWhichIsA("BasePart")
    elseif inst:IsA("Tool") then
        return inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function createEspBillboard(adornee, titleText, strokeColor)
    local gui = Instance.new("BillboardGui")
    gui.Name = "CustomEspTag"
    gui.Adornee = adornee
    gui.Size = UDim2.new(0, 160, 0, 36)
    gui.StudsOffset = Vector3.new(0, 2.6, 0)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 2000

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = titleText
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextStrokeColor3 = strokeColor
    label.TextStrokeTransparency = 0.15
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui

    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    return gui, label
end

-- ================= ESP PLAYER =================
local function clearPlayerVisual(plr)
    local entry = playerVisuals[plr]
    if not entry then return end
    if entry.highlight and entry.highlight.Parent then entry.highlight:Destroy() end
    if entry.billboard and entry.billboard.Parent then entry.billboard:Destroy() end
    playerVisuals[plr] = nil
end

local function clearAllPlayerEsp()
    for plr in pairs(playerVisuals) do
        clearPlayerVisual(plr)
    end
end

local function stepPlayerEsp()
    if not playerEspEnabled then return end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

    for plr, entry in pairs(playerVisuals) do
        if plr.Parent ~= Players or not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then
            clearPlayerVisual(plr)
        end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if char and hrp and hum and hum.Health > 0 then
                local entry = playerVisuals[plr]
                if not entry or entry.highlight.Parent ~= char or entry.billboard.Adornee ~= hrp then
                    clearPlayerVisual(plr)

                    local hl = Instance.new("Highlight")
                    hl.Name = "PlayerEspHighlight"
                    hl.Adornee = char
                    hl.FillColor = Color3.fromRGB(255, 70, 70)
                    hl.OutlineColor = Color3.fromRGB(255, 190, 190)
                    hl.FillTransparency = 0.65
                    hl.OutlineTransparency = 0.1
                    hl.Parent = char

                    local bb, lbl = createEspBillboard(hrp, plr.Name, Color3.fromRGB(160, 20, 20))
                    entry = { highlight = hl, billboard = bb, label = lbl }
                    playerVisuals[plr] = entry
                end

                local distText = ""
                if myRoot then
                    local dist = math.floor((hrp.Position - myRoot.Position).Magnitude)
                    distText = string.format(" [%dm]", dist)
                end
                entry.label.Text = string.format("%s | %dHP%s", plr.DisplayName, math.floor(hum.Health), distText)
            else
                clearPlayerVisual(plr)
            end
        end
    end
end

-- ================= ESP ITEMS =================
local function clearItemVisual(inst)
    local entry = itemVisuals[inst]
    if not entry then return end
    if entry.billboard and entry.billboard.Parent then entry.billboard:Destroy() end
    itemVisuals[inst] = nil
end

local function clearAllItemEsp()
    for inst in pairs(itemVisuals) do
        clearItemVisual(inst)
    end
end

local function scanTrackedItems()
    local tracked = {}
    for _, container in ipairs(getItemContainers()) do
        for _, obj in ipairs(container:GetDescendants()) do
            if obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("Tool") then
                local part = getPrimaryPart(obj)
                if part then
                    tracked[obj] = part
                end
            end
        end
    end
    return tracked
end

local function stepItemEsp()
    if not itemEspEnabled then return end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local currentItems = scanTrackedItems()

    for inst, entry in pairs(itemVisuals) do
        local p = currentItems[inst]
        if not p or not p.Parent or entry.part ~= p then
            clearItemVisual(inst)
        end
    end

    for inst, part in pairs(currentItems) do
        local entry = itemVisuals[inst]
        if not entry then
            local bb, lbl = createEspBillboard(part, inst.Name, Color3.fromRGB(20, 120, 90))
            entry = { billboard = bb, label = lbl, part = part }
            itemVisuals[inst] = entry
        end

        if myRoot then
            local dist = math.floor((part.Position - myRoot.Position).Magnitude)
            entry.label.Text = string.format("%s [%dm]", inst.Name, dist)
        else
            entry.label.Text = inst.Name
        end
    end
end

-- ================= TOGGLES =================
local EspPlayerToggle = Tree:Toggle("ESP Player", false, function(state)
    playerEspEnabled = state
    if playerConn then
        playerConn:Disconnect()
        playerConn = nil
    end

    if state then
        stepPlayerEsp()
        playerConn = RunService.Heartbeat:Connect(stepPlayerEsp)
    else
        clearAllPlayerEsp()
    end
end)

local EspItemsToggle = Tree:Toggle("ESP Items", false, function(state)
    itemEspEnabled = state
    if itemConn then
        itemConn:Disconnect()
        itemConn = nil
    end

    if state then
        stepItemEsp()
        itemConn = RunService.Heartbeat:Connect(stepItemEsp)
    else
        clearAllItemEsp()
    end
end)

