{ lib, ... }:
{
  opts = {
    # indentation
    tabstop = 2;
    shiftwidth = 2;
    softtabstop = 2;
    expandtab = true;

    # for colorizer / custom color schemes
    termguicolors = true;
  };

  globals.mapleader = " ";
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
      };
    };
    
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

    # not quite yet......
    # obsidian.enable = true;
  };
  lsp = {
    servers = {
      ast_grep.enable = true;
      astro.enable = true;
      clangd.enable = true;
      clojure_lsp.enable = true;
      elixirls.enable = true;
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
