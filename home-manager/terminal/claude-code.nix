{ pkgs, ... }:

let
  # --settings ile verilen dosya flagSettings katmanina duser: uygulama bu
  # katmani hicbir zaman yazmaz ve ~/.claude/settings.json onu gevsetemez.
  policy = pkgs.writeText "claude-code-policy.json" (
    builtins.toJSON {
      permissions = {
        # Calisma alani yalnizca cwd. Disari cikan her erisim izin dialogu acar.
        defaultMode = "default";
        disableBypassPermissionsMode = "disable";
        additionalDirectories = [ ];

        # Sandbox kapali oldugu icin hicbir Bash komutu otomatik onaylanmaz.
        allow = [ ];

        deny = [
          # Hassas dosya ve kimlik bilgileri (Write kurali eslesmez; Read/Edit kullanilir)
          "Read(~/.ssh/**)"
          "Edit(~/.ssh/**)"
          "Read(~/.gnupg/**)"
          "Edit(~/.gnupg/**)"
          "Read(~/.claude/.credentials.json)"
          "Edit(~/.claude/.credentials.json)"
          "Read(~/.claude.json)"
          "Edit(~/.claude.json)"
          "Edit(~/.claude/settings.json)"
          "Edit(~/.claude/settings.local.json)"
          "Read(~/.local/share/keyrings/**)"
          "Edit(~/.local/share/keyrings/**)"
          "Read(~/.var/app/org.mozilla.firefox/**)"
          "Read(~/.config/chromium/**)"
          "Read(~/.config/chromium-headless/**)"
          "Read(~/.netrc)"
          "Edit(~/.netrc)"
          "Read(~/.git-credentials)"
          "Edit(~/.git-credentials)"
          "Read(~/.aws/**)"
          "Edit(~/.aws/**)"
          "Read(~/.kube/**)"
          "Edit(~/.kube/**)"
          "Read(./.env)"
          "Edit(./.env)"
          "Read(**/.env)"
          "Edit(**/.env)"
          "Read(**/.env.*)"
          "Edit(**/.env.*)"
          "Read(**/*.pem)"
          "Read(**/*.key)"

          # Tum MCP araclari kapali (Google Drive ve Claude Docs dahil)
          "mcp__*"
          "mcp__claude_ai_Google_Drive"
          "mcp__claude_ai_Claude_Docs"

          # WebFetch ve Bash uzerinden dogrudan ag/dosya cekme araclari
          "WebFetch"
          "Bash(curl:*)"
          "Bash(wget:*)"
          "Bash(nc:*)"
          "Bash(ncat:*)"
          "Bash(socat:*)"
          "Bash(ssh:*)"
          "Bash(scp:*)"
          "Bash(sftp:*)"
          "Bash(rsync:*)"

          # Yetki yukseltme ve kritik komutlar (rai'de wheel yok; ek savunma katmani)
          "Bash(sudo:*)"
          "Bash(su:*)"
          "Bash(run0:*)"
          "Bash(doas:*)"
          "Bash(pkexec:*)"
          "Bash(chmod 777:*)"
          "Bash(git push --force:*)"
        ];

        # ask, allow'u ezer: alt katmanlardaki "bir daha sorma" bunlari acamaz.
        ask = [
          "WebSearch"
          "Bash(rm -rf:*)"
          "Bash(git push:*)"
          "Bash(git reset --hard:*)"
          "Bash(env:*)"
          "Bash(printenv:*)"
        ];
      };

      # Izolasyon ayri kullanici (rai) uzerinden saglandigi icin dahili sandbox kapali.
      sandbox = {
        enabled = false;
      };

      # Proje hook'larini, otomatik MCP onayini ve WebFetch on-kontrolunu kapat.
      disableAllHooks = true;
      enableAllProjectMcpServers = false;
      skipWebFetchPreflight = true;

      # Transkriptler dosya iceriklerinin duz metin kopyasidir.
      cleanupPeriodDays = 3;
    }
  );

  # stable kanal claude-code'u dondurur (26.05 = 2.1.223); yeni modeller CLI
  # bundle'ina gomulu oldugu icin stable'da gorunmez. Unstable'dan cekilir.
  claude-code = pkgs.symlinkJoin {
    name = "claude-code-hardened";
    paths = [ pkgs.unstable.claude-code ];
    nativeBuildInputs = [ pkgs.makeWrapper ];

    # --set ile kilitlenir; kabuk veya proje ayarlari bu degerleri gevsetemez.
    postBuild = ''
      wrapProgram $out/bin/claude \
        --add-flags "--settings ${policy}" \
        --set FORCE_AUTOUPDATE_PLUGINS 0 \
        --set DISABLE_AUTOUPDATER 1 \
        --set DISABLE_TELEMETRY 1 \
        --set DO_NOT_TRACK 1 \
        --set DISABLE_ERROR_REPORTING 1 \
        --set CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC 1 \
        --set CLAUDE_CODE_ENABLE_TELEMETRY 0 \
        --set OTEL_LOGS_EXPORTER none \
        --set OTEL_METRICS_EXPORTER none \
        --set OTEL_TRACES_EXPORTER none \
        --set DISABLE_BUG_COMMAND 1 \
        --set DISABLE_FEEDBACK_COMMAND 1 \
        --set CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY 1 \
        --set CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL 1 \
        --set CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR 1
    '';
  };
in
{
  home.packages = [ claude-code ];
}
