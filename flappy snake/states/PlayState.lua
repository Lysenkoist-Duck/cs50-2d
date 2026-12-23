PlayState = Class{__includes = BaseState}

PlayState["name"] = "play"

function PlayState:init()
    self.snake = Snake()
    self.pipes = {}
    self.timer = 0      -- Counter
    self.spawn_time = 0 -- Ensures the 1st pipe spawns instantly
    self.last_spawn_time = 0

    -- Starts keeping track of the player's score
    self.score = 0

    -- Last recorded y for balancing out the next gap's height
    self.last_y = -PIPE_HEIGHT + Toolbox.random(20, 100)
end

-- Helper function for the update function
function PlayState:die()
    gSounds["hurt"]()
    gSounds["boom"]()

    gStateMachine:change(
        "score",
        {
            score = self.score,
            pipes = self.pipes,
            snake = self.snake
        }
    )
end

-- TODO: Make it so pipes spawn like this: few -> more -> few -> even more/for more time/closer/tighter and so on
-- TODO: Make pipes move up & down, perhaps abruptly with a sound cue or even based on a certain part of the music

function PlayState:update(dt)
    self.timer = self.timer + dt

    -- Timely spawns pairs of pipes
    if self.timer > self.spawn_time then
        self.timer = 0
        self.spawn_time = Toolbox.random(1, 2.6, 1)

        -- Allows for farther away pipes to have more distanced gaps
        local y = Toolbox.symmetric_random(GAP_Y_JITTER) * ((self.last_spawn_time + 1) / 2)

        y = Toolbox.clamp(
            -- TODO: Make the randomness from gap placement be influenced by the distance
            self.last_y + y, -- New gap placed somewhat close of where the previous one was
            
            -- Points in which the tips of the pipe are still visible
            -PIPE_HEIGHT + 14, -- The highest point
            VIRTUAL_HEIGHT - GAP_MAX - PIPE_HEIGHT - 55 -- The lowest point
        )
        self.last_y = y
        table.insert(self.pipes, PipePair(y))
    end

    -- Scoring, only once per pair of pipes
    for k, pipe in pairs(self.pipes) do
        if not pipe.scored then
            if pipe.x + PIPE_WIDTH < self.snake.x then
                self.score = self.score + 1
                pipe.scored = true
                gSounds["score"]()
            end
        end

        -- Update positions of each pair of pipes
        pipe:update(dt)
    end

    -- Remove past pipes
    for k, pipe in pairs(self.pipes) do
        if pipe.remove then
            table.remove(self.pipes, k)
        end
    end

    -- Handles the effect of gravity & jumps onto the snake
    self.snake:update(dt)

    -- Pipe collision check
    for k, pipe in pairs(self.pipes) do
        for l, p in pairs(pipe.pipes) do
            if self.snake:collides(p) then
                self:die()
                return
            end
        end
    end

    -- Ground collision check
    if self.snake.y > VIRTUAL_HEIGHT - 54 then -- My ground is 43 pixels tall
        self:die()
    end

    -- TODO: Replace for occasional top barrier
    -- Skybox collision check
    if self.snake.y < -40 then
        self:die()
    end

    -- Update last spawn time to adjust the next gap's y
    self.last_spawn_time = self.spawn_time
end

function PlayState:render()
    for k, pipe in pairs(self.pipes) do
        pipe:render()
    end

    love.graphics.setFont(md_flappy_font)
    love.graphics.print(
        "Score: " .. tostring(self.score),
        8,
        8
    )

    self.snake:render()

    -- Render pause overlay
    if paused then
        love.graphics.setFont(lg_flappy_font)
        love.graphics.printf("PAUSED", 0, VIRTUAL_HEIGHT / 2, VIRTUAL_WIDTH, "center")
    end
end

function PlayState:exit()
    scrolling = false -- Freezes the game once the snake dies
end
