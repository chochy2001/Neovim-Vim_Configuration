# Neovim con el teclado

Referencia de la configuración de este repositorio. Cada ficha indica dónde
usar el atajo, cómo preparar el ejemplo y qué resultado esperar. Las pruebas que escriben o ejecutan
código usan un archivo de práctica o una copia de trabajo.

En las fichas, **Espacio** es la tecla líder. Pulsa las letras una tras otra.
Un signo + indica teclas simultáneas. Las mayúsculas cuentan. Teclea los
comandos que empiezan con dos puntos y confirma con Enter.

El orden empieza por moverte, editar, buscar y cambiar de archivo.
Después vienen la navegación por código,
los diagnósticos, Git y la IA. Las prácticas de Kotlin, Flutter y Lua
indican cuándo necesitas el LSP, Tree-sitter u otra herramienta.

## Orientación y modos

**Usa** Neovim y Which-key al abrir un archivo o un repositorio con `nvim .`.
Recuerda f de Find, b de Buffers (Open files en el menú), w de Windows
y a de AI Assistants. Los comandos nativos usan d de Delete, c de Change,
y de Yank (copiar) y p de Put (pegar).
**Prueba** Pulsa Espacio y espera el menú. Pulsa f para entrar en búsquedas.
Vuelve con Retroceso y cierra con Esc. Usa `:verbose nmap` y el atajo para
ver qué archivo configuró la acción.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>` | Normal / visual | Muestra los grupos de Which-key tras una pausa. | Abre un archivo. Pulsa Esc para volver a Normal, o deja activa una selección Visual. | Pulsa `Espacio` y espera a que aparezcan los grupos. Pulsa f para ver los atajos de búsqueda. |
| `:WhichKey` | Línea de comandos | Abre el menú de teclas. Añade un prefijo para entrar en su grupo. | En un búfer de código, vuelve a Normal. Pulsa dos puntos para abrir la línea de comandos. | Teclea `:WhichKey g` y pulsa Enter. Aparece el menú de las combinaciones que empiezan con g. |
| `<C-d>` / `<C-u>` | Which-key | Recorre el menú hacia abajo o hacia arriba. | En Normal, pulsa Espacio y espera a que abra Which-key. Usa una ventana baja para que el menú tenga más filas que espacio. | Pulsa `Ctrl+d` y ves las opciones que estaban abajo.<br>Pulsa `Ctrl+u` y vuelves a las opciones de arriba. |
| `i` / `a` / `o` | Normal | Empieza a escribir antes del cursor, después de él o en una línea nueva. | En un archivo de prueba, deja la línea hola y coloca el cursor sobre la h en Normal. Restablece la línea entre pruebas. | Pulsa `i`, escribe X y pulsa Esc. La línea queda Xhola.<br>Pulsa `a`, escribe X y pulsa Esc. La línea queda hXola.<br>Pulsa `o` y escribe mundo. Aparece una segunda línea debajo de hola. |
| `Esc` / `jj` | Insertar | Regresa a Normal. Esc evita esperar el segundo carácter si solo querías escribir j. | Pulsa i dentro de un archivo y escribe hola. El indicador debe mostrar Insertar. | Pulsa `Esc`. El indicador vuelve a Normal.<br>Pulsa i y escribe de nuevo. Pulsa `j j` seguidas. El indicador vuelve a Normal y las dos letras quedan fuera del texto. |
| `v` / `V` / `<C-v>` | Normal | Selecciona caracteres, líneas enteras o columnas. | En Normal, coloca el cursor en la primera letra de hola. Para las selecciones por líneas y columnas agrega una segunda línea como mundo. | Pulsa `v` l l. Quedan seleccionadas h, o y l.<br>Pulsa `V` j. Quedan seleccionadas las dos líneas completas.<br>Pulsa `Ctrl+v`, luego j l. Quedan seleccionadas las dos primeras columnas de ambas líneas. |
| `h` / `j` / `k` / `l` | Normal | Mueve el cursor a izquierda, abajo, arriba o derecha. | En Normal, abre tres líneas de texto. Empieza sobre el segundo carácter de la línea central. Prueba cada tecla desde allí. | Pulsa `h`. El cursor va al primer carácter.<br>Pulsa `j`. Bajas una línea.<br>Pulsa `k`. Subes una línea.<br>Pulsa `l`. El cursor va al tercer carácter. |
| `w` / `e` / `b` | Normal | Avanza al inicio o final de una palabra, o retrocede a un inicio. | En Normal, escribe val porcentaje = 25. Pon el cursor en la v de val. | Pulsa `w`. El cursor cae sobre la p de porcentaje.<br>Desde la p, pulsa `e`. El cursor va a la última e de porcentaje.<br>Desde esa e, pulsa `b`. Regresas a la p. |
| `0` / `^` / `$` | Normal | Va al inicio, al primer carácter visible tras la sangría o al final de la línea. | Escribe cuatro espacios seguidos de val porcentaje = 25. En Normal, ponte sobre porcentaje. | Pulsa `0`. El cursor cae en el primer espacio.<br>Pulsa `^`. El cursor va a la v de val.<br>Pulsa `$`. El cursor queda sobre el 5. |
| `<C-d>` / `<C-u>` | Normal | Baja o sube media pantalla. | Abre un archivo con más de dos pantallas de texto. En Normal, sitúate aproximadamente a mitad del archivo. | Pulsa `Ctrl+d`. La vista avanza media pantalla.<br>Pulsa `Ctrl+u`. La vista retrocede media pantalla. |
| `gg` / `G` | Normal | Salta al principio o al final del archivo. | En Normal, sitúa el cursor entre el principio y el final de un archivo de varias líneas. | Pulsa `gg`. El cursor salta a la primera línea.<br>Pulsa `G`. El cursor salta a la última línea. |
| `:w` / `:q` / `:qa` | Línea de comandos | Guarda, cierra la ventana actual o sale de Neovim si están guardados los cambios. | Abre un archivo temporal con nombre. Escribe una línea y pulsa Esc. Los comandos se escriben en la línea de comandos y se confirman con Enter. | Teclea `:w`. La línea queda guardada en el archivo.<br>Con dos ventanas y el archivo guardado, teclea `:q`. Se cierra la ventana actual.<br>Guarda los búferes que tengan cambios y teclea `:qa`. Termina la sesión de Neovim. |
| `<leader>xm` / `:Noice dismiss` | Editor | Oculta las notificaciones y el panel de un error largo. | Si estás escribiendo en Telescope, pulsa Esc dos veces para volver al archivo. Quédate en Normal. En una sesión de prueba puedes ejecutar :echoerr "Prueba de mensajes". | Pulsa `Espacio x m`. Desaparece el aviso visible.<br>Con otro aviso visible, ejecuta `:Noice dismiss`. Se oculta y puedes continuar en el editor. |

## Edición y búsqueda dentro del archivo

**Usa** las acciones nativas y vim-surround en un archivo de práctica.
**Prueba** Escribe dos líneas con la misma palabra. Busca con /, recorre
con n y N, y limpia el resaltado con Espacio dos veces. Envuelve una palabra
con `ysiw)` y elimina los paréntesis con `ds)`.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `d` / `c` / `y` | Normal | Espera un movimiento para borrar, cambiar o copiar. Prueba dw, ciw y yy. | En Normal, usa una línea de prueba como hola mundo. Pon el cursor en la h y restaura el texto entre ejemplos. | Pulsa `dw`. Se borra hola y queda mundo.<br>Pulsa `ciw`, escribe adiós y pulsa Esc. Queda adiós mundo.<br>Pulsa `yy`. La línea entra en el registro y p la duplica debajo. |
| `x` / `dd` / `yy` | Normal | Borra un carácter, corta una línea completa o copia esa línea. | Escribe dos líneas de práctica como val porcentaje = 25 y println(porcentaje). Vuelve a Normal y restaura el ejemplo antes de cada acción. | Sobre el 5, pulsa `x`. El número queda 2.<br>En la primera línea, pulsa `dd`. Queda solo println(porcentaje).<br>En la primera línea, pulsa `yy` y luego p. La declaración se duplica debajo. |
| `p` / `P` | Normal | Pega después o antes del cursor. | En Normal, pon el cursor en b de abc. Pulsa yl para copiar ese carácter. Restablece abc entre intentos. | Pulsa `p` sobre b. Queda abbc con la copia después del cursor.<br>Pulsa `P` sobre c. Se inserta la b antes de c y queda abbc. |
| `u` / `<C-r>` / `.` | Normal | Deshace, rehace o repite el último cambio. | En Normal, escribe abc en un archivo de práctica y borra la a con x. | Pulsa `u`. Regresa abc.<br>Después de deshacer con u, pulsa `Ctrl+r`. Vuelve a quedar bc.<br>Después de borrar la a con x, pulsa `punto` sobre la b. Queda c. |
| `I` / `A` / `O` | Normal | Empieza a escribir tras la sangría, al final de la línea o en una línea nueva encima. | Abre una copia de prueba. Pon el cursor en medio de una línea con sangría que diga val porcentaje = 25. Restaura el texto entre pruebas. | Pulsa `I`, escribe // y pulsa Esc. Queda //val después de la sangría.<br>Pulsa `A`, escribe 0 y pulsa Esc. El número queda 250.<br>Pulsa `O`, escribe // Avance y pulsa Esc. El comentario queda encima. |
| `gcc` | Normal | Comenta una línea. Repite el atajo para descomentarla. | Abre un archivo Kotlin con la línea val a = 1. Pon el cursor sobre val y pulsa Esc. | Pulsa `gcc`. Aparece // al principio de la línea. |
| `gc` | Visual | Comenta las líneas seleccionadas. | Escribe val a = 1 y val b = 2 en dos líneas. En la primera, pulsa V y j para seleccionar ambas. | Pulsa `gc`. Las dos líneas quedan comentadas. |
| `/` / `?` | Normal | Busca hacia delante o hacia atrás dentro del archivo. | En Normal, escribe varias líneas que contengan la palabra mesa. Elige una posición entre dos coincidencias. | Teclea `/mesa` y pulsa Enter. Vas a la siguiente coincidencia hacia abajo.<br>Teclea `?mesa` y pulsa Enter. Vas a la coincidencia anterior hacia arriba. |
| `n` / `N` | Normal | Repite la búsqueda en el mismo sentido o en el contrario y centra la vista. | En Normal, busca con /mesa y Enter en un archivo con tres coincidencias. Deja una coincidencia bajo el cursor. | Pulsa `n`. Salta a la coincidencia en el sentido de la búsqueda.<br>Pulsa `N`. Salta en el sentido contrario. |
| `<leader><leader>` | Normal | Quita el resaltado de la búsqueda. | Haz /mesa y Enter en un archivo que la contenga. Quédate en Normal con las coincidencias coloreadas. | Pulsa `Espacio Espacio`. El color desaparece. Puedes pulsar n para recuperar la búsqueda. |
| `*` / `#` | Normal | Busca la palabra completa bajo el cursor hacia delante o hacia atrás. | En Normal, coloca el cursor sobre mesa en un archivo con mesa, mesas y otra mesa en distintas líneas. | Pulsa `*`. Salta hacia delante a otra mesa como palabra completa.<br>Pulsa `#`. Salta hacia atrás a otra mesa como palabra completa. |
| `g*` / `g#` | Normal | Busca el texto bajo el cursor aunque forme parte de otra palabra. | En Normal, coloca el cursor sobre mesa. Incluye mesas como coincidencia más cercana en cada dirección. | Pulsa `g*`. Puede saltar hacia delante a mesa dentro de mesas.<br>Pulsa `g#`. Puede saltar hacia atrás a mesa dentro de mesas. |
| `f` / `F` / `t` / `T` | Normal | Busca un carácter en la línea. f y F llegan al carácter. t y T se quedan junto a él. | Usa la línea val total = 25 en Normal. Para avanzar, empieza en la v. Para retroceder, empieza en el 5. | Pulsa `f=` desde la v. El cursor llega al igual.<br>Pulsa `F=` desde el 5. El cursor llega al igual anterior.<br>Pulsa `t=` desde la v. Quedas en el espacio anterior al igual.<br>Pulsa `T=` desde el 5. Quedas en el espacio posterior al igual. |
| `<A-j>` / `<A-k>` | Normal / visual | Mueve la línea o selección hacia abajo o hacia arriba. | Usa cuatro líneas A, B, C y D. En Normal, pon el cursor en B. En Visual, puedes seleccionar B y C con V j. | Pulsa `Alt+j` sobre B. B queda debajo de C. Con la selección, B y C bajan juntas.<br>Pulsa `Alt+k` en el estado inicial. B queda arriba de A. La selección también puede subir como bloque. |
| `>` / `<` | Visual | Aumenta o reduce la sangría y conserva la selección. | En un archivo de prueba, usa V sobre una línea con texto para seleccionar la línea completa. | Pulsa `>`. La línea gana un nivel de sangría y sigue seleccionada.<br>Pulsa `<` después de indentar. Quita ese nivel y conserva la selección. |
| `<leader>u` / `<leader>U` | Visual | Convierte la selección a minúsculas o a mayúsculas. | En un archivo de prueba, pon el cursor al inicio de HoLa y pulsa viw para seleccionar la palabra. | Pulsa `Espacio u`. Queda hola.<br>Selecciona HoLa y pulsa `Espacio U`. Queda HOLA. |
| `gbc` / `gb` | Normal para gbc / visual para gb | Alterna un comentario de bloque mediante los delimitadores del lenguaje. | En un archivo Kotlin, escribe val a = 1. Deja el cursor en esa línea o selecciona con V para el segundo ejemplo. | En Normal, pulsa `gbc`. El código queda entre /* y */.<br>Con la línea seleccionada en Visual, pulsa `gb`. La selección se comenta como bloque. |
| `gcO` / `gco` / `gcA` | Normal | Abre un comentario encima, debajo o al final de la línea. | En Normal, coloca el cursor en val a = 1 dentro de un archivo Kotlin de prueba. Vuelve al texto inicial para cada ejemplo. | Pulsa `gcO`, escribe Avance y pulsa Esc. Aparece // Avance encima.<br>Pulsa `gco` y escribe Avance. Aparece un comentario debajo.<br>Pulsa `gcA` y escribe Avance. El comentario queda al final de la declaración. |
| `ys` / `ds` / `cs` | Normal | Añade, elimina o cambia delimitadores con vim-surround. Completa el operador con su objeto. | Usa Normal en un archivo de prueba. Para añadir, pon el cursor en cualquier letra de hola. Para quitar o cambiar, ponlo dentro de (hola). | Pulsa `ysiw)` sobre hola. Queda (hola). iw es la palabra bajo el cursor.<br>Pulsa `ds)` dentro de (hola). Queda hola.<br>Pulsa `cs)]` dentro de (hola). Queda [hola]. |
| `S` | Visual | Rodea la selección con el delimitador que elijas. | Coloca el cursor en la h de hola y pulsa viw. Debe verse la palabra seleccionada en Visual. | Pulsa `S)` en Visual. Queda (hola). |

