local Middleclass = require("lib.middleclass")
local Cpml = require("lib.cpml")

local toRegionIndex = require("src.rendering.to-region-index")

local jobs = love.thread.getChannel("mesh-worker-jobs")
local results = love.thread.getChannel("mesh-worker-results")

local vertexFormat = {
    { "VertexPosition", "float", 3 },
    { "VertexTexCoord", "float", 3 },
    { "VertexColor",    "byte",  4 },
}

---@class WorldRenderer
---@overload fun(world: World, renderQueue: RenderQueue, blockRegistry: BlockRegistry, blockTextures: BlockTextures): WorldRenderer
local WorldRenderer = Middleclass("WorldRenderer")

---@private
---@param world World
---@param renderQueue RenderQueue
---@param blockRegistry BlockRegistry
---@param blockTextures BlockTextures
function WorldRenderer:initialize(world, renderQueue, blockRegistry, blockTextures)
    self.world = world
    self.renderQueue = renderQueue
    self.blockRegistry = blockRegistry
    self.blockTextures = blockTextures

    self.chunkMeshes = {}
    self.waitingChunks = {}
    self.maxPendingCount = 32

    self.workers = {}
    for _ = 1, 5 do
        local worker = love.thread.newThread("src/rendering/mesh-worker.lua")
        worker:start(blockRegistry.blocksByIndex, blockRegistry.opaqueByIndex)

        table.insert(self.workers, worker)
    end

    self.pendingChunks = {}
    self.pendingCount = 0
    self.nextJobId = 1
end

function WorldRenderer:draw(frustum)
    for _, chunk in ipairs(self.world:takeAddedChunks()) do
        table.insert(self.waitingChunks, chunk)
    end

    self:receiveMeshes()
    self:requestMeshes()
    self:queueMeshes(frustum)
end

---@private
function WorldRenderer:requestMeshes()
    if (self.pendingCount >= self.maxPendingCount) then
        return
    end

    local count = #self.waitingChunks
    local kept = 0

    for i = 1, count do
        local chunk = self.waitingChunks[i]
        self.waitingChunks[i] = nil

        if (not chunk.isReleased and not chunk.flags.isEmpty) then
            if (self.pendingCount < self.maxPendingCount and self:hasNeighbours(chunk)) then
                if (not self:isBuried(chunk)) then
                    self:requestMesh(chunk)
                end
            else
                kept = kept + 1
                self.waitingChunks[kept] = chunk
            end
        end
    end
end

---@private
function WorldRenderer:queueMeshes(frustum)
    local count = #self.chunkMeshes
    local kept = 0

    for i = 1, count do
        local chunkMesh = self.chunkMeshes[i]
        self.chunkMeshes[i] = nil

        if (chunkMesh.chunk.isReleased) then
            chunkMesh.mesh:release()
        else
            kept = kept + 1
            self.chunkMeshes[kept] = chunkMesh

            if (Cpml.intersect.aabb_frustum(chunkMesh.bounds, frustum)) then
                self.renderQueue:addMesh(chunkMesh.mesh, chunkMesh.transform)
            end
        end
    end
end

---@private
function WorldRenderer:requestMesh(chunk)
    local position = chunk:getPosition()
    local x, y, z = position.x, position.y, position.z

    local chunks = {}
    for dz = -1, 1 do
        for dy = -1, 1 do
            for dx = -1, 1 do
                chunks[toRegionIndex(dx, dy, dz)] = self:getBlocks(x + dx, y + dy, z + dz)
            end
        end
    end

    local job = {
        id = self.nextJobId,
        chunks = chunks,
    }
    self.nextJobId = self.nextJobId + 1

    jobs:push(job)

    self.pendingChunks[job.id] = chunk
    self.pendingCount = self.pendingCount + 1
end

---@private
function WorldRenderer:receiveMeshes()
    while true do
        local result = results:pop()
        if (result == nil) then
            break
        end

        local chunk = self.pendingChunks[result.id]
        self.pendingChunks[result.id] = nil
        self.pendingCount = self.pendingCount - 1

        if (result.vertices ~= nil and not chunk.isReleased) then
            self:createMesh(chunk, result.vertices, result.indices)
        end

        if (result.vertices ~= nil) then
            result.vertices:release()
            result.indices:release()
        end
    end
end

---@private
function WorldRenderer:createMesh(chunk, vertices, indices)
    local mesh = love.graphics.newMesh(vertexFormat, vertices, "triangles")
    mesh:setVertexMap(indices, "uint32")
    mesh:setTexture(self.blockTextures:getTexture())

    local position = chunk:getPosition()
    local worldPosition = position * chunk.size

    local transform = Cpml.mat4.translate(Cpml.mat4(), Cpml.mat4(), worldPosition)

    local bounds = {
        min = worldPosition,
        max = worldPosition + Cpml.vec3(chunk.size, chunk.size, chunk.size),
    }

    table.insert(self.chunkMeshes, { chunk = chunk, mesh = mesh, transform = transform, bounds = bounds })
end

---@private
function WorldRenderer:getBlocks(x, y, z)
    local chunk = self.world:getChunk(x, y, z)
    return chunk and chunk.blocks
end

---@private
function WorldRenderer:hasNeighbours(chunk)
    local position = chunk:getPosition()
    local x, y, z = position.x, position.y, position.z

    for dz = -1, 1 do
        for dx = -1, 1 do
            if (self.world:getChunk(x + dx, y, z + dz) == nil) then
                return false
            end
        end
    end

    return true
end

---@private
function WorldRenderer:isBuried(chunk)
    if (not chunk.flags.isSolid) then
        return false
    end

    local position = chunk:getPosition()
    local x, y, z = position.x, position.y, position.z

    local above = self.world:getChunk(x, y + 1, z)
    local below = self.world:getChunk(x, y - 1, z)

    return self.world:getChunk(x, y, z + 1).flags.isSolid
        and self.world:getChunk(x, y, z - 1).flags.isSolid
        and self.world:getChunk(x - 1, y, z).flags.isSolid
        and self.world:getChunk(x + 1, y, z).flags.isSolid
        and above ~= nil and above.flags.hasSolidBottom
        and (below == nil or below.flags.isSolid)
end

return WorldRenderer
