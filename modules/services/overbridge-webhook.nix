# Delivers GitHub webhooks to overbridge's receiver (127.0.0.1:47821/webhook)
# through Tailscale Funnel. TLS terminates on this machine, so the relay never
# sees payloads. One-time login: `sudo tailscale up`, then approve Funnel from
# the link in `journalctl -u overbridge-funnel`.
{ config, lib, ... }:

let
  tailscale = lib.getExe config.services.tailscale.package;
in

{
  services.tailscale.enable = true;

  systemd.services.overbridge-funnel = {
    description = "Tailscale Funnel to the overbridge webhook receiver";
    after = [ "tailscaled.service" ];
    wants = [ "tailscaled.service" ];
    wantedBy = [ "multi-user.target" ];
    # Keep retrying until the machine is logged in and Funnel is approved.
    startLimitIntervalSec = 0;
    script = ''
      ${tailscale} wait
      exec ${tailscale} funnel --set-path=/webhook http://127.0.0.1:47821/webhook
    '';
    serviceConfig = {
      # Foreground: the funnel lives and dies with this unit. Only /webhook is
      # published, so nothing else on that port is ever public.
      Restart = "always";
      RestartSec = 30;
    };
  };
}