## Buscar archivos, texto y símbolos

**Usa** Telescope. `Espacio f f` muestra Find project files.
`Espacio f g` muestra Search project text. Si recuerdas la acción y
olvidas las teclas, búscala por su nombre en inglés con `Espacio f k`.
**Prueba** Guarda este archivo como PracticaBusqueda.kt en un repositorio
desechable con ripgrep disponible. En Normal, pon el cursor en la p de
`porcentaje` y pulsa `Espacio f w`. Deben aparecer dos filas.

```kotlin
fun mostrarAvance() {
    val porcentaje = 25
    val porcentajeTotal = 100
    println(porcentaje)
    println("Porcentaje")
}
```

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>ff` / `<leader>.` | Normal | Busca archivos por nombre desde la raíz del repositorio. Son dos atajos para el mismo selector. | Abre un archivo en src/ de un repo con README.md en la raíz. Vuelve a Normal. | Pulsa `Espacio f f`, escribe README y pulsa Enter sobre el resultado. Se abre README.md.<br>Pulsa `Espacio .` (punto) y elige README.md. Se abre el mismo selector de archivos. |
| `<leader>fg` | Normal | Busca texto en los archivos del proyecto mientras escribes. | Abre un proyecto con ripgrep instalado. Para probar, guarda una línea que contenga pruebaNeon en un archivo. | En Normal, pulsa `Espacio f g` y teclea pruebaNeon. Enter abre la línea encontrada. |
| `<leader>fw` / `:ProjectGrepWord` | Editor | Busca la palabra completa bajo el cursor desde la raíz del repositorio. Distingue mayúsculas. | Guarda PracticaBusqueda.kt y pon el cursor en la p de porcentaje en la segunda línea. Usa Normal con ripgrep disponible. | Pulsa `Espacio f w`. Verás la declaración y println(porcentaje). El nombre porcentajeTotal y el texto Porcentaje quedan fuera de la búsqueda.<br>Desde esa misma p, ejecuta `:ProjectGrepWord`. Aparecen las mismas dos filas. |
| `<C-n>` / `<C-p>` | Telescope | Baja o sube en los resultados mientras escribes. | Usa Espacio f w sobre porcentaje y deja el foco en el selector con sus dos filas. | Pulsa `Ctrl+n`. La selección baja una fila.<br>Pulsa `Ctrl+p`. La selección vuelve a la fila anterior. |
| `Enter` / `<C-c>` | Telescope | Abre el resultado seleccionado o cancela el selector. | Abre Telescope con Espacio f f y deja el foco en el campo de búsqueda. Selecciona README.md. | Pulsa `Enter`. Abres README.md en el editor.<br>Abre otra vez el selector y pulsa `Ctrl+c`. El selector se cierra y conservas el archivo abierto. |
| `<leader>fs` / `:DocumentSymbols` | Editor | Filtra clases, métodos y funciones del archivo actual. | Abre PracticaBusqueda.kt dentro de un proyecto Kotlin con kotlin_lsp adjunto. En Normal, pon el cursor al final del archivo. | Pulsa `Espacio f s`, escribe mostrarAvance y pulsa Enter sobre la función. Vas a su declaración en la primera línea.<br>Ejecuta `:DocumentSymbols` en ese archivo. Se abre el mismo selector. |
| `<leader>fo` / `<leader>fb` | Normal | Lista archivos recientes o búferes abiertos. | Primero visita README.md y vuelve a abrir otro archivo. Mantén dos búferes. Usa Normal. | Pulsa `Espacio f o` y busca README.md. Aparece en la lista de recientes.<br>Pulsa `Espacio f b` con los dos archivos abiertos. Elige uno para traer su búfer a la vista. |
| `<leader>fh` / `<leader>fc` / `<leader>fk` | Normal | Busca temas de ayuda, comandos Ex o atajos por su nombre en inglés. | Enfoca un archivo en Normal. Teclea lo que recuerdas al abrir Telescope. | Pulsa `Espacio f h` y busca motion. Enter abre la ayuda.<br>Pulsa `Espacio f c` y busca LspStatus. Enter selecciona el comando.<br>Pulsa `Espacio f k` y busca Search project text. Enter muestra la tecla y el modo. |
| `:FindShortcuts` | Línea de comandos | Abre el buscador de atajos por nombre de acción. | Desde el editor en Normal, abre la línea de comandos con dos puntos. | Ejecuta `:FindShortcuts`, escribe Next diagnostic y selecciona la fila. Aparece Espacio x n y su modo. |
| `<leader>fp` | Normal | Cambia a un proyecto reciente registrado por project.nvim. | Abre archivos en dos repos distintos para que project.nvim los registre. Vuelve a Normal. | Pulsa `Espacio f p`, escribe el nombre del otro repo y pulsa Enter. Telescope pasa a sus archivos. |
| `<leader>ps` | Normal | Busca declaraciones del workspace. Si el cliente no ofrece esa consulta, abre la búsqueda de texto literal del proyecto. | Abre un archivo de un proyecto indexado por su LSP y quédate en Normal. Usa un nombre de clase o función. | Pulsa `Espacio p s` y escribe mostrarAvance. Si el LSP lista la declaración, elígela con Enter. Si estás en el selector de texto, Enter abre la coincidencia seleccionada. |
| `Enter` / `<C-g>` | Símbolos del proyecto | Abre el símbolo seleccionado o pasa a buscar la consulta como texto literal. | Abre Espacio p s desde un archivo con LSP que admita símbolos del workspace. Escribe porcentaje y deja el foco en el selector. Necesitas ripgrep para buscar texto. | Si la lista está vacía, pulsa `Enter` y aparecen coincidencias de texto. Con un símbolo seleccionado, Enter abre su declaración.<br>Pulsa `Ctrl+g` y se abre la búsqueda de texto con porcentaje ya escrito. |
| `<C-q>` | Telescope | Envía resultados a quickfix para revisarlos después. | En Telescope, busca un texto con varios resultados. Mantén el foco en el selector. | Pulsa `Ctrl+q`. Los resultados pasan a quickfix. Abre un resultado desde esa lista para revisar el archivo. |
| `<leader>sr` / `:GrugFar` | Normal / visual | Abre el reemplazo por proyecto. Examina el resultado antes de aplicar cambios. | Trabaja en un repo desechable con una palabra antigua en un archivo. Guarda el archivo. Vuelve a Normal o selecciona antigua con v i w. | Pulsa `Espacio s r`. Escribe antigua en búsqueda y nueva en reemplazo. Revisa las coincidencias antes de aplicar.<br>Ejecuta `:GrugFar`. Introduce los mismos valores para ver la vista previa por proyecto. |

## Marcadores, búferes y ventanas

**Usa** Bufferline para ver los archivos abiertos arriba y Harpoon para
marcar los frecuentes. Una pestaña de Vim guarda una disposición de ventanas.
Desde Neo-tree, `t` abre una pestaña de Vim. Cámbiala con `gt` o `gT`.
**Prueba** Abre dos archivos con `Espacio f f`. Ambos aparecen arriba.
Pulsa `Shift+H` en Normal para regresar al archivo anterior o
`Shift+L` para avanzar. Usa `Ctrl+q` para cerrar el archivo activo.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<S-l>` / `<S-h>` | Normal | Alterna rápido al siguiente búfer o al anterior. | Abre al menos dos búferes de archivo y deja el foco en el editor en Normal. | Pulsa `Shift+L`. Pasas al búfer siguiente.<br>Pulsa `Shift+H`. Pasas al búfer anterior. |
| `<leader>bn` / `<leader>bp` | Normal | Pasa al búfer siguiente o anterior. | Abre dos archivos y comprueba que los dos aparecen en Bufferline. Enfoca uno en Normal. | Pulsa `Espacio b n`. El foco pasa al búfer siguiente en la barra.<br>Pulsa `Espacio b p`. Regresas al búfer anterior. |
| `<leader>bd` / `<C-q>` | Normal | Cierra el búfer sin forzar el descarte de cambios. | Abre dos archivos de prueba y guarda el que quieras cerrar. Deja el foco en ese archivo, en Normal. | Pulsa `Espacio b d`. El archivo activo se cierra como búfer.<br>En el archivo guardado, pulsa `Ctrl+q`. Se cierra el búfer. Prueba con cambios sin guardar para confirmar que se protegen. |
| `gt` / `gT` | Normal | Cambia a la disposición de ventanas siguiente o anterior. | Abre dos pestañas de Vim. Desde Neo-tree, pulsa t sobre otro archivo y vuelve a Normal en el editor. | Con la primera pestaña activa, pulsa `gt`. Vas a la segunda.<br>Desde la segunda, pulsa `gT`. Vuelves a la primera. |
| `<leader>ma` / `<leader>mh` | Normal | Añade el archivo a Harpoon o abre el menú de marcadores. | Abre un archivo que quieras tener a mano, como src/Calculadora.kt. Quédate en Normal con el foco en él. | Pulsa `Espacio m a`. El archivo se añade a la lista de Harpoon.<br>Pulsa `Espacio m h`. Aparece el menú con src/Calculadora.kt. |
| `<leader>1` / `<leader>2` / `<leader>3` | Normal | Abre el marcador asignado a ese número. | En un proyecto sin marcadores previos, abre nueve archivos de prueba numerados de 1.txt a 9.txt y añádelos en ese orden con Espacio m a. Comprueba el orden en el menú de Harpoon. Vuelve al editor en Normal. | Pulsa `Espacio 1`. Abres el marcador 1, por ejemplo 1.txt.<br>Pulsa `Espacio 2`. Abres el marcador 2.<br>Pulsa `Espacio 3`. Abres el marcador 3. |
| `<leader>4` / `<leader>5` / `<leader>6` | Normal | Abre el marcador asignado a ese número. | En un proyecto sin marcadores previos, abre nueve archivos de prueba numerados de 1.txt a 9.txt y añádelos en ese orden con Espacio m a. Comprueba el orden en el menú de Harpoon. Vuelve al editor en Normal. | Pulsa `Espacio 4`. Abres el marcador 4.<br>Pulsa `Espacio 5`. Abres el marcador 5.<br>Pulsa `Espacio 6`. Abres el marcador 6. |
| `<leader>7` / `<leader>8` / `<leader>9` | Normal | Abre el marcador asignado a ese número. | En un proyecto sin marcadores previos, abre nueve archivos de prueba numerados de 1.txt a 9.txt y añádelos en ese orden con Espacio m a. Comprueba el orden en el menú de Harpoon. Vuelve al editor en Normal. | Pulsa `Espacio 7`. Abres el marcador 7.<br>Pulsa `Espacio 8`. Abres el marcador 8.<br>Pulsa `Espacio 9`. Abres el marcador 9. |
| `<leader>mp` / `<leader>mn` | Normal | Pasa al marcador anterior o al siguiente. | Añade tres archivos al menú de Harpoon. Pulsa Espacio 2 para abrir el segundo y deja el foco en ese archivo en Normal. | Pulsa `Espacio m p`. Pasas al primer marcador.<br>Desde el segundo marcador, pulsa `Espacio m n`. Pasas al tercero. |
| `<leader>bl` / `<leader>bh` | Normal | Cierra búferes a la derecha o a la izquierda. | Abre tres archivos de prueba guardados. Selecciona el que está en medio de la barra de búferes. | Pulsa `Espacio b l`. Se cierra el búfer de la derecha.<br>Restablece los tres y pulsa `Espacio b h` en el central. Se cierra el de la izquierda. |
| `<leader>bP` / `<leader>bt` | Normal | Elige un búfer por letra o alterna su fijación. | Abre dos archivos y deja uno enfocado en Normal. Ambos deben verse en la barra de búferes. | Pulsa `Espacio b P` y elige la letra que aparece sobre el otro archivo. Cambias a ese búfer.<br>Pulsa `Espacio b t` en el archivo activo. Se fija o desfija su posición en la barra. |
| `<leader>to` | Normal | Cierra los otros archivos guardados. Conserva el actual y los cambios pendientes. | Abre tres archivos de prueba. Deja uno con cambios sin guardar y enfoca otro en Normal. | Pulsa `Espacio t o`. Se cierra el tercer archivo. El actual y el archivo con cambios siguen abiertos. |

