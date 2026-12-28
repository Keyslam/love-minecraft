love.graphics.setDefaultFilter("nearest", "nearest")

require("src.core.run")

local Cpml = require("lib.cpml")

local renderQueue = require("src.rendering.render-queue")()
local camera = require("src.rendering.camera")()
local renderer = require("src.rendering.renderer")(renderQueue, camera)

local cube = require("src.debug.cube")
local cubeTransform = Cpml.mat4()

local capturingMouse = true

function love.load()
    love.mouse.setRelativeMode(capturingMouse)
end

function love.update(dt)
    cubeTransform = Cpml.mat4.from_angle_axis(love.timer.getTime(), Cpml.vec3(1, 1, 0))
    camera:update(dt)
end

function love.draw()
    renderQueue:addMesh(cube, cubeTransform)
    renderer:draw()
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
end
