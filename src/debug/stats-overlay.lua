local Middleclass = require("lib.middleclass")

---@class StatsOverlay
---@overload fun(): StatsOverlay
local StatsOverlay = Middleclass("StatsOverlay")

---@private
function StatsOverlay:initialize()
    self.font = love.graphics.newFont("assets/minecraft/font/default.ttf", 24)

    self.panelWidth = 240
    self.margin = 12
    self.padding = 12
    self.rowHeight = self.font:getHeight() * 1.25

    self.timers = {
        update = { startedAt = 0, total = 0, count = 0, average = 0 },
        draw = { startedAt = 0, total = 0, count = 0, average = 0 },
    }

    self.lastRefresh = love.timer.getTime()

    self.visible = true
end

---@param name "update" | "draw"
function StatsOverlay:startTimer(name)
    self.timers[name].startedAt = love.timer.getTime()
end

---@param name "update" | "draw"
function StatsOverlay:stopTimer(name)
    local timer = self.timers[name]

    timer.total = timer.total + (love.timer.getTime() - timer.startedAt)
    timer.count = timer.count + 1
end

function StatsOverlay:draw()
    self:refreshTimers()

    if not self.visible then
        return
    end

    local drawCalls = love.graphics.getStats().drawcalls
    local memory = collectgarbage("count") / 1024

    local rows = {
        { "FPS",        ("%d"):format(love.timer.getFPS()),                    { 0.3, 1, 0.3 } },
        { "Update",     ("%.3f ms"):format(self.timers.update.average * 1000), { 0.3, 1, 1 } },
        { "Draw",       ("%.3f ms"):format(self.timers.draw.average * 1000),   { 1, 0.6, 0 } },
        { "Draw calls", ("%d"):format(drawCalls),                              { 1, 1, 0.3 } },
        { "Memory",     ("%.3f MB"):format(memory),                            { 1, 0.3, 1 } },
    }

    love.graphics.push("all")
    love.graphics.setFont(self.font)

    love.graphics.setColor(0, 0, 0, 0.75)
    love.graphics.rectangle("fill", self.margin, self.margin, self.panelWidth, #rows * self.rowHeight + self.padding * 2)

    for i, row in ipairs(rows) do
        local label, value, color = row[1], row[2], row[3]
        local y = self.margin + self.padding + (i - 1) * self.rowHeight

        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print(label, self.margin + self.padding, y)

        love.graphics.setColor(color)
        love.graphics.print(value, self.margin + self.panelWidth - self.padding - self.font:getWidth(value), y)
    end

    love.graphics.pop()
end

function StatsOverlay:toggleVisible()
    self.visible = not self.visible
end

---@private
function StatsOverlay:refreshTimers()
    local now = love.timer.getTime()
    if now - self.lastRefresh < 0.25 then
        return
    end
    self.lastRefresh = now

    for _, timer in pairs(self.timers) do
        if timer.count > 0 then
            timer.average = timer.total / timer.count
            timer.total = 0
            timer.count = 0
        end
    end
end

return StatsOverlay
