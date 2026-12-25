# Login: greetd running tuigreet, with matrix rain in the Neticus colours.
#
# A bare console can't draw on, scale or rotate monitors one by one (tuigreet's `outputs`
# setting only sizes it to one of them), so the greeter runs in a throwaway Sway session:
# the form in a fullscreen kitty on the primary monitor (display.monitors), rain on every
# other one. It exits once you have logged in.
#
# The form takes vim motions: Esc for normal mode, i/a/I/A to type again.
#
# If the greeter ever fails, Ctrl+Alt+F2 gives a console.
{ config, ... }:
let
  nixos = config.flake.modules.nixos;
  p = config.theme.palette;

  # One rain, three bands, used by tuigreet and the other screens alike.
  rain = {
    head = p.signalHot;
    bright = p.signalDim;
    dim = p.signalDeep;
  };
in
{
  flake.modules.nixos.login =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      monitors = lib.attrValues config.display.monitors;
      primary = lib.findFirst (m: m.primary) null monitors;
      hash = hex: "#${hex}";
      q = builtins.toJSON;

      sessions = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";

      # What greetd runs after a login:
      #  - blank the console, and send the session's banner and logs to the journal
      #    (journalctl -t login-session), so nothing is printed while Hyprland starts;
      #  - go through the user's login shell, because greetd only reads /etc/profile and
      #    ~/.profile, and zsh users would lose their session variables and PATH.
      sessionWrapper = pkgs.writeShellScript "login-session" ''
        printf '\033[2J\033[3J\033[H\033[?25l'
        quiet=(${lib.getExe' config.systemd.package "systemd-cat"} --identifier=login-session)
        case "''${SHELL:-}" in
          */bash | */zsh) exec "''${quiet[@]}" "$SHELL" -l -c 'exec "$0" "$@"' "$@" ;;
          *) exec "''${quiet[@]}" "$@" ;;
        esac
      '';

      tuigreetConfig = (pkgs.formats.toml { }).generate "tuigreet.toml" {
        display = {
          show_time = true;
          time_format = "%a %d %b  %H:%M";
          greeting = "NETICUS // ONLINE";
        };
        remember = {
          username = true;
          user_session = true;
        };
        secret = {
          mode = "characters";
          characters = "*";
        };
        theme = lib.mapAttrs (_: hash) {
          container = p.void;
          border = p.signalDim;
          title = p.signal;
          greet = p.signal;
          time = p.signalHot;
          text = p.dim;
          prompt = p.muted;
          input = p.ink;
          action = p.muted;
          button = p.signal;
        };
        background = {
          kind = "matrix";
          fps = 30;
          matrix = {
            head_color = hash rain.head;
            bright_color = hash rain.bright;
            dim_color = hash rain.dim;
          };
        };
      };

      # Upstream colours the clock's whole row, which tints the rain behind it.
      tuigreetPackage = pkgs.tuigreet.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./_clock-colour.patch ];
      });

      tuigreet = lib.escapeShellArgs [
        (lib.getExe tuigreetPackage)
        "--config"
        tuigreetConfig
        "--sessions"
        sessions
        "--session-wrapper"
        sessionWrapper
        "--cmd"
        "start-hyprland"
        "--power-shutdown"
        "systemctl poweroff"
        "--power-reboot"
        "systemctl reboot"
      ];

      kittyConfig = pkgs.writeText "greeter-kitty.conf" ''
        font_family ${config.stylix.fonts.monospace.name}
        font_size ${toString config.stylix.fonts.sizes.terminal}
        background ${hash p.void}
        foreground ${hash p.ink}
        cursor ${hash p.signal}
        window_padding_width 0
        confirm_os_window_close 0
        enable_audio_bell no
        linux_display_server wayland
        # No default shortcuts: nothing on the login screen should open another window.
        clear_all_shortcuts yes

        # Vim motions, as kitty keyboard modes. Typing is the default; Esc enters normal mode.
        map --new-mode normal --on-unknown ignore escape
        map --mode normal i pop_keyboard_mode
        map --mode normal a combine : send_key right : pop_keyboard_mode
        map --mode normal shift+i combine : send_key ctrl+a : pop_keyboard_mode
        map --mode normal shift+a combine : send_key ctrl+e : pop_keyboard_mode
        map --mode normal h send_key left
        map --mode normal j send_key down
        map --mode normal k send_key up
        map --mode normal l send_key right
        map --mode normal 0 send_key ctrl+a
        map --mode normal shift+4 send_key ctrl+e
        map --mode normal x send_key delete
        map --mode normal d>d send_key ctrl+u
        # Submitting moves to the next field, ready to type.
        map --mode normal enter combine : send_key enter : pop_keyboard_mode
        # A second Esc goes through to tuigreet: close a menu, or reset.
        map --mode normal escape send_key escape
        map --mode normal tab send_key tab
        map --mode normal f3 send_key f3
        map --mode normal f4 send_key f4
        map --mode normal f12 send_key f12
      '';
      kitty = "${lib.getExe pkgs.kitty} --config ${kittyConfig}";

      rainCommand = lib.concatStringsSep " " [
        (lib.getExe pkgs.python3)
        "${./_rain.py}"
        rain.head
        rain.bright
        rain.dim
      ];

      swaymsg = lib.getExe' pkgs.sway "swaymsg";

      # Sway finds every monitor before it runs this, so there is nothing to wait for.
      start = pkgs.writeShellScript "greeter-start" ''
        outputs=$(${swaymsg} -t get_outputs -r | ${lib.getExe pkgs.jq} -r '.[] | select(.active) | .name')
        main=${lib.escapeShellArg (if primary != null then primary.output else "")}
        # The primary is unplugged or off: don't leave the machine without a login.
        ${lib.getExe pkgs.gnugrep} -qxF -- "$main" <<<"$outputs" || main=''${outputs%%$'\n'*}

        # One for_window per command: swaymsg treats a comma as the end of the rule.
        rule() {
          local app_id=$1 command
          shift
          for command in "$@"; do
            ${swaymsg} "for_window [app_id=\"^$app_id\$\"] $command"
          done
        }

        for output in $outputs; do
          [ "$output" = "$main" ] && continue
          rule "greeter-rain-$output" "move container to output $output" "fullscreen enable"
          ${kitty} --class "greeter-rain-$output" ${rainCommand} &
        done

        ${swaymsg} "focus output $main"
        rule greeter-form "move container to output $main" "fullscreen enable" focus
        ${kitty} --class greeter-form ${tuigreet}
        ${swaymsg} exit
      '';

      # display.monitors in Sway's words. Sway counts rotation clockwise, the other way from
      # the Wayland numbers that display.monitors uses.
      rotation = [
        "normal"
        "270"
        "180"
        "90"
        "flipped"
        "flipped-270"
        "flipped-180"
        "flipped-90"
      ];
      outputLine =
        m:
        lib.concatStringsSep " " (
          [ "output ${q m.output} scale ${toString m.scale}" ]
          ++ lib.optional (m.mode != "preferred") "mode ${m.mode}Hz"
          ++ lib.optional (m.position != "auto") "position ${lib.replaceStrings [ "x" ] [ " " ] m.position}"
          ++ lib.optional (m.transform != null) "transform ${lib.elemAt rotation m.transform}"
        );

      xkb = config.services.xserver.xkb;

      swayConfig = pkgs.writeText "greeter-sway.conf" ''
        xwayland disable
        output * bg ${hash p.void} solid_color
        ${lib.concatMapStringsSep "\n" outputLine monitors}

        input type:keyboard {
          xkb_layout ${q xkb.layout}
          xkb_variant ${q xkb.variant}
          xkb_options ${q xkb.options}
        }

        default_border none
        default_floating_border none
        focus_follows_mouse no
        seat * hide_cursor 3000
        no_focus [app_id="^greeter-rain-"]

        exec ${start}
      '';

      sway = lib.escapeShellArgs (
        [ (lib.getExe pkgs.sway) ]
        # Sway refuses to start on NVIDIA's driver without this.
        ++ lib.optional (lib.elem "nvidia" config.services.xserver.videoDrivers) "--unsupported-gpu"
        ++ [
          "--config"
          swayConfig
        ]
      );
    in
    {
      # Imported for display.monitors.
      imports = [ nixos.display ];

      services.greetd = {
        enable = true;
        settings.default_session = {
          # The console shows through for a moment once Sway lets go of the screen, so keep
          # its messages (and kitty's) in the journal: journalctl -t greeter
          command = "${lib.getExe' config.systemd.package "systemd-cat"} --identifier=greeter ${sway}";
          user = "greeter";
        };
      };

      # Sway and kitty need somewhere to write.
      users.users.greeter = {
        home = "/var/lib/greeter";
        createHome = true;
      };

      # The rain is half-width katakana, which the Nerd Font lacks.
      fonts.packages = [ pkgs.noto-fonts-cjk-sans ];
    };
}
