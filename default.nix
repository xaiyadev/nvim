{ pkgs, lib, neovim-unwrapped ? pkgs.neovim-unwrapped, profile ? "personal" }:
let
  extraPackages = with pkgs; [
    # specific language servers
    bash-language-server
    vscode-langservers-extracted # HTML/CSS/JSON/ESLint lsp extracted from vscode
    dockerfile-language-server
    emmet-language-server
    lua-language-server
    pyright
    # pkgs.stylelint-lsp
    typescript-language-server
    vue-language-server
    yaml-language-server
    nil
    rust-analyzer 

    gopls
    go # TODO needed?

    # telescope packages
    ripgrep

    claude-code
  ];

  vimPlugins =
    with pkgs.vimPlugins;
    [
      nvim-lspconfig
      neo-tree-nvim
      bufferline-nvim
      snacks-nvim
      telescope-nvim
      trouble-nvim
      catppuccin-nvim
      indent-blankline-nvim
      lualine-nvim
      blink-cmp
      todo-comments-nvim
      diffview-plus-nvim
      claudecode-nvim
      vim-wakatime

      # configure treesitter
      nvim-treesitter-context
      nvim-treesitter.withAllGrammars

    ] 
    ++ lib.optional (profile != "blmedia") cord-nvim;
in
pkgs.wrapNeovimUnstable neovim-unwrapped {
  viAlias = true;
  vimAlias = true;

  # lua code to put into the generated init.lua file
  luaRcContent = 
    # global configurations
    ''
      vim.g.vue_ts_plugin_path = "${pkgs.vue-language-server}/lib/language-tools/packages/language-server"
      vim.g.wakatime_CLIPath = "${pkgs.wakatime-cli}/bin/wakatime-cli"
    ''
    # our init.lua
    + lib.fileContents ./config/init.lua;

  # add connections to nvim needed packages 
  wrapperArgs = [
    "--prefix" "PATH" ":" (lib.makeBinPath extraPackages)
    "--set" "NVIM_PROFILE" profile
    # get the rust src for the rust-analyer 
    "--set-default" "RUST_SRC_PATH" "${pkgs.rustPlatform.rustLibSrc}"
  ];

  plugins = [
    # install our own configuration as a plugin
    (pkgs.vimUtils.buildVimPlugin {
      name = "sylveon-config";
      src = ./config;
      doCheck = false;
    })
  ] ++ vimPlugins;
}
