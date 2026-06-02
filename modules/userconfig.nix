{ pkgs, ... }:

{
  imports = [
    "/etc/nixos/eclipse.nix"
    "/etc/nixos/desktop.nix"
  ];

  environment.systemPackages = with pkgs; [
    vim
    git
    maven
    mvnd
    jetbrains.idea-oss
    podman-compose
    dbeaver-bin
    pgadmin4-desktopmode
  ];

  programs = with pkgs; {
    java = {
      enable = true;
      package = jdk17_headless;
    };
  };

  virtualisation = {
    containers.containersConf.settings = {
      engine = {
        compose_providers = ["/run/current-system/sw/bin/podman-compose"];
        compose_warning_logs = false;
      };
    };
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings = { dns_enabled = true; };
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
}

