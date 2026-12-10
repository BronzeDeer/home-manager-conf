{
  pkgs,
  lib,
  config,
  ...
}@inputs:
{
  config = {
    home.packages = [
      pkgs.yubikey-manager
    ];

    programs.git.settings = {
      gpg.ssh.defaultKeyCommand = "" + ./git-multi-sign.sh;
    };
  };
}
