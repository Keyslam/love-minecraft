local Middleclass = require("lib.middleclass")
local Cpml = require("lib.cpml")

---@class Camera
---@overload fun(): Camera
local Camera = Middleclass("Camera")

function Camera:initialize()
    self.position = Cpml.vec3(16, 100, 36)
    self.yaw = 0
    self.pitch = 0

    self.normalMoveSpeed = 200
    self.fastMoveSpeed = self.normalMoveSpeed * 5
    self.lookSensitivity = 0.002
end

function Camera:update(dt)
    self:updateMove(dt)
end

---@private
function Camera:updateMove(dt)
    local forward = self:getHorizontalForward()
    local right = self:getRight()

    local move = Cpml.vec3(0, 0, 0)


    if love.keyboard.isDown("w") then
        move = move + forward
    end
    if love.keyboard.isDown("s") then
        move = move - forward
    end
    if love.keyboard.isDown("a") then
        move = move - right
    end
    if love.keyboard.isDown("d") then
        move = move + right
    end

    if love.keyboard.isDown("space") then
        move = move + Cpml.vec3(0, 1, 0)
    end
    if love.keyboard.isDown("lshift") then
        move = move + Cpml.vec3(0, -1, 0)
    end

    if move:len() > 0 then
        move = move:normalize()
    end

    local speed = love.keyboard.isDown("lctrl") and self.fastMoveSpeed or self.normalMoveSpeed
    self.position = self.position + move * speed * dt
end

function Camera:updateLook(dx, dy)
    self.yaw = self.yaw + dx * self.lookSensitivity

    local limit = math.rad(89)
    self.pitch = math.max(math.min(self.pitch - dy * self.lookSensitivity, limit), -limit)
end

function Camera:getViewMatrix()
    local forward = self:getForward()
    local target = self.position + forward

    return Cpml.mat4.look_at(Cpml.mat4(), self.position, target, Cpml.vec3(0, 1, 0))
end

---@private
function Camera:getForward()
    return Cpml.vec3(
        math.cos(self.pitch) * math.sin(self.yaw),
        math.sin(self.pitch),
        -(math.cos(self.pitch) * math.cos(self.yaw))
    )
end

---@private
function Camera:getHorizontalForward()
    return Cpml.vec3(
        math.sin(self.yaw),
        0,
        -math.cos(self.yaw)
    )
end

---@private
function Camera:getRight()
    return Cpml.vec3(
        math.sin(self.yaw + math.pi / 2),
        0,
        -math.cos(self.yaw + math.pi / 2)
    )
end

return Camera
