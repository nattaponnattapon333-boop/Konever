local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- ตั้งค่าเริ่มต้น
local AIM_MAX_DIST = 18
local HEAD_TRANSPARENCY = 0.6
local WEAPON_TRANSPARENCY = 0.65
local scaleMultiplier = 2.0

local aimEnabled = false
local headCenterEnabled = false
local weaponScaleEnabled = false

local trackedHeadChars = {}
local trackedWeaponParts = {}
local aimBox = nil

local function createScreenGui()
	local gui
	pcall(function()
		gui = Instance.new("ScreenGui")
		gui.Name = "AllInOneCombatOverlay"
		gui.ResetOnSpawn = false
		gui.Parent = CoreGui
	end)
	if not gui or not gui.Parent then
		gui = Instance.new("ScreenGui")
		gui.Name = "AllInOneCombatOverlay"
		gui.ResetOnSpawn = false
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
	return gui
end

local screenGui = createScreenGui()

-- ปุ่มหลักเปิด/ปิดเมนูรวม (ลากได้)
local mainToggleBtn = Instance.new("TextButton")
mainToggleBtn.Size = UDim2.new(0, 170, 0, 40)
mainToggleBtn.Position = UDim2.new(0.04, 0, 0.22, 0)
mainToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 115, 200)
mainToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
mainToggleBtn.Font = Enum.Font.SourceSansBold
mainToggleBtn.TextSize = 16
mainToggleBtn.Text = "Combat Menu: OFF"
mainToggleBtn.Active = true
mainToggleBtn.Draggable = true
mainToggleBtn.Parent = screenGui

-- หน้าต่างหลักแบบลากได้
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 275, 0, 325)
mainFrame.Position = UDim2.new(0.04, 0, 0.30, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- 1. ปุ่มเปิด/ปิด Head Aim
local aimBtn = Instance.new("TextButton")
aimBtn.Size = UDim2.new(1, -20, 0, 36)
aimBtn.Position = UDim2.new(0, 10, 0, 10)
aimBtn.BackgroundColor3 = Color3.fromRGB(185, 35, 35)
aimBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
aimBtn.Font = Enum.Font.SourceSansBold
aimBtn.TextSize = 15
aimBtn.Text = "Head Aim: OFF"
aimBtn.Parent = mainFrame

-- 2. ปุ่มเปิด/ปิด Head Center
local centerBtn = Instance.new("TextButton")
centerBtn.Size = UDim2.new(1, -20, 0, 36)
centerBtn.Position = UDim2.new(0, 10, 0, 52)
centerBtn.BackgroundColor3 = Color3.fromRGB(185, 35, 35)
centerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
centerBtn.Font = Enum.Font.SourceSansBold
centerBtn.TextSize = 15
centerBtn.Text = "Head Center: OFF"
centerBtn.Parent = mainFrame

-- 3. แถบปรับขนาดอาวุธ + ปุ่มเปิด/ปิดขยายอาวุธ
local scaleLabel = Instance.new("TextLabel")
scaleLabel.Size = UDim2.new(1, -20, 0, 24)
scaleLabel.Position = UDim2.new(0, 10, 0, 94)
scaleLabel.BackgroundTransparency = 1
scaleLabel.TextColor3 = Color3.fromRGB(255, 225, 90)
scaleLabel.Font = Enum.Font.SourceSansBold
scaleLabel.TextSize = 15
scaleLabel.Text = "Weapon Scale: " .. tostring(scaleMultiplier) .. "x"
scaleLabel.Parent = mainFrame

local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.new(0, 54, 0, 32)
minusBtn.Position = UDim2.new(0, 10, 0, 120)
minusBtn.BackgroundColor3 = Color3.fromRGB(60, 65, 80)
minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusBtn.Font = Enum.Font.SourceSansBold
minusBtn.TextSize = 20
minusBtn.Text = "-"
minusBtn.Parent = mainFrame

local scaleBox = Instance.new("TextBox")
scaleBox.Size = UDim2.new(0, 127, 0, 32)
scaleBox.Position = UDim2.new(0, 74, 0, 120)
scaleBox.BackgroundColor3 = Color3.fromRGB(38, 42, 52)
scaleBox.TextColor3 = Color3.fromRGB(255, 255, 255)
scaleBox.Font = Enum.Font.SourceSansBold
scaleBox.TextSize = 15
scaleBox.ClearTextOnFocus = false
scaleBox.Text = tostring(scaleMultiplier)
scaleBox.Parent = mainFrame

local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.new(0, 54, 0, 32)
plusBtn.Position = UDim2.new(0, 211, 0, 120)
plusBtn.BackgroundColor3 = Color3.fromRGB(60, 65, 80)
plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusBtn.Font = Enum.Font.SourceSansBold
plusBtn.TextSize = 20
plusBtn.Text = "+"
plusBtn.Parent = mainFrame

local weaponScaleBtn = Instance.new("TextButton")
weaponScaleBtn.Size = UDim2.new(1, -20, 0, 36)
weaponScaleBtn.Position = UDim2.new(0, 10, 0, 158)
weaponScaleBtn.BackgroundColor3 = Color3.fromRGB(185, 35, 35)
weaponScaleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
weaponScaleBtn.Font = Enum.Font.SourceSansBold
weaponScaleBtn.TextSize = 15
weaponScaleBtn.Text = "Expand Weapon: OFF"
weaponScaleBtn.Parent = mainFrame

-- 4. ปุ่มสแกนอาวุธ/Remote และปุ่มเปิด Console
local scanBtn = Instance.new("TextButton")
scanBtn.Size = UDim2.new(0, 122, 0, 34)
scanBtn.Position = UDim2.new(0, 10, 0, 202)
scanBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 190)
scanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
scanBtn.Font = Enum.Font.SourceSansBold
scanBtn.TextSize = 14
scanBtn.Text = "Scan Weapon"
scanBtn.Parent = mainFrame

