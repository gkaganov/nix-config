{ inputs, hostName, pkgs, ... }:

{
  imports = [
    ../../modules/common.nix
    ../../modules/wsl.nix
    ../../modules/sway/sway.nix
     ../../modules/idea-oss-wayland.nix
    ../../modules/idea-test.nix
    ../../modules/eclipse.nix
  ];

  environment = {
    systemPackages = with pkgs; [
      git
      dua # disk usage analyzer
      progress # show cp/mv progress
      podman-compose
      maven mvnd
      dbeaver-bin
      postman
    ];
    etc.java.source = pkgs.jdk17_headless;
  };

  nixpkgs.config.allowUnfree = true;

  programs.java = {
    enable = true;
    package = pkgs.jdk17_headless;
  };

  virtualisation = {
    containers.containersConf.settings = {
      engine = {
        compose_providers = [ "/run/current-system/sw/bin/podman-compose" ];
        compose_warning_logs = false;
      };
    };
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings = { dns_enabled = true; };
    };
  };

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
  
  environment = {
    variables = {
      ARTIF_AFIDA_USERNAME = "";
      ARTIF_AFIDA_PASSWORD = "";
    };
    interactiveShellInit = ''
      PSLIFE_BASE_DIR=/home/nixos/projects/pslife
      DOCKER_BASE_DIR=/home/nixos/projects/flh-pslife-docker

      install-bom () {
        mvn -f $PSLIFE_BASE_DIR/flh-pslife-bom/pom.xml install
      }

      install-full () {( set -e
        install-bom
        mvnd -DskipTests -f $PSLIFE_BASE_DIR/flh-pslife-parent/pom.xml clean install
        deploy
      )}

      install () {( set -e
        install-bom
        mvn -f $PSLIFE_BASE_DIR/flh-pslife-parent/pom.xml \
            -DskipTests \
            -T8 \
            -pl '!flh.pslife.domain:flh-pslife-domain-parent' \
            -pl '!flh.pslife.domain:flh.pslife.domain.modell' \
            -pl '!flh.pslife.domain:flh.pslife.domain.modell.edit' \
            -pl '!flh.pslife.domain:flh.pslife.domain.modell.gettext' \
            -pl '!flh.pslife.domain:flh.pslife.domain.produkte' \
            -pl '!flh.pslife.domain:flh-pslife-domain-gen' \
            -pl '!flh.pslife.domain:flh-pslife-domain-produkte-gen' \
            -pl '!flh.pslife.domain:flh-pslife-domain' \
            -pl '!flh.pslife.persistence:flh-pslife-domain-persistence' \
            clean install
        deploy
      )}

      deploy() {
        $DOCKER_BASE_DIR/deploy-ear.sh $PSLIFE_BASE_DIR/flh-pslife-ear/flh-pslife-ear/target/flh-pslife-ear-*-SNAPSHOT-install.zip
      }
    '';
  };

  system.stateVersion = "25.11";
}

