# Argonaute

<p align="center">
  <img src="docs/titulo.gif" alt="Argonauta: título del juego en pixel art" width="880">
</p>

**Un juego en pixel art para explorar de forma interactiva la red de regulación miRNA–mRNA de Añañuca.**

Argonaute convierte una red de regulación génica en un mapa que se recorre jugando. El jugador es una proteína Argonauta dentro de una célula vegetal: captura microRNAs (miRNAs) y busca sus RNA mensajeros (mRNAs) blanco. Cada pareja correcta enciende una conexión en el panel de la red. Así, mientras juega, el jugador va armando y descubriendo la red de regulación de Añañuca.

## Lo más importante: la red de Añañuca

La red que se juega **no es inventada**. Es una red de regulación real, generada *in silico* a partir de **datos propios de Añañuca**. Contiene 250 parejas candidatas miRNA → mRNA, elegidas porque su expresión va en sentido inverso: cuando el miRNA sube, su mRNA blanco baja, y al revés.

- Cada miRNA del juego (`miR-…`) es un miRNA identificado en Añañuca.
- Cada mRNA (`DN…`) es un transcrito ensamblado con Trinity a partir de los datos de RNA-seq de Añañuca.
- El panel izquierdo muestra la red completa. Mientras juegas se resaltan el miRNA que llevas cargado, sus blancos y las parejas que ya encontraste. Cuando completas todos los blancos de un miRNA, ese miRNA recibe una medalla.

El objetivo es **ver e interactuar con la red de regulación de Añañuca** de una forma más intuitiva que una tabla o un grafo estático.

> Nota: son interacciones *candidatas*, predichas *in silico* a partir del patrón de expresión. No han sido validadas experimentalmente.

## Divulgación: la idea detrás de miRTwin

Argonaute también sirve para mostrar, de forma divulgativa, lo que busca representar **miRTwin**: predecir qué miRNA regula a qué mRNA. En la célula, esa búsqueda la hace la proteína Argonauta. Carga un miRNA, recorre el citoplasma buscando un mRNA complementario y, cuando lo encuentra, lo corta. En plantas, AGO1 conserva su miRNA después de cortar un blanco, así que puede seguir buscando otros. El juego reproduce esa mecánica: después de una pareja correcta, el miRNA sigue cargado.

El juego prioriza la diversión y la intuición por sobre el detalle molecular. Las secuencias que se ven en pantalla (A, U, C, G) son decorativas y aleatorias. Lo que define una pareja correcta es la red de Añañuca.

## Cómo jugar

| Tecla | Acción |
|---|---|
| Flechas | Mover la Argonauta |
| B / Shift | Turbo |
| Espacio | Lanzar el miRNA cargado (sale hacia atrás de la dirección en que avanzas) |
| Esc | Pausa (reanudar, reiniciar o salir) |
| R | Reiniciar la partida |

- Toca un **miRNA** (naranja, secuencia corta) para cargarlo.
- Con un miRNA cargado, toca uno de sus **mRNA blanco** (azul, secuencia larga). Los blancos brillan con un anillo dorado.
- Pareja correcta: **+1**. Pareja incorrecta: **−1**.
- Completa todos los blancos de un miRNA para ganar una **medalla** y **+20 s**.
- Cada partida dura 2 minutos.

## Cómo ejecutarlo

1. Instala [Godot](https://godotengine.org/) 4 (el proyecto está configurado con la versión 4.8).
2. Abre la carpeta del repositorio desde el gestor de proyectos de Godot (`project.godot`).
3. Presiona **F5**. El juego parte en la pantalla de inicio.

## Estructura

```
Argonaute/
├── project.godot
├── data/
│   └── top250_inverse_plant_miRNA_mRNA_pairs.tsv   # la red de Añañuca
├── scenes/
│   ├── inicio.tscn          # escena principal: pantalla de inicio
│   └── main.tscn            # la partida
├── scripts/
│   ├── main.gd              # lógica del juego
│   ├── grafo.gd             # panel con la red miRNA ⇄ mRNA
│   ├── inicio.gd            # pantalla de inicio y menú de pausa
│   └── arte/                # todo el pixel art, dibujado con código
│       ├── argonauta.gd
│       ├── fuente_pixel.gd
│       └── fondo.gd
└── docs/
    └── titulo.gif           # imagen de este README
```

| Archivo | Contenido |
|---|---|
| `data/top250_inverse_plant_miRNA_mRNA_pairs.tsv` | La red de Añañuca: parejas miRNA–mRNA con su log2FC, padj y dirección de expresión |
| `scripts/main.gd` | El juego: mapa, movimiento, colisiones, puntaje, medallas, animaciones y pausa |
| `scripts/grafo.gd` | Panel con la red miRNA ⇄ mRNA, que se va iluminando durante la partida |
| `scripts/inicio.gd` | Pantalla de inicio y menú de pausa |
| `scripts/arte/argonauta.gd` | Sprite pixel art de la Argonauta (dos cuadros animados) |
| `scripts/arte/fuente_pixel.gd` | Fuente pixel art de 3×5 para las secuencias y los textos del menú |
| `scripts/arte/fondo.gd` | Fondo pixel art de una célula vegetal: pared celular, vacuola, cloroplastos, mitocondrias, retículo y ribosomas |

Para usar otra red, deja en `data/` un TSV con las columnas `miRNA` y `target_gene`, y actualiza `ARCHIVO_PAREJAS` en `scripts/main.gd`.

Todo el arte del juego se dibuja con código: no usa imágenes externas.
