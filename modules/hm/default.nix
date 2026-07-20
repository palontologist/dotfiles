{ pkgs, lib, config, ... }:

let
  waybarConfig = pkgs.writeText "waybar-config.jsonc" ''
    {
      "layer": "top",
      "output": ["*"],
      "position": "top",
      "mode": "dock",
      "exclusive": true,
      "passthrough": false,
      "reload_style_on_change": true,
      "include": [
        "includes/includes.json"
      ],
      "modules-left": ["group/leaf-inverse"],
      "modules-center": ["group/pill#1", "group/pill-in#center", "group/pill-in#clipboard", "group/pill#2"],
      "modules-right": ["group/leaf"],
      "group/pill#2": {
        "orientation": "inherit",
        "modules": ["custom/hyprsunset", "idle_inhibitor"]
      },
      "group/pill#1": {
        "orientation": "inherit",
        "modules": ["custom/weather"]
      },
      "group/leaf-inverse": {
        "orientation": "inherit",
        "modules": ["hyprland/workspaces", "wlr/taskbar"]
      },
      "group/pill-in#center": {
        "orientation": "inherit",
        "modules": [
          "keyboard-state",
          "clock",
          "custom/updates",
          "custom/keybindhint",
          "custom/gamemode"
        ]
      },
      "group/pill-in#clipboard": {
        "orientation": "inherit",
        "modules": ["custom/clipboard"]
      },
      "group/leaf": {
        "orientation": "inherit",
        "modules": [
          "privacy",
          "backlight",
          "tray",
          "network#bandwidthUpBytes",
          "network#bandwidthDownBytes",
          "bluetooth",
          "pulseaudio",
          "pulseaudio#microphone",
          "battery",
          "power-profiles-daemon",
          "custom/gpuinfo",
          "custom/cpuinfo",
          "custom/sensorsinfo",
          "custom/swaync",
          "custom/dunst",
          "custom/hyde-menu"
        ]
      }
    }
  '';

  # Build a working modules directory by merging working modules from .local/share
  # with any that only exist in .config, excluding deprecated empty files
  workingModules = pkgs.stdenv.mkDerivation {
    name = "waybar-modules";
    src = "${pkgs.hyde}/Configs";
    phases = "installPhase";
    installPhase = ''
      mkdir -p "$out"

      # Copy working custom-* modules from .local/share
      for f in .local/share/waybar/modules/custom-*.jsonc; do
        cp "$f" "$out/" 2>/dev/null || true
      done

      # Copy working non-custom modules from .local/share
      for f in .local/share/waybar/modules/backlight.jsonc \
               .local/share/waybar/modules/battery.jsonc \
               .local/share/waybar/modules/bluetooth.jsonc \
               .local/share/waybar/modules/cava.jsonc \
               .local/share/waybar/modules/clock.jsonc \
               .local/share/waybar/modules/cpu.jsonc \
               .local/share/waybar/modules/idle_inhibitor.jsonc \
               .local/share/waybar/modules/memory.jsonc \
               .local/share/waybar/modules/mpris.jsonc \
               .local/share/waybar/modules/network.jsonc \
               .local/share/waybar/modules/privacy.jsonc \
               .local/share/waybar/modules/pulseaudio.jsonc \
               .local/share/waybar/modules/pulseaudio#microphone.jsonc \
               .local/share/waybar/modules/tray.jsonc \
               .local/share/waybar/modules/power-profiles-daemon.jsonc; do
        cp "$f" "$out/" 2>/dev/null || true
      done

      # Copy modules that only exist in .config (not deprecated)
      for f in .config/waybar/modules/taskbar.jsonc \
               .config/waybar/modules/workspaces.jsonc \
               .config/waybar/modules/clock##alt.jsonc \
               .config/waybar/modules/workspaces##kanji.jsonc \
               .config/waybar/modules/workspaces##roman.jsonc \
               .config/waybar/modules/taskbar##custom.jsonc \
               .config/waybar/modules/taskbar##windows.jsonc; do
        cp "$f" "$out/" 2>/dev/null || true
      done
    '';
  };
in
{
  imports = [
    # ./example.nix - add your modules here
  ];

  # home-manager options go here
  home.packages = [
    # pkgs.vscode - hydenix's vscode version
    # pkgs.userPkgs.vscode - your personal nixpkgs version
  ];

  # hydenix home-manager options go here
  hydenix.hm.enable = true;

  # Override upstream waybar modules with working ones from .local/share
  # The upstream copies deprecated empty {} files from .config/waybar/modules
  home.file.".config/waybar/modules" = lib.mkForce {
    source = workingModules;
    recursive = true;
    force = true;
    mutable = true;
  };

  # Override config.jsonc to use includes.json instead of broken glob patterns
  home.file.".config/waybar/config.jsonc" = lib.mkForce {
    source = waybarConfig;
    force = true;
    mutable = true;
  };

  # Visit https://github.com/richen604/hydenix/blob/main/docs/options.md for more options
}
