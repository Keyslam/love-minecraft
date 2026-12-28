local Middleclass = require("lib.middleclass")

---@class RenderQueue
---@overload fun(): RenderQueue
local RenderQueue = Middleclass("RenderQueue")

---@private
function RenderQueue:initialize()
    self.queue = {}
end

function RenderQueue:addMesh(mesh, transform)
    table.insert(self.queue, { mesh = mesh, transform = transform })
end

function RenderQueue:clear()
    self.queue = {}
end

function RenderQueue:getQueue()
    return self.queue
end

return RenderQueue
