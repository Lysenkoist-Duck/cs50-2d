Toolbox = require "Toolbox"

Paddle = Class{}

local INIT_SPD = 75
local MAX_SPD = 250
local RAMP_TIME = 0.6
local ACCEL = (MAX_SPD - INIT_SPD) / RAMP_TIME -- ~291.67

-- Ignore target changes smaller than this many pixels.
local TARGET_JITTER_THRESHOLD = 5

local ai_values = {
    -- Pong Jr.
    [2] = {
        ["reaction"] = {0.5, 0.8},
        ["stop_error"] = {0, 8},
        ["recenters"] = false, -- Whether or not the AI recenters the paddle
        ["aim_error"] = {4, 18}
    },
    -- Mr. Pong
    [3] = {
        ["reaction"] = {0.3, 0.7},
        ["stop_error"] = {0, 6},
        ["recenters"] = true,
        ["aim_error"] = {3, 12}
    },
    -- El Pongo!
    [4] = {
        ["reaction"] = {0.1, 0.3},
        ["stop_error"] = {0, 4},
        ["recenters"] = true,
        ["aim_error"] = {2, 6}
    },
}

function Paddle:init(x, y, width, height, side, ai)
    self.init_y = y

    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.dy = 0 -- Delta Y

    self.side = side

    -- TODO: Make scoring more interesting
    -- TODO: Count up sets too
    self.score = 0

    if ai then
        self.ai = ai
    else
        self.ai = 1
    end

    -- Delay before the AI reacts again
    self.reaction_time = 0
    -- Intention
    self.ai_dir = 0
    -- Timer
    self.timer = 0

    self.aim_offset = 0
    self.was_ball_incoming = false

    -- The target remains fixed between AI decisions.
    self.target_y = y

    -- Remember the target where the AI last stopped.
    self.stopped_target = y

    -- Initialize the stopping tolerance for this paddle.
    self:generate_stop_error()
end

function Paddle:generate_stop_error()
    -- Human-controlled paddles have no AI configuration.
    local range = ai_values[self.ai] and ai_values[self.ai].stop_error

    if range then
        -- Choose an integer tolerance from this AI's configured range.
        self.stop_error = Toolbox.random(range[1], range[2])
    else
        self.stop_error = 0
    end
end

function Paddle:reset(score)
    self.y = self.init_y
    self.dy = 0

    self.ai_dir = 0
    self.reaction_time = 0
    self.timer = 0
    self.aim_offset = 0
    self.was_ball_incoming = false

    -- Reset the target state for the new round.
    self.target_y = self.y
    self.stopped_target = self.y

    if score then
        self.score = score
    else
        self.score = 0
    end

    self:generate_stop_error()
end

function Paddle:move(dir, dt)
    local spd

    if dir == 0 then
        spd = 0
    elseif self.dy == 0 or not ((self.dy > 0) == (dir > 0)) then
        -- Start at initial speed when stopped or changing direction.
        spd = INIT_SPD * dir
    else
        -- Accelerate in the current direction, up to maximum speed.
        spd = math.min(math.abs(self.dy) + ACCEL * dt, MAX_SPD) * dir
    end

    self.dy = spd
end

function Paddle:get_spd_ratio()
    return self.dy / MAX_SPD
end

function Paddle:update(dt)
    local pbp = VIRTUAL_HEIGHT - self.height -- Paddle Bottom Position
    local y = math.max(math.min(self.y + self.dy * dt, pbp), 0)

    if y == 0 or y == pbp then
        self.dy = 0
    end

    self.y = y
end

function Paddle:render()
    love.graphics.rectangle(
        "fill",
        self.x,
        self.y,
        self.width,
        self.height
    )
end

