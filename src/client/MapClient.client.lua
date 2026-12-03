--// Mapa do Aprendiz: botão e tecla M, painel quase em tela cheia, planta com zoom e
--// arrasto centrada no jogador, nomes e salas coloridas, lista de destinos recolhível
--// e o aviso do destino marcado. A luz que guia chega na parte 2
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MapData = require(Shared:WaitForChild("MapData"))
local MapView = require(Shared:WaitForChild("MapView"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local player = Players.LocalPlayer
local isTouch = UserInputService.TouchEnabled

-- Folga do botão Mapa à direita no computador, para ficar ao lado do placar do Roblox
local PLACAR_FOLGA = 230
local BASE = 4 -- pixels por passo em que a planta é desenhada; o zoom é um UIScale por cima
local TAP_LIMIT = 10 -- movimento (px) a partir do qual o toque vira arrasto
local DRAWER_OPEN = false -- a lista de destinos começa recolhida

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- Degraus: listras alternadas ao longo da escada
local STEPS = (function()
	local light, dark = rgb(184, 152, 116), rgb(130, 102, 74)
	local keys, count = {}, 8
	for i = 0, count - 1 do
		local color = if i % 2 == 0 then light else dark
		table.insert(keys, ColorSequenceKeypoint.new(if i == 0 then 0 else i / count + 0.001, color))
		table.insert(keys, ColorSequenceKeypoint.new(if i == count - 1 then 1 else (i + 1) / count, color))
	end
	return ColorSequence.new(keys)
end)()

local PARCHMENT, INK, GOLD = rgb(226, 208, 166), rgb(62, 40, 24), rgb(190, 140, 50)
local PAPER = rgb(238, 224, 188)
local GREEN = rgb(20, 130, 50)
local LOOKS = {
	parede = rgb(82, 54, 32), grade = rgb(150, 122, 92), escada = rgb(160, 128, 96),
	porta = rgb(204, 128, 36), vazio = rgb(150, 128, 108), ponte = rgb(130, 106, 80),
}
local ZINDEX = { parede = 4, porta = 5 }
local KIND_COLORS = {
	aula = rgb(150, 170, 196), servico = rgb(160, 176, 120), honra = rgb(176, 110, 124),
	circulacao = rgb(214, 196, 150), secreto = rgb(160, 130, 190), mundo = rgb(150, 184, 140),
}
local ORDER_COLORS = { ["Sol"] = rgb(224, 178, 72), ["Maré"] = rgb(98, 152, 204), ["Bosque"] = rgb(106, 164, 94), ["Brasa"] = rgb(206, 104, 72) }
local LEGEND = { "aula", "ordem", "servico", "honra", "circulacao", "secreto" }

local function kindColor(kind, order)
	if kind == "ordem" then
		return ORDER_COLORS[order] or rgb(200, 180, 140)
	end
	return KIND_COLORS[kind] or PAPER
end

local function hex(color)
	return string.format("#%02x%02x%02x", math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
end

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

local function label(parent, text, properties)
	properties.Text = text
	properties.BackgroundTransparency = properties.BackgroundTransparency or 1
	properties.BorderSizePixel = 0
	properties.Font = properties.Font or Enum.Font.Gotham
	properties.TextSize = properties.TextSize or 14
	properties.TextColor3 = properties.TextColor3 or INK
	return make("TextLabel", parent, properties)
end

local function button(parent, text, properties)
	properties.Text = text
	properties.BorderSizePixel = 0
	properties.Font = properties.Font or Enum.Font.GothamBold
	properties.TextSize = properties.TextSize or 14
	properties.BackgroundColor3 = properties.BackgroundColor3 or INK
	properties.TextColor3 = properties.TextColor3 or rgb(244, 230, 196)
	properties.AutoButtonColor = true
	local b = make("TextButton", parent, properties)
	make("UICorner", b, { CornerRadius = UDim.new(0, 6) })
	return b
end

-- Botão Mapa -------------------------------------------------------------------
local openButton
if isTouch then
	openButton = button(gui, "Mapa", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(72, 44), TextSize = 16 })
else
	openButton = button(gui, "Mapa · M", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -PLACAR_FOLGA, 0, 8), Size = UDim2.fromOffset(96, 36) })
end

-- Painel ------------------------------------------------------------------------
-- Escudo transparente por trás do painel: toques nas bordas não viram feitiço
local shield = frame(gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = true, Visible = false })

local panel = frame(gui, {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.98, 0.96), BackgroundColor3 = PARCHMENT, Visible = false, Active = true,
})
make("UICorner", panel, { CornerRadius = UDim.new(0, 12) })
make("UIStroke", panel, { Color = INK, Thickness = 3 })
make("UIGradient", panel, {
	Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(206, 184, 138)), ColorSequenceKeypoint.new(0.5, rgb(236, 220, 182)), ColorSequenceKeypoint.new(1, rgb(206, 184, 138)) }),
})

