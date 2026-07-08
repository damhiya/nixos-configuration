{
  security.pam = {
    enable = true;
    services.hyprlock.fprintAuth = false;
  };
  services.fprintd.enable = true;
}
