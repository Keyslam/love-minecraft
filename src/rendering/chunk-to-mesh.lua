local Chunk = require("src.world.chunk")
local Ffi = require("ffi")

Ffi.cdef [[
    typedef struct {
        float x, y, z;
        float u, v, layer;
        uint8_t r, g, b, a;
    } Vertex;
]]

local maxFaces = Chunk.size ^ 3 / 2 * 6

local vertexSize = Ffi.sizeof("Vertex")
local verticesData = love.data.newByteData(maxFaces * 4 * vertexSize)
local indicesData = love.data.newByteData(maxFaces * 6 * 4)

local vertices = Ffi.cast("Vertex*", verticesData:getFFIPointer())
local indices = Ffi.cast("uint32_t*", indicesData:getFFIPointer())

local directions = {
    -- Front
    {
        neighbourOffset = { 0, 0, 1 },
        face = "side",
        corners = {
            { 0, 0, 1, 0, 1 },
            { 1, 0, 1, 1, 1 },
            { 0, 1, 1, 0, 0 },
            { 1, 1, 1, 1, 0 },
        },
        brightness = 0.8
    },
    -- Back
    {
        neighbourOffset = { 0, 0, -1 },
        face = "side",
        corners = {
            { 1, 0, 0, 0, 1 },
            { 0, 0, 0, 1, 1 },
            { 1, 1, 0, 0, 0 },
            { 0, 1, 0, 1, 0 },
        },
        brightness = 0.8
    },
    -- Left
    {
        neighbourOffset = { -1, 0, 0 },
        face = "side",
        corners = {
            { 0, 0, 0, 0, 1 },
            { 0, 0, 1, 1, 1 },
            { 0, 1, 0, 0, 0 },
            { 0, 1, 1, 1, 0 },
        },
        brightness = 0.6
    },
    -- Right
    {
        neighbourOffset = { 1, 0, 0 },
        face = "side",
        corners = {
            { 1, 0, 1, 0, 1 },
            { 1, 0, 0, 1, 1 },
            { 1, 1, 1, 0, 0 },
            { 1, 1, 0, 1, 0 },
        },
        brightness = 0.6
    },
    -- Bottom
    {
        neighbourOffset = { 0, -1, 0 },
        face = "bottom",
        corners = {
            { 0, 0, 0, 0, 1 },
            { 1, 0, 0, 1, 1 },
            { 0, 0, 1, 0, 0 },
            { 1, 0, 1, 1, 0 },
        },
        brightness = 0.4
    },
    -- Top
    {
        neighbourOffset = { 0, 1, 0 },
        face = "top",
        corners = {
            { 1, 1, 0, 0, 1 },
            { 0, 1, 0, 1, 1 },
            { 1, 1, 1, 0, 0 },
            { 0, 1, 1, 1, 0 },
        },
        brightness = 1
    },
}

local faceIndices = { 0, 2, 1, 1, 2, 3 }

---@param chunk Chunk
---@param blockRegistry BlockRegistry
---@param chunkNeighbours table<integer, Chunk?>
local function chunkToMesh(chunk, blockRegistry, chunkNeighbours)
    local opaqueByIndex = blockRegistry.opaqueByIndex
    local blocks = chunk.pointer
    local size = chunk.size

    local vertexCount = 0
    local indexCount = 0

    for z = 0, size - 1 do
        for y = 0, size - 1 do
            for x = 0, size - 1 do
                local blockIndex = blocks[x + y * size + z * size * size]

                if blockIndex == 0 then
                    goto continue
                end

                local block = blockRegistry:getByIndex(blockIndex)

                for i, direction in ipairs(directions) do
                    local neighbourX = x + direction.neighbourOffset[1]
                    local neighbourY = y + direction.neighbourOffset[2]
                    local neighbourZ = z + direction.neighbourOffset[3]

                    local neighbourBlockIndex = 0

                    if neighbourX >= 0 and neighbourX < size and
                        neighbourY >= 0 and neighbourY < size and
                        neighbourZ >= 0 and neighbourZ < size then
                        neighbourBlockIndex = blocks[neighbourX + neighbourY * size + neighbourZ * size * size]
                    elseif chunkNeighbours[i] then
                        neighbourBlockIndex = chunkNeighbours[i]:getBlock(
                            neighbourX % size,
                            neighbourY % size,
                            neighbourZ % size
                        )
                    elseif neighbourY < 0 then
                        neighbourBlockIndex = blockIndex
                    end

                    if not opaqueByIndex[neighbourBlockIndex] then
                        local face = block.faces[direction.face]
                        local tint = face.tint
                        local offset = vertexCount

                        local tintedBrightnessR = tint[1] * direction.brightness
                        local tintedBrightnessG = tint[2] * direction.brightness
                        local tintedBrightnessB = tint[3] * direction.brightness

                        for _, corner in ipairs(direction.corners) do
                            local vertex = vertices[vertexCount]
                            vertex.x = x + corner[1]
                            vertex.y = y + corner[2]
                            vertex.z = z + corner[3]
                            vertex.u = corner[4]
                            vertex.v = corner[5]
                            vertex.layer = face.layer
                            vertex.r = tintedBrightnessR * 255
                            vertex.g = tintedBrightnessG * 255
                            vertex.b = tintedBrightnessB * 255
                            vertex.a = 255

                            vertexCount = vertexCount + 1
                        end

                        for _, index in ipairs(faceIndices) do
                            indices[indexCount] = offset + index
                            indexCount = indexCount + 1
                        end
                    end
                end

                ::continue::
            end
        end
    end

    if (vertexCount == 0) then
        return nil
    end

    return love.data.newByteData(verticesData, 0, vertexCount * vertexSize),
        love.data.newByteData(indicesData, 0, indexCount * 4)
end

return chunkToMesh
