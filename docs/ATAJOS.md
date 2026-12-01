# Neovim con el teclado

Referencia de la configuración de este repositorio. Cada ficha indica dónde
usar el atajo y qué resultado esperar. Las pruebas que escriben o ejecutan
código usan un archivo de práctica o una copia de trabajo.

En las fichas, **Espacio** es la tecla líder. Pulsa las letras una tras otra.
Un signo + indica teclas simultáneas. Las mayúsculas cuentan. Teclea los
comandos que empiezan con dos puntos y confirma con Enter.

## Orientación y modos

**Usa** Neovim y Which-key al abrir un archivo o un repositorio con `nvim .`.
**Prueba** Pulsa Espacio y espera el menú. Pulsa f para entrar en búsquedas.
Vuelve con Retroceso y cierra con Esc. Usa `:verbose nmap` y el atajo para
ver qué archivo configuró la acción.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>` | Normal / visual | Muestra los grupos de Which-key tras una pausa. |
| `:WhichKey` | Línea de comandos | Abre el menú de teclas. Añade un prefijo para entrar en su grupo. |
| `<C-d>` / `<C-u>` | Which-key | Recorre el menú hacia abajo o hacia arriba. |
| `i` / `a` / `o` | Normal | Empieza a escribir antes del cursor, después de él o en una línea nueva. |
| `Esc` / `jj` | Insertar | Regresa a Normal. Esc evita esperar el segundo carácter si solo querías escribir j. |
| `v` / `V` / `<C-v>` | Normal | Selecciona caracteres, líneas enteras o columnas. |
| `h` / `j` / `k` / `l` | Normal | Mueve el cursor a izquierda, abajo, arriba o derecha. |
| `<C-d>` / `<C-u>` | Normal | Baja o sube media pantalla. |
| `gg` / `G` | Normal | Salta al principio o al final del archivo. |
| `:w` / `:q` / `:qa` | Línea de comandos | Guarda, cierra la ventana actual o sale de Neovim si están guardados los cambios. |

## Edición y búsqueda dentro del archivo

**Usa** las acciones nativas y vim-surround en un archivo de práctica.
**Prueba** Escribe dos líneas con la misma palabra. Busca con /, recorre
con n y N, y limpia el resaltado con Espacio dos veces. Envuelve una palabra
con `ysiw)` y elimina los paréntesis con `ds)`.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `/` / `?` | Normal | Busca hacia delante o hacia atrás dentro del archivo. |
| `n` / `N` | Normal | Repite la búsqueda en el mismo sentido o en el contrario y centra la vista. |
| `*` / `#` | Normal | Busca la palabra completa bajo el cursor hacia delante o hacia atrás. |
| `g*` / `g#` | Normal | Busca el texto bajo el cursor aunque forme parte de otra palabra. |
| `<leader><leader>` | Normal | Quita el resaltado de la búsqueda. |
| `d` / `c` / `y` | Normal | Espera un movimiento para borrar, cambiar o copiar. Prueba dw, ciw y yy. |
| `p` / `P` | Normal | Pega después o antes del cursor. |
| `u` / `<C-r>` / `.` | Normal | Deshace, rehace o repite el último cambio. |
| `<A-j>` / `<A-k>` | Normal / visual | Mueve la línea o selección hacia abajo o hacia arriba. |
| `>` / `<` | Visual | Aumenta o reduce la sangría y conserva la selección. |
| `<leader>u` / `<leader>U` | Visual | Convierte la selección a minúsculas o a mayúsculas. |
| `gcc` / `gc` | Normal / visual | Comenta una línea con gcc o la selección con gc. Repite para descomentar. |
| `ys` / `ds` / `cs` | Normal | Añade, elimina o cambia delimitadores con vim-surround. Completa el operador con su objeto. |
| `S` | Visual | Rodea la selección con el delimitador que elijas. |

## Saltos, etiquetas y búsqueda estructural

