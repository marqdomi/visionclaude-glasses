# VisionClaude — Edición para lentes (español)

[English](README.md) · **Español**

**Habla con Claude a través de tus lentes Meta Ray-Ban. Claude ve lo que tú ves y te contesta al oído, en español.**

La cámara y el micrófono de los lentes van a una app en tu iPhone, el iPhone los manda a una sesión de **Claude Code** en tu Mac, y la respuesta de Claude suena en las bocinas de los lentes. Como es tu propia sesión de Claude Code, tiene todas las herramientas MCP y skills que ya configuraste. **No necesitas API key de Anthropic.**

```
Lentes ──Bluetooth──▶ App del iPhone ──Wi-Fi de casa──▶ Claude Code en tu Mac
 (cámara + mic)        (VisionClaude)                    (tus herramientas)
     ▲                                                          │
     └──────────────── respuesta hablada ◀─────────────────────┘
```

Este repositorio es un fork de [visionclaude-glasses](https://github.com/nathanbolda/visionclaude-glasses) de [@nathanbolda](https://github.com/nathanbolda), que a su vez parte de [VisionClaude](https://github.com/mrdulasolutions/visionclaude) de [@mrdulasolutions](https://github.com/mrdulasolutions). Licencia MIT.

---

## Qué agrega este fork

- **Español de punta a punta.** Selector de idioma (English / Español (México)): el reconocimiento de voz usa `es-MX`, la voz del iPhone habla en español y Claude contesta en el idioma en el que le hablas.
- **App en español e inglés.** La interfaz sigue el idioma de tu iPhone.
- **«Oye Claude».** La palabra de activación entiende «Oye/Hola Claude» y las transcripciones típicas («Clod», «Cloud»).
- **Palabras en español para la cámara.** «¿Qué es esto?», «mira», «¿qué ves?», «esa lámpara», «ahí»… prenden la cámara solas.
- **Fotos en alta calidad.** En lugar de un cuadro del video en vivo (504×896 por Bluetooth, borroso), la app le pide a los lentes una foto de verdad, como la del botón de captura. Claude lee logotipos y textos mucho mejor. Si la foto tarda, usa el cuadro del video.
- **Controles en la pantalla principal:**
  - **Escucha:** «Oye Claude» (de fábrica), «Siempre» o «Solo botón».
  - **Micrófono:** siempre significa «hablar»: tocas, hablas y tocas otra vez para enviar.
  - **Cámara:** «Auto» (mira cuando lo pides o presionas dos veces), «Siempre» (cada pregunta lleva foto) o «Apagada».
- **Ves lo que vio Claude.** La foto nítida aparece un momento sobre la vista previa y queda como miniatura en la conversación.
- **Sonido mientras piensa.** Un pulso suave en los lentes mientras Claude prepara la respuesta.
- **Configuración con QR.** Escaneas el código del dashboard con la cámara del iPhone y la app queda conectada.
- **Más rápido.** `start.sh` usa Sonnet con esfuerzo medio de fábrica: en una prueba con fotos reales de los lentes contestó en unos 4 segundos, contra 6 de Haiku y 8 de Opus.
- **Seguimientos con foto.** Si acabas de mandar una foto y la cámara sigue prendida, la siguiente pregunta («ahí, ya lo puedes ver») también lleva foto.
- **Scripts en español.** `setup.sh` y `start.sh` hablan tu idioma, y `start.sh` encuentra `claude` aunque no esté en tu PATH.

---

## Lo que necesitas

| | |
|---|---|
| **Mac** | Xcode **26.4 o más nuevo** (en macOS 27, Homebrew pide Xcode 27). Homebrew. |
| **Claude Code** | Instalado y con tu sesión iniciada: [claude.com/claude-code](https://claude.com/claude-code) |
| **iPhone** | iOS 17.2+, y un cable USB que pase datos (no solo carga) |
| **Lentes** | Ray-Ban Meta (Gen 1 o Gen 2), Ray-Ban Meta Optics, Oakley Meta HSTN o Vanguard, o Meta Ray-Ban Display. Firmware **V130+** y app Meta AI **V292+**. Probado en Ray-Ban Meta Gen 2. |
| **Cuenta de Meta** | **Cuenta de desarrollador verificada** en [wearables.developer.meta.com](https://wearables.developer.meta.com/) (obligatoria desde el 9 de diciembre de 2026). Ver el paso 3. |
| **Apple ID** | Uno gratis sirve. Ver [Apple ID gratis o de paga](#apple-id-gratis-o-de-paga). |

`setup.sh` instala Bun y XcodeGen si te faltan.

---

## Instalación

### 1. Mac

Antes de empezar, abre Xcode una vez (acepta la licencia e instala la plataforma iOS) e inicia sesión en **Xcode → Settings → Accounts** con tu Apple ID.

```bash
git clone https://github.com/marqdomi/visionclaude-glasses.git
cd visionclaude-glasses
./setup.sh
```

El script te pregunta:
- **Tu Team ID de Apple.** Te ofrece el que encuentra en tu llavero.
- **Un bundle ID** único para ti, como `com.tunombre.visionclaude`.
- **Si tienes cuenta de desarrollador de Apple de paga.**

Tus respuestas se guardan en `ClaudeVision/ios/Config/Local.xcconfig`, que nunca se sube a git.

### 2. iPhone

1. Conecta el iPhone con el cable, desbloquéalo y toca **Confiar**.
2. Activa el **Modo de desarrollador**: Configuración → Privacidad y seguridad → Modo de desarrollador. El iPhone se reinicia.
3. Vuelve a correr `./setup.sh` y dile que sí a instalar la app (o abre `ClaudeVision/ios/ClaudeVision.xcodeproj` en Xcode y presiona Run).
4. Solo la primera vez: en el iPhone ve a Configuración → General → **VPN y gestión de dispositivos**, toca tu Apple ID y luego **Confiar**.

### 3. Cuenta de Meta, app Meta AI y lentes

Desde el 9 de diciembre de 2026, Meta solo deja usar el Developer Mode con una cuenta de desarrollador verificada y una cuenta de prueba conectada:

1. Entra a [wearables.developer.meta.com](https://wearables.developer.meta.com/). Lo más sencillo es usar el **mismo correo de la cuenta de Meta que tienes en la app Meta AI** (la de tus lentes).
2. **Team → Verification → Verify my identity**: identificación oficial (INE o pasaporte) y una selfie. Meta suele decidir en minutos.
3. **Team → Members**: en tu fila, toca **Connect**, escribe el correo de la cuenta de Meta de tus lentes, **Get link** y luego **Open link** para aceptar. Debe quedar **Connected / Active**.
4. No necesitas crear un proyecto («New project»): esta app usa el modo de desarrollo de Meta (`MetaAppID = 0`).
5. En la app **Meta AI**: **Configuración → App Info → toca la versión 5 veces**, activa **Developer Mode** y confirma con **Enable**.
6. Apaga los lentes con el **switch de encendido**, espera 5 segundos y vuelve a prenderlos.

### 4. Conectar

1. En la Mac corre **`./start.sh`**:
   - Si te pregunta si confías en la carpeta `session`, elige **Yes, I trust this folder**.
   - Acepta el aviso de **development channel** («I am using this for local development»).
   - Si macOS pregunta, permite que **bun** reciba conexiones entrantes.
   - El dashboard abre en **http://localhost:18790** y muestra la IP de tu Mac y el token.
2. **Lo más rápido:** en el dashboard haz clic en **Reveal QR**, escanea el código con la app **Cámara** del iPhone y toca el aviso que aparece. Se abre VisionClaude, llena Host, Port y Token, y se conecta. Cuando te lo pida, permite el acceso a la **red local**. Debe salir un punto verde.

   **O a mano:** en **Settings** de la app escribe:
   - **Host:** la IP de tu Mac
   - **Port:** `18790`
   - **Channel Token:** el del dashboard («Copy Token»; si tu iPhone y tu Mac usan el mismo Apple ID, se pega solo con el portapapeles universal)

   Toca **Connect** y permite el acceso a la **red local**. Debe salir un punto verde.

   El QR lleva tu token, por eso solo aparece en la propia Mac (en `localhost`). No compartas capturas de pantalla donde se vea.
3. Toca **Connect Glasses via Meta AI** y aprueba en Meta AI.
4. **Settings → Voice & Speech → Language → Español (México)** (sale así de fábrica si tu iPhone está en español).
5. Ponte los lentes con las patas abiertas. La primera vez que Claude use la cámara, Meta AI te pide permiso.

Ahora mira algo y di *«¿Qué estoy viendo?»*.

**Recomendado:** descarga una voz mejorada en español en el iPhone (Configuración → Accesibilidad → Contenido hablado (o «Contenido leído») → Voces → Español (México), por ejemplo Paulina). La app usa la mejor voz instalada.

---

## Cómo se usa

| Haz esto | Qué pasa |
|---|---|
| **Presiona** el botón de captura de los lentes | Suena un tono que sube y empieza a escuchar. Habla y haz una pausa. Se envía sin cámara. |
| **Presiona dos veces** | Igual, pero con foto de lo que estás viendo. |
| Di **«Oye Claude, …»** | Solo en el modo **Wake word or button** (Settings → Voice & Speech). |
| Botón **Escucha** (izquierda) | «Oye Claude»: solo lo que empieza con «Oye Claude», y el botón. «Siempre»: todo lo que oye, incluida otra gente. «Solo botón»: nada hasta que tocas el micrófono o el botón de los lentes. |
| Botón **micrófono** | Toca, habla y toca otra vez para enviar ya. Mientras Claude habla, lo interrumpe. |
| Botón **Cámara** (derecha) | «Auto»: mira cuando lo pides o presionas dos veces, y se apaga sola. «Siempre»: cada pregunta lleva foto; contesta más rápido, pero gasta más batería y la luz de los lentes queda prendida. «Apagada»: nunca toma fotos. |
| Pulso suave | Claude está pensando (se apaga en Settings → Sonido mientras piensa). |
| Dos toques cortos (sonido) | Tu pregunta se envió; la respuesta viene en camino. |
| Tono que baja | Dejó de escuchar; no se envió nada. |

- Decir «esto», «mira», «ves», «ahí» o «esa lámpara» prende la cámara sola.
- Puedes bloquear el iPhone y guardarlo en la bolsa.
- «Hey Meta» sigue yendo a Meta AI.
- En la Mac, Claude te sigue pidiendo permiso en la terminal antes de hacer cualquier cosa que no sea contestar.
- **Para grabar un video:** pon la Cámara en «Siempre» y, si quieres, baja la pausa en Settings → Pause Threshold.
- **Modelo:** `./start.sh` usa Sonnet con esfuerzo medio, que contesta rápido. Para otro: `./start.sh --model opus --effort high` (o las variables `VC_MODEL` y `VC_EFFORT`).

## Apple ID gratis o de paga

| | Apple ID gratis (Personal Team) | Apple Developer Program (99 USD al año) |
|---|---|---|
| Video de los lentes | Bluetooth, 504×896 a 15 fps (la vista previa se ve borrosa; las fotos para Claude sí salen nítidas) | Wi-Fi, 720×1280 a 30 fps |
| La app funciona | **7 días**; luego conecta el iPhone y vuelve a correr `./setup.sh` (como un minuto, conserva tu configuración) | 1 año |
| Configuración | De fábrica | Contesta «sí» a la pregunta de cuenta de paga en `./setup.sh` |

## Fuera de casa

La app puede llegar a tu Mac desde cualquier lugar con [Tailscale](https://tailscale.com) (red privada gratuita entre tus dispositivos). Instálalo en la Mac y el iPhone con la misma cuenta y pon el nombre `.ts.net` de tu Mac en **Away Host**. Detalles en el [README en inglés](README.md#away-from-home).

## Problemas comunes

| Problema | Solución |
|---|---|
| `claude: No such file or directory` al correr `start.sh` | Este fork ya busca `claude` en `~/.local/bin`. Si sigue fallando, agrega `export PATH="$HOME/.local/bin:$PATH"` a tu `~/.zprofile` y abre una terminal nueva. |
| Transcribe lo que dices pero **Claude no contesta** (se queda cargando) | Claude Code perdió el channel, por ejemplo al cambiar al renderer de pantalla completa o al reconectar con `/mcp`. Cierra con `/exit` y vuelve a correr `./start.sh`. |
| Homebrew dice que Xcode está desactualizado | Actualiza Xcode en la App Store (en macOS 27 pide Xcode 27) y vuelve a correr `./setup.sh`. |
| Meta AI no deja activar el Developer Mode | Revisa que tu cuenta esté verificada y conectada (paso 3) y que la app Meta AI tenga iniciada esa misma cuenta. Si la verificación se queda «In review», hay que esperar a Meta. |
| «Device unavailable» / la sesión se corta | Apaga y prende los lentes **con el switch**, y vuelve a elegir Meta Ray-Ban. |
| Se queda en «Connecting…» a la Mac | Host debe ser la IP de tu Mac, no `localhost`. Misma red Wi-Fi. Permite Red local para VisionClaude (Configuración → Privacidad → Red local). Permite bun en el firewall de macOS. |
| No encuentra el iPhone | Usa un cable de datos, desbloquéalo, toca Confiar y activa el Modo de desarrollador. |
| La app deja de abrir después de una semana | Caducó la firma del Apple ID gratis. Conecta el iPhone y vuelve a correr `./setup.sh`. |
| «Glasses firmware update required» | Actualiza los lentes en Meta AI (necesitan V130+). |

La app guarda un log en `Documents/visionclaude.log` del iPhone. Con el iPhone conectado:

```bash
xcrun devicectl device copy from --device <id> --domain-type appDataContainer --domain-identifier <tu bundle ID> --source Documents/visionclaude.log --destination ./visionclaude.log
```

## Seguridad

- El servidor del channel escucha en tu red local para que el iPhone lo alcance. Todo, menos `/health` y `/local-ip`, pide el token, que se guarda en `~/.claude/channels/visionclaude/.channel-token` (solo tu usuario puede leerlo). El token y el QR de configuración del dashboard (`/token`, `/setup-qr.svg`) solo se entregan a la propia Mac.
- `start.sh` corre con las confirmaciones de permisos normales. No uses `bypassPermissions`: cualquiera con tu token, o que hable cerca de tus lentes, podría hacer cosas en tu Mac sin preguntarte.
- No abras el puerto 18790 a internet con redirección de puertos; la conexión no va cifrada.

## Licencia y créditos

MIT. Basado en [visionclaude-glasses](https://github.com/nathanbolda/visionclaude-glasses) de [@nathanbolda](https://github.com/nathanbolda) y en [VisionClaude](https://github.com/mrdulasolutions/visionclaude) de [@mrdulasolutions](https://github.com/mrdulasolutions). Usa el [Wearables Device Access Toolkit](https://github.com/meta/meta-wearables-dat-ios) de Meta. Al usarlo aceptas los [Meta Wearables Developer Terms](https://wearables.developer.meta.com/terms) y la [Acceptable Use Policy](https://wearables.developer.meta.com/acceptable-use-policy).

No está afiliado, respaldado ni relacionado con Anthropic, PBC ni con Meta Platforms, Inc. Claude es una marca registrada de Anthropic. Meta y Ray-Ban son marcas de sus respectivos dueños.