## Explorar carpetas

**Usa** Neo-tree para el árbol del proyecto y Oil para ver un directorio
como un búfer editable.
**Prueba** Abre Neo-tree y revela el archivo activo con Espacio f r.
Prueba Oil en una carpeta temporal. Cambia el nombre de un archivo
en el listado y revisa la operación que propone al guardar.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>pv` / `:Neotree` | Editor | Alterna el árbol desde el editor o abre el comando de Neo-tree. | Abre un archivo en un repo, en Normal, y deja libre el costado izquierdo del editor. | Pulsa `Espacio p v`. Aparece el árbol de archivos. Repite desde el editor para ocultarlo.<br>Ejecuta `:Neotree`. Aparece la vista de Neo-tree. |
| `<leader>pe` / `<leader>pf` / `<leader>wt` | Normal | Abre y enfoca el árbol, con las variantes de exploración del proyecto. | Deja abierto un archivo de un repo y el foco en el editor. Prueba cada atajo en Normal. | Pulsa `Espacio p e`. El foco pasa al árbol.<br>Vuelve al editor y pulsa `Espacio p f`. Se enfoca la estructura del proyecto.<br>Con el árbol cerrado, pulsa `Espacio w t`. El árbol se abre y recibe el foco. |
| `<leader>fr` | Normal | Revela el archivo actual en la estructura. | Abre un archivo que esté varios niveles abajo, como app/src/main/Calculadora.kt. Vuelve a Normal en el editor. | Pulsa `Espacio f r`. Se expanden las carpetas necesarias y queda seleccionado Calculadora.kt en el árbol. |
| `<leader>bf` | Normal | Muestra la vista flotante de búferes de Neo-tree. | Abre dos archivos y deja el foco en uno de ellos, en Normal. | Pulsa `Espacio b f`. Aparece una lista flotante con los dos búferes. Elige uno con Enter. |
| `<leader>we` | Neo-tree | Vuelve al editor desde el árbol. | Abre el árbol con Espacio p e y deja el foco en una fila del árbol. Debe haber una ventana de código a la derecha. | Pulsa `Espacio w e`. El cursor vuelve a la ventana de código. |
| `j` / `k` / `Enter` / `l` | Neo-tree | Recorre nodos y abre el archivo o directorio seleccionado. | Enfoca Neo-tree. Deja el cursor sobre una fila que tenga vecinas arriba y abajo. | Pulsa `j`. Bajas una fila del árbol.<br>Pulsa `k`. Subes una fila.<br>Coloca el cursor sobre README.md y pulsa `Enter`. Abres el archivo.<br>Desde el árbol, pon el cursor en una carpeta plegada y pulsa `l`. La carpeta se abre. |
| `?` | Neo-tree | Lista los atajos disponibles dentro del panel. | Abre y enfoca Neo-tree. Deja el cursor en cualquier fila de la lista de archivos. | Pulsa `?`. Se abre la ayuda con las teclas activas dentro del árbol. |
| `<leader>-` / `<leader>oe` | Normal | Alterna la ventana flotante de Oil en la carpeta del archivo. | En Normal, abre src/Calculadora.kt desde el editor y pon el foco en ese archivo. | Pulsa `Espacio -` (guion). Oil aparece flotando con el contenido de src.<br>Cierra el flotante y pulsa `Espacio o e`. Se abre el mismo directorio en Oil. |
| `:Oil` | Línea de comandos | Abre la carpeta del archivo en una ventana normal. | Abre src/Calculadora.kt y vuelve a Normal. Teclea el comando desde el editor. | Ejecuta `:Oil`. La ventana normal pasa a mostrar el listado de src. |
| `Enter` / `-` / `g?` | Oil | Abre la entrada, sube al directorio padre o muestra la ayuda de Oil. | Abre Oil y deja el foco en su listado. Para el primer ejemplo apunta a un archivo. Para subir, empieza en una subcarpeta. | Pulsa `Enter` sobre Calculadora.kt. Se abre ese archivo.<br>Desde la carpeta src, pulsa `guion`. El listado sube al directorio padre.<br>Pulsa `g?`. Oil muestra sus acciones y teclas. |
| `:w` | Oil | Guarda los cambios del listado como operaciones de archivos. Revisa la vista previa. | Abre Oil en una carpeta de prueba con un archivo notas.txt. Edita el nombre de la entrada a borrador.txt en el listado y pulsa Esc. | Ejecuta `:w`. Lee el cambio de nombre y confírmalo. La entrada queda como borrador.txt en el directorio. |

## Definiciones y edición semántica

**Usa** el LSP del lenguaje, Trouble, nvim-cmp y el formateo configurado.
Inicia con un archivo real de un proyecto que tenga su SDK.
**Prueba** Coloca el cursor sobre una llamada, pulsa gd y confirma que
llegas a la declaración. Si aparece una lista, elige con Enter. Pulsa
Ctrl+o para volver. Kotlin, Swift y Java pueden necesitar indexación.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `gd` | Normal | Salta a la definición. Puede listar varias ubicaciones o buscar texto si falta una respuesta. | Abre código de un proyecto indexado por su LSP. En Normal, pon el cursor sobre el nombre de una función en una llamada. | Posa el cursor sobre suma en suma(2, 3) y pulsa `gd`. Si salen varios destinos, elige uno con Enter. |
| `<C-o>` | Normal | Regresa a una posición anterior de la lista de saltos. | Haz un salto de verdad, por ejemplo gd desde una llamada a la definición. Quédate en Normal en el destino. | Pulsa `Ctrl+o`. Vuelves a la posición de la llamada. |
| `<C-i>` | Normal | Avanza en la lista de saltos. | Primero salta a una definición con gd y vuelve con Ctrl+o. Debe existir una posición posterior en la lista de saltos. | Pulsa `Ctrl+i`. Vuelves a la definición. |
| `gi` / `go` | Normal / LSP | Busca la implementación o la definición del tipo bajo el cursor. | Abre código tipado con un servidor LSP que admita la consulta. Usa Normal y apunta al identificador en cuestión. | Pulsa `gi` sobre un método de interfaz. El servidor abre o enumera sus implementaciones.<br>Pulsa `go` sobre una variable de tipo MiClase. El servidor busca la declaración de MiClase. |
| `gR` | Normal / LSP | Abre las referencias en Trouble. | En un archivo de un proyecto indexado, pon el cursor sobre una función que se use en otros lugares. Quédate en Normal. | Pulsa `gR` sobre sumar. Trouble abre la lista de referencias que entrega el servidor. Selecciona una para ver su uso. |
| `K` / `gs` | Normal / LSP | Muestra documentación del símbolo o la firma y parámetros de la llamada. | En un archivo con LSP, vuelve a Normal. Para documentación apunta al nombre. Para la firma, sitúate dentro de los paréntesis de una llamada. | Pulsa `K` sobre sumar. Se abre la documentación que tiene el servidor.<br>Dentro de sumar(2, 3), pulsa `gs`. Aparecen la firma y los parámetros si el servidor los admite. |
| `<leader>rn` | Normal / LSP | Renombra el símbolo usando el servidor. | En un proyecto de prueba, espera a que se adjunte el LSP. En Normal, pon el cursor sobre un identificador definido en el proyecto. | En una llamada a sumar, pulsa `Espacio r n`, escribe sumarTotal y confirma. El servidor modifica la declaración y las referencias que reconoce. |
| `<leader>ca` | Normal / visual / LSP | Enumera acciones de código para la posición o selección. | Abre código con LSP y coloca el cursor sobre un diagnóstico con solución, o selecciona en Visual la región que quieras refactorizar. | Pulsa `Espacio c a` sobre el diagnóstico. Si el servidor ofrece una corrección, selecciónala para previsualizar o aplicar la acción. |
| `<leader>fm` / `:CheckFormatters` | Editor | Formatea con una fuente aplicable o consulta los formateadores disponibles. | Abre el archivo que quieres formatear y usa Normal. Comprueba el formateador del búfer antes de editar. | Con un formateador disponible, pulsa `Espacio f m`. Revisa los cambios antes de guardar.<br>Ejecuta `:CheckFormatters`. Ves qué fuentes de formato están disponibles para ese búfer. |
| `<C-space>` | Insertar | Muestra el menú de autocompletado. | Abre un archivo con un LSP o con palabras ya escritas en el búfer. Pulsa i para entrar en Insertar. | Escribe pri y pulsa `Ctrl+Espacio`. Aparecen sugerencias como print si la fuente lo ofrece. |
| `<C-n>` / `<C-p>` / `<CR>` | Autocompletado | Elige la siguiente sugerencia, la anterior o confirma. | En Insertar abre el menú con Ctrl+Espacio. Escribe un prefijo que produzca al menos dos sugerencias. | Pulsa `Ctrl+n`. Bajas una entrada.<br>Pulsa `Ctrl+p`. Subes una entrada.<br>Con print seleccionado explícitamente, pulsa `Enter`. Se inserta la sugerencia elegida. |
| `<C-j>` / `<C-k>` | Insertar / selección | Expande un fragmento LuaSnip y avanza o retrocede entre sus campos. | Entra en Insertar con un fragmento LuaSnip que tenga campos editables, como una función completada a partir de un snippet. | Pulsa `Ctrl+j` desde el campo del nombre. Pasas al campo siguiente.<br>Desde el segundo campo, pulsa `Ctrl+k`. Vuelves al primero. |
| `<C-b>` / `<C-f>` / `<C-e>` | Autocompletado | Desplaza la descripción hacia arriba o abajo, o cierra el menú. | Abre la lista de autocompletado en Insertar y selecciona una sugerencia que muestre documentación larga. | Pulsa `Ctrl+b`. La documentación sube cuatro líneas.<br>Pulsa `Ctrl+f`. La documentación baja cuatro líneas.<br>Pulsa `Ctrl+e`. Se cierra el menú y conservas el texto que ya escribiste. |

## Diagnósticos y tareas pendientes

**Usa** Trouble, todo-comments y el diagnóstico de Neovim. Un proyecto válido
puede mostrar una lista vacía.
**Prueba** Abre un archivo con un error deliberado. Consulta Espacio x s
para comprobar el servidor. Abre Espacio x d y salta a la línea del error.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>xx` / `<leader>xw` | Normal | Alterna el panel de diagnósticos del workspace. | Abre un archivo con LSP. Para ver resultados, escribe a propósito un error de sintaxis en un archivo de práctica. | Pulsa `Espacio x x`. Aparece el panel de diagnósticos del proyecto.<br>Cierra el panel y pulsa `Espacio x w`. Abre la misma lista del workspace. |
| `<leader>xd` / `<leader>xX` | Normal | Filtra los diagnósticos al archivo actual. | Abre dos archivos con diagnósticos en el mismo proyecto. Enfoca uno de ellos en Normal. | Pulsa `Espacio x d`. El panel queda filtrado al archivo enfocado.<br>Con el mismo archivo, pulsa `Espacio x X`. Aparece el mismo filtro por búfer. |
| `<leader>xs` / `:LspStatus` | Editor | Muestra clientes del búfer y si anuncian soporte para definiciones. | Abre código en un proyecto con LSP y espera a que el servidor termine de adjuntarse. Vuelve a Normal. | Pulsa `Espacio x s`. La notificación lista los servidores de ese archivo.<br>Ejecuta `:LspStatus`. Ves la misma información del búfer. |
| `:LspStatus!` / `:checkhealth vim.lsp` | Línea de comandos | Revisa servidores de toda la sesión o el informe de salud del LSP. | Abre, por ejemplo, un Kotlin de Gradle y un JSON para iniciar sus LSP. Luego abre la línea de comandos de Neovim. | Ejecuta `:LspStatus!`. Aparecen los servidores activos de toda la sesión.<br>Ejecuta `:checkhealth vim.lsp`. Se abre un informe del estado de LSP. |
| `<leader>xl` / `<leader>xq` | Normal | Abre la lista de ubicaciones de la ventana o la lista quickfix. | Llena una lista con una búsqueda. Usa :lvim /mesa/ % para la lista local o :vimgrep /mesa/ % para quickfix, con un archivo guardado que contenga mesa. | Pulsa `Espacio x l` en la ventana que ejecutó :lvim. Aparecen sus ubicaciones.<br>Pulsa `Espacio x q` después de :vimgrep. Aparecen las coincidencias globales en quickfix. |
| `]q` / `[q` / `:cclose` | Editor / quickfix | Avanza o retrocede por quickfix y cierra su ventana. | Guarda un archivo de prueba con dos líneas que digan mesa. Ejecuta :vimgrep /mesa/ % y :copen. | Pulsa `]q` desde el editor tras entrar a la primera coincidencia. Vas a la segunda.<br>Pulsa `[q`. Vuelves a la primera.<br>Ejecuta `:cclose`. Se cierra la ventana de quickfix. |
| `:Noice history` / `q` | Mensajes de Noice | Abre el historial de mensajes o cierra el panel que tiene el foco. | Genera un aviso de prueba con :echoerr "Prueba de mensajes". Para cerrar un aviso largo mientras sigues en el editor, enfoca primero el panel inferior con Ctrl+w y luego j. | Ejecuta `:Noice history`. Puedes leer los mensajes anteriores.<br>Con el historial o panel enfocado, pulsa `q`. Regresas al editor. |
| `<leader>xt` | Normal | Lista comentarios TODO y similares en Trouble. | En un proyecto de prueba, escribe un comentario como // TODO: ordenar en un archivo Kotlin y guárdalo. | Pulsa `Espacio x t` en Normal. Aparece el comentario en la vista de TODOs. Elige la fila para saltar a él. |
| `<leader>xn` / `<leader>xp` | Normal | Va al siguiente diagnóstico o al anterior. | Abre un archivo de práctica con dos diagnósticos activos. Quédate en Normal en una línea entre ellos. | Pulsa `Espacio x n`. Vas al diagnóstico de abajo.<br>Desde la línea central, pulsa `Espacio x p`. Vas al diagnóstico de arriba. |
| `]t` / `[t` | Normal | Salta al TODO siguiente o al anterior. | Abre un archivo de prueba con dos comentarios TODO reconocibles. Sitúate entre ellos en Normal. | Pulsa `]t`. Saltas al TODO siguiente.<br>Desde entre los dos, pulsa `[t`. Saltas al TODO anterior. |

