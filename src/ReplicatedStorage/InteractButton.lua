-- ModuleScript: put in ReplicatedStorage and name it "InteractButton".
-- Builds the chunky "STOP"-style button (rounded, dark border, dotted shine, white text with black outline)
-- in green: dark green at the bottom blending into light green at the top.

local TweenService = game:GetService("TweenService")

local InteractButton = {}

local DARK_GREEN = Color3.fromRGB(20, 120, 50)
local LIGHT_GREEN = Color3.fromRGB(120, 235, 110)
local BORDER_GREEN = Color3.fromRGB(10, 70, 30)

-- Returns the button (a TextButton). `text` is the key shown, e.g. "E".
function InteractButton.new(text, size)
	local button = Instance.new("TextButton")
	button.Name = "InteractButton"
	button.AutoButtonColor = false
	button.Size = size or UDim2.fromOffset(150, 64)
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.Text = ""
	button.ClipsDescendants = true

	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 12)

	local border = Instance.new("UIStroke")
	border.Color = BORDER_GREEN
	border.Thickness = 3
	border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	border.Parent = button

	-- Light green at the top, dark green at the bottom
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(LIGHT_GREEN, DARK_GREEN)
	gradient.Parent = button

	-- Subtle dotted pattern like the original
	local pattern = Instance.new("Frame")
	pattern.Name = "Pattern"
	pattern.BackgroundTransparency = 1
	pattern.Size = UDim2.fromScale(1, 1)
	pattern.Parent = button
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(8, 8)
	grid.CellPadding = UDim2.fromOffset(2, 2)
	grid.Parent = pattern
	for _ = 1, 90 do
		local dot = Instance.new("Frame")
		dot.BackgroundColor3 = Color3.new(1, 1, 1)
		dot.BackgroundTransparency = 0.9
		dot.BorderSizePixel = 0
		dot.Parent = pattern
	end

	-- Text (drop shadow label + main label with thick black outline)
	local function makeLabel(name, color, offset, z)
		local label = Instance.new("TextLabel")
		label.Name = name
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.new(0.5, offset, 0.5, offset)
		label.Size = UDim2.fromScale(0.9, 0.8)
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextColor3 = color
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.ZIndex = z
		label.Parent = button
		return label
	end
	makeLabel("Shadow", Color3.new(0, 0, 0), 3, 2)
	local main = makeLabel("Text", Color3.new(1, 1, 1), 0, 3)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.new(0, 0, 0)
	stroke.Thickness = 3
	stroke.Parent = main

	-- Hover / press feedback
	local scale = Instance.new("UIScale")
	scale.Parent = button
	local info = TweenInfo.new(0.1, Enum.EasingStyle.Quad)
	button.MouseEnter:Connect(function() TweenService:Create(scale, info, { Scale = 1.06 }):Play() end)
	button.MouseLeave:Connect(function() TweenService:Create(scale, info, { Scale = 1 }):Play() end)
	button.MouseButton1Down:Connect(function() TweenService:Create(scale, info, { Scale = 0.94 }):Play() end)
	button.MouseButton1Up:Connect(function() TweenService:Create(scale, info, { Scale = 1.06 }):Play() end)

	return button
end

return InteractButton
