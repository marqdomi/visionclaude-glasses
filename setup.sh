#!/bin/bash
# VisionClaude (glasses edition) — setup for Channel Mode + the iOS app.
# Safe to re-run. Nothing here needs an Anthropic API key: Claude runs in your
# own Claude Code session.
# Messages follow your Mac's language (Spanish or English). Force one with
# VC_LANG=es ./setup.sh  or  VC_LANG=en ./setup.sh

set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
IOS="$REPO/ClaudeVision/ios"
CHANNEL="$REPO/ClaudeVision/channel"
SESSION="$REPO/session"
LOCAL_CFG="$IOS/Config/Local.xcconfig"

# ── Language ──────────────────────────────────────────────────────────────
ES=0
case "${VC_LANG:-}" in
  es*) ES=1 ;;
  en*) ES=0 ;;
  *) if [[ "${LANG:-}" == es* ]] || defaults read -g AppleLanguages 2>/dev/null | sed -n 2p | grep -qE '^[[:space:]]*"?es'; then ES=1; fi ;;
esac
# t "English" "Español": prints the one for the current language.
t() { if (( ES )); then printf "%s" "$2"; else printf "%s" "$1"; fi; }

bold() { printf "\033[1m%s\033[0m\n" "$1"; }
ok()   { printf "  \033[32m✓\033[0m %s\n" "$1"; }
warn() { printf "  \033[33m!\033[0m %s\n" "$1"; }
fail() { printf "  \033[31m✗\033[0m %s\n" "$1"; }
ask()  { local a; printf "  %s " "$1" >&2; read -r a; printf "%s" "$a"; }
yes()  {
  local a; printf "  %s %s " "$1" "$(t "[Y/n]" "[S/n]")" >&2; read -r a
  [[ ! "$a" =~ ^[Nn] ]]
}

bold "$(t "VisionClaude setup" "Instalación de VisionClaude")"
echo

# ── 1. Tools ──────────────────────────────────────────────────────────────
bold "$(t "1/5  Checking tools" "1/5  Revisando herramientas")"
[[ "$(uname)" == "Darwin" ]] || { fail "$(t "macOS required" "Se necesita macOS")"; exit 1; }
ok "macOS $(sw_vers -productVersion)"

DEV_DIR="$(xcode-select -p 2>/dev/null || true)"
if [[ "$DEV_DIR" == *CommandLineTools* ]] && [[ -d /Applications/Xcode.app ]]; then
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi
if ! xcodebuild -version >/dev/null 2>&1; then
  fail "$(t "Xcode not found. Install Xcode 26.4 or later (App Store or developer.apple.com/download)." \
           "No se encontró Xcode. Instala Xcode 26.4 o más nuevo (App Store o developer.apple.com/download).")"
  exit 1
fi
XC_VER="$(xcodebuild -version | head -1 | awk '{print $2}')"
XC_MAJOR="${XC_VER%%.*}"; XC_MINOR="$(echo "$XC_VER" | cut -d. -f2)"; XC_MINOR="${XC_MINOR:-0}"
if (( XC_MAJOR < 26 )) || { (( XC_MAJOR == 26 )) && (( XC_MINOR < 4 )); }; then
  fail "$(t "Xcode $XC_VER is too old. Meta's glasses SDK needs Xcode 26.4 or later (update it in the App Store)." \
           "Xcode $XC_VER es muy viejo. El SDK de los lentes de Meta necesita Xcode 26.4 o más nuevo (actualízalo en la App Store).")"
  exit 1
fi
ok "Xcode $XC_VER"
if ! xcodebuild -license check >/dev/null 2>&1; then
  fail "$(t "Accept the Xcode license first: open Xcode once (or run: sudo xcodebuild -license accept)." \
           "Primero acepta la licencia de Xcode: ábrelo una vez (o corre: sudo xcodebuild -license accept).")"
  exit 1
fi

