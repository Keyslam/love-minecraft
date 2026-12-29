local Ffi = require("ffi")

local Chunk = require("src.world.chunk")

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

local function generateTerrain(blocksData, chunkX, chunkY, chunkZ, blockIndices)
    local size = Chunk.size
    local blocks = Ffi.cast("uint8_t*", blocksData:getFFIPointer())

    for x = 0, size - 1 do
        for z = 0, size - 1 do
            local worldX = chunkX * size + x
            local worldZ = chunkZ * size + z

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
            for y = 0, size - 1 do
                local worldY = chunkY * size + y
                local index = x + y * size + z * size * size

                if worldY == height then
                    blocks[index] = blockIndices.grass
                elseif worldY < height and worldY >= height - 3 then
                    blocks[index] = blockIndices.dirt
                elseif worldY < height - 3 then
                    blocks[index] = blockIndices.stone
                end
            end
        end
    end
end

return generateTerrain
