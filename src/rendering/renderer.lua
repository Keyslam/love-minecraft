local Middleclass = require("lib.middleclass")

---@class Renderer
---@overload fun(): Renderer
local Renderer = Middleclass("Renderer")

---@private
function Renderer:initialize()
    self.target = self:createTarget()
    self.shader = love.graphics.newShader("assets/shader.glsl")
end

function Renderer:draw()
    love.graphics.push("all")

    love.graphics.setCanvas(self.target)
    love.graphics.clear(0, 0, 0, 0, true)
    love.graphics.setShader(self.shader)

    love.graphics.setColor(1, 0, 0, 1)
    love.graphics.circle("fill", 800, 450, 100)

    love.graphics.pop()

    love.graphics.draw(self.target.color, 0, 0)
end

function Renderer:handleResize()
    self.target.color:release()
    self.target.depthstencil:release()

    self.target = self:createTarget()
end

---@private
function Renderer:createTarget()
    local width, height = love.graphics.getDimensions()

    local color = love.graphics.newCanvas(width, height, { format = "rgba8" })
    local depth = love.graphics.newCanvas(width, height, { format = "depth24" })

    return {
        color,
        color = color,
        depthstencil = depth,
    }
end

return Renderer
