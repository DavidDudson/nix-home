{ config, ... }:

{
  programs.git = {
    enable = true;
    signing = {
      format = "ssh";
      key = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
      signByDefault = true;
    };
    settings.gpg.ssh.allowedSignersFile = "${./allowed_signers}";
    includes = [ { path = ./config; } ];
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };
}
