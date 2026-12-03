--// Peças presas a um personagem (vestes, chapéu, enfeites). Não pesam nem colidem.
local Costume = {}

function Costume.attach(base, name, size, offset, color, material, shape)
	local part = Instance.new("Part")
	part.Name = name
	if shape then
		part.Shape = shape
	end
	part.Size = size
	part.Color = color
	part.Material = material or Enum.Material.Fabric
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.CFrame = base.CFrame * offset

	local weld = Instance.new("Weld")
	weld.Part0 = base
	weld.Part1 = part
	weld.C0 = offset
	weld.Parent = part

	part.Parent = base.Parent
	return part
end

-- Disco deitado (aba e camadas de chapéu); height = espessura
function Costume.disc(base, name, radius, height, offset, color, material)
	return Costume.attach(
		base,
		name,
		Vector3.new(height, radius * 2, radius * 2),
		offset * CFrame.Angles(0, 0, math.rad(90)),
		color,
		material,
		Enum.PartType.Cylinder
	)
end

return Costume
