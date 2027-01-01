{pkgs, ... }: {
  environment.systemPackages = with pkgs; [

  ];
  
  services.bootvine = {
    enable = true;
    kmscon.enable = true;
  };
  tomeutils.vapor.enable = true;
}