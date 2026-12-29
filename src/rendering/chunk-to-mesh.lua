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

local faceIndices = { 1, 3, 2, 2, 3, 4 }

---@param chunk Chunk
---@param blockRegistry BlockRegistry
---@param chunkNeighbours table<integer, Chunk?>
local function chunkToMesh(chunk, blockRegistry, chunkNeighbours)
    local vertices = {}
    local indices = {}

    for z = 0, chunk.size - 1 do
        for y = 0, chunk.size - 1 do
            for x = 0, chunk.size - 1 do
                local blockIndex = chunk:getBlock(x, y, z)

                if blockIndex == 0 then
                    goto continue
                end

                local block = blockRegistry:getByIndex(blockIndex)

                for i, direction in ipairs(directions) do
                    local neighbourX = x + direction.neighbourOffset[1]
                    local neighbourY = y + direction.neighbourOffset[2]
                    local neighbourZ = z + direction.neighbourOffset[3]

                    local neighbourBlockIndex = 0

                    if neighbourX >= 0 and neighbourX < chunk.size and
                       neighbourY >= 0 and neighbourY < chunk.size and
                       neighbourZ >= 0 and neighbourZ < chunk.size then
                        neighbourBlockIndex = chunk:getBlock(neighbourX, neighbourY, neighbourZ)
                    elseif chunkNeighbours[i] then
                        neighbourBlockIndex = chunkNeighbours[i]:getBlock(
                            neighbourX % chunk.size,
                            neighbourY % chunk.size,
                            neighbourZ % chunk.size
                        )
                    end

                    local neighbour = blockRegistry:getByIndex(neighbourBlockIndex)
                    if not neighbour.opaque then
                        local face = block.faces[direction.face]
                        local tint = face.tint
                        local offset = #vertices

                        local tintedBrightness = {
                            tint[1] * direction.brightness,
                            tint[2] * direction.brightness,
                            tint[3] * direction.brightness,
                        }

                        for _, corner in ipairs(direction.corners) do
                            table.insert(vertices, {
                                x + corner[1], y + corner[2], z + corner[3],
                                corner[4], corner[5], face.layer,
                                tintedBrightness[1], tintedBrightness[2], tintedBrightness[3], 1,
                            })
                        end

                        for _, index in ipairs(faceIndices) do
                            table.insert(indices, offset + index)
                        end
                    end
                end

                ::continue::
            end
        end
    end

    return vertices, indices
end

return chunkToMesh
