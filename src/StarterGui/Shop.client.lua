-- LocalScript: put in StarterGui and name it "Shop".
-- A shop styled to match the DopamineIntro UI (FredokaOne font, pink→purple→blue gradient,
-- rounded cards with white outlines, bouncy tweens).
-- Fill in ITEMS with your real gamepass / developer product IDs and prices.
-- Gamepasses: set Type = "Pass". Developer products: set Type = "Product".
-- Developer products also need a server script with MarketplaceService.ProcessReceipt to give the reward.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")

-- ===== Settings =====
local ITEMS = {
	Passes = {
		{ Name = "2x Luck",      Desc = "Double your hatch luck",  Price = 199, Id = 0, Type = "Pass", Icon = "" },
		{ Name = "Fast Hatch",   Desc = "Hatch eggs 3x faster",    Price = 149, Id = 0, Type = "Pass", Icon = "" },
		{ Name = "+3 Pet Slots", Desc = "Equip 3 more pets",       Price = 99,  Id = 0, Type = "Pass", Icon = "" },
		{ Name = "VIP",          Desc = "Chat tag + VIP area",     Price = 299, Id = 0, Type = "Pass", Icon = "" },
		{ Name = "Auto Hatch",   Desc = "Hatch while you're away", Price = 249, Id = 0, Type = "Pass", Icon = "" },
		{ Name = "2x Coins",     Desc = "Double coins forever",    Price = 349, Id = 0, Type = "Pass", Icon = "" },
	},
	Coins = {
		{ Name = "Small Pile",  Desc = "1,000 coins",   Price = 25,  Id = 0, Type = "Product", Icon = "" },
		{ Name = "Bag",         Desc = "10,000 coins",  Price = 99,  Id = 0, Type = "Product", Icon = "" },
		{ Name = "Chest",       Desc = "50,000 coins",  Price = 399, Id = 0, Type = "Product", Icon = "" },
		{ Name = "Vault",       Desc = "250,000 coins", Price = 999, Id = 0, Type = "Product", Icon = "" },
	},
}
local TAB_ORDER = { "Passes", "Coins" }

local FONT = Enum.Font.FredokaOne
local WHITE = Color3.new(1, 1, 1)
local COLORS = {
	Color3.fromRGB(255, 85, 127), Color3.fromRGB(255, 196, 61), Color3.fromRGB(80, 220, 120),
	Color3.fromRGB(70, 180, 255), Color3.fromRGB(180, 110, 255), Color3.fromRGB(255, 130, 50),
}
local ROBUX_GREEN = Color3.fromRGB(70, 200, 90)
local POP = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local QUICK = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local player = Players.LocalPlayer

-- ===== Helpers =====
local function corner(parent, scale)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(scale or 0.15, 0)
	c.Parent = parent
end

local function stroke(parent, thickness, color)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 3
	s.Color = color or WHITE
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function label(parent, text, maxSize)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = WHITE
	l.TextStrokeTransparency = 0
	l.Font = FONT
	l.TextScaled = true
	l.Parent = parent
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = maxSize or 40
	c.Parent = l
	return l
end

local function button(parent, text, color)
	local b = Instance.new("TextButton")
	b.BackgroundColor3 = color
	b.Text = text
	b.TextColor3 = WHITE
	b.TextStrokeTransparency = 0
	b.Font = FONT
	b.TextScaled = true
	b.AutoButtonColor = false
	b.Parent = parent
	corner(b, 0.3)
	stroke(b, 3)
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = 30
	c.Parent = b
	local scale = Instance.new("UIScale")
	scale.Parent = b
	b.MouseEnter:Connect(function() TweenService:Create(scale, QUICK, { Scale = 1.06 }):Play() end)
	b.MouseLeave:Connect(function() TweenService:Create(scale, QUICK, { Scale = 1 }):Play() end)
	b.MouseButton1Down:Connect(function() TweenService:Create(scale, QUICK, { Scale = 0.92 }):Play() end)
	b.MouseButton1Up:Connect(function() TweenService:Create(scale, POP, { Scale = 1 }):Play() end)
	return b
end

local function gradientOn(parent)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 140)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 90, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 190, 255)),
	})
	g.Rotation = 35
	g.Parent = parent
	return g
end