local viewport = frame(panel, {
	Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundColor3 = PAPER, ClipsDescendants = true, Active = true,
})
make("UICorner", viewport, { CornerRadius = UDim.new(0, 8) })
make("UIStroke", viewport, { Color = GOLD, Thickness = 1.5 })
make("UIGradient", viewport, {
	Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(222, 204, 160)), ColorSequenceKeypoint.new(0.5, rgb(244, 232, 198)), ColorSequenceKeypoint.new(1, rgb(222, 204, 160)) }),
	Rotation = 20,
})

local planta = frame(viewport, { BackgroundTransparency = 1, Size = UDim2.fromOffset(10, 10), ZIndex = 1 })
local uiScale = make("UIScale", planta, { Scale = 1 })
local art = nil -- quadro com o desenho do andar atual
local camada = frame(viewport, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2 })
local names = nil -- quadro com nomes e marcadores do andar atual

-- Marca do jogador: disco com seta, anéis que pulsam e o nome "Você"
local here = frame(camada, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 1, ZIndex = 20, Visible = false })
local function aura(size)
	local ring = frame(here, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 })
	make("UICorner", ring, { CornerRadius = UDim.new(1, 0) })
	return ring, make("UIStroke", ring, { Color = GREEN, Thickness = 3 })
end
local herePx, herePy = 0, 0 -- onde a marca está na tela
local ring, ringStroke = aura(36)
local ring2, ring2Stroke = aura(36)
local disc = frame(here, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = PAPER, ZIndex = 2 })
make("UICorner", disc, { CornerRadius = UDim.new(1, 0) })
make("UIStroke", disc, { Color = GREEN, Thickness = 3 })
local arrow = label(here, "▲", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(36, 36), TextSize = 26, TextColor3 = GREEN, Font = Enum.Font.GothamBold, ZIndex = 3 })
local youTag = label(here, "Você", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 1), Size = UDim2.fromOffset(48, 17), BackgroundTransparency = 0, BackgroundColor3 = GREEN,
	TextColor3 = rgb(244, 236, 210), TextSize = 13, Font = Enum.Font.GothamBold, ZIndex = 3,
})
make("UICorner", youTag, { CornerRadius = UDim.new(0, 6) })

-- Brilho em volta do destino escolhido
local starGlow = frame(camada, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, ZIndex = 4, Visible = false })
make("UICorner", starGlow, { CornerRadius = UDim.new(1, 0) })
local starStroke = make("UIStroke", starGlow, { Color = GOLD, Thickness = 3 })

-- Efeito de magia: só código, vive enquanto o mapa está aberto
local magic = frame(viewport, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3 })
local MOTES = if isTouch then 8 else 14
local magicRun = 0
local pulses = {}
local function pulseOf(target, goal, delay)
	table.insert(pulses, TweenService:Create(target, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1, false, delay or 0), goal))
end
pulseOf(ring, { Size = UDim2.fromOffset(78, 78) })
pulseOf(ringStroke, { Transparency = 1 })
pulseOf(ring2, { Size = UDim2.fromOffset(78, 78) }, 0.7)
pulseOf(ring2Stroke, { Transparency = 1 }, 0.7)
pulseOf(starGlow, { Size = UDim2.fromOffset(72, 72) })
pulseOf(starStroke, { Transparency = 1 })

-- Faixa de cima -------------------------------------------------------------------
local header = frame(panel, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 46), BackgroundColor3 = PARCHMENT, BackgroundTransparency = 0.12, ZIndex = 10 })
make("UICorner", header, { CornerRadius = UDim.new(0, 8) })
local title = label(header, "Mapa do Aprendiz", { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.22, 0, 1, 0), Font = Enum.Font.Fantasy, TextSize = 21, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 11 })

local tabs = frame(header, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.5, 0, 0, 34), BackgroundTransparency = 1, ZIndex = 11 })
make("UISizeConstraint", tabs, { MaxSize = Vector2.new(470, 34) })
make("UIListLayout", tabs, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })

local closeButton = button(header, "X", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(44, 34), TextSize = 18, ZIndex = 11 })
local drawerButton = button(header, "Destinos >", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -58, 0.5, 0), Size = UDim2.fromOffset(104, 34), TextSize = 14, BackgroundColor3 = GOLD, TextColor3 = INK, ZIndex = 11 })

-- Aviso (descoberta de segredo e outras mensagens do jogo) fica na faixa de cima
local notice = label(panel, "", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 58), Size = UDim2.new(0.6, 0, 0, 30),
	BackgroundTransparency = 0.05, BackgroundColor3 = GOLD, TextSize = 15, Font = Enum.Font.GothamBold, Visible = false, ZIndex = 12, TextWrapped = true,
})
make("UICorner", notice, { CornerRadius = UDim.new(0, 6) })
make("UISizeConstraint", notice, { MaxSize = Vector2.new(760, 30) })

-- Zoom, centrar e bússola
local controls = frame(panel, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -14), Size = UDim2.fromOffset(44, 148), BackgroundTransparency = 1, ZIndex = 10 })
local zoomIn = button(controls, "+", { Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(44, 44), TextSize = 24, ZIndex = 11 })
local zoomOut = button(controls, "-", { Position = UDim2.fromOffset(0, 52), Size = UDim2.fromOffset(44, 44), TextSize = 24, ZIndex = 11 })
local centerButton = button(controls, "Eu", { Position = UDim2.fromOffset(0, 104), Size = UDim2.fromOffset(44, 44), TextSize = 17, BackgroundColor3 = GOLD, TextColor3 = INK, ZIndex = 11 })
label(panel, "N ↑", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 64, 1, -16), Size = UDim2.fromOffset(40, 20), TextSize = 14, Font = Enum.Font.GothamBold, ZIndex = 10 })

