{
  pkgs,
  config,
  ...
}:

let
  uyapDir = ".config/uyap";
  ukiDir = ".uki";
  uyapDocsDir = "Documents/UYAP";
  javaPkg = pkgs.temurin-bin-11;
  homeDir = config.home.homeDirectory;
  userName = config.home.username;

  uyap-launcher = pkgs.writeShellScriptBin "uyap-editor" ''
    set -e

    # --bind eksik kaynakta patlar; kutunun gorecegi yazilabilir dizinler:
    ${pkgs.coreutils}/bin/mkdir -p \
      "${homeDir}/${ukiDir}" \
      "${homeDir}/${uyapDir}/UYAPEditor" \
      "${homeDir}/.java" \
      "${homeDir}/${uyapDocsDir}"

    # labwc, XWayland uzerinden X11 soketi saglar.
    XAUTH=''${XAUTHORITY:-${homeDir}/.Xauthority}
    if [ ! -f "$XAUTH" ]; then
      ${pkgs.coreutils}/bin/touch "${homeDir}/.Xauthority"
      XAUTH="${homeDir}/.Xauthority"
    fi

    uid=$(${pkgs.coreutils}/bin/id -u)
    gid=$(${pkgs.coreutils}/bin/id -g)

    extra_args=()
    if [ -n "''${LOCALE_ARCHIVE:-}" ]; then
      extra_args+=(--setenv LOCALE_ARCHIVE "$LOCALE_ARCHIVE")
    fi

    exec ${pkgs.bubblewrap}/bin/bwrap \
      --clearenv \
      --unshare-all \
      --share-net \
      --cap-drop ALL \
      --die-with-parent \
      --new-session \
      --ro-bind /nix/store /nix/store \
      --ro-bind /etc/fonts /etc/fonts \
      --ro-bind-try /etc/static/fonts /etc/static/fonts \
      --ro-bind /etc/ssl/certs /etc/ssl/certs \
      --ro-bind-try /etc/static/ssl /etc/static/ssl \
      --ro-bind /etc/resolv.conf /etc/resolv.conf \
      --ro-bind-try /etc/hosts /etc/hosts \
      --ro-bind-try /etc/localtime /etc/localtime \
      --ro-bind-data 3 /etc/passwd \
      --ro-bind-data 4 /etc/group \
      --ro-bind-try /run/current-system/sw/share/X11/fonts /run/current-system/sw/share/X11/fonts \
      --ro-bind-try /run/current-system/sw/share/fonts /run/current-system/sw/share/fonts \
      --ro-bind-try /var/cache/fontconfig /var/cache/fontconfig \
      --ro-bind-try "${homeDir}/.nix-profile/share/fonts" "${homeDir}/.nix-profile/share/fonts" \
      --ro-bind-try "${homeDir}/.local/share/fonts" "${homeDir}/.local/share/fonts" \
      --dev /dev \
      --proc /proc \
      --tmpfs /tmp \
      --ro-bind /tmp/.X11-unix /tmp/.X11-unix \
      --ro-bind "$XAUTH" "$XAUTH" \
      --bind "${homeDir}/.java" "${homeDir}/.java" \
      --bind "${homeDir}/${uyapDir}" "${homeDir}/${uyapDir}" \
      --bind "${homeDir}/${ukiDir}" "${homeDir}/${ukiDir}" \
      --bind "${homeDir}/${uyapDocsDir}" "${homeDir}/${uyapDocsDir}" \
      --chdir "${homeDir}/${uyapDir}/UYAPEditor" \
      --setenv PATH "${javaPkg}/bin:${pkgs.coreutils}/bin" \
      --setenv HOME "${homeDir}" \
      --setenv USER "${userName}" \
      --setenv DISPLAY "$DISPLAY" \
      --setenv XAUTHORITY "$XAUTH" \
      --setenv LC_ALL "tr_TR.UTF-8" \
      --setenv LANG "tr_TR.UTF-8" \
      --setenv _JAVA_AWT_WM_NONREPARENTING "1" \
      --setenv AWT_TOOLKIT "XToolkit" \
      --setenv _JAVA_OPTIONS "-Duser.language=tr -Duser.region=TR -Dawt.useSystemAAFontSettings=lcd -Dswing.defaultlaf=javax.swing.plaf.metal.MetalLookAndFeel -Dswing.crossplatformlaf=javax.swing.plaf.metal.MetalLookAndFeel" \
      "''${extra_args[@]}" \
      ${javaPkg}/bin/java \
        -Xmx2048m \
        -Duser.home="${homeDir}" \
        -cp ".:*" \
        tr.com.havelsan.uyap.system.editor.common.WPAppManager \
        "getNewWPInstance" "EDITOR_TYPE_DOCUMENT" "$@" \
      3<<<"${userName}:x:$uid:$gid::${homeDir}:/bin/sh" \
      4<<<"users:x:$gid:"
  '';

  uyap-desktop = pkgs.makeDesktopItem {
    name = "uyap-editor";
    desktopName = "UYAP Doküman Editörü";
    exec = "${uyap-launcher}/bin/uyap-editor %F";
    icon = "uyap-editor";
    categories = [
      "Office"
      "WordProcessor"
    ];
    mimeTypes = [ "application/udf" ];
  };

  uyap-mime = pkgs.writeTextDir "share/mime/packages/udf.xml" ''
    <?xml version="1.0" encoding="UTF-8"?>
    <mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
      <mime-type type="application/udf">
        <comment>UYAP Doküman Formatı</comment>
        <glob pattern="*.udf"/>
      </mime-type>
    </mime-info>
  '';
in
{
  home.packages = with pkgs; [
    uyap-launcher
    uyap-desktop
    uyap-mime
    shared-mime-info
  ];

  home.file.".local/share/icons/hicolor/128x128/apps/uyap-editor.png".source =
    config.lib.file.mkOutOfStoreSymlink "${homeDir}/${uyapDir}/icons/hicolor/128x128/apps/uyap-editor.png";
}