function Paddle:react(ball, dt)
    -- Select this paddle's AI settings.
    local ai_values = ai_values[self.ai]
    local reaction = ai_values["reaction"]
    local recenters = ai_values["recenters"]
    local aim_error_range = ai_values["aim_error"]

    -- Determine whether the ball is moving toward this paddle.
    local horizontal_direction = math.cos(ball.angle)

    local ball_incoming =
        (horizontal_direction < 0 and self.side == "left")
        or (horizontal_direction > 0 and self.side == "right")

    -- Choose one aiming error when the ball starts approaching.
    if ball_incoming and not self.was_ball_incoming then
        local offset = Toolbox.random(
            aim_error_range[1],
            aim_error_range[2]
        )

        -- Randomly aim above or below the predicted position.
        if Toolbox.random(0, 1) == 0 then
            offset = -offset
        end

        self.aim_offset = offset
    elseif not ball_incoming then
        self.aim_offset = 0
    end

    self.was_ball_incoming = ball_incoming

    -- Reconsider the target only when the reaction delay expires.
    self.timer = self.timer + dt

    if self.timer >= self.reaction_time then
        self.timer = 0

        local target

        if ball_incoming then
            -- Find where the ball will reach this paddle horizontally.
            local target_x

            if self.side == "left" then
                target_x = self.x + self.width + ball.width / 2
            else
                target_x = self.x - ball.width / 2
            end

            -- Predict the ball's vertical center at interception.
            local predicted_y = ball:predict(target_x)

            if predicted_y ~= nil then
                target = Toolbox.clamp(
                    predicted_y + self.aim_offset - self.height / 2,
                    0,
                    VIRTUAL_HEIGHT - self.height
                )
            else
                target = self.y
            end

        elseif recenters then
            -- Return to the center while the ball moves away.
            target = (VIRTUAL_HEIGHT - self.height) / 2
        else
            target = self.y
        end

        -- Commit to this target until the next decision.
        -- Ignore tiny target changes to prevent unnecessary repositioning.
        if math.abs(target - self.target_y) > TARGET_JITTER_THRESHOLD then
            self.target_y = target
        end

        -- Use the committed target, even when the new prediction barely changed.
        target = self.target_y

        local target_distance = math.abs(target - self.y)

        if self.ai_dir == 0 then
            -- Only leave a stopped position when the target has moved
            -- enough, and the paddle is no longer close enough to it.
            local target_shift = math.abs(target - self.stopped_target)

            if target_shift <= self.stop_error
                or target_distance <= self.stop_error then

                -- Stay stopped and schedule the next evaluation.
                self.reaction_time = Toolbox.random(reaction[1], reaction[2])
            else
                -- Begin moving toward the newly selected target.
                if self.y > target then
                    self.ai_dir = -1
                elseif self.y < target then
                    self.ai_dir = 1
                end

                self.reaction_time = Toolbox.random(reaction[1], reaction[2])
            end

        elseif target_distance <= self.stop_error then
            -- The new target is already close enough: stop.
            self.ai_dir = 0
            self.stopped_target = target
            self:generate_stop_error()

            self.reaction_time = Toolbox.random(reaction[1], reaction[2])

        else
            -- Update direction only at this decision point.
            if self.y > target then
                self.ai_dir = -1
            elseif self.y < target then
                self.ai_dir = 1
            end

            self.reaction_time = Toolbox.random(reaction[1], reaction[2])
        end
    end

    -- Continue physical movement between decision points.
    self:move(self.ai_dir, dt)

    -- Check stopping every frame, independently of reaction timing.
    if self.ai_dir ~= 0 then
        local target_distance = math.abs(self.target_y - self.y)

        -- Predict the next position using the current velocity.
        local next_y = self.y + self.dy * dt

        -- Detect whether the next movement step would cross the target.
        local crosses_target =
            (self.y - self.target_y) * (next_y - self.target_y) <= 0

        if target_distance <= self.stop_error or crosses_target then
            -- Stop this movement before it can overshoot repeatedly.
            self.ai_dir = 0
            self.stopped_target = self.target_y

            -- Generate the tolerance for the next movement.
            self:generate_stop_error()

            -- Begin a fresh reaction interval after stopping.
            self.timer = 0
            self.reaction_time = Toolbox.random(reaction[1], reaction[2])

            self:move(0, dt)
        end
    end
end
