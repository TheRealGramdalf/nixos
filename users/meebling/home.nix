{pkgs, ...}: {
  imports = [
    ./firefox.nix
    ./kde-common.nix
  ];

  home = {
    sessionVariables = {
      EDITOR = "nvim";
    };
    packages = with pkgs; [
      #### GUI ####
      remmina
      # Communication
      zoom-us
      # Word Processing
      libreoffice
      onlyoffice-desktopeditors # For improved compatibility over libreoffice
      vscodium
      obsidian
      # Services
      bitwarden-desktop
      # File editors
      audacity
      # pitivi # Video editor
      blender
      gimp
      #calibre
      # drawio # https://nixpk.gs/pr-tracker.html?pr=607248
      spotify
      # Utilities
      inkscape
      gnome-solanum # Pomodoro timer
      evince # Document viewer
      gcolor3 # Color picker
      clapper # Video viewer
      eog # Photo viewer
      dialect # Translate app
      drawing
      nautilus
      tuxpaint
    ];
  };
  programs = {
    bash.enable = true;
  };
}
