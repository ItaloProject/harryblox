--// Quem ensina: cada pessoa tem um lugar na planta e falas que cabem na tela
local Geometry = require("../src/server/castle/Geometry")
local Layout = require("../src/server/castle/Layout")
local Teachers = require("../src/shared/Teachers")

local Grounds = require("../src/server/castle/Grounds")
local Upper = require("../src/server/castle/Upper")
local Towers = require("../src/server/castle/Towers")
local Cellar = require("../src/server/castle/Cellar")
local plan = Layout.build(Geometry, { Grounds, Upper, Towers, Cellar })
-- quem trabalha fora do castelo tem o lugar na planta das regiões
local Map = require("../src/server/regions/Map")
local Gardens = require("../src/server/regions/Gardens")
for id, spot in Map.build(Geometry, { Gardens }).anchors.teachers do
	assert(not plan.anchors.teachers[id], "dois lugares para " .. id)
	plan.anchors.teachers[id] = spot
end

local seen = {}
for _, teacher in Teachers.List do
	assert(plan.anchors.teachers[teacher.id], "sem lugar na planta: " .. teacher.id)
	assert(not seen[teacher.id], "repetido: " .. teacher.id)
	seen[teacher.id] = true
	assert(#teacher.name > 0 and #teacher.subject > 0, teacher.id .. " sem nome ou função")
	assert(#teacher.lines >= 3, teacher.id .. " tem poucas falas")
	for _, line in teacher.lines do
		assert(utf8.len(line) <= 160, teacher.id .. ": fala longa demais: " .. line)
	end
	for _, field in { "robe", "trim", "hair" } do
		assert(#teacher[field] == 3, teacher.id .. ": cor " .. field)
	end
end
for id in plan.anchors.teachers do
	assert(seen[id], "lugar sem ninguém: " .. id)
end

-- as falas dão a volta
local first = Teachers.List[1]
assert(Teachers.line(first, 0) == first.lines[1])
assert(Teachers.line(first, 1) == first.lines[2])
assert(Teachers.line(first, #first.lines) == first.lines[1])

print("teachers: OK (" .. #Teachers.List .. ")")
