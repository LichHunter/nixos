{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

with lib;

let cfg = config.dov.bar.noctalia;
in {
  options.dov.bar.noctalia.enable = mkEnableOption "noctalia bar";

  config = mkIf cfg.enable {
    programs.noctalia = {
      enable = true;
      package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
      systemd.enable = true;

      # Colors, theme mode and opacity come from stylix's built-in noctalia
      # target (modules/noctalia/hm.nix in stylix): it generates a
      # polarity-neutral custom palette and switches theme.mode with
      # stylix.polarity — do not redefine customPalettes here.
      settings = {
        location.address = "Marseille, France";

        bar.main = {
          position = "top";
          thickness = 34;
          radius = 12;
          margin_h = 0;
          margin_v = 6;
          padding = 14;
          widget_spacing = 6;
          capsule = true;
          capsule_fill = "surface_container";
          capsule_radius = 20.0;
          reserve_space = true;

          start = [ "workspaces" "media" "active_window" ];
          center = [ "clock" ];
          end = [ "tray" "caffeine" "keyboard_layout" "cpu" "ram" "brightness" "volume" "mic" "network" "battery" "session" ];
        };

        widget = {
          clock = {
            format = "{:%a %d %b, %H:%M}";
            tooltip_format = "{:%A, %B %d, %Y}";
          };

          workspaces.display = "id";

          # Named sysmon instances — type field overrides the widget id
          cpu = {
            type = "sysmon";
            stat = "cpu_usage";
          };

          ram = {
            type = "sysmon";
            stat = "ram_pct";
          };

          # Microphone — named volume widget with input device
          mic = {
            type = "volume";
            device = "input";
          };

          battery.warning_threshold = 30;

          keyboard_layout = {
            display = "short";
            hide_when_single_layout = true;
          };
        };
      };
    };
  };
}
