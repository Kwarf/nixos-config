{ pkgs, ... }:
{
  programs.direnv.enable = true;

  # Rootless by default, images live under ~/.local/share/containers on the persistent /home
  virtualisation.podman.enable = true;

  # Serial devices like /dev/ttyUSB0, for flashing and talking to microcontrollers
  users.users.kwarf.extraGroups = [ "dialout" ];

  environment.systemPackages = [
    pkgs.podman-compose
    pkgs.vscode
  ];
}
