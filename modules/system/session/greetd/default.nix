{
  pkgs,
  config,
  ...
}:
{ }:
{
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.ngreet}/bin/ngreet";
      };
    };
  };
}
