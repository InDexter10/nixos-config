{ lib, ... }:

{
  systemd.user.services.flatpak-managed-install.Install.WantedBy = lib.mkForce [ ];

  # force: flatpak'in ilk calistirmada olusturdugu varsayilan dosyanin uzerine yazar.
  home.file.".var/app/io.mpv.Mpv/config/mpv/mpv.conf" = {
    text = ''
      hwdec=auto-safe
    '';
    force = true;
  };

  services.flatpak = {
    enable = true;

    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
    ];

    update.onActivation = false;
    update.auto.enable = false;

    restartOnFailure.enable = false;

    uninstallUnmanaged = true;

    packages = [
      "io.mpv.Mpv"
      "org.mozilla.firefox"
      "org.kde.okular"
      "org.kde.gwenview"
      "com.github.jeromerobert.pdfarranger"
      "org.libreoffice.LibreOffice"
    ];

    overrides = {
      global = {
        Context = {
          sockets = [
            "wayland"
            "!inherit-wayland-socket"
            "!x11"
            "!fallback-x11"
            "!pulseaudio"
            "!ssh-auth"
            "!pcsc"
            "!cups"
            "!gpg-agent"
            "!session-bus"
            "!system-bus"
          ];

          filesystems = [
            "!host:reset"

            "!xdg-config/gtk-3.0"
            "!xdg-config/gtk-4.0"

            "!host"
            "!home"
            "!host-os"
            "!host-etc"
            "!xdg-download"
            "!xdg-documents"
            "!xdg-desktop"
            "!xdg-pictures"
            "!xdg-music"
            "!xdg-videos"
            "!xdg-public-share"
            "!xdg-templates"

            "!xdg-run/gvfs"
            "!xdg-run/speech-dispatcher"

            "!/run/.heim_org.h5l.kcm-socket"

            "!xdg-cache/thumbnails"

            "!xdg-data/Trash"
          ];

          devices = [
            "!all"
            "!dri"
            "!input"
            "!usb"
            "!kvm"
            "!shm"
          ];

          shared = [
            "!network"
            "!ipc"
          ];

          features = [
            "!devel"
            "!bluetooth"
            "!canbus"
            "!multiarch"

            "!per-app-dev-shm"
          ];
        };

        "Session Bus Policy" = {
          "org.freedesktop.Flatpak" = "none";

          "org.freedesktop.secrets" = "none";
          "org.kde.kwalletd5" = "none";
          "org.kde.kwalletd" = "none";

          "org.gtk.vfs.*" = "none";
          "org.freedesktop.FileManager1" = "none";
          "org.a11y.Bus" = "none";

          "com.canonical.AppMenu.Registrar" = "none";
          "org.kde.KGlobalSettings" = "none";
          "org.kde.kconfig.notify" = "none";

          "org.freedesktop.ScreenSaver" = "none";
          "org.freedesktop.PowerManagement" = "none";
          "org.freedesktop.login1" = "none";

          "org.mpris.MediaPlayer2.Player" = "none";
        };

        "System Bus Policy" = {
          "org.freedesktop.NetworkManager" = "none";
        };
      };

      "io.mpv.Mpv".Context = {
        devices = [ "dri" ];
        sockets = [ "pulseaudio" ];
      };

      "org.mozilla.firefox".Context = {
        shared = [ "network" ];
        devices = [ "dri" ];
        sockets = [ "pulseaudio" ];
        filesystems = [ "xdg-download:rw" ];
      };

      # Dosya secicisi portal kullanmaz, yalnizca sandbox'a acik dizinleri gosterir.
      "org.libreoffice.LibreOffice" = {
        Context.filesystems = [ "xdg-documents:rw" ];
        Environment.GTK_THEME = "Adwaita";
      };
    };
  };
}
