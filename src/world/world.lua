local Middleclass = require("lib.middleclass")

local Chunk = require("src.world.chunk")

local generateTerrain = require("src.world.generate-terrain")

---@class World
---@overload fun(blockRegistry: BlockRegistry): World
local World = Middleclass("World")

---@private
---@param blockRegistry BlockRegistry
function World:initialize(blockRegistry)
    self.blockRegistry = blockRegistry

    self.chunks = {}
end

function World:generate(position)
    local chunk = Chunk(position)
    table.insert(self.chunks, chunk)

    generateTerrain(chunk, self.blockRegistry)

    return chunk
end

function World:getChunks()
    return self.chunks
end

return World
