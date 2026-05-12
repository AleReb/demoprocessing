# Prompts y recomendaciones para recrear el proyecto con vibe coding

Este archivo sirve como guia para recrear, mejorar o extender el proyecto usando una IA generativa. Esta basado en el objetivo original documentado en `docs/ChatGPT.pdf`: crear en Processing una experiencia donde la webcam detecta la mano, esa mano manipula una vasija 3D procedural y la pieza puede exportarse como archivo 3D.

La idea central no es pedir "un codigo cualquiera", sino guiar a la IA por etapas para llegar a un prototipo estable: camara, deteccion, geometria, interaccion y exportacion.

## Objetivo del proyecto

Crear un sketch en `Processing 4 Java Mode` llamado `webcam_generator` que:

- Use la webcam como entrada visual.
- Detecte la mano con `OpenCV for Processing`.
- Dibuje marcadores sobre el contorno detectado.
- Use un marcador activo para modificar una vasija 3D.
- Genere la vasija como una malla de revolucion a partir de un perfil radial.
- Permita reiniciar, pausar el esculpido y exportar la pieza.
- Guarde un archivo `.stl` real desde Processing, sin depender de conversion manual en Blender.

## Estructura minima

La estructura minima para recrear el proyecto es:

```text
webcam_generator/
  webcam_generator.pde
```

Archivos opcionales recomendados:

- `README.md` para explicar instalacion, uso, controles y problemas comunes.
- `.gitignore` para excluir STL, OBJ y archivos temporales generados.
- `docs/images/` para capturas de instalacion o documentacion visual.
- `docs/ChatGPT.pdf` como registro del proceso inicial de vibe coding.

## Librerias base

Usar estas librerias:

```processing
import processing.video.*;
import gab.opencv.*;
import org.opencv.core.*;
import java.awt.Rectangle;
```

Evitar agregar librerias nuevas salvo que haya una razon clara. En el chat base se mencionan `Toxiclibs`, `Shapes3D`, MediaPipe y conversion con Blender, pero para este proyecto conviene mantener una version autocontenida en Processing 4 con exportacion STL manual.

## Prompt maestro

Usa este prompt para recrear el proyecto desde cero:

```text
Crea un proyecto en Processing 4 Java Mode llamado webcam_generator. Debe contener un sketch principal webcam_generator.pde que use Video Library for Processing 4 y OpenCV for Processing.

El sketch debe abrir una ventana P3D de 1280x720, leer una webcam de 640x480, detectar una mano usando una mascara HSB/HSV, encontrar el contorno principal, dibujar marcadores sobre ese contorno y seleccionar un marcador activo rojo.

Construye una vasija 3D procedural como una malla de revolucion. Usa un arreglo float[] profileRadius para definir el radio de varias filas verticales y radialSegments para los segmentos circulares. La vasija debe girar como una rueda de alfareria. El marcador activo debe modificar el perfil de la vasija: la posicion Y elige la altura afectada y la distancia X al centro de la camara define el radio deseado. Usa una brocha con falloff y suavizado del perfil.

Incluye una interfaz simple con tres zonas: vista de webcam con marcadores, mascara de deteccion y modelo 3D. Agrega HUD con estado de mano detectada, estado de esculpido y mensajes de exportacion.

Controles obligatorios: S exporta un STL ASCII real, R reinicia la vasija y Espacio activa o desactiva el esculpido. La exportacion debe escribir el STL manualmente con PrintWriter, triangulos, normales calculadas y tapas superior e inferior. No uses beginRaw como si fuera STL y no dependas de Toxiclibs.
```

## Flujo recomendado de vibe coding

Pide el proyecto en etapas. Esto evita que la IA mezcle conceptos o entregue una exportacion falsa.

1. Camara funcionando.
   Primero confirma que `Capture` abre la webcam y dibuja la imagen.

2. Deteccion de mano.
   Agrega OpenCV, mascara HSB/HSV, contornos, filtro por area y bounding box.

3. Jarron procedural sin mano.
   Genera una vasija con `profileRadius`, `radialSegments`, `vertexFor()` y rotacion.

4. Conexion mano a esculpido.
   Usa el marcador activo para deformar el perfil con brocha suave.

5. Exportacion real.
   Escribe STL ASCII manualmente. Verifica que el archivo se guarde en la carpeta del sketch.

6. Mejoras.
   Agrega calibracion, sensibilidad, suavizado temporal, modos de esculpido y mejor geometria para impresion.

## Lecciones importantes del PDF

- OpenCV por contornos es suficiente para prototipo, pero no detecta dedos con precision.
- MediaPipe seria mejor para tracking avanzado, pero agrega complejidad.
- `beginRaw()` puede exportar geometria visible como OBJ o fallar segun el renderer; no debe presentarse como exportacion STL.
- `PShape.save()` y APIs similares pueden ser inestables o no existir como se espera en Processing 4.
- Toxiclibs puede servir para STL, pero puede tener problemas de compatibilidad en Processing 4.
- Para este proyecto es mas confiable escribir el STL manualmente con `PrintWriter`.
- Un STL imprimible debe tener malla cerrada, tapas, normales coherentes y evitar agujeros.
- Una superficie sin grosor puede verse bien en pantalla pero fallar en un slicer.

