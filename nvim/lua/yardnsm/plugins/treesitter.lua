local utils = require("yardnsm.utils")

-- Parsers to install on the main branch (replaces `ensure_installed`)
local ensure_installed = {
  "bash", "c", "c_sharp", "comment", "cpp", "css", "diff", "dockerfile",
  "fish", "git_config", "git_rebase", "gitattributes", "gitcommit",
  "gitignore", "go", "gomod", "gosum", "html", "java", "javascript", "json",
  "lua", "luadoc", "luap", "make", "python", "query", "ruby", "sql", "tsx",
  "typescript", "vim", "vimdoc", "yaml",
}

-- Languages where treesitter indent misbehaves (parity with old `indent.disable`)
local indent_disable = { yaml = true }

return {
  {
    "JoosepAlviste/nvim-ts-context-commentstring",

    init = function()
      vim.g.skip_ts_context_commentstring_module = true
    end,

    opts = {
      enable = true,
      enable_autocmd = false,
    },

    config = function(_, opts)
      require("ts_context_commentstring").setup(opts)

      -- This is damn ugly..
      utils.hook(vim.filetype, "get_option", function(get_option, filetype, option)
        if option ~= "commentstring" then
          return get_option(filetype, option)
        end

        return require("ts_context_commentstring.internal").calculate_commentstring()
      end)
    end,
  },

  {
    "windwp/nvim-ts-autotag",
    opts = {},
  },

  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",

    event = utils.merge(utils.LazyFile, { "VeryLazy" }),
    cmd = { "TSUpdate", "TSInstall", "TSUninstall" },

    -- Load treesitter early when opening a file from the cmdline (taken from LazyVim)
    lazy = vim.fn.argc(-1) == 0,

    dependencies = {
      { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },

      -- automatically close `end` blocks (`endif`, `done`, etc.)
      -- NOTE: pinned to the in-progress 0.12 / stable-API branch (master is incompatible)
      { "RRethy/nvim-treesitter-endwise", branch = "refactor/migrate-to-stable-treesitter-api" },
    },

    config = function()
      local ts = require("nvim-treesitter")

      ts.setup({
        install_dir = vim.fn.stdpath("data") .. "/site",
      })

      -- Install parsers (async; no-op for already-installed ones)
      ts.install(ensure_installed)

      -- textobjects (main branch): config via setup, behavior via keymaps below
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      -- Enable highlight + indent per-buffer for any available parser
      local function enable_ts(buf)
        local ft = vim.bo[buf].filetype
        local lang = vim.treesitter.language.get_lang(ft)
        if not lang then return end

        -- only proceed if a parser is actually installed/available.
        -- `get_parser` returns nil (without erroring) for unknown languages
        -- such as snacks' UI buffer filetypes, so check the returned value.
        local ok, parser = pcall(vim.treesitter.get_parser, buf, lang, { error = false })
        if not ok or not parser then return end

        vim.treesitter.start(buf, lang)

        if not indent_disable[lang] then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("yardnsm_treesitter", { clear = true }),
        callback = function(ev)
          enable_ts(ev.buf)
        end,
      })

      -- The buffer that triggered lazy-loading already fired FileType; enable it now
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) then
          enable_ts(buf)
        end
      end

      -- === textobjects keymaps (replaces the old `textobjects` opts table) ===
      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")

      local function sel(key, obj)
        vim.keymap.set({ "x", "o" }, key, function()
          select.select_textobject(obj, "textobjects")
        end, { desc = "TS select " .. obj })
      end

      sel("af", "@function.outer")
      sel("if", "@function.inner")
      sel("ac", "@class.outer")
      sel("ic", "@class.inner")

      local function mv(key, fn, obj)
        vim.keymap.set({ "n", "x", "o" }, key, function()
          move[fn](obj, "textobjects")
        end, { desc = "TS " .. fn .. " " .. obj })
      end

      mv("]m", "goto_next_start", "@function.outer")
      mv("]p", "goto_next_start", "@parameter.inner")
      mv("]M", "goto_next_end", "@function.outer")
      mv("]P", "goto_next_end", "@parameter.inner")
      mv("[m", "goto_previous_start", "@function.outer")
      mv("[p", "goto_previous_start", "@parameter.inner")
      mv("[M", "goto_previous_end", "@function.outer")
      mv("[P", "goto_previous_end", "@parameter.inner")
    end,
  },
}