## Git y diferencias

**Usa** Fugitive, Diffview y LazyGit dentro de un repositorio Git. Fetch,
pull y push requieren un remoto. Haz las pruebas de escritura en una rama
o repositorio descartable.
**Prueba** Modifica una línea en un repositorio de práctica. Abre
Espacio g s s y confirma que aparece el archivo. Luego abre Diffview para
comparar las dos versiones.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>gss` | Normal | Abre el estado Git en Fugitive. | Abre un archivo en un repo Git. Modifica una línea y guárdala. Enfoca el editor en Normal. | Pulsa `Espacio g s s`. El estado Git muestra el archivo como modificado. |
| `<leader>gcc` | Normal | Abre el flujo de commit. Revisa qué está preparado antes de confirmar. | En un repo desechable, prepara un cambio con git add. Abre el archivo que cambiaste y vuelve a Normal. | Pulsa `Espacio g c c`. Se abre el flujo de commit. Revisa la lista preparada y el mensaje antes de guardar. |
| `<leader>gf` / `<leader>gl` / `<leader>gp` | Normal | Trae referencias, integra cambios remotos o publica commits. | Usa un repo de entrenamiento con remoto y permisos. Ten el árbol limpio para integrar y usa una rama de prueba para publicar. | Pulsa `Espacio g f`. Git actualiza las referencias remotas y deja tu rama en su commit.<br>Pulsa `Espacio g l` en una rama de práctica atrasada. Git intenta integrar los commits del remoto.<br>Con un commit local de prueba y el upstream configurado, pulsa `Espacio g p`. El commit aparece en la rama remota de prueba. |
| `<leader>gbb` / `<leader>gbl` | Normal | Abre el blame del archivo o muestra el autor de la línea en una ventana. | Abre un archivo Git que tenga commits. Guarda los cambios y coloca el cursor en una línea versionada, en Normal. | Pulsa `Espacio g b b`. Se abre blame para el archivo completo.<br>En una línea concreta, pulsa `Espacio g b l`. Aparece el commit o autor de esa línea. |
| `<leader>gbt` | Normal | Alterna la información de blame al final de la línea. | En un archivo Git, pon el cursor en una línea ya versionada y espera a que se adjunte Gitsigns. | Pulsa `Espacio g b t`. Aparece información del commit al final de la línea. Repite para apagarla. |
| `<leader>gbr` / `<leader>gbc` | Normal | Abre el enlace remoto del código o compara los cambios locales con HEAD~1. | Abre un archivo versionado. Para el enlace configura un origin compatible. Para la comparación necesitas al menos dos commits. | Pulsa `Espacio g b r` sobre una línea versionada. Se abre el enlace del código en el remoto.<br>Pulsa `Espacio g b c` con el repo abierto. Git muestra la comparación contra HEAD~1. |
| `<leader>ghh` / `<leader>ghd` | Normal | Muestra el historial corto o el gráfico con ramas. | Abre el editor en un repo Git que tenga varios commits. Vuelve a Normal. | Pulsa `Espacio g h h`. Aparece un historial resumido de commits.<br>Pulsa `Espacio g h d`. El historial muestra el gráfico y las referencias de ramas. |
| `<leader>gdd` | Normal | Abre una comparación Git en división. | Modifica y guarda una línea de un archivo versionado. Quédate con ese archivo enfocado en Normal. | Pulsa `Espacio g d d`. Se abre una división con las dos versiones y se resalta el cambio. |
| `<leader>gdo` / `:DiffviewOpen` | Editor | Abre Diffview para revisar los cambios del repositorio. | Entra en un repo Git con un cambio guardado. Pon el foco en el editor, en Normal. | Pulsa `Espacio g d o`. Diffview abre la lista de archivos modificados.<br>Ejecuta `:DiffviewOpen`. Aparece la misma vista de diferencias. |
| `<leader>gdq` / `<leader>gdf` | Normal | Cierra Diffview o alterna su lista de archivos. | Abre Diffview con Espacio g d o y deja el foco en una de sus ventanas. | Pulsa `Espacio g d q`. Se cierra la vista Diffview.<br>Abre Diffview otra vez y pulsa `Espacio g d f`. Se oculta o se muestra su lista de archivos. |
| `<leader>gdh` / `<leader>gdl` | Normal | Abre el historial del archivo o la comparación de cambios locales. | En un repo Git, abre un archivo con historial. Para cambios locales, modifica una línea y guárdala. | Pulsa `Espacio g d h`. Diffview lista los commits relevantes para ese archivo.<br>Pulsa `Espacio g d l`. Se abre la vista de diferencias locales. |
| `<leader>tg` | Normal | Abre LazyGit si el ejecutable está disponible. | Instala lazygit y abre Neovim dentro de un repo Git. Deja el foco en el editor en Normal. | Pulsa `Espacio t g`. Aparece la interfaz de LazyGit con el estado del repo. |

## Agentes de IA en el terminal

**Usa** el lanzador con un CLI instalado y autenticado. Desde un archivo, el
atajo de un agente pide una instrucción antes de abrir el panel. Al enviarla,
Neovim guarda los cambios pendientes y pasa el contexto al CLI. El lanzador solicita
modo YOLO, que puede ejecutar herramientas sin confirmar según la cuenta y el CLI.
**Prueba** Abre un archivo de prueba en una carpeta desechable. Pulsa Espacio
a s y pide que identifique el archivo y la línea. En el panel, pulsa jj para
volver a Normal, ocúltalo con Espacio a h y vuelve a abrirlo con la misma tecla.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>as` | Normal / visual | Elige agente y escribe una instrucción con el archivo o la selección. | Abre un archivo con nombre en una carpeta desechable. Ten un CLI instalado y autenticado. Puedes seleccionar código en Visual. | Pulsa `Espacio a s`, elige un agente y escribe Identifica el archivo y la línea. Al confirmar, el panel recibe esa instrucción con el contexto. |
| `<leader>aa` | Normal / visual | Elige OpenCode directamente. Desde un archivo o selección, pide la instrucción para enviar con el contexto. | Instala y autentica OpenCode. Abre un archivo de prueba con nombre o selecciona una línea de ese archivo. | Pulsa `Espacio a a` y escribe Explica la línea actual. Pulsa Enter. Se abre OpenCode con el archivo o selección como contexto. |
| `<leader>ar` | Normal | Recupera una sesión de OpenCode para el proyecto. | Abre un archivo dentro de un repo donde ya hayas tenido una conversación en OpenCode. Vuelve a Normal en el editor. | Pulsa `Espacio a r`. El lanzador intenta recuperar la conversación del proyecto. El historial anterior debe aparecer si existe. |
| `<leader>ah` | Normal | Oculta o vuelve a mostrar el último agente. | Inicia un agente y déjalo abierto. Si escribes dentro del panel, pulsa jj para volver a Normal. | Pulsa `Espacio a h`. El panel desaparece con el trabajo en marcha. Pulsa otra vez para volver a la misma conversación. |
| `<leader>ax` / `<leader>ac` | Normal | Elige Codex o Claude Code. | En una carpeta desechable, abre un archivo con nombre. Instala y autentica el CLI que vas a elegir. Quédate en Normal. | Pulsa `Espacio a x`, escribe ¿Qué archivo abrí? y confirma. Codex recibe la instrucción con el contexto.<br>Pulsa `Espacio a c` desde el archivo, escribe Describe esta función y confirma. El lanzador abre Claude Code. |
| `<leader>ag` / `<leader>ak` | Normal | Elige Gemini o Grok. | Abre un archivo de prueba. Comprueba que Gemini o Grok estén instalados y autenticados. Deja el foco en el editor en Normal. | Pulsa `Espacio a g` y confirma una instrucción de lectura. Aparece el panel de Gemini.<br>Pulsa `Espacio a k` y confirma la instrucción. Aparece el panel de Grok. |
| `<leader>ap` / `<leader>am` | Normal | Elige Copilot CLI o Muse. | Abre un archivo de prueba con nombre y autentica los CLI que quieras usar. Vuelve a Normal. | Pulsa `Espacio a p`, escribe una pregunta y confirma. Aparece Copilot CLI.<br>Pulsa `Espacio a m`, escribe una pregunta y confirma. Aparece Muse si su CLI está disponible. |
| `<leader>au` / `<leader>an` / `<leader>ai` | Normal | Elige Cursor Agent, Antigravity o Kimi. | En una carpeta desechable, abre un archivo guardado. Instala y autentica el CLI que quieras probar y deja el foco en el editor. | Pulsa `Espacio a u`, escribe una consulta de lectura y confirma. Abre Cursor Agent.<br>Pulsa `Espacio a n`, escribe una consulta y confirma. Abre Antigravity.<br>Pulsa `Espacio a i` y escribe una consulta. Si Kimi abre sin texto, pégala desde el portapapeles o el registro a. |
| `<C-p>` | OpenCode | Abre la lista de comandos dentro de OpenCode. | Abre OpenCode y vuelve a escribir en su terminal con i si estabas en Normal. Deja el foco en OpenCode. | Pulsa `Ctrl+p`. Aparece el menú interno de comandos de OpenCode. |

