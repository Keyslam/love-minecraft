local renderer = require("src.rendering.renderer")()

function love.load()
end

function love.update(dt)
end

function love.draw()
    renderer:draw()
end

function love.resize()
    renderer:handleResize()
end
