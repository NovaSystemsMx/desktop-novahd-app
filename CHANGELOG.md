# CHANGELOG - NovaHub

## v0.9.2 — Contraste, escala tipográfica y contrato visual

- El thumb del scrollbar usa `fgDim` en vez de `cardHover`: ahora se distingue
  del fondo (3.14–4.45:1) y cumple el mínimo de 3:1 de P2.
- Test de contrato (`test/contrast_contract_test.dart`): valida 4.5:1 para
  texto y 3:1 para límites e iconos leyendo los valores reales del tema.
- Alta aprobada de `yellowText` (`#E5C07B`, ADR 22), con 6.83–9.68:1 en
  todos los fondos. Lo usan el warning de la consola y el icono "En cola",
  antes con el amarillo base; queda cerrada la excepción E7.
- `TextTheme.titleMedium` pasa de 16 a 14/w600 para respetar la escala
  20/14/12 (N1). El test de contrato ya falla si cualquier estilo del tema
  sale de esa escala.
- Los spinners de búsqueda y verificación comparten el token
  `UiTokens.sizeIndicatorStroke` (2 px) y heredan el `blueText` de
  `progressIndicatorTheme`; el de Spotify ya no fija su propio color (N2).
- El label `CONFIGURACIÓN` de Ajustes usa `UiTokens.paddingSectionLabel`
  (16/8) en vez de padding a mano; el bloque gana el aire inferior previsto
  por el contrato (N5).
- El banner de error de Ajustes recibe el foco al aparecer y muestra el
  anillo de 2 px, con el mismo comportamiento que el de Spotify (N6).
- `Buscar` ya no lleva un tooltip que repetía su label: el atajo `Enter`
  se anuncia en la semántica del botón (N7).