local consoleBtn = Instance.new("TextButton")
consoleBtn.Size = UDim2.new(0, 123, 0, 34)
consoleBtn.Position = UDim2.new(0, 142, 0, 202)
consoleBtn.BackgroundColor3 = Color3.fromRGB(185, 95, 30)
consoleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
consoleBtn.Font = Enum.Font.SourceSansBold
consoleBtn.TextSize = 14
consoleBtn.Text = "Open Console"
consoleBtn.Parent = mainFrame

-- ช่องสรุปผลสแกนสั้นๆ ในเมนู
local logLabel = Instance.new("TextLabel")
logLabel.Size = UDim2.new(1, -20, 0, 68)
logLabel.Position = UDim2.new(0, 10, 0, 244)
logLabel.BackgroundColor3 = Color3.fromRGB(17, 19, 24)
logLabel.TextColor3 = Color3.fromRGB(200, 235, 255)
logLabel.Font = Enum.Font.Code
logLabel.TextSize = 12
logLabel.TextWrapped = true
logLabel.TextXAlignment = Enum.TextXAlignment.Left
logLabel.TextYAlignment = Enum.TextYAlignment.Top
logLabel.Text = "Ready. กด Scan Weapon เพื่อดูข้อมูลใน Console"
logLabel.Parent = mainFrame

pcall(function()
	aimBox = Instance.new("SelectionBox")
	aimBox.Color3 = Color3.fromRGB(255, 0, 0)
	aimBox.LineThickness = 0.04
	aimBox.Parent = screenGui
end)

-- --- ฟังก์ชัน Head Aim ---
local function getClosestHead()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return nil end

	local bestHead = nil
	local bestDist = AIM_MAX_DIST
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local head = plr.Character:FindFirstChild("Head")
			if hum and hum.Health > 0 and head and head:IsA("BasePart") then
				local d = (head.Position - hrp.Position).Magnitude
				if d < bestDist then
					bestDist = d
					bestHead = head
				end
			end
		end
	end
	return bestHead
end

-- --- ฟังก์ชัน Head Center ---
local function findNeck(char, head)
	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("Motor6D") and (obj.Name == "Neck" or obj.Part1 == head) then
			return obj
		end
	end
	return nil
end

