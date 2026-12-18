# Argonaute

<p align="center">
  <img src="docs/titulo.gif" alt="Argonauta: título del juego en pixel art" width="900">
</p>

**Un juego en pixel art para explorar de forma interactiva la red de regulación miRNA–mRNA de Añañuca.**

Argonaute convierte una red de regulación génica en un mapa que se recorre jugando. El jugador es una proteína Argonauta dentro de una célula vegetal: captura microRNAs (miRNAs) y busca sus RNA mensajeros (mRNAs) blanco. Cada pareja correcta enciende una conexión en el panel de la red. Así, mientras juega, el jugador va armando y descubriendo la red de regulación de Añañuca.

## Lo más importante: la red de Añañuca

La red que se juega **no es inventada**. Es una red de regulación real, generada *in silico* a partir de **datos propios de Añañuca**: 31 miRNA, 192 mRNA y 250 parejas candidatas miRNA → mRNA, elegidas porque su expresión va en sentido inverso (cuando el miRNA sube, su mRNA blanco baja, y al revés).

- Cada miRNA del juego (`miR-…`) es un miRNA identificado en Añañuca.
- Cada mRNA (`DN…`) es un transcrito ensamblado con Trinity a partir de los datos de RNA-seq de Añañuca.
- **El panel de la red es interactivo**: pasar el mouse sobre un nodo resalta su vecindario, y un clic abre su ficha con sus blancos o reguladores, su log2FC, su padj y el sentido de la expresión.
- **Tu red se guarda entre partidas.** Cada pareja que encuentras se suma a tu red de Añañuca, que puedes recorrer completa desde el menú, en **Red descubierta**.
- El modo **Explorar** recorre la red completa sin tiempo ni castigos: sirve para presentarla con calma.
- **Español e inglés**: el engranaje de la pantalla de inicio abre la configuración, donde se elige el idioma (con banderas pixel art de Chile y del Reino Unido), el volumen y el silencio. Se recuerdan entre partidas.
- La pantalla **Información** explica, con un lenguaje más formal, cada elemento del juego (Argonauta, miRNA, mRNA blanco, corte, imitadores, ribonucleasas, co-regulación y la red de Añañuca), con su base biológica y referencias a artículos científicos. Un clic en una referencia abre su DOI.

El objetivo es **ver e interactuar con la red de regulación de Añañuca** de una forma más intuitiva que una tabla o un grafo estático.

> Nota: son interacciones *candidatas*, predichas *in silico* a partir del patrón de expresión. No han sido validadas experimentalmente.

## Divulgación: la idea detrás de miRTwin

Argonaute también sirve para mostrar, de forma divulgativa, lo que busca representar **miRTwin**: predecir qué miRNA regula a qué mRNA. En la célula, esa búsqueda la hace la proteína Argonauta. Carga un miRNA, recorre el citoplasma buscando un mRNA complementario y, cuando lo encuentra, lo corta. En plantas, AGO1 conserva su miRNA después de cortar un blanco, así que puede seguir buscando otros. El juego reproduce esa mecánica: después de una pareja correcta, el miRNA sigue cargado.

Otros elementos del juego también tienen base biológica:

- **Imitadores de blanco** (`???`): en plantas existen RNA señuelo (*target mimics*, como IPS1) que secuestran miRNA. En el juego parecen mRNA, pero si los tocas con un miRNA cargado, te lo quitan. Cada tanto parpadean en violeta y se delatan.
- **Ribonucleasas**: enzimas que degradan RNA. Si llevas un miRNA y estás cerca, te persiguen.
- **Co-regulación**: cortar un mRNA regulado por varios miRNA da un punto extra.
- **Expresión**: los mRNA con mayor |log2FC| aparecen más seguido en el mapa.

El juego prioriza la diversión y la intuición por sobre el detalle molecular. Las secuencias que se ven en pantalla (A, U, C, G) son decorativas y aleatorias. Lo que define una pareja correcta es la red de Añañuca.

## Jugar en el navegador

El proyecto trae configurada la exportación web (`export_presets.cfg`). Para publicarla en GitHub Pages en cada push a `main`:

1. Agrega el workflow `.github/workflows/web.yml`, que descarga Godot, exporta el juego y lo publica.
2. En GitHub, una sola vez: **Settings → Pages → Source: GitHub Actions**.

El juego queda en **<https://agenslab.github.io/Argonaute/>** (el enlace funciona una vez que GitHub Pages esté activado para el repositorio: requiere que el repositorio sea público o que la organización tenga un plan que incluya Pages en repositorios privados).

## Cómo jugar

| Tecla | Acción |
|---|---|
| Flechas | Mover la Argonauta |
| B / Shift | Turbo |
| Espacio | Lanzar el miRNA cargado (sale hacia atrás de la dirección en que avanzas) |
| Esc | Pausa (reanudar, reiniciar, menú principal o salir) |
| R | Reiniciar la partida |
| Mouse | Explorar el panel de la red y elegir en los menús |
| Engranaje (inicio) | Configuración: volumen, silencio e idioma |