-- Legenda (some quando há destino escolhido)
local legend = label(panel, "", {
	AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14), Size = UDim2.fromOffset(10, 26), AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = PARCHMENT, BackgroundTransparency = 0.2, TextSize = 13, RichText = true, ZIndex = 10,
})
make("UICorner", legend, { CornerRadius = UDim.new(0, 6) })
make("UIPadding", legend, { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })

-- Barra do destino escolhido
local bar = frame(panel, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.new(0.56, 0, 0, 50), BackgroundColor3 = PARCHMENT, BackgroundTransparency = 0.05, Visible = false, ZIndex = 10 })
make("UICorner", bar, { CornerRadius = UDim.new(0, 8) })
make("UIStroke", bar, { Color = INK, Thickness = 2 })
make("UISizeConstraint", bar, { MaxSize = Vector2.new(680, 50) })
local barText = label(bar, "", { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -176, 1, 0), TextSize = 15, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 11 })
local markButton = button(bar, "Marcar destino", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(150, 36), BackgroundColor3 = GOLD, TextColor3 = INK, ZIndex = 11 })

-- Gaveta de destinos (recolhível)
local drawer = frame(panel, { AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = PARCHMENT, BackgroundTransparency = 0.04, Visible = false, ZIndex = 10 })
make("UICorner", drawer, { CornerRadius = UDim.new(0, 8) })
make("UIStroke", drawer, { Color = INK, Thickness = 2 })
make("UISizeConstraint", drawer, { MaxSize = Vector2.new(340, 4000) })
label(drawer, "Destinos", { Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -24, 0, 26), Font = Enum.Font.Fantasy, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 11 })
local list = make("ScrollingFrame", drawer, {
	Position = UDim2.fromOffset(6, 34), Size = UDim2.new(1, -12, 1, -40), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 11,
})
make("UIListLayout", list, { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder })

-- Estado ---------------------------------------------------------------------------
local found = {}
local currentTab = "terreo"
local selected, destination = nil, nil
local drawing, view, limits = nil, nil, nil
local vw, vh = 100, 100
local entries = {} -- { place, marker, dot, tag, w, h }
local plain = {} -- nomes sem marcador (corredores)
local expanded = {} -- andares abertos na lista
local drawerOpen = DRAWER_OPEN
local playerFloor = "terreo"
local tabButtons = {}
local drawings = {} -- plantas já recebidas, por andar
local moved = 0 -- movimento do gesto atual: separa toque de arrasto
local fillList, applyView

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

local function projectedHere()
	local root = rootPart()
	if not root then
		return nil
	end
	local p = root.Position
	return p, MapData.floorOf(p.X, p.Y - 3, p.Z)
end

local function sameMap(tab, floor)
	return tab == floor or (tab == "mundo" and floor ~= "subsolo")
end

-- Mochila escondida e jogador parado enquanto o mapa está aberto -------------------------
local backpackWas = nil

local function hideBackpack()
	if backpackWas ~= nil then
		return
	end
	local ok, enabled = pcall(StarterGui.GetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Backpack)
	backpackWas = if ok then enabled else true
	task.spawn(function()
		for _ = 1, 10 do
			if backpackWas == nil or pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Backpack, false) then
				return
			end
			task.wait(0.3)
		end
	end)
end

local function restoreBackpack()
	local was = backpackWas
	backpackWas = nil
	if was then
		task.spawn(function()
			for _ = 1, 10 do
				if pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Backpack, true) then
					return
				end
				task.wait(0.3)
			end
		end)
	end
end

local FREEZE = "MapaParado"
local function freeze(on)
	if on then
		ContextActionService:BindActionAtPriority(FREEZE, function()
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value, Enum.PlayerActions.CharacterForward, Enum.PlayerActions.CharacterBackward, Enum.PlayerActions.CharacterLeft, Enum.PlayerActions.CharacterRight, Enum.PlayerActions.CharacterJump)
	else
		ContextActionService:UnbindAction(FREEZE)
	end
end

-- Desenho da planta -----------------------------------------------------------------------
local function px(value, origin)
	return (value - origin) * BASE
end

local function paintSelection()
	for _, entry in entries do
		local chosen = selected ~= nil and selected.id == entry.place.id
		entry.marker.Text = if chosen then "★" else ""
		entry.marker.TextSize = if chosen then 34 else 14
		entry.marker.TextColor3 = rgb(200, 40, 30)
		entry.marker.TextStrokeTransparency = if chosen then 0 else 1
		entry.marker.TextStrokeColor3 = PARCHMENT
		entry.dot.Visible = not chosen
		entry.tag.BackgroundTransparency = if chosen then 0.02 else 0.18
		entry.tag.BackgroundColor3 = if chosen then GOLD else PARCHMENT
		entry.tag.Font = if chosen or entry.place.priority == 1 then Enum.Font.GothamBold else Enum.Font.GothamMedium
	end
