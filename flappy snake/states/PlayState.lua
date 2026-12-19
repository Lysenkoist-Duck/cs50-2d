PlayState = Class{__includes = BaseState}

-- Inverted scroll, aka the speed at which the pipe goes right to left
PIPE_SPEED = 60

-- Global pipe dimensions
PIPE_HEIGHT = 144
PIPE_WIDTH = 41

SNAKE_WIDTH = 28
SNAKE_HEIGHT = 18

function PlayState:init()
    self.snake = Snake()
    self.pipes = {}
    self.timer = 0

    -- Starts keeping track of the player's score
    self.score = 0

    self.last_y = -PIPE_HEIGHT + math.random(80) + 20
end

-- TODO: Make it so pipes spawn like this: few -> more -> few -> even more/for more time/closer/tighter and so on
-- TODO: Make pipes move up & down, perhaps abruptly with a sound cue or even based on a certain part of the music

function PlayState:update(dt)
    self.timer = self.timer + dt

    if self.timer > 2 then
        local y = math.max(
            -PIPE_HEIGHT + 10,
            math.min(
                self.last_y + math.random(-20, 20),
                VIRTUAL_HEIGHT - 90 - PIPE_HEIGHT
            )
        )
        self.last_y = y
        table.insert(self.pipes, PipePair(y))
        self.timer = 0
    end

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

    for k, pipe in pairs(self.pipes) do
        if pipe.remove then
            table.remove(self.pipes, k)
        end
    end

    self.snake:update(dt)

    -- Pipe collision check
    for k, pipe in pairs(self.pipes) do
        for l, p in pairs(pipe.pipes) do
            if self.snake:collides(p) then
                gStateMachine:change(
                    "score",
                    {
                        score = self.score
                    }
                )
                gSounds["hurt"]()
                gSounds["boom"]()
                return
            end
        end
    end

    -- Ground collision check
    if self.snake.y > VIRTUAL_HEIGHT - 42 then -- My ground is 43 pixels tall
        gStateMachine:change(
            "score",
            {
                score = self.score
            }
        )
        gSounds["hurt"]()
        gSounds["boom"]()
    end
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
end
