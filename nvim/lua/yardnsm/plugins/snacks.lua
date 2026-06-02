-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = "snacks_*",
--   callback = function(evt)
--     print(vim.inspect(evt))
--     vim.schedule(function()
--       local winid = vim.fn.bufwinid(evt.buf)
--       vim.api.nvim_set_option_value("winbar", "hey %y", {win=winid})
--     end)
--   end,
-- })

return {
  "folke/snacks.nvim",

  priority = 1000,
  lazy = false,

  ---@type snacks.Config
  opts = {
    bigfile = { enabled = true },
    gitbrowse = { enabled = true },
    quickfile = { enabled = true },
    words = { enabled = true },

    rename = { enabled = true },
    input = { enabled = true },

    gh = { enabled = true },

    statuscolumn = {
      enabled = true,
      left = { "git", "mark", "sign" }, -- priority of signs on the left (high to low)
      right = { "fold" },
    },

    terminal = {
      win = {
        wo = {
          -- winhighlight = "Normal:Normal,WinBar:NeoTreeNormal"
        },
      },
    },

    picker = {
      layout = {
        layout = {
          backdrop = false,
        },
      },
    },

    -- Disabled section
    animate = { enabled = false },
  },

  keys = {
    -- Find stuff (from Telescope)
    -- <leader>f for [f]ind
    {
      "<leader>ff",
      function()
        Snacks.picker.files()
      end,
      desc = "Find Files",
    },
    {
      "<leader>fa",
      function()
        Snacks.picker.grep()
      end,
      desc = "Live Grep",
    },
    {
      "<leader>fg",
      function()
        Snacks.picker.git_status()
      end,
      desc = "Git Status",
    },
    {
      "<leader>fb",
      function()
        Snacks.picker.buffers()
      end,
      desc = "Buffers",
    },
    {
      "<leader>fm",
      function()
        Snacks.picker.marks()
      end,
      desc = "Marks",
    },
    {
      "<leader>fw",
      function()
        Snacks.picker.grep_word()
      end,
      desc = "Grep Word",
    },
    {
      "<leader>fc",
      function()
        Snacks.picker.colorschemes()
      end,
      desc = "Colorschemes",
    },
    {
      "<leader>fh",
      function()
        Snacks.picker.highlights()
      end,
      desc = "Highlights",
    },

    -- Override z= for spell
    {
      "z=",
      function()
        Snacks.picker.spelling()
      end,
      desc = "Spell Suggest",
    },

    {
      "<C-s>",
      function()
        Snacks.picker.lsp_symbols()
      end,
      desc = "LSP Symbols",
    },
    {
      "<C-p>",
      function()
        if vim.fn.isdirectory(".git") ~= 0 then
          Snacks.picker.git_files()
        else
          Snacks.picker.files()
        end
      end,
      desc = "Find Files (Git aware)",
    },

    {
      "<leader>gh",
      function()
        Snacks.picker.gh_actions()
      end,
      desc = "GitHub PR Actions",
    },

    {
      "<leader>gb",
      function()
        Snacks.gitbrowse()
      end,
      desc = "Git Browse",
    },
    {
      "gb",
      function()
        Snacks.gitbrowse()
      end,
      mode = "v",
      desc = "Git Browse (Visual)",
    },

    {
      "]]",
      function()
        Snacks.words.jump(vim.v.count1)
      end,
      desc = "Next Reference",
      mode = { "n", "t" },
    },
    {
      "[[",
      function()
        Snacks.words.jump(-vim.v.count1)
      end,
      desc = "Prev Reference",
      mode = { "n", "t" },
    },

    {
      "<leader>.",
      function()
        Snacks.scratch()
      end,
      desc = "Toggle Scratch Buffer",
    },
    {
      "<leader>S",
      function()
        Snacks.scratch.select()
      end,
      desc = "Select Scratch Buffer",
    },
  },
}
