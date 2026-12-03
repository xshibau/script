local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer
local ParentGui = (gethui and gethui()) or CoreGui or Player:WaitForChild("PlayerGui")

-- Xóa UI cũ nếu chạy lại script
if ParentGui:FindFirstChild("UltraDarkOverlay") then
    ParentGui.UltraDarkOverlay:Destroy()
end
if Lighting:FindFirstChild("OverlayBlurEffect") then
    Lighting.OverlayBlurEffect:Destroy()
end

-- Tạo hiệu ứng làm mờ nhẹ cảnh vật phía sau
local Blur = Instance.new("BlurEffect")
Blur.Name = "OverlayBlurEffect"
Blur.Size = 8 -- Độ mờ nhẹ, vẫn nhìn rõ nhân vật/quái đang farm
Blur.Parent = Lighting

-- ScreenGui chính (che toàn bộ kể cả thanh TopBar)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UltraDarkOverlay"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentGui

-- Lớp nền đen bán trong suốt
local Background = Instance.new("Frame")
Background.Name = "DarkBackground"
Background.Size = UDim2.new(1, 0, 1, 0)
Background.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
Background.BackgroundTransparency = 0.38 -- 0 là đen kịt, 1 là trong suốt (0.38 nhìn xuyên qua rất dịu)
Background.BorderSizePixel = 0
Background.Parent = ScreenGui

-- Hiệu ứng chuyển sắc nhẹ cho nền sang trọng hơn
local BgGradient = Instance.new("UIGradient")
BgGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 15, 25)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(5, 5, 8)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 25))
})
BgGradient.Rotation = 45
BgGradient.Parent = Background

-- Khung chứa Logo & Chữ ở chính giữa
local CenterContainer = Instance.new("Frame")
CenterContainer.Name = "CenterContainer"
CenterContainer.AnchorPoint = Vector2.new(0.5, 0.5)
CenterContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
CenterContainer.Size = UDim2.new(0, 420, 0, 260)
CenterContainer.BackgroundTransparency = 1
CenterContainer.Parent = Background

-- Vòng sáng hào quang sau Logo
local GlowRing = Instance.new("Frame")
GlowRing.Name = "GlowRing"
GlowRing.AnchorPoint = Vector2.new(0.5, 0.5)
GlowRing.Position = UDim2.new(0.5, 0, 0.32, 0)
GlowRing.Size = UDim2.new(0, 115, 0, 115)
GlowRing.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
GlowRing.BackgroundTransparency = 0.85
GlowRing.Parent = CenterContainer

local RingCorner = Instance.new("UICorner")
RingCorner.CornerRadius = UDim.new(1, 0)
RingCorner.Parent = GlowRing

local RingStroke = Instance.new("UIStroke")
RingStroke.Thickness = 2.5
RingStroke.Color = Color3.fromRGB(0, 225, 255)
RingStroke.Parent = GlowRing

local RingGradient = Instance.new("UIGradient")
RingGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 240, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(170, 0, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 240, 255))
})
RingGradient.Parent = RingStroke

-- Logo ở giữa (Thay ID ảnh của mày vào đây)
local Logo = Instance.new("ImageLabel")
Logo.Name = "Logo"
Logo.AnchorPoint = Vector2.new(0.5, 0.5)
Logo.Position = UDim2.new(0.5, 0, 0.32, 0)
Logo.Size = UDim2.new(0, 90, 0, 90)
Logo.BackgroundTransparency = 1
Logo.Image = "rbxassetid://6031075938" -- Đổi ID logo của mày vào đây
Logo.ScaleType = Enum.ScaleType.Fit
Logo.Parent = CenterContainer

-- Tiêu đề chính siêu nét
local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.AnchorPoint = Vector2.new(0.5, 0.5)
Title.Position = UDim2.new(0.5, 0, 0.65, 0)
Title.Size = UDim2.new(1, 0, 0, 45)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBlack
Title.Text = "AUTO FARM HUB" -- Đổi tên Hub của mày
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 34
Title.Parent = CenterContainer

local TitleGradient = Instance.new("UIGradient")
TitleGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(140, 235, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
})
TitleGradient.Parent = Title

local TitleStroke = Instance.new("UIStroke")
TitleStroke.Thickness = 1.5
TitleStroke.Color = Color3.fromRGB(0, 180, 255)
TitleStroke.Transparency = 0.4
TitleStroke.Parent = Title

