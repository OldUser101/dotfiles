{
  pkgs,
  config,
  lib,
  ...
}:
{ }:
{
  programs.ngreet = {
    enable = true;
    settings = {
      general = {
        backgroundColor = "#1e1e2e";
      };

      input = {
        backgroundColor = "#11111b";
        borderColor = "#cba6f7";
        textColor = "#cdd6f4";

        borderWidth = 2.0;
        fitToContent = true;
        paddingX = 0.05;
        paddingY = 0.05;
        visible = "content";
        width = 0.5;

        font = {
          family = "monospace";
          size = 72.0;
          weight = "bold";
        };
      };

      status = {
        backgroundColor = "#11111b";
        borderColor = "#cba6f7";
        textColor = "#cdd6f4";

        borderWidth = 2.0;
        paddingX = 8.0;
        paddingY = 8.0;
        margin = 16.0;

        font = {
          family = "monospace";
          size = 24.0;
          weight = "bold";
        };
      };

      keyboard.xkb = {
        layout = "gb";
        options = "compose:ralt";
      };

      user = {
        minimumUid = 1000;
        maximumUid = 30000;
      };
    };
  };
}
