Collections = require "Collections"

Ball = Class{} -- Class({}) in reality

local MAX_BOUNCE_ANGLE_DEG = 60
local MAX_PADDLE_INFLUENCE_DEG = 20
local INITIAL_ANGLE_RANGE_DEG = 30

function Ball:init()
    -- TODO: Allow for the ball to expand/shrink and teleport (with a delay so players can react)
    self.initial_spd = 100

    self:reset()
end

function Ball:collides(paddles)
    -- TODO: Only check the relevant paddle based on which side the ball is
    -- Checks for collisions with the paddles

    for _, paddle in ipairs(paddles) do
        -- Checks for gaps on the x-axis
        local x_gap = self.x >= paddle.x + paddle.width or paddle.x >= self.x + self.width
        -- Checks for gaps on the y-axis
        local y_gap = self.y >= paddle.y + paddle.height or paddle.y >= self.y + self.height
    
        -- if neither is true, they're colliding
        if not x_gap and not y_gap then
            self:bounce(paddle)
            break
        end
    end

    -- Check collisions with the top and bottom walls.
    if self.y <= 0 then
        self:bounce({side = "up"})
    elseif self.y >= VIRTUAL_HEIGHT - self.height then
        self:bounce({side = "down"})
    end
end

function Ball:bounce(paddle)
    local side = paddle.side

    local vertical = Collections.Set{"up", "down"}
    local horizontal = Collections.Set{"left", "right"}

    if vertical[side] then
        -- Bounce off top & bottom walls
        audios["tum"]()

        if side == "up" then
            self.y = 0
            self.angle = -self.angle
        elseif side == "down" then
            self.y = VIRTUAL_HEIGHT - self.height
            self.angle = -self.angle
        end
    elseif horizontal[side] then
        -- Bounce off left & right paddles
        audios["pum"]()

        -- Increase the ball's total speed by 5%.
        self.speed = self.speed * 1.05

        -- Recover the ball's current signed tilt, regardless of
        -- whether it is travelling left or right.
        local incoming_tilt = math.asin(math.sin(self.angle))

        -- Moving down adds downward tilt; moving up adds upward tilt.
        local paddle_adjustment = math.rad(
            paddle:get_spd_ratio() * MAX_PADDLE_INFLUENCE_DEG
        )

        local outgoing_tilt = incoming_tilt + paddle_adjustment

        -- Limit the outgoing tilt relative to horizontal.
        local max_angle = math.rad(MAX_BOUNCE_ANGLE_DEG)
        outgoing_tilt = math.max(
            -max_angle,
            math.min(max_angle, outgoing_tilt)
        )

        -- Reverse horizontal direction and place the ball outside
        -- the paddle so it doesn't immediately collide again.
        if side == "left" then
            self.x = paddle.x + paddle.width
            self.angle = outgoing_tilt
        elseif side == "right" then
            self.x = paddle.x - self.width
            self.angle = math.pi - outgoing_tilt
        end
    end
end

function Ball:reset()
    -- Ball's Position
    self.x = VIRTUAL_WIDTH / 2 - 2
    self.y = VIRTUAL_HEIGHT / 2 - 2

    -- Ball's Dimensions
    self.width = 4
    self.height = 4

    -- Ball's total speed and initial direction
    self.speed = self.initial_spd
    self.angle = math.rad(
        math.random(
        -INITIAL_ANGLE_RANGE_DEG,
        INITIAL_ANGLE_RANGE_DEG
        )
    )

    self.colour = {1, 1, 1, 1}
end

function Ball:update(dt)
    -- Calculate horizontal and vertical velocity from speed and angle.
    local dx = self.speed * math.cos(self.angle)
    local dy = self.speed * math.sin(self.angle)

    -- Update position using velocity and elapsed time.
    self.x = self.x + dx * dt
    self.y = self.y + dy * dt
end

function Ball:render()
    -- Update the ball's colour based on its speed horizontal speed
    self:update_colour()

    love.graphics.setColor(
        self.colour[1],
        self.colour[2],
        self.colour[3],
        self.colour[4]
    )

    love.graphics.rectangle(
        "fill",
        self.x,
        self.y,
        self.width,
        self.height
    )

    love.graphics.setColor(1, 1, 1, 1)
end

function Ball:predict(target_x)
    -- Use the ball's center for trajectory calculations.
    local center_x = self.x + self.width / 2
    local center_y = self.y + self.height / 2

    -- Convert speed and angle into horizontal and vertical velocities.
    local dx = self.speed * math.cos(self.angle)
    local dy = self.speed * math.sin(self.angle)

    -- A nearly vertical trajectory may never reach the target X.
    if math.abs(dx) < 0.000001 then
        return nil
    end

    -- Calculate how many seconds the ball needs to reach target_x.
    local time_to_x = (target_x - center_x) / dx

    -- A negative time means the target is behind the ball.
    if time_to_x < 0 then
        return nil
    end

    -- The ball's center cannot move beyond these vertical boundaries.
    local min_y = self.height / 2
    local max_y = VIRTUAL_HEIGHT - self.height / 2
    local span = max_y - min_y

    -- Avoid division/modulo problems if the playfield is too small.
    if span <= 0 then
        return min_y
    end

    -- Imagine the ball continuing in a straight line through the walls.
    local unfolded_y = center_y - min_y + dy * time_to_x

    -- Fold that imaginary trajectory back into the playfield.
    -- One complete cycle represents two wall-to-wall traversals.
    local reflected_y = unfolded_y % (2 * span)

    if reflected_y > span then
        reflected_y = (2 * span) - reflected_y
    end

    -- Return the predicted vertical CENTER of the ball.
    return min_y + reflected_y
end

function Ball:update_colour()
    -- Update the ball's colour based on its total speed
    local factor = 102 -- 255 / 2.5
    local spd_diff = math.abs(self.speed - self.initial_spd)

    -- 255/255 - speed increase since start / (255/2.5)
    self.colour[2] = 1 - (spd_diff / factor)
    self.colour[3] = 1 - (spd_diff / factor)
end
