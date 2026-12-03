--// Mapa do Aprendiz: botão e tecla M, plantas por andar, destinos e o aviso do
--// destino marcado. A luz que guia chega na próxima etapa
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MapData = require(Shared:WaitForChild("MapData"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local player = Players.LocalPlayer

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local PARCHMENT, INK, GOLD = rgb(226, 208, 166), rgb(62, 40, 24), rgb(190, 140, 50)
local LOOKS = {
	parede = rgb(82, 54, 32), grade = rgb(150, 122, 92), escada = rgb(160, 128, 96),
	porta = rgb(204, 128, 36), vazio = rgb(150, 128, 108), ponte = rgb(130, 106, 80),
}

local gui = Instance.new("ScreenGui")
gui.Name = "MapaHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.Parent = player:WaitForChild("PlayerGui")

local function make(class, parent, properties)
	local instance = Instance.new(class)
	for key, value in properties do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

local function frame(parent, properties)
	properties.BorderSizePixel = 0
	return make("Frame", parent, properties)
end

local function button(parent, text, properties)
	properties.Text = text
	properties.BorderSizePixel = 0
	properties.Font = properties.Font or Enum.Font.GothamBold
	properties.TextSize = properties.TextSize or 14
	properties.BackgroundColor3 = properties.BackgroundColor3 or INK
	properties.TextColor3 = properties.TextColor3 or rgb(244, 230, 196)
	local b = make("TextButton", parent, properties)
	make("UICorner", b, { CornerRadius = UDim.new(0, 5) })
	return b
end

local openButton = button(gui, "Mapa", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(66, 36) }) -- canto de cima, à direita

local panel = frame(gui, {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48),
	Size = UDim2.new(0.96, 0, 0.76, 0), BackgroundColor3 = PARCHMENT, Visible = false,
})
make("UISizeConstraint", panel, { MaxSize = Vector2.new(780, 540) })
make("UICorner", panel, { CornerRadius = UDim.new(0, 10) })
make("UIStroke", panel, { Color = INK, Thickness = 3 })

make("TextLabel", panel, {
	Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1,
	Text = "Mapa do Aprendiz", Font = Enum.Font.Fantasy, TextSize = 21, TextColor3 = INK,
})

local tabs = frame(panel, { Position = UDim2.fromOffset(8, 32), Size = UDim2.new(1, -16, 0, 28), BackgroundTransparency = 1 })
local canvas = frame(panel, { BackgroundColor3 = rgb(238, 224, 188), ClipsDescendants = true })
local list = make("ScrollingFrame", panel, {
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
make("UIListLayout", list, { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder })
local markButton = button(panel, "Marcar destino", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -8), Size = UDim2.fromOffset(140, 34), BackgroundColor3 = GOLD, TextColor3 = INK })
local closeButton = button(panel, "Fechar", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -154, 1, -8), Size = UDim2.fromOffset(84, 34) })

-- Em tela em pé, a lista fica embaixo da planta; deitada, ao lado
local function arrange()
	local portrait = panel.AbsoluteSize.X < panel.AbsoluteSize.Y
	if portrait then
		canvas.Position, canvas.Size = UDim2.fromOffset(8, 66), UDim2.new(1, -16, 0.56, -66)
		list.Position, list.Size = UDim2.new(0, 8, 0.56, 6), UDim2.new(1, -16, 0.44, -56)
	else
		canvas.Position, canvas.Size = UDim2.fromOffset(8, 66), UDim2.new(0.65, -12, 1, -74)
		list.Position, list.Size = UDim2.new(0.65, 4, 0, 66), UDim2.new(0.35, -12, 1, -116)
	end
end

local found = {}
local currentTab = "terreo"
local selected, destination = nil, nil
local view = nil -- { bounds, scale, offsetX, offsetY } da planta desenhada
local markers = {} -- pontos de destino na planta
local here = nil

local function point(x, z)
	return view.offsetX + (x - view.bounds.minX) * view.scale, view.offsetY + (z - view.bounds.minZ) * view.scale
end

local function paintSelection()
	for id, marker in markers do
		local chosen = selected ~= nil and selected.id == id
		marker.Text = if chosen then "★" else "●"
		marker.TextSize = if chosen then 24 else 13
		marker.TextColor3 = if chosen then rgb(200, 40, 30) else rgb(40, 90, 140)
	end
end

local fillList

local function draw(drawing)
	canvas:ClearAllChildren()
	markers = {}
	local size, b = canvas.AbsoluteSize, drawing.bounds
	local scale = math.min((size.X - 8) / (b.maxX - b.minX), (size.Y - 8) / (b.maxZ - b.minZ))
	view = { bounds = b, scale = scale, offsetX = (size.X - (b.maxX - b.minX) * scale) / 2, offsetY = (size.Y - (b.maxZ - b.minZ) * scale) / 2 }

	for _, circle in drawing.circles do
		local x, y = point(circle.x, circle.z)
		local water = frame(canvas, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(circle.r * 2 * scale, circle.r * 2 * scale), BackgroundColor3 = rgb(120, 160, 180) })
		make("UICorner", water, { CornerRadius = UDim.new(1, 0) })
	end
	for _, line in drawing.lines do
		local x0, y0 = point(line.x0, line.z0)
		local x1, y1 = point(line.x1, line.z1)
		local dx, dy = x1 - x0, y1 - y0
		frame(canvas, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((x0 + x1) / 2, (y0 + y1) / 2),
			Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), math.max(8 * scale, 2)), Rotation = math.deg(math.atan2(dy, dx)),
			BackgroundColor3 = rgb(196, 172, 134),
		})
	end
	for _, r in drawing.rects do
		local x, y = point(r.x0, r.z0)
		local width, height = math.max((r.x1 - r.x0) * scale, 1), math.max((r.z1 - r.z0) * scale, 1)
		frame(canvas, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(width, height), BackgroundColor3 = LOOKS[r.k] or INK, ZIndex = if r.k == "porta" then 3 elseif r.k == "parede" then 2 else 1 })
	end

	for _, place in MapData.visiblePlaces(found) do
		if place.floor == currentTab then
			local x, y = point(place.x, place.z)
			local marker = make("TextButton", canvas, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, ZIndex = 5 })
			markers[place.id] = marker
			marker.Activated:Connect(function()
				selected = place
				paintSelection()
				fillList()
			end)
		end
	end
	here = make("TextLabel", canvas, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Text = "▲", TextSize = 18, TextColor3 = rgb(20, 130, 50), Font = Enum.Font.GothamBold, ZIndex = 6 })
	make("TextLabel", canvas, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 4, 1, -2), Size = UDim2.new(1, -8, 0, 14), BackgroundTransparency = 1, Text = "▲ você   ● destino   laranja: porta   ↑ norte", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextColor3 = INK, ZIndex = 6 })
	paintSelection()
