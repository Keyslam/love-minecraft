local Middleclass = require("lib.middleclass")

local Blocks = require("src.core.blocks")

local NO_TINT = { 1, 1, 1 }

---@class Face
---@field layer integer
---@field tint Color

---@class Block
---@field index integer
---@field id string
---@field faces table<BlockFace, Face>
---@field opaque boolean

---@class BlockRegistry
---@overload fun(blockTextures: BlockTextures): BlockRegistry
local BlockRegistry = Middleclass("BlockRegistry")

---@private
---@param blockTextures BlockTextures
function BlockRegistry:initialize(blockTextures)
    self.blocksByIndex = {}
    self.blocksById = {}
    self.opaqueByIndex = {}

    for _, definition in ipairs(Blocks) do
        self:register(definition, blockTextures)
    end
end

---@return Block
function BlockRegistry:getByIndex(index)
    return self.blocksByIndex[index] or error(string.format("Block with index %d not found", index))
end

---@return Block
function BlockRegistry:getById(id)
    return self.blocksById[id] or error(string.format("Block with id '%s' not found", id))
end


---@private
function BlockRegistry:register(definition, blockTextures)
    local index, id = definition.index, definition.id

    if self.blocksById[id] then
        error(string.format("Duplicate id '%s'", id))
    end

    if self.blocksByIndex[index] then
        error(string.format("Duplicate index '%s'", self.blocksByIndex[index].id))
    end

    local block = {
        index = index,
        id = id,
        faces = self:createFaces(definition, blockTextures),
        opaque = definition.opaque ~= false,
    }

    self.blocksByIndex[index] = block
    self.blocksById[id] = block
    self.opaqueByIndex[index] = block.opaque
end

---@private
function BlockRegistry:createFaces(definition, blockTextures)
    local faces = {}

    if not definition.textures then
        return faces
    end

    self:createFace(faces, "top", definition, blockTextures)
    self:createFace(faces, "bottom", definition, blockTextures)
    self:createFace(faces, "side", definition, blockTextures)

    return faces
end

---@private
function BlockRegistry:createFace(faces, face, definition, blockTextures)
    local textures = definition.textures
    local texture = type(textures) == "table" and textures[face] or textures

    faces[face] = {
        layer = blockTextures:getLayer(texture),
        tint = definition.tints and definition.tints[face] or NO_TINT,
    }
end
return BlockRegistry
