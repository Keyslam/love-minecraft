local Middleclass = require("lib.middleclass")

---@class Hud
---@overload fun(): Hud
local Hud = Middleclass("Hud")

function Hud:initialize()
    self.scale = 3
    self.crosshair = love.graphics.newImage("assets/minecraft/gui/sprites/hud/crosshair.png")
end

function Hud:draw()
    love.graphics.push("all")

    local screenWidth, screenHeight = love.graphics.getDimensions()
    local crosshairWidth = self.crosshair:getWidth() * self.scale
    local crosshairHeight = self.crosshair:getHeight() * self.scale

    love.graphics.draw(
        self.crosshair,
        math.floor((screenWidth - crosshairWidth) / 2),
        math.floor((screenHeight - crosshairHeight) / 2),
        0,
        self.scale,
        self.scale
    )

    love.graphics.pop()
end

return Hud
