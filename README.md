# Tirachinas

**Tirachinas** (Spanish for "slingshot") is an interactive Adobe AIR / ActionScript 3 experiment made of two applications: a mobile client (`Tirachinas`) and a desktop projector (`Proyector`). The client lets a user type a short message, preview it, and then "aim and fire" it by blowing into the device microphone. Over a local TCP socket (port `1234`) the message is sent to the desktop projector, which registers it on a small web backend, posts it to Twitter through the bundled `tweetr` library, and shows the text as an animated ink "splat" on the big screen at the mouse position. It was designed as a playful public-installation experience where the audience shoots messages onto a projected world.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

> **Security note:** for security reasons, some parts of the project may have been edited or removed. In particular, the example OAuth consumer key/secret that were present in the original sources have been replaced with placeholders (`XXX-XXX-XXX`). A redundant example archive (`docs/oauthexampleproject.zip`) that still contained those unmasked example credentials was excluded from this repository; the sanitized example project remains available under `docs/OAuthExample/`. The code will not authenticate against external services until you supply your own keys.

## Requirements / How to run

- **Language / runtime:** ActionScript 3, Adobe AIR (project descriptors target AIR 3.2 for the client and AIR 3.4 for the projector), Flash/AIR SDK or Adobe Flash Professional / Flash Builder.
- **Libraries / dependencies:** GreenSock (`greensock.swc` / `TweenNano`), `as3crypto.swc`, `textLayout_2.0.0.232.swz`, and the bundled `tweetr` library (`tweetrAIR.swc` plus the `com/shanghaitimes/tweetr` sources).
- **Target environment:** Windows for the packaged `Proyector.app` AIR desktop bundle; the client is packaged for Android (`tirachinas.apk`).
- **Build:** open `Proyector.fla` and `tirachinas.fla` in Flash Professional (or the Flash Builder project under `docs/OAuthExample`) and publish; package the Android client with the AIR SDK (`adt`) using `tirachinas-app.xml`. The desktop projector uses `Proyector-app.xml`.
- **Run:** start `Proyector` first (it listens on TCP `1234` and reads `config.xml`); then run `Tirachinas` on the device and set the server IP on the connection screen. `config.xml` controls the optional web backend URL, the maximum number and scale of on-screen tweets, and the hashtag.

## Assets and multimedia

All multimedia and binary assets (FLA, SWF, APK, PNG/JPG, PSD, packaged `Proyector.app`, etc.) are kept inside this repository. No single file exceeds 100 MB, so there is no separate Release assets ZIP to download.

## Disclaimer

This software is provided "as is", without warranty of any kind, express or implied. No liability is accepted for any errors, data loss, or damages resulting from its use. It is an old educational prototype that depends on discontinued services and an outdated runtime.

**AI training:** the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

---

# Tirachinas

**Tirachinas** es un experimento interactivo en Adobe AIR / ActionScript 3 compuesto por dos aplicaciones: un cliente móvil (`Tirachinas`) y un proyector de escritorio (`Proyector`). El cliente permite escribir un mensaje corto, previsualizarlo y "apuntar y disparar" soplando por el micrófono del dispositivo. Mediante un socket TCP local (puerto `1234`) el mensaje se envía al proyector de escritorio, que lo registra en un pequeño backend web, lo publica en Twitter con la librería `tweetr` incluida y lo muestra como una "mancha" de tinta animada sobre la pantalla grande, en la posición del ratón. Estaba pensado como una experiencia lúdica de instalación pública en la que el público lanza mensajes sobre un mundo proyectado.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

> **Aviso de seguridad:** por motivos de seguridad, es posible que algunas partes del proyecto se encuentren editadas o eliminadas. En concreto, las claves OAuth de ejemplo que había en el código original se han sustituido por marcadores (`XXX-XXX-XXX`). Además, se ha excluido de este repositorio el archivo redundante de ejemplo `docs/oauthexampleproject.zip`, que todavía contenía esas credenciales de ejemplo sin enmascarar; el proyecto de ejemplo saneado sigue disponible en `docs/OAuthExample/`. El código no se autenticará contra servicios externos hasta que introduzcas tus propias claves.

## Requisitos / Cómo ejecutar

- **Lenguaje / runtime:** ActionScript 3, Adobe AIR (los descriptores de proyecto apuntan a AIR 3.2 para el cliente y AIR 3.4 para el proyector), SDK de Flash/AIR o Adobe Flash Professional / Flash Builder.
- **Librerías / dependencias:** GreenSock (`greensock.swc` / `TweenNano`), `as3crypto.swc`, `textLayout_2.0.0.232.swz` y la librería `tweetr` incluida (`tweetrAIR.swc` y las fuentes `com/shanghaitimes/tweetr`).
- **Entorno de destino:** Windows para el paquete `Proyector.app` (bundle de escritorio AIR); el cliente está empaquetado para Android (`tirachinas.apk`).
- **Compilación:** abre `Proyector.fla` y `tirachinas.fla` en Flash Professional (o el proyecto de Flash Builder en `docs/OAuthExample`) y publica; empaqueta el cliente Android con el SDK de AIR (`adt`) usando `tirachinas-app.xml`. El proyector de escritorio usa `Proyector-app.xml`.
- **Ejecución:** inicia primero `Proyector` (escucha en TCP `1234` y lee `config.xml`); después ejecuta `Tirachinas` en el dispositivo y configura la IP del servidor en la pantalla de conexión. `config.xml` controla la URL opcional del backend web, el máximo y la escala de los tweets en pantalla, y el hashtag.

## Recursos y multimedia

Todos los recursos multimedia y binarios (FLA, SWF, APK, PNG/JPG, PSD, el paquete `Proyector.app`, etc.) se mantienen dentro de este repositorio. Ningún archivo individual supera los 100 MB, por lo que no hay un ZIP de recursos separado en Releases.

## Aviso

Este software se proporciona "tal cual", sin ningún tipo de garantía, expresa o implícita. No se acepta responsabilidad alguna por errores, pérdida de datos o daños derivados de su uso. Es un prototipo educativo antiguo que depende de servicios descontinuados y de un runtime obsoleto.

**Entrenamiento de IA:** no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).
