love.graphics.setDefaultFilter("nearest", "nearest")

local statsOverlay = require("src.debug.stats-overlay")()
require("src.core.run")(statsOverlay)

local Cpml = require("lib.cpml")

local renderQueue = require("src.rendering.render-queue")()
local camera = require("src.rendering.camera")()
local renderer = require("src.rendering.renderer")(renderQueue, camera)
local blockTextures = require("src.rendering.block-textures")()
local blockRegistry = require("src.core.block-registry")(blockTextures)

local world = require("src.world.world")(blockRegistry)
local worldRenderer = require("src.rendering.world-renderer")(world, renderQueue, blockRegistry, blockTextures)

local hud = require("src.rendering.hud")()

local capturingMouse = true

function love.load()
    love.mouse.setRelativeMode(capturingMouse)

    for x = -10, 10 do
        for y = 0, 10 do
            for z = -10, 10 do
                world:generate(Cpml.vec3(x, y, z))
            end
        end
    end
end

function love.update(dt)
    camera:update(dt)
end

function love.draw()
    worldRenderer:draw(renderer:getFrustum())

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
