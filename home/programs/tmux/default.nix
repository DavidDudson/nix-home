{
  lib,
  pkgs,
  overbridge,
  ...
}:

let
  ob = overbridge.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  programs.tmux = {
    enable = true;
    mouse = true;
    terminal = "tmux-256color";
    baseIndex = 0;
    escapeTime = 10;
    extraConfig = builtins.readFile ./tmux.conf;
  };

  # Multi-repo workspaces (github.com/DavidDudson/overbridge; `ws` is an alias),
  # plus the native window `overbridge gui` opens (`ob-gui`, Linux only).
  home.packages = [ ob.default ] ++ lib.optional (ob ? gui) ob.gui;

  home.sessionVariables = {
    OVERBRIDGE_MUX = "tmux";
    # `overbridge` on PATH is a makeWrapper script, so overbridge's own lookup
    # (the folder above the canonical binary that holds .claude-plugin) lands
    # in a store path with no plugins. Name the package outright.
    OVERBRIDGE_PACKAGE = "${ob.default}/share/overbridge";
  };

  # The GUI is off until `[gui] enabled` is true in repos.toml, which
  # `overbridge repo add` also writes, so it cannot be a read-only store file.
  # Append the table once and leave an existing [gui] (and its theme) alone.
  home.activation.overbridgeGui = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    repos="''${OVERBRIDGE_ROOT:-$HOME/workspaces}/repos.toml"
    if [ -f "$repos" ] && ! ${pkgs.gnugrep}/bin/grep -q '^\[gui\]' "$repos"; then
      printf '\n[gui]\nenabled = true\n' >> "$repos"
    fi
  '';
}