end

local function updateLegend()
	local present = {}
	if drawing then
		for _, room in drawing.rooms do
			present[room.k] = true
		end
	end
	local parts = { "▲ você", "<font color=\"#c8281e\">★</font> destino" }
	for _, id in LEGEND do
		if present[id] then
			local kind = MapData.kind(id)
			local color = if id == "ordem" then ORDER_COLORS["Sol"] else KIND_COLORS[id]
			table.insert(parts, string.format("<font color=\"%s\">■</font> %s", hex(color), kind.label))
		end
	end
	legend.Text = table.concat(parts, "   ")
	legend.Visible = selected == nil
end

local function choosePlace(place, center)
	selected = place
	if place then
		expanded[place.floor] = true
	end
	bar.Visible = place ~= nil
	updateLegend()
	paintSelection()
	if place and center and view and place.floor == currentTab then
		view.cx, view.cz = place.x, place.z
		MapView.clampCenter(view, drawing.bounds)
		applyView()
	end
end

local function draw(newDrawing)
	if art then
		art:Destroy()
	end
	if names then
		names:Destroy()
	end
	drawing = newDrawing
	local b = drawing.bounds
	planta.Size = UDim2.fromOffset((b.maxX - b.minX) * BASE, (b.maxZ - b.minZ) * BASE)
	art = frame(planta, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	names = frame(camada, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	entries = {}

	for _, r in drawing.rooms do
		local color = kindColor(r.k, r.order)
		local tint = r.n % 3
		if tint == 1 then
			color = color:Lerp(rgb(255, 255, 255), 0.22)
		elseif tint == 2 then
			color = color:Lerp(INK, 0.14)
		end
		frame(art, {
			Position = UDim2.fromOffset(px(r.x0, b.minX), px(r.z0, b.minZ)), Size = UDim2.fromOffset((r.x1 - r.x0) * BASE, (r.z1 - r.z0) * BASE),
			BackgroundColor3 = color, BackgroundTransparency = 0.15, ZIndex = 1,
		})
	end
	for _, circle in drawing.circles do
		local water = frame(art, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(px(circle.x, b.minX), px(circle.z, b.minZ)),
			Size = UDim2.fromOffset(circle.r * 2 * BASE, circle.r * 2 * BASE), BackgroundColor3 = rgb(120, 164, 190), ZIndex = 2,
		})
		make("UICorner", water, { CornerRadius = UDim.new(1, 0) })
	end
	for _, line in drawing.lines do
		local x0, y0 = px(line.x0, b.minX), px(line.z0, b.minZ)
		local x1, y1 = px(line.x1, b.minX), px(line.z1, b.minZ)
		local dx, dy = x1 - x0, y1 - y0
		frame(art, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((x0 + x1) / 2, (y0 + y1) / 2),
			Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 8 * BASE), Rotation = math.deg(math.atan2(dy, dx)),
			BackgroundColor3 = rgb(200, 176, 134), ZIndex = 2,
		})
	end
	for _, r in drawing.rects do
		local piece = frame(art, {
			Position = UDim2.fromOffset(px(r.x0, b.minX), px(r.z0, b.minZ)),
			Size = UDim2.fromOffset(math.max((r.x1 - r.x0) * BASE, 3), math.max((r.z1 - r.z0) * BASE, 3)),
			BackgroundColor3 = if r.k == "escada" then rgb(255, 255, 255) else LOOKS[r.k] or INK, ZIndex = ZINDEX[r.k] or 3,
		})
		if r.k == "escada" then
			make("UIGradient", piece, { Color = STEPS, Rotation = if r.z1 - r.z0 > r.x1 - r.x0 then 90 else 0 })
		end
	end

	plain = {}
	for i, l in drawing.labels do
		local w, h = MapView.textWidth(l.name, 12) + 8, 16
		local tag = label(names, l.name, {
			Size = UDim2.fromOffset(w, h), TextSize = 12, Font = Enum.Font.GothamMedium, TextColor3 = rgb(108, 88, 64),
			TextStrokeColor3 = PARCHMENT, TextStrokeTransparency = 0.3, ZIndex = 4,
		})
		table.insert(plain, { id = "corredor" .. i, x = l.x, z = l.z, tag = tag, w = w, h = h })
	end

	local size = if isTouch then 16 else 14
	for _, place in MapData.visiblePlaces(found) do
		if place.floor == currentTab then
			local text = (if place.secret then "* " else "") .. place.name
			local w, h = MapView.textWidth(text, size) + 14, size + 8
			local color = kindColor(place.kind, place.order)
			local marker = make("TextButton", names, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(36, 36), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, ZIndex = 5 })
			local dot = frame(marker, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = color })
			make("UICorner", dot, { CornerRadius = UDim.new(1, 0) })
			make("UIStroke", dot, { Color = INK, Thickness = 2.5 })
			local core = frame(dot, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = PARCHMENT })
			make("UICorner", core, { CornerRadius = UDim.new(1, 0) })
			local tag = make("TextButton", names, {
				Size = UDim2.fromOffset(w, h), BackgroundColor3 = PARCHMENT, BackgroundTransparency = 0.18, BorderSizePixel = 0, Text = text, TextSize = size, Font = Enum.Font.GothamMedium,
				TextColor3 = INK, ZIndex = 6, AutoButtonColor = false,
			})
			make("UICorner", tag, { CornerRadius = UDim.new(0, 6) })
			make("UIStroke", tag, { Color = color:Lerp(INK, 0.35), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
			local entry = { place = place, marker = marker, dot = dot, tag = tag, w = w, h = h }
			table.insert(entries, entry)
			local function choose()
				if moved < TAP_LIMIT then
					choosePlace(place, false)
					if drawerOpen then
						fillList()
					end
				end
			end
			marker.Activated:Connect(choose)
			tag.Activated:Connect(choose)
		end
	end
	updateLegend()
	paintSelection()
end

local function layoutNames()
	if not view then
		return
	end
	local items = {}
	for _, entry in entries do
		local chosen = selected ~= nil and selected.id == entry.place.id
		table.insert(items, { id = entry.place.id, x = entry.place.x, z = entry.place.z, w = entry.w, h = entry.h, priority = entry.place.priority, forced = chosen, below = true })
	end
	for _, entry in plain do
		table.insert(items, { id = entry.id, x = entry.x, z = entry.z, w = entry.w, h = entry.h, priority = 4, below = true, gap = -entry.h / 2 })
	end
	local shown = MapView.pickLabels(items, view, vw, vh)
	for _, entry in entries do
		local sx, sy = MapView.toScreen(view, vw, vh, entry.place.x, entry.place.z)
		entry.marker.Position = UDim2.fromOffset(sx, sy)
		entry.tag.Position = UDim2.fromOffset(sx - entry.w / 2, sy + MapView.BelowGap)
		entry.tag.Visible = shown[entry.place.id] == true
	end
	for _, entry in plain do
		local sx, sy = MapView.toScreen(view, vw, vh, entry.x, entry.z)
		entry.tag.Position = UDim2.fromOffset(sx - entry.w / 2, sy - entry.h / 2)
		entry.tag.Visible = shown[entry.id] == true
	end
	if selected and selected.floor == currentTab then
		local sx, sy = MapView.toScreen(view, vw, vh, selected.x, selected.z)
		starGlow.Position = UDim2.fromOffset(sx, sy)
		starGlow.Visible = true
	else
		starGlow.Visible = false
	end
end

local function placeHere()
	local p, floor = projectedHere()
	if not (p and view and drawing) then
		here.Visible = false
		return
	end
	local visible = sameMap(currentTab, floor)
	here.Visible = visible
	if visible then
		local x, y = MapView.toScreen(view, vw, vh, p.X, p.Z)
		local margin = 30
		local off = x < margin or y < margin or x > vw - margin or y > vh - margin
		herePx, herePy = math.clamp(x, margin, math.max(vw - margin, margin)), math.clamp(y, margin, math.max(vh - margin, margin))
		here.Position = UDim2.fromOffset(herePx, herePy)
		ring.Visible, ring2.Visible = not off, not off
		local look = rootPart().CFrame.LookVector
		arrow.Rotation = math.deg(math.atan2(look.X, -look.Z))
	end
end

function applyView()
	if not (view and drawing) then
		return
	end
	local b = drawing.bounds
	local x, y = MapView.toScreen(view, vw, vh, b.minX, b.minZ)
	planta.Position = UDim2.fromOffset(x, y)
	uiScale.Scale = view.scale / BASE
	layoutNames()
	placeHere()
end

-- Volta à visão de abertura: centrada no jogador (ou na planta, se ele estiver em outro andar)
local function recenter()
	if not drawing then
		return
	end
	local b = drawing.bounds
	local p, floor = projectedHere()
	local onPlayer = p ~= nil and sameMap(currentTab, floor)
	local x, z = (b.minX + b.maxX) / 2, (b.minZ + b.maxZ) / 2
	if onPlayer then
		x, z = p.X, p.Z
	end
	view, limits = MapView.initial(vw, vh, b, x, z)
	if not onPlayer then
		view.scale = limits.min
	end
	applyView()
end

local function measure()
	local size = viewport.AbsoluteSize
	vw, vh = math.max(size.X, 1), math.max(size.Y, 1)
	if drawing and view then
		limits = MapView.limits(vw, vh, drawing.bounds)
		view.scale = MapView.clampScale(view.scale, limits)
		applyView()
	end
end

local function arrange()
	local portrait = panel.AbsoluteSize.X < panel.AbsoluteSize.Y
	if portrait then
		drawer.AnchorPoint = Vector2.new(0.5, 1)
		drawer.Position = UDim2.new(0.5, 0, 1, -72)
		drawer.Size = UDim2.new(1, -24, 0.4, 0)
	else
		drawer.AnchorPoint = Vector2.new(1, 0)
		drawer.Position = UDim2.new(1, -14, 0, 96)
		drawer.Size = UDim2.new(0.3, 0, 1, -170)
	end
	title.Visible = panel.AbsoluteSize.X >= 700
	drawer.Visible = drawerOpen
	drawerButton.Text = if drawerOpen then "Destinos <" else "Destinos >"
end

-- Efeito de magia -----------------------------------------------------------------------------------------
local function startMagic()
	magicRun += 1
	local run = magicRun
	for _, tween in pulses do
		tween:Play()
	end
	for i = 1, MOTES do
		task.spawn(function()
			local mote = frame(magic, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(4, 4), BackgroundColor3 = rgb(255, 226, 140), BackgroundTransparency = 1 })
			make("UICorner", mote, { CornerRadius = UDim.new(1, 0) })
			local random = Random.new(i * 7919 + run)
			task.wait(random:NextNumber(0, 2.5))
			while magicRun == run and mote.Parent do
				local x, y = random:NextNumber(0.04, 0.96) * vw, random:NextNumber(0.1, 0.96) * vh
				local life = random:NextNumber(2.2, 4)
				local size = random:NextInteger(3, 6)
				mote.Size = UDim2.fromOffset(size, size)
				mote.Position = UDim2.fromOffset(x, y)
				TweenService:Create(mote, TweenInfo.new(life, Enum.EasingStyle.Linear), { Position = UDim2.fromOffset(x + random:NextNumber(-14, 14), y - random:NextNumber(24, 56)) }):Play()
				TweenService:Create(mote, TweenInfo.new(life / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true), { BackgroundTransparency = 0.1 }):Play()
				task.wait(life)
			end
			mote:Destroy()
		end)
	end
end

local function stopMagic()
	magicRun += 1
	for _, tween in pulses do
		tween:Cancel()
	end
	for _, child in magic:GetChildren() do
		child:Destroy()
	end
end

-- Ao abrir: dois anéis de luz saem do jogador e um brilho varre o pergaminho
local function burst()
	if not panel.Visible then
		return
	end
	local run = magicRun
	local cx, cy = vw / 2, vh / 2
	if here.Visible then
		cx, cy = herePx, herePy
	end
	local reach = math.max(vw, vh) * 1.1
	for i = 0, 1 do
		task.delay(i * 0.3, function()
			if magicRun ~= run then
				return
			end
			local wave = frame(magic, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1 })
			make("UICorner", wave, { CornerRadius = UDim.new(1, 0) })
			local stroke = make("UIStroke", wave, { Color = rgb(255, 214, 110), Thickness = 4 })
			local info = TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			TweenService:Create(wave, info, { Size = UDim2.fromOffset(reach, reach) }):Play()
			TweenService:Create(stroke, info, { Transparency = 1 }):Play()
			task.delay(1.3, function()
				wave:Destroy()
			end)
		end)
	end
	local sweep = frame(magic, { Position = UDim2.fromOffset(-180, 0), Size = UDim2.fromOffset(160, vh), BackgroundColor3 = rgb(255, 238, 180) })
	make("UIGradient", sweep, {
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.55), NumberSequenceKeypoint.new(1, 1) }),
		Rotation = 12,
	})
	TweenService:Create(sweep, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Position = UDim2.fromOffset(vw + 20, 0) }):Play()
	task.delay(1.4, function()
		sweep:Destroy()
	end)
