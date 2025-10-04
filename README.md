# NeoVim Log Preview

A NeoVim plugin to preview(mainly) log files with syntax highlighting and filtering capabilities.

# Example configuration

```lua
    local logp = require('logp')
    logp.setup()

    vim.api.nvim_set_keymap('n', '<leader>fi', '', {
        noremap = true,
        silent = false,
        callback = function()
            vim.ui.input({ prompt = 'Enter filter pattern: ' }, function(input)
                if input then
                    logp.add_filter(input)
                end
            end)
        end,
    })

    vim.api.nvim_set_keymap('v', '<leader>ff', '', {
        noremap = true,
        silent = false,
        callback = function()
            local pattern = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."))

            logp.add_filter(pattern)
        end,
    })

    vim.api.nvim_set_keymap('n', '<leader>fu', '', {
        noremap = true,
        silent = false,
        callback = function()
            require("logp.filter_ui").show_filters()
        end,
    })

    vim.api.nvim_set_keymap('n', '<leader>ff', '', {
        noremap = true,
        silent = false,
        callback = function()
            local word = vim.fn.expand('<cword>')
            if word and word ~= '' then
                logp.add_filter(word)
            else
                print("No word under cursor")
            end
        end,
    })

    vim.api.nvim_set_keymap('n', '<leader>ft', '', {
        noremap = true,
        silent = false,
        callback = function()
            local word = vim.fn.expand('<cword>')
            if word and word ~= '' then
                local filter_id = logp.find_filter_by_pattern(word)
                if filter_id then
                    logp.toggle_filter(filter_id)
                else
                    print("No filter found for pattern: " .. word)
                end
            else
                print("No word under cursor")
            end
        end,
    })

    vim.api.nvim_set_keymap('n', '<leader>fd', '', {
        noremap = true,
        silent = false,
        callback = function()
            local word = vim.fn.expand('<cword>')
            if word and word ~= '' then
                local filter_id = logp.find_filter_by_pattern(word)
                if filter_id then
                    logp.remove_filter(filter_id)
                else
                    print("No filter found for pattern: " .. word)
                end
            else
                print("No word under cursor")
            end
        end,
    })


    vim.api.nvim_set_keymap('n', '<leader>fs', '', {
        noremap = true,
        silent = false,
        callback = function()
            logp.toggle_fold_mode()
        end,
    })
```
