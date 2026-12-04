{ pkgs, ... }:

let
  p = {
    bg = "#f4f3ee";
    fg = "#1e2122";
    dim = "#5f6364";
    accent = "#256b77";
    border = "#4a9aa6";
  };

  # Birincil secimi (fareyle secilen metin) Turkceye cevirip mako'da gosterir.
  # curl/jq PATH'e girmez; yalnizca bu betik kullanir.
  ceviri = pkgs.writeShellApplication {
    name = "ceviri";
    runtimeInputs = with pkgs; [
      coreutils
      curl
      jq
      libnotify
      wl-clipboard
    ];
    text = ''
      idfile="$XDG_RUNTIME_DIR/ceviri.id"

      # Her cagri bir oncekinin yerine gecer; popup'lar yigilmaz.
      # notify-send govdedeki ters bolu kacislarini cozer; ters bolu ikilenir.
      notify() {
        local id=0
        if [[ -r $idfile ]]; then
          read -r id < "$idfile" || true
        fi
        [[ $id =~ ^[0-9]+$ ]] || id=0
        notify-send -a ceviri -p -r "$id" -- "Çeviri" "''${1//\\/\\\\}" > "$idfile"
      }

      # Kontrol ve bidi override/isolate karakterleri silinir; en fazla 1000 karakter gonderilir.
      text="$(wl-paste --primary --no-newline 2>/dev/null \
        | jq -Rrs 'gsub("[\u202a-\u202e\u2066-\u2069]"; "") | gsub("[[:cntrl:][:space:]]+"; " ") | ltrimstr(" ") | rtrimstr(" ") | .[:1000]')" || text=""

      if [[ -z $text ]]; then
        notify "Seçili metin yok."
        exit 0
      fi

      # Bas/son noktalama atildiktan sonra bosluk kalmiyorsa tek kelimedir; sozluk (dt=bd) istenir.
      word="$(jq -Rr 'gsub("^[[:punct:][:space:]]+|[[:punct:][:space:]]+$"; "")' <<< "$text")"
      dt=(--data dt=t)
      isword=false
      if [[ -n $word && $word != *" "* ]]; then
        text=$word
        isword=true
        dt+=(--data dt=bd)
      fi

      # sl=auto, و ile baslayan kelimeleri Sindhi sanip yanlis cevirir.
      sl="$(jq -Rr 'if test("[\u0600-\u06ff]") then "ar" else "auto" end' <<< "$text")"

      # q@- metni stdin'den okur; komut satirinda (ps) gorunmez.
      # client=gtx IP bazli 429 ile engelleniyor; dict-chrome-ex ayni yanit bicimini dondurur.
      # Google engellediginde google.com/sorry'ye 302 doner; --max-redirs 0 bunu hataya (47) cevirir.
      rc=0
      resp="$(printf '%s' "$text" | curl --silent --fail --location --max-redirs 0 \
        --proto '=https' --tlsv1.2 --max-time 10 --max-filesize 1M \
        --get 'https://translate.googleapis.com/translate_a/single' \
        --data 'client=dict-chrome-ex' --data 'dj=1' --data 'hl=tr' \
        --data "sl=$sl" --data 'tl=tr' "''${dt[@]}" \
        --data-urlencode 'q@-')" || rc=$?
      case $rc in
        0) ;;
        22|47) notify "Google isteği reddetti (istek sınırı / doğrulama). Bir süre sonra tekrar dene."; exit 1 ;;
        28) notify "Zaman aşımı."; exit 1 ;;
        *) notify "Bağlantı kurulamadı (curl kodu $rc)."; exit 1 ;;
      esac

      # Govde Pango isaretlemesidir; kaynak metin ve Google yaniti kacislanir.
      # Kelime: tur (isim/fiil/sifat...) basina en olasi 5 anlam. Sozluk yoksa duz ceviri.
      if ! body="$(jq -r --arg src "$text" --argjson word "$isword" '
          def esc: gsub("&"; "&amp;") | gsub("<"; "&lt;") | gsub(">"; "&gt;");
          def ferah: "<span line_height=\"1.25\">" + . + "</span>";
          ([.sentences[]?.trans // empty] | join("")) as $tr
          | if $tr == "" then error("bos ceviri") else . end
          | if $word then
              [.dict[]? | {pos, m: [.entry[:5][].word]}] as $d
              | [$d[] | "<span color=\"${p.accent}\" weight=\"bold\">" + (.pos | esc) + "</span>\t" + (.m | join(", ") | esc)]
              + (if $d == [] then [$tr | esc]
                 elif any($d[].m[]; . == $tr) then []
                 else ["<span color=\"${p.dim}\">çeviri\t" + ($tr | esc) + "</span>"] end)
              | "<span size=\"xx-large\">" + ($src | esc) + "</span>\n" + (join("\n") | ferah)
            else
              "<span color=\"${p.dim}\" size=\"large\">"
              + (if ($src | length) > 200 then $src[:200] + "…" else $src end | esc)
              + "</span>\n\n" + ($tr | esc | ferah)
            end
        ' <<< "$resp" 2>/dev/null)"; then
        notify "Beklenmeyen yanıt."
        exit 1
      fi

      notify "$body"
    '';
  };
in
{
  home.packages = [ ceviri ];

  services.mako.settings."app-name=ceviri" = {
    anchor = "top-center";
    width = 720;
    # Varsayilan azami yukseklik 100 px; uzun cumle cevirisini keser.
    height = 600;
    font = "Inter, Noto Naskh Arabic 14";
    background-color = p.bg;
    text-color = p.fg;
    border-color = p.border;
    border-size = 2;
    border-radius = 8;
    padding = "16,22";
    margin = "10";
    format = "%b";
    markup = 1;
    history = 0;
    default-timeout = 0;
    on-button-left = "dismiss";
  };
}
