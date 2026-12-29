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
    self.chunksByPosition = {}
end

function World:generate(position)
    local chunk = Chunk(position)
    local key = self:toKey(position.x, position.y, position.z)

    table.insert(self.chunks, chunk)
    self.chunksByPosition[key] = chunk

    generateTerrain(chunk, self.blockRegistry)

    return chunk
end

function World:getBlock(x, y, z)
    local chunkX = math.floor(x / Chunk.size)
    local chunkY = math.floor(y / Chunk.size)
    local chunkZ = math.floor(z / Chunk.size)

    local chunk = self:getChunk(chunkX, chunkY, chunkZ)
    if (not chunk) then
        return 0
    end

    local localX = x % Chunk.size
    local localY = y % Chunk.size
    local localZ = z % Chunk.size

    return chunk:getBlock(localX, localY, localZ)
end

function World:getChunk(x, y, z)
    local key = self:toKey(x, y, z)
    return self.chunksByPosition[key]
end

function World:getChunks()
    return self.chunks
end

---@private
function World:toKey(x, y, z)
    return x + y * 2 ^ 17 + z * 2 ^ 34
end

return World
