{
  flake.modules.nixos.login = {
    services.displayManager.ly = {
      enable = true;

      settings = {
        vi_mode = true;
        vi_default_mode = "normal";
        animation = "matrix";
        cmatrix_fg = "0x008B0000";
        cmatrix_head_col = "0x01FF4040";

        animation_frame_delay = 3;

        hide_borders = true;
        bg = "0x00000000";
      };

    };
  };
}
