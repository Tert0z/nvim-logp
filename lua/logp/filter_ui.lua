local M = {}

-- UI state
local ui_state = {
    win_id = nil,
    buf_id = nil,
    is_open = false,
    original_bufnr = nil -- Store the original buffer that has filters
}

-- Generate content for the filter UI
local function generate_ui_content(bufnr, filters)
    local lines = {}
    table.insert(lines, "LogP Filters for Buffer " .. bufnr)
    table.insert(lines, string.rep("─", 40))
    table.insert(lines, "")

    for filter_id, filter in pairs(filters) do
        local status = filter.on and "●" or "○"
        local status_text = filter.on and "ON" or "OFF"

        -- Get color info for this filter
        local logp = require('logp.colors')
        local color_group = logp.get_filter_color_group(filter_id)
        local color_name = color_group:gsub("LogPFilter", "Color")

        local line = string.format("%s #%d: %s (%d matches) [%s] %s",
            status, filter_id, filter.pattern, #filter.matches, status_text, color_name)
        table.insert(lines, line)
    end

    table.insert(lines, "")

    -- Show fold mode status
    local logp = require('logp')
    local fold_enabled = logp.fold_mode_enabled(bufnr)
    local fold_status = fold_enabled and "ON" or "OFF"
    table.insert(lines, "Fold Mode: " .. fold_status)
    table.insert(lines, "")

    table.insert(lines, "Press 't' on a filter to toggle")
    table.insert(lines, "Press 'f' to toggle fold mode")
    table.insert(lines, "Press 'Esc' to close")

    return lines
end

-- Get filters for specified buffer (or original buffer if UI is open)
local function get_current_filters(bufnr)
    -- Use provided bufnr, or original buffer if UI is open, or current buffer
    local target_bufnr = bufnr or ui_state.original_bufnr or vim.api.nvim_get_current_buf()

    local manager = require('logp').get_state(target_bufnr).manager

    if not manager then
        return nil, "No filters found for buffer " .. target_bufnr
    end

    local filters = manager.filters
    if not filters or vim.tbl_isempty(filters) then
        return nil, "No filters found for buffer " .. target_bufnr
    end

    return filters, target_bufnr, nil
end

-- Create the floating window
function M.show_filters()
    if ui_state.is_open then
        M.close_filters()
        return
    end

    -- Store the original buffer number before creating the floating window
    ui_state.original_bufnr = vim.api.nvim_get_current_buf()

    local filters, bufnr, error_msg = get_current_filters(ui_state.original_bufnr)
    if not filters then
        print(error_msg)
        return
    end

    local lines = generate_ui_content(bufnr, filters)

    -- Calculate window dimensions
    local max_width = 0
    for _, line in ipairs(lines) do
        max_width = math.max(max_width, vim.fn.strdisplaywidth(line))
    end

    local width = math.min(max_width + 2, 60)
    local height = #lines + 2

    -- Get current window dimensions
    local ui = vim.api.nvim_list_uis()[1]
    local win_width = ui.width
    local win_height = ui.height

    -- Calculate position (centered)
    local row = math.floor((win_height - height) / 2)
    local col = math.floor((win_width - width) / 2)

    -- Create buffer
    ui_state.buf_id = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(ui_state.buf_id, 0, -1, false, lines)

    -- Set buffer options
    vim.api.nvim_buf_set_option(ui_state.buf_id, 'modifiable', false)
    vim.api.nvim_buf_set_option(ui_state.buf_id, 'buftype', 'nofile')
    vim.api.nvim_buf_set_option(ui_state.buf_id, 'bufhidden', 'wipe')

    -- Create window
    ui_state.win_id = vim.api.nvim_open_win(ui_state.buf_id, true, {
        relative = 'editor',
        row = row,
        col = col,
        width = width,
        height = height,
        border = 'rounded',
        style = 'minimal',
        title = 'LogP Filters',
        title_pos = 'center'
    })

    -- Set window options
    vim.api.nvim_win_set_option(ui_state.win_id, 'number', false)
    vim.api.nvim_win_set_option(ui_state.win_id, 'relativenumber', false)
    vim.api.nvim_win_set_option(ui_state.win_id, 'wrap', false)
    vim.api.nvim_win_set_option(ui_state.win_id, 'cursorline', true)

    -- Set up keymaps
    M.setup_keymaps(bufnr)

    ui_state.is_open = true

    -- Set cursor to first filter line
    vim.api.nvim_win_set_cursor(ui_state.win_id, { 4, 0 })
end

-- Set up keymaps for the floating window
function M.setup_keymaps(bufnr)
    local opts = { noremap = true, silent = true, buffer = ui_state.buf_id }

    -- Close on Esc
    vim.keymap.set('n', '<Esc>', M.close_filters, opts)
    vim.keymap.set('n', 'q', M.close_filters, opts)

    -- Toggle filter on 't'
    vim.keymap.set('n', 't', function()
        M.toggle_current_filter(bufnr)
    end, opts)

    -- Toggle fold mode on 'f'
    vim.keymap.set('n', 'f', function()
        M.toggle_fold_mode(bufnr)
    end, opts)

    -- Navigation
    vim.keymap.set('n', 'j', 'j', opts)
    vim.keymap.set('n', 'k', 'k', opts)
    vim.keymap.set('n', '<Down>', 'j', opts)
    vim.keymap.set('n', '<Up>', 'k', opts)
end

-- Toggle the filter under cursor
function M.toggle_current_filter(bufnr)
    local cursor_pos = vim.api.nvim_win_get_cursor(ui_state.win_id)
    local line_num = cursor_pos[1]

    -- Get the line content
    local line = vim.api.nvim_buf_get_lines(ui_state.buf_id, line_num - 1, line_num, false)[1]

    if not line then
        return
    end

    -- Extract filter ID from line (format: "● #1: pattern (matches) [ON]")
    local filter_id = line:match("#(%d+)")
    if not filter_id then
        print("No filter ID found on this line")
        return
    end

    filter_id = tonumber(filter_id)

    -- Toggle the filter
    local logp = require('logp')
    local success = logp.toggle_filter(filter_id, bufnr)

    M.refresh_ui()
end

-- Toggle fold mode
function M.toggle_fold_mode(bufnr)
    local logp = require('logp')
    local success = logp.toggle_fold_mode(bufnr)

        M.refresh_ui()
end

-- Refresh the UI content
function M.refresh_ui()
    if not ui_state.is_open then
        return
    end

    local filters, bufnr, error_msg = get_current_filters()
    if not filters then
        M.close_filters()
        return
    end

    local lines = generate_ui_content(bufnr, filters)

    -- Update buffer content
    vim.api.nvim_buf_set_option(ui_state.buf_id, 'modifiable', true)
    vim.api.nvim_buf_set_lines(ui_state.buf_id, 0, -1, false, lines)
    vim.api.nvim_buf_set_option(ui_state.buf_id, 'modifiable', false)
end

-- Close the floating window
function M.close_filters()
    if ui_state.win_id and vim.api.nvim_win_is_valid(ui_state.win_id) then
        vim.api.nvim_win_close(ui_state.win_id, true)
    end

    if ui_state.buf_id and vim.api.nvim_buf_is_valid(ui_state.buf_id) then
        vim.api.nvim_buf_delete(ui_state.buf_id, { force = true })
    end

    ui_state.win_id = nil
    ui_state.buf_id = nil
    ui_state.is_open = false
    ui_state.original_bufnr = nil
end

return M
