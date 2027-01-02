{pkgs, ... }: {
  environment.systemPackages = with pkgs; [

  ];
  
  services.bootvine = {
    enable = true;
    kmscon.enable = true;
  };
  tome.vapor.enable = true;
}