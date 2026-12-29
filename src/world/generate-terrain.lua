local function generateTerrain(chunk, blockRegistry)
    for x = 0, chunk.size - 1 do
        for y = 0, chunk.size - 1 do
            for z = 0, chunk.size - 1 do
                local worldX = chunk.position.x * chunk.size + x
                local worldY = chunk.position.y * chunk.size + y
                local worldZ = chunk.position.z * chunk.size + z

                if ((worldX >= 12 and worldX <= 19) and (worldZ >= 12 and worldZ <= 19)) then
                    goto continue
                end

                if (worldY == 0) then
                    chunk:setBlock(x, y, z, blockRegistry:getById("cobblestone").index)
                elseif (worldY == 1) then
                    chunk:setBlock(x, y, z, blockRegistry:getById("dirt").index)
                elseif (worldY == 2) then
                    chunk:setBlock(x, y, z, blockRegistry:getById("grass_block").index)
                end

                ::continue::
            end
        end
    end
end

return generateTerrain
