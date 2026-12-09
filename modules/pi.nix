{ pkgs, ... }:
let
  # Jails all of pi, including its extensions and the commands it runs. Only what's listed here
  # exists inside. The network stays open. Same layout as the claude wrapper in claude.nix.
  pi-boxed = pkgs.writeShellScriptBin "pi" ''
    project=$(${pkgs.git}/bin/git rev-parse --show-toplevel 2>/dev/null || pwd)

    # Binding home or a parent of it would undo the empty home below
    case "$HOME/" in
      "''${project%/}/"*)
        echo "pi: refusing to use $project as the project" >&2
        exit 1
        ;;
    esac

    mkdir -p "$HOME/.pi" "$HOME/.cache/pi-box"

    # The environment is inherited so devShell tools work, keep secrets out of .envrc.
    # ~/.pi holds pi's settings, auth, sessions and installed extensions. The hooks and config in
    # .git are read-only because they run outside the jail. The Wayland socket is for the
    # clipboard, see claude.nix for why its path is fixed.
    exec ${pkgs.bubblewrap}/bin/bwrap \
      --unshare-all --share-net \
      --die-with-parent \
      --ro-bind /nix/store /nix/store \
      --ro-bind /run/current-system /run/current-system \
      --ro-bind /run/systemd/resolve /run/systemd/resolve \
      --ro-bind /etc /etc \
      --ro-bind /bin /bin \
      --ro-bind /usr/bin/env /usr/bin/env \
      --proc /proc \
      --dev /dev \
      --tmpfs /tmp \
      --tmpfs "$HOME" \
      --bind "$HOME/.pi" "$HOME/.pi" \
      --bind "$HOME/.cache/pi-box" "$HOME/.cache" \
      --ro-bind-try "$HOME/.gitconfig" "$HOME/.gitconfig" \
      --ro-bind-try "$HOME/.config/git" "$HOME/.config/git" \
      --ro-bind-try "/run/user/$UID/wayland-0" "/run/user/$UID/wayland-0" \
      --bind "$project" "$project" \
      --ro-bind-try "$project/.git/hooks" "$project/.git/hooks" \
      --ro-bind-try "$project/.git/config" "$project/.git/config" \
      --chdir "$PWD" \
      ${pkgs.pi-coding-agent}/bin/pi "$@"
  '';
in
{
  environment.systemPackages = [
    pi-boxed
    pkgs.wl-clipboard
  ];
}
