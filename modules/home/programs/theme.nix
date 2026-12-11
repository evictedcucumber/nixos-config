{pkgs, ...}: let
  cursor = {
    name = "BreezeX-RosePine-Linux";
    package = pkgs.rose-pine-cursor;
    size = 24;
  };
in {
  # :: GTK {
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "rose-pine";
      package = pkgs.rose-pine-icon-theme;
    };
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = true;
    };
  };
  # :: }

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  # :: QT {
  qt = {
    enable = true;
    platformTheme.name = "adwaita";
    style = {
      name = "adwaita-dark";
      package = pkgs.adwaita-qt;
    };
  };
  # :: }

  # :: HOME {
  home = {
    pointerCursor =
      cursor
      // {
        enable = true;
        gtk.enable = true;
      };
  };
  # :: }
}
