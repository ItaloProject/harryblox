--// Folhas das portas e alcance de abertura. Luau puro, para ser testado fora do
--// Studio. door = item de plan.doors (ver Geometry.doors)
local Doors = {}

local THICKNESS = 0.6

-- Uma folha em vãos até 11; duas, abrindo para lados opostos, nos maiores.
-- Cada uma: { box (fechada), hinge = { x, z }, turn = 1 ou -1 }
function Doors.leaves(door)
	local count = if door.width > 11 then 2 else 1
	local width = door.width / count
	local leaves = {}
	for i = 1, count do
		local from = door.center - door.width / 2 + (i - 1) * width + 0.05
		local to = from + width - 0.1
		local along = if i == 1 then from else to
		local low, high = door.at - THICKNESS / 2, door.at + THICKNESS / 2
		local minY, maxY = door.base + 0.05, door.base + door.height - 0.1
		local box, hinge
		if door.axis == "x" then
			box = { minX = from, maxX = to, minY = minY, maxY = maxY, minZ = low, maxZ = high }
			hinge = { x = along, z = door.at }
		else
			box = { minX = low, maxX = high, minY = minY, maxY = maxY, minZ = from, maxZ = to }
			hinge = { x = door.at, z = along }
		end
		table.insert(leaves, { box = box, hinge = hinge, turn = if i == 1 then 1 else -1 })
	end
	return leaves
end

-- Quem está em (x, y, z) está a até "range" do meio do vão, no mesmo andar?
function Doors.near(door, x, y, z, range)
	if y < door.base - 3 or y > door.base + door.height then
		return false
	end
	local doorX = if door.axis == "x" then door.center else door.at
	local doorZ = if door.axis == "x" then door.at else door.center
	return (x - doorX) ^ 2 + (z - doorZ) ^ 2 <= range * range
end

return Doors
