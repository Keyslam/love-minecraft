local Middleclass = require("lib.middleclass")
local Cpml = require("lib.cpml")

local Chunk = require("src.world.chunk")

local jobs = love.thread.getChannel("terrain-worker-jobs")
local results = love.thread.getChannel("terrain-worker-results")

---@class World
---@overload fun(blockRegistry: BlockRegistry): World
local World = Middleclass("World")

---@private
---@param blockRegistry BlockRegistry
function World:initialize(blockRegistry)
    self.blockIndices = {
        air = blockRegistry:getById("air").index,
        grass = blockRegistry:getById("grass_block").index,
        dirt = blockRegistry:getById("dirt").index,
        stone = blockRegistry:getById("stone").index,
    }

    self.chunks = {}
    self.chunksByPosition = {}

    self.addedChunks = {}

    self.loadRadius = 32
    self.unloadRadius = self.loadRadius + 4

    self.loadOffsets = self:createLoadOffsets(self.loadRadius)

    self.heightInChunks = 4

    self.workers = {}
    for _ = 1, 4 do
        local worker = love.thread.newThread("src/world/terrain-worker.lua")
        worker:start(self.blockIndices, blockRegistry.opaqueByIndex)

        table.insert(self.workers, worker)
    end

    self.pendingColumns = {}
    self.pendingCount = 0
    self.maxPendingCount = 16

    self.lastChunkX = nil
    self.lastChunkZ = nil
    self.allRequested = false
end

function World:update(position)
    local chunkX = math.floor(position.x / Chunk.size)
    local chunkZ = math.floor(position.z / Chunk.size)

    local hasMoved = (self.lastChunkX ~= chunkX or self.lastChunkZ ~= chunkZ)

    self:receiveColumns()

    if (hasMoved) then
        self.lastChunkX = chunkX
        self.lastChunkZ = chunkZ
        self.allRequested = false

        self:unloadChunks(chunkX, chunkZ)
    end

    if (not self.allRequested) then
        self:loadChunks(chunkX, chunkZ)
    end
end

function World:loadChunks(chunkX, chunkZ)
    for _, offset in ipairs(self.loadOffsets) do
        if (self.pendingCount >= self.maxPendingCount) then
            return
        end

        local x = chunkX + offset.x
        local z = chunkZ + offset.z

        local isLoaded = self:getChunk(x, 0, z) ~= nil
        local isPending = self.pendingColumns[self:toKey(x, 0, z)] ~= nil

        if (not isLoaded and not isPending) then
            self:requestColumn(x, z)
        end
    end

    self.allRequested = true
end

function World:unloadChunks(chunkX, chunkZ)
    for i = #self.chunks, 1, -1 do
        local chunk = self.chunks[i]

        local dx = chunk.position.x - chunkX
        local dz = chunk.position.z - chunkZ
        local distanceSqrd = dx * dx + dz * dz

        if (distanceSqrd > self.unloadRadius * self.unloadRadius) then
            local count = #self.chunks
            self.chunks[i] = self.chunks[count]
            self.chunks[count] = nil

            self.chunksByPosition[self:toKey(chunk.position.x, chunk.position.y, chunk.position.z)] = nil
            chunk:release()
        end
    end
end

---@private
function World:requestColumn(chunkX, chunkZ)
    local id = self:toKey(chunkX, 0, chunkZ)

    local chunks = {}
    local column = {}

    for y = 0, self.heightInChunks - 1 do
        local chunk = Chunk(Cpml.vec3(chunkX, y, chunkZ))

        table.insert(chunks, chunk)
        table.insert(column, chunk.blocks)
    end

    jobs:push({
        id = id,
        chunkX = chunkX,
        chunkZ = chunkZ,
        column = column,
    })

    self.pendingColumns[id] = chunks
    self.pendingCount = self.pendingCount + 1
end

---@private
function World:receiveColumns()
    while true do
        local result = results:pop()
        if (result == nil) then
            break
        end

        for i, chunk in ipairs(self.pendingColumns[result.id]) do
            chunk.flags = result.flags[i]

            local position = chunk:getPosition()
            local key = self:toKey(position.x, position.y, position.z)

            table.insert(self.chunks, chunk)
            table.insert(self.addedChunks, chunk)

            self.chunksByPosition[key] = chunk
        end

        self.pendingColumns[result.id] = nil
        self.pendingCount = self.pendingCount - 1
    end
end

function World:takeAddedChunks()
    local chunks = self.addedChunks
    self.addedChunks = {}

    return chunks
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
