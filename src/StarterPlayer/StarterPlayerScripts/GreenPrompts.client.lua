-- LocalScript: put in StarterPlayer > StarterPlayerScripts and name it "GreenPrompts".
-- Replaces the default Roblox "Press E" popups on EVERY ProximityPrompt in the game
-- (training, eggs, shops, doors...) with a chunky green button that says the key, e.g. "E".
-- Style matches the red STOP button: rounded, dark-to-light gradient, dark border,
-- white text with a thick black outline. Holding a prompt fills the button up.
-- You don't need to change your prompts: this script sets them to Custom style itself.

local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

-- ===== Settings =====
local DARK_GREEN  = Color3.fromRGB(30, 150, 45)   -- bottom of the button
local LIGHT_GREEN = Color3.fromRGB(120, 235, 110) -- top of the button
local BORDER      = Color3.fromRGB(15, 90, 25)    -- darker green edge
local SHOW_ACTION_TEXT = true                     -- small "Train" label above the button; false = just "E"

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local POP = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local QUICK = TweenInfo.new(0.1)

local function keyText(prompt, inputType)
	if inputType == Enum.ProximityPromptInputType.Touch then
		return "TAP"
	elseif inputType == Enum.ProximityPromptInputType.Gamepad then
		local key = prompt.GamepadKeyCode.Name
		return (key:gsub("^Button", ""))
	end
	local key = UserInputService:GetStringForKeyCode(prompt.KeyboardKeyCode)
	if key == "" then key = prompt.KeyboardKeyCode.Name end
	return key:upper()
end

local function outlinedText(parent, text, maxSize)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = Enum.Font.FredokaOne
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextScaled = true
	l.Parent = parent
	local s = Instance.new("UIStroke") -- thick black outline like the STOP text
	s.Thickness = 3
	s.Color = Color3.new(0, 0, 0)
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = l
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = maxSize
	c.Parent = l
	return l
end

local function build(prompt, inputType)
	local board = Instance.new("BillboardGui")
	board.Name = "GreenPrompt"
	board.AlwaysOnTop = true
	board.Size = UDim2.fromOffset(110, SHOW_ACTION_TEXT and 100 or 70)
	board.StudsOffset = Vector3.new(0, 2, 0)
	board.Adornee = prompt.Parent
	board.Active = true

	if SHOW_ACTION_TEXT and prompt.ActionText ~= "" then
		local action = outlinedText(board, prompt.ActionText, 24)
		action.Size = UDim2.new(1, 0, 0, 26)
	end

	local button = Instance.new("TextButton") -- TextButton so mobile players can tap it
	button.Text = ""
	button.AutoButtonColor = false
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = UDim2.new(0.5, 0, 1, -4)
	button.Size = UDim2.fromOffset(90, 60)
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.Parent = board
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 12)

	local grad = Instance.new("UIGradient") -- light on top, dark on bottom
	grad.Color = ColorSequence.new(LIGHT_GREEN, DARK_GREEN)
	grad.Rotation = 90
	grad.Parent = button

	local edge = Instance.new("UIStroke")
	edge.Thickness = 4
	edge.Color = BORDER
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = button

	-- shiny strip across the top, like the highlight on the STOP button
	local shine = Instance.new("Frame")
	shine.BackgroundColor3 = Color3.new(1, 1, 1)
	shine.BackgroundTransparency = 0.7
	shine.BorderSizePixel = 0
	shine.Position = UDim2.new(0, 6, 0, 4)
	shine.Size = UDim2.new(1, -12, 0.3, 0)
	shine.Parent = button
	Instance.new("UICorner", shine).CornerRadius = UDim.new(0, 8)

	-- hold progress (only shows for prompts with HoldDuration > 0)
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = Color3.new(1, 1, 1)
	fill.BackgroundTransparency = 0.55
	fill.BorderSizePixel = 0
	fill.AnchorPoint = Vector2.new(0, 1)
	fill.Position = UDim2.fromScale(0, 1)
	fill.Size = UDim2.fromScale(1, 0)
	fill.Parent = button
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 12)

	local key = outlinedText(button, keyText(prompt, inputType), 40)
	key.Size = UDim2.fromScale(1, 1)
	key.ZIndex = 3

	local scale = Instance.new("UIScale")
	scale.Scale = 0
	scale.Parent = button
	TweenService:Create(scale, POP, { Scale = 1 }):Play()

	local connections = {}
	local holdTween
	table.insert(connections, prompt.PromptButtonHoldBegan:Connect(function()
		holdTween = TweenService:Create(fill, TweenInfo.new(prompt.HoldDuration), { Size = UDim2.fromScale(1, 1) })
		holdTween:Play()
	end))
	table.insert(connections, prompt.PromptButtonHoldEnded:Connect(function()
		if holdTween then holdTween:Cancel() end
		fill.Size = UDim2.fromScale(1, 0)
	end))
	table.insert(connections, prompt.Triggered:Connect(function()
		TweenService:Create(scale, QUICK, { Scale = 0.85 }):Play()
		task.delay(0.1, function() TweenService:Create(scale, POP, { Scale = 1 }):Play() end)
	end))

	-- tapping / clicking the button works too
	table.insert(connections, button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			prompt:InputHoldBegin()
		end
	end))
	table.insert(connections, button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			prompt:InputHoldEnd()
		end
	end))

	board.Parent = playerGui

	return function()
		for _, c in ipairs(connections) do c:Disconnect() end
		local t = TweenService:Create(scale, TweenInfo.new(0.15), { Scale = 0 })
		t:Play()
		t.Completed:Connect(function() board:Destroy() end)
	end
end

ProximityPromptService.PromptShown:Connect(function(prompt, inputType)
	if prompt.Style == Enum.ProximityPromptStyle.Default then return end -- default prompts are switched below
	local cleanup = build(prompt, inputType)
	prompt.PromptHidden:Once(cleanup)
end)

-- Switch every prompt (existing and future) to Custom so Roblox's grey popup is hidden
local function makeCustom(obj)
	if obj:IsA("ProximityPrompt") then
		obj.Style = Enum.ProximityPromptStyle.Custom
	end
end
for _, obj in ipairs(workspace:GetDescendants()) do makeCustom(obj) end
workspace.DescendantAdded:Connect(makeCustom)
