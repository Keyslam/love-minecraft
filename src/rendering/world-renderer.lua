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
end

function WorldRenderer:draw(frustum)
    for _, chunk in ipairs(self.world:getChunks()) do
        local chunkData = self.chunkMeshes[chunk] or self:buildMesh(chunk)

        if (chunkData.mesh == nil) then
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

return WorldRenderer
