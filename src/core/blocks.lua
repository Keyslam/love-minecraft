---@alias BlockFace "top" | "bottom" | "side"
---@alias Color [number, number, number]

---@class BlockDefinition
---@field index integer
---@field id string
---@field textures string | table<BlockFace, string> | nil
---@field tints table<BlockFace, Color> | nil
---@field opaque boolean | nil

---@type BlockDefinition[]
local Blocks = {
    {
        index = 0,
        id = "air",
        opaque = false,
    },
    {
        index = 1,
        id = "dirt",
        textures = "dirt",
    },
    {
        index = 2,
        id = "grass_block",
        textures = {
            top = "grass_block_top",
            bottom = "dirt",
            side = "grass_block_side",
        },
        tints = {
            top = { 0.65, 1, 0.4 }
        }
    },
    {
        index = 3,
        id = "cobblestone",
        textures = "cobblestone",
    },
    {
        index = 4,
        id = "stone",
        textures = "stone",
    }
}

return Blocks