-- Dòng chữ phụ trạng thái bên dưới
local SubTitle = Instance.new("TextLabel")
SubTitle.Name = "SubTitle"
SubTitle.AnchorPoint = Vector2.new(0.5, 0.5)
SubTitle.Position = UDim2.new(0.5, 0, 0.82, 0)
SubTitle.Size = UDim2.new(1, 0, 0, 25)
SubTitle.BackgroundTransparency = 1
SubTitle.Font = Enum.Font.GothamMedium
SubTitle.Text = "Status: Farming Level • Nhấn [RightShift] để ẩn/hiện"
SubTitle.TextColor3 = Color3.fromRGB(185, 195, 210)
SubTitle.TextSize = 15
SubTitle.Parent = CenterContainer

-- Animation xoay vòng sáng + nhịp thở cho Logo
task.spawn(function()
    local rot = 0
    while ScreenGui and ScreenGui.Parent do
        rot = (rot + 1.5) % 360
        RingGradient.Rotation = rot
        task.wait(0.02)
    end
end)

local pulseTween = TweenService:Create(
    GlowRing,
    TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    {Size = UDim2.new(0, 128, 0, 128), BackgroundTransparency = 0.72}
)
pulseTween:Play()

-- Phím tắt RightShift để bật/tắt nhanh
game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
        ScreenGui.Enabled = not ScreenGui.Enabled
        Blur.Enabled = ScreenGui.Enabled
    end
end)