## Terminales, paneles y procesos

**Usa** ToggleTerm y los paneles integrados de Neovim. Para volver a escribir
en un terminal después de salir a Normal, pulsa i.
Esc y Esc dos veces se entregan al programa que corre en el terminal.
**Prueba** Abre Espacio t v y escribe `pwd`. Sal a Normal, alterna
los terminales con Espacio t a y comprueba que el mismo shell sigue vivo.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>tt` | Normal | Abre el terminal flotante principal. | Deja el foco en una ventana de código, en Normal. La terminal debe poder ejecutar tu shell configurado. | Pulsa `Espacio t t`. Aparece un shell flotante. Escribe pwd para comprobar que recibe el teclado. |
| `<leader>tv` / `<leader>th` | Normal | Muestra el terminal al lado derecho o abajo. Anteponer un número elige otra sesión. | Deja el foco en el editor en Normal. Para abrir dos procesos, usa números distintos. | Pulsa `Espacio t v`. Se abre el terminal 1 a la derecha.<br>Desde el editor, pulsa 2 y luego `Espacio t h`. Se abre el terminal 2 debajo. |
| `<leader>ta` / `<leader>tl` | Normal | Oculta o recupera terminales divididos, o elige un terminal de la lista. | Abre terminales numeradas con los atajos de división. Vuelve al editor en Normal. Deja al menos un shell o agente activo. | Pulsa `Espacio t a`. Se ocultan las divisiones. Repite y vuelven con los procesos vivos.<br>Pulsa `Espacio t l`, elige un proceso oculto con Enter y se muestra su panel. |
| `<leader>tn` / `<leader>tp` | Normal | Abre la consola de Node o Python. | Instala node o Python y comprueba que están en PATH. Deja el foco en el editor en Normal. | Pulsa `Espacio t n` y escribe 1 + 2. El REPL de Node devuelve 3.<br>Pulsa `Espacio t p` y escribe print(1 + 2). Python imprime 3. |
| `<leader>tu` / `<leader>tF` | Normal | Abre el monitor del sistema o muestra la ayuda del CLI de Flutter en un terminal. | Deja el foco en el editor en Normal. Necesitas htop o el equivalente configurado en Windows. Para Flutter, instala el SDK. | Pulsa `Espacio t u`. La terminal muestra el monitor de procesos que esté disponible.<br>Pulsa `Espacio t F`. Se muestra la ayuda de la CLI de Flutter. |
| `<leader>tm` | Normal | Alterna entre Markdown renderizado y texto sin formato. | Abre README.md con un título Markdown como # Mi proyecto. Quédate en Normal dentro del archivo. | Pulsa `Espacio t m`. El título se ve renderizado. Repite para ver su texto Markdown. |
| `jj` / `<C-\><C-n>` | Terminal | Sale a Normal de terminal. El proceso sigue en ejecución. | Abre un terminal con Espacio t v. Mantén el foco en el panel y comprueba que el modo indica Terminal. | Pulsa `j j` seguidas. Entras en Normal dentro del mismo panel.<br>Vuelve a Terminal con i. Pulsa `Ctrl+barra inversa, suelta y pulsa Ctrl+n`. Entras en Normal por la secuencia nativa. |
| `i` | Normal de terminal | Vuelve a escribir en el proceso del panel. | Enfoca un panel que contenga un shell que siga vivo. Sal a Normal con jj. El cursor debe seguir dentro del panel. | Pulsa `i` y escribe pwd. El shell vuelve a recibir tu entrada y muestra el directorio al pulsar Enter. |
| `<leader>rs` | Normal | Detiene el trabajo actual o selecciona uno. Úsalo cuando quieras terminar el proceso. | Abre un terminal de prueba con un proceso que puedas terminar. Pasa a Normal en el panel o en el editor. | Pulsa `Espacio r s`. Si aparece el selector, elige el proceso de prueba con Enter. El trabajo termina. |

## Divisiones y enfoque

**Usa** las ventanas nativas, WinShift, ufo.nvim, Zen Mode y Undotree.
**Prueba** Divide el editor en dos con Espacio s v. Cambia entre paneles
con Ctrl+h o Ctrl+l. Pulsa Espacio s o y comprueba que queda una ventana.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>wh` / `<leader>wj` / `<leader>wk` / `<leader>wl` | Normal | Enfoca la ventana izquierda, inferior, superior o derecha. | Crea divisiones verticales y horizontales con :vsplit y :split. En cada prueba, ubícate en una ventana que tenga una vecina en esa dirección. | Pulsa `Espacio w h` desde el panel derecho. Enfocas el de la izquierda.<br>Pulsa `Espacio w j` desde arriba. Enfocas el de abajo.<br>Pulsa `Espacio w k` desde abajo. Enfocas el de arriba.<br>Pulsa `Espacio w l` desde la izquierda. Enfocas el de la derecha. |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Normal | Cambia de ventana en la misma dirección que h, j, k y l. | Abre divisiones de Neovim y vuelve a Normal. Confirma que hay una ventana vecina en la dirección elegida. | Pulsa `Ctrl+h` desde la derecha. Vas a la izquierda.<br>Pulsa `Ctrl+j` desde arriba. Vas al panel inferior.<br>Pulsa `Ctrl+k` desde abajo. Vas al superior.<br>Pulsa `Ctrl+l` desde la izquierda. Vas a la derecha. |
| `<space>h` / `<space>l` | Normal | Otra forma de enfocar el panel izquierdo o derecho. | Abre una división vertical. Deja el foco en una de las dos ventanas de código, en Normal. | Desde la derecha, pulsa `Espacio h`. Enfocas el split izquierdo.<br>Desde la izquierda, pulsa `Espacio l`. Enfocas el split derecho. |
| `<leader>sv` / `<leader>sh` | Normal | Divide la ventana vertical u horizontalmente. | Abre un archivo guardado y pon el foco en su ventana, en Normal. | Pulsa `Espacio s v`. Aparece una segunda ventana al lado.<br>En una ventana de código, pulsa `Espacio s h`. Aparece otra arriba o abajo. |
| `<leader>sc` / `<leader>so` | Normal | Cierra la ventana actual o conserva solo la actual. | Abre dos o más splits con archivos de prueba guardados. Identifica cuál quieres cerrar o conservar. | Enfoca la que quieres cerrar y pulsa `Espacio s c`. Las otras ventanas siguen abiertas.<br>Abre tres splits y pulsa `Espacio s o` desde la que quieres conservar. Solo queda esa ventana. |
| `<leader>_` | Normal | Maximiza la altura de la división. | Abre dos splits horizontales para que compartan la altura. Enfoca el que quieras agrandar en Normal. | Pulsa `Espacio _` (guion bajo). La ventana actual gana la mayor altura disponible. |
| `<leader>wm` / `<leader>ws` | Normal | Mueve una ventana con WinShift o la intercambia con otra. | Abre tres ventanas en el mismo tab. Enfoca la ventana que quieras mover o intercambiar. | Pulsa `Espacio w m`, mueve la ventana con h, j, k o l y confirma con Enter. Cambia su posición.<br>Pulsa `Espacio w s` y elige la ventana indicada por WinShift. Las ventanas intercambian su ubicación. |
| `<leader>za` | Normal | Abre o cierra el pliegue bajo el cursor. | Abre código con un pliegue disponible, como una función de varias líneas. Pon el cursor sobre su primera línea en Normal. | Pulsa `Espacio z a`. El cuerpo de la función se pliega. Repite para abrirlo. |
| `<leader>zR` / `zR` / `<leader>zM` / `zM` | Normal | Abre todos los pliegues con R o cierra todos con M. | Abre un archivo con varias funciones y pliegues. Deja el foco en el editor en Normal. | Con pliegues cerrados, pulsa `Espacio z R`. Se abren todos.<br>Pliega el archivo y pulsa `zR`. Se abren todos por el atajo directo.<br>Con el código expandido, pulsa `Espacio z M`. Se cierran los pliegues.<br>Vuelve a expandir y pulsa `zM`. El atajo directo cierra todos. |
| `<leader>zr` / `<leader>zm` | Normal | Abre o cierra un nivel de pliegues. | Abre código con dos niveles de pliegues, como una función que contiene un if. Usa Normal. | Con los pliegues cerrados, pulsa `Espacio z r`. Se abre un nivel.<br>Pulsa `Espacio z m` desde el código expandido. Se cierra un nivel. |
| `zK` | Normal | Vista previa de un pliegue o información del símbolo. | Cierra un pliegue y pon el cursor en su línea. Para la variante de documentación, abre un símbolo con LSP en Normal. | Pulsa `zK` sobre la línea plegada. Ves las líneas ocultas en un flotante. Si el cursor está en un símbolo abierto, puede mostrar la ayuda del LSP. |
| `<leader>zz` / `:ZenMode` | Editor | Alterna una vista centrada para enfocarte en el archivo. | Enfoca un archivo de texto normal. Cierra los menús flotantes antes de entrar en modo enfoque. | Pulsa `Espacio z z`. El código queda centrado en la pantalla.<br>Ejecuta `:ZenMode`. La vista de enfoque alterna. Repite para salir si hace falta. |
| `<leader>u` | Normal | Abre el árbol de cambios. Usa esta ficha desde Normal. | Abre un archivo de prueba. Haz dos cambios de texto y vuelve a Normal, sin selección. | Pulsa `Espacio u`. Se abre Undotree con las ramas del historial. Selecciona un estado para inspeccionarlo. |

## Kotlin y Android

**Usa** un archivo `Practica.kt` para Flash y Tree-sitter. En un proyecto
Android, abre un `.kt` del módulo y espera a que `:LspStatus` muestre
`kotlin_lsp` para buscar símbolos o definiciones.
**Prueba** En Normal, pon el cursor sobre la `s` de `sumar(2, 3, 4)`.
Pulsa `gd` para ir a `fun sumar` en un proyecto indexado y `Ctrl+o`
para volver a la llamada. Debajo del código están los pasos de Flash,
Tagbar y los objetos de texto sobre este mismo ejemplo.

