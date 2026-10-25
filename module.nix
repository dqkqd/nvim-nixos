inputs: {
  config,
  options,
  wlib,
  lib,
  pkgs,
  ...
}: {
  imports = [wlib.wrapperModules.neovim];
  # NOTE: see the tips and tricks section or the bottom of this file + flake inputs to understand this value
  options.nvim-lib.neovimPlugins = lib.mkOption {
    readOnly = true;
    type = lib.types.attrsOf wlib.types.stringable;
    # Makes plugins autobuilt from our inputs available with
    # `config.nvim-lib.neovimPlugins.<name_without_prefix>`
    default = config.nvim-lib.pluginsFromPrefix "plugins-" inputs;
  };

  config = {
    settings.config_directory = ./.;
    specs.lzn = {
      data = with pkgs.vimPlugins; [
        lz-n
      ];
    };
    specs.general = {
      after = ["lzn"];
      runtimePkgs = with pkgs; [
        # lsp requires notify
        inotify-tools

        # snack picker requires sqlite
        sqlite

        # markdown
        prettier
        marksman
        markdownlint-cli2
        markdown-toc

        dprint

        # css
        vscode-langservers-extracted

        # make sure nix is always installed
        nixd
        alejandra
        deadnix

        # yaml
        yaml-language-server
        yamlfmt

        # haskell
        fourmolu
        hlint

        cmake-format
        taplo

        # python
        ty
        ruff

        # typst
        tinymist
        typstyle

        # toml
        tombi

        # spellcheck
        typos-lsp
      ];
      lazy = true;
      data = with pkgs.vimPlugins; [
        SchemaStore-nvim
        auto-session
        blink-cmp
        bufferline-nvim
        catppuccin-nvim
        conform-nvim
        crates-nvim
        fidget-nvim
        friendly-snippets
        gitsigns-nvim
        grug-far-nvim
        img-clip-nvim
        lazydev-nvim
        lualine-nvim
        markdown-preview-nvim
        marks-nvim
        mini-pairs
        multicursor-nvim
        nvim-lint
        nvim-treesitter.withAllGrammars
        nvim-ts-autotag
        nvim-web-devicons
        obsidian-nvim
        lean-nvim
        persistence-nvim
        rustaceanvim
        snacks-nvim
        trouble-nvim
        ts-comments-nvim
      ];
    };
  };
  config.specMods = {
    # # When this module is ran in an inner list,
    # # this will contain `config` of the parent spec
    # parentSpec ? null,
    # # and this will contain `options`
    # # otherwise they will be `null`
    # parentOpts ? null,
    # parentName ? null,
    # # and then config from this one, as normal
    # config,
    # # and the other module arguments.
    ...
  }: {
    # you could use this to change defaults for the specs
    # config.collateGrammars = lib.mkDefault (parentSpec.collateGrammars or false);
    # config.autoconfig = lib.mkDefault (parentSpec.autoconfig or false);
    # config.runtimeDeps = lib.mkDefault (parentSpec.runtimeDeps or false);
    # config.pluginDeps = lib.mkDefault (parentSpec.pluginDeps or false);
    # or something more interesting like:
    # add a runtimePkgs field to the specs themselves
    options.runtimePkgs =
      options.runtimePkgs
      // {
        description = ''
          A runtimePkgs spec field to put packages on the PATH
          If the spec is disabled, this value will not be included in the resulting neovim derivation
        '';
      };
    # You could do this too
    # config.before = lib.mkDefault [ "INIT_MAIN" ];
  };
  config.runtimePkgs = config.specCollect (acc: v: acc ++ (v.runtimePkgs or [])) [];

  options.settings.cats = lib.mkOption {
    readOnly = true;
    type = lib.types.attrsOf lib.types.bool;
    default = builtins.mapAttrs (_: v: v.enable) config.specs;
  };

  options.nvim-lib.pluginsFromPrefix = lib.mkOption {
    type = lib.types.raw;
    readOnly = true;
    default = prefix: inputs:
      lib.pipe inputs [
        builtins.attrNames
        (builtins.filter (s: lib.hasPrefix prefix s))
        (map (
          input: let
            name = lib.removePrefix prefix input;
          in {
            inherit name;
            value = config.nvim-lib.mkPlugin name inputs.${input};
          }
        ))
        builtins.listToAttrs
      ];
  };
}
