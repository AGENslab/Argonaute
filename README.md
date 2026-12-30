# Argonaute

<p align="center">
  <img src="docs/titulo.gif" alt="Argonauta: título del juego en pixel art" width="900">
</p>

**Un juego en pixel art para explorar de forma interactiva la red de regulación miRNA–mRNA de Añañuca.**

Argonaute convierte una red de regulación génica en un mapa que se recorre jugando. Eres una proteína Argonauta dentro de una célula vegetal: capturas microRNAs (miRNAs) y buscas sus RNA mensajeros (mRNAs) blanco. Cada pareja correcta enciende una conexión en el panel de la red. Así, mientras juegas, vas armando y descubriendo la red de regulación de Añañuca.

## La red de Añañuca

La red que se juega **no es inventada**. Es una red de regulación real, generada *in silico* a partir de **datos propios de Añañuca**: 31 miRNA, 192 mRNA y 250 parejas candidatas miRNA → mRNA, elegidas porque su expresión va en sentido inverso (cuando el miRNA sube, su mRNA blanco baja, y al revés).

- Cada miRNA del juego (`miR-…`) es un miRNA identificado en Añañuca.
- Cada mRNA (`DN…`) es un transcrito de los datos de RNA-seq de Añañuca.
- **El panel de la red es interactivo**: pasar el mouse sobre un nodo resalta su vecindario, y un clic abre su ficha con sus blancos o reguladores, su log2FC, su padj y el sentido de la expresión.
- **Tu red se guarda entre partidas.** Cada pareja que encuentras se suma a tu red de Añañuca, que puedes recorrer completa desde el menú, en **Red descubierta**.
- El modo **Explorar** recorre la red completa sin tiempo ni castigos, para conocerla con calma.

> Son interacciones *candidatas*, predichas *in silico* a partir del patrón de expresión. No han sido validadas experimentalmente.

> Las secuencias AUCG que se ven en pantalla (5 bases en los miRNA y 10 en los mRNA) son **aleatorias**: se generan en cada partida y solo representan visualmente que cada molécula es un RNA. No son las secuencias reales de Añañuca. Lo que sí viene de los datos son las parejas, los nombres de los miRNA y mRNA, y sus valores de expresión (log2FC y padj).

## La idea detrás: miRTwin

Argonaute también muestra, de forma divulgativa, lo que busca representar **miRTwin**: predecir qué miRNA regula a qué mRNA. En la célula, esa búsqueda la hace la proteína Argonauta. Carga un miRNA, recorre el citoplasma buscando un mRNA complementario y, cuando lo encuentra, lo corta. En plantas, AGO1 conserva su miRNA después de cortar un blanco y puede seguir buscando otros; en el juego, después de una pareja correcta, el miRNA sigue cargado.

Otros elementos del juego también tienen base biológica:

- **Imitadores de blanco** (`???`): RNA señuelo que secuestran miRNA. Parecen mRNA, pero si los tocas con un miRNA cargado, te lo quitan. Cada tanto parpadean en violeta y se delatan.
- **Ribonucleasas**: enzimas que degradan RNA. Si llevas un miRNA y estás cerca, te persiguen.
- **Co-regulación**: cortar un mRNA regulado por varios miRNA da un punto extra.
- **Expresión**: los mRNA con mayor cambio de expresión aparecen más seguido en el mapa.

La pantalla **Información** explica cada uno de estos elementos con un lenguaje más formal, con su base biológica y referencias a artículos científicos (un clic en una referencia abre su DOI).

## Cómo jugar

| Tecla | Acción |
|---|---|
| Flechas o WASD (se elige en la configuración) | Mover la Argonauta |
| B / Shift | Turbo |
| Espacio | Lanzar el miRNA cargado (sale hacia atrás de la dirección en que avanzas) |
| Esc | Pausa (reanudar, reiniciar, menú principal o salir) |
| R | Reiniciar la partida |
| Mouse | Explorar el panel de la red y elegir en los menús |

**En el celular** (modo **Táctil** de la configuración): la red sigue siempre a la vista a la izquierda, y bajo ella queda el joystick que mueve la Argonauta. Abajo a la derecha están los botones **Turbo** y **Lanzar**. Tocar la red la abre en grande (con las fichas de cada nodo) y pausa el juego. El botón **II** pausa, y tocar el área de juego avanza el tutorial o inicia otra partida al terminar. Conviene jugar con el celular en horizontal.

- Toca un **miRNA** (naranja, secuencia corta) para cargarlo. Al cargarlo, siempre queda uno de sus blancos cerca de ti.
- Con un miRNA cargado, toca uno de sus **mRNA blanco** (azul, secuencia larga). Los blancos brillan con un anillo dorado (más tenue si esa pareja ya la hiciste en la partida) y, salvo en Difícil, una flecha dorada en el borde de la pantalla apunta a los que están fuera de la vista.
- Pareja correcta: **+1** (+1 extra si el mRNA está co-regulado). Cada 3 aciertos seguidos sube el **combo** (hasta ×4).
- Pareja incorrecta: **−1** y se corta la racha.
- Completa todos los blancos de un miRNA para ganar una **medalla** y **+20 s**.
- La primera partida empieza con un tutorial corto.

### Dificultades

| | Red | Pista (anillo dorado) | Enemigos | Tiempo |
|---|---|---|---|---|
| **Fácil** | 7 miRNA conectados entre sí, con 2 a 5 blancos cada uno | Siempre | Ninguno | 150 s |
| **Medio** | 15 miRNA conectados (hasta 12 blancos) | A los 3 s de cargar el miRNA | 1 imitador y 1 ribonucleasa | 120 s |
| **Difícil** | La red completa (250 parejas) | Siempre, sin flechas | 2 imitadores y 2 ribonucleasas; un error resta 3 s | 120 s |
| **Explorar** | La red completa | Siempre | Ninguno, sin castigos | Sin límite |

En Fácil y Medio la red cambia en cada partida, pero siempre es un trozo conectado de la red real de Añañuca.

### Configuración

El engranaje de la esquina inferior derecha del menú abre la configuración: volumen, silencio, idioma (**español** o **inglés**) y controles (**WASD**, **flechas** o **táctil**, con joystick y botones en pantalla). Tu elección se recuerda para la próxima vez.

## Dónde jugar

- **En el navegador:** <https://agenslab.github.io/Argonaute/> 
- **En tu computador:** abre el proyecto con [Godot](https://godotengine.org/) 4.8 y presiona **F5**.

## Desarrollado por

- Gabriel Cabas ([GabrielCabas](https://github.com/GabrielCabas))
- Felipe Gómez ([Felipe1401](https://github.com/Felipe1401))
- Estefanía Jara ([Estefijara](https://github.com/Estefijara))

## Música por

- Gabriel Cabas ([GabrielCabas](https://github.com/GabrielCabas))