need_brew() {
  command -v brew >/dev/null || { fail "$(t "Homebrew is needed to install $1: https://brew.sh" "Se necesita Homebrew para instalar $1: https://brew.sh")"; exit 1; }
}
brew_install() {
  brew install "$@" || {
    fail "$(t "Homebrew couldn't install $*. If it says Xcode is outdated, update Xcode in the App Store and run ./setup.sh again." \
             "Homebrew no pudo instalar $*. Si dice que Xcode está desactualizado, actualiza Xcode en la App Store y vuelve a correr ./setup.sh.")"
    exit 1
  }
}
if ! command -v bun >/dev/null; then
  need_brew bun
  if yes "$(t "Bun is missing. Install it with Homebrew?" "Falta Bun. ¿Lo instalo con Homebrew?")"; then brew_install oven-sh/bun/bun; else exit 1; fi
fi
ok "Bun $(bun --version)"
if ! command -v xcodegen >/dev/null; then
  need_brew XcodeGen
  if yes "$(t "XcodeGen is missing. Install it with Homebrew?" "Falta XcodeGen. ¿Lo instalo con Homebrew?")"; then brew_install xcodegen; else exit 1; fi
fi
ok "XcodeGen $(xcodegen --version | awk '{print $NF}')"
# Claude Code's native installer puts claude in ~/.local/bin, which not every shell has on its PATH.
CLAUDE_BIN="$(command -v claude || true)"
if [[ -z "$CLAUDE_BIN" && -x "$HOME/.local/bin/claude" ]]; then CLAUDE_BIN="$HOME/.local/bin/claude"; fi
if [[ -n "$CLAUDE_BIN" ]]; then
  ok "Claude Code $("$CLAUDE_BIN" --version 2>/dev/null | awk '{print $1}')"
else
  warn "$(t "Claude Code CLI not found. Install it: https://claude.com/claude-code" \
           "No se encontró Claude Code. Instálalo: https://claude.com/claude-code")"
fi
echo

# ── 2. Signing (Team ID + bundle ID) ──────────────────────────────────────
bold "$(t "2/5  iOS signing" "2/5  Firma de la app de iOS")"
if [[ -f "$LOCAL_CFG" ]] && yes "$(t "Keep your existing settings in ios/Config/Local.xcconfig?" "¿Conservo tu configuración en ios/Config/Local.xcconfig?")"; then
  ok "$(t "Using existing Local.xcconfig" "Uso el Local.xcconfig que ya tienes")"
