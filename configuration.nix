{ ... }:

{
  imports = [
    # Hardware
    ./hardware-configuration.nix
    ./modules/hardware/nvidia.nix
    ./modules/hardware/bluetooth.nix
    ./modules/hardware/audio.nix

    # System
    ./modules/system/boot.nix
    ./modules/system/networking.nix
    ./modules/system/nix.nix
    ./modules/system/users.nix
    ./modules/system/nix-ld.nix
    ./modules/system/package-fixes.nix

    # Programs
    ./modules/programs/development.nix
    ./modules/programs/terminal.nix
    ./modules/programs/browsers.nix
    ./modules/programs/media.nix
    ./modules/programs/wayland.nix
    ./modules/programs/system-tools.nix
    ./modules/programs/theming.nix

    # Desktop
    ./modules/desktop/hyprland.nix
    ./modules/desktop/fonts.nix

    # Services
    ./modules/services/services.nix
    ./modules/services/overbridge-webhook.nix

    # Local AI (Ollama + OpenWebUI)
    ./modules/local-ai
  ];

  # Home Manager configuration
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.ddudson = import ./home/home.nix;
  };
}
