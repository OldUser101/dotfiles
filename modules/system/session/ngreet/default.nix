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
      keyboard.xkb = {
        layout = "gb";
        options = "compose:ralt";
      };

      colors = {
        background = "#1e1e2e";
        inputBackground = "#11111b";
        inputBorder = "#cba6f7";
        inputText = "#cdd6f4";
        statusBackground = "#11111b";
        statusBorder = "#cba6f7";
        statusText = "#cdd6f4";
      };

      input = {
        border = 2.0;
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
        border = 2.0;
        paddingX = 8.0;
        paddingY = 8.0;
        margin = 16.0;

        font = {
          family = "monospace";
          size = 24.0;
          weight = "bold";
        };
      };

      user = {
        minimumUid = 1000;
        maximumUid = 30000;
      };
    };
  };
}
