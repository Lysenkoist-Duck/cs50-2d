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
end

-- Ensures resizing the window is done correctly
function love.resize(w, h)
    push.resize(w, h)
end

function love.keypressed(key)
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

function love.update(dt)
    -- Update game elements
end

function love.draw()
    push.start()

    -- Set a colour to every pixel
    love.graphics.clear(40/255, 45/255, 52/255, 1)

    -- OR ALTERNATIVELY

    -- Draw the background image previously loaded from the top left (0, 0)
    love.graphics.draw(background, 0, 0)

    -- Render game elements

    if show_fps then
        Debug.display_fps()
    end

    push.finish()
end