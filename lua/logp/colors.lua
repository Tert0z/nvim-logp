local Colors = {}
Colors.__index = Colors

local filter_colors = {
    { bg = "#FF6B6B", fg = "#FFFFFF", name = "LogPFilter1" },  -- Red
    { bg = "#4ECDC4", fg = "#FFFFFF", name = "LogPFilter2" },  -- Teal
    { bg = "#45B7D1", fg = "#FFFFFF", name = "LogPFilter3" },  -- Blue
    { bg = "#96CEB4", fg = "#FFFFFF", name = "LogPFilter4" },  -- Green
    { bg = "#FFEAA7", fg = "#2D3436", name = "LogPFilter5" },  -- Yellow
    { bg = "#DDA0DD", fg = "#FFFFFF", name = "LogPFilter6" },  -- Plum
    { bg = "#98D8C8", fg = "#2D3436", name = "LogPFilter7" },  -- Mint
    { bg = "#F7DC6F", fg = "#2D3436", name = "LogPFilter8" },  -- Gold
    { bg = "#BB8FCE", fg = "#FFFFFF", name = "LogPFilter9" },  -- Lavender
    { bg = "#85C1E9", fg = "#FFFFFF", name = "LogPFilter10" }, -- Light Blue
}

function Colors:new()
    local track_allocated = {}
    for i = 1, #filter_colors do
        track_allocated[i] = false
    end

    local obj = {
        allocated = track_allocated,
    }
    setmetatable(obj, self)
    return obj
end

function Colors:get(color_index)
    return filter_colors[color_index]
end

function Colors:next()
    local color_index = 0
    for i = 1, #filter_colors do
        if not self.allocated[i] then
            color_index = i
            break
        end
    end
    self.allocated[color_index] = true
    return filter_colors[color_index], color_index
end

function Colors:free(index)
    if index and filter_colors[index] then
        self.allocated[index] = false
    end
end

function Colors.setup()
    for _, color in ipairs(filter_colors) do
        vim.api.nvim_set_hl(0, color.name, {
            bg = color.bg,
            fg = color.fg,
            bold = true
        })
    end
end

return Colors
