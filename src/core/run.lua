---@param statsOverlay StatsOverlay
local function setupRun(statsOverlay)
    -- Taken from: https://love2d.org/wiki/love.run
    function love.run()
        ---@diagnostic disable-next-line: redundant-parameter, undefined-field
        if love.load then love.load(love.arg.parseGameArguments(arg), arg) end

        -- We don't want the first frame's dt to include time taken by love.load.
        if love.timer then love.timer.step() end

        local dt = 0

        -- Main loop time.
        return function()
            -- Process events.
            if love.event then
                love.event.pump()
                for name, a, b, c, d, e, f in love.event.poll() do
                    if name == "quit" then
                        ---@diagnostic disable-next-line: undefined-field
                        if not love.quit or not love.quit() then
                            return a or 0
                        end
                    end
                    ---@diagnostic disable-next-line: undefined-field
                    love.handlers[name](a, b, c, d, e, f)
                end
            end

            -- Update dt, as we'll be passing it to update
            if love.timer then dt = love.timer.step() end

            -- Call update and draw
            statsOverlay:startTimer("update")
            if love.update then love.update(dt) end -- will pass 0 if love.timer is disabled
            statsOverlay:stopTimer("update")

            if love.graphics and love.graphics.isActive() then
                love.graphics.origin()
                love.graphics.clear(love.graphics.getBackgroundColor())

                statsOverlay:startTimer("draw")
                if love.draw then love.draw() end
                statsOverlay:stopTimer("draw")

                statsOverlay:draw()

                love.graphics.present()
            end

            -- if love.timer then love.timer.sleep(0.001) end
        end
    end
end

return setupRun