**Usa** Flash, Tagbar y nvim-treesitter-textobjects en un archivo de código.
Tagbar requiere un ctags compatible. Los objetos dependen del parser y
de las consultas del lenguaje. Con un operador, los saltos de Tree-sitter
incluyen el carácter de destino. Para borrar una declaración completa,
usa el objeto de texto de la función o de la clase.
**Prueba** Entra en una función y pulsa `vif`. Comprueba la selección.
Sal con Esc y pulsa `]f` para ir al comienzo de la siguiente función.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `s` | Normal / visual / operador | Flash muestra etiquetas para saltar al texto que escribas. |
| `S` | Normal / operador | Flash permite elegir una región del árbol sintáctico. |
| `r` | Operador | Flash toma un objeto de texto desde otra posición. Prueba yr y luego un objeto. |
| `R` | Visual / operador | Flash selecciona un objeto a partir de una búsqueda de Tree-sitter. |
| `<leader>tb` | Normal | Abre o cierra el esquema de símbolos de Tagbar. |
| `af` / `if` | Visual / operador | Selecciona la función completa o su interior. |
| `ac` / `ic` | Visual / operador | Selecciona la clase completa o su interior. |
| `daf` / `dac` | Normal | Borra la función o clase completa. La declaración siguiente conserva su primera letra. |
| `aa` / `ia` | Visual / operador | Selecciona el argumento con su contexto o solo su interior. |
| `ai` / `ii` | Visual / operador | Selecciona el condicional completo o su interior. |
| `al` / `il` | Visual / operador | Selecciona el bucle completo o su interior. |
| `]f` / `[f` | Normal / visual / operador | Salta al comienzo de la función siguiente o anterior. |
| `]c` / `[c` | Normal / visual / operador | Salta al comienzo de la clase siguiente o anterior. |
| `]a` / `[a` | Normal / visual / operador | Salta al argumento siguiente o anterior. |
| `]F` / `[F` | Normal / visual / operador | Salta al final de la función siguiente o anterior. |
| `<leader>sa` / `<leader>sA` | Normal | Intercambia el argumento del cursor con el siguiente o con el anterior. |

## Buscar archivos, texto y símbolos

**Usa** Telescope y project.nvim. Para buscar texto necesitas ripgrep.
Los símbolos de código requieren un LSP que proporcione esa consulta.
**Prueba** Desde la raíz de un repo, abre un archivo con Espacio f f. Busca
una función del archivo con Espacio f s. Selecciónala con Enter y vuelve
a la línea anterior con Ctrl+o.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>ff` / `<leader>.` | Normal | Busca archivos por nombre. Son dos atajos para el mismo selector. |
| `<leader>fg` | Normal | Busca texto en los archivos del proyecto mientras escribes. |
| `<leader>fw` / `:ProjectGrepWord` | Editor | Busca la palabra completa bajo el cursor respetando mayúsculas. |
| `<leader>fs` / `:DocumentSymbols` | Editor | Filtra clases, métodos y funciones del archivo actual. |
| `<leader>ps` | Normal | Busca símbolos de todo el workspace del LSP. |
| `<leader>fo` / `<leader>fb` | Normal | Lista archivos recientes o búferes abiertos. |
| `<leader>fh` / `<leader>fc` / `<leader>fk` | Normal | Busca temas de ayuda, comandos Ex o mapeos instalados. |
| `<leader>fp` | Normal | Cambia a un proyecto reciente registrado por project.nvim. |
| `<C-n>` / `<C-p>` | Telescope | Baja o sube en los resultados mientras escribes. |
| `Enter` / `<C-c>` | Telescope | Abre el resultado seleccionado o cancela el selector. |
| `<C-q>` | Telescope | Envía resultados a quickfix para revisarlos después. |
| `<leader>sr` / `:GrugFar` | Editor | Abre el reemplazo por proyecto. Examina el resultado antes de aplicar cambios. |

## Explorar carpetas

**Usa** Neo-tree para el árbol del proyecto y Oil para ver un directorio
como un búfer editable.
**Prueba** Abre Neo-tree y revela el archivo activo con Espacio f r.
Prueba Oil en una carpeta temporal. Cambia el nombre de un archivo
en el listado y revisa la operación que propone al guardar.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>pv` / `:Neotree` | Editor | Alterna el árbol desde el editor o abre el comando de Neo-tree. |
| `<leader>pe` / `<leader>pf` / `<leader>wt` | Normal | Abre y enfoca el árbol, con las variantes de exploración del proyecto. |
| `<leader>fr` | Normal | Revela el archivo actual en la estructura. |
| `<leader>bf` | Normal | Muestra la vista flotante de búferes de Neo-tree. |
| `<leader>we` | Neo-tree | Vuelve al editor desde el árbol. |
| `j` / `k` / `Enter` / `l` | Neo-tree | Recorre nodos y abre el archivo o directorio seleccionado. |
| `?` | Neo-tree | Lista los atajos disponibles dentro del panel. |
| `<leader>-` / `<leader>oe` | Normal | Alterna la ventana flotante de Oil en la carpeta del archivo. |
| `:Oil` | Línea de comandos | Abre la carpeta del archivo en una ventana normal. |
| `Enter` / `-` / `g?` | Oil | Abre la entrada, sube al directorio padre o muestra la ayuda de Oil. |
| `:w` | Oil | Guarda los cambios del listado como operaciones de archivos. Revisa la vista previa. |

