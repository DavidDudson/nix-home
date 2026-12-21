_:

{
  programs.tmux = {
    enable = true;
    mouse = true;
    terminal = "tmux-256color";
    baseIndex = 0;
    escapeTime = 10;
    extraConfig = builtins.readFile ./tmux.conf;
  };
}
