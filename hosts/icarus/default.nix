{ lib, pkgs, ... }:
{
  imports = [
    ./disko.nix
    ./hardware.nix
    ../../modules/base.nix
    ../../modules/claude.nix
    ../../modules/creative.nix
    ../../modules/desktop.nix
    ../../modules/development.nix
    ../../modules/flatpak.nix
    ../../modules/fonts.nix
    ../../modules/locale.nix
    ../../modules/nextdns.nix
    ../../modules/nts.nix
    ../../modules/pi.nix
    ../../modules/preservation.nix
    ../../modules/scripts.nix
    ../../modules/secrets.nix
    ../../modules/ssh.nix
    ../../modules/tailscale.nix
    ../../modules/tpm.nix
    ../../modules/user.nix
  ];

  networking.hostName = "icarus";

  # Load the GPU driver early, so the splash doesn't flicker or change resolution
  hardware.amdgpu.initrd.enable = true;

  # Login pages are unreachable with the DNS over TLS from nextdns.nix, this uses the network's DNS
  programs.captive-browser = {
    enable = true;
    interface = "wlp2s0";
  };

  # linux-firmware 20261224 broke the QCNFA765 (WCN6855 hw2.1): ath11k times out with -110.
  # Keeps the 20261124 build (3.6510.41) of amss.bin, drop once a fixed release lands.
  # The first package in hardware.firmware wins on collisions, hence mkBefore.
  # Upstream report: https://bugzilla.kernel.org/show_bug.cgi?id=222492
  hardware.firmware = lib.mkBefore [
    (pkgs.runCommand "wcn6855-hw2.1-amss-20261124" { } ''
      install -Dm444 ${
        pkgs.fetchurl {
          url = "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/ath11k/WCN6855/hw2.0/amss.bin?id=20261124";
          hash = "sha256-4Ssj3cS40tKhCmUaXW/c0A9g/K6ITSz12tF2JyEfzf0=";
        }
      } $out/lib/firmware/ath11k/WCN6855/hw2.1/amss.bin
    '')
  ];

  boot.zswap.enable = true;

  services.fprintd.enable = true;
  preservation.preserveAt."/persistent".directories = [
    {
      directory = "/var/lib/fprint";
      mode = "0700";
    }
  ];

  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/settings-daemon/plugins/power".sleep-inactive-ac-timeout =
        lib.gvariant.mkInt32 900;
    }
  ];

  # The NixOS version first installed on this machine. Not an upgrade knob, leave it alone.
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion
  system.stateVersion = "26.05";
}
