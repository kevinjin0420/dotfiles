return {
  "gaoDean/autolist.nvim",
  ft = "markdown",
  opts = {},
  config = function(_, opts)
    local autolist = require("autolist")
    autolist.setup(opts)
    local insert_bullet = autolist.new_bullet
    autolist.new_bullet = function()
      local previous_line = vim.fn.getline(vim.fn.line(".") - 1)
      local parent_marker = previous_line:match("^%s*([-*+]%s+)") or previous_line:match("^%s*(%d+[.)]%s+)") or ""
      -- autolist indents bullets after a colon by a fixed 4 spaces, which markdown ignores after a paragraph
      require("autolist.config").tab = string.rep(" ", #parent_marker)
      insert_bullet()
    end
  end,
  keys = {
    {
      "<CR>",
      function()
        -- fence_lang is set by the markdown indent autocmd; mini.pairs splits {} pairs in code
        if vim.b.fence_lang then
          return _G.MiniPairs and _G.MiniPairs.cr() or vim.keycode("<CR>")
        end
        return vim.keycode("<CR><cmd>AutolistNewBullet<cr>")
      end,
      mode = "i",
      ft = "markdown",
      expr = true,
      replace_keycodes = false,
    },
    { "o", "o<cmd>AutolistNewBullet<cr>", ft = "markdown" },
    { "O", "O<cmd>AutolistNewBulletBefore<cr>", ft = "markdown" },
    { ">>", ">><cmd>AutolistRecalculate<cr>", ft = "markdown" },
    { "<<", "<<<cmd>AutolistRecalculate<cr>", ft = "markdown" },
    { "dd", "dd<cmd>AutolistRecalculate<cr>", ft = "markdown" },
    { "d", "d<cmd>AutolistRecalculate<cr>", mode = "x", ft = "markdown" },
  },
}