## Prompts por modulo

### Camara

```text
Implementa en Processing 4 una captura de webcam con Video Library for Processing 4. Usa Capture a 640x480 dentro de una ventana P3D de 1280x720. La camara debe iniciar en setup(), actualizarse solo cuando cam.available() sea true y mostrarse como preview en la interfaz.
```

### Deteccion de mano

```text
Mejora la funcion detectHand() de un sketch Processing que usa OpenCV for Processing. Debe cargar la imagen de la webcam, espejarla si hace falta, convertir a HSB/HSV, crear una mascara de piel con Core.inRange(), limpiar ruido con blur/dilate/erode/threshold, encontrar contornos y quedarse con el contorno principal usando area y bounding box. Mantiene variables como handContour, handMarkers, handCenter, activeMarker y handArea.
```

### Marcadores

```text
Agrega marcadores visuales al contorno de la mano. Usa puntos espaciados del contorno principal y dibujalos sobre el preview de webcam. Selecciona un activeMarker en rojo para controlar la herramienta de esculpido. Si no hay mano detectada, el sketch debe seguir funcionando sin lanzar errores.
```

### Vasija 3D

```text
Crea una vasija 3D procedural en Processing P3D usando una malla de revolucion. Define profileRadius, profileCount, radialSegments y vesselHeight. Implementa vertexFor(row, segment), drawVesselMesh() y drawProfileRings(). La vasija debe tener una forma inicial organica tipo ceramica y girar lentamente como una rueda de alfareria.
```

### Esculpido

```text
Implementa sculptVessel(PVector marker). La posicion Y del marcador debe elegir una fila del perfil y la distancia X al centro de la camara debe definir el radio deseado. Usa una brocha de varias filas, falloff con coseno y lerp para deformar gradualmente. Luego aplica smoothProfile() para evitar cambios bruscos.
```

### Exportacion STL

```text
Implementa exportSTL() en Processing 4 sin librerias externas. Debe crear un archivo STL ASCII con nombre unico usando timestamp. Recorre la malla de la vasija, escribe dos triangulos por cada cuadrilatero, agrega tapa inferior y tapa superior, calcula normales con producto cruz y escribe vertex/facet con PrintWriter. Al terminar, muestra el nombre del archivo exportado en el HUD y en consola.
```

### Documentacion

```text
Escribe un README en espanol para este proyecto. Debe explicar el objetivo, requisitos, instalacion de Video Library for Processing 4 y OpenCV for Processing, como ejecutar el sketch, controles, donde quedan los STL exportados, consejos de iluminacion para detectar la mano y problemas comunes.
```

## Recomendaciones de mejora

1. Calibracion interactiva.
   Permite hacer clic sobre la mano para capturar valores HSB promedio y ajustar tolerancias.

2. Suavizado temporal del marcador.
   Guarda el marcador activo anterior y mezcla con `lerp()` para evitar vibracion.

3. Mejor seleccion del punto activo.
   Cambia la seleccion por cercania al centro por punta de dedo, punto mas alto, convex hull o convexity defects.

4. Controles de sensibilidad.
   Agrega teclas para cambiar tamano de brocha, fuerza de esculpido, suavizado, radio minimo y radio maximo.

5. Modos de esculpido.
   Crea modos para empujar, tirar, suavizar, inflar o congelar zonas del perfil.

6. Malla mas imprimible.
   Agrega grosor de pared, base solida y escala pensada en milimetros.

7. Presets.
   Guarda y carga `profileRadius` como JSON o CSV para continuar una pieza sin depender solo del STL.

8. Mejor depuracion visual.
   Muestra la mascara final real, area detectada, bounding box, centro de mano y valores HSB actuales.

9. Mejor interfaz.
   Agrega una vista lateral del perfil, estado de camara, nombre del ultimo STL y controles actuales.

10. Tracking avanzado.
    Si el proyecto crece, evaluar MediaPipe para 21 puntos de mano, gestos, pinza y control con dos manos.

## Errores que la IA debe evitar

- Decir que `beginRaw()` exporta STL real.
- Usar `PShape.save()` como solucion garantizada en Processing 4.
- Entregar exportacion OBJ cuando se pidio STL.
- Olvidar `import java.awt.Rectangle;` si usa `getBoundingBox()`.
- Crear una malla abierta sin tapas y llamarla "lista para impresion 3D".
- Reescribir todo el proyecto cuando solo se pide mejorar una funcion.
- Agregar dependencias grandes antes de confirmar que la version base funciona.

## Checklist de calidad

- El sketch compila en Processing 4.
- La webcam abre y muestra imagen.
- La mascara permite depurar la deteccion.
- El contorno principal ignora ruido pequeno.
- Los marcadores se dibujan sobre la mano.
- El marcador activo se dibuja en rojo.
- La vasija se deforma de forma gradual.
- La escena 3D mantiene rotacion y luces.
- `R` reinicia la pieza.
- `Espacio` pausa o reactiva el esculpido.
- `S` exporta un archivo `.stl` real con nombre unico.
- El STL tiene triangulos, normales y tapas superior/inferior.
- El README explica instalacion, uso y problemas comunes.

