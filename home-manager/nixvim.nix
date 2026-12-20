# verity's nixvim — foundation: nixland home-manager/nixvim.nix
# additions: dart.nvim (buffer pinning tabline), which-key, obsidian (vault), buffer keymaps
{ pkgs, lib, ... }:
let
  dart-nvim = pkgs.vimUtils.buildVimPlugin {
    pname = "dart.nvim";
    version = "master";
    src = pkgs.fetchFromGitHub {
      owner = "iofq";
      repo = "dart.nvim";
      rev = "af7256291c8f692647004b9a9fc0e92b6084a691";
      hash = "sha256-o1UvUGjq3kiiyv/jrVxIEsl3y3wFnBvgSJpyjXTOsMw=";
    };
  };
in
{
  opts = {
    # indentation
    tabstop = 2;
    shiftwidth = 2;
    softtabstop = 2;
    expandtab = true;

    # for colorizer / custom color schemes
    termguicolors = true;

    number = true;
    relativenumber = true;
    showtabline = 2; # dart.nvim lives in the tabline
    clipboard = "unnamedplus";
  };

  globals.mapleader = " ";

  # non-nixvim plugin: dart.nvim
  extraPlugins = [ dart-nvim ];

  # dart.nvim needs setup(); bind its tabline explicitly
  extraConfigLua = ''
    require("dart").setup({})
    vim.opt.tabline = "%!v:lua.require'dart'.gen_tabline()"
    -- ElixirLS: use the official installer build (nixpkgs' package is broken:
    -- its mix install can't fetch vendored deps). Matches system Elixir 1.20/OTP 28.
    vim.lsp.config("elixirls", {
      cmd = { "/home/cluefulTrickster/Applications/elixir-ls/language_server.sh" },
    })
    vim.lsp.enable("elixirls")
  '';

  plugins = {
    telescope = {
      enable = true;
      keymaps = {
        "<leader>fb" = {
          action = "buffers";
          options.desc = "Buffers";
        };
        "<leader>ff" = {
          action = "find_files";
          options.desc = "Find Files";
        };
        "<leader>fg" = {
          action = "live_grep";
          options.desc = "Live grep";
        };
      };
    };

    which-key.enable = true;

    haskell-tools.enable = true;
    toggleterm.enable = true;

    treesitter = {
      enable = true;
      highlight.enable = true;
      indent.enable = true;
      folding.enable = true;
    };

    oil.enable = true;

    lualine = {
      enable = true;
      settings.options.theme = "nightfly";
    };

    gitsigns.enable = true;

    colorizer.enable = true;

    trouble.enable = true; # i will add keymaps later

    none-ls.enable = true;

    lspconfig.enable = true;
    blink-cmp.enable = true;
    colorful-menu.enable = true;
    inc-rename.enable = true;

    vim-suda.enable = true;

    # the vault (was: obsidian.nvim in the lazy config)
    obsidian = {
      enable = true;
      settings = {
        legacy_commands = false;
        workspaces = [
          {
            name = "charlotte's web";
            path = "~/vault";
          }
        ];
      };
    };
  };

  keymaps = [
    {
      mode = "n";
      key = "<leader>bn";
      action = "<cmd>enew<cr>";
      options.desc = "Buffer: new empty";
    }
    {
      mode = "n";
      key = "<leader>bd";
      action = "<cmd>bdelete<cr>";
      options.desc = "Buffer: close (keep window)";
    }
    {
      mode = "n";
      key = "<leader>bD";
      action = "<cmd>bwipeout<cr>";
      options.desc = "Buffer: wipe out";
    }
    {
      mode = "n";
      key = "<leader>bl";
      action = "<cmd>Telescope buffers<cr>";
      options.desc = "Buffer: list";
    }
    {
      mode = "n";
      key = "<leader>bp";
      action = "<cmd>buffer #<cr>";
      options.desc = "Buffer: previous";
    }
    {
      mode = "n";
      key = "<leader>fd";
      action = "<cmd>Dart.pick<cr>";
      options.desc = "Dart: pick buffer";
    }
    {
      mode = "n";
      key = "<leader>fe";
      action = "<cmd>Oil<cr>";
      options.desc = "Oil: file explorer";
    }
    {
      mode = "n";
      key = "<leader>fq";
      action = "<cmd>ToggleTerm<cr>";
      options.desc = "Toggle terminal";
    }
    {
      mode = "n";
      key = "<leader>os";
      action = "<cmd>Obsidian search<cr>";
      options.desc = "Vault: search notes";
    }
    {
      mode = "n";
      key = "<leader>oo";
      action = "<cmd>Obsidian quick_switch<cr>";
      options.desc = "Vault: quick switch";
    }
  ];

  lsp = {
    servers = {
      ast_grep.enable = true;
      astro.enable = true;
      clangd.enable = true;
      clojure_lsp.enable = true;
      elixirls.enable = false;
      fish_lsp.enable = true;
      glsl_analyzer.enable = true;
      gopls.enable = true;
      graphql.enable = true;
      html.enable = true;
      jqls.enable = true;
      jsonls.enable = true;
      lua_ls.enable = true;
      markdown_oxide.enable = true;
      nixd.enable = true;
      ruff.enable = true;
      ty.enable = true;
      sqls.enable = true;
      tailwindcss.enable = true;
      taplo.enable = true;
      ts_ls.enable = true;
      wasm_language_tools.enable = true;
      wgsl_analyzer.enable = true;
      yamlls.enable = true;
    };
  };
}
