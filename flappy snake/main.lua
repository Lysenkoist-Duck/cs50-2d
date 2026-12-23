WINDOW_WIDTH = 1280
WINDOW_HEIGHT = 720

-- TODO Improve logic to ensure the game window and the window window are always on par
VIRTUAL_WIDTH = 480
VIRTUAL_HEIGHT = 270

-- Pipe
-- Base value for the gap between the pipes
--  a random offset will be added later
GAP_BASE = 75
GAP_JITTER = {-15, 15} -- How much the size of the gap varies
GAP_MAX = GAP_BASE + GAP_JITTER[2] -- Base + Max Jitter

GAP_Y_JITTER = 32 -- Vertical jittering of the gap's placement in relation to its predecessor

-- Inverted scroll, aka the speed at which the pipe goes right to left
PIPE_SPEED = 60 -- px/s

-- TODO: Get it from the img itself
-- pipe.png dimensions
PIPE_HEIGHT = 144
PIPE_WIDTH = 41

-- Snake jump constants
RANGE = 320 -- Defines the time window for doing the best jump
MIN_FACTOR = 0.15  -- Punishes button-mashing, the lower the harder
X_STR = 350
Z_STR = 50

-- Downwards acceleration
GRAVITY = 850 -- px/s²

package.path = package.path .. ";" .. os.getenv("HOME") .. "/Projects/cs50 2d/lua-libs/?.lua"

push = require "push"
Class = require "class"

Toolbox = require "Toolbox"
Fonts = require "Fonts"
Audio = require "Audio"
Debug = require "Debug"

-- Import all state machine code
require "StateMachine"
require "states.BaseState"
require "states.StartState"
require "states.PlayState"
require "states.CountdownState"
require "states.ScoreState"

require "Snake"
require "Pipe"
require "PipePair"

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

paused = false


function love.load()
    -- Setting the title
    love.window.setTitle("Flappy Snake")

    -- Setting the filter
    love.graphics.setDefaultFilter("nearest", "nearest")

    -- Adding an epoch-based seed
    love.math.setRandomSeed(os.time())

    -- Loading Fonts
    sm_font = Fonts.newFont("font.ttf", 8)
    lg_font = Fonts.newFont("font.ttf", 16)
    
    md_flappy_font = Fonts.newFont("flappy.ttf", 14)
    lg_flappy_font = Fonts.newFont("flappy.ttf", 28)
    xlg_flappy_font = Fonts.newFont("flappy.ttf", 56)

    -- Loading Images
    background = love.graphics.newImage("imgs/background.png")
    ground = love.graphics.newImage("imgs/ground.png")
    nature = love.graphics.newImage("imgs/nature.png")

    -- Setting the looping point for creating the parallax effect
    LOOPING_POINT = background:getWidth()

    -- Loading Sounds
    gSounds = {
        ["jump"] = Audio.newSound("jump.wav"),
        ["lil_jump"] = Audio.newSound("lil_jump.wav"),

        ["boom"] = Audio.newSound("boom.wav"),
        ["hurt"] = Audio.newSound("hurt.wav"),
        
        ["score"] = Audio.newSound("score.wav"),

        -- TODO: Get a nicer pause sound from EBXR
        ["pause"] = Audio.newSound("pause.wav"),

        ["music"] = Audio.newMusic("pixel_flight.wav")
    }

    -- Start music
    gSounds["music"]:setVolume(0.39) -- 42 is nicee to...
    gSounds["music"]:play()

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

    -- Initialize state machine with the state-returning functions
    gStateMachine = StateMachine {
        ["start"] = function() return StartState() end,
        ["play"] = function() return PlayState() end,
        ["score"] = function() return ScoreState() end,
        ["countdown"] = function() return CountdownState() end,
    }
    -- Start the game with the 1st state being the start one
    gStateMachine:change("start")

    love.keyboard.keysPressed = {}

    love.mouse.buttonsPressed = {}
end

-- Ensures resizing the window is done correctly
function love.resize(w, h)
    push.resize(w, h)
end

-- Keyboard input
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
    
    elseif key == 'p' then -- TODO: Make a pause state with options and even countdown before resuming optionally
        if gStateMachine.current.name == "play" then
            paused = not paused
            if paused then
                gSounds["music"]:pause()
                gSounds["pause"]()
            else
                gSounds["music"]:play()
            end
        end
    end
end

function love.keyboard.wasPressed(key)
    if love.keyboard.keysPressed[key] then
        return true
    end
end

-- Mouse input
function love.mousepressed(x, y, button)
    love.mouse.buttonsPressed[button] = true
end

function love.mouse.wasPressed(button)
    return love.mouse.buttonsPressed[button]
end

function love.update(dt)
    -- Update game elements

    if not paused then
        if scrolling then
            -- Scroll bg elements across the screen at different speeds

            scroll_counters["background"] = (scroll_counters["background"] + SCROLL_SPEEDS["background"] * dt) % LOOPING_POINT

            scroll_counters["nature"] = (scroll_counters["nature"] + SCROLL_SPEEDS["nature"] * dt) % LOOPING_POINT

            scroll_counters["ground"] = (scroll_counters["ground"] + SCROLL_SPEEDS["ground"] * dt) % LOOPING_POINT
        end
        gStateMachine:update(dt)
    end

    love.keyboard.keysPressed = {}
    love.mouse.buttonsPressed = {}
end

function love.draw()
    push.start()

    -- Draw the background, doubled so it loops endlessly
    love.graphics.draw(background, -scroll_counters["background"], 0)
    love.graphics.draw(background, -scroll_counters["background"] + LOOPING_POINT, 0)

    love.graphics.draw(nature, -scroll_counters["nature"], 0)
    love.graphics.draw(nature, -scroll_counters["nature"] + LOOPING_POINT, 0)

    -- Render game elements
    gStateMachine:render()

    love.graphics.draw(ground, -scroll_counters["ground"], 0)
    love.graphics.draw(ground, -scroll_counters["ground"] + LOOPING_POINT, 0)

    if show_fps then
        Debug.display_fps()
    end

    push.finish()
end