```kotlin
class Calculadora {
    fun sumar(a: Int, b: Int, c: Int): Int {
        return a + b + c
    }

    fun ejecutar() {
        val total = sumar(2, 3, 4)
        if (total > 0) {
            println(total)
        }
        for (numero in 1..2) {
            println(numero)
        }
    }
}

class Pantalla
```

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `s` | Normal / visual / operador | Flash pone etiquetas junto al texto que buscas. | En la muestra Kotlin, vuelve a Normal con Esc y deja visibles la llamada a sumar y el bloque if. Pon el cursor en val total. | Pulsa `s`, escribe println y pulsa la letra que aparece junto al println del if. El cursor salta a esa llamada. |
| `S` | Normal / operador | Flash selecciona una región sintáctica a partir del cursor. | En la muestra Kotlin, pulsa Esc y pon el cursor sobre el 3 de sumar(2, 3, 4). Necesitas el parser Kotlin. | Pulsa `S` mayúscula desde Normal. Pulsa la etiqueta que marca sumar(2, 3, 4) entero. Queda seleccionada la llamada. Pulsa Esc para salir. |
| `r` | Operador | Flash aplica el operador pendiente en un punto remoto. | En Normal, pon el cursor en val total. Deja a la vista el bloque for y la palabra numero que aparece dentro de println(numero). | Pulsa `yr`, escribe numero y pulsa la etiqueta de numero dentro de println. Teclea iw. El cursor vuelve a val total y el registro guarda numero. Compruébalo con :reg. |
| `R` | Visual / operador | Flash busca texto y ofrece las expresiones que contienen cada coincidencia. | En la muestra Kotlin, pon el cursor en val total. Pulsa v para entrar en Visual. Necesitas el parser Kotlin. | Pulsa `R` mayúscula, escribe println y elige la etiqueta del println(total) completo. Pulsa y y consulta :reg para comprobar que copiaste la llamada. |
| `<leader>tb` | Normal | Abre o cierra el panel de símbolos Tagbar. | Instala Universal Ctags. Abre Practica.kt, guárdalo y vuelve a Normal. | Pulsa `Espacio t b`. Aparecen Calculadora, sumar y ejecutar. Repite para cerrar. Si Ctags no está disponible, pulsa `Espacio f s` cuando kotlin_lsp esté activo. |
| `af` / `if` | Visual / operador | Selecciona la declaración o el cuerpo de una función Kotlin. | Pon el cursor en return dentro de fun sumar. Pulsa v para entrar en Visual. | Pulsa `af`. Se selecciona desde fun sumar hasta su llave final.<br>Vuelve a return, pulsa v y luego `if`. Se selecciona el cuerpo delimitado por las llaves. |
| `ac` / `ic` | Visual / operador | Selecciona la clase o su cuerpo. | En la muestra Kotlin, deja el cursor dentro de ejecutar y pulsa v. | Pulsa `ac`. Se selecciona class Calculadora con toda su declaración.<br>Vuelve a ejecutar, pulsa v y luego `ic`. Se selecciona el cuerpo de Calculadora con sus llaves. |
| `daf` / `dac` | Normal | Borra una función o una clase completa. | Usa una copia desechable de Practica.kt. Empieza en Normal y usa u para deshacer entre ejemplos. | Sobre return, pulsa `daf`. Se borra fun sumar y fun ejecutar queda en el archivo.<br>Sobre val total, pulsa `dac`. Se borra Calculadora y class Pantalla queda en el archivo. |
| `aa` / `ia` | Visual / operador | Selecciona un argumento incluyendo un separador o solo el valor. | En la llamada sumar(2, 3, 4), deja el cursor justo en el 3. Pulsa v para entrar en Visual. | Pulsa `aa`. Se selecciona la coma anterior y el 3.<br>Pulsa Esc, vuelve a colocar el cursor en 3, pulsa v y después `ia`. Se selecciona únicamente el 3. |
| `ai` / `ii` | Visual / operador | Selecciona un condicional completo o la rama bajo el cursor. | Pon el cursor en println(total), dentro de if (total > 0). Pulsa v. | Pulsa `ai`. Se selecciona desde if hasta su llave final.<br>Vuelve a println(total), pulsa v y luego `ii`. Se selecciona el bloque delimitado por llaves. |
| `al` / `il` | Visual / operador | Selecciona un bucle o su cuerpo. | Pon el cursor en println(numero), dentro del for. Pulsa v. | Pulsa `al`. Se selecciona for (numero in 1..2) con su cuerpo.<br>Vuelve a println(numero), pulsa v y luego `il`. Se selecciona el bloque delimitado por llaves. |
| `]f` / `[f` | Normal / visual / operador | Salta al comienzo de la función siguiente o anterior. | En Normal, sitúate en la línea en blanco entre fun sumar y fun ejecutar. | Pulsa `]f`. El cursor llega a fun ejecutar.<br>Vuelve a la línea en blanco y pulsa `[f`. El cursor llega a fun sumar. |
| `]c` / `[c` | Normal / visual / operador | Salta al comienzo de la clase siguiente o anterior. | En Normal, sitúate en la línea vacía antes de class Pantalla. En una ventana diff, estas teclas recorren cambios. | Pulsa `]c`. El cursor llega a class Pantalla.<br>Desde la misma línea vacía, pulsa `[c`. El cursor llega a class Calculadora. |
| `]a` / `[a` | Normal / visual / operador | Recorre argumentos de una llamada. | En Normal, coloca el cursor en el 3 de sumar(2, 3, 4). | Pulsa `]a`. Llegas al 4.<br>Vuelve al 3 y pulsa `[a`. Llegas al 2. |
| `]F` / `[F` | Normal / visual / operador | Salta al final de la función siguiente o anterior. | En Normal, pon el cursor en la línea en blanco entre fun sumar y fun ejecutar. | Pulsa `]F`. Llegas a la llave de cierre de ejecutar.<br>Vuelve a la línea en blanco y pulsa `[F`. Llegas a la llave de cierre de sumar. |
| `<leader>sa` / `<leader>sA` | Normal | Intercambia un argumento con el siguiente o con el anterior. | Usa una copia de Practica.kt. Pon el cursor justo en el 3 de sumar(2, 3, 4), en Normal. | Pulsa `Espacio s a`. Queda sumar(2, 4, 3).<br>Pulsa u, vuelve al 3 y pulsa `Espacio s A` con A mayúscula. Queda sumar(3, 2, 4). |

## Tareas, ejecución y pruebas

**Usa** code_runner, Overseer y vim-test. En Android se usa el wrapper de
Gradle al probar tareas del proyecto. En SwiftPM se usa el SDK de Swift.
**Prueba** En un SwiftPM abre Espacio r p, elige swift test y revisa
el resultado en Espacio o o. En Gradle elige gradlew test. Prueba
Espacio t e n n dentro de un test de un runner compatible.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>rf` | Normal | Ejecuta el archivo guardado en su propio terminal. | Abre un archivo de prueba guardado, como hola.py con print("hola"). Instala su intérprete y vuelve a Normal. | Pulsa `Espacio r f`. El runner muestra hola en su terminal propio. |
| `<leader>rT` | Normal | Ejecuta el archivo guardado en una pestaña nueva. | Enfoca un archivo ejecutable guardado, como hola.py, en Normal. El intérprete debe estar instalado. | Pulsa `Espacio r T`. La ejecución muestra su salida en una pestaña nueva. |
| `<leader>rc` | Normal | Cierra la ventana del runner. | Ejecuta un archivo con Espacio r f y deja visible la ventana del runner. Regresa a Normal. | Pulsa `Espacio r c`. Se cierra la ventana del runner y puedes seguir editando el archivo. |
| `<leader>rb` | Normal | Ejecuta make si existe. | Abre un archivo de proyecto que tenga Makefile e instala make. Enfoca la ventana de código en Normal. | En un repo de práctica cuyo Makefile imprime build OK, pulsa `Espacio r b`. La tarea ejecuta make y muestra esa salida. |
| `<leader>rp` / `<leader>or` / `:OverseerRun` | Editor | Muestra las tareas detectadas para el proyecto. | Abre un archivo de un proyecto con tareas detectables. Para SwiftPM, usa un repo con Package.swift y el SDK de Swift. | Pulsa `Espacio r p` y elige swift test. El runner ejecuta las pruebas desde el paquete.<br>Pulsa `Espacio o r`. Se abre el mismo selector de tareas.<br>Ejecuta `:OverseerRun`. Aparece el selector de tareas del proyecto. |
| `<leader>oo` / `<leader>oi` | Normal | Alterna la lista de tareas o elige una acción de un trabajo existente. | Ejecuta como mínimo una tarea con Overseer y vuelve al editor en Normal. | Pulsa `Espacio o o`. Ves la lista de tareas y su estado.<br>Pulsa `Espacio o i` y elige una tarea. Puedes escoger una acción como ver su salida. |
| `<leader>ob` | Normal | Ejecuta una tarea encontrada con la etiqueta BUILD. | Abre un SwiftPM con el SDK disponible, o un proyecto Gradle con wrapper. Enfoca un archivo del proyecto en Normal. | Pulsa `Espacio o b`. Overseer ejecuta una tarea marcada BUILD, como swift build. |
| `o` / `?` | Overseer | Abre la salida de la tarea o muestra la ayuda del panel. | Abre la lista con Espacio o o. Coloca el cursor sobre una tarea que haya producido salida. | Pulsa `o`. Se abre la salida de la tarea seleccionada.<br>Desde la lista, pulsa `?`. Aparece la ayuda de sus teclas. |
| `<leader>tenn` / `<leader>tenf` | Normal | Ejecuta el test cerca del cursor o el archivo de pruebas. | Abre un archivo de pruebas de un proyecto con un runner compatible, como test_suma.py con pytest instalado. Quédate en Normal. | Pon el cursor dentro de test_suma y pulsa `Espacio t e n n`. Corre la prueba cercana.<br>En el mismo archivo, pulsa `Espacio t e n f`. Corren las pruebas de ese archivo. |
| `<leader>tena` / `<leader>tenl` | Normal | Ejecuta la suite o vuelve a ejecutar el último test. | Enfoca un archivo de pruebas de un proyecto admitido por vim-test. Para repetir, ejecuta antes alguna prueba. | Pulsa `Espacio t e n a`. El runner ejecuta la suite del proyecto.<br>Después de ejecutar test_suma, pulsa `Espacio t e n l`. Se vuelve a lanzar el último comando de prueba. |

## Copilot en el código y en el chat

**Usa** GitHub Copilot y CopilotChat con la cuenta autenticada. Para
explicar o revisar unas líneas, selecciónalas antes de abrir el chat.
**Prueba** Selecciona una función de prueba. Pide una explicación y revisa
que la respuesta trate esa función. Usa la orden de generar tests en una
copia para poder inspeccionar el resultado.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>cc` / `:CopilotChat` | Editor | Abre o alterna el panel de chat. | Autentica GitHub Copilot y enfoca un archivo de prueba, en Normal. | Pulsa `Espacio c c`. El panel de chat se abre o se oculta.<br>Ejecuta `:CopilotChat`. Aparece el chat y puedes escribir una consulta. |
| `<leader>ce` / `<leader>cr` | Normal / visual | Pide una explicación o una revisión del código. | Abre código de prueba y selecciona con V una función o sus líneas. La cuenta de Copilot debe estar autenticada. | Pulsa `Espacio c e`. El chat explica el código visible o seleccionado.<br>Selecciona esas líneas y pulsa `Espacio c r`. El chat propone observaciones para revisarlas. |
| `<leader>cf` / `<leader>co` | Normal / visual | Solicita una corrección o una optimización. | Usa una copia de código. Selecciona en Visual el fragmento que quieres enviar a CopilotChat. | Selecciona una función con un error y pulsa `Espacio c f`. El chat propone una corrección.<br>Selecciona un bucle de prueba y pulsa `Espacio c o`. Aparecen sugerencias de optimización. |
| `<leader>ct` | Normal / visual | Pide sugerencias de pruebas para el código. | Abre un archivo de prueba con una función sencilla que tenga entradas y resultados conocidos. Selecciónala en Visual. | Pulsa `Espacio c t` sobre sumar. CopilotChat propone pruebas como comprobar que sumar(2, 3) devuelve 5. |
| `<Tab>` | Insertar / Copilot | Acepta la sugerencia de Copilot si está visible. | Abre un archivo con Copilot activado. Entra en Insertar y escribe hasta que aparezca una sugerencia gris. | Pulsa `Tab` mientras se ve la sugerencia. El texto gris aceptado queda escrito en el archivo. |
| `<A-Right>` / `<C-A-Right>` | Insertar / Copilot | Acepta una palabra o una línea de la sugerencia. | Entra en Insertar en un archivo de prueba con Copilot autenticado. Espera una sugerencia gris con varias palabras o líneas. | Pulsa `Alt+flecha derecha`. Se incorpora la primera palabra sugerida.<br>Con una sugerencia visible, pulsa `Ctrl+Alt+flecha derecha`. Se incorpora su primera línea. |
| `<A-]>` / `<A-[>` | Insertar / Copilot | Pasa a la sugerencia siguiente o anterior. | Sigue en Insertar con una sugerencia gris en un archivo de prueba. El proveedor debe ofrecer alternativas. | Pulsa `Alt+]`. Se muestra la siguiente sugerencia cuando esté disponible.<br>Pulsa `Alt+[`. Regresas a la anterior. |

## Acciones dentro de Neo-tree

**Usa** estas teclas con el foco en el árbol. Para modificar archivos usa
una carpeta desechable.
**Prueba** Previsualiza un archivo con P, entra a la vista con Espacio f e
y recupera el editor con Espacio w e desde el árbol.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `P` / `<leader>fe` | Neo-tree | Alterna la vista previa o la enfoca una vez abierta. | En Neo-tree, selecciona un archivo de texto como README.md. Deja el foco en el árbol. | Pulsa `P`. Se abre la vista previa del archivo. Repite para alternarla.<br>Con la vista previa abierta, vuelve al árbol y pulsa `Espacio f e`. El foco pasa a la vista previa. |
| `h` / `C` / `z` | Neo-tree | Pliega el nodo actual o, con z, todos los nodos. | En Neo-tree, expande varias carpetas. Para plegar una sola, deja el cursor sobre su fila expandida. | Pulsa `h` sobre src. Se ocultan sus hijos.<br>Abre src otra vez y pulsa `C` sobre la carpeta. Se vuelve a plegar.<br>Con varias carpetas abiertas, pulsa `z`. Se pliegan todos los nodos. |
| `o` / `s` / `S` / `t` | Neo-tree | Abre la entrada en el editor, división vertical, horizontal o pestaña. | Enfoca Neo-tree y selecciona README.md o cualquier archivo de texto de prueba. | Pulsa `o`. Se abre README.md en el editor.<br>Desde la fila, pulsa `s`. El archivo abre en una división vertical.<br>Pulsa `S` desde la fila. El archivo abre en una división horizontal.<br>Pulsa `t` desde la fila. El archivo abre en una pestaña nueva. |
| `w` / `i` | Neo-tree | Elige la ventana para abrir o inspecciona los detalles del archivo. | Abre dos ventanas de código. En Neo-tree, selecciona un archivo distinto del que ya está abierto. | Pulsa `w` y elige la letra de una de las ventanas. El archivo abre en la ventana elegida.<br>Sobre README.md, pulsa `i`. Se muestran detalles como ruta y tamaño. |
| `a` / `A` / `r` / `d` | Neo-tree | Añade archivo o carpeta, renombra o elimina la entrada. | Enfoca Neo-tree dentro de una carpeta desechable. Para renombrar o eliminar, selecciona el archivo de prueba. | Pulsa `a`, escribe notas.txt y confirma. Aparece el archivo nuevo.<br>Pulsa `A`, escribe borradores y confirma. Se crea la carpeta.<br>Sobre notas.txt, pulsa `r` y escribe copia.txt. La entrada se renombra.<br>Sobre copia.txt, pulsa `d` y confirma. La entrada se elimina. |
| `y` / `x` / `p` | Neo-tree | Copia, corta o pega la entrada desde el portapapeles del árbol. | Usa Neo-tree en un directorio de prueba con notas.txt y subcarpetas origen y destino. Enfoca una fila real. | Pulsa `y` sobre notas.txt. Queda preparado para copiarse.<br>Pulsa `x` sobre notas.txt. Queda preparado para moverse.<br>Abre la carpeta destino, apunta a su fila y pulsa `p`. Se copia o mueve la entrada según lo que preparaste. |
| `c` / `m` | Neo-tree | Copia o mueve la entrada a la ruta que indiques. | En Neo-tree, pon el cursor en un archivo desechable que esté guardado en disco. | Pulsa `c` y da la ruta para una copia con nombre copia.txt. Se crea la copia.<br>Pulsa `m` y escribe el destino de copia.txt. El archivo se mueve allí. |
| `<` / `>` / `R` | Neo-tree | Cambia de fuente en el árbol o refresca el listado. | Enfoca Neo-tree y usa un árbol con varias fuentes habilitadas. Para refrescar, crea un archivo desde otra terminal. | Pulsa `<`. Neo-tree cambia a la fuente anterior disponible.<br>Pulsa `>`. Neo-tree cambia a la fuente siguiente disponible.<br>Pulsa `R` tras crear el archivo. Aparece la nueva entrada en el listado. |
| `Retroceso` / `.` | Neo-tree | Sube al directorio padre o fija la raíz en el directorio elegido. | Enfoca la fuente filesystem de Neo-tree. Empieza en src o selecciona una carpeta hija. | Si src es la raíz actual, pulsa `Retroceso`. La raíz pasa al directorio padre.<br>Pon el cursor sobre la carpeta docs y pulsa `punto`. Docs se convierte en la raíz del árbol. |
| `q` / `Esc` | Neo-tree | Cierra el árbol o cancela la acción que esté abierta. | Deja el foco en Neo-tree. Para probar Esc, abre una acción cancelable como la vista previa. | Pulsa `q`. Se cierra la ventana del árbol.<br>Con la vista previa abierta desde el árbol, pulsa `Esc` en el árbol. Se cancela la acción de vista previa. |

## Acciones dentro de Oil

**Usa** estos mapas desde una vista de Oil abierta. Las teclas operan
sobre la entrada bajo el cursor.
**Prueba** Previsualiza con Ctrl+p. Pulsa g seguido de un punto para alternar los archivos ocultos.
Teclea g? para consultar el menú del panel.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>ov` / `<leader>oh` / `<C-t>` | Oil | Abre la entrada en división vertical, horizontal o pestaña. | Enfoca Oil, preferiblemente en ventana normal con :Oil. Selecciona una entrada que sea un archivo. | Pulsa `Espacio o v`. La entrada se abre en una división vertical.<br>Pulsa `Espacio o h` desde Oil. La entrada se abre en una división horizontal.<br>Pulsa `Ctrl+t` desde Oil. La entrada se abre en una pestaña nueva. |
| `<C-p>` / `<C-c>` | Oil | Previsualiza la entrada o cierra Oil. | Abre Oil y deja el foco en la fila de un archivo, como README.md. | Pulsa `Ctrl+p`. Aparece una vista previa sin abrir la entrada como búfer principal.<br>Con el foco en el listado, pulsa `Ctrl+c`. Se cierra Oil. |
| `gr` / `_` | Oil | Refresca el listado o abre el directorio de trabajo actual. | Enfoca Oil en un directorio de prueba. Para refrescar, crea un archivo desde otra terminal. Para ir a cwd, abre un directorio distinto de cwd. | Pulsa `gr`. Aparece el archivo recién creado.<br>Pulsa `guion bajo`. Oil muestra el directorio de trabajo actual de Neovim. |
| `~` / `<Char-96>` | Oil | Cambia el directorio de trabajo de la pestaña o el global, respectivamente. Si el acento grave es una tecla muerta en tu distribución, púlsala y después Espacio. | Abre Oil dentro de un subdirectorio, como src. El cambio usa el directorio que muestra Oil. | Pulsa `~`. :pwd muestra src como directorio de la pestaña.<br>Pulsa la tecla de `acento grave`. :pwd imprime el directorio configurado por la acción global. |
| `gs` / `gx` | Oil | Cambia el criterio de orden o abre el archivo con una aplicación externa. | Enfoca Oil en un directorio de prueba. Para abrir externamente, selecciona un archivo con aplicación asociada. | Pulsa `gs`. Aparece la configuración para cambiar el orden del listado.<br>Pulsa `gx` sobre una imagen de prueba. Se abre con la aplicación asociada. |
| `g.` / `g\` | Oil | Muestra u oculta archivos ocultos, o alterna la vista de papelera si está disponible. | En un directorio de prueba, crea .oculto y abre Oil. Para ver la papelera necesitas un entorno que la admita. | Pulsa `g seguido de punto`. Aparece .oculto en el listado. Repite para ocultarlo.<br>Pulsa `g seguido de barra inversa`. Oil alterna a la vista de papelera si tu instalación la admite. |

## Cambios por bloque y conflictos Git

**Usa** Gitsigns para bloques de cambios y git-conflict para marcadores
de una fusión.
**Prueba** Cambia dos líneas separadas en un archivo versionado.
Salta entre ellas y previsualiza cada bloque. Para probar la resolución,
usa una copia con un conflicto de ejemplo.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>gnn` / `<leader>gnp` | Normal | Salta al bloque de cambios siguiente o anterior. | En un archivo Git, guarda dos cambios separados por más de seis líneas. Espera a que Gitsigns los marque. | Pon el cursor antes de los cambios y pulsa `Espacio g n n`. Saltas al bloque siguiente.<br>Desde debajo del último bloque, pulsa `Espacio g n p`. Saltas al bloque anterior. |
| `]c` / `[c` | Diff nativo | Salta a la diferencia siguiente o anterior en la ventana diff. | Abre dos versiones en ventanas diff, por ejemplo con nvim -d a.txt b.txt. Pon el foco en una de ellas, en Normal. | Desde arriba del cambio, pulsa `]c`. El cursor salta a la siguiente diferencia.<br>Desde debajo del cambio, pulsa `[c`. El cursor vuelve a la diferencia anterior. |
| `<leader>gsa` / `<leader>gsu` | Normal | Ejecuta la acción de preparar o alternar el bloque actual de Gitsigns. | En un repo desechable, guarda un cambio en un archivo versionado. Pon el cursor en la línea marcada por Gitsigns. | Pulsa `Espacio g s a`. Git muestra el bloque en los cambios preparados.<br>Sobre el bloque, pulsa `Espacio g s u`. Llama la misma acción de Gitsigns para preparar o deshacer la preparación. |
| `<leader>gsp` | Normal | Muestra las líneas del bloque antes y después. | Modifica y guarda una línea en un archivo Git. En Normal, coloca el cursor sobre una línea de ese bloque. | Pulsa `Espacio g s p`. Aparece una vista previa del bloque con la versión anterior y la modificada. |
| `<leader>gsr` / `<leader>gsb` | Normal | Revierte el bloque o los cambios del búfer. Pruébalo en una copia. | Usa un repo de prueba. Guarda dos bloques de cambios no preparados en un archivo y coloca el cursor dentro de uno. | Pulsa `Espacio g s r`. Se restaura el bloque del cursor. El otro bloque sigue modificado.<br>Restaura la prueba y pulsa `Espacio g s b`. Se restauran los cambios del búfer. |
| `ih` | Visual / operador | Selecciona el bloque de cambios como objeto de texto. | En un archivo versionado, guarda una modificación y deja el cursor en una de las líneas marcadas por Gitsigns. | Pulsa `vih` desde Normal. Queda seleccionado el bloque de cambios completo. |
| `]x` / `[x` | Normal | Va al conflicto siguiente o anterior. | En un repo de prueba con un conflicto sin resolver, abre el archivo con dos bloques marcados. Quédate en Normal. | Desde arriba, pulsa `]x`. Saltas al siguiente marcador de conflicto.<br>Desde más abajo, pulsa `[x`. Saltas al marcador anterior. |
| `<leader>gco` / `<leader>gct` | Normal | Conserva la versión local o la entrante del conflicto actual. | En un repo de prueba con un conflicto, pon el cursor dentro del bloque delimitado por los marcadores Git. Repite desde una copia del conflicto. | Pulsa `Espacio g c o`. Queda la parte local del bloque.<br>Pulsa `Espacio g c t`. Queda la parte entrante del bloque. |
| `<leader>gcb` / `<leader>gcn` | Normal | Conserva ambas versiones o elimina las dos partes en conflicto. | Usa un archivo desechable con un conflicto Git detectado. Coloca el cursor dentro del bloque y restaura el conflicto entre ejemplos. | Pulsa `Espacio g c b`. Quedan las dos partes sin los marcadores.<br>Pulsa `Espacio g c n`. Las dos partes de ese bloque se eliminan. |

## Flutter con el teclado