## Acciones dentro de Neo-tree

**Usa** estas teclas con el foco en el árbol. Para modificar archivos usa
una carpeta desechable.
**Prueba** Previsualiza un archivo con P, entra a la vista con Espacio f e
y recupera el editor con Espacio w e desde el árbol.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `P` / `<leader>fe` | Neo-tree | Alterna la vista previa o la enfoca una vez abierta. |
| `h` / `C` / `z` | Neo-tree | Pliega el nodo actual o, con z, todos los nodos. |
| `o` / `s` / `S` / `t` | Neo-tree | Abre la entrada en el editor, división vertical, horizontal o pestaña. |
| `w` / `i` | Neo-tree | Elige la ventana para abrir o inspecciona los detalles del archivo. |
| `a` / `A` / `r` / `d` | Neo-tree | Añade archivo o carpeta, renombra o elimina la entrada. |
| `y` / `x` / `p` | Neo-tree | Copia, corta o pega la entrada desde el portapapeles del árbol. |
| `c` / `m` | Neo-tree | Copia o mueve la entrada a la ruta que indiques. |
| `<` / `>` / `R` | Neo-tree | Cambia de fuente en el árbol o refresca el listado. |
| `Retroceso` / `.` | Neo-tree | Sube al directorio padre o fija la raíz en el directorio elegido. |
| `q` / `Esc` | Neo-tree | Cierra el árbol o cancela la acción que esté abierta. |

## Acciones dentro de Oil

**Usa** estos mapas desde una vista de Oil abierta. Las teclas operan
sobre la entrada bajo el cursor.
**Prueba** Previsualiza con Ctrl+p. Pulsa g seguido de un punto para alternar los archivos ocultos.
Teclea g? para consultar el menú del panel.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `sv` / `sh` / `<C-t>` | Oil | Abre la entrada en división vertical, horizontal o pestaña. |
| `<C-p>` / `<C-c>` | Oil | Previsualiza la entrada o cierra Oil. |
| `gr` / `_` | Oil | Refresca el listado o abre el directorio de trabajo actual. |
| `~` / `<Char-96>` | Oil | Cambia el directorio de trabajo de la pestaña o el global, respectivamente. Si el acento grave es una tecla muerta en tu distribución, púlsala y después Espacio. |
| `gs` / `gx` | Oil | Cambia el criterio de orden o abre el archivo con una aplicación externa. |
| `g.` / `g\` | Oil | Muestra u oculta archivos ocultos, o alterna la vista de papelera si está disponible. |

## Git y diferencias

**Usa** Fugitive, Diffview y LazyGit dentro de un repositorio Git. Fetch,
pull y push requieren un remoto. Haz las pruebas de escritura en una rama
o repositorio descartable.
**Prueba** Modifica una línea en un repositorio de práctica. Abre
Espacio g s y confirma que aparece el archivo. Luego abre Diffview para
comparar las dos versiones.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>gs` | Normal | Abre el estado Git en Fugitive. |
| `<leader>gc` | Normal | Abre el flujo de commit. Revisa qué está preparado antes de confirmar. |
| `<leader>gf` / `<leader>gl` / `<leader>gp` | Normal | Trae referencias, integra cambios remotos o publica commits. |
| `<leader>gb` / `<leader>gbl` | Normal | Abre el blame del archivo o muestra el autor de la línea en una ventana. |
| `<leader>gbt` | Normal | Alterna la información de blame al final de la línea. |
| `<leader>gbr` / `<leader>gbc` | Normal | Abre el enlace remoto del código o compara los cambios locales con HEAD~1. |
| `<leader>gh` / `<leader>ghd` | Normal | Muestra el historial corto o el gráfico con ramas. |
| `<leader>gd` | Normal | Abre una comparación Git en división. |
| `<leader>gdo` / `:DiffviewOpen` | Editor | Abre Diffview para revisar los cambios del repositorio. |
| `<leader>gdq` / `<leader>gdf` | Normal | Cierra Diffview o alterna su lista de archivos. |
| `<leader>gdh` / `<leader>gdl` | Normal | Abre el historial del archivo o la comparación de cambios locales. |
| `<leader>tg` | Normal | Abre LazyGit si el ejecutable está disponible. |

