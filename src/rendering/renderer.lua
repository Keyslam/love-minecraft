local Middleclass = require("lib.middleclass")
local Cpml = require("lib.cpml")

---@class Renderer
---@overload fun(renderQueue: RenderQueue, camera: Camera): Renderer
local Renderer = Middleclass("Renderer")

---@private
---@param renderQueue RenderQueue
---@param camera Camera
function Renderer:initialize(renderQueue, camera)
    self.renderQueue = renderQueue
    self.camera = camera

    self.target = self:createTarget()
    self.shader = love.graphics.newShader("assets/shader.glsl")

    self.projectionMatrix = self:createProjectionMatrix()

    self.skycolor = { 0.5, 0.7, 1 }
    self.wireframe = false
end

function Renderer:draw(loadRadius)
    love.graphics.push("all")

    love.graphics.setCanvas(self.target)
    love.graphics.clear(self.skycolor[1], self.skycolor[2], self.skycolor[3], 1, true)
    love.graphics.setShader(self.shader)
    love.graphics.setDepthMode("lequal", true)
    love.graphics.setMeshCullMode("back")
    love.graphics.setWireframe(self.wireframe)

    self.shader:send("projection", "column", self.projectionMatrix)
    self.shader:send("view", "column", self.camera:getViewMatrix())

    local position = self.camera.position
    self.shader:send("cameraPosition", { position.x, position.y, position.z })
    self.shader:send("fogColor", self.skycolor)

    local fogEnd = (loadRadius - 2.5) * 32
    local fogStart = fogEnd * 0.6

    self.shader:send("fogStart", fogStart)
    self.shader:send("fogEnd", fogEnd)

    local queue = self.renderQueue:getQueue()
    for _, command in ipairs(queue) do
        self.shader:send("model", "column", command.transform)
        love.graphics.draw(command.mesh)
    end
    self.renderQueue:clear()

    love.graphics.pop()

    love.graphics.draw(self.target.color, 0, 0, 0, 1, -1, 0, self.target.color:getHeight())
end

function Renderer:handleResize()
    self.target.color:release()
    self.target.depthstencil:release()

    self.target = self:createTarget()
    self.projectionMatrix = self:createProjectionMatrix()
end

function Renderer:toggleWireframe()
    self.wireframe = not self.wireframe
end

function Renderer:getFrustum()
    local view = self.camera:getViewMatrix()
    local viewProjection = Cpml.mat4.mul(Cpml.mat4(), self.projectionMatrix, view)

    return viewProjection:to_frustum()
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

---@private
function Renderer:createProjectionMatrix()
    local width, height = love.graphics.getDimensions()

    local aspectRatio = width / height
    local fov = 70
    local near = 0.1
    local far = 1000

    return Cpml.mat4.from_perspective(fov, aspectRatio, near, far)
end

return Renderer
