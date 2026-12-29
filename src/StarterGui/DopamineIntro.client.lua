-- LocalScript: put in StarterGui and name it "DopamineIntro".
-- Plays a short, colorful intro when a player joins. Tap anywhere or press Skip to close it.
-- No strobing: nothing flashes more than about once per second (photosensitivity-safe).

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

-- ===== Settings =====
local VIDEO_ID = ""            -- optional: "rbxassetid://123456" of a video you uploaded; leave "" to use the built-in animation
local SOUND_ID = ""            -- optional: "rbxassetid://123456" music/sfx
local TITLE = "WELCOME!"
local SUBTITLE = "Hatch eggs. Collect pets. Get rich!"
local DURATION = 7             -- seconds before it closes by itself
local PET_NAMES = { "Fox", "Dragon", "Kraken", "Phoenix", "Godzilla" } -- shown as reveal cards; edit freely
local COLORS = {
	Color3.fromRGB(255, 85, 127), Color3.fromRGB(255, 196, 61), Color3.fromRGB(80, 220, 120),
	Color3.fromRGB(70, 180, 255), Color3.fromRGB(180, 110, 255), Color3.fromRGB(255, 130, 50),
}

local player = Players.LocalPlayer
local rng = Random.new()

local gui = Instance.new("ScreenGui")
gui.Name = "DopamineIntro"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = player:WaitForChild("PlayerGui")

local bg = Instance.new("Frame")
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
bg.BorderSizePixel = 0
bg.Active = true -- swallows clicks so nothing behind it is pressed
bg.Parent = gui

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 140)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 90, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 190, 255)),
})
gradient.Parent = bg
TweenService:Create(gradient, TweenInfo.new(DURATION, Enum.EasingStyle.Linear), { Rotation = 180 }):Play()

local closed = false
local function close()
	if closed then return end
	closed = true
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("GuiObject") then
			TweenService:Create(d, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
		end
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			TweenService:Create(d, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end
	task.delay(0.5, function() gui:Destroy() end)
end

-- ===== Optional real video =====
if VIDEO_ID ~= "" then
	local video = Instance.new("VideoFrame")
	video.Size = UDim2.fromScale(1, 1)
	video.Video = VIDEO_ID
	video.Looped = false
	video.Volume = 0.6
	video.Parent = bg
	video:Play()
	video.Ended:Connect(close)
end

-- ===== Optional sound =====
if SOUND_ID ~= "" then
	local sound = Instance.new("Sound")
	sound.SoundId = SOUND_ID
	sound.Volume = 0.6
	sound.Parent = gui
	sound:Play()
end

-- ===== Title pop-in =====
local function makeText(text, size, y, delay)
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, y)
	label.Size = UDim2.fromScale(0, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Parent = bg
	local aspect = Instance.new("UITextSizeConstraint")
	aspect.MaxTextSize = size
	aspect.Parent = label
	task.delay(delay, function()
		TweenService:Create(label, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Size = UDim2.fromScale(0.8, 0.16) }):Play()
	end)
	return label
end
makeText(TITLE, 90, 0.28, 0.2)
makeText(SUBTITLE, 36, 0.4, 0.8)

-- ===== Pet reveal cards sliding in =====
for i, name in ipairs(PET_NAMES) do
	local card = Instance.new("TextLabel")
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	local x = 0.5 + (i - (#PET_NAMES + 1) / 2) * 0.17
	card.Position = UDim2.fromScale(x, 1.3)
	card.Size = UDim2.fromScale(0.15, 0.2)
	card.BackgroundColor3 = COLORS[(i - 1) % #COLORS + 1]
	card.Text = name
	card.TextColor3 = Color3.new(1, 1, 1)
	card.Font = Enum.Font.FredokaOne
	card.TextScaled = true
	card.TextStrokeTransparency = 0
	card.Parent = bg
	Instance.new("UICorner", card).CornerRadius = UDim.new(0.15, 0)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 4
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Parent = card
	task.delay(1.4 + i * 0.35, function()
		if closed then return end
		TweenService:Create(card, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Position = UDim2.fromScale(x, 0.66) }):Play()
		-- gentle bob so cards feel alive
		TweenService:Create(card, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Rotation = rng:NextInteger(-6, 6) }):Play()
	end)
end

-- ===== Confetti burst =====
local function confetti(count)
	for _ = 1, count do
		local piece = Instance.new("Frame")
		local s = rng:NextInteger(8, 18)
		piece.Size = UDim2.fromOffset(s, s * 1.6)
		piece.AnchorPoint = Vector2.new(0.5, 0.5)
		piece.Position = UDim2.fromScale(rng:NextNumber(0, 1), -0.1)
		piece.BackgroundColor3 = COLORS[rng:NextInteger(1, #COLORS)]
		piece.BorderSizePixel = 0
		piece.Rotation = rng:NextInteger(0, 360)
		piece.ZIndex = 10
		piece.Parent = gui
		local t = rng:NextNumber(2.5, 4.5)
		TweenService:Create(piece, TweenInfo.new(t, Enum.EasingStyle.Sine), {
			Position = UDim2.fromScale(piece.Position.X.Scale + rng:NextNumber(-0.15, 0.15), 1.1),
			Rotation = piece.Rotation + rng:NextInteger(-540, 540),
		}):Play()
		Debris:AddItem(piece, t + 0.1)
	end
end
task.delay(0.3, function() if not closed then confetti(70) end end)
task.delay(2.5, function() if not closed then confetti(70) end end)
task.delay(4.5, function() if not closed then confetti(70) end end)

-- ===== Skip =====
local skip = Instance.new("TextButton")
skip.AnchorPoint = Vector2.new(1, 1)
skip.Position = UDim2.new(1, -20, 1, -20)
skip.Size = UDim2.fromOffset(120, 44)
skip.BackgroundColor3 = Color3.new(0, 0, 0)
skip.BackgroundTransparency = 0.5
skip.Text = "Skip"
skip.TextColor3 = Color3.new(1, 1, 1)
skip.Font = Enum.Font.FredokaOne
skip.TextSize = 24
skip.ZIndex = 20
skip.Parent = gui
Instance.new("UICorner", skip).CornerRadius = UDim.new(0.3, 0)
skip.Activated:Connect(close)

task.delay(DURATION, close)