else
  echo "  $(t "Sign in to Xcode first: Xcode > Settings > Accounts > + > Apple ID." \
              "Primero inicia sesión en Xcode: Xcode > Settings > Accounts > + > Apple ID.")"
  echo "  $(t "A free Apple ID works (Personal Team); the app then needs reinstalling every 7 days." \
              "Un Apple ID gratis sirve (Personal Team); la app se tiene que reinstalar cada 7 días.")"
  TEAM=""
  # The OU of an "Apple Development" certificate is the Team ID.
  CERT_TEAMS="$(security find-certificate -a -c "Apple Development" -p 2>/dev/null \
    | openssl crl2pkcs7 -nocrl -certfile /dev/stdin 2>/dev/null \
    | openssl pkcs7 -print_certs -noout 2>/dev/null \
    | sed -nE 's/^subject=.*OU ?= ?([A-Z0-9]{10}).*/\1/p' | sort -u || true)"
  N_TEAMS="$(printf "%s" "$CERT_TEAMS" | grep -c . || true)"
  if [[ "$N_TEAMS" == "1" ]]; then
    if yes "$(t "Found Team ID $CERT_TEAMS in your keychain. Use it?" "Encontré el Team ID $CERT_TEAMS en tu llavero. ¿Lo uso?")"; then TEAM="$CERT_TEAMS"; fi
  elif [[ "$N_TEAMS" -gt 1 ]]; then
    echo "  $(t "Team IDs in your keychain:" "Team IDs en tu llavero:")"; printf "    %s\n" $CERT_TEAMS
  fi
  while [[ ! "$TEAM" =~ ^[A-Z0-9]{10}$ ]]; do
    [[ -n "$TEAM" ]] && warn "$(t "A Team ID is 10 letters/digits." "Un Team ID tiene 10 letras o números.")"
    echo "  $(t "Find it in Xcode: open ClaudeVision.xcodeproj > target > Signing & Capabilities > Team," \
                "Búscalo en Xcode: abre ClaudeVision.xcodeproj > target > Signing & Capabilities > Team,")"
    echo "  $(t "or at developer.apple.com/account > Membership details." \
                "o en developer.apple.com/account > Membership details.")"
    TEAM="$(ask "$(t "Apple Team ID:" "Team ID de Apple:")")"
    TEAM="$(echo "$TEAM" | tr '[:lower:]' '[:upper:]' | tr -d '[:space:]')"
  done
  USER_SLUG="$(whoami | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9')"
  DEFAULT_BUNDLE="com.${USER_SLUG:-me}.visionclaude"
  BUNDLE="$(ask "$(t "Bundle ID (must be unique to you) [$DEFAULT_BUNDLE]:" "Bundle ID (tiene que ser único para ti) [$DEFAULT_BUNDLE]:")")"
  BUNDLE="${BUNDLE:-$DEFAULT_BUNDLE}"
  WIFI="NO"
  if yes "$(t "Do you have a PAID Apple Developer Program membership (\$99/yr)? (No = free Apple ID)" \
              "¿Tienes cuenta DE PAGA del Apple Developer Program (99 USD al año)? (No = Apple ID gratis)")"; then
    echo "  $(t "Paid teams can stream glasses video over Wi-Fi (better quality)." \
                "Con cuenta de paga el video de los lentes puede ir por Wi-Fi (mejor calidad).")"
    if yes "$(t "Turn on Wi-Fi video?" "¿Activo el video por Wi-Fi?")"; then WIFI="YES"; fi
  fi
  {
    echo "// Written by setup.sh — your machine only (ignored by git)."
    echo "DEVELOPMENT_TEAM = $TEAM"
    echo "PRODUCT_BUNDLE_IDENTIFIER = $BUNDLE"
    if [[ "$WIFI" == "YES" ]]; then
      echo "VC_WIFI_STREAMING = YES"
      echo "CODE_SIGN_ENTITLEMENTS = ClaudeVision/ClaudeVision-WiFi.entitlements"
    fi
  } > "$LOCAL_CFG"
  ok "$(t "Saved ios/Config/Local.xcconfig (Wi-Fi video: $WIFI)" "Guardé ios/Config/Local.xcconfig (video por Wi-Fi: $WIFI)")"
fi
echo

# ── 3. Generate the Xcode project ─────────────────────────────────────────
bold "$(t "3/5  Generating the Xcode project" "3/5  Generando el proyecto de Xcode")"
(cd "$IOS" && xcodegen generate --quiet)
ok "ClaudeVision/ios/ClaudeVision.xcodeproj"
echo

# ── 4. Channel server + Claude Code launch folder ─────────────────────────
bold "$(t "4/5  Channel server" "4/5  Servidor del channel")"
(cd "$CHANNEL" && bun install --frozen-lockfile >/dev/null)
ok "$(t "Channel dependencies installed" "Dependencias del channel instaladas")"
mkdir -p "$SESSION/.claude"
BUN_PATH="$(command -v bun)"
cat > "$SESSION/.mcp.json" <<EOF
{
  "mcpServers": {
    "visionclaude": {
      "command": "$BUN_PATH",
      "args": ["run", "$CHANNEL/server.ts"]
    }
  }
}
EOF
# Only VisionClaude's own reply tools are pre-approved. Everything else Claude
# does from the glasses still asks you for approval in the terminal.
cat > "$SESSION/.claude/settings.local.json" <<'EOF'
{
  "enabledMcpjsonServers": ["visionclaude"],
  "permissions": {
    "allow": [
      "mcp__visionclaude__reply",
      "mcp__visionclaude__edit_message",
      "Read(~/.claude/channels/visionclaude/**)"
    ]
  }
}
EOF
# Instructions for the glasses session (short spoken replies, camera, safety). Kept if you edited it.
[ -f "$SESSION/CLAUDE.md" ] || cp "$REPO/ClaudeVision/session-template/CLAUDE.md" "$SESSION/CLAUDE.md"
ok "$(t "Launch folder: session/ (start it with ./start.sh)" "Carpeta de arranque: session/ (se inicia con ./start.sh)")"
echo

