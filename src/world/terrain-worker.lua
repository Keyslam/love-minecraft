local blockIndices = ...

require("love.data")
require("love.thread")
require("love.math")

local generateTerrain = require("src.world.generate-terrain")

local jobs = love.thread.getChannel("terrain-worker-jobs")
local results = love.thread.getChannel("terrain-worker-results")

while true do
    local job = jobs:demand()

    for i, blocks in ipairs(job.column) do

        generateTerrain(
            blocks,
            job.chunkX,
            i - 1,
            job.chunkZ,
            blockIndices
        )
    end

    results:push({
        id = job.id,
    })
end