end

-- Onde o jogador está: aviso quando se olha outro andar e ponto verde na aba do andar dele ---------------------
local youChip = button(panel, "", {
	AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(14, 94), Size = UDim2.fromOffset(250, 30), TextSize = 14,
	BackgroundColor3 = GREEN, TextColor3 = rgb(244, 236, 210), Visible = false, ZIndex = 12,
})

local function markYou()
	for id, b in tabButtons do
		local dot = b:FindFirstChild("VoceAqui")
		if dot then
			dot.Visible = id == playerFloor
		end
	end
	youChip.Visible = panel.Visible and not sameMap(currentTab, playerFloor)
	youChip.Text = "Você está: " .. floorLabel(playerFloor) .. " (ir até lá)"
end

-- Abas e lista de destinos --------------------------------------------------------------------
-- mode: "player" centra no jogador, "selected" no destino escolhido, "keep" mantém a visão
local requested = 0
local function show(tab, mode)
	currentTab = tab
	for id, b in tabButtons do
		b.BackgroundColor3 = if id == tab then GOLD else INK
		b.TextColor3 = if id == tab then INK else rgb(244, 230, 196)
	end
	markYou()
	requested += 1
	local token = requested
	local answer = drawings[tab]
	if not answer then
		answer = Remotes.GetMap:InvokeServer(tab)
		if answer then
			drawings[tab] = answer
		end
	end
	if answer and token == requested and panel.Visible then
		found = MapData.clean(answer.found)
		draw(answer.drawing)
		measure()
		local b = drawing.bounds
		if mode == "player" then
			recenter()
		else
			limits = MapView.limits(vw, vh, b)
			if mode == "selected" and selected and selected.floor == tab then
				view = MapView.initial(vw, vh, b, selected.x, selected.z)
			elseif view then
				view.scale = MapView.clampScale(view.scale, limits)
				MapView.clampCenter(view, b)
			else
				view = MapView.initial(vw, vh, b, (b.minX + b.maxX) / 2, (b.minZ + b.maxZ) / 2)
			end
			applyView()
		end
		bar.Visible = selected ~= nil
		fillList()
	end