end

local tabButtons = {}
local requested = 0
local function show(tab)
	currentTab = tab
	for id, b in tabButtons do
		b.BackgroundColor3 = if id == tab then GOLD else INK
		b.TextColor3 = if id == tab then INK else rgb(244, 230, 196)
	end
	requested += 1
	local token = requested
	local answer = Remotes.GetMap:InvokeServer(tab)
	if answer and token == requested then
		found = MapData.clean(answer.found)
		draw(answer.drawing)
		fillList()
	end
end

for i, floor in MapData.Floors do
	local width = 1 / #MapData.Floors
	local b = button(tabs, floor.label, { Position = UDim2.fromScale((i - 1) * width, 0), Size = UDim2.new(width, -4, 1, 0), TextSize = 12 })
	tabButtons[floor.id] = b
	b.Activated:Connect(function()
		show(floor.id)
	end)
end

function fillList()
	for _, child in list:GetChildren() do
		if child:IsA("TextButton") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	local order = 0
	for _, floor in MapData.Floors do
		order += 1
		make("TextLabel", list, { LayoutOrder = order, Size = UDim2.new(1, -8, 0, 18), BackgroundTransparency = 1, Text = floor.label, Font = Enum.Font.Fantasy, TextSize = 15, TextColor3 = INK, TextXAlignment = Enum.TextXAlignment.Left })
		for _, place in MapData.visiblePlaces(found) do
			if place.floor == floor.id then
				order += 1
				local chosen = selected ~= nil and selected.id == place.id
				local b = button(list, (if place.secret then "✦ " else "") .. place.name, { LayoutOrder = order, Size = UDim2.new(1, -8, 0, 28), TextSize = 13, Font = Enum.Font.Gotham, BackgroundColor3 = if chosen then GOLD else rgb(205, 184, 140), TextColor3 = INK })
				b.Activated:Connect(function()
					selected = place
					if currentTab ~= place.floor then
						show(place.floor)
					else
						paintSelection()
						fillList()
					end
				end)
			end
		end
	end
end

-- Destino marcado -------------------------------------------------------------
local goal = button(gui, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 94), Size = UDim2.fromOffset(310, 26), TextSize = 13, BackgroundTransparency = 0.2, Visible = false })
goal.Activated:Connect(function()
	destination = nil
	goal.Visible = false
end)

local function rootPart()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end

local function floorLabel(id)
	for _, floor in MapData.Floors do
		if floor.id == id then
			return floor.label
		end
	end
	return ""
end

local function setOpen(open)
	panel.Visible = open
	Remotes.MapHold:FireServer(open)
	if open then
		arrange()
		task.wait() -- espera a tela medir a planta
		local root = rootPart()
		local tab = if root then MapData.floorOf(root.Position.X, root.Position.Y - 3, root.Position.Z) else "terreo"
		show(tab)
	end
end

openButton.Activated:Connect(function()
	setOpen(not panel.Visible)
end)
closeButton.Activated:Connect(function()
	setOpen(false)
end)
markButton.Activated:Connect(function()
	if selected then
		destination = selected
		goal.Visible = true
		setOpen(false)
	end
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.M then
		setOpen(not panel.Visible)
	end
end)
Remotes.MapChanged.OnClientEvent:Connect(function()
	if panel.Visible then
		show(currentTab)
	end
end)
player.CharacterAdded:Connect(function()
	panel.Visible = false
end)

while true do
	task.wait(0.2)
	local root = rootPart()
	if root then
		local p = root.Position
		local feet = p.Y - 3
		if panel.Visible and view and here and here.Parent then
			local floor = MapData.floorOf(p.X, feet, p.Z)
			local visible = currentTab == floor or currentTab == "mundo" and floor ~= "subsolo"
			here.Visible = visible
			if visible then
				local x, y = point(p.X, p.Z)
				here.Position = UDim2.fromOffset(x, y)
				local look = root.CFrame.LookVector
				here.Rotation = math.deg(math.atan2(look.X, -look.Z))
			end
		end
		if destination then
			local flat = math.sqrt((p.X - destination.x) ^ 2 + (p.Z - destination.z) ^ 2)
			if flat < 9 and math.abs(feet - destination.y) < 8 then
				goal.Text = "Você chegou: " .. destination.name
				local reached = destination
				destination = nil
				task.delay(4, function()
					if not destination and goal.Text == "Você chegou: " .. reached.name then
						goal.Visible = false
					end
				end)
			else
				goal.Text = string.format("★ %s · %s · %d passos  ✕", destination.name, floorLabel(destination.floor), flat)
			end
		end
	end
end
