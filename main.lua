love.graphics.setDefaultFilter("nearest", "nearest")

local Cpml = require("lib.cpml")

local renderQueue = require("src.rendering.render-queue")()
local renderer = require("src.rendering.renderer")(renderQueue)

local cube = require("src.debug.cube")
local cubeTransform = Cpml.mat4()

function love.load()
end

function love.update(dt)
    cubeTransform = Cpml.mat4.from_angle_axis(love.timer.getTime(), Cpml.vec3(1, 1, 0))
end

function love.draw()
    renderQueue:addMesh(cube, cubeTransform)
    renderer:draw()
end

function love.resize()
    renderer:handleResize()
end
