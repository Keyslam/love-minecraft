love.graphics.setDefaultFilter("nearest", "nearest")

local statsOverlay = require("src.debug.stats-overlay")()
require("src.core.run")(statsOverlay)

local Cpml = require("lib.cpml")

local renderQueue = require("src.rendering.render-queue")()
local camera = require("src.rendering.camera")()
local renderer = require("src.rendering.renderer")(renderQueue, camera)
local blockTextures = require("src.rendering.block-textures")()
local blockRegistry = require("src.core.block-registry")(blockTextures)

local chunk = require("src.world.chunk")()
local chunkToMesh = require("src.rendering.chunk-to-mesh")

local chunkMesh = nil
local chunkTransform = Cpml.mat4()

local hud = require("src.rendering.hud")()

local capturingMouse = true

function love.load()
    love.mouse.setRelativeMode(capturingMouse)

    for x = 0, chunk.size - 1 do
        for y = 0, chunk.size - 1 do
            for z = 0, chunk.size - 1 do
                if ((x >= 12 and x <= 19) and (z >= 12 and z <= 19)) then
                    goto continue
                end

                if (y == 0) then
                    chunk:setBlock(x, y, z, blockRegistry:getById("cobblestone").index)
                elseif (y == 1) then
                    chunk:setBlock(x, y, z, blockRegistry:getById("dirt").index)
                elseif (y == 2) then
                    chunk:setBlock(x, y, z, blockRegistry:getById("grass_block").index)
                end

                ::continue::
            end
        end
    end

    local vertices, indices = chunkToMesh(chunk, blockRegistry)
    chunkMesh = love.graphics.newMesh({
        { "VertexPosition", "float", 3 },
        { "VertexTexCoord", "float", 3 },
        { "VertexColor",    "byte",  4 },
    }, vertices, "triangles")
    chunkMesh:setVertexMap(indices)
    chunkMesh:setTexture(blockTextures:getTexture())
end

function love.update(dt)
    camera:update(dt)
end

function love.draw()
    renderQueue:addMesh(chunkMesh, chunkTransform)

    renderer:draw()
    hud:draw()
end

function love.resize()
    renderer:handleResize()
end

function love.mousemoved(x, y, dx, dy)
    if (capturingMouse) then
        camera:updateLook(dx, dy)
    end
end

function love.keypressed(key)
    if (key == "escape") then
        capturingMouse = not capturingMouse
        love.mouse.setRelativeMode(capturingMouse)
    end

    if (key == "f1") then
        renderer:toggleWireframe()
    end

    if (key == "f3") then
        statsOverlay:toggleVisible()
    end

    if (key == "f11") then
        love.window.setFullscreen(not love.window.getFullscreen())
    end
end
