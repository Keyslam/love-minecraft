local octaves = {
    { amplitude = 1,     frequency = 0.01, seed = 12345 },
    { amplitude = 0.5,   frequency = 0.02, seed = 67890 },
    { amplitude = 0.25,  frequency = 0.04, seed = 13579 },
    { amplitude = 0.125, frequency = 0.08, seed = 24680 },
}

local totalAmplitude = 0
for _, octave in ipairs(octaves) do
    totalAmplitude = totalAmplitude + octave.amplitude
end

local function generateTerrain(chunk, blockRegistry)
    local grassBlock = blockRegistry:getById("grass_block")
    local dirtBlock = blockRegistry:getById("dirt")
    local stoneBlock = blockRegistry:getById("stone")

    for x = 0, chunk.size - 1 do
        for z = 0, chunk.size - 1 do
            local worldX = chunk.position.x * chunk.size + x
            local worldZ = chunk.position.z * chunk.size + z

            local noise = 0
            for _, octave in ipairs(octaves) do
                local frequency = octave.frequency
                local amplitude = octave.amplitude

                noise = noise + amplitude * love.math.noise(
                    worldX * frequency + octave.seed,
                    worldZ * frequency + octave.seed
                )
            end
            noise = noise / totalAmplitude

            local height = math.floor(noise * 12) + 64
            for y = 0, chunk.size - 1 do
                local worldY = chunk.position.y * chunk.size + y

                if worldY == height then
                    chunk:setBlock(x, y, z, grassBlock.index)
                elseif worldY < height and worldY >= height - 3 then
                    chunk:setBlock(x, y, z, dirtBlock.index)
                elseif worldY < height - 3 then
                    chunk:setBlock(x, y, z, stoneBlock.index)
                end
            end
        end
    end
end

return generateTerrain
