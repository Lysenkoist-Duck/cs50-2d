local Fonts = {}

local LIB_ROOT = os.getenv("HOME") .. "/Projects/cs50 2d/lua-libs/assets/fonts"

function Fonts.newFont(filename, size)
    local full_path = LIB_ROOT .. "/" .. filename

    -- Read the font file from outside the LÖVE project directory.
    local file, err = io.open(full_path, "rb")
    assert(file, "Could not open " .. full_path .. ": " .. tostring(err))

    local contents = file:read("*a")
    file:close()

    -- Convert the file contents into data that LÖVE can load.
    local file_data = love.filesystem.newFileData(contents, filename)

    return love.graphics.newFont(file_data, size)
end

return Fonts
