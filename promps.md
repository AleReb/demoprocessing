# Recomendaciones y prompts para recrear el proyecto con vibe coding

Este archivo sirve como guia para pedirle a una IA generativa que recree, mejore o extienda este proyecto. El objetivo es mantener el espiritu del prototipo: un sketch de Processing que usa webcam, detecta una mano con OpenCV, convierte el movimiento en una herramienta de esculpido sobre una vasija 3D giratoria y permite exportar el resultado como STL.

## Resumen del proyecto

Construye un proyecto en Processing Java Mode llamado `webcam_generator`. Debe abrir una ventana 3D, leer video desde la webcam, detectar la mano mediante OpenCV, dibujar marcadores sobre su contorno y usar un marcador activo para modificar el perfil radial de una vasija. La vasija debe rotar como una rueda de alfareria y exportarse como archivo `.stl` cuando el usuario presione `S`.

Librerias necesarias:

- `processing.video.*`
- `gab.opencv.*`
- `org.opencv.core.*`

Estructura minima esperada:

- `webcam_generator/webcam_generator.pde`

Archivos opcionales recomendados:

- `README.md` para documentar instalacion, uso y problemas comunes.
- `.gitignore` para excluir archivos STL generados y temporales.
- `docs/images/` si se quieren guardar capturas de instalacion o referencia.

## Prompt maestro para recrear el proyecto

Usa este prompt si quieres reconstruir el proyecto desde cero:

```text
Crea un sketch completo en Processing 4 Java Mode llamado webcam_generator. El sketch debe usar Video Library for Processing 4 para leer una webcam de 640x480 y OpenCV for Processing para detectar una mano con una mascara HSV/HSB de tonos de piel. Dibuja tres zonas en una ventana P3D de 1280x720: vista de webcam con marcadores de mano, mascara de deteccion y una vasija 3D editable.

La vasija debe estar definida por un perfil radial de varias filas y segmentos circulares. Debe girar continuamente como una rueda de alfareria. Usa el contorno principal de la mano para generar puntos marcadores y selecciona un marcador activo rojo. Ese marcador debe modificar el radio de la vasija segun su posicion X e Y en la camara. Agrega suavizado del perfil para que la forma no quede irregular.

Incluye controles: S exporta la pieza actual como STL ASCII, R reinicia la vasija y espacio activa o desactiva el esculpido. Incluye HUD con estado de deteccion, estado de esculpido y mensajes de exportacion. El codigo debe ser claro, autocontenido y compatible con Processing 4.
```

## Prompts por modulo

### Deteccion de mano

```text
Mejora la funcion detectHand() de un sketch Processing que usa OpenCV for Processing. La funcion debe detectar la mano de forma mas estable usando HSB/HSV, operaciones morfologicas, filtros por area y bounding box. Mantiene variables como handContour, handMarkers, handCenter, activeMarker y handArea. Evita dependencias nuevas y conserva compatibilidad con Processing 4.
```

### Esculpido de la vasija

```text
Implementa o mejora una funcion sculptVessel(PVector marker) para deformar una vasija 3D en Processing. La vasija esta representada por float[] profileRadius, profileCount, radialSegments y vesselHeight. La posicion Y del marcador elige la fila del perfil y la distancia X al centro de la camara define el radio deseado. Usa una brocha con falloff suave y aplica smoothProfile() para evitar saltos.
```

### Malla 3D

```text
Crea funciones para dibujar una vasija 3D en Processing P3D desde un perfil radial. Usa QUAD_STRIP, normales basicas, anillos de referencia y una base circular que simule una rueda de alfareria. Debe existir una funcion vertexFor(row, segment) que retorne un PVector con la posicion 3D de cada vertice.
```

### Exportacion STL

```text
Agrega exportacion STL ASCII a una malla de revolucion en Processing. Recorre las filas del perfil y los segmentos radiales, escribe dos triangulos por cuadrilatero, agrega tapas superior e inferior, calcula normales con producto cruz y guarda el archivo con timestamp. El control debe activarse con la tecla S.
```