local function restoreHeadChar(char)
	local data = trackedHeadChars[char]
	if not data then return end
	pcall(function()
		if data.Neck and data.Neck.Parent then
			data.Neck.Enabled = true
		end
		if data.Head and data.Head.Parent then
			data.Head.Transparency = data.HeadTransparency
			data.Head.CanCollide = data.HeadCanCollide
			data.Head.Massless = data.HeadMassless
		end
		for part, props in pairs(data.BodyParts) do
			if part and part.Parent then
				part.CanQuery = props.CanQuery
				part.CanTouch = props.CanTouch
			end
		end
		if data.Box and data.Box.Parent then
			data.Box:Destroy()
		end
	end)
	trackedHeadChars[char] = nil
end

local function restoreAllHeadChars()
	for char in pairs(trackedHeadChars) do
		restoreHeadChar(char)
	end
end

local function updateHeadCenter(char)
	local head = char:FindFirstChild("Head")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not head or not head:IsA("BasePart") or not hrp or not hrp:IsA("BasePart") then return end

	if not trackedHeadChars[char] then
		local bodyParts = {}
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") and p ~= head then
				bodyParts[p] = { CanQuery = p.CanQuery, CanTouch = p.CanTouch }
			end
		end
		local box
		pcall(function()
			box = Instance.new("SelectionBox")
			box.Color3 = Color3.fromRGB(255, 0, 0)
			box.LineThickness = 0.045
			box.Adornee = head
			box.Parent = head
		end)
		trackedHeadChars[char] = {
			Head = head,
			HRP = hrp,
			Neck = findNeck(char, head),
			HeadTransparency = head.Transparency,
			HeadCanCollide = head.CanCollide,
			HeadMassless = head.Massless,
			BodyParts = bodyParts,
			Box = box,
		}
	end

	local data = trackedHeadChars[char]
	pcall(function()
		if data.Neck and data.Neck.Parent then
			data.Neck.Enabled = false
		else
			data.Neck = findNeck(char, head)
		end
		for part in pairs(data.BodyParts) do
			if part and part.Parent then
				part.CanQuery = false
				part.CanTouch = false
			end
		end
		head.CanCollide = false
		head.CanQuery = true
		head.CanTouch = true
		head.Massless = true
		head.Transparency = HEAD_TRANSPARENCY
		head.CFrame = hrp.CFrame
		head.AssemblyLinearVelocity = Vector3.zero
		head.AssemblyAngularVelocity = Vector3.zero
	end)
end

-- --- ฟังก์ชัน Weapon Scale ---
local function setScale(val)
	local n = tonumber(val)
	if not n then
		scaleBox.Text = tostring(scaleMultiplier)
		return
	end
	scaleMultiplier = math.clamp(math.floor(n * 10 + 0.5) / 10, 1, 10)
	scaleLabel.Text = "Weapon Scale: " .. tostring(scaleMultiplier) .. "x"
	scaleBox.Text = tostring(scaleMultiplier)
end

local function restoreWeaponPart(part)
	local d = trackedWeaponParts[part]
	if d then
		pcall(function()
			if part and part.Parent then
				part.Size = d.Size
				part.Transparency = d.Transparency
				part.CanCollide = d.CanCollide
			end
			if d.Box and d.Box.Parent then
				d.Box:Destroy()
			end
		end)
		trackedWeaponParts[part] = nil
	end
end

local function restoreAllWeaponParts()
	for part in pairs(trackedWeaponParts) do
		restoreWeaponPart(part)
	end
end

local function getEquippedTool()
	local char = LocalPlayer.Character
	if not char then return nil end
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Tool") then
			return child
		end
	end
	return nil
end

local function updateWeaponScale()
	local tool = getEquippedTool()
	if not tool then
		restoreAllWeaponParts()
		return
	end

	local activeParts = {}
	for _, obj in ipairs(tool:GetDescendants()) do
		if obj:IsA("BasePart") then
			activeParts[obj] = true
			if not trackedWeaponParts[obj] then
				local box
				pcall(function()
					box = Instance.new("SelectionBox")
					box.Color3 = Color3.fromRGB(0, 200, 255)
					box.LineThickness = 0.03
					box.Adornee = obj
					box.Parent = obj
				end)
				trackedWeaponParts[obj] = {
					Size = obj.Size,
					Transparency = obj.Transparency,
					CanCollide = obj.CanCollide,
					Box = box,
				}
			end

			local origSize = trackedWeaponParts[obj].Size
			pcall(function()
				obj.Size = origSize * scaleMultiplier
				obj.Transparency = math.max(trackedWeaponParts[obj].Transparency, WEAPON_TRANSPARENCY)
				obj.CanCollide = false
			end)
		end
	end

	for part in pairs(trackedWeaponParts) do
		if not activeParts[part] or not part:IsDescendantOf(tool) then
			restoreWeaponPart(part)
		end
	end
