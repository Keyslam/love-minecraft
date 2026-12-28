local Middleclass = require("lib.middleclass")

local Blocks = require("src.core.blocks")

---@class BlockTextures
---@overload fun(): BlockTextures
local BlockTextures = Middleclass("BlockTextures")

---@private
function BlockTextures:initialize()
    local slices, layers = self:getSlices()

    self.texture = love.graphics.newArrayImage(slices, {
        mipmaps = true,
    })
    self.layers = layers
end

function BlockTextures:getTexture()
    return self.texture
end

function BlockTextures:getLayer(name)
    return self.layers[name] or error(string.format("Block texture '%s' not found", name))
end

---@private
function BlockTextures:getSlices()
    local slices = {}
    local layers = {}

    for _, block in ipairs(Blocks) do
        local textureType = type(block.textures)

        if (textureType == "string") then
            self:addTexture(block.textures, slices, layers)
        elseif (textureType == "table") then
            self:addTexture(block.textures.top, slices, layers)
            self:addTexture(block.textures.side, slices, layers)
            self:addTexture(block.textures.bottom, slices, layers)
        end
    end

    return slices, layers
end

---@private
function BlockTextures:addTexture(name, slices, layers)
    if (layers[name]) then
        return
    end

    table.insert(slices, string.format("assets/minecraft/block/%s.png", name))
    layers[name] = #slices - 1
end

return BlockTextures
