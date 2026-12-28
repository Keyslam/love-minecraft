local vertexFormat = {
    { "VertexPosition", "float", 3 },
    { "VertexTexCoord", "float", 3 },
    { "VertexColor",    "byte",  4 },
}

---@param blockTextures BlockTextures
---@param blockRegistry BlockRegistry
---@param id string
local function createCube(blockTextures, blockRegistry, id)
    local block = blockRegistry:getById(id)
    local topFace = block.faces.top
    local bottomFace = block.faces.bottom
    local sideFace = block.faces.side

    local cube = love.graphics.newMesh(vertexFormat, {
        -- Front
        { -1, -1, 1,  0, 1, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { 1,  -1, 1,  1, 1, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { -1, 1,  1,  0, 0, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { 1,  1,  1,  1, 0, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },

        -- Back
        { 1,  -1, -1, 0, 1, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { -1, -1, -1, 1, 1, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { 1,  1,  -1, 0, 0, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { -1, 1,  -1, 1, 0, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },

        -- Left
        { -1, -1, -1, 0, 1, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { -1, -1, 1,  1, 1, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { -1, 1,  -1, 0, 0, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { -1, 1,  1,  1, 0, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },

        -- Right
        { 1,  -1, 1,  0, 1, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { 1,  -1, -1, 1, 1, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { 1,  1,  1,  0, 0, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },
        { 1,  1,  -1, 1, 0, sideFace.layer,   sideFace.tint[1],   sideFace.tint[2],   sideFace.tint[3],   1 },

        -- Bottom
        { -1, -1, -1, 0, 1, bottomFace.layer, bottomFace.tint[1], bottomFace.tint[2], bottomFace.tint[3], 1 },
        { 1,  -1, -1, 1, 1, bottomFace.layer, bottomFace.tint[1], bottomFace.tint[2], bottomFace.tint[3], 1 },
        { -1, -1, 1,  0, 0, bottomFace.layer, bottomFace.tint[1], bottomFace.tint[2], bottomFace.tint[3], 1 },
        { 1,  -1, 1,  1, 0, bottomFace.layer, bottomFace.tint[1], bottomFace.tint[2], bottomFace.tint[3], 1 },

        -- Top
        { 1,  1,  -1, 0, 1, topFace.layer,    topFace.tint[1],    topFace.tint[2],    topFace.tint[3],    1 },
        { -1, 1,  -1, 1, 1, topFace.layer,    topFace.tint[1],    topFace.tint[2],    topFace.tint[3],    1 },
        { 1,  1,  1,  0, 0, topFace.layer,    topFace.tint[1],    topFace.tint[2],    topFace.tint[3],    1 },
        { -1, 1,  1,  1, 0, topFace.layer,    topFace.tint[1],    topFace.tint[2],    topFace.tint[3],    1 },
    }, "triangles")
    cube:setVertexMap({
        1, 3, 2, 2, 3, 4,
        5, 7, 6, 6, 7, 8,
        9, 11, 10, 10, 11, 12,
        13, 15, 14, 14, 15, 16,
        17, 19, 18, 18, 19, 20,
        21, 23, 22, 22, 23, 24,
    })
    cube:setTexture(blockTextures:getTexture())

    return cube
end

return createCube
