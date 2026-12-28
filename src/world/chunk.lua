local Middleclass = require("lib.middleclass")
local Ffi = require("ffi")

---@class Chunk
---@overload fun(): Chunk
local Chunk = Middleclass("Chunk")

function Chunk:initialize()
    self.size = 32
    self.blocks = love.data.newByteData(self.size * self.size * self.size)
    self.pointer = Ffi.cast("uint8_t*", self.blocks:getPointer())
end

function Chunk:setBlock(x, y, z, blockIndex)
    local index = self:xyzToIndex(x, y, z)
    self.pointer[index] = blockIndex
end

function Chunk:getBlock(x, y, z)
    local index = self:xyzToIndex(x, y, z)
    return self.pointer[index]
end

function Chunk:xyzToIndex(x, y, z)
    return x + (y * self.size) + (z * self.size * self.size)
end

return Chunk
