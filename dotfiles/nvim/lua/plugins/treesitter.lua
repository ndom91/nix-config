return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  version = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").setup()
    -- nix, plus bash since it's often embedded in Nix strings (Lua ships with Neovim)
    require("nvim-treesitter").install({ "markdown", "markdown_inline", "nix", "bash" })

    -- The main branch doesn't enable highlighting by itself
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
      callback = function(ev)
        pcall(vim.treesitter.start, ev.buf) -- no-op for languages without a parser
      end,
    })
  end,
  dependencies = {
    "IndianBoy42/tree-sitter-just", -- Just file syntax highlighting
    "windwp/nvim-ts-autotag", -- Treesitter autoclose and autorename HTML tags
    {
      "folke/ts-comments.nvim",
      opts = {},
      event = "VeryLazy",
      enabled = true,
    },
    {
      "nvim-treesitter/nvim-treesitter-context", -- Show scope context when scrolling
      opts = {
        max_lines = 4,
        on_attach = nil,
      },
    },
    { "fei6409/log-highlight.nvim", event = "BufRead *.log", opts = {} },
  },
  opts = {},
}
