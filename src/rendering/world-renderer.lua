local Middleclass = require("lib.middleclass")
local Cpml = require("lib.cpml")

local chunkToMesh = require("src.rendering.chunk-to-mesh")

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
    self.creationLimit = 8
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

    local creationCount = 0

    for _, chunk in ipairs(self.world:getChunks()) do
        local chunkData = self.chunkMeshes[chunk]

        if (chunkData == nil and creationCount < self.creationLimit and self:hasSideNeighbours(chunk)) then
            chunkData = self:buildMesh(chunk)
            creationCount = creationCount + 1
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
function WorldRenderer:buildMesh(chunk)
    local position = chunk:getPosition()
    local x, y, z = position.x, position.y, position.z

    local neighbours = {
        self.world:getChunk(x, y, z + 1),
        self.world:getChunk(x, y, z - 1),
        self.world:getChunk(x - 1, y, z),
        self.world:getChunk(x + 1, y, z),
        self.world:getChunk(x, y - 1, z),
        self.world:getChunk(x, y + 1, z),
    }

    local vertices, indices = chunkToMesh(chunk, self.blockRegistry, neighbours)

    local mesh
    if (vertices ~= nil and indices ~= nil) then
        mesh = love.graphics.newMesh(vertexFormat, vertices, "triangles")
        mesh:setVertexMap(indices, "uint32")
        mesh:setTexture(self.blockTextures:getTexture())

        vertices:release()
        indices:release()
    end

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
function WorldRenderer:hasSideNeighbours(chunk)
    local position = chunk:getPosition()
    local x, y, z = position.x, position.y, position.z

    return self.world:getChunk(x, y, z + 1) ~= nil
        and self.world:getChunk(x, y, z - 1) ~= nil
        and self.world:getChunk(x - 1, y, z) ~= nil
        and self.world:getChunk(x + 1, y, z) ~= nil
end

return WorldRenderer
