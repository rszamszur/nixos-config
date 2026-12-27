# Wolf: the Games on Whales streaming server for Moonlight clients. It is one
# Docker container, and it starts a further container for each app that a
# client opens. The setup follows upstream's quickstart (v2026.11):
# https://games-on-whales.github.io/wolf/stable/user/quickstart.html
#
# To pair, Moonlight shows a PIN and `journalctl -fu wolf` prints the URL of
# the page that takes it.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.remote-gaming;

  # Wolf bind-mounts NVIDIA_DRIVER_VOLUME_NAME into the app containers, so a
  # store path works where upstream uses a hand-built Docker volume.
  nvidiaDriver = pkgs.callPackage ./wolf-nvidia-driver.nix {
    nvidiaPackage = config.hardware.nvidia.package;
  };
in
{
  options.my.remote-gaming = {
    enable = lib.mkEnableOption "the Wolf game streaming server";
    gpuType = lib.mkOption {
      type = lib.types.enum [
        "nvidia"
        "software"
      ];
      default = "software";
      example = "nvidia";
      description = "Which GPU backend to use.";
    };
    image = lib.mkOption {
      type = lib.types.str;
      default = "ghcr.io/games-on-whales/wolf:stable";
      example = "ghcr.io/games-on-whales/wolf:v2026.11";
      description = ''
        Container image. The `stable` tag is the latest monthly release,
        `vYYYY.MM` is one release and `beta` is the development build.
      '';
    };
    autoUpdate = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Pull the image before each start, so that a moving tag follows
        upstream. Wolf starts from the local image when the pull fails.
      '';
    };
    dataDir = lib.mkOption {
      type = lib.types.str;
      default = "/etc/wolf";
      description = ''
        Host directory for Wolf's state: `cfg/config.toml` (apps and paired
        clients), the certificate, and the home directory of each app.
      '';
    };
    renderNode = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/dev/dri/renderD129";
      description = ''
        GPU that Wolf renders and encodes on. `null` is Wolf's default,
        /dev/dri/renderD128. Set it on a host with more than one GPU:
        `ls -l /sys/class/drm/renderD*/device/driver` shows the driver of
        each node.
      '';
    };
    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Open the Moonlight ports and mDNS discovery.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = (cfg.gpuType == "nvidia") -> config.hardware.nvidia.modesetting.enable;
        message = "my.remote-gaming needs hardware.nvidia.modesetting.enable.";
      }
    ];

    my.docker = {
      enable = true;
      enableNvidia = cfg.gpuType == "nvidia";
    };

    virtualisation.oci-containers = {
      backend = "docker"; # Wolf starts the apps through the Docker API.
      containers.wolf = {
        inherit (cfg) image;
        serviceName = "wolf";
        networks = [ "host" ];
        volumes = [
          "${cfg.dataDir}:/etc/wolf"
          "/run/docker.sock:/var/run/docker.sock"
          "/dev:/dev"
          "/run/udev:/run/udev"
        ]
        ++ lib.optional (cfg.gpuType == "nvidia") "${nvidiaDriver}:/usr/nvidia:ro";
        # For NVIDIA, the nodes that NixOS creates. Upstream also lists
        # /dev/nvidia-caps/*, which only nvidia-modprobe creates and which
        # Wolf does not hand to the apps either.
        devices = [
          "/dev/dri"
          "/dev/uinput"
          "/dev/uhid"
        ]
        ++ lib.optionals (cfg.gpuType == "nvidia") [
          "/dev/nvidia0"
          "/dev/nvidiactl"
          "/dev/nvidia-modeset"
          "/dev/nvidia-uvm"
          "/dev/nvidia-uvm-tools"
        ];
        environment = {
          WOLF_RENDER_NODE = lib.mkIf (cfg.renderNode != null) cfg.renderNode;
          NVIDIA_DRIVER_VOLUME_NAME = lib.mkIf (cfg.gpuType == "nvidia") "${nvidiaDriver}";
        };
        extraOptions = [
          "--device-cgroup-rule=c 13:* rmw" # all input devices, also later ones
          "--stop-timeout=45" # Wolf takes up to 30 s to stop its apps.
        ];
      };
    };

    systemd.services.wolf = {
      # A device node or the network can be late at boot.
      serviceConfig.RestartSec = 5;
      preStart = lib.mkIf cfg.autoUpdate ''
        image=${lib.escapeShellArg cfg.image}
        old=$(docker image inspect -f '{{.Id}}' "$image" 2>/dev/null || true)
        if timeout 15m docker pull --quiet "$image"; then
          new=$(docker image inspect -f '{{.Id}}' "$image")
          if [ -n "$old" ] && [ "$old" != "$new" ]; then
            docker image rm "$old" || true
          fi
        fi
      '';
    };

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = [
        47984 # HTTPS
        47989 # HTTP, with the pairing page
        48010 # RTSP
      ];
      allowedUDPPorts = [
        5353 # mDNS: Moonlight finds the host by itself
        47999 # control
        48100 # video
        48200 # audio
      ];
    };

    # Wolf creates the pads of its clients through uinput and uhid.
    boot.kernelModules = [
      "uinput"
      "uhid"
    ];
    services.udev = {
      # Upstream's file, unchanged. It gives Wolf uinput and uhid, and it
      # takes the virtual pads off the seat of the host session.
      packages = [
        (pkgs.writeTextDir "lib/udev/rules.d/85-wolf.rules" (builtins.readFile ./85-wolf.rules))
      ];
      # Upstream leaves the pads to the input group. The primary user is in
      # that group for Steam, so the host session would still read them.
      extraRules = ''
        SUBSYSTEM=="input", ATTR{name}=="Wolf *virtual*", GROUP="root"
        SUBSYSTEMS=="input", ATTRS{name}=="Wolf *virtual*", GROUP="root"
        KERNEL=="hidraw*", ATTRS{uevent}=="*HID_NAME=Wolf *virtual*", GROUP="root"
      '';
    };
  };
}
