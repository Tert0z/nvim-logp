local BufferFilterManager = {}
BufferFilterManager.__index = BufferFilterManager

function BufferFilterManager:new(bufnr)
    local obj = {
        bufnr = bufnr,
        filters = {},
        next_filter_id = 1,
        fold_mode = false,
        matched_lines = {}
    }
    setmetatable(obj, self)
    return obj
end

function BufferFilterManager:filter_by_pattern(pattern)
    if not pattern or pattern == "" then
        return nil
    end

    for _, filter in pairs(self.filters) do
        if filter.pattern == pattern then
            return filter.id
        end
    end

    return nil
end

function BufferFilterManager:add_filter(pattern)
    local existing_id = self:filter_by_pattern(pattern)
    if existing_id then
        self:toggle_filter(existing_id)
        return existing_id
    end

    local filter_id = self.next_filter_id
    self.next_filter_id = self.next_filter_id + 1

    local lines = vim.api.nvim_buf_get_lines(self.bufnr, 0, -1, false)

    local filter_data = {
        id = filter_id,
        on = true,
        pattern = pattern,
        matches = {}
    }

    for line_num, line in ipairs(lines) do
        local start_pos = 1
        while true do
            local match_start, match_end = string.find(line, pattern, start_pos)
            if not match_start then
                break
            end

            table.insert(filter_data.matches, {
                line = line_num,
                start_col = match_start,
                end_col = match_end,
            })

            start_pos = match_end + 1
        end
    end

    self.filters[filter_id] = filter_data

    self:update_matched_lines()

    return filter_id
end

function BufferFilterManager:update_matched_lines()
    self.matched_lines = {}
    for _, f in pairs(self.filters) do
        if f.on then
            for _, m in pairs(f.matches) do
                self.matched_lines[m.line] = true
            end
        end
    end
end

function BufferFilterManager:remove_filter(filter_id)
    if not self.filters[filter_id] then
        return false
    end

    self.filters[filter_id] = nil
    self:update_matched_lines()

    return true
end

function BufferFilterManager:clear_all_filters()
    self.filters = {}
    self:update_matched_lines()
end

function BufferFilterManager:toggle_filter(filter_id)
    if not self.filters[filter_id] then
        return false
    end

    local filter = self.filters[filter_id]
    filter.on = not filter.on

    self:update_matched_lines()

    return true
end

return BufferFilterManager
