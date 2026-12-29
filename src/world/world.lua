local Middleclass = require("lib.middleclass")
local Cpml = require("lib.cpml")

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

    self.loadRadius = 32
    self.unloadRadius = self.loadRadius + 4

    self.loadOffsets = self:createLoadOffsets(self.loadRadius)
    self.generationLimit = 2

    self.heightInChunks = 4
end

function World:update(position)
    local chunkX = math.floor(position.x / Chunk.size)
    local chunkZ = math.floor(position.z / Chunk.size)

    self:loadChunks(chunkX, chunkZ)
    self:unloadChunks(chunkX, chunkZ)
end

function World:loadChunks(chunkX, chunkZ)
    local generatedCount = 0

    for _, offset in ipairs(self.loadOffsets) do
        local x = chunkX + offset.x
        local z = chunkZ + offset.z

        if (not self:getChunk(x, 0, z)) then
            for y = 0, self.heightInChunks - 1 do
                self:generate(Cpml.vec3(x, y, z))
            end
            generatedCount = generatedCount + 1

            if (generatedCount >= self.generationLimit) then
                break
            end
        end
    end
end

function World:unloadChunks(chunkX, chunkZ)
    for i = #self.chunks, 1, -1 do
        local chunk = self.chunks[i]

        local dx = chunk.position.x - chunkX
        local dz = chunk.position.z - chunkZ
        local distanceSqrd = dx * dx + dz * dz

        if (distanceSqrd > self.unloadRadius * self.unloadRadius) then
            table.remove(self.chunks, i)
            self.chunksByPosition[self:toKey(chunk.position.x, chunk.position.y, chunk.position.z)] = nil
            chunk:release()
        end
    end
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

---@private
function World:createLoadOffsets(radius)
    local loadOffsets = {}

    for x = -radius, radius do
        for z = -radius, radius do
            local distanceSqrd = x * x + z * z
            if (distanceSqrd <= radius * radius) then
                table.insert(loadOffsets, {
                    x = x,
                    z = z,
                    distanceSqrd = distanceSqrd
                })
            end
        end
    end

    table.sort(loadOffsets, function(a, b)
        return a.distanceSqrd < b.distanceSqrd
    end)

    return loadOffsets
end

return World
