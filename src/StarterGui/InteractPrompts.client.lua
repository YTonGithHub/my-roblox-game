-- LocalScript: put in StarterGui and name it "InteractPrompts".
-- Replaces the default interaction prompt on EVERY ProximityPrompt in the game with the green key button.
-- Training (and anything else you interact with) shows its key, "E" by default.
-- Tip: set a prompt's ActionText ("Train", "Open"...) and it shows under the button.

local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InteractButton = require(ReplicatedStorage:WaitForChild("InteractButton"))
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local function keyText(prompt)
	if UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled then
		return "A"
	end
	local code = prompt.KeyboardKeyCode
	if code == Enum.KeyCode.Unknown then return "E" end
	return code.Name
end

-- Custom style hides Roblox's default prompt so only our button shows
local function useCustomStyle(instance)
	if instance:IsA("ProximityPrompt") then
		instance.Style = Enum.ProximityPromptStyle.Custom
	end
end
for _, instance in ipairs(workspace:GetDescendants()) do
	useCustomStyle(instance)
end
workspace.DescendantAdded:Connect(useCustomStyle)

ProximityPromptService.PromptShown:Connect(function(prompt, inputType)
	local gui = Instance.new("BillboardGui")
	gui.Name = "InteractPrompt"
	gui.Adornee = prompt.Parent
	gui.Size = UDim2.fromOffset(150, 110)
	gui.StudsOffset = Vector3.new(0, 2, 0)
	gui.AlwaysOnTop = true
	gui.ResetOnSpawn = false
	gui.Parent = playerGui

	local button = InteractButton.new(keyText(prompt), UDim2.fromOffset(110, 56))
	button.AnchorPoint = Vector2.new(0.5, 0)
	button.Position = UDim2.fromScale(0.5, 0)
	button.Parent = gui

	local action = Instance.new("TextLabel")
	action.BackgroundTransparency = 1
	action.AnchorPoint = Vector2.new(0.5, 0)
	action.Position = UDim2.new(0.5, 0, 0, 62)
	action.Size = UDim2.new(1, 0, 0, 28)
	action.Text = prompt.ActionText
	action.Font = Enum.Font.FredokaOne
	action.TextSize = 22
	action.TextColor3 = Color3.new(1, 1, 1)
	action.TextStrokeTransparency = 0
	action.Parent = gui

	-- Tap / click triggers it too (mobile and mouse)
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1 then
			prompt:InputHoldBegin()
		end
	end)
	button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1 then
			prompt:InputHoldEnd()
		end
	end)

	prompt.PromptHidden:Wait()
	gui:Destroy()
end)
