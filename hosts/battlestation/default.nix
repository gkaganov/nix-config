{ inputs, hostName, pkgs, ... }:

{
  imports = [
    ../../modules/common.nix
    ../../modules/wsl.nix
    ../../modules/sway/sway.nix
    ../../modules/idea-oss-wayland.nix
    ../../modules/llama-wsl.nix
  ];

  environment = {
    systemPackages = with pkgs; [
      (antlr.override { jre = jdk25_headless; })
      git
      dua # disk usage analyzer
      progress # show cp/mv progress
    ];
    etc.java.source = pkgs.jdk25_headless;
  };

  programs.java = {
    enable = true;
    package = pkgs.jdk25_headless;
  };

  networking.firewall.allowedTCPPorts = [ 8080 ];

  home-manager.users.nixos = { pkgs, ... }: {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;

      extraLuaConfig = ''
        vim.opt.termguicolors = true

        vim.opt.number = true
        vim.opt.relativenumber = true
        vim.opt.clipboard = "unnamedplus"

        local transparent_groups = {
          "Normal",
          "NormalFloat",
          "SignColumn",
          "EndOfBuffer",
          "LineNr",
          "CursorLineNr",
          "Folded",
          "NonText",
          "StatusLine",
          "StatusLineNC",
          "TabLine",
          "TabLineFill",
          "VertSplit",
          "WinSeparator",
        }

        local function make_transparent()
          for _, group in ipairs(transparent_groups) do
            vim.api.nvim_set_hl(0, group, { bg = "none" })
          end
        end

        make_transparent()

        vim.api.nvim_create_autocmd("ColorScheme", {
          callback = make_transparent,
        })
      '';
    };
  };

  system.stateVersion = "25.11";
}