### Documentacion

```text
Escribe un README en espanol para un proyecto Processing llamado Webcam Generator. Debe explicar que hace, requisitos, instalacion de Video Library for Processing 4 y OpenCV for Processing, estructura del repositorio, controles, exportacion STL, consejos para mejorar la deteccion y problemas comunes.
```

## Recomendaciones para mejorar el proyecto

1. Agregar calibracion interactiva de color de piel.
   En vez de usar rangos fijos en `Core.inRange()`, permite que el usuario haga clic sobre la mano para capturar valores HSB promedio y ajustar tolerancias.

2. Separar la vista de mascara real de la imagen procesada.
   Actualmente `opencv.getOutput()` depende del estado interno de OpenCV. Una mejora seria guardar y renderizar explicitamente la mascara final para depuracion.

3. Mejorar el marcador activo.
   El marcador actual se elige por cercania horizontal al centro de la camara. Puede mejorarse usando el punto mas alto, la punta del dedo indice, convex hull o convexity defects.

4. Agregar controles de sensibilidad.
   Usa teclas para modificar tamano de brocha, intensidad de esculpido, suavizado, radio minimo y radio maximo durante la ejecucion.

5. Evitar vibracion del esculpido.
   Aplica suavizado temporal al `activeMarker` con `lerp()` entre la posicion anterior y la nueva.

6. Crear modos de esculpido.
   Agrega modo empujar, modo tirar, modo suavizar y modo congelar perfil. Se pueden controlar con teclas numericas.

7. Mejorar la geometria del STL.
   Verifica orientacion de normales, escala en milimetros, grosor de pared y piezas cerradas para impresion 3D.

8. Agregar guardado de presets.
   Permite guardar y cargar `profileRadius` como JSON o CSV para continuar una pieza sin depender solo del STL exportado.

9. Modularizar el sketch.
   Si el archivo crece, separa responsabilidades en pestanas de Processing: deteccion, vasija, exportacion, interfaz y utilidades.

10. Mejorar la experiencia visual.
    Agrega materiales, luces mas claras, sombra simple, indicadores de eje y una vista lateral del perfil para entender mejor la deformacion.

## Tips para pedir cambios a una IA

- Pide cambios pequenos y verificables: una funcion, un control o una mejora visual por vez.
- Menciona siempre que el entorno es `Processing 4 Java Mode`.
- Indica que no debe reemplazar las librerias base salvo que sea necesario.
- Pide que conserve los controles existentes: `S`, `R` y `Espacio`.
- Pide que explique cualquier nuevo parametro configurable.
- Si algo falla, pega el error completo de Processing y pide una correccion puntual.
- Si la deteccion de mano es mala, describe iluminacion, fondo, camara y color de piel aproximado.
- Si el STL no abre bien, pide revisar orientacion de triangulos, tapas, normales y escala.

## Prompt para evolucionar la version actual

```text
Tengo un sketch de Processing 4 que usa webcam, OpenCV, deteccion de mano, una vasija 3D generada por perfil radial y exportacion STL. Quiero mejorar la version actual sin reescribir todo. Lee el codigo existente, conserva sus nombres principales cuando sea razonable y aplica cambios incrementales. Prioriza estabilidad de deteccion, suavizado del marcador activo, controles de sensibilidad y exportacion STL confiable.
```

## Checklist de calidad

- El sketch compila en Processing 4.
- La webcam abre y muestra imagen.
- La mascara de deteccion permite depurar si la mano esta siendo detectada.
- El contorno principal ignora ruido pequeno.
- El marcador activo se dibuja en rojo.
- La vasija se deforma de forma gradual.
- `R` reinicia la pieza.
- `Espacio` pausa o reactiva el esculpido.
- `S` exporta un STL con nombre unico.
- El README explica instalacion, uso y problemas comunes.
