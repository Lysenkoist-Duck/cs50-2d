CountdownState = Class{__includes = BaseState}

COUNTDOWN_TIME = 0.69

CountdownState["name"] = "countdown"

function CountdownState:init()
    self.count = 3
    self.timer = 0
end

function CountdownState:update(dt)
    -- TODO: Add ability to skip the countdown by pressing a jump button 
    self.timer = self.timer + dt

    if self.timer > COUNTDOWN_TIME then
        self.timer = self.timer % COUNTDOWN_TIME -- Carries on the remainder instead of resetting, so it's more accurate
        self.count = self.count - 1

        if self.count == 0 then
            gStateMachine:change("play")
        end
    end
end

function CountdownState:render()
    love.graphics.setFont(xlg_flappy_font)
    love.graphics.printf(
        tostring(self.count),
        0,
        120,
        VIRTUAL_WIDTH,
        "center"
    )
end
