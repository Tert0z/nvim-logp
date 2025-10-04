local Folder = {}

function Folder:new(filter_manager)
    local obj = {
        manager = filter_manager,
        active = false,
    }
    setmetatable(obj, self)
    self.__index = self
    return obj
end

function Folder:toggle_fold_mode()
    self.active = not self.active

    if self.active then
        self:setup_fold_method()
        self:update_folds()
        print("Fold mode enabled - hiding non-matching lines")
    else
        self:clear_folds()
        print("Fold mode disabled - showing all lines")
    end

    return self.active
end

function Folder:setup_fold_method()
    -- Set fold method to expr and define fold expression
    vim.api.nvim_buf_set_option(self.manager.bufnr, 'foldmethod', 'expr')
    vim.api.nvim_buf_set_option(self.manager.bufnr, 'foldexpr', 'LogPFoldExpr(v:lnum)')

    -- Set fold text
    vim.api.nvim_buf_set_option(self.manager.bufnr, 'foldtext', 'LogPFoldText()')

    -- Enable folding
    vim.api.nvim_buf_set_option(self.manager.bufnr, 'foldenable', true)
end

function Folder:update_folds()
    if not self.active then
        return
    end

    vim.api.nvim_buf_set_option(self.manager.bufnr, 'foldmethod', 'expr')
end

function Folder:clear_folds()
    -- Reset fold settings
    vim.api.nvim_buf_set_option(self.manager.bufnr, 'foldmethod', 'manual')
    vim.api.nvim_buf_set_option(self.manager.bufnr, 'foldenable', false)
end

function Folder:is_fold_mode_enabled()
    return self.active
end

function Folder.LogPFoldExpr(lnum)
    local matching_lines = require("logp").get_state().manager.matched_lines

    if not matching_lines then
        return 0
    end

    local is_matching = matching_lines[lnum]

    if is_matching == true then
        return 0
    else
        return 1
    end
end

function Folder.LogPFoldText()
    local start_line = vim.v.foldstart
    local end_line = vim.v.foldend
    local line_count = end_line - start_line + 1

    return "--" .. line_count .. "--                                                                                                                                                                                                           "
end

local function setup()
    vim.cmd([[
    function! LogPFoldExpr(lnum)
      return luaeval('require("logp.folder").LogPFoldExpr(_A)', a:lnum)
    endfunction

    function! LogPFoldText()
      return luaeval('require("logp.folder").LogPFoldText()')
    endfunction
  ]])
end

setup()

return Folder