- El instalador de Windows incluye `yt-dlp` y `ffmpeg`: la app los busca
  junto al ejecutable (`bin\`) antes de PATH y winget, así funciona sin
  instalar dependencias aparte.
- Icono propio (flecha de descarga sobre el fondo One Dark) en el
  ejecutable y el instalador; se retira el icono por defecto de Flutter.
- La app pasa a llamarse **NovaHub** (antes «Nova Hub Downloader»); el
  ejecutable declara `NovaSystemsMx` como compañía y copyright.

## v0.9.1 — Copy, mínimo de ventana y hovers

- Copy de Ajustes más corto y directo: `Abrir YouTube` y `Guardar` (antes
  `Abrir YouTube para iniciar sesión` y `Guardar cookies`). Los labels de
  botón caben sin truncarse ni encogerse.
- La acción de la tabla mantiene una caja fija de 128 × 40: el aviso
  `En cola` mide igual que el botón `Descargar` y encolar una pista ya no
  mueve la fila (E2).
- La ruta de descargas se muestra también con la cola vacía (divider +
  ruta con ellipsis y tooltip), para dar contexto del destino antes de
  descargar (E3). El vacío de la cola lleva scroll de seguridad a alto
  mínimo.
- Mínimo de ventana plano de 1152 × 640 lógicos (antes dependía de la
  escala): la cola ya no se apila en uso normal y la vista no cambia de
  forma al redimensionar (E4).
- Vuelven los hovers esenciales, sutiles y animados a 160 ms con
  `Curves.easeOut`, sin parpadeo: la fila de resultados parte de `sidebar`
  (no transparente) y funde a `card`; el ítem del sidebar funde a
  `cardHover`, también el activo (el subtítulo sube a `fg` para conservar
  AA 4.5:1). Los botones recuperan un hover perceptible: el primario
  aclara con `white` 15 % (el label sube a 7.0:1) y outlined/text/icono
  rellenan `cardHover`. La cola y los vacíos no llevan hover (no son
  interactivos).
- Foco por teclado visible en todos los controles: borde de 2 px dentro
  de la forma (`blueText`; `darker` sobre los primarios claros) más
  cambio de relleno, y pressed explícito (el primario azul oscurece con
  `darker` 10 %; outlined/text/icono usan `blueText` 12 %). El ítem del
  sidebar y el botón Ajustes activo también muestran el anillo.
- El botón `Abrir YouTube` usa el primario azul del tema con texto
  `darker` (6.38:1), igual que `Guardar`. Se retira el rojo de marca:
  desaparecen `buttonRed`, `onBrand` y su regla de contrato.

## v0.9 — Correcciones de layout y descargas

- Corrige el desbordamiento de 1 px en los tiles de la cola: el borde
  pasa a `foregroundDecoration` y deja de consumir los 40 px útiles
  del tile de 64.
- Corrige el valor de accesibilidad de la barra de progreso para que use
  un porcentaje válido (`42%`) en lugar de texto libre.
- La insignia de "completado" pasa de glifo a disco vectorial con check:
  a 125% el hinting del glifo aplanaba la base del círculo y el icono se
  veía cortado por abajo.
- Arregla la descarga autenticada: yt-dlp recibía el flag inexistente
  `--cookiefile` (fallaba al instante y la cola caía a "sin auth"), el
  temporal se escribía sin la cabecera Netscape y al guardar se
  descartaban las cookies HttpOnly (`#HttpOnly_`), que son justo las de
  sesión. Vuelve a pegar las cookies una vez actualizada la app.
- La barra de estado inferior deja de aparecer en Ajustes: es parte de la
  vista Spotify (búsqueda, cola y descargas).

## v0.8 — Estándar visual 40/14/64

- Adopta la convergencia M3 / Carbon / Fluent: controles, inputs y
  botones a 40; texto 14/12; headers de card a 40; filas/tiles a 64.
- Reemplaza las métricas de v0.7 (48/36/860) por 40/14/64, status bar 32
  y apilado bajo 820 con reparto 1:1.
- Top bar 48, status bar 32, sidebar 256; página 24 y bloque 16.
- Buscador y botón Buscar con altura exacta de 40; foco y estados
  deshabilitados explícitos.
- Vacíos verticales idénticos (tile 48) en tabla y cola; cola 320/360.
- Barra de estado según vista ("Listo para buscar" / "Sesión y ajustes");
  los estados globales de búsqueda y descarga tienen prioridad.
- Copy con `…`, datos largos truncados con tooltip y labels sin recortar.
- Contrato visual v2 en `docs/reglas-ui.md`; auditoría reducida a
  pendientes y excepciones.

## v0.7 — Autenticación anti-bot + accesibilidad UI

- Ajustes con login de YouTube, pegado de cookies (solo necesarias,
  cifradas) y verificación de vigencia con indicador.
- Cadena por descarga: guardadas → plano, con último uso visible.
- Consola de sesión con exportación a novahd-YYYYMMDD.log.
- Requiere Developer Mode (plugins nativos).
- Rampa de texto AA: `fgMid` para secundarios/caps y variantes
  `greenText`/`blueText`/`redText`; botón primario `#7FA3CC`
  con texto oscuro (6.4:1).
- Foco visible por teclado + `Semantics`/live regions en errores,
  progreso de cola y estados; iconos decorativos excluidos.
- Errores de búsqueda y guardado de cookies con Reintentar, foco
  automático y mensaje inline (el veredicto se oculta a los 5s).
- Tabla sin clic en fila (acción solo en Descargar); headers con
  ellipsis; targets de icon-only a 32px.
- Botón Buscar con texto a 48px; tiles azules en estados vacíos;
  badges "Pronto"; status bar 36px con punto-anillo; tildes en copias.
- Ajustes con flujo ordenado (pasos → acción), cards con header
  full-bleed, campo de cookies con label y Paso 3; login en rojo
  de marca con texto negro (revertido en v0.9.1).
- Ventana con tamaño inicial y mínimo según escala del display
  (100/125/150/200%) vía `window_manager` + `screen_retriever`.
- Cola apilada bajo 860px de contenido en ventanas angostas.

## v0.6 — Arquitectura limpia

- `YtDlpEngine` extraído: motor yt-dlp reutilizable sin UI.
- `MusicSearchService` (antes `SpotifyService`): fuera Spotify API.
- `AppConfig` central: tiempos, topes, backoffs y calidades.
- Rebuild granular: la tabla solo se reconstruye si cambia la cola.
- Miniaturas con `cached_network_image` (requiere Developer Mode).
- `safeFileName` elimina emojis; herramienta `tool/engine_check.dart`.

## v0.5 — Robustez de descarga + escala tipográfica

- Cancelar una descarga activa mata yt-dlp + ffmpeg y limpia parciales.
- Reintento progresivo: 3 intentos con backoff 5s/15s y mensajes humanos.
- Errores de búsqueda/descarga humanizados (sin códigos ni stderr).
- `safeFileName` elimina emojis conservando tildes y CJK (verificado).
- Escala tipográfica `AppText` (6 niveles) aplicada a toda la UI.
- Campo de búsqueda con nivel `input` 14 + limpieza de warnings.

## v0.4 — Sistema de color + headers sincronizados

- Azul `#5F7EA6` como color primario (botones con texto oscuro,
  progreso, foco, logo, bordes activos, avisos).
- Verde/amarillo/rojo solo para estados de descarga y errores.
- Headers de ambas tablas a 41px exactos, mismo fondo y divisor.
- Botón Descargar 44px, pill "En cola" 36px; hover + clic en fila.
- Barra de estado con avisos transitorios (adiós snackbars).
- Contador de cola suelto en gris con punto medio.
- Scroll pegado al borde, thumb 8px, sin riel visible.
- Destino: carpeta Descargas directa (sin subcarpeta).
- Título nativo "Nova Hub Downloader" (ventana + exe).
- Paleta recortada a 13 colores (fuera spotify/purple/cyan/orange).

## v0.3 — UI sincronizada + estado vivo

- Headers de ambas tablas a 41px exactos, mismo fondo y divisor.
- Contador de cola suelto (`COLA DE DESCARGAS • N`), sin paréntesis.
- Pill "En cola" del mismo tamaño que "Descargar" (36px).
- Barra de estado refleja búsqueda, cola y avisos ("Agregado a la cola").
- Sin snackbars; sin menciones de calidad en estados de cola.
- Marca "Nova Hub" (sidebar, barra, ventana nativa, exe) y versión v0.3.
- Tablas vacías a alto completo con leyenda; headers fijos con scroll.
- Destino: carpeta Descargas directa (sin subcarpeta).

## v0.2 — Réplica del pipeline Python

- Búsqueda vía `youtubei/v1/search` idéntica a `ytmusicapi 1.11.5`
  (params, versión dinámica, continuations hasta 15, parseo por runs).
- Álbum y duración nativos en filas; relleno de duraciones vía `player`.
- Descarga `bestaudio/best` a MP3 máxima calidad + reintento android.
- Etiquetado ID3v2.3 propio (título/artista/álbum/caratula HD).
- Resolución de binarios por ruta absoluta; sin `cookies.txt`.
- Cola lateral con progreso real y reintentos.

## v0.1 — Esqueleto

- Sidebar + vista Spotify (buscador, tabla, cola) + tema One Dark Pro.
- Búsqueda mock/API y descarga simulada o vía yt-dlp básica.
