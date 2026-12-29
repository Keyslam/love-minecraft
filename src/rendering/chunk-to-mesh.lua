local Chunk = require("src.world.chunk")
local Ffi = require("ffi")

local toRegionIndex = require("src.rendering.to-region-index")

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
    {
        name = "front",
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
    {
        name = "back",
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
    {
        name = "left",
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
    {
        name = "right",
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
    {
        name = "bottom",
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
    {
        name = "top",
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
local flippedFaceIndices = { 0, 2, 3, 0, 3, 1 }

local lights = {}

local occlusionBrightness = { 0.4, 0.6, 0.75, 1 }

local paddedSize = Chunk.size + 2
local paddedBlocks = Ffi.new("uint8_t[?]", paddedSize * paddedSize * paddedSize)

local function toPaddedOffset(x, y, z)
    return x + y * paddedSize + z * paddedSize * paddedSize
end

for _, direction in ipairs(directions) do
    local normal = direction.neighbourOffset
    direction.offset = toPaddedOffset(normal[1], normal[2], normal[3])

    for _, corner in ipairs(direction.corners) do
        local sides = {}

        for axis = 1, 3 do
            if normal[axis] == 0 then
                local side = { 0, 0, 0 }
                side[axis] = corner[axis] * 2 - 1
                table.insert(sides, toPaddedOffset(side[1], side[2], side[3]))
            end
        end

        corner.side1 = direction.offset + sides[1]
        corner.side2 = direction.offset + sides[2]
        corner.diagonal = direction.offset + sides[1] + sides[2]
    end
end

local function fillPaddedBlocks(chunksData)
    local size = Chunk.size
    local index = 0

    for z = -1, size do
        for y = -1, size do
            local chunkY = math.floor(y / size)
            local chunkZ = math.floor(z / size)
            local rowOffset = (y % size) * size + (z % size) * size * size

            for chunkX = -1, 1 do
                local data = chunksData[toRegionIndex(chunkX, chunkY, chunkZ)]
                local firstX = chunkX == -1 and size - 1 or 0
                local count = chunkX == 0 and size or 1

                if data then
                    local blocks = Ffi.cast("uint8_t*", data:getFFIPointer())
                    Ffi.copy(paddedBlocks + index, blocks + rowOffset + firstX, count)
                else
                    Ffi.fill(paddedBlocks + index, count, chunkY < 0 and 1 or 0)
                end

                index = index + count
            end
        end
    end
end

local function calculateLight(side1, side2, diagonal)
    if side1 and side2 then
        return 0
    end

    local light = 3
    if side1 then light = light - 1 end
    if side2 then light = light - 1 end
    if diagonal then light = light - 1 end

    return light
end

---@param chunksData table<integer, love.ByteData?>
---@param blocksByIndex table<integer, Block>
---@param opaqueByIndex table<integer, boolean>
---@return love.ByteData? vertices
---@return love.ByteData? indices
local function chunkToMesh(chunksData, blocksByIndex, opaqueByIndex)
    local size = Chunk.size

    fillPaddedBlocks(chunksData)

    local vertexCount = 0
    local indexCount = 0

    for z = 0, size - 1 do
        for y = 0, size - 1 do
            for x = 0, size - 1 do
                local blockPosition = toPaddedOffset(x + 1, y + 1, z + 1)
                local blockIndex = paddedBlocks[blockPosition]

                if blockIndex == 0 then
                    goto continue
                end

                local block = blocksByIndex[blockIndex]

                for _, direction in ipairs(directions) do
                    if not opaqueByIndex[paddedBlocks[blockPosition + direction.offset]] then
                        local face = block.faces[direction.face]
                        local tint = face.tint
                        local offset = vertexCount

                        for i, corner in ipairs(direction.corners) do
                            local side1 = opaqueByIndex[paddedBlocks[blockPosition + corner.side1]]
                            local side2 = opaqueByIndex[paddedBlocks[blockPosition + corner.side2]]
                            local diagonal = opaqueByIndex[paddedBlocks[blockPosition + corner.diagonal]]

                            local light = calculateLight(side1, side2, diagonal)
                            lights[i] = light

                            local brightness = direction.brightness * occlusionBrightness[light + 1]

                            local vertex = vertices[vertexCount]
                            vertex.x = x + corner[1]
                            vertex.y = y + corner[2]
                            vertex.z = z + corner[3]
                            vertex.u = corner[4]
                            vertex.v = corner[5]
                            vertex.layer = face.layer
                            vertex.r = tint[1] * brightness * 255
                            vertex.g = tint[2] * brightness * 255
                            vertex.b = tint[3] * brightness * 255
                            vertex.a = 255

                            vertexCount = vertexCount + 1
                        end

                        local isFlipped = lights[1] + lights[4] > lights[2] + lights[3]

                        for _, index in ipairs(isFlipped and flippedFaceIndices or faceIndices) do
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
