# Login: greetd running tuigreet, with matrix rain in the Neticus colours.
#
# A bare console can't place, scale or rotate monitors one by one, so the greeter runs in a
# throwaway Hyprland session: the form in a fullscreen kitty on the primary monitor
# (display.monitors), rain on every other one. It exits once you have logged in.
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

      # greetd only reads /etc/profile and ~/.profile. Start the session through the user's
      # login shell so zsh users keep their session variables and PATH.
      sessionWrapper = pkgs.writeShellScript "login-session" ''
        case "''${SHELL:-}" in
          */bash | */zsh) exec "$SHELL" -l -c 'exec "$0" "$@"' "$@" ;;
          *) exec "$@" ;;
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
          time = p.cyan;
          text = p.dim;
          prompt = p.muted;
          input = p.ink;
          action = p.muted;
          button = p.cyan;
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

      tuigreet = lib.escapeShellArgs [
        (lib.getExe pkgs.tuigreet)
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
        # No keyboard shortcuts: nothing on the login screen should open another window.
        clear_all_shortcuts yes
      '';
      kitty = "${lib.getExe pkgs.kitty} --config ${kittyConfig}";

      form = pkgs.writeShellScript "greeter-form" ''
        ${kitty} --class greeter-form ${tuigreet}
        ${lib.getExe' config.programs.hyprland.package "hyprctl"} dispatch 'hl.dsp.exit()'
      '';

      rainCommand = lib.concatStringsSep " " [
        (lib.getExe pkgs.python3)
        "${./_rain.py}"
        rain.head
        rain.bright
        rain.dim
      ];

      hyprlandConfig = pkgs.writeText "greeter-hyprland.lua" ''
        -- Anything not listed in display.monitors, then the ones that are.
        hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
        ${config.display.hyprlandLua}
        hl.config({
          general = { border_size = 0, gaps_in = 0, gaps_out = 0 },
          animations = { enabled = false },
          cursor = { inactive_timeout = 3${
            lib.optionalString (primary != null) ", default_monitor = ${q primary.output}"
          } },
          input = {
            kb_layout = ${q config.services.xserver.xkb.layout},
            kb_variant = ${q config.services.xserver.xkb.variant},
            kb_options = ${q config.services.xserver.xkb.options},
          },
          misc = {
            disable_hyprland_logo = true,
            disable_splash_rendering = true,
            force_default_wallpaper = 0,
            background_color = "rgb(${p.void})",
          },
          ecosystem = { no_update_news = true, no_donation_nag = true },
        })

        -- Monitors come up one at a time, and "hyprland.start" fires with the first one. So
        -- wait for the primary before showing the form, and add rain as screens appear.
        local primary = ${q (if primary != null then primary.output else "")}
        local started, main, form = false, nil, nil
        local raining = {}

        local function rain(name)
          if name == main or raining[name] then
            return
          end
          raining[name] = true
          local class = "greeter-rain-" .. name
          hl.window_rule({
            match = { class = "^" .. class .. "$" },
            monitor = name,
            fullscreen = true,
            no_focus = true,
            no_initial_focus = true,
          })
          hl.exec_cmd("${kitty} --class " .. class .. " ${rainCommand}")
        end

        local function focus_form()
          if form then
            hl.dispatch(hl.dsp.focus({ window = form }))
          end
        end

        local function show_form(name)
          main = name
          hl.window_rule({
            match = { class = "^greeter-form$" },
            monitor = name,
            fullscreen = true,
            stay_focused = true,
          })
          hl.exec_cmd("${form}")
        end

        local function sync()
          if not started then
            return
          end
          local monitors = hl.get_monitors()
          if not main then
            for _, m in ipairs(monitors) do
              if primary == "" or m.name == primary then
                show_form(m.name)
                break
              end
            end
          end
          if main then
            for _, m in ipairs(monitors) do
              rain(m.name)
            end
          end
          focus_form()
        end

        hl.on("window.open", function(w)
          if w.class == "greeter-form" then
            form = w
            focus_form()
          end
        end)

        -- A short delay lets a new monitor finish being set up.
        hl.on("monitor.added", function()
          hl.timer(sync, { timeout = 200, type = "oneshot" })
        end)

        hl.on("hyprland.start", function()
          started = true
          sync()
          -- The primary is unplugged or off: don't leave the machine without a login.
          hl.timer(function()
            local first = hl.get_monitors()[1]
            if not main and first then
              show_form(first.name)
              sync()
            end
          end, { timeout = 5000, type = "oneshot" })
        end)
      '';
    in
    {
      # Imported for display.monitors and the Hyprland package.
      imports = [ nixos.display ];

      services.greetd = {
        enable = true;
        settings.default_session = {
          command = "${lib.getExe' config.programs.hyprland.package "start-hyprland"} -- --config ${hyprlandConfig}";
          user = "greeter";
        };
      };

      # Hyprland and kitty need somewhere to write.
      users.users.greeter = {
        home = "/var/lib/greeter";
        createHome = true;
      };

      # The rain is half-width katakana, which the Nerd Font lacks.
      fonts.packages = [ pkgs.noto-fonts-cjk-sans ];
    };
}