end

function fillList()
	for _, child in list:GetChildren() do
		if child:IsA("TextButton") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	local order = 0
	local sorted = {}
	for _, floor in MapData.Floors do
		table.insert(sorted, floor)
	end
	table.sort(sorted, function(a, b)
		return (a.id == playerFloor and 0 or 1) < (b.id == playerFloor and 0 or 1)
	end)
	for _, floor in sorted do
		order += 1
		local open = expanded[floor.id] or floor.id == playerFloor and expanded[floor.id] == nil
		local head = button(list, (if open then "v " else "> ") .. floor.label, {
			LayoutOrder = order, Size = UDim2.new(1, -8, 0, 34), TextSize = 15, Font = Enum.Font.Fantasy,
			BackgroundColor3 = rgb(196, 172, 128), TextColor3 = INK, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12,
		})
		make("UIPadding", head, { PaddingLeft = UDim.new(0, 10) })
		head.Activated:Connect(function()
			expanded[floor.id] = not open
			fillList()
		end)
		if open then
			for _, place in MapData.visiblePlaces(found) do
				if place.floor == floor.id then
					order += 1
					local chosen = selected ~= nil and selected.id == place.id
					local b = button(list, (if place.secret then "* " else "") .. place.name, {
						LayoutOrder = order, Size = UDim2.new(1, -8, 0, 40), TextSize = 14, Font = Enum.Font.Gotham,
						BackgroundColor3 = if chosen then GOLD else rgb(208, 188, 144), TextColor3 = INK, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12,
					})
					make("UIPadding", b, { PaddingLeft = UDim.new(0, 16) })
					b.Activated:Connect(function()
						expanded[place.floor] = true
						if currentTab ~= place.floor then
							selected = place
							show(place.floor, "selected")
						else
							choosePlace(place, true)
							fillList()
						end
					end)
				end
			end
		end
	end