**Usa** flutter-tools en un proyecto Flutter con SDK y dispositivo.
Abre un archivo Dart para que se registren los comandos del plugin.
**Prueba** Selecciona un dispositivo con Espacio f l v. Inicia la app,
cambia un texto, guarda y comprueba el cambio con hot reload.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>fla` / `<leader>flq` | Normal | Inicia o detiene la app. | Abre un archivo Dart dentro de un proyecto Flutter con el SDK. Arranca o conecta un dispositivo. Vuelve a Normal. | Pulsa `Espacio f l a`. Flutter inicia la aplicación en el dispositivo elegido.<br>Con la app corriendo, pulsa `Espacio f l q`. Termina esa sesión. |
| `<leader>flr` / `<leader>fls` | Normal | Hace hot reload o hot restart. | Ten una sesión Flutter en ejecución. Cambia y guarda un texto visible del proyecto y vuelve a Normal. | Pulsa `Espacio f l r`. El cambio se aplica por hot reload si lo admite la app.<br>Pulsa `Espacio f l s`. Flutter reinicia el estado de la app. |
| `<leader>fld` / `<leader>flp` | Normal | Abre DevTools o copia la URL del profiler. | Abre Dart en una app Flutter que ya esté corriendo y tenga servicios de depuración disponibles. | Pulsa `Espacio f l d`. Se abre DevTools si está disponible en esa sesión.<br>Pulsa `Espacio f l p`. Copia la URL de profiling. Pégala en un búfer temporal para verla. |
| `<leader>flv` / `<leader>fle` | Normal | Escoge un dispositivo o arranca un emulador. | Abre un proyecto Flutter con SDK y un archivo Dart. Para arrancar emuladores, configura uno antes en el SDK. | Pulsa `Espacio f l v`. Se despliega la lista de dispositivos disponibles. Elige con Enter.<br>Pulsa `Espacio f l e` y elige un emulador configurado. El SDK intenta iniciarlo. |
| `<leader>flo` / `<leader>flc` | Normal | Alterna el esquema de widgets o limpia el registro de Flutter. | Abre un Dart de Flutter con widgets. Para limpiar el log, deja que una sesión de Flutter escriba salida. | Pulsa `Espacio f l o`. Aparece el panel de estructura de widgets si el servidor la informa.<br>Con salida ya visible, pulsa `Espacio f l c`. Se vacía el log de la sesión. |
| `<leader>fll` / `:LspRestartDart` | Editor | Reinicia el servidor Dart para el proyecto. | Abre un archivo Dart de un proyecto Flutter y espera a que se conecte el servidor Dart. | Pulsa `Espacio f l l`. Flutter-tools reinicia el servidor Dart.<br>Ejecuta `:LspRestartDart` desde el mismo archivo. Puede volver a aparecer el progreso del LSP. |

## Depuración

**Usa** nvim-dap con el adaptador y programa de depuración del lenguaje.
El punto de interrupción se puede marcar antes de iniciar.
**Prueba** Marca un punto en un programa de prueba, arranca la sesión
y avanza una línea. Al terminar, cierra la sesión con Espacio d x.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `<leader>db` / `<leader>dB` | Normal | Alterna un breakpoint o crea uno con condición. | En un programa de práctica, con un adaptador DAP instalado, pon el cursor en una línea ejecutable. Vuelve a Normal. | Pulsa `Espacio d b`. Aparece un marcador de breakpoint en la línea.<br>Pulsa `Espacio d B` en otra línea y escribe una condición válida, como i == 3. Se registra un breakpoint condicional. |
| `<leader>dc` / `<leader>dl` | Normal | Inicia o continúa la sesión, o repite la última configuración. | Configura el adaptador y el ejecutable del programa de prueba. Para repetir, inicia antes una sesión con una configuración válida. | Pulsa `Espacio d c`. El depurador inicia o continúa hasta un breakpoint.<br>Tras terminar la sesión, pulsa `Espacio d l`. Se lanza de nuevo la configuración anterior. |
| `<leader>do` / `<leader>di` / `<leader>dO` | Normal | Avanza una línea, entra en una llamada o sale de la función. | Arranca DAP y detén el programa en una línea que llame a una función de prueba. El foco debe estar en el código en Normal. | Pulsa `Espacio d o` sobre la llamada. Pasas a la siguiente línea del marco actual.<br>Repite el escenario y pulsa `Espacio d i`. Entras en la función si tiene información de depuración.<br>Desde esa función, pulsa `Espacio d O`. Vuelves al marco que la llamó. |
| `<leader>dr` / `<leader>du` | Normal | Abre la consola de depuración o alterna el panel DAP. | Abre una sesión DAP y detén el programa en un breakpoint. Quédate en Normal dentro del editor. | Pulsa `Espacio d r`. Aparece la consola del depurador. Puedes consultar una variable de la sesión.<br>Pulsa `Espacio d u`. Se abre o se oculta el panel con las variables y el estado. |
| `<leader>dx` | Normal | Termina la sesión de depuración. | Ten una sesión de depuración activa, ya sea detenida en un breakpoint o en ejecución. Enfoca el editor, en Normal. | Pulsa `Espacio d x`. El depurador termina la sesión activa. |

## Lua y configuración de Neovim

**Usa** `lua_ls` para símbolos de Lua y StyLua para formatear el
código de esta configuración. Los atajos de búsqueda y movimiento
también se pueden practicar en el ejemplo Kotlin.
**Prueba** Guarda el ejemplo como `practica.lua` fuera de tu configuración.
En Normal, ejecuta `:CheckFormatters` y comprueba que aparece `stylua`.
Pon el cursor sobre `config` y pulsa `Espacio f m`. La primera línea queda
`local config = { ancho = 42, visible = true }`. Para saltar a la función,
pulsa `Espacio f s`, escribe `mostrar` y pulsa Enter cuando `:LspStatus`
muestre `lua_ls`.

```lua
local config={ancho=42,visible=true}

local function mostrar()
    print(config.ancho)
end

mostrar()
```

## Arranque, sesiones y mantenimiento

**Usa** dashboard-nvim en la pantalla de inicio, Persistence para sesiones,
Lazy para plugins y Mason para herramientas de lenguaje.
**Prueba** Inicia Neovim sin argumentos. Prueba e para abrir el árbol.
Luego entra en un archivo y usa Espacio q s para recuperar una sesión
del directorio si ya existe.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `f` / `g` / `r` | Inicio | Abre el buscador de archivos, de texto o de archivos recientes. | Desde la terminal, ejecuta nvim sin archivo ni directorio como argumento. Espera a que salga la pantalla de inicio. | Pulsa `f`. Aparece el buscador de archivos.<br>Vuelve al inicio y pulsa `g`. Aparece el buscador de texto si ripgrep está disponible.<br>Vuelve al inicio y pulsa `r`. Aparece la lista de archivos recientes. |
| `e` / `a` | Inicio | Abre el árbol de archivos o el agente OpenCode. | Abre el tablero de inicio con nvim sin argumentos. Para el agente, instala y autentica OpenCode. | Pulsa `e`. Se abre el árbol del directorio.<br>Abre otra vez nvim sin argumentos y pulsa `a`. Aparece el terminal de OpenCode. |
| `m` / `l` / `q` | Inicio | Abre Mason, abre Lazy o sale de Neovim. | Abre el tablero de inicio con nvim sin argumentos. Mantén el foco en él. | Pulsa `m`. Se abre la gestión de herramientas de Mason.<br>Desde el tablero, pulsa `l`. Se abre la gestión de plugins de Lazy.<br>Desde el tablero, pulsa `q`. Sal de Neovim. |
| `<leader>qs` / `<leader>ql` | Normal | Restaura la sesión del proyecto o la última sesión guardada. | Primero guarda y cierra una sesión de prueba del proyecto con archivos abiertos para que Persistence la registre. Entra de nuevo en Neovim. | Dentro del mismo directorio, pulsa `Espacio q s`. Se recuperan los archivos y ventanas guardados para ese proyecto.<br>Pulsa `Espacio q l` para recuperar la última sesión registrada. |
| `<leader>qd` | Normal | Desactiva el guardado de la sesión actual. | Abre un proyecto de prueba y cambia su disposición de ventanas. Deja el foco en el editor en Normal. | Pulsa `Espacio q d` y luego sal de Neovim. Esa disposición temporal queda fuera del guardado de la sesión. |
| `:Lazy` / `:Mason` | Línea de comandos | Lista plugins o permite revisar y gestionar herramientas externas. | En Neovim, vuelve a Normal y abre la línea de comandos. Usa la instalación que quieras revisar. | Ejecuta `:Lazy`. Ves los plugins y cuáles se cargaron.<br>Ejecuta `:Mason`. Ves las herramientas y servidores instalados. |
| `:Lazy restore` / `:TSUpdate` | Línea de comandos | Restaura plugins según el lockfile o actualiza parsers instalados. | Desde Neovim, abre la línea de comandos. Necesitas acceso de red para descargar revisiones o parsers faltantes. | Ejecuta `:Lazy restore`. Lazy revisa los plugins respecto al lockfile y restaura las revisiones correspondientes.<br>Ejecuta `:TSUpdate`. Tree-sitter revisa y actualiza los parsers instalados cuando procede. |
| `:checkhealth` / `:MasonLog` | Línea de comandos | Revisa el entorno o consulta problemas de instalación de Mason. | Abre la línea de comandos en Neovim. Para MasonLog, debe haber una instalación o intento registrado que quieras investigar. | Ejecuta `:checkhealth`. Aparece el informe de salud de la instalación.<br>Ejecuta `:MasonLog` después de un intento de instalación. Se abre el registro para revisar qué ocurrió. |
| `:verbose nmap` / `:verbose xmap` | Línea de comandos | Añade un atajo al final para ver su definición en modo Normal o Visual. | Enfoca un archivo de código. Para comprobar un mapeo de un panel concreto, entra primero en ese panel. | Ejecuta `:verbose nmap <Space>l`. Aparece el mapa Normal y el origen que lo configuró.<br>Ejecuta `:verbose xmap <Space>u`. Ves el mapa de minúsculas en Visual y su origen. |

## Documentación, soporte y vistas auxiliares

**Usa** los comandos auxiliares desde la línea de comandos. Para previsualizar
OpenAPI, abre un archivo YAML o JSON válido y ten disponible swagger-ui-watcher.
**Prueba** Abre un Markdown con Espacio t m o una definición OpenAPI con
SwaggerPreview. Comprueba la vista generada antes de volver al editor.

| Teclas | Modo | Qué hace | Antes de pulsar | Ejemplos y resultado |
| --- | --- | --- | --- | --- |
| `:SwaggerPreview` | Línea de comandos | Abre una vista de la especificación OpenAPI. | Abre una especificación OpenAPI válida en YAML o JSON. Instala swagger-ui-watcher y vuelve a Normal. | Ejecuta `:SwaggerPreview` desde openapi.yaml. Se abre la documentación interactiva de esa especificación. |
| `:SwaggerPreviewStop` / `:SwaggerPreviewToggle` | Línea de comandos | Detiene o alterna la previsualización OpenAPI. | Abre openapi.yaml con una vista de Swagger Preview activa. Deja el foco en ese búfer. | Ejecuta `:SwaggerPreviewStop`. Se detiene la previsualización activa.<br>Ejecuta `:SwaggerPreviewToggle`. Alterna el estado de la vista de ese archivo. |
| `:Telescope colorscheme` | Línea de comandos | Permite explorar los temas instalados. | Dentro de Neovim, vuelve a Normal y abre la línea de comandos con dos puntos. Usa una sesión donde Telescope pueda cargarse. | Ejecuta `:Telescope colorscheme` y escribe dracula. Navega por los temas y pulsa Enter para aplicar el que elijas. |
| `:TSInstall java` | Línea de comandos | Instala explícitamente el parser de Java si faltara. | Necesitas red, tree-sitter y el compilador de tu sistema. Abre la línea de comandos de Neovim. | Ejecuta `:TSInstall java`. Espera el resultado de instalación y abre un .java para comprobar el resaltado. |
| `:checkhealth which-key` | Línea de comandos | Revisa la configuración y posibles solapamientos del menú de teclas. | En Neovim, vuelve a Normal. Abre el archivo o búfer donde quieras revisar los mapeos activos. | Ejecuta `:checkhealth which-key`. Se abre el informe del plugin con la comprobación de mapas superpuestos y duplicados. |
| `:map` / `:tmap` | Línea de comandos | Lista los mapas generales o los de modo Terminal. | Abre Neovim y navega al contexto que quieras investigar. En un terminal integrado, sal a Normal con jj antes de abrir la línea de comandos. | Ejecuta `:map`. Aparecen los mapeos de los modos de edición comunes.<br>Ejecuta `:tmap` tras abrir un terminal. Ves los mapeos de modo Terminal, como jj. |
| `:help index` | Línea de comandos | Abre el índice completo de teclas nativas de Neovim, organizado por modo. | Enfoca el editor en Normal y abre la línea de comandos con dos puntos. | Ejecuta `:help index` y busca normal-index con /. Llegas a la lista de teclas de Normal con enlaces a cada tema. |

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
