_:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    defaultKeymap = "viins";

    history = {
      size = 100000;
      save = 100000;
      share = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      extended = true;
    };

    shellAliases = {
      ga = "git add";
      gc = "git commit";
      gd = "git diff";
      gl = "git pull";
      gp = "git push";
      gst = "git status";
    };

    initContent = builtins.readFile ./zshrc.zsh;
  };

  home.sessionVariables = {
    EDITOR = "hx";
    # Build from GitHub main, not a local checkout.
    NH_FLAKE = "git+ssh://git@github.com/DavidDudson/nix-home";
  };

  home.sessionPath = [ "/home/ddudson/.apps" ];
}
