{
  programs.nh.enable = true;
  programs.nh.clean = {
    enable = true;
    extraArgs = "--keep 5 --keep-since 3d --no-direnv";
    dates = "weekly";
  };
}
