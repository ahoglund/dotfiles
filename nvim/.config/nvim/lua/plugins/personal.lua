-- Personal plugin additions on top of Omarchy's LazyVim base.
-- Add new plugins here or override existing LazyVim plugin configs.
-- Reference: https://www.lazyvim.org/configuration/plugins

return {
  -- Claude Code IDE integration (https://github.com/coder/claudecode.nvim)
  -- Runs Claude in a split, or connect an external `claude --ide` (e.g. the
  -- zellij `ai` layout). Claude's edits open as native diffs; it sees the
  -- current file and selection.
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    config = true,
    keys = {
      { "<leader>a", nil, desc = "AI/Claude Code" },
      { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
      { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
      { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send to Claude" },
      {
        "<leader>as",
        "<cmd>ClaudeCodeTreeAdd<cr>",
        desc = "Add file",
        ft = { "NvimTree", "neo-tree", "oil", "minifiles", "netrw", "snacks_picker_list" },
      },
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
    },
  },

  -- Testing (vim-test/vim-test is the current maintained fork of janko-m/vim-test)
  -- Keymaps are in keymaps.lua under <leader>t prefix
  -- Runs tests in a zellij floating pane; falls back to a nvim terminal split
  -- when nvim is opened outside of a zellij session.
  {
    "vim-test/vim-test",
    init = function()
      vim.g["test#custom_strategies"] = {
        zellij = function(cmd)
          if os.getenv("ZELLIJ") then
            vim.fn.system(string.format(
              "zellij run --floating --name 'Tests' -- bash -c %s",
              vim.fn.shellescape(cmd)
            ))
          else
            -- Fallback: terminal split inside nvim
            vim.cmd("split | terminal " .. cmd)
            vim.cmd("normal! G") -- scroll to bottom
          end
        end,
      }
      vim.g["test#strategy"] = "zellij"
    end,
  },

  -- Ruby / Rails
  { "tpope/vim-rails", ft = { "ruby" } },
  { "tpope/vim-bundler", ft = { "ruby" } },
  { "tpope/vim-endwise", ft = { "ruby" } }, -- auto-add 'end' in Ruby

  -- Alignment (e.g. :Tabularize /=  or  :Tabularize /:\zs)
  { "godlygeek/tabular" },

  -- Go support
  -- Alternative: enable LazyVim's built-in Go extra via :LazyExtras
  { "fatih/vim-go", ft = { "go" } },

  -- LSP: additional language servers (auto-installed via Mason)
  -- LazyVim will install and configure these automatically
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        gopls = {},
        sorbet = {}, -- Ruby type checking (Stripe's Sorbet)
      },
    },
  },
}
