# Validación y mantenimiento

## Configuración actual

La [guía de atajos en letra grande](../ATAJOS.pdf) se regenera con
`python scripts/build_shortcuts_pdf.py`. `python scripts/check_docs.py`
comprueba que el PDF coincide con su fuente, que conserva todas las teclas
de `WORKFLOW.md`, que cada ficha indica cómo empezar y trae un ejemplo por
comando, y que el índice enumera los plugins del lockfile. Pages
comprueba la vigencia y el diseño del PDF antes de desplegar, prueba el
botón de descarga en Chromium y verifica el SHA-256 público al terminar.

- La instalación limpia verifica la revisión de cada plugin configurado y falla
  ante errores de Neovim, señales y resúmenes ausentes, incluso con código de
  salida cero. La [matriz validate](https://github.com/chochy2001/Neovim-Vim_Configuration/actions/runs/46560843634)
  confirmó Windows, macOS y Linux después del cambio de la prueba de terminales.
- La prueba de arranque verifica `VimEnter` y ejecuta `VeryLazy` en modo headless
  antes de cargar el resto de plugins. El verificador rechaza errores de
  callbacks y autocmds aunque aparezca un resumen verde. La instalación de
  plugins conserva las descargas de parsers y herramientas desactivadas.
- La integración comprueba la apertura de agentes desde el archivo y desde
  una selección, con CLI local simulada. Verifica directorio, ruta absoluta,
  prompt, ocultación, reapertura y recarga de archivos. Las respuestas de
  proveedores y sus políticas administradas se comprueban por separado.
- Telescope prueba dos archivos del mismo nombre en distintos directorios,
  el nombre completo en la fila, las coordenadas y la ruta real de la entrada.
  También verifica que el filtro use nombres de directorio completos con
  separadores de Unix y Windows. Una prueba de la recarga externa distingue
  un borrador sin guardar de un archivo creado por otro proceso.
- La prueba de `gd` controla el orden de dos respuestas para comprobar que
  una petición anterior no pueda tomar el control después de pulsar `gd` otra
  vez. Las pruebas de terminal usan procesos reales y comprueban la selección
  de trabajos ocultos, el cierre de un trabajo durante la selección y la
  recuperación del panel cuando era la única ventana abierta.
- También se comprobó que cada pestaña recupere sus propios terminales y
  que los reemplazos de archivos durante la línea de comandos se puedan
  detectar sin perder el borrador. El salto de respaldo se probó con
  declaraciones `enum` y `@interface` de Java sin servidor LSP.
- Se comprobó la restauración de todos los terminales después de abrir y
  volver a ocultar sólo uno, y el cambio de orientación del mismo proceso.
  `:RunFile` usa un terminal propio y `:RunClose` cierra su panel.
- Las búsquedas de la palabra bajo el cursor distinguen mayúsculas. Si
  guardar cambia las líneas seleccionadas, el agente pide seleccionar
  de nuevo antes de enviar el fragmento.
- La barra de navegación descarta el identificador de una petición de
  símbolos cuando termina. Así evita enviar una cancelación redundante.
  El nivel del log de LSP y los avisos del servidor se conservan.
- En macOS se comprobaron 23 LSP con archivos representativos y peticiones de
  símbolos. PostgreSQL también produjo y retiró un diagnóstico sintáctico sin
  base de datos. En VerificadorPrecio se probaron cinco saltos reales con
  `gd` y sus regresos con `Ctrl-o`, y dos instancias de Kotlin simultáneas.
  Son comprobaciones representativas por lenguaje, no un análisis de todos los
  archivos de cada repositorio.
- [practice-pages](https://github.com/chochy2001/Neovim-Vim_Configuration/actions/workflows/pages.yml)
  prueba en Chromium el sitio generado y publica ese mismo artefacto. La
  comprobación posterior pide `revision.txt` al sitio público y compara su
  contenido con el commit del workflow.

### Actualizar otro equipo

1. Guarda los archivos, sal con `:qa` y ejecuta `git pull --ff-only` en la
   copia del repositorio enlazada a Neovim.
2. Abre una sesión nueva. Ejecuta `:Lazy restore` si cambió el lockfile y
   `:checkhealth` para revisar el entorno. Abre un archivo de cada lenguaje
   que uses y consulta `:LspStatus` y `:Mason` si falta un servidor.
3. Desde la raíz, ejecuta `python scripts/verify.py`, y añade `--tools`
   para comprobar parsers y formateadores instalados. Para una instalación
   aislada desde cero, usa `python scripts/verify.py --install`.
4. Las revisiones programadas detectan regresiones externas. Si un paso
   falla, conserva el log, reproduce el error y corrige la causa antes de
   publicar. Evita reemplazar un fallo por un salto silencioso de la prueba.

### Cobertura de repositorios y selección de plugins

El inventario local contó archivos versionados con `git ls-files` y
`hg files`, excluyendo dependencias y salidas de compilación. Encontró 160
copias Git en el SSD y, en las rutas de desarrollo del Mac fuera del SSD,
9 Git y 2 Mercurial. Las cifras incluyen clones de un mismo proyecto.
De esas 171 copias, 37 contienen Dart, 35 Swift, 33 Go, 28 Kotlin,
26 TypeScript, 21 Java, 14 Astro, 12 PHP, 4 Rust, 4 C# y 1 Svelte.
Los archivos de configuración identificaron 34 copias con pubspec y 34
con Gradle, 32 con Android, 30 con Xcode, 5 con Next.js, 4 con SwiftPM
y 2 con proyectos .NET.

En el Mac se instalaron los parsers faltantes de Java, C#, XML, Groovy,
Svelte y PowerShell. XML instaló también DTD. La validación compiló las
consultas de los 35 parsers presentes. Las instalaciones automáticas
siguen el tipo de archivo que se abre.

Se probó el ejemplo de [Kotlin y Android](ATAJOS.md#kotlin-y-android) con
`s`, `S`, `yr` y `R` en el TUI, además de los objetos de texto, los
saltos y el intercambio de argumentos. Con el `ctags` de Xcode primero
en el `PATH`, `<leader>tb` encontró Universal Ctags y mostró los símbolos
Kotlin del ejercicio.
En VerificadorPrecio, `gd` abrió `ProductItem.kt` desde la referencia en
`Api.kt` y `Ctrl+o` devolvió el cursor a la referencia original.

En perfiles interactivos sin herramientas previas se comprobó que abrir un
JSON solicitó `json-lsp` y lo adjuntó al archivo. En un perfil sin parsers,
abrir Java compiló el parser de Java y activó el resaltado en esa misma
sesión. La detección de raíz se comprobó también con un archivo Java de un
proyecto Mercurial real.

| Flujo | Opción revisada | Integración en esta configuración |
|---|---|---|
| Símbolos de código | [Telescope](https://github.com/nvim-telescope/telescope.nvim#pickers), [Aerial](https://github.com/stevearc/aerial.nvim) | `<leader>fs` usa el selector LSP de Telescope y complementa la ruta de símbolos de Dropbar. |
| Contexto e IA | [opencode.nvim](https://github.com/NickvanDyke/opencode.nvim), [CodeCompanion](https://github.com/olimorris/codecompanion.nvim) | El menú existente abre los CLIs, comparte archivo o selección y mantiene los trabajos vivos al ocultarlos. |
| Swift y Android | [xcodebuild.nvim](https://github.com/wojciech-kulik/xcodebuild.nvim), [Overseer](https://github.com/stevearc/overseer.nvim/blob/master/doc/guides.md) | Overseer descubre tareas SwiftPM y Gradle. Para proyectos Xcode, [Xcode Build Server](https://github.com/SolaWing/xcode-build-server) comparte el contexto de compilación con SourceKit. |
| Rust | [rustaceanvim](https://github.com/mrcjkb/rustaceanvim), [rust-analyzer](https://github.com/rust-lang/rust-analyzer) | Se conserva el servidor del toolchain y las tareas Cargo de Overseer. |

En la copia local de TiendaUNAM se compiló el esquema de iOS para simulador.
Antes de configurar BSP, SourceKit devolvía símbolos del archivo, pero la
petición de definición de `ProductRepository` no devolvía destinos. Con
`xcode-build-server` 1.3.0, `gd` devolvió el tipo y el inicializador en
`ProductRepository.swift`. Se abrió la primera entrada y `Ctrl-o` volvió al
archivo y la línea originales. El build salió con código 0 y emitió un aviso
del enlazador de RealmSwift.

### Rendimiento de arranque

En macOS Apple Silicon con Neovim 0.12.6 y plugins instalados, se comparó
`nvim --headless -i NONE --startuptime LOG .config/nvim/lua/terminals.lua +qa`
con `NVIM_OFFLINE=1` y perfiles aislados. En 12 arranques medidos por
configuración después de dos de calentamiento, la mediana bajó de 189,10 ms
a 99,52 ms. El cambio lee la versión del JDK desde el archivo `release` y
usa `java -version` cuando el metadato falta. El tiempo se mide hasta
`NVIM STARTED`. La inicialización posterior de los servidores LSP se
comprueba por separado.

Para el cambio de archivos, se midió Which-key en Neovim 0.12.6 con 12
búferes, los mapas normales de la sesión local y un cliente RPC local
que enviaba 300 cambios por ronda. Después del calentamiento, la mediana
de 18 rondas bajó de 42,49 a 35,89 ms. El contador de reconstrucciones
del menú pasó de 81 a 0 durante esas rondas. Los eventos de cambio de
tipo de archivo, LSP y salida del terminal siguen refrescando los mapas.
Con el comando de arranque anterior, las medianas fueron 93,29 y
93,34 ms, respectivamente.

En una sesión interactiva con Lua, Telescope y Fugitive permanecieron
sin cargar después de `VeryLazy`, y SchemaStore se cargó al iniciar el
servidor JSON. JDT LS busca Java al abrir un búfer Java. Para un shim sin
archivo `release`, consulta la propiedad `java.home` del runtime real.

Para Java, `JDTLS_JAVA_HOME` permite elegir el JDK del servidor. Cuando
`JAVA_HOME` indica otro JDK con metadatos de versión, se registra también
para que JDT LS pueda elegir un runtime compatible con el Gradle del proyecto.
En VerificadorPrecio se comprobó la inicialización y la respuesta a símbolos
de Java con Gradle 8.7 y el JDK 17 de la terminal registrado. Durante la
primera importación, el servidor anotó el
[aviso interno Java Model 969](https://github.com/eclipse-jdtls/eclipse.jdt.ls/issues/3181)
del módulo Android. Al reabrir el mismo workspace, la consulta volvió a
responder y el servidor no registró ese aviso otra vez.

Copilot usa por defecto el servidor incluido en el plugin fijado por el
lockfile. La primera edición evita la descarga automática con `npx`.
Se conserva la posibilidad de elegir otra versión con `g:copilot_version`.

### Búsqueda de texto

En VerificadorPrecio, con ripgrep 16.0.0 en macOS, se midió la búsqueda
de `suspend` con los argumentos de Telescope. En 20 ejecuciones por
configuración después de cuatro de calentamiento, la mediana del proceso
bajó de 22,41 a 15,51 ms y se conservaron las 62 coincidencias de código.
Ripgrep omite `.git` y `node_modules` antes de recorrerlos. El selector
real se probó también con `.github` y con nombres de directorio parecidos.

### Navegación y Rust

Con Neovim 0.12.6 en macOS Apple Silicon, se alternaron 20 saltos por versión
a `java.util.ArrayList` en el mismo `src.zip` del JDK 17, después de dos
de calentamiento. La mediana del tiempo que `gd` mantuvo ocupado el editor
bajó de 9,22 a 1,24 ms. La llegada a la definición pasó de 9,22 a 9,58 ms.
La lectura del archivo ahora se completa en segundo plano.

`:ProjectGrepWord` busca una palabra completa desde la raíz del repositorio.
La prueba de arranque añade un módulo después de construir el índice de Lua
y comprueba que `User LazyReload` lo actualiza. En terminal, `Espacio f w`
encontró `porcentaje` en dos líneas de un archivo Kotlin de prueba y excluyó
`Porcentaje` y `porcentajeTotal`.

`Espacio p s` abre la declaración seleccionada y conserva el texto y la
raíz del repositorio al pasar a búsqueda literal. Se probaron ambas rutas
en terminal con un cliente LSP de prueba. En KioscoAlmacen, `kotlin_lsp`
respondió con una lista vacía al solicitar símbolos del proyecto.
La prueba de conexión y consulta de símbolos del archivo recibió respuesta.
En terminal, `Espacio x m` cerró el panel de un error largo y
`:Noice history` recuperó el mensaje. La suite comprobó 274 combinaciones
de atajo y modo de `WORKFLOW.md`, incluidos los mapas de Neo-tree y Oil.

En una copia temporal, la suite anterior aceptó que `Espacio f g` abriera
archivos recientes. La prueba de integración ahora ejecuta el atajo y
comprueba la búsqueda de texto y su raíz. La misma modificación hizo
fallar la prueba nueva. Desde una sesión iniciada en `src/`, `Espacio f f`
y `Espacio .` encontraron el `README.md` de la raíz. Las pruebas también
revisan prefijos en seis modos con los mapas de un búfer LSP y los comandos
Ex de la sección Useful Commands de `WORKFLOW.md`. Para las combinaciones
con Espacio y los comandos Ex, el validador del PDF exige que el ejemplo
muestre las teclas de la ficha.

En una terminal, `Espacio t o` producía E89 cuando otro archivo tenía
cambios sin guardar. La prueba comprueba que se cierra el archivo guardado
y se conservan el archivo activo y el archivo modificado.

`Espacio f k` y `:FindShortcuts` buscan por el nombre en inglés del
atajo. La prueba busca una acción de Terminal desde Normal y comprueba
que Enter muestra la tecla y su modo. La suite verifica que los atajos
con Espacio de la hoja de práctica tienen nombre y que los grupos
principales de Which-key siguen visibles en una terminal de 60×20.

`:LspStatus` distingue los clientes del búfer activo de los de la sesión
completa, accesibles con `:LspStatus!`. La prueba de ejecución de JavaScript
ejecuta Node sin abrir un cliente LSP para el archivo temporal.

Ripgrep y StyLua ya usan Rust. Para un proyecto con `Cargo.toml`,
`<leader>rp` ofrece las tareas de Cargo que detecta Overseer. Se comprobaron
`cargo check`, `cargo test`, `cargo fmt --check` y una respuesta de
`rust_analyzer` en un proyecto temporal sin dependencias.

## Registro histórico del 10 de noviembre de 2026

Fecha: **10 de noviembre de 2026**. Plataforma ejecutada: macOS (Apple
Silicon), Neovim **0.12.6**; la CI repite las suites en Windows, Linux y macOS.
El entrenador se valida en CI con Flutter **3.47.7** y Dart **3.13** (versión estándar de la flota).
Este documento registra pruebas concretas, su alcance y cómo repetirlas.
Las decisiones técnicas se apoyan en [SOURCES.md](SOURCES.md).

## Resultados

| Comprobación | Resultado |
|---|---|
| Regresiones de configuración | 15 pruebas pasan; cada prueba nueva se comprobó fallando sin su arreglo |
| Integración cargando todos los plugins | 13 comprobaciones pasan, incluida la hoja de atajos de la página de práctica, incluidas paridad IdeaVim (96 acciones verificadas en el código de JetBrains), terminales laterales, Markdown renderizado y ausencia de APIs obsoletas |
| Instalación de plugins desde cero en estado aislado | Pasa; restaura el lockfile y carga los plugins |
| Parsers instalados | 28 bibliotecas cargan, producen árboles y compilan sus consultas: los 27 lenguajes configurados (Rust añadido) más `php_only`, que se instala con PHP |
| Formateadores reales | StyLua/Lua y Prettier/JSON modifican el texto exactamente como se espera |
| LSP en archivos reales | 15 servidores: cliente único, adjunto y petición respondida |
| Página de práctica | 93 ejercicios resueltos con su solución en Chromium headless, ninguno antes de teclear; respuestas a medias rechazadas; 25 excluidos con su motivo medido; ninguno usa un comando de una lección posterior; sin errores de JavaScript |
| Ruta del curso | Todo comando que enseñan los módulos 1 a 7 de la presentación tiene ejercicio en la página, salvo 21 excepciones justificadas en `tests/test_route.py` (`:w`, `:q`, ventanas, `Ctrl-r`...) |
| Referencia de edición | 50 casos coinciden con Neovim en texto, cursor y modo, incluidos los 13 ejercicios |
| Entrenador | 89 tests pasan; análisis sin incidencias; formato Dart correcto |
| Cobertura del entrenador | 770/821 líneas: 93,79%; mínimo de CI 90%, sin excluir la interfaz |
| Verificador de cobertura | 6 tests Python pasan; rechaza informes vacíos, incompletos, inconsistentes y umbrales incumplidos |
| Compilación de escritorio | Release de Windows, Linux y macOS generado y empaquetado en runners nativos |
| Vim clásico | Arranque básico con el Vim de Git for Windows, sin vim-plug instalado |
| Herramientas Mason de la configuración | 16 versiones coinciden con el registro actualizado; Astro actualizado a 2.16.16 |
| Plugins de lazy | 80 comprobados mediante fetch; sin errores ni actualizaciones pendientes según ramas/versiones configuradas |
| Material del curso | PDF de 17 páginas regenerado, texto/enlaces comprobados y páginas inspeccionadas; diapositivas comprobadas en Chrome |

Los tests LSP se ejecutaron sobre archivos del propio repo (configuración Lua,
trainer Dart, scripts Python, pubspec YAML, fixtures JSON y diapositivas HTML) y
archivos locales existentes de Go, C++, TOML, TypeScript, Astro, CSS, Bash, PHP
y Dockerfile, sin modificarlos. Servidores comprobados: `lua_ls`, `dartls`,
`pyright`, `yamlls`, `jsonls`, `html`, `gopls`, `clangd`, `taplo`, `vtsls`,
`astro`, `cssls`, `bashls`, `intelephense` y `dockerls`.

En las diapositivas se comprobaron la carga, N/P, flecha derecha y el retorno
circular entre primera/última, además de la composición de las pantallas de
introducción e historia. No se publicaron contenidos en Udemy.

La verificación distingue el arranque de la carga diferida, la presencia de un
cliente de su respuesta efectiva y las fuentes registradas de los clientes de
formato realmente adjuntos.

## Repetir las pruebas

Desde la raíz, con Neovim, Node y Python en PATH:

```sh
python scripts/verify.py
python scripts/verify.py --tools
python scripts/vim_reference.py --check
```

`verify.py` crea config/cache/datos/estado en un directorio temporal corto.
Reutiliza plugins, Mason y parsers instalados mediante enlaces; desactiva
descargas automáticas y no utiliza sesiones del usuario. Guarda un log por
suite y muestra su ubicación. Para otra instalación: `--data RUTA`.
Node permite ejecutar una prueba real con rutas que contienen espacios,
apóstrofos y signos de dólar.

`--tools` exige parsers, StyLua y Prettier ya instalados. Comprueba formato en un
proyecto temporal propio: Prettier respeta los patrones de `.gitignore`, incluso
al recibir texto por stdin. No se desactiva esa protección para conseguir un
resultado verde.

Para comprobar una instalación independiente desde cero, con red:

```sh
python scripts/verify.py --install
```

Esto prueba bootstrap, restauración e integración de plugins. No acredita la
instalación de cada SDK, servidor, parser y depurador opcional. El log de
instalación se conserva en el sandbox.

Para comprobar clientes LSP ya instalados:

```sh
python scripts/verify.py --lsp-file lua_ls=.config/nvim/init.lua --lsp-file dartls=trainer/lib/main.dart --lsp-file pyright=scripts/verify.py
python scripts/verify.py --lsp-file yamlls=trainer/pubspec.yaml --lsp-file jsonls=trainer/test/fixtures/neovim.json --lsp-file html=course/udemy/slides-intro.html
# Go: añade --lsp-file gopls=RUTA_A_UN_ARCHIVO_REAL_DEL_PROYECTO
```

Se espera inicialización, se deja completar `didOpen`, se exige un solo cliente
y se envía `textDocument/documentSymbol`. Un timeout, respuesta con error o
`window/logMessage` de nivel Error falla la prueba. Un aviso upstream no se
convierte automáticamente en un defecto de la configuración.

Entrenador:

```sh
cd trainer
flutter pub get
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test --coverage
python ../scripts/check_coverage.py --min 90
flutter build windows --release
```

Los fixtures contienen texto, cursor y modo producidos por Neovim limpio. Antes
de la corrección, 17 de los 41 casos revelaban diferencias del motor: conteos,
cancelación, `cw`, `cc`, deshacer, pegado y movimientos entre líneas, entre otros.
Las aserciones comparan resultados exactos; no basta con un prefijo del texto.
La ampliación a 50 casos detectó y corrigió `ciw` seguido de deshacer en un
búfer vacío, y añadió `<BS>` a la interpretación de secuencias. Se prueba
también el modo devuelto por Neovim. La cobertura creció de 80,42% a 93,79%
con interacciones de teclado, importación, cancelación, eliminación y límites
de archivos/carpetas. Solo se sustituye el diálogo nativo del selector; se leen
archivos temporales reales.
Otra regresión demostró que Tab no introducía tabulaciones en mecanografía:
se corrigió y ahora pueden completarse los archivos importados que las contienen.

El umbral usa el porcentaje sin redondear y exige que estén presentes todos los
archivos Dart de `trainer/lib`; no usa exclusiones para elevar el resultado.
Para probar el propio verificador desde la raíz:

```sh
python -m unittest discover -s tests -p "test_*.py"
```

Documentación y PDF:

```sh
python -m pip install -r requirements-docs.txt
python scripts/build_course_pdf.py
python scripts/check_docs.py
```

El PDF incorpora la huella SHA-256 del Markdown normalizado a LF. La prueba
rechaza un PDF desactualizado, caracteres de sustitución y enlaces locales
rotos. La inspección visual se hace aparte, renderizando páginas con Poppler;
no se deduce calidad visual solo de extraer texto.

## Correcciones y mantenimiento

- APIs de Neovim intactas: compatibilidad de git-conflict aislada en su módulo.
- Tree-sitter se carga al inicio según upstream. Se reparó una instalación
  incompleta sin metadatos de revisión; se validaron bibliotecas y consultas.
- Mason prepara PATH antes de detectar servidores y habilita solo los configurados.
  Dart pertenece a flutter-tools; reiniciar un proyecto no detiene los demás.
- Formato con un único cliente adjunto; cerrar buffers no descarta cambios.
- Selección de IA por caracteres/líneas/bloques; el usuario revisa y pega antes
  de enviar. No se realizaron peticiones a servicios de IA durante las pruebas.
- Ejecución con rutas protegidas y compilación condicionada al éxito; el
  comando renderizado evita la expansión adicional de variables de code_runner.
- file_picker 12, importaciones normalizadas y motor de prácticas corregido.
- Remoto de la copia local de flutter-tools actualizado de `akinsho` a
  `nvim-flutter`, coincidiendo con el spec; lazy vuelve a comprobarlo sin errores.
- Se retiraron del índice de Git 13 gitlinks sin `.gitmodules`, la copia de
  vim-plug, el historial netrw y `.zshrc`. Las copias locales se conservaron.
  Esto no reescribe el historial Git.

El lockfile de lazy **ya estaba versionado**. Se quitó una regla de ignorado
contradictoria y se actualizaron sus revisiones, además de añadir cmp-buffer.
Mason y los SDK externos no quedan fijados por ese archivo.

`flutter pub outdated` no deja actualizaciones resolubles pendientes tras
`flutter pub upgrade` (incluido `meta` 1.19.0). `material_color_utilities`
0.13.0 y `test_api` 0.7.12 permanecen restringidos por la versión de Flutter;
sus versiones publicadas más nuevas no se fuerzan con overrides.

## Entornos y límites de la validación

- La revisión `be1ce68` pasó la matriz CI Linux/macOS/Windows, el entrenador,
  el umbral de cobertura y la documentación en [GitHub Actions](https://github.com/chochy2001/Neovim-Vim_Configuration/actions/runs/34084380721).
  Cada push vuelve a validar el commit publicado; el estado actual está en
  [validate](https://github.com/chochy2001/Neovim-Vim_Configuration/actions/workflows/validate.yml).
- Las tres compilaciones de `be1ce68` pasaron y generaron paquetes descargables
  en [desktop-release](https://github.com/chochy2001/Neovim-Vim_Configuration/actions/runs/34084340736).
  Los paquetes no están firmados; compilar no sustituye probar cada diálogo
  nativo en una sesión gráfica. Las siguientes ejecuciones quedan en el
  [historial del workflow](https://github.com/chochy2001/Neovim-Vim_Configuration/actions/workflows/desktop-release.yml).
- Las acciones de JetBrains requieren su IDE. El arranque de Vim básico no
  certifica sus plugins legados.
- Los LSP no enumerados arriba, las sesiones de depuración, los SDK adicionales
  y los flujos autenticados de GitHub/Copilot/CLI necesitan pruebas específicas.
- El entrenador implementa un subconjunto de Vim; 50 ejemplos no equivalen a
  conformidad completa con todo Vim ni con toda la edición Unicode.
- Comparar declaraciones de mapas detecta propietarios repetidos en los specs;
  no demuestra que ningún plugin cree sobrescrituras dinámicas en otro estado.

Estas limitaciones delimitan la evidencia; no se presenta el resultado como
una garantía universal de ausencia de errores.