## Cambios por bloque y conflictos Git

**Usa** Gitsigns para bloques de cambios y git-conflict para marcadores
de una fusión.
**Prueba** Cambia dos líneas separadas en un archivo versionado.
Salta entre ellas y previsualiza cada bloque. Para probar la resolución,
usa una copia con un conflicto de ejemplo.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>gn` / `<leader>gnp` | Normal | Salta al bloque de cambios siguiente o anterior. |
| `]c` / `[c` | Diff nativo | Salta a la diferencia siguiente o anterior en la ventana diff. |
| `<leader>gsa` / `<leader>gsu` | Normal | Ejecuta la acción de preparar o alternar el bloque actual de Gitsigns. |
| `<leader>gsp` | Normal | Muestra las líneas del bloque antes y después. |
| `<leader>gsr` / `<leader>gsb` | Normal | Revierte el bloque o los cambios del búfer. Pruébalo en una copia. |
| `ih` | Visual / operador | Selecciona el bloque de cambios como objeto de texto. |
| `]x` / `[x` | Normal | Va al conflicto siguiente o anterior. |
| `<leader>gco` / `<leader>gct` | Normal | Conserva la versión local o la entrante del conflicto actual. |
| `<leader>gcb` / `<leader>gcn` | Normal | Conserva ambas versiones o elimina las dos partes en conflicto. |

## Definiciones y edición semántica

**Usa** el LSP del lenguaje, Trouble, nvim-cmp y el formateo configurado.
Inicia con un archivo real de un proyecto que tenga su SDK.
**Prueba** Coloca el cursor sobre una llamada, pulsa gd y confirma que
llegas a la declaración. Si aparece una lista, elige con Enter. Pulsa
Ctrl+o para volver. Kotlin, Swift y Java pueden necesitar indexación.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `gd` | Normal | Salta a la definición. Puede listar varias ubicaciones o buscar texto si falta una respuesta. |
| `<C-o>` / `<leader>b` | Normal | Regresa a una posición anterior de la lista de saltos. |
| `<C-i>` / `<leader>f` | Normal | Avanza en la lista de saltos. La combinación con Espacio comparte prefijo con las búsquedas. |
| `gi` / `go` | Normal / LSP | Busca la implementación o la definición del tipo bajo el cursor. |
| `gR` | Normal / LSP | Abre las referencias en Trouble. |
| `K` / `gs` | Normal / LSP | Muestra documentación del símbolo o la firma y parámetros de la llamada. |
| `<leader>rn` | Normal / LSP | Renombra el símbolo usando el servidor. |
| `<leader>ca` | Normal / visual / LSP | Enumera acciones de código para la posición o selección. |
| `<leader>fm` / `:CheckFormatters` | Editor | Formatea con una fuente aplicable o consulta los formateadores disponibles. |
| `<C-space>` | Insertar | Muestra el menú de autocompletado. |
| `<C-n>` / `<C-p>` / `<CR>` | Autocompletado | Elige la siguiente sugerencia, la anterior o confirma. |
| `<C-j>` / `<C-k>` | Insertar / selección | Expande un fragmento LuaSnip y avanza o retrocede entre sus campos. |
| `<C-b>` / `<C-f>` / `<C-e>` | Autocompletado | Desplaza la descripción hacia arriba o abajo, o cierra el menú. |

## Diagnósticos y tareas pendientes

**Usa** Trouble, todo-comments y el diagnóstico de Neovim. Un proyecto válido
puede mostrar una lista vacía.
**Prueba** Abre un archivo con un error deliberado. Consulta Espacio x s
para comprobar el servidor. Abre Espacio x d y salta a la línea del error.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>xx` / `<leader>xw` | Normal | Alterna el panel de diagnósticos del workspace. |
| `<leader>xd` / `<leader>xX` | Normal | Filtra los diagnósticos al archivo actual. |
| `<leader>xs` / `:LspStatus` | Editor | Muestra clientes del búfer y si anuncian soporte para definiciones. |
| `:LspStatus!` / `:checkhealth vim.lsp` | Línea de comandos | Revisa servidores de toda la sesión o el informe de salud del LSP. |
| `<leader>xl` / `<leader>xq` | Normal | Abre la lista de ubicaciones de la ventana o la lista quickfix. |
| `<leader>xt` | Normal | Lista comentarios TODO y similares en Trouble. |
| `<leader>xn` / `<leader>xp` | Normal | Va al siguiente diagnóstico o al anterior. |
| `]t` / `[t` | Normal | Salta al TODO siguiente o al anterior. |

## Marcadores, búferes y ventanas

**Usa** Harpoon y Bufferline para archivos frecuentes. Un búfer es un
archivo abierto. Una ventana muestra un búfer.
**Prueba** Abre dos archivos, añade uno con Espacio m a y selecciónalo
con Espacio 1. Prueba cerrar con Ctrl+q en una copia con cambios sin guardar
y confirma que se protegen.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>ma` / `<leader>mh` | Normal | Añade el archivo a Harpoon o abre el menú de marcadores. |
| `<leader>1` - `<leader>9` | Normal | Abre el marcador asignado a ese número. |
| `<leader>mp` / `<leader>mn` | Normal | Pasa al marcador anterior o al siguiente. |
| `<leader>bn` / `<leader>bp` | Normal | Pasa al búfer siguiente o anterior. |
| `<S-l>` / `<S-h>` | Normal | Alterna rápido al siguiente búfer o al anterior. |
| `<leader>bd` / `<C-q>` | Normal | Cierra el búfer sin forzar el descarte de cambios. |
| `<leader>bl` / `<leader>bh` | Normal | Cierra búferes a la derecha o a la izquierda. |
| `<leader>bP` / `<leader>bt` | Normal | Elige un búfer por letra o alterna su fijación. |
| `<leader>to` | Normal | Cierra los otros búferes. |

## Divisiones y enfoque

**Usa** las ventanas nativas, WinShift, ufo.nvim, Zen Mode y Undotree.
**Prueba** Divide el editor en dos con Espacio s v. Cambia entre paneles
con Ctrl+h o Ctrl+l. Pulsa Espacio s o y comprueba que queda una ventana.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>wh` / `<leader>wj` / `<leader>wk` / `<leader>wl` | Normal | Enfoca la ventana izquierda, inferior, superior o derecha. |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Normal | Cambia de ventana en la misma dirección que h, j, k y l. |
| `<space>h` / `<space>l` | Normal | Otra forma de enfocar el panel izquierdo o derecho. |
| `<leader>sv` / `<leader>sh` | Normal | Divide la ventana vertical u horizontalmente. |
| `<leader>sc` / `<leader>so` | Normal | Cierra la ventana actual o conserva solo la actual. |
| `<leader>_` | Normal | Maximiza la altura de la división. |
| `<leader>wm` / `<leader>ws` | Normal | Mueve una ventana con WinShift o la intercambia con otra. |
| `<leader>za` | Normal | Abre o cierra el pliegue bajo el cursor. |
| `<leader>zR` / `zR` / `<leader>zM` / `zM` | Normal | Abre todos los pliegues con R o cierra todos con M. |
| `<leader>zr` / `<leader>zm` | Normal | Abre o cierra un nivel de pliegues. |
| `zK` | Normal | Vista previa de un pliegue o información del símbolo. |
| `<leader>zz` / `:ZenMode` | Editor | Alterna una vista centrada para enfocarte en el archivo. |
| `<leader>u` | Normal | Abre el árbol de cambios. Usa esta ficha desde Normal. |

## Terminales, paneles y procesos

**Usa** ToggleTerm y los paneles integrados de Neovim. Para volver a escribir
en un terminal después de salir a Normal, pulsa i.
Esc y Esc dos veces se entregan al programa que corre en el terminal.
**Prueba** Abre Espacio t v y escribe `pwd`. Sal a Normal, alterna
los terminales con Espacio t a y comprueba que el mismo shell sigue vivo.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>tt` | Normal | Abre el terminal flotante principal. |
| `<leader>tv` / `<leader>th` | Normal | Muestra el terminal al lado derecho o abajo. Anteponer un número elige otra sesión. |
| `<leader>ta` / `<leader>tl` | Normal | Oculta o recupera terminales divididos, o elige un terminal de la lista. |
| `<leader>tn` / `<leader>tp` | Normal | Abre la consola de Node o Python. |
| `<leader>tu` / `<leader>tF` | Normal | Abre el monitor del sistema o muestra la ayuda del CLI de Flutter en un terminal. |
| `<leader>tm` | Normal | Alterna entre Markdown renderizado y texto sin formato. |
| `jj` / `<C-\><C-n>` | Terminal | Sale a Normal de terminal. El proceso sigue en ejecución. |
| `i` | Normal de terminal | Vuelve a escribir en el proceso del panel. |
| `<leader>rs` | Normal | Detiene el trabajo actual o selecciona uno. Úsalo cuando quieras terminar el proceso. |

## Tareas, ejecución y pruebas

**Usa** code_runner, Overseer y vim-test. En Android se usa el wrapper de
Gradle al probar tareas del proyecto. En SwiftPM se usa el SDK de Swift.
**Prueba** En un SwiftPM abre Espacio r p, elige swift test y revisa
el resultado en Espacio o o. En Gradle elige gradlew test. Prueba
Espacio t e n solo dentro de un test de un runner compatible.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>r` / `<leader>rf` | Normal | Ejecuta el archivo guardado en su propio terminal. Ambos atajos usan el mismo runner. |
| `<leader>rft` | Normal | Ejecuta el archivo guardado en una pestaña nueva. |
| `<leader>rc` | Normal | Cierra la ventana del runner. |
| `<leader>rb` | Normal | Ejecuta make si existe. |
| `<leader>rp` / `<leader>or` / `:OverseerRun` | Editor | Muestra las tareas detectadas para el proyecto. |
| `<leader>oo` / `<leader>oi` | Normal | Alterna la lista de tareas o elige una acción de un trabajo existente. |
| `<leader>ob` | Normal | Ejecuta una tarea encontrada con la etiqueta BUILD. |
| `o` / `?` | Overseer | Abre la salida de la tarea o muestra la ayuda del panel. |
| `<leader>ten` / `<leader>tenf` | Normal | Ejecuta el test cerca del cursor o el archivo de pruebas. |
| `<leader>tena` / `<leader>tenl` | Normal | Ejecuta la suite o vuelve a ejecutar el último test. |

## Agentes de IA en el terminal

**Usa** el lanzador con un CLI instalado y autenticado. Desde un archivo, el
atajo de un agente pide una instrucción antes de abrir el panel. Al enviarla,
Neovim guarda los cambios pendientes y pasa el contexto al CLI. El lanzador solicita
modo YOLO, que puede ejecutar herramientas sin confirmar según la cuenta y el CLI.
**Prueba** Abre un archivo de prueba en una carpeta desechable. Pulsa Espacio
a s y pide que identifique el archivo y la línea. En el panel, pulsa jj para
volver a Normal, ocúltalo con Espacio a h y vuelve a abrirlo con la misma tecla.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>as` | Normal / visual | Elige agente y escribe una instrucción con el archivo o la selección. |
| `<leader>aa` | Normal / visual | Elige OpenCode directamente. Desde un archivo o selección, pide la instrucción para enviar con el contexto. |
| `<leader>ar` | Normal | Recupera una sesión de OpenCode para el proyecto. |
| `<leader>ah` | Normal | Oculta o vuelve a mostrar el último agente. |
| `<leader>ax` / `<leader>ac` | Normal | Elige Codex o Claude Code. |
| `<leader>ag` / `<leader>ak` | Normal | Elige Gemini o Grok. |
| `<leader>ap` / `<leader>am` | Normal | Elige Copilot CLI o Muse. |
| `<leader>au` / `<leader>an` / `<leader>ai` | Normal | Elige Cursor Agent, Antigravity o Kimi. |
| `<C-p>` | OpenCode | Abre la lista de comandos dentro de OpenCode. |

## Copilot en el código y en el chat

**Usa** GitHub Copilot y CopilotChat con la cuenta autenticada. Para
explicar o revisar unas líneas, selecciónalas antes de abrir el chat.
**Prueba** Selecciona una función de prueba. Pide una explicación y revisa
que la respuesta trate esa función. Usa la orden de generar tests en una
copia para poder inspeccionar el resultado.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>cc` / `:CopilotChat` | Editor | Abre o alterna el panel de chat. |
| `<leader>ce` / `<leader>cr` | Normal / visual | Pide una explicación o una revisión del código. |
| `<leader>cf` / `<leader>co` | Normal / visual | Solicita una corrección o una optimización. |
| `<leader>ct` | Normal / visual | Pide sugerencias de pruebas para el código. |
| `<Tab>` | Insertar / Copilot | Acepta la sugerencia de Copilot si está visible. |

## Flutter con el teclado

**Usa** flutter-tools en un proyecto Flutter con SDK y dispositivo.
Abre un archivo Dart para que se registren los comandos del plugin.
**Prueba** Selecciona un dispositivo con Espacio f l s d. Inicia la app,
cambia un texto, guarda y comprueba el cambio con hot reload.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>fla` / `<leader>flq` | Normal | Inicia o detiene la app. |
| `<leader>flr` / `<leader>fls` | Normal | Hace hot reload o hot restart. |
| `<leader>fld` / `<leader>flp` | Normal | Abre DevTools o copia la URL del profiler. |
| `<leader>flsd` / `<leader>fle` | Normal | Escoge un dispositivo o arranca un emulador. |
| `<leader>flo` / `<leader>flc` | Normal | Alterna el esquema de widgets o limpia el registro de Flutter. |
| `<leader>fll` / `:LspRestartDart` | Editor | Reinicia el servidor Dart para el proyecto. |

## Depuración

**Usa** nvim-dap con el adaptador y programa de depuración del lenguaje.
El punto de interrupción se puede marcar antes de iniciar.
**Prueba** Marca un punto en un programa de prueba, arranca la sesión
y avanza una línea. Al terminar, cierra la sesión con Espacio d x.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `<leader>db` / `<leader>dB` | Normal | Alterna un breakpoint o crea uno con condición. |
| `<leader>dc` / `<leader>dl` | Normal | Inicia o continúa la sesión, o repite la última configuración. |
| `<leader>do` / `<leader>di` / `<leader>dO` | Normal | Avanza una línea, entra en una llamada o sale de la función. |
| `<leader>dr` / `<leader>du` | Normal | Abre la consola de depuración o alterna el panel DAP. |
| `<leader>dx` | Normal | Termina la sesión de depuración. |

## Arranque, sesiones y mantenimiento

**Usa** dashboard-nvim en la pantalla de inicio, Persistence para sesiones,
Lazy para plugins y Mason para herramientas de lenguaje.
**Prueba** Inicia Neovim sin argumentos. Prueba e para abrir el árbol.
Luego entra en un archivo y usa Espacio q s para recuperar una sesión
del directorio si ya existe.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `f` / `g` / `r` | Inicio | Abre el buscador de archivos, de texto o de archivos recientes. |
| `e` / `a` | Inicio | Abre el árbol de archivos o el agente OpenCode. |
| `m` / `l` / `q` | Inicio | Abre Mason, abre Lazy o sale de Neovim. |
| `<leader>qs` / `<leader>ql` | Normal | Restaura la sesión del proyecto o la última sesión guardada. |
| `<leader>qd` | Normal | Desactiva el guardado de la sesión actual. |
| `:Lazy` / `:Mason` | Línea de comandos | Lista plugins o permite revisar y gestionar herramientas externas. |
| `:Lazy restore` / `:TSUpdate` | Línea de comandos | Restaura plugins según el lockfile o actualiza parsers instalados. |
| `:checkhealth` / `:MasonLog` | Línea de comandos | Revisa el entorno o consulta problemas de instalación de Mason. |
| `:verbose nmap` / `:verbose xmap` | Línea de comandos | Añade un atajo al final para ver su definición en modo Normal o Visual. |

## Documentación, soporte y vistas auxiliares

**Usa** los comandos auxiliares desde la línea de comandos. Para previsualizar
OpenAPI, abre un archivo YAML o JSON válido y ten disponible swagger-ui-watcher.
**Prueba** Abre un Markdown con Espacio t m o una definición OpenAPI con
SwaggerPreview. Comprueba la vista generada antes de volver al editor.

| Teclas | Modo | Qué hace |
| --- | --- | --- |
| `:SwaggerPreview` | Línea de comandos | Abre una vista de la especificación OpenAPI. |
| `:SwaggerPreviewStop` / `:SwaggerPreviewToggle` | Línea de comandos | Detiene o alterna la previsualización OpenAPI. |
| `:Telescope colorscheme` | Línea de comandos | Permite explorar los temas instalados. |
| `:TSInstall java` | Línea de comandos | Instala explícitamente el parser de Java si faltara. |
| `:checkhealth which-key` | Línea de comandos | Revisa la configuración y posibles solapamientos del menú de teclas. |
| `:map` / `:tmap` | Línea de comandos | Lista los mapas generales o los de modo Terminal. |

## Componentes instalados

**Usa** este índice para ubicar los componentes incluidos en el lockfile.
Las fichas anteriores cubren los atajos del editor y de sus paneles.
**Prueba** Abre Lazy para ver qué plugins están cargados. Activa un
flujo de la guía, como Telescope o Oil, y vuelve a mirar su estado.

| Plugins | Función |
| --- | --- |
| `lazy.nvim` | Carga plugins bajo demanda y fija sus revisiones. |
| `which-key.nvim` / `dashboard-nvim` | Muestran el menú de teclas y la pantalla de inicio, respectivamente. |
| `telescope.nvim` / `telescope-fzf-native.nvim` / `telescope-ui-select.nvim` | Telescope busca y navega. FZF acelera el filtrado. UI Select conecta los selectores de Neovim. |
| `neo-tree.nvim` / `oil.nvim` / `project.nvim` | Árbol lateral, edición de directorios y detección e historial de proyectos. |
| `harpoon` / `bufferline.nvim` / `persistence.nvim` | Marcadores, barra de búferes y recuperación de sesiones. |
| `winshift.nvim` / `nvim-ufo` / `zen-mode.nvim` / `twilight.nvim` | Mover ventanas, plegar código, centrar el editor y atenuar el código alrededor. |
| `Comment.nvim` / `vim-surround` / `nvim-autopairs` / `undotree` | Comentarios, delimitadores, cierre automático de pares e historial de cambios. |
| `flash.nvim` / `tagbar` / `dropbar.nvim` | Saltos por etiquetas, panel de símbolos y ruta de navegación de código. |
| `nvim-treesitter` / `nvim-treesitter-context` / `nvim-treesitter-textobjects` | Parsers y resaltado, cabecera con contexto y objetos de texto semánticos. |
| `grug-far.nvim` / `todo-comments.nvim` / `trouble.nvim` | Buscar y reemplazar, ubicar TODOs y recorrer diagnósticos o referencias. |
| `vim-fugitive` / `vim-rhubarb` / `diffview.nvim` | Ejecutan acciones Git, crean enlaces remotos para GitHub y muestran diferencias e historial. |
| `gitsigns.nvim` / `git-conflict.nvim` / `neogit` | Muestran bloques Git, resuelven conflictos o proporcionan una interfaz Git en Neovim. |
| `nvim-lspconfig` / `schemastore.nvim` / `none-ls.nvim` / `fidget.nvim` | Configuran servidores, aportan esquemas, conectan herramientas externas y muestran progreso LSP. |
| `mason.nvim` / `mason-lspconfig.nvim` / `mason-tool-installer.nvim` | Instalan herramientas, vinculan paquetes con LSP y preparan formateadores. |
| `nvim-cmp` / `cmp-buffer` / `cmp-nvim-lsp` / `cmp_luasnip` | Autocompletado y fuentes de texto del búfer, del servidor y de snippets. |
| `LuaSnip` / `friendly-snippets` / `awesome-flutter-snippets` | Motor de fragmentos y colecciones de fragmentos generales y Flutter. |
| `copilot.vim` / `CopilotChat.nvim` | Sugerencias al escribir y panel de conversación de Copilot. |
| `toggleterm.nvim` / `code_runner.nvim` / `overseer.nvim` | Terminales, ejecución del archivo y tareas de proyecto. |
| `vim-test` / `vimux` | Ejecutan pruebas. Vimux envía la ejecución a tmux cuando está disponible. |
| `nvim-dap` / `nvim-dap-ui` / `nvim-dap-virtual-text` | Cliente del depurador, paneles de estado y valores mostrados en el código. |
| `flutter-tools.nvim` / `dart-vim-plugin` | Flujos Flutter, servidor Dart y soporte de edición para Dart. |
| `render-markdown.nvim` / `swagger-preview.nvim` | Renderizado de Markdown y vista de especificaciones OpenAPI. |
| `lualine.nvim` / `indent-blankline.nvim` / `SmoothCursor.nvim` | Barra de estado, guías de sangría y señal visual del cursor. |
| `vim-illuminate` / `nvim-highlight-colors` / `nvim-web-devicons` | Iluminan ocurrencias del símbolo, muestran muestras de color y aportan iconos. |
| `noice.nvim` / `nvim-notify` / `dressing.nvim` | Presentan mensajes y línea de comandos, notificaciones y cuadros de entrada. |
| `nui.nvim` / `plenary.nvim` / `nvim-nio` / `promise-async` | Bibliotecas de interfaz, utilidades y ejecución asíncrona usadas por otros plugins. |
| `catppuccin` / `dracula` / `gruvbox` / `molokai` | Temas de color disponibles para el editor. |
| `onedark` / `rose-pine` / `solarized` | Temas de color disponibles para el editor. |
