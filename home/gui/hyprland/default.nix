{ pkgs, lib, ... }:
let
  hypr-display = pkgs.callPackage ./display.nix { };

  toLua = lib.generators.toLua { };
  inline = lib.generators.mkLuaInline;

  mod = "SUPER";

  dsp = name: args: inline "hl.dsp.${name}(${lib.optionalString (args != null) (toLua args)})";
  exec = cmd: dsp "exec_cmd" cmd;

  bind = key: action: {
    _args = [
      key
      action
    ];
  };
  bindWith = key: action: opts: {
    _args = [
      key
      action
      opts
    ];
  };

  onStart =
    cmds:
    inline ("function()\n" + lib.concatMapStrings (c: "  hl.exec_cmd(${toLua c})\n") cmds + "end");

  directions = {
    H = "left";
    L = "right";
    K = "up";
    J = "down";
  };

  workspaces = lib.range 1 5;
in
{
  imports = [
    ./noctalia.nix
  ];

  home.packages = [
    hypr-display
  ]
  ++ (with pkgs; [
    grim
    slurp
    wl-clipboard
  ]);

  home.sessionVariables = {
    GTK_IM_MODULE = "fcitx";
    QT_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
    INPUT_METHOD = "fcitx";
    GLFW_IM_MODULE = "ibus";
  };

  xdg.configFile."hypr/hyprland.lua".force = true;

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    settings = {
      monitor = {
        output = "";
        mode = "preferred";
        position = "auto";
        scale = 1;
      };

      env = map (kv: { _args = kv; }) [
        [
          "GTK_IM_MODULE"
          "fcitx"
        ]
        [
          "QT_IM_MODULE"
          "fcitx"
        ]
        [
          "XMODIFIERS"
          "@im=fcitx"
        ]
        [
          "INPUT_METHOD"
          "fcitx"
        ]
        [
          "SDL_IM_MODULE"
          "fcitx"
        ]
        [
          "GLFW_IM_MODULE"
          "ibus"
        ]
      ];

      config = {
        input = {
          kb_layout = "us";
          follow_mouse = 1;
          touchpad.natural_scroll = true;
        };

        general = {
          gaps_in = 5;
          gaps_out = 10;
          border_size = 3;
          layout = "dwindle";
        };

        decoration = {
          rounding = 20;
          rounding_power = 2;
          shadow = {
            enabled = true;
            range = 4;
            render_power = 4;
            color = "rgba(1a1a1aee)";
          };
          blur = {
            enabled = false;
            size = 3;
            passes = 2;
            new_optimizations = true;
            xray = true;
            popups = true;
          };
        };

        animations.enabled = true;

        dwindle.preserve_split = true;
      };

      curve = {
        _args = [
          "myBezier"
          {
            type = "bezier";
            points = [
              [
                0.05
                0.9
              ]
              [
                0.1
                1.05
              ]
            ];
          }
        ];
      };

      animation = [
        {
          leaf = "windows";
          enabled = true;
          speed = 7;
          bezier = "myBezier";
        }
        {
          leaf = "windowsOut";
          enabled = true;
          speed = 7;
          bezier = "default";
          style = "popin 80%";
        }
        {
          leaf = "border";
          enabled = true;
          speed = 10;
          bezier = "default";
        }
        {
          leaf = "fade";
          enabled = true;
          speed = 7;
          bezier = "default";
        }
        {
          leaf = "workspaces";
          enabled = true;
          speed = 6;
          bezier = "default";
        }
      ];

      window_rule = {
        name = "gear-game-float";
        match.class = "^zero-pipeline$";
        workspace = "5 silent";
        float = true;
        size = "480 1046";
        center = true;
      };

      layer_rule = {
        name = "noctalia";
        match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd)$";
        blur = true;
        blur_popups = true;
        ignore_alpha = 0.5;
        xray = true;
      };

      bind = [
        (bind "${mod} + Space" (exec "noctalia msg panel-toggle launcher"))
        (bind "${mod} + S" (exec "noctalia msg panel-toggle control-center"))
        (bind "${mod} + comma" (exec "noctalia msg settings-toggle"))
        (bind "${mod} + V" (exec "noctalia msg panel-toggle clipboard"))
        (bind "${mod} + Escape" (exec "noctalia msg session lock"))

        (bind "${mod} + P" (exec "${hypr-display}/bin/hypr-display cycle"))
        (bind "${mod} + SHIFT + P" (exec "${hypr-display}/bin/hypr-display flip"))

        (bind "${mod} + Return" (exec "wezterm"))
        (bind "${mod} + Q" (dsp "window.close" null))
        (bind "${mod} + F" (dsp "window.fullscreen" null))

        (bind "${mod} + SHIFT + S" (exec "grim -g \"$(slurp)\" - | wl-copy"))
        (bind "Print" (exec "grim - | wl-copy"))

        (bind "${mod} + Tab" (dsp "workspace.toggle_special" "magic"))
        (bind "${mod} + SHIFT + Tab" (
          dsp "window.move" {
            workspace = "special:magic";
            follow = false;
          }
        ))

        (bindWith "${mod} + mouse:272" (dsp "window.drag" null) { mouse = true; })
        (bindWith "${mod} + mouse:273" (dsp "window.resize" null) { mouse = true; })
      ]
      ++ lib.mapAttrsToList (k: d: bind "${mod} + ${k}" (dsp "focus" { direction = d; })) directions
      ++ lib.mapAttrsToList (
        k: d: bind "${mod} + CTRL + ${k}" (dsp "window.move" { direction = d; })
      ) directions
      ++ map (i: bind "${mod} + ${toString i}" (dsp "focus" { workspace = i; })) workspaces
      ++ map (i: bind "${mod} + SHIFT + ${toString i}" (dsp "window.move" { workspace = i; })) workspaces
      ++
        lib.mapAttrsToList
          (
            k: v:
            bindWith "${mod} + SHIFT + ${k}" (dsp "window.resize" (v // { relative = true; })) {
              repeating = true;
            }
          )
          {
            H = {
              x = -20;
              y = 0;
            };
            L = {
              x = 20;
              y = 0;
            };
            K = {
              x = 0;
              y = -20;
            };
            J = {
              x = 0;
              y = 20;
            };
          };

      on = {
        _args = [
          "hyprland.start"
          (onStart [
            "fcitx5 -d"
            "noctalia"
            "nm-applet --indicator"
            "blueman-applet"
          ])
        ];
      };
    };

    extraConfig = ''
      pcall(function() require("noctalia").apply_theme() end)
    '';
  };
}
