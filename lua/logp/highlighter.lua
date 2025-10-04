local Highlighter = {}
Highlighter.__index = Highlighter

function Highlighter:new(filter_manager)
    local obj = {
        manager = filter_manager,
        highlighted = {},
    }
    setmetatable(obj, self)
    return obj
end

function Highlighter:highlight()
    for filter_id, filter in pairs(self.manager.filters) do
        if filter.on then
            local colors = require('logp.colors')
            local color_group = colors.get_filter_color_group(filter_id)
            local current_state = self.highlighted[filter_id]

            if not current_state then
                local ns = vim.api.nvim_create_namespace(
                    "logp_highlighter_" .. self.manager.bufnr .. "_" .. filter_id
                )
                self.highlighted[filter_id] = ns

                for _, match in ipairs(filter.matches) do
                    vim.hl.range(
                        self.manager.bufnr,
                        ns,
                        color_group,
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
        if not self.manager.filters[filter_id] then
            self:clear_filter(filter_id)
        end
    end
end

function Highlighter:clear_filter(filter_id)
    local ns = self.highlighted[filter_id]
    if ns then
        vim.api.nvim_buf_clear_namespace(self.manager.bufnr, ns, 0, -1)
        self.highlighted[filter_id] = nil
    end
end

function Highlighter:clear()
    vim.api.nvim_buf_clear_namespace(self.manager.bufnr, self.namespace_id, 0, -1)
end

return Highlighter
