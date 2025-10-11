local M = {}

-- TODO: remove on buffer unload
-- TODO: update on buffer change
local state = {}

local colors = require('logp.colors')

function M.get_state(bufnr)
    bufnr = bufnr or vim.api.nvim_get_current_buf()

    if not state[bufnr] then
        local filters= require('logp.filters'):new(bufnr)
        local highlighter = require('logp.highlighter'):new(filters)
        local folder = require('logp.folder'):new(filters)
        state[bufnr] = {
            filters = filters
,
            highlighter = highlighter,
            folder = folder,
            -- TODO: re-enable UI
            --ui = require('logp.filter_ui'):new(filters , highlighter),
        }
    end

    return state[bufnr]
end

function M.add_filter(pattern, bufnr)
    local s = M.get_state(bufnr)
    s.filters:add_filter(pattern)
    s.highlighter:highlight()
    s.folder:update_folds()
end

function M.refresh_highlights(bufnr)
    local s = M.get_state(bufnr)
    s.highlighter:highlight()
end

function M.toggle_fold_mode(bufnr)
    local s = M.get_state(bufnr)
    s.folder:toggle_fold_mode()
end

function M.fold_mode_enabled(bufnr)
    local s = M.get_state(bufnr)
    s.folder:is_fold_mode_enabled()
end

function M.toggle_filter(filter_id, bufnr)
    local s = M.get_state(bufnr)
    s.filters:toggle_filter(filter_id)
    s.highlighter:highlight()
    s.folder:update_folds()
end

function M.find_filter_by_pattern(pattern, bufnr)
    local s = M.get_state(bufnr)
    return s.filters:filter_by_pattern(pattern)
end

function M.remove_filter(filter_id, bufnr)
    local s = M.get_state(bufnr)
    s.filters:remove_filter(filter_id)
    s.highlighter:highlight()
    s.folder:update_folds()
end

function M.debug_print_state(bufnr)
    local s = M.get_state(bufnr)
    print(vim.inspect(s.filters.filters))
    print(vim.inspect(s.highlighter.highlighted))
    print(vim.inspect(s.filters.matched_lines))
end


function M.setup()
    colors.setup()
end

return M