- Toca un **miRNA** (naranja, secuencia corta) para cargarlo.
- Con un miRNA cargado, toca uno de sus **mRNA blanco** (azul, secuencia larga). Al cargar un miRNA, siempre queda uno de sus blancos pendientes cerca de ti.
- Los blancos brillan con un anillo dorado (si esa pareja ya la hiciste en la partida, el anillo es más tenue), y, salvo en Difícil, una flecha dorada en el borde de la pantalla apunta a los que están fuera de la vista.
- Pareja correcta: **+1** (+1 extra si el mRNA está co-regulado). Cada 3 aciertos seguidos sube el **combo** (hasta ×4).
- Pareja incorrecta: **−1** y se corta la racha.
- Completa todos los blancos de un miRNA para ganar una **medalla** y **+20 s**.
- La primera partida empieza con un tutorial corto.

### Dificultades

| | Red | Pista (anillo dorado) | Enemigos | Tiempo |
|---|---|---|---|---|
| **Fácil** | 7 miRNA conectados entre sí, con 2 a 5 blancos cada uno | Siempre | Ninguno | 150 s |
| **Medio** | 15 miRNA conectados (hasta 12 blancos) | A los 3 s de cargar el miRNA | 1 imitador y 1 ribonucleasa | 120 s |
| **Difícil** | La red completa (250 parejas) | A los 3 s de cargar el miRNA, sin flechas | 2 imitadores y 2 ribonucleasas; un error resta 3 s | 120 s |
| **Explorar** | La red completa | Siempre | Ninguno, sin castigos | Sin límite |

En Fácil y Medio la subred cambia en cada partida, pero siempre es un trozo conectado de la red real de Añañuca.

## Cómo ejecutarlo

1. Instala [Godot](https://godotengine.org/) 4 (el proyecto está configurado con la versión 4.8).
2. Abre la carpeta del repositorio desde el gestor de proyectos de Godot (`project.godot`).
3. Presiona **F5**. El juego parte en la pantalla de inicio.

Para exportar a mano a la web: *Proyecto → Exportar → Web* (el preset ya está configurado e incluye el TSV de la red).

## Estructura

```
Argonaute/
├── project.godot
├── export_presets.cfg              # exportación web (incluye data/*.tsv)
├── data/
│   └── top250_inverse_plant_miRNA_mRNA_pairs.tsv   # la red de Añañuca
├── scenes/
│   ├── inicio.tscn                 # escena principal: pantalla de inicio
│   ├── main.tscn                   # la partida
│   ├── red_descubierta.tscn        # tu red acumulada
│   └── informacion.tscn            # fichas formales con referencias
├── scripts/
│   ├── config.gd                   # constantes compartidas (colores, mapa, archivos)
│   ├── textos.gd                   # todos los textos del juego en español e inglés
│   ├── main.gd                     # lógica de la partida
│   ├── hud.gd                      # puntaje, objetivo, mensajes, tutorial y resumen final
│   ├── grafo.gd                    # panel interactivo con la red miRNA ⇄ mRNA
│   ├── inicio.gd                   # inicio, dificultad, configuración y pausa
│   ├── red_descubierta.gd          # pantalla con la red acumulada entre partidas
│   ├── informacion.gd              # fichas de cada elemento: biología y referencias
│   ├── autoload/
│   │   ├── ajustes.gd              # idioma, volumen y silencio (se guardan)
│   │   ├── red.gd                  # lee la red y arma la subred de cada dificultad
│   │   ├── progreso.gd             # guarda parejas descubiertas, récords y tutorial
│   │   └── sonido.gd               # efectos chiptune sintetizados con código
│   └── arte/                       # todo el pixel art, dibujado con código
│       ├── argonauta.gd
│       ├── ribonucleasa.gd
│       ├── fuente_pixel.gd
│       └── fondo.gd
└── docs/
    └── titulo.gif                  # imagen de este README
```

Para usar otra red, deja en `data/` un TSV con las columnas `miRNA`, `target_gene`, `mirna_log2FC`, `mirna_padj`, `mrna_log2FC`, `mrna_padj` y `direction`, y actualiza `ARCHIVO_PAREJAS` en `scripts/config.gd`.

Para agregar o corregir una traducción, edita `scripts/textos.gd` (cada texto es `[español, inglés]`); los textos largos de Información están en `scripts/informacion.gd`.

El progreso se guarda en `user://progreso.cfg` y la configuración en `user://ajustes.cfg` (la carpeta de datos de Godot de cada sistema; en la web, en el almacenamiento del navegador).

Todo el arte y el sonido del juego se generan con código: no usa imágenes ni audios externos.

## Desarrollado por

- Gabriel Cabas ([GabrielCabas](https://github.com/GabrielCabas))
- Felipe Gómez ([Felipe1401](https://github.com/Felipe1401))
- Estefanía Jara ([Estefijara](https://github.com/Estefijara))
