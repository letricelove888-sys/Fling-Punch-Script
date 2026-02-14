-- All-in-one Combat GUI (Punch = E Key)

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")
local hrp = char:WaitForChild("HumanoidRootPart")

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AllInOneGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(220,160)
frame.Position = UDim2.fromScale(0.4,0.4)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

local corner = Instance.new("UICorner", frame)
corner.CornerRadius = UDim.new(0,14)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,35)
title.BackgroundTransparency = 1
title.Text = "Combat GUI"
title.TextScaled = true
title.TextColor3 = Color3.new(1,1,1)

-- Info Label
local info = Instance.new("TextLabel", frame)
info.Position = UDim2.new(0.1,0,0.32,0)
info.Size = UDim2.new(0.8,0,0.2,0)
info.BackgroundTransparency = 1
info.Text = "Press E to Punch"
info.TextScaled = true
info.TextColor3 = Color3.fromRGB(200,200,200)

-- Fling Toggle Button
local flingBtn = Instance.new("TextButton", frame)
flingBtn.Position = UDim2.new(0.1,0,0.6,0)
flingBtn.Size = UDim2.new(0.8,0,0.25,0)
flingBtn.Text = "Touch Fling: OFF"
flingBtn.TextScaled = true
flingBtn.BackgroundColor3 = Color3.fromRGB(80,80,80)

-- Punch Animation
local anim = Instance.new("Animation")
anim.AnimationId = "rbxassetid://484200742" -- punch animation
local punchTrack = hum:LoadAnimation(anim)

-- States
local flingEnabled = false
local punching = false
local punchCooldown = 0.6

-- Punch Function
local function punch()
	if punching then return end
	punching = true

	punchTrack:Play()

	-- Hitbox
	local hitbox = Instance.new("Part")
	hitbox.Size = Vector3.new(4,4,4)
	hitbox.Transparency = 1
	hitbox.CanCollide = false
	hitbox.Anchored = true
	hitbox.CFrame = hrp.CFrame * CFrame.new(0,0,-3)
	hitbox.Parent = workspace

	for _,v in ipairs(hitbox:GetTouchingParts()) do
		local otherChar = v.Parent
		if otherChar and otherChar ~= char then
			local ohrp = otherChar:FindFirstChild("HumanoidRootPart")
			if ohrp then
				ohrp.Velocity =
					hrp.CFrame.LookVector * 90 +
					Vector3.new(0,45,0)
			end
		end
	end

	task.wait(0.15)
	hitbox:Destroy()

	task.wait(punchCooldown)
	punching = false
end

-- E Key Detection
UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.E then
		punch()
	end
end)

-- Toggle Fling
flingBtn.MouseButton1Click:Connect(function()
	flingEnabled = not flingEnabled
	flingBtn.Text = "Touch Fling: " .. (flingEnabled and "ON" or "OFF")
	flingBtn.BackgroundColor3 =
		flingEnabled and Color3.fromRGB(60,200,60)
		or Color3.fromRGB(80,80,80)
end)

-- Touch Fling Logic
hrp.Touched:Connect(function(hit)
	if not flingEnabled then return end
	local otherChar = hit.Parent
	if otherChar and otherChar ~= char then
		local ohrp = otherChar:FindFirstChild("HumanoidRootPart")
		if ohrp then
			ohrp.Velocity = Vector3.new(
				math.random(-200,200),
				150,
				math.random(-200,200)
			)
		end
	end
end)
