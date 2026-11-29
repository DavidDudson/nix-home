_:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting = {
      enable = true;
      # Darcula palette, ported from the old nushell theme.
      styles = {
        command = "fg=#629755";
        builtin = "fg=#629755";
        function = "fg=#629755";
        alias = "fg=#629755";
        precommand = "fg=#629755,underline";
        commandseparator = "fg=#cc7832";
        reserved-word = "fg=#cc7832,bold";
        path = "fg=#a9b7c6,underline";
        globbing = "fg=#bbb529";
        history-expansion = "fg=#bbb529";
        single-hyphen-option = "fg=#9876aa";
        double-hyphen-option = "fg=#9876aa";
        single-quoted-argument = "fg=#6a8759";
        double-quoted-argument = "fg=#6a8759";
        dollar-quoted-argument = "fg=#6a8759";
        back-quoted-argument = "fg=#cc7832";
        dollar-double-quoted-argument = "fg=#4eade5";
        back-double-quoted-argument = "fg=#4eade5";
        redirection = "fg=#cc7832";
        comment = "fg=#808080";
        arg0 = "fg=#629755";
        unknown-token = "fg=#ff0000,bold";
      };
    };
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