-- ===== Root =====
local gui = Instance.new("ScreenGui")
gui.Name = "Shop"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = player:WaitForChild("PlayerGui")

-- Open button (left side of screen)
local openBtn = button(gui, "SHOP", COLORS[2])
openBtn.AnchorPoint = Vector2.new(0, 0.5)
openBtn.Position = UDim2.new(0, 16, 0.5, 0)
openBtn.Size = UDim2.fromOffset(110, 56)

-- Dim backdrop
local dim = Instance.new("TextButton")
dim.Text = ""
dim.AutoButtonColor = false
dim.Size = UDim2.fromScale(1, 1)
dim.BackgroundColor3 = Color3.new(0, 0, 0)
dim.BackgroundTransparency = 1
dim.Visible = false
dim.Parent = gui

-- Main window
local window = Instance.new("Frame")
window.AnchorPoint = Vector2.new(0.5, 0.5)
window.Position = UDim2.fromScale(0.5, 0.5)
window.Size = UDim2.fromScale(0.62, 0.72)
window.BackgroundColor3 = WHITE
window.Visible = false
window.Parent = gui
corner(window, 0.06)
stroke(window, 5)
local bgGradient = gradientOn(window)
local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MinSize = Vector2.new(320, 300)
sizeLimit.MaxSize = Vector2.new(900, 620)
sizeLimit.Parent = window
local windowScale = Instance.new("UIScale")
windowScale.Parent = window

local title = label(window, "SHOP", 56)
title.Position = UDim2.new(0, 0, 0, 10)
title.Size = UDim2.new(1, 0, 0, 56)

local closeBtn = button(window, "X", COLORS[1])
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -12, 0, 12)
closeBtn.Size = UDim2.fromOffset(48, 48)

-- Tabs
local tabBar = Instance.new("Frame")
tabBar.BackgroundTransparency = 1
tabBar.Position = UDim2.new(0, 16, 0, 74)
tabBar.Size = UDim2.new(1, -32, 0, 44)
tabBar.Parent = window
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 10)
tabLayout.Parent = tabBar

-- Item grid
local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.new(0, 16, 0, 128)
scroll.Size = UDim2.new(1, -32, 1, -144)
scroll.BackgroundColor3 = Color3.new(0, 0, 0)
scroll.BackgroundTransparency = 0.75
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 8
scroll.ScrollBarImageColor3 = WHITE
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new()
scroll.Parent = window
corner(scroll, 0.04)
local pad = Instance.new("UIPadding")
for _, side in ipairs({ "PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight" }) do
	pad[side] = UDim.new(0, 12)
end
pad.Parent = scroll
local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.fromOffset(170, 210)
grid.CellPadding = UDim2.fromOffset(12, 12)
grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = scroll

-- ===== Purchasing =====
local function owns(item)
	if item.Type ~= "Pass" or item.Id == 0 then return false end
	local ok, result = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, item.Id)
	return ok and result
end

local function buy(item)
	if item.Id == 0 then
		warn(("Shop: '%s' has no Id yet. Set it in the ITEMS table."):format(item.Name))
		return
	end
	if item.Type == "Pass" then
		MarketplaceService:PromptGamePassPurchase(player, item.Id)
	else
		MarketplaceService:PromptProductPurchase(player, item.Id)
	end
end

local buyButtons = {} -- [passId] = button, to flip to "OWNED" after purchase

local function setOwned(btn)
	btn.Text = "OWNED"
	btn.BackgroundColor3 = Color3.fromRGB(120, 120, 140)
	btn.Active = false
	btn.AutoButtonColor = false
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(who, passId, purchased)
	if who == player and purchased and buyButtons[passId] then
		setOwned(buyButtons[passId])
	end
end)

