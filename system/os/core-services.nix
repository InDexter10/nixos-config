{ ... }:

{
  security = {
    rtkit.enable = true;
    polkit.enable = true;
  };

  services.journald.settings.Journal = {
    Storage = "persistent";
    SystemMaxUse = "200M";
    SystemMaxFileSize = "25M";
    MaxRetentionSec = "2week";
  };

  services.speechd.enable = false;

  environment.defaultPackages = [ ];

  documentation = {
    doc.enable = false;
    info.enable = false;
  };
}
