{
  hardware.raspberry-pi.config = {
    all = {
      options = {
        disable_splash = {
          enable = true;
          value = 1;
        };
        enable_uart = {
          enable = true;
        };
        camera_auto_detect = {
          enable = false;
          value = 0;
        };
        hdmi_force_hotplug = {
          enable = true;
          value = 1;
        };
        hdmi_group = {
          enable = true;
          value = 1;
        };
        hdmi_mode = {
          enable = true;
          value = 16;
        };
        hdmi_drive = {
          enable = true;
          value = 2;
        };
      };
      dt-overlays = {
        vc4-kms-v3d = {
          enable = true;
        };
        ov5647 = {
          enable = true;
        };
      };
      base-dt-params = {
        i2c_arm = {
          enable = true;
          value = "on";
        };
      };
    };
  };

  hardware.i2c.enable = true;
}