task.spawn(funciton()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LP = Players.LocalPlayer
local Farming = true
local LastQuestTime = 0
local QuestReacceptInterval = 10 -- Cứ 35 giây tự bay về vị trí nhận quest kích hoạt Prompt lại

-- BẢNG CẤU HÌNH LEVEL
local LevelData = {
    -- Floppa Island
    { Min = 1, Max = 49, Mob = "Floppa", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 50, Max = 99, Mob = "Golden Floppa", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
    { Min = 100, Max = 149, Mob = "Big Floppa", QuestPos = Vector3.new(470.34, -3.55, -1405.37) },
    { Min = 150, Max = 199, Mob = "Doge", QuestPos = Vector3.new(869.21, -37.04, -734.88) },
    { Min = 200, Max = 249, Mob = "Cheems", QuestPos = Vector3.new(902.18, -37.04, -1505.12) },
    { Min = 250, Max = 299, Mob = "Walter Dog", QuestPos = Vector3.new(10.00, -37.04, -1033.44) },

    -- Snow Island
    { Min = 300, Max = 349, Mob = "Staring Fish", QuestPos = Vector3.new(-2942.80, -55.28, -1875.39) },
    { Min = 350, Max = 399, Mob = "Hamster", QuestPos = Vector3.new(-3146.23, -55.25, -1808.17) },
    { Min = 400, Max = 449, Mob = "Snow Tree", QuestPos = Vector3.new(-2923.60, -77.63, -2324.18) },
    { Min = 450, Max = 499, Mob = "The Rock", QuestPos = Vector3.new(-2994.80, -55.28, -1752.94) },
    { Min = 500, Max = 549, Mob = "Banana Cat", QuestPos = Vector3.new(-3391.75, -51.42, -2150.74) },
    { Min = 550, Max = 599, Mob = "Sus Face", QuestPos = Vector3.new(-3391.75, -51.42, -2150.74) },

    -- Gorilla Island
    { Min = 600, Max = 649, Mob = "Egg Dog", QuestPos = Vector3.new(-3064.10, -91.05, 588.28) },
    { Min = 650, Max = 699, Mob = "Popcat", QuestPos = Vector3.new(-3390.53, -91.10, 446.87) },
    { Min = 700, Max = 749, Mob = "Gorilla King", QuestPos = Vector3.new(-3685.47, -91.49, 360.64) },

    -- Sand Island
    { Min = 750, Max = 799, Mob = "Smiling Cat", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
    { Min = 800, Max = 849, Mob = "Killerfish", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 850, Max = 899, Mob = "Bingus", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
    { Min = 900, Max = 949, Mob = "Obamid", QuestPos = Vector3.new(565.30, -37.04, -558.12) },

    -- Pumpkin Island
    { Min = 950, Max = 999, Mob = "Floppy", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
    { Min = 1000, Max = 1049, Mob = "Creepy Head", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 1050, Max = 1099, Mob = "Scary Skull", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
    { Min = 1100, Max = 1149, Mob = "Giant Pumpkin", QuestPos = Vector3.new(565.30, -37.04, -558.12) },

    -- Sus Mountain
    { Min = 1150, Max = 1199, Mob = "Pink Absorber", QuestPos = Vector3.new(562.50, -37.04, -912.42) },

    -- Moai Island
    { Min = 1200, Max = 1249, Mob = "Troll Face", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 1250, Max = 1299, Mob = "Uncanny Cat", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
    { Min = 1300, Max = 1349, Mob = "Quandale Dingle", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 1350, Max = 1399, Mob = "Moai", QuestPos = Vector3.new(562.50, -37.04, -912.42) },

    -- Noob Arena
    { Min = 1400, Max = 1449, Mob = "Evil Noob", QuestPos = Vector3.new(565.30, -37.04, -558.12) },

    -- Sus Island
    { Min = 1450, Max = 1499, Mob = "Red Sus", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
    { Min = 1500, Max = 1549, Mob = "Sus Duck", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 1550, Max = 1699, Mob = "Lord Sus", QuestPos = Vector3.new(562.50, -37.04, -912.42) },

    -- Forgotten Island
    { Min = 1700, Max = 1749, Mob = "Sigma Man", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 1750, Max = 1799, Mob = "Dancing Cat", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
    { Min = 1800, Max = 1849, Mob = "Toothless Dragon", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 1850, Max = 1899, Mob = "Manly Nuggets", QuestPos = Vector3.new(562.50, -37.04, -912.42) },

    -- PvP Arena
    { Min = 1900, Max = 1949, Mob = "Huh Cat", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 1950, Max = 1999, Mob = "Mystical Tree", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
    { Min = 2000, Max = 2049, Mob = "Old Man", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 2050, Max = 2099, Mob = "Nyan Cat", QuestPos = Vector3.new(562.50, -37.04, -912.42) },

    -- MrBeast Island
    { Min = 2100, Max = 2149, Mob = "Baller", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 2150, Max = 2199, Mob = "Slicer", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
    { Min = 2200, Max = 2249, Mob = "Rick Roller", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 2250, Max = 2299, Mob = "Gigachad", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
    { Min = 2300, Max = 2349, Mob = "MrBeast", QuestPos = Vector3.new(565.30, -37.04, -558.12) },
    { Min = 2350, Max = 2400, Mob = "Handsome Man", QuestPos = Vector3.new(562.50, -37.04, -912.42) },
}

local WeaponName = "" -- Để "" để tự lấy Tool bất kỳ, hoặc điền tên chính xác
local FlyHeight = 9 -- Bay trên đầu mob tầm 5-7 stud
local FlySpeed = 300  -- Tốc độ bay
local PromptRadius = 25

local function GetHRP()
	local char = LP.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function GetLevel()
	local ls = LP:FindFirstChild("leaderstats")
	if ls then
		for _, v in ipairs(ls:GetChildren()) do
			if v:IsA("IntValue") or v:IsA("NumberValue") then
				local n = string.lower(v.Name)
				if n == "level" or n == "lv" or n == "lvl" or string.find(n, "level") or string.find(n, "lv") then
					return tonumber(v.Value) or 1
				end
			end
		end
	end

	for _, obj in ipairs(LP:GetDescendants()) do
		if obj:IsA("IntValue") or obj:IsA("NumberValue") then
			local n = string.lower(obj.Name)
			if n == "level" or n == "lv" or n == "lvl" then
				return tonumber(obj.Value) or 1
			end
		end
	end

	for attrName, attrVal in pairs(LP:GetAttributes()) do
		local n = string.lower(attrName)
		if (n == "level" or n == "lv" or n == "lvl") and tonumber(attrVal) then
			return tonumber(attrVal)
		end
	end

	return 1
end

local function GetRule()
	local lv = GetLevel()
	for _, r in ipairs(LevelData) do
		if lv >= r.Min and lv <= r.Max then
			return r, lv
		end
	end
	return LevelData[#LevelData], lv
end

local function IsQuestCompletedOrMissing()
	return false
end

local function EquipWeapon()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local bp = LP:FindFirstChild("Backpack")
	if not char or not hum or not bp then return end

	if char:FindFirstChildOfClass("Tool") then return end

	local tool = (WeaponName ~= "" and bp:FindFirstChild(WeaponName)) or bp:FindFirstChildOfClass("Tool")
	if tool and tool:IsA("Tool") then
		hum:EquipTool(tool)
		task.wait(0.05)
		if tool.Parent ~= char then
			tool.Parent = char
		end
	end
end

local function ClickAttack()
	local char = LP.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if tool and typeof(tool.Activate) == "function" then
		pcall(function() tool:Activate() end)
	end
	if typeof(mouse1click) == "function" then
		pcall(mouse1click)
	else
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(500, 500, 0, true, game, 0)
			task.wait(0.02)
			VirtualInputManager:SendMouseButtonEvent(500, 500, 0, false, game, 0)
		end)
	end
end

local function TriggerNearestPrompt(centerPos, maxDist)
	local hrp = GetHRP()
	if not hrp then return false end

	local bestPrompt = nil
	local bestDist = maxDist or PromptRadius

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") and obj.Enabled then
			local parent = obj.Parent
			local pPos = parent and (
				(parent:IsA("BasePart") and parent.Position)
				or (parent:IsA("Attachment") and parent.WorldPosition)
				or (parent:IsA("Model") and parent:GetPivot().Position)
			)
			if pPos then
				local dCenter = (pPos - centerPos).Magnitude
				local dPlayer = (pPos - hrp.Position).Magnitude
				if dCenter <= bestDist and dPlayer <= (bestDist + 10) and dCenter < bestDist then
					bestDist = dCenter
					bestPrompt = obj
				end
			end
		end
	end

	if not bestPrompt then return false end

	local oldHold = bestPrompt.HoldDuration
	local oldMaxDist = bestPrompt.MaxActivationDistance
	bestPrompt.HoldDuration = 0
	bestPrompt.MaxActivationDistance = math.max(oldMaxDist, bestDist + 15)

	pcall(function()
		if typeof(fireproximityprompt) == "function" then
			fireproximityprompt(bestPrompt)
		end
		bestPrompt:InputHoldBegin()
		task.wait(0.03)
		bestPrompt:InputHoldEnd()
	end)

	bestPrompt.HoldDuration = oldHold
	bestPrompt.MaxActivationDistance = oldMaxDist
	return true
end

local function FlyToFixedPos(targetPos)
	local hrp = GetHRP()
	if not hrp then return false end

	while Farming and hrp.Parent do
		local diff = targetPos - hrp.Position
		local dist = diff.Magnitude
		if dist <= 4.5 then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			return true
		end

		local dt = RunService.Heartbeat:Wait()
		local step = math.min(dist, FlySpeed * dt)
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = CFrame.new(hrp.Position + diff.Unit * step)
	end
	return false
end

local function GetAllMonstersByName(mobName)
	local list = {}
	local monsterFolder = workspace:FindFirstChild("Monster")
	if not monsterFolder then return list end

	for _, item in ipairs(monsterFolder:GetChildren()) do
		if item.Name == mobName then
			local hum = item:FindFirstChildOfClass("Humanoid")
			local root = (item:IsA("Model") and (item:FindFirstChild("HumanoidRootPart") or item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart")))
				or (item:IsA("BasePart") and item)
			if root and root.Parent and (not hum or hum.Health > 0) then
				table.insert(list, { Model = item, Root = root, Hum = hum })
			end
		end
	end
	return list
end

-- CHẠY NGAY KHI INJECT
task.spawn(function()
	local activeRule = nil
	LastQuestTime = -QuestReacceptInterval

	while Farming do
		local rule, lv = GetRule()
		local ruleChanged = (activeRule ~= rule)

		if ruleChanged then
			activeRule = rule
			print("[AutoFarm] Đổi nhóm level -> Lv:", lv, "| Mob:", rule.Mob)
		end

		local now = os.clock()
		local needQuest = ruleChanged
			or IsQuestCompletedOrMissing()
			or ((now - LastQuestTime) >= QuestReacceptInterval)

		if needQuest then
			if FlyToFixedPos(rule.QuestPos) then
				task.wait(0.1)
				TriggerNearestPrompt(rule.QuestPos, PromptRadius)
				LastQuestTime = os.clock()
			end
		end

		local mobs = GetAllMonstersByName(rule.Mob)
		local target = mobs[1]

		if target and target.Root then
			local mPos = target.Root.Position
			local abovePos = mPos + Vector3.new(0, FlyHeight, 0)
			local hrp = GetHRP()

			if hrp then
				if (hrp.Position - abovePos).Magnitude > 4.5 then
					local diff = abovePos - hrp.Position
					local dt = RunService.Heartbeat:Wait()
					local step = math.min(diff.Magnitude, FlySpeed * dt)
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = CFrame.new(hrp.Position + diff.Unit * step)
				else
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = CFrame.lookAt(abovePos, mPos)
					EquipWeapon()
					ClickAttack()
				end
			end
		else
			if FlyToFixedPos(rule.QuestPos) then
				TriggerNearestPrompt(rule.QuestPos, PromptRadius)
				LastQuestTime = os.clock()
			end
		end

		task.wait()
	end
end)
end)