# ── 5. Build + install on a connected iPhone (optional) ───────────────────
bold "$(t "5/5  iPhone app" "5/5  App del iPhone")"
DEVICE_ID="$(xcrun devicectl list devices 2>/dev/null | awk '/physical/ && /connected/ {for (i=1;i<=NF;i++) if ($i ~ /^[0-9A-F]{8}-[0-9A-F]{16}$|^[0-9A-F-]{25,}$/) {print $i; exit}}' || true)"
if [[ -z "$DEVICE_ID" ]]; then
  warn "$(t "No iPhone connected. Plug it in (unlocked, tap Trust, Developer Mode on) and re-run," \
           "No hay iPhone conectado. Conéctalo (desbloqueado, toca Confiar, Modo de desarrollador activado) y vuelve a correr esto,")"
  warn "$(t "or open ClaudeVision/ios/ClaudeVision.xcodeproj in Xcode and press Run." \
           "o abre ClaudeVision/ios/ClaudeVision.xcodeproj en Xcode y presiona Run.")"
elif yes "$(t "Build and install the app on your iPhone now?" "¿Compilo e instalo la app en tu iPhone ahora?")"; then
  BUILD_DIR="$REPO/.build-ios"
  (cd "$IOS" && xcodebuild -project ClaudeVision.xcodeproj -scheme ClaudeVision \
      -destination "id=$DEVICE_ID" -derivedDataPath "$BUILD_DIR" \
      -allowProvisioningUpdates build -quiet) || {
    fail "$(t "Build failed. Common fixes: sign in to Xcode (Settings > Accounts); enable Developer Mode on the iPhone; pick a different bundle ID if Apple says it's taken." \
             "Falló la compilación. Lo más común: inicia sesión en Xcode (Settings > Accounts); activa el Modo de desarrollador en el iPhone; usa otro bundle ID si Apple dice que ya está ocupado.")"
    exit 1
  }
  xcrun devicectl device install app --device "$DEVICE_ID" \
    "$BUILD_DIR/Build/Products/Debug-iphoneos/ClaudeVision.app" >/dev/null
  ok "$(t "Installed on your iPhone" "Instalada en tu iPhone")"
  echo "  $(t "First launch: iPhone Settings > General > VPN & Device Management > trust your Apple ID." \
              "Primera vez: en el iPhone ve a Ajustes > General > VPN y gestión de dispositivos > confía en tu Apple ID.")"
fi
echo

bold "$(t "Done. Next:" "Listo. Lo que sigue:")"
if (( ES )); then
cat <<'EOF'
  0. Meta exige desde el 9 de diciembre de 2026 una cuenta de desarrollador verificada en
     wearables.developer.meta.com (Team > Verification) y conectar la cuenta de Meta de tus
     lentes en Team > Members > Connect. Sin eso no se puede activar el Developer Mode.
  1. App Meta AI: Ajustes > App Info > toca la versión 5 veces > activa Developer Mode para
     tus lentes. Luego apaga y prende los lentes con el switch.
  2. En tu Mac:  ./start.sh   (acepta el aviso de development channel; si macOS pregunta,
     permite conexiones entrantes a "bun"). El dashboard abre en http://localhost:18790.
  3. En Settings de la app: Host = la IP de tu Mac, Port = 18790, Token = el del dashboard.
     Toca Connect y permite el acceso a la red local.
  4. Settings > Connect Glasses via Meta AI > aprueba. Elige Meta Ray-Ban como cámara.
     Para hablar en español: Settings > Voice & Speech > Language > Español (México).
EOF
else
cat <<'EOF'
  0. Since December 9, 2026 Meta requires a verified developer account at
     wearables.developer.meta.com (Team > Verification) and your glasses' Meta account
     connected under Team > Members > Connect. Without it, Developer Mode can't be turned on.
  1. Meta AI app: Settings > App Info > tap the version 5 times > turn on Developer Mode
     for your glasses. Then power-cycle the glasses with the power switch.
  2. On your Mac:  ./start.sh   (accept the development-channel prompt; if macOS asks,
     allow "bun" incoming connections). The dashboard opens at http://localhost:18790.
  3. In the app's Settings: Host = your Mac's IP, Port = 18790, Token = from the dashboard.
     Tap Connect and allow Local Network access.
  4. Settings > Connect Glasses via Meta AI > approve. Then set the camera source to Meta Ray-Ban.
EOF
fi
