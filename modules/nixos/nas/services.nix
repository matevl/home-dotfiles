{
  lib,
  pkgs,
  ...
}:
let
  ports = import ./ports.nix;
  inherit (import ./sites.nix) domain sites url;

  filebrowserConfig = (pkgs.formats.yaml { }).generate "filebrowser.yaml" {
    http = {
      port = ports.filebrowser;
      trustProxyHeaders = true;
    };
    server = {
      sources = [
        {
          path = "/srv/storage";
          name = "Dossier personnel";
          config = {
            defaultEnabled = false;
          };
        }
        {
          path = "/srv/storage/shared";
          name = "Commun";
          config = {
            defaultEnabled = false;
          };
        }
      ];
    };
    auth = {
      adminUsername = "admin";
      methods = {
        password.enabled = false;
        proxy = {
          enabled = true;
          header = "Remote-User";
          logoutRedirectUrl = "${url "auth"}/logout";
        };
      };
    };
  };
in
{
  users.users.filebrowser = {
    isSystemUser = true;
    group = "users";
  };

  services = {
    cockpit = {
      enable = true;
      openFirewall = true;
      port = ports.cockpit;
      settings = {
        WebService = {
          AllowUnencrypted = true;
          ProtocolHeader = "X-Forwarded-Proto";
          Origins = lib.mkForce (
            lib.concatStringsSep " " [
              # Caddy / Tailscale
              (url "cockpit")
              "wss://${domain}:${toString sites.cockpit.listen}"
              # Direct IP
              "http://192.168.1.72:${toString ports.cockpit}"
              "https://192.168.1.72:${toString ports.cockpit}"
              "ws://192.168.1.72:${toString ports.cockpit}"
              "wss://192.168.1.72:${toString ports.cockpit}"
              "http://100.122.18.36:${toString ports.cockpit}"
              "https://100.122.18.36:${toString ports.cockpit}"
              "ws://100.122.18.36:${toString ports.cockpit}"
              "wss://100.122.18.36:${toString ports.cockpit}"
            ]
          );
        };
      };
    };

    forgejo = {
      enable = true;
      stateDir = "/srv/storage/forgejo";
      database.type = "sqlite3";
      lfs.enable = true;
      settings = {
        server = {
          DOMAIN = domain;
          SSH_DOMAIN = domain;
          ROOT_URL = "${url "git"}/";
          HTTP_ADDR = "127.0.0.1";
          HTTP_PORT = ports.forgejo;
          START_SSH_SERVER = true;
          SSH_PORT = ports.forgejoSsh;
          SSH_LISTEN_PORT = ports.forgejoSsh;
        };
        service = {
          DISABLE_REGISTRATION = true; # Only admin-created accounts
        };
      };
    };

    # Dashboard
    homepage-dashboard = {
      enable = true;
      openFirewall = false;
      listenPort = ports.homepage;
      allowedHosts = domain;
      settings = {
        title = "NAS Hub";
        theme = "dark";
      };
      services = [
        {
          "Docs & Notes" = [
            {
              "Aldine (LaTeX)" = {
                icon = "overleaf.png";
                href = url "latex";
                description = "Collaborative LaTeX editor";
              };
            }
            {
              Trilium = {
                icon = "trilium.png";
                href = url "trilium";
                description = "Knowledge base & notes";
              };
            }
          ];
        }
        {
          "Media & Files" = [
            {
              FileBrowser = {
                icon = "filebrowser.png";
                href = url "files";
                description = "Shared files & uploads";
              };
            }
            {
              Immich = {
                icon = "immich.png";
                href = url "photos";
                description = "Photos & videos backup";
              };
            }
            {
              Jellyfin = {
                icon = "jellyfin.png";
                href = url "jellyfin";
                description = "Movies & TV Shows";
              };
            }
            {
              Transmission = {
                icon = "transmission.png";
                href = url "torrent";
                description = "Torrent client";
              };
            }
          ];
        }
        {
          "Dev & Admin" = [
            {
              Cockpit = {
                icon = "cockpit.png";
                href = url "cockpit";
                description = "System & ZFS administration";
              };
            }
            {
              Dockge = {
                icon = "dockge.png";
                href = url "dockge";
                description = "Docker Compose stacks manager";
              };
            }
            {
              Forgejo = {
                icon = "forgejo.png";
                href = url "git";
                description = "Self-hosted Git repositories";
              };
            }
            {
              "Uptime Kuma" = {
                icon = "uptime-kuma.png";
                href = url "status";
                description = "Service monitoring & alerts";
              };
            }
          ];
        }
      ];
    };

    immich = {
      enable = true;
      host = "127.0.0.1";
      port = ports.immich;
      openFirewall = false;
      mediaLocation = "/srv/storage/immich";
      accelerationDevices = null;

      # Temporary workaround: python3.14-openexr fails to build in nixos-26.11
      machine-learning.enable = false;
    };

    logind.settings.Login = {
      IdleAction = "ignore";
      HandleSuspendKey = "ignore";
      HandleHibernateKey = "ignore";
    };

    transmission = {
      enable = true;
      openFirewall = false;
      package = pkgs.transmission_4;
      webHome = pkgs.flood-for-transmission;
      settings = {
        rpc-port = ports.transmission;
        rpc-bind-address = "127.0.0.1";
        rpc-whitelist-enabled = false;
        rpc-host-whitelist-enabled = false;
        download-dir = "/srv/storage/downloads";
        incomplete-dir = "/srv/storage/downloads/.incomplete";
        incomplete-dir-enabled = true;
      };
    };

    tinyauth = {
      enable = true;
      environmentFile = "/etc/tinyauth.env";
      settings = {
        APPURL = url "auth";
        COOKIE_SECURE = "true";
        SERVER_ADDRESS = "127.0.0.1";
        SERVER_PORT = ports.tinyauth;
      };
    };

    trilium-server = {
      enable = true;
      host = "127.0.0.1";
      port = ports.trilium;
    };

    uptime-kuma = {
      enable = true;
      settings = {
        HOST = "127.0.0.1";
        PORT = toString ports.uptimeKuma;
      };
    };
  };

  virtualisation.oci-containers = {
    backend = "docker";
    containers = {
      dockge = {
        image = "louislam/dockge:1";
        ports = [ "127.0.0.1:${toString ports.dockge}:5001" ];
        volumes = [
          "/var/run/docker.sock:/var/run/docker.sock"
          "/srv/dockge/data:/app/data"
          "/srv/stacks:/srv/stacks"
        ];
        environment = {
          DOCKGE_STACKS_DIR = "/srv/stacks";
        };
      };
    };
  };

  environment.systemPackages = [
    #pkgs.cockpit-zfs
    pkgs.cockpit
    pkgs.tinyauth
    pkgs.filebrowser-quantum
    (pkgs.writeShellScriptBin "tinyauth-user" ''
      set -euo pipefail

      if [ "$(id -u)" -ne 0 ]; then
        echo "Run as root: sudo tinyauth-user <set|del|list> [username]" >&2
        exit 1
      fi

      USERS_FILE="/etc/tinyauth.users"
      ENV_FILE="/etc/tinyauth.env"
      ACTION="''${1:-}"
      USERNAME="''${2:-}"

      if [ ! -f "$USERS_FILE" ]; then
        ${pkgs.coreutils}/bin/install -m 0600 -o root -g root /dev/null "$USERS_FILE"
      fi

      if [ ! -f "$ENV_FILE" ] || ! ${pkgs.gnugrep}/bin/grep -q "^TINYAUTH_AUTH_USERSFILE=" "$ENV_FILE"; then
        ${pkgs.coreutils}/bin/install -m 0600 -o root -g root /dev/null "$ENV_FILE"
        printf 'TINYAUTH_AUTH_USERSFILE=%s\n' "$USERS_FILE" > "$ENV_FILE"
      fi

      case "$ACTION" in
        set)
          if [ -z "$USERNAME" ]; then
            echo "Usage: sudo tinyauth-user set <username>" >&2
            exit 1
          fi
          # Creates the user or updates their password if they already exist
          ${pkgs.apacheHttpd}/bin/htpasswd -B "$USERS_FILE" "$USERNAME"
          ${pkgs.coreutils}/bin/chmod 600 "$USERS_FILE"
          ${pkgs.systemd}/bin/systemctl restart tinyauth.service
          echo "User '$USERNAME' saved and tinyauth restarted."
          ;;
        del)
          if [ -z "$USERNAME" ]; then
            echo "Usage: sudo tinyauth-user del <username>" >&2
            exit 1
          fi
          ${pkgs.apacheHttpd}/bin/htpasswd -D "$USERS_FILE" "$USERNAME"
          ${pkgs.systemd}/bin/systemctl restart tinyauth.service
          echo "User '$USERNAME' removed and tinyauth restarted."
          ;;
        list)
          ${pkgs.coreutils}/bin/cut -d: -f1 "$USERS_FILE"
          ;;
        *)
          echo "Usage: sudo tinyauth-user <set|del|list> [username]" >&2
          echo "  set <username>  Create user or update existing password" >&2
          echo "  del <username>  Remove user" >&2
          echo "  list            List all users" >&2
          exit 1
          ;;
      esac
    '')
  ];

  systemd = {
    services = lib.mkMerge [
      (lib.genAttrs [ "immich-server" "forgejo" "transmission" "docker" "filebrowser-quantum" ] (_: {
        requires = [ "zfs-import-tank.service" ];
        after = [
          "zfs-import-tank.service"
          "zfs-mount.service"
        ];
        unitConfig.AssertPathIsMountPoint = "/srv/storage";
      }))
      {
        filebrowser-quantum = {
          description = "File Browser Quantum";
          wantedBy = [ "multi-user.target" ];
          after = [ "network.target" ];
          environment = {
            FILEBROWSER_DATABASE_PATH = "/var/lib/filebrowser-quantum/filebrowser.sqlite";
          };
          serviceConfig = {
            User = "filebrowser";
            Group = "users";
            StateDirectory = "filebrowser-quantum";
            WorkingDirectory = "/var/lib/filebrowser-quantum";
            ExecStart = "${pkgs.filebrowser-quantum}/bin/filebrowser-quantum -c ${filebrowserConfig}";
            Restart = "on-failure";
          };
        };
      }
    ];

    targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
    };

    tmpfiles.rules = [
      "d /srv/storage 0775 root users -" # Shared ZFS pool mountpoint
      "d /srv/dockge/data 0755 root root -" # Dockge persistent data
      "d /srv/stacks 0755 root root -" # Docker Compose stacks
      "f /etc/tinyauth.env 0600 root root -" # Tinyauth secret and credentials
      "d /srv/storage/immich 0750 immich immich -" # Immich media library
      "d /srv/storage/downloads 0775 transmission users -" # Transmission download folder
      "d /srv/storage/downloads/.incomplete 0775 transmission users -" # Transmission incomplete folder
      "d /srv/storage/forgejo 0750 forgejo forgejo -" # Forgejo Git repositories and data
      "d /srv/storage/aldine 0755 root root -" # Aldine LaTeX root directory
      "d /srv/storage/aldine/data 0755 root root -" # Aldine projects and uploaded files
      "d /srv/storage/aldine/postgres 0700 999 999 -" # Aldine PostgreSQL database
    ];
  };
  nixpkgs.config.permittedInsecurePackages = [
    "immich-3.4.2"
  ];
}
