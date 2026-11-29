{ ... }:

{
  # Avoid losing remote access to idle suspend while connected to AC power.
  # Battery suspend remains enabled; hibernation is not configured.
  services.logind.settings.Login.HandleLidSwitchExternalPower = "ignore";
}
