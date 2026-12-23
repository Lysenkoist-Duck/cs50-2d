ScoreState = Class{__includes = BaseState}

ScoreState["name"] = "score"

function ScoreState:enter(params)
    --[[
        Receives the score, pipes and snake from the PlayState

        The score is displayed

        The pipes and sneaks are rendered in place
    ]]
    self.score = params.score
    
    self.pipes = params.pipes
    self.snake = params.snake
end

function ScoreState:update(dt)
    if love.keyboard.wasPressed('enter') or love.keyboard.wasPressed('return') then
        gStateMachine:change("start") -- Cleaner design in my book
    end
end

function ScoreState:render()
    for k, pipe in pairs(self.pipes) do
        pipe:render()
    end

    self.snake:render()

    love.graphics.setFont(md_flappy_font)
    love.graphics.printf(
        "GAME OVER",
        0,
        64,
        VIRTUAL_WIDTH,
        "center"
    )

    love.graphics.setFont(sm_font)
    love.graphics.printf(
        "Score: " .. tostring(self.score),
        0,
        100,
        VIRTUAL_WIDTH,
        "center"
    )

    love.graphics.printf(
        "Press ENTER to play again",
        0,
        160,
        VIRTUAL_WIDTH,
        "center"
    )
end
