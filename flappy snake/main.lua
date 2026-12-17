WINDOW_WIDTH = 1280
WINDOW_HEIGHT = 720

-- TODO Improve logic to ensure the game window and the window window are always on par
VIRTUAL_WIDTH = 480
VIRTUAL_HEIGHT = 270

package.path = package.path .. ";" .. os.getenv("HOME") .. "/Projects/cs50 2d/lua-libs/?.lua"

push = require "push"
Class = require "class"

Fonts = require "Fonts"
Debug = require "Debug"

require "Snake"
require "Pipe"
require "PipePair"

-- Import all state machine code
-- require 'StateMachine'
-- require 'states.BaseState'
-- require 'states.PlayState'
-- require 'states.TitleScreenState'

local scroll_counters = {
    ["background"] = 0,
    ["nature"] = 0,
    ["ground"] = 0
}

local SCROLL_SPEEDS = {
    ["background"] = 30,
    ["nature"] = 50, -- Similar to ground, since it's supposedly quite close to it
    ["ground"] = 60,
}

-- Table for storing the pairs of pipes
local pipes = {}

-- Pipe spawn timer
local spawn_timer = 0

-- Keep track of the last vertical position to avoid the game from being unbeatable
local last_y = -PIPE_HEIGHT + math.random(80) + 20

local scrolling = true


function love.load()
    -- Setting the title
    love.window.setTitle("Flappy Snake")

    -- Setting the filter
    love.graphics.setDefaultFilter("nearest", "nearest")

    -- Adding an epoch-based seed
    love.math.setRandomSeed(os.time())

    -- Loading Fonts
    small_font = Fonts.newFont("font.ttf", 8)
    large_font = Fonts.newFont("font.ttf", 16)

    -- Loading Images
    background = love.graphics.newImage("imgs/background.png")
    ground = love.graphics.newImage("imgs/ground.png")
    nature = love.graphics.newImage("imgs/nature.png")

    -- Setting the looping point for creating the parallax effect
    LOOPING_POINT = background:getWidth()

    -- Loading up the Snake
    snake = Snake()

    -- Loading Sprites
    sprites = {}

    -- Loading Sounds
    sounds = {}

    -- Settings
    show_fps = false
    fullscreen = true

    -- Setting the Window and Screen sizes
    love.window.setMode(WINDOW_WIDTH, WINDOW_HEIGHT, {
        resizable = true,
        vsync = true, -- Avoids screen tearing
        fullscreen = fullscreen
    })
    push.setupScreen(
        VIRTUAL_WIDTH,
        VIRTUAL_HEIGHT,
        {
            upscale = "normal"
        }
    )

    game_state = "start"

    love.keyboard.keysPressed = {}
end

-- Ensures resizing the window is done correctly
function love.resize(w, h)
    push.resize(w, h)
end

function love.keypressed(key)
    -- Add key to keysPressed table
    love.keyboard.keysPressed[key] = true

    if key == 'escape' then
        love.event.quit()
    elseif key == 'enter' then
        -- Start Game
    elseif key == 'k' then
        if show_fps then
            show_fps = false
        else
            show_fps = true
        end
    elseif key == 'f4' then
        if fullscreen then
            fullscreen = false
        else
            fullscreen = true
        end

        love.window.setMode(WINDOW_WIDTH, WINDOW_HEIGHT, {
            resizable = true,
            vsync = true, -- Avoids screen tearing
            fullscreen = fullscreen
        })
        push.setupScreen(
            VIRTUAL_WIDTH,
            VIRTUAL_HEIGHT,
            {
                upscale = "normal"
            }
        )
    end
end

function love.keyboard.wasPressed(key)
    if love.keyboard.keysPressed[key] then
        return true
    else
        return false
    end
end

function love.update(dt)
    -- Update game elements

    if scrolling then
        -- Scroll bg elements across the screen at different speeds

        scroll_counters["background"] = (scroll_counters["background"] + SCROLL_SPEEDS["background"] * dt) % LOOPING_POINT

        scroll_counters["nature"] = (scroll_counters["nature"] + SCROLL_SPEEDS["nature"] * dt) % LOOPING_POINT

        scroll_counters["ground"] = (scroll_counters["ground"] + SCROLL_SPEEDS["ground"] * dt) % LOOPING_POINT

        spawn_timer = spawn_timer + dt

        if spawn_timer > 2 then
            local y = math.max(-PIPE_HEIGHT + 10, math.min(last_y + math.random(-20, 20), VIRTUAL_HEIGHT - 90 - PIPE_HEIGHT))
            last_y = y

            table.insert(pipes, PipePair(y))
            spawn_timer = 0
        end

        snake:update(dt)

        -- TODO: Make it so pipes spawn like this: few -> more -> few -> even more/for more time/closer/tighter and so on
        -- TODO: Make pipes move up & down, perhaps abruptly with a sound cue or even based on a certain part of the music
        -- For every pipe in the scene...
        for k, pipe in pairs(pipes) do
            -- Run pipe's update method to move it across the scene
            pipe:update(dt)

            -- Check for collisions
            for l, p in pairs(pipe.pipes) do
                if snake:collides(p) then
                    -- Freeze to show collision
                    scrolling = false
                end
            end

            if pipe.x < -PIPE_WIDTH then
                pipe.remove = true
            end
        end

        -- Flagging then removing is actually a good practice for n reasons, like if other things might need to do something to do with about to be removed thing
        for k, pipe in pairs(pipes) do
            if pipe.remove then
                table.remove(pipes, k)
            end
        end
    end

    love.keyboard.keysPressed = {}
end

function love.draw()
    push.start()

    -- Draw the background, doubled so it loops endlessly
    love.graphics.draw(background, -scroll_counters["background"], 0)
    love.graphics.draw(background, -scroll_counters["background"] + LOOPING_POINT, 0)

    love.graphics.draw(nature, -scroll_counters["nature"], 0)
    love.graphics.draw(nature, -scroll_counters["nature"] + LOOPING_POINT, 0)

    -- Draw the pipes
    for k, pipe in pairs(pipes) do
        pipe:render()
    end

    love.graphics.draw(ground, -scroll_counters["ground"], 0)
    love.graphics.draw(ground, -scroll_counters["ground"] + LOOPING_POINT, 0)

    -- Render game elements

    if show_fps then
        Debug.display_fps()
    end

    snake:render()

    push.finish()
end