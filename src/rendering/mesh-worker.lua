local blocksByIndex, opaqueByIndex = ...

require("love.data")
require("love.thread")

local chunkToMesh = require("src.rendering.chunk-to-mesh")

local jobs = love.thread.getChannel("mesh-worker-jobs")
local results = love.thread.getChannel("mesh-worker-results")

while true do
    local job = jobs:demand()

    local vertices, indices = chunkToMesh(
        job.blocks,
        job.neighbours,
        blocksByIndex,
        opaqueByIndex
    )

    results:push({
        id = job.id,
        vertices = vertices,
        indices = indices
    })
end