end

-- --- ฟังก์ชันสแกนอาวุธและ Remote ---
local function scanWeaponAndRemotes()
	local tool = getEquippedTool()
	local toolName = tool and tool.Name or "None"
	local partCount = 0
	local remoteCount = 0

	print("========== [SCAN WEAPON & REMOTES] ==========")
	print("Equipped Tool:", toolName)

	if tool then
		for _, obj in ipairs(tool:GetDescendants()) do
			if obj:IsA("BasePart") then
				partCount += 1
				print("  [Part]", obj:GetFullName(), "Size:", obj.Size)
			elseif obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
				remoteCount += 1
				print("  [Tool Remote]", obj.ClassName, obj:GetFullName())
			end
		end
	end

	for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
		if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
			remoteCount += 1
		end
	end

	print("Total Tool Parts:", partCount, "| Total Remotes (Tool+RepStorage):", remoteCount)
	print("=============================================")

	logLabel.Text = string.format(
		"Tool: %s\nParts: %d | Remotes: %d\nดูรายละเอียดเพิ่มใน Console (F9)",
		toolName,
		partCount,
		remoteCount
	)
end

-- --- การทำงานของปุ่มต่างๆ ---
local function setBtnState(btn, prefix, state)
	btn.Text = prefix .. (state and ": ON" or ": OFF")
	btn.BackgroundColor3 = state and Color3.fromRGB(35, 165, 85) or Color3.fromRGB(185, 35, 35)
end

mainToggleBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = not mainFrame.Visible
	mainToggleBtn.Text = mainFrame.Visible and "Combat Menu: ON" or "Combat Menu: OFF"
end)

aimBtn.MouseButton1Click:Connect(function()
	aimEnabled = not aimEnabled
	setBtnState(aimBtn, "Head Aim", aimEnabled)
	if not aimEnabled and aimBox then
		aimBox.Adornee = nil
	end
end)

centerBtn.MouseButton1Click:Connect(function()
	headCenterEnabled = not headCenterEnabled
	setBtnState(centerBtn, "Head Center", headCenterEnabled)
	if not headCenterEnabled then
		restoreAllHeadChars()
	end
end)

weaponScaleBtn.MouseButton1Click:Connect(function()
	weaponScaleEnabled = not weaponScaleEnabled
	setBtnState(weaponScaleBtn, "Expand Weapon", weaponScaleEnabled)
	if not weaponScaleEnabled then
		restoreAllWeaponParts()
	end
end)

minusBtn.MouseButton1Click:Connect(function()
	setScale(scaleMultiplier - 0.5)
end)

plusBtn.MouseButton1Click:Connect(function()
	setScale(scaleMultiplier + 0.5)
end)

scaleBox.FocusLost:Connect(function()
	setScale(scaleBox.Text)
end)

scanBtn.MouseButton1Click:Connect(function()
	scanWeaponAndRemotes()
end)

consoleBtn.MouseButton1Click:Connect(function()
	pcall(function()
		StarterGui:SetCore("DevConsoleVisible", true)
	end)
end)

-- --- ลูปอัปเดตหลัก ---
RunService.RenderStepped:Connect(function()
	local camera = Workspace.CurrentCamera

	if aimEnabled then
		local targetHead = getClosestHead()
		if aimBox then
			aimBox.Adornee = targetHead
		end
		if targetHead and camera then
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, targetHead.Position)
		end
	elseif aimBox then
		aimBox.Adornee = nil
	end

	if headCenterEnabled then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				updateHeadCenter(plr.Character)
			end
		end
	end

	if weaponScaleEnabled then
		updateWeaponScale()
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	if plr.Character then
		restoreHeadChar(plr.Character)
	end
end)
