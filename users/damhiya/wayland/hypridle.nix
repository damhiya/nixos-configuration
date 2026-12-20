{ pkgs, ... }:
let
  hyprctl = "${pkgs.hyprland}/bin/hyprctl";
  hyprlock = "${pkgs.hyprlock}/bin/hyprlock";
  loginctl = "${pkgs.systemd}/bin/loginctl";
  pidof = "${pkgs.procps}/bin/pidof";
in
{
  services.hypridle = {
    enable = true;
    systemdTarget = "hyprland-session.target";

    settings = {
      general = {
        lock_cmd = "${pidof} hyprlock || ${hyprlock}";
        before_sleep_cmd = "${loginctl} lock-session";
        after_sleep_cmd = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
      };

      listener = [
        {
          timeout = 600;
          on-timeout = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"disable\" })'";
          on-resume = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
        }
        {
          timeout = 1200;
          on-timeout = "${loginctl} lock-session";
        }
      ];
    };
  };
}