end

for i, floor in MapData.Floors do
	local b = button(tabs, floor.label, { LayoutOrder = i, Size = UDim2.new(1 / #MapData.Floors, -4, 1, 0), TextSize = if isTouch then 13 else 14, ZIndex = 12 })
	tabButtons[floor.id] = b
	local dot = frame(b, { Name = "VoceAqui", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -3, 0, 3), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = GREEN, Visible = false, ZIndex = 13 })
	make("UICorner", dot, { CornerRadius = UDim.new(1, 0) })
	make("UIStroke", dot, { Color = PARCHMENT, Thickness = 1.5 })
	b.Activated:Connect(function()
		show(floor.id, "player")
	end)
end

-- Abrir e fechar ---------------------------------------------------------------------------------
local function setOpen(open)
	if open == panel.Visible then
		return
	end
	panel.Visible = open
	shield.Visible = open
	Remotes.MapHold:FireServer(open)
	freeze(open)
	if open then
		hideBackpack()
		arrange()
		task.wait() -- espera a tela medir a planta
		measure()
		local _, floor = projectedHere()
		playerFloor = floor or "terreo"
		view = nil
		startMagic()
		show(playerFloor, "player")
		if panel.Visible then
			burst()
		end
	else
		stopMagic()
		restoreBackpack()
	end
end

local function shortBar()
	if not selected then
		return
	end
	local p = projectedHere()
	local text = selected.name .. " · " .. floorLabel(selected.floor)
	if p then
		text ..= string.format(" · %d passos", math.sqrt((p.X - selected.x) ^ 2 + (p.Z - selected.z) ^ 2))
	end
	barText.Text = "★ " .. text
end

openButton.Activated:Connect(function()
	setOpen(not panel.Visible)
end)
closeButton.Activated:Connect(function()
	setOpen(false)
end)
drawerButton.Activated:Connect(function()
	drawerOpen = not drawerOpen
	arrange()
	if drawerOpen then
		fillList()
	end
end)
zoomIn.Activated:Connect(function()
	if view then
		MapView.zoomAt(view, vw, vh, 1.5, vw / 2, vh / 2, limits, drawing.bounds)
		applyView()
	end
end)
zoomOut.Activated:Connect(function()
	if view then
		MapView.zoomAt(view, vw, vh, 1 / 1.5, vw / 2, vh / 2, limits, drawing.bounds)
		applyView()
	end
end)
centerButton.Activated:Connect(function()
	local _, floor = projectedHere()
	if floor and not sameMap(currentTab, floor) then
		playerFloor = floor
		show(floor, "player")
	else
		recenter()
	end
end)
youChip.Activated:Connect(function()
	show(playerFloor, "player")
end)

-- Destino marcado -------------------------------------------------------------------------------------
local goal = button(gui, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 94), Size = UDim2.fromOffset(380, 26), TextSize = 13, BackgroundTransparency = 0.2, Visible = false })
goal.Activated:Connect(function()
	destination = nil
	goal.Visible = false
end)

markButton.Activated:Connect(function()
	if selected then
		destination = selected
		goal.Visible = true
		setOpen(false)
	end
end)

-- Arrasto, pinça e roda do mouse ---------------------------------------------------------------------------
local touches = {} -- [InputObject] = Vector2
local mouseDown = false

