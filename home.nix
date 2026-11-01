{
  config,
  pkgs,
  hyprsplit,
  ...
}:
{
  home.username = "ju";
  home.homeDirectory = "/home/ju";
  home.stateVersion = "25.05";

  programs.bash.enable = true;
  programs.fish.enable = true;

  # User-specific packages
  home.packages = with pkgs; [
    # Terminal applications
    kitty
    fastfetch
    bat
    bottom
    htop
    tmux
    fzf
    ouch
    helix
    eza
    dust
    ripgrep
    fd
    tree
    opencode
    lazygit
    curl
    vlc
    qimgv
    kdePackages.gwenview

    texliveFull
    # qemu_full
    # (pkgs.qemu_full.override {
    #   enableDocs = false;
    #   cephSupport = false;
    # })
    virt-manager

    # GUI Applications
    # ungoogled-chromium
    keepassxc

    # Wayland utilities
    nwg-displays
    swayidle
    swaylock-effects
    wlogout
  ];

  wayland.windowManager.hyprland = {
    enable = true;

    # Hyprland 0.56 Lua config. hyprsplit is used as its Lua library, not the
    # legacy plugin (the plugin refuses to load with a lua config).
    configType = "lua";

    extraLuaFiles = {
      hyprsplit.content = builtins.readFile "${hyprsplit}/init.lua";

      main = ''
        local mod = "SUPER"
        local terminal = "foot"
        local menu = "rofi -show drun"
        local hyprsplit = require("hyprsplit")

        -- keep hyprsplit's per-monitor workspace count in sync with the binds below
        hyprsplit.config({ num_workspaces = 9 })

        hl.config({
          animations = { enabled = true },
          decoration = {
            rounding = 6,
            active_opacity = 1.0,
            inactive_opacity = 0.8,
            blur = { enabled = true, size = 3 },
          },
          dwindle = {
            force_split = 2,
            preserve_split = true,
          },
          input = {
            follow_mouse = 1,
            sensitivity = 0,
            touchpad = {
              natural_scroll = true,
              disable_while_typing = true,
            },
          },
        })

        hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
        hl.animation({ leaf = "windows", enabled = true, speed = 1, times = 3, bezier = "myBezier" })
        hl.animation({ leaf = "windowsOut", enabled = true, speed = 1, times = 3, bezier = "default", style = "popin 80%" })
        hl.animation({ leaf = "border", enabled = true, speed = 1, times = 4, bezier = "default" })
        hl.animation({ leaf = "borderangle", enabled = false, speed = 0, times = 8, bezier = "default" })
        hl.animation({ leaf = "fade", enabled = true, speed = 1, times = 3, bezier = "default" })
        hl.animation({ leaf = "workspaces", enabled = true, speed = 1, times = 4, bezier = "default" })

        hl.monitor({ output = "eDP-1", mode = "1920x1200@60.03", position = "0x0", scale = 1.0 })
        hl.monitor({ output = "DP-4", mode = "2560x1440@59.95", position = "1440x0", scale = 1.0, transform = 1 })
        hl.monitor({ output = "DP-5", mode = "2560x1440@59.95", position = "2880x765", scale = 1.0 })
        hl.monitor({ output = "DP-7", mode = "2560x1440@59.95", position = "0x0", scale = 1.0, transform = 1 })

        hl.env("XDG_DATA_DIRS", "$HOME/.nix-profile/share:/nix/var/nix/profiles/default/share:/run/current-system/sw/share:/usr/share:/usr/local/share")
        hl.env("XDG_SESSION_TYPE", "wayland")
        hl.env("XCURSOR_SIZE", "18")
        hl.env("HYPRCURSOR_SIZE", "18")

        hl.device({ name = "pixart-usb-optical-mouse", sensitivity = -1 })

        hl.bind(mod .. " + S", hl.dsp.exec_cmd("grimblast copy area"))
        hl.bind(mod .. " + P", hl.dsp.exec_cmd(menu))
        hl.bind(mod .. " + return", hl.dsp.exec_cmd(terminal))
        hl.bind(mod .. " + SHIFT + L", hl.dsp.exec_cmd("hyprlock"))
        hl.bind(mod .. " + C", hl.dsp.window.close())
        hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("magic"))
        hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

        hl.bind(mod .. " + H", hl.dsp.focus({ direction = "left" }))
        hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }))
        hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }))
        hl.bind(mod .. " + L", hl.dsp.focus({ direction = "right" }))
        hl.bind(mod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
        hl.bind(mod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))

        hl.bind(mod .. " + comma", hl.dsp.focus({ monitor = "-1" }))
        hl.bind(mod .. " + period", hl.dsp.focus({ monitor = "+1" }))
        hl.bind(mod .. " + SHIFT + comma", hl.dsp.window.move({ monitor = "-1" }))
        hl.bind(mod .. " + SHIFT + period", hl.dsp.window.move({ monitor = "+1" }))

        -- hyprsplit: workspaces are split per monitor
        for i = 1, 9 do
          hl.bind(mod .. " + " .. i, hyprsplit.dsp.focus({ workspace = i }))
          hl.bind(mod .. " + SHIFT + " .. i, hyprsplit.dsp.window.move({ workspace = i }))
        end

        hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
        hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
      '';
    };
  };
  services.wayle = {
    enable = true;

    settings = {
      bar.layout = [
        {
          monitor = "*";
          left = [ "hyprland-workspaces" ];
          center = [ "clock" ];
          right = [ "network" "bluetooth" "volume" "power" "brightness" "battery" "systray" "notifications" ];
        }
      ];

      modules.hyprland-workspaces = {
        min-workspace-count = 9;
        show-special = true;
        # hyprsplit addresses workspaces per monitor, so label them 1..9 on every bar
        numbering = "relative";
      };

      modules.power.left-click = "dropdown:power";
    };
  };

  programs.neovim.defaultEditor = true;
  programs.nvf = {
    enable = true;
    enableManpages = true;

    settings.vim = {
      viAlias = false;
      vimAlias = true;

      searchCase = "smart";
      options.scrolloff = 5;
      options.wrap = false;
      options.colorcolumn = "80,120";
      options.autoread = true;

      clipboard = {
        enable = true;
        providers.wl-copy.enable = true;
        registers = "unnamedplus";
      };

      statusline.lualine.enable = true;
      telescope.enable = true;
      autocomplete.nvim-cmp.enable = true;
      dashboard.alpha.enable = true;
      notes.todo-comments.enable = true;

      binds = {
        whichKey.enable = true;
        # cheatsheet.enable = true;
      };

      git = {
        enable = true;
        neogit.enable = true;
      };

      utility = {
        motion.flash-nvim.enable = true;
        surround.enable = true;
      };

      extraPlugins = {
        # Opencode = {
        #   package = pkgs.vimPlugins.opencode-nvim;
        # };
        lush = {
          package = pkgs.vimPlugins.lush-nvim;
        };
        zenbones = {
          package = pkgs.vimPlugins.zenbones-nvim;
          setup = ''
            vim.cmd('colorscheme neobones')
            vim.cmd('set background=light')
          '';
        };
        photon = {
          package = pkgs.vimUtils.buildVimPlugin {
            pname = "photon";
            version = "1.0.0";
            src = pkgs.fetchFromGitHub {
              owner = "axvr";
              repo = "photon.vim";
              rev = "master";
              hash = "sha256-kM7WP03uE20yr0nCusB3ncHzgtEYxqNzoNoQGen9p+o=";
            };
          };
          # setup = ''
          #   vim.cmd('colorscheme antiphoton')
          # '';
        };
      };

      languages = {
        enableTreesitter = true;
        enableFormat = true;

        nix.enable = true;
        python.enable = true;
        # csharp = {
        #   enable = true;
        #   lsp.server = "omnisharp";
        # };

        rust = {
          enable = true;
                                        # crates.enable = true;
                                        # lsp.opts = ''
                                        #   ['rust-analyzer'] = {
                                        #     cargo = {allFeature = true},
                                        #     procMacro = {
                                        #       enable = true,
                                        #     },
                                        #   },
                                        # '';
        };
        clang.enable = true;
        markdown.enable = true;
      };

      lsp = {
        enable = true;
      };
    };
  };

  programs.tmux = {
    enable = true;
    clock24 = true;
    mouse = true;
    keyMode = "vi";
    baseIndex = 1;
    customPaneNavigationAndResize = true;
    escapeTime = 0;
  };

  # Enable desktop entries for GUI applications
  targets.genericLinux.enable = true;
  xdg.enable = true;
  xdg.mime.enable = true;
  xdg.mimeApps.enable = true;

  programs.git = {
    enable = true;
    lfs.enable = true;
    extraConfig = {
      branch.sort = "-committerdate";
      column.ui = "auto";
      commit.verbose = true;
      diff = {
        algorithm = "histogram";
        colorMoved = "plain";
        mnemonicPrefix = true;
        renames = true;
      };
      fetch = {
        all = true;
        prune = true;
        pruneTags = true;
      };
      init.defaultBranch = "main";
      merge.conflictStyle = "zdiff3";
      pull.rebase = true;
      push = {
        autoSetupRemote = true;
        default = "simple";
        followTags = true;
      };
      rebase = {
        autoSquash = true;
        autoStash = true;
        updateRefs = true;
      };
      rerere = {
        autoUpdate = true;
        enabled = true;
      };
      tag.sort = "version:refname";
    };
  };

  programs.foot = {
    enable = true;
    settings = {
      main = {
        font = "Iosevka Nerd Font:size=12";
        dpi-aware = "yes";
      };

      security = {
        osc52 = "enabled";
      };

      colors = {
        # alpha = 0.9;
        foreground = "4c4f69";
        background = "eff1f5";

        regular0 = "5c5f77";
        regular1 = "d20f39";
        regular2 = "40a02b";
        regular3 = "df8e1d";
        regular4 = "1e66f5";
        regular5 = "ea76cb";
        regular6 = "179299";
        regular7 = "acb0be";

        bright0 = "6c6f85";
        bright1 = "d20f39";
        bright2 = "40a02b";
        bright3 = "df8e1d";
        bright4 = "1e66f5";
        bright5 = "ea76cb";
        bright6 = "179299";
        bright7 = "bcc0cc";

        cursor = "eff1f5 dc8a78";

        selection-foreground = "4c4f69";
        selection-background = "ccced7";

        search-box-no-match = "dce0e8 d20f39";
        search-box-match = "4c4f69 ccd0da";

        jump-labels = "dce0e8 fe640b";
        urls = "1e66f5";
      };

      mouse = {
        hide-when-typing = "yes";
      };
    };
  };
}
