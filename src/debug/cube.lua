local vertexFormat = {
    { "VertexPosition", "float", 3 },
    { "VertexTexCoord", "float", 3 },
    { "VertexColor",    "byte",  4 },
}

---@param blockTextures BlockTextures
---@param topTexture string
---@param sideTexture string
---@param bottomTexture string
local function createCube(blockTextures, topTexture, sideTexture, bottomTexture)
    local topTextureLayer = blockTextures:getLayer(topTexture)
    local sideTextureLayer = blockTextures:getLayer(sideTexture)
    local bottomTextureLayer = blockTextures:getLayer(bottomTexture)

    local cube = love.graphics.newMesh(vertexFormat, {
        -- Front
        { -1, -1, 1,  0, 1, sideTextureLayer, 1, 1, 1, 1 },
        { 1,  -1, 1,  1, 1, sideTextureLayer, 1, 1, 1, 1 },
        { -1, 1,  1,  0, 0, sideTextureLayer, 1, 1, 1, 1 },
        { 1,  1,  1,  1, 0, sideTextureLayer, 1, 1, 1, 1 },

        -- Back
        { 1,  -1, -1, 0, 1, sideTextureLayer, 1, 1, 1, 1 },
        { -1, -1, -1, 1, 1, sideTextureLayer, 1, 1, 1, 1 },
        { 1,  1,  -1, 0, 0, sideTextureLayer, 1, 1, 1, 1 },
        { -1, 1,  -1, 1, 0, sideTextureLayer, 1, 1, 1, 1 },

        -- Left
        { -1, -1, -1, 0, 1, sideTextureLayer, 1, 1, 1, 1 },
        { -1, -1, 1,  1, 1, sideTextureLayer, 1, 1, 1, 1 },
        { -1, 1,  -1, 0, 0, sideTextureLayer, 1, 1, 1, 1 },
        { -1, 1,  1,  1, 0, sideTextureLayer, 1, 1, 1, 1 },

        -- Right
        { 1,  -1, 1,  0, 1, sideTextureLayer, 1, 1, 1, 1 },
        { 1,  -1, -1, 1, 1, sideTextureLayer, 1, 1, 1, 1 },
        { 1,  1,  1,  0, 0, sideTextureLayer, 1, 1, 1, 1 },
        { 1,  1,  -1, 1, 0, sideTextureLayer, 1, 1, 1, 1 },

        -- Bottom
        { -1, -1, -1, 0, 1, bottomTextureLayer, 1, 1, 1, 1 },
        { 1,  -1, -1, 1, 1, bottomTextureLayer, 1, 1, 1, 1 },
        { -1, -1, 1,  0, 0, bottomTextureLayer, 1, 1, 1, 1 },
        { 1,  -1, 1,  1, 0, bottomTextureLayer, 1, 1, 1, 1 },

        -- Top
        { 1,  1,  -1, 0, 1, topTextureLayer, 1, 1, 1, 1 },
        { -1, 1,  -1, 1, 1, topTextureLayer, 1, 1, 1, 1 },
        { 1,  1,  1,  0, 0, topTextureLayer, 1, 1, 1, 1 },
        { -1, 1,  1,  1, 0, topTextureLayer, 1, 1, 1, 1 },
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