local function inViewport(position)
	local o, s = viewport.AbsolutePosition, viewport.AbsoluteSize
	if position.X < o.X or position.Y < o.Y or position.X > o.X + s.X or position.Y > o.Y + s.Y then
		return false
	end
	local top = player.PlayerGui:GetGuiObjectsAtPosition(position.X, position.Y)[1]
	return top == nil or top == viewport or top:IsDescendantOf(viewport)
end

local function xy(vector)
	return Vector2.new(vector.X, vector.Y)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		if panel.Visible and inViewport(xy(input.Position)) then
			if next(touches) == nil and not mouseDown then
				moved = 0
			end
			if input.UserInputType == Enum.UserInputType.Touch then
				touches[input] = xy(input.Position)
			else
				mouseDown = true
			end
		end
	elseif input.KeyCode == Enum.KeyCode.M and not processed then
		setOpen(not panel.Visible)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not (panel.Visible and view and drawing) then
		return
	end
	local bounds = drawing.bounds
	if input.UserInputType == Enum.UserInputType.Touch and touches[input] then
		local before = {}
		for other, position in touches do
			before[other] = position
		end
		local now = xy(input.Position)
		touches[input] = now
		local count = 0
		for _ in touches do
			count += 1
		end
		if count == 1 then
			local delta = now - before[input]
			moved += delta.Magnitude
			MapView.pan(view, delta.X, delta.Y, bounds)
		elseif count == 2 then
			local oldA, oldB, newA, newB
			for other, position in touches do
				if not oldA then
					oldA, newA = before[other], position
				else
					oldB, newB = before[other], position
				end
			end
			local oldMid, newMid = (oldA + oldB) / 2, (newA + newB) / 2
			local oldDist, newDist = (oldA - oldB).Magnitude, (newA - newB).Magnitude
			moved += (newMid - oldMid).Magnitude + math.abs(newDist - oldDist)
			MapView.pan(view, newMid.X - oldMid.X, newMid.Y - oldMid.Y, bounds)
			if oldDist > 1 then
				local origin = viewport.AbsolutePosition
				MapView.zoomAt(view, vw, vh, newDist / oldDist, newMid.X - origin.X, newMid.Y - origin.Y, limits, bounds)
			end
		else
			return
		end
		applyView()
	elseif input.UserInputType == Enum.UserInputType.MouseMovement and mouseDown then
		moved += math.abs(input.Delta.X) + math.abs(input.Delta.Y)
		MapView.pan(view, input.Delta.X, input.Delta.Y, bounds)
		applyView()
	elseif input.UserInputType == Enum.UserInputType.MouseWheel then
		local mouse = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
		if inViewport(mouse) then
			local origin = viewport.AbsolutePosition
			MapView.zoomAt(view, vw, vh, if input.Position.Z > 0 then 1.25 else 0.8, mouse.X - origin.X, mouse.Y - origin.Y, limits, bounds)
			applyView()
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		touches[input] = nil
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		mouseDown = false
	end
end)

-- Avisos do jogo (descoberta de segredo...) aparecem na faixa de cima enquanto o mapa está aberto
local noticeToken = 0
local function showNotice(message)
	noticeToken += 1
	local token = noticeToken
	notice.Text = message
	notice.Visible = true
	task.delay(6, function()
		if noticeToken == token then
			notice.Visible = false
		end
	end)
end

Remotes.Notify.OnClientEvent:Connect(function(message)
	if panel.Visible then
		showNotice(message)
	end
end)

Remotes.MapChanged.OnClientEvent:Connect(function()
	table.clear(drawings)
	if panel.Visible then
		show(currentTab, "keep")
	end
end)

viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if panel.Visible then
		arrange()
		measure()
	end
end)

local function onCharacter(character)
	setOpen(false)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid then
		humanoid.Died:Connect(function()
			setOpen(false)
		end)
	end
end
player.CharacterAdded:Connect(onCharacter)
if player.Character then
	task.spawn(onCharacter, player.Character)
end

-- Atualização contínua: seta do jogador, distância e chegada ao destino ---------------------------------------
while true do
	task.wait(0.1)
	local p = projectedHere()
	if p then
		if panel.Visible then
			local _, floor = projectedHere()
			if floor and floor ~= playerFloor then
				playerFloor = floor
				showNotice("Você agora está: " .. floorLabel(floor))
				task.spawn(function()
					show(floor, "player")
					burst()
				end)
			end
			placeHere()
			shortBar()
		end
		if destination then
			local flat = math.sqrt((p.X - destination.x) ^ 2 + (p.Z - destination.z) ^ 2)
			if flat < 9 and math.abs(p.Y - 3 - destination.y) < 8 then
				goal.Text = "Você chegou: " .. destination.name
				local reached = destination
				destination = nil
				task.delay(4, function()
					if not destination and goal.Text == "Você chegou: " .. reached.name then
						goal.Visible = false
					end
				end)
			else
				goal.Text = string.format("★ %s · %s · %d passos (toque para limpar)", destination.name, floorLabel(destination.floor), flat)
			end
		end
	end
end
