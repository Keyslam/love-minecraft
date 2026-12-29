local Middleclass = require("lib.middleclass")
local Ffi = require("ffi")

---@class Chunk
---@overload fun(position: table): Chunk
local Chunk = Middleclass("Chunk")
Chunk.size = 32

---@private
---@param position table
function Chunk:initialize(position)
    self.position = position
    self.blocks = love.data.newByteData(self.size * self.size * self.size)
    self.pointer = Ffi.cast("uint8_t*", self.blocks:getPointer())

    self.isReleased = false

    self.flags = {
        isEmpty = false,
        isSolid = false,
        hasSolidBottom = false,
    }
end

function Chunk:setBlock(x, y, z, blockIndex)
    local index = self:xyzToIndex(x, y, z)
    self.pointer[index] = blockIndex
end

function Chunk:getBlock(x, y, z)
    local index = self:xyzToIndex(x, y, z)
    return self.pointer[index]
end

function Chunk:getPosition()
    return self.position
end

function Chunk:release()
    self.blocks:release()
    self.blocks = nil
    self.pointer = nil

    self.isReleased = true
end

---@private
function Chunk:xyzToIndex(x, y, z)
    if (x < 0 or x >= self.size or y < 0 or y >= self.size or z < 0 or z >= self.size) then
        error(string.format("Coordinates out of bounds: (%d, %d, %d)", x, y, z))
    end

    return x + (y * self.size) + (z * self.size * self.size)
end

return Chunk
