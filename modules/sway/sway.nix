{ config, pkgs, lib, inputs, ... }:

{
  imports = [
    inputs.home-manager.nixosModules.home-manager
  ];

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [
      foot
      fuzzel
      swaybg
      wl-clipboard
      grim
      slurp
      mako
      waybar
      bibata-cursors
    ];
  };

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  services.dbus.enable = true;
  security.polkit.enable = true;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    dejavu_fonts
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    QT_QPA_PLATFORM = "wayland";
    SDL_VIDEODRIVER = "wayland";
    CLUTTER_BACKEND = "wayland";
    GDK_BACKEND = "wayland";
    GTK_CSD = "0";

    _JAVA_AWT_WM_NONREPARENTING = "1";
    XDG_CURRENT_DESKTOP = "sway";
    XDG_SESSION_TYPE = "wayland";

    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "32";
  };

  environment.systemPackages = with pkgs; [
    sway
    foot
    fuzzel
    mako
    waybar
    wl-clipboard
    grim
    slurp
    swaybg
    dbus
    bash
    coreutils
    procps
    playerctl
    pavucontrol
    pamixer
    brightnessctl
    jq
    bibata-cursors
  ];

  environment.etc."xdg/applications/sway-nested.desktop".text = ''
    [Desktop Entry]
    Name=Sway (Nested)
    Comment=Nested Sway session inside WSLg
    Exec=sh -lc "dbus-run-session env WLR_BACKENDS=wayland sway"
    Type=Application
    Terminal=false
    Categories=System;
  '';

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;

  home-manager.users.nixos = { pkgs, ... }: {
    home.stateVersion = "25.11";

    home.pointerCursor = {
      gtk.enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
      size = 32;
    };

    gtk = {
      enable = true;

      font = {
        name = "JetBrainsMono Nerd Font";
        size = 10;
      };

      gtk3.extraConfig = {
        gtk-decoration-layout = "";
        gtk-application-prefer-dark-theme = 0;
      };

      gtk4.extraConfig = {
        gtk-decoration-layout = "";
        gtk-application-prefer-dark-theme = 0;
      };
    };

    home.packages = with pkgs; [
      foot
      fuzzel
      waybar
      mako
      swaybg
      wl-clipboard
      grim
      slurp
      procps
    ];

    home.file.".local/bin/clipboard-push-windows" = {
      executable = true;
      text = ''
        #!${pkgs.bash}/bin/bash
        set -euo pipefail

        text="$(${pkgs.wl-clipboard}/bin/wl-paste 2>/dev/null || true)"
        printf '%s' "$text" | clip.exe
      '';
    };

    home.file.".local/bin/clipboard-pull-windows" = {
      executable = true;
      text = ''
        #!${pkgs.bash}/bin/bash
        set -euo pipefail

        text="$(powershell.exe -NoProfile -Command 'Get-Clipboard -Raw' 2>/dev/null || true)"
        text="''${text//$'\r'/}"
        printf '%s' "$text" | ${pkgs.wl-clipboard}/bin/wl-copy
      '';
    };

    programs.foot = {
      enable = true;
      server.enable = true;
      settings = {
        main = {
          font = "JetBrainsMono Nerd Font Mono:size=11";
          pad = "12x12";
        };

        cursor = {
          style = "beam";
          blink = "yes";
        };

        mouse.hide-when-typing = "yes";

        colors = {
          alpha = "0.985";

          foreground = "202124";
          background = "f4f4f5";

          cursor = "f4f4f5 d20f39";

          regular0 = "202124";
          regular1 = "b00020";
          regular2 = "1f7a1f";
          regular3 = "a65f00";
          regular4 = "0057c2";
          regular5 = "6f2dbd";
          regular6 = "007c89";
          regular7 = "6f737a";

          bright0 = "4b4f57";
          bright1 = "d20f39";
          bright2 = "2f9e44";
          bright3 = "df8e1d";
          bright4 = "1e66f5";
          bright5 = "8839ef";
          bright6 = "179299";
          bright7 = "9ca0aa";
        };
      };
    };

    programs.fuzzel = {
      enable = true;
      settings = {
        main = {
          font = "JetBrainsMono Nerd Font Mono:size=11";
          width = 48;
          lines = 10;
          horizontal-pad = 18;
          vertical-pad = 14;
          inner-pad = 10;
          icons-enabled = "yes";
        };

        border = {
          width = 2;
          radius = 12;
        };

        colors = {
          background = "f4f4f5f2";
          text = "202124ff";
          match = "b00020ff";
          selection = "e1e3e8ff";
          selection-text = "202124ff";
          selection-match = "b00020ff";
          border = "d20f39ff";
        };
      };
    };

    services.mako = {
      enable = true;
      settings = {
        default-timeout = 5000;
        border-radius = 12;
        border-size = 2;
        padding = "14,18";
        margin = "16";
        width = 420;
        height = 140;
        layer = "overlay";
        anchor = "top-right";
        font = "JetBrainsMono Nerd Font Mono 11";

        background-color = "#f4f4f5f2";
        text-color = "#202124";
        border-color = "#d20f39";
        progress-color = "over #d20f39";
      };
    };

    programs.waybar = {
      enable = true;

      settings = {
        mainBar = {
          layer = "top";
          position = "top";

          height = 22;
          margin-top = 0;
          margin-left = 4;
          margin-right = 4;
          margin-bottom = 0;
          spacing = 3;

          modules-left = [ "sway/workspaces" "sway/window" ];
          modules-center = [ "clock" ];
          modules-right = [ "pulseaudio" "cpu" "memory" "tray" ];

          "sway/workspaces" = {
            disable-scroll = false;
            all-outputs = true;
          };

          "sway/window" = {
            max-length = 90;
          };

          clock = {
            format = " {:%a %d.%m %H:%M}";
            tooltip-format = "<big>{:%Y-%m-%d}</big>\n<tt>{calendar}</tt>";
          };

          pulseaudio = {
            format = "{icon} {volume}%";
            format-muted = "󰝟 muted";
            format-icons = {
              default = [ "" "" "" ];
            };
            on-click = "pavucontrol";
          };

          cpu = {
            format = " {usage}%";
          };

          memory = {
            format = " {}%";
          };

          tray = {
            spacing = 5;
          };
        };
      };

      style = ''
        * {
          border: none;
          min-height: 0;
          font-family: "JetBrainsMono Nerd Font", "JetBrainsMono Nerd Font Mono";
          font-size: 10px;
          font-weight: 600;
        }

        window#waybar {
          background: transparent;
        }

        #workspaces,
        #window {
          margin: 1px 2px;
          padding: 0 6px;
          border-radius: 6px;
          background: rgba(32, 33, 36, 0.90);
          color: #f4f4f5;
          border: 1px solid rgba(255, 255, 255, 0.08);
          text-shadow: none;
        }

        #workspaces button {
          padding: 0 5px;
          margin: 0;
          border-radius: 5px;
          color: #f4f4f5;
          background: transparent;
          text-shadow: none;
        }

        #workspaces button.focused {
          background: rgba(255, 255, 255, 0.18);
          color: #ffffff;
        }

        #workspaces button.urgent {
          background: rgba(210, 15, 57, 0.90);
          color: #ffffff;
        }

        #clock,
        #pulseaudio,
        #cpu,
        #memory,
        #tray {
          margin: 1px 2px;
          padding: 0 5px;
          border-radius: 5px;
          background: transparent;
          color: #202124;
          text-shadow: 0 1px 2px rgba(255, 255, 255, 0.95);
          min-width: 0;
        }

        #tray {
          padding-right: 6px;
        }

        tooltip {
          background: rgba(244, 244, 245, 0.98);
          border: 1px solid rgba(210, 15, 57, 0.60);
          border-radius: 8px;
        }

        tooltip label {
          color: #202124;
          font-size: 10px;
          font-weight: 600;
          text-shadow: none;
        }
      '';
    };

    wayland.windowManager.sway = {
      enable = true;
      package = null;
      systemd.enable = true;
      checkConfig = false;

      config =
        let
          mod = "Mod1";
        in {
          modifier = mod;
          terminal = "${pkgs.foot}/bin/footclient";
          menu = "${pkgs.fuzzel}/bin/fuzzel";

          bars = [];

          fonts = {
            names = [ "JetBrainsMono Nerd Font Mono" ];
            size = 10.0;
          };

          output = {
            "*" = {
              mode = "1920x1200";
              scale = "1";
              bg = "/home/nixos/projects/nix-config/modules/sway/media/japan4k.jpg fill";
            };
          };

          gaps = {
            inner = 4;
            outer = 0;
            top = 0;
          };

          window = {
            border = 2;
            titlebar = false;
            hideEdgeBorders = "smart";
          };

          floating = {
            border = 2;
            titlebar = false;
            modifier = mod;
          };

          focus = {
            wrapping = "no";
            followMouse = true;
            newWindow = "smart";
            mouseWarping = "output";
          };

          workspaceAutoBackAndForth = false;
          workspaceLayout = "default";

          startup = [
            { command = "${pkgs.mako}/bin/mako"; }
            { command = "${pkgs.foot}/bin/foot --server"; }
            {
              command = "${pkgs.bash}/bin/sh -c '${pkgs.procps}/bin/pkill waybar || true; ${pkgs.waybar}/bin/waybar'";
              always = true;
            }
            { command = "${pkgs.sway}/bin/swaymsg fullscreen enable"; }
          ];

          keybindings = {
            # Launcher / terminal
            "${mod}+Shift+Return" = "exec ${pkgs.foot}/bin/footclient";
            "${mod}+d" = "exec ${pkgs.fuzzel}/bin/fuzzel";

            # Session / window control
            "${mod}+Shift+q" = "kill";
            "${mod}+Shift+r" = "reload";
            "${mod}+Shift+e" = "exit";
            "${mod}+Escape" = "exit";

            # Focus
            "${mod}+h" = "focus left";
            "${mod}+j" = "focus down";
            "${mod}+k" = "focus up";
            "${mod}+l" = "focus right";

            "${mod}+Left" = "focus left";
            "${mod}+Down" = "focus down";
            "${mod}+Up" = "focus up";
            "${mod}+Right" = "focus right";

            "${mod}+a" = "focus parent";
            "${mod}+space" = "focus mode_toggle";

            # Move
            "${mod}+Shift+h" = "move left";
            "${mod}+Shift+j" = "move down";
            "${mod}+Shift+k" = "move up";
            "${mod}+Shift+l" = "move right";

            "${mod}+Shift+Left" = "move left";
            "${mod}+Shift+Down" = "move down";
            "${mod}+Shift+Up" = "move up";
            "${mod}+Shift+Right" = "move right";

            # Layout
            "${mod}+f" = "fullscreen toggle";
            "${mod}+b" = "splith";
            "${mod}+Shift+v" = "splitv";
            "${mod}+s" = "layout stacking";
            "${mod}+w" = "layout tabbed";
            "${mod}+e" = "layout toggle split";

            # Floating / scratchpad
            "${mod}+Shift+space" = "floating toggle";
            "${mod}+minus" = "scratchpad show";
            "${mod}+Shift+minus" = "move scratchpad";

            # Resize mode
            "${mod}+r" = "mode resize";

            # Clipboard bridge
            "${mod}+c" = "exec /home/nixos/.local/bin/clipboard-push-windows";
            "${mod}+v" = "exec /home/nixos/.local/bin/clipboard-pull-windows";

            # Workspaces
            "${mod}+1" = "workspace number 1";
            "${mod}+2" = "workspace number 2";
            "${mod}+3" = "workspace number 3";
            "${mod}+4" = "workspace number 4";
            "${mod}+5" = "workspace number 5";
            "${mod}+6" = "workspace number 6";
            "${mod}+7" = "workspace number 7";
            "${mod}+8" = "workspace number 8";
            "${mod}+9" = "workspace number 9";
            "${mod}+0" = "workspace number 10";

            "${mod}+Shift+1" = "move container to workspace number 1";
            "${mod}+Shift+2" = "move container to workspace number 2";
            "${mod}+Shift+3" = "move container to workspace number 3";
            "${mod}+Shift+4" = "move container to workspace number 4";
            "${mod}+Shift+5" = "move container to workspace number 5";
            "${mod}+Shift+6" = "move container to workspace number 6";
            "${mod}+Shift+7" = "move container to workspace number 7";
            "${mod}+Shift+8" = "move container to workspace number 8";
            "${mod}+Shift+9" = "move container to workspace number 9";
            "${mod}+Shift+0" = "move container to workspace number 10";

            # Screenshot
            "Print" = "exec ${pkgs.grim}/bin/grim -g \"$(${pkgs.slurp}/bin/slurp)\" - | ${pkgs.wl-clipboard}/bin/wl-copy";
          };

          modes = {
            resize = {
              h = "resize shrink width 20 px";
              j = "resize grow height 20 px";
              k = "resize shrink height 20 px";
              l = "resize grow width 20 px";

              Left = "resize shrink width 20 px";
              Down = "resize grow height 20 px";
              Up = "resize shrink height 20 px";
              Right = "resize grow width 20 px";

              Return = "mode default";
              Escape = "mode default";
            };
          };

          colors = {
            focused = {
              border = "#d20f39";
              background = "#d20f39";
              text = "#ffffff";
              indicator = "#d20f39";
              childBorder = "#d20f39";
            };

            focusedInactive = {
              border = "#8c8f99";
              background = "#e1e3e8";
              text = "#202124";
              indicator = "#8c8f99";
              childBorder = "#8c8f99";
            };

            unfocused = {
              border = "#9ca0aa";
              background = "#e1e3e8";
              text = "#202124";
              indicator = "#9ca0aa";
              childBorder = "#9ca0aa";
            };

            urgent = {
              border = "#d20f39";
              background = "#d20f39";
              text = "#ffffff";
              indicator = "#d20f39";
              childBorder = "#d20f39";
            };

            placeholder = {
              border = "#000000";
              background = "#0c0c0c";
              text = "#ffffff";
              indicator = "#000000";
              childBorder = "#0c0c0c";
            };

            background = "#ffffff";
          };
        };

      extraConfigEarly = ''
        include /etc/sway/config.d/nixos.conf
        xwayland disable
      '';

      extraConfig = ''
        for_window [window_type="dialog"] floating enable, border pixel 2
        for_window [window_type="utility"] floating enable, border pixel 2
        for_window [window_type="toolbar"] floating enable, border pixel 2
        for_window [window_type="splash"] floating enable, border pixel 2
        for_window [window_role="pop-up"] floating enable, border pixel 2
        for_window [window_role="bubble"] floating enable, border pixel 2
        for_window [window_role="task_dialog"] floating enable, border pixel 2
        for_window [title="Open File"] floating enable, border pixel 2
        for_window [title="Save File"] floating enable, border pixel 2

        floating_minimum_size 320 x 160
        floating_maximum_size 3600 x 2000
      '';
    };
  };
}

