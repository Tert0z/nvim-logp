local Highlighter = {}
Highlighter.__index = Highlighter

function Highlighter:new(filters)
    local obj = {
        filters = filters,
        highlighted = {},
        colors = require('logp.colors'):new(),
    }
    setmetatable(obj, self)
    return obj
end

function Highlighter:highlight()
    for filter_id, filter in pairs(self.filters.filters) do
        if filter.on then
            local current_state = self.highlighted[filter_id]

            if not current_state or not current_state.ns then
                local color_group, color_id
                if current_state and current_state.color_id then
                    color_group = self.colors:get(current_state.color_id)
                    color_id = current_state.color_id
                else
                    color_group, color_id = self.colors:next()
                end

                local ns = vim.api.nvim_create_namespace(
                    "logp_highlighter_" .. self.filters.bufnr .. "_" .. filter_id
                )

                self.highlighted[filter_id] = {
                    ns = ns,
                    color_id = color_id,
                }

                for _, match in ipairs(filter.matches) do
                    vim.hl.range(
                        self.filters.bufnr,
                        ns,
                        color_group.name,
                        { match.line - 1, match.start_col - 1 },
                        { match.line - 1, match.end_col }
                    )
                end
            end
        else
            self:clear_filter(filter_id)
        end
    end

    for filter_id, _ in pairs(self.highlighted) do
        if not self.filters.filters[filter_id] then
            self:remove_filter(filter_id)
        end
    end
end

function Highlighter:clear_filter(filter_id)
    local state = self.highlighted[filter_id]
    if state and state.ns then
        vim.api.nvim_buf_clear_namespace(self.filters.bufnr, state.ns, 0, -1)
        self.highlighted[filter_id].ns = nil
    end
end

function Highlighter:remove_filter(filter_id)
    local state = self.highlighted[filter_id]
    if state and state.ns then
        vim.api.nvim_buf_clear_namespace(self.filters.bufnr, state.ns, 0, -1)
    end
    self.highlighted[filter_id] = nil
    self.colors:free(state.color_id)
end

return Highlighter
