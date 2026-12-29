local Middleclass = require("lib.middleclass")
local Cpml = require("lib.cpml")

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
    for chunk, chunkData in pairs(self.chunkMeshes) do
        if (chunk.isReleased) then
            if (chunkData.mesh) then
                chunkData.mesh:release()
            end

            self.chunkMeshes[chunk] = nil
        end
    end

    self:receiveMeshes()

    for _, chunk in ipairs(self.world:getChunks()) do
        local chunkData = self.chunkMeshes[chunk]

        if (chunkData == nil and self.pendingCount < self.maxPendingCount and self:hasSideNeighbours(chunk)) then
            chunkData = self:requestMesh(chunk)
        end

        if (chunkData == nil or chunkData.mesh == nil) then
            goto continue
        end

        if (not Cpml.intersect.aabb_frustum(chunkData.bounds, frustum)) then
            goto continue
        end

        self.renderQueue:addMesh(chunkData.mesh, chunkData.transform)

        ::continue::
    end
end

---@private
function WorldRenderer:requestMesh(chunk)
    local position = chunk:getPosition()
    local x, y, z = position.x, position.y, position.z

    local neighbours = {
        front = self:getBlocks(x, y, z + 1),
        back = self:getBlocks(x, y, z - 1),
        left = self:getBlocks(x - 1, y, z),
        right = self:getBlocks(x + 1, y, z),
        bottom = self:getBlocks(x, y - 1, z),
        top = self:getBlocks(x, y + 1, z),
    }

    local job = {
        id = self.nextJobId,
        blocks = chunk.blocks,
        neighbours = neighbours,
    }
    self.nextJobId = self.nextJobId + 1

    jobs:push(job)

    self.pendingChunks[job.id] = chunk
    self.pendingCount = self.pendingCount + 1

    self.chunkMeshes[chunk] = {}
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

        if (not chunk.isReleased) then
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
    local mesh
    if (vertices ~= nil and indices ~= nil) then
        mesh = love.graphics.newMesh(vertexFormat, vertices, "triangles")
        mesh:setVertexMap(indices, "uint32")
        mesh:setTexture(self.blockTextures:getTexture())
    end

    local position = chunk:getPosition()
    local worldPosition = position * chunk.size

    local transform = Cpml.mat4.translate(Cpml.mat4(), Cpml.mat4(), worldPosition)

    local bounds = {
        min = worldPosition,
        max = worldPosition + Cpml.vec3(chunk.size, chunk.size, chunk.size),
    }

    self.chunkMeshes[chunk] = { mesh = mesh, transform = transform, bounds = bounds }

    return self.chunkMeshes[chunk]
end

---@private
function WorldRenderer:getBlocks(x, y, z)
    local chunk = self.world:getChunk(x, y, z)
    return chunk and chunk.blocks
end

---@private
function WorldRenderer:hasSideNeighbours(chunk)
    local position = chunk:getPosition()
    local x, y, z = position.x, position.y, position.z

    return self.world:getChunk(x, y, z + 1) ~= nil
        and self.world:getChunk(x, y, z - 1) ~= nil
        and self.world:getChunk(x - 1, y, z) ~= nil
        and self.world:getChunk(x + 1, y, z) ~= nil
end

return WorldRenderer