-- ===== Cards =====
local function makeCard(item, index)
	local color = COLORS[(index - 1) % #COLORS + 1]
	local card = Instance.new("Frame")
	card.BackgroundColor3 = color
	card.LayoutOrder = index
	card.Parent = scroll
	corner(card, 0.12)
	stroke(card, 4)
	local shine = Instance.new("UIGradient")
	shine.Color = ColorSequence.new(WHITE, Color3.fromRGB(200, 200, 200))
	shine.Rotation = 90
	shine.Parent = card

	-- icon
	local icon
	if item.Icon ~= "" then
		icon = Instance.new("ImageLabel")
		icon.Image = item.Icon
		icon.BackgroundTransparency = 1
		icon.ScaleType = Enum.ScaleType.Fit
		icon.Parent = card
	else
		icon = label(card, item.Name:sub(1, 1), 60)
	end
	icon.AnchorPoint = Vector2.new(0.5, 0)
	icon.Position = UDim2.new(0.5, 0, 0, 10)
	icon.Size = UDim2.new(0.6, 0, 0, 70)
	TweenService:Create(icon, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Position = UDim2.new(0.5, 0, 0, 4) }):Play()

	local name = label(card, item.Name, 26)
	name.Position = UDim2.new(0, 8, 0, 84)
	name.Size = UDim2.new(1, -16, 0, 30)

	local desc = label(card, item.Desc, 16)
	desc.Position = UDim2.new(0, 8, 0, 114)
	desc.Size = UDim2.new(1, -16, 0, 36)
	desc.TextWrapped = true

	local buyBtn = button(card, "R$ " .. item.Price, ROBUX_GREEN)
	buyBtn.AnchorPoint = Vector2.new(0.5, 1)
	buyBtn.Position = UDim2.new(0.5, 0, 1, -10)
	buyBtn.Size = UDim2.new(1, -20, 0, 42)
	buyBtn.Activated:Connect(function()
		if buyBtn.Text ~= "OWNED" then buy(item) end
	end)

	if item.Type == "Pass" and item.Id ~= 0 then
		buyButtons[item.Id] = buyBtn
		task.spawn(function()
			if owns(item) then setOwned(buyBtn) end
		end)
	end

	-- pop in
	local s = Instance.new("UIScale")
	s.Scale = 0
	s.Parent = card
	task.delay(index * 0.04, function()
		TweenService:Create(s, POP, { Scale = 1 }):Play()
	end)
end

local tabButtons = {}
local function showTab(tabName)
	for _, child in ipairs(scroll:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end
	for name, btn in pairs(tabButtons) do
		btn.BackgroundColor3 = (name == tabName) and COLORS[2] or Color3.fromRGB(90, 70, 160)
	end
	for i, item in ipairs(ITEMS[tabName]) do
		makeCard(item, i)
	end
	scroll.CanvasPosition = Vector2.zero
end

for i, tabName in ipairs(TAB_ORDER) do
	local t = button(tabBar, tabName:upper(), Color3.fromRGB(90, 70, 160))
	t.LayoutOrder = i
	t.Size = UDim2.fromOffset(140, 44)
	tabButtons[tabName] = t
	t.Activated:Connect(function() showTab(tabName) end)
end

-- ===== Open / close =====
local isOpen = false
local spin
local function setOpen(open)
	if open == isOpen then return end
	isOpen = open
	if open then
		window.Visible = true
		dim.Visible = true
		windowScale.Scale = 0.6
		TweenService:Create(windowScale, POP, { Scale = 1 }):Play()
		TweenService:Create(dim, TweenInfo.new(0.25), { BackgroundTransparency = 0.5 }):Play()
		bgGradient.Rotation = 35
		spin = TweenService:Create(bgGradient, TweenInfo.new(8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 395 })
		spin:Play()
		showTab(TAB_ORDER[1])
	else
		if spin then spin:Cancel() end
		local t = TweenService:Create(windowScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 })
		TweenService:Create(dim, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
		t:Play()
		t.Completed:Connect(function()
			if not isOpen then
				window.Visible = false
				dim.Visible = false
			end
		end)
	end
end

openBtn.Activated:Connect(function() setOpen(not isOpen) end)
closeBtn.Activated:Connect(function() setOpen(false) end)
dim.Activated:Connect(function() setOpen(false) end)

-- Smaller cards on phones
local function fitToScreen()
	local cam = workspace.CurrentCamera
	if cam and cam.ViewportSize.X < 800 then
		grid.CellSize = UDim2.fromOffset(145, 210)
		window.Size = UDim2.fromScale(0.9, 0.8)
	else
		grid.CellSize = UDim2.fromOffset(170, 210)
		window.Size = UDim2.fromScale(0.62, 0.72)
	end
end
fitToScreen()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitToScreen)
