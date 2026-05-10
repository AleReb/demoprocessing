# Webcam Generator - Alfareria con mano y exportacion STL

Sketch de Processing que usa una webcam para detectar una mano, convertir su contorno en marcadores visuales y usar un punto activo como herramienta de esculpido sobre una vasija 3D. La pieza gira como una rueda de alfareria y puede exportarse como archivo `.stl` para abrirlo en un slicer, Blender, Meshmixer u otro programa 3D.

## Que hace el programa

- Lee video en vivo desde la webcam.
- Detecta zonas de piel usando OpenCV en espacio de color HSB/HSV.
- Encuentra el contorno principal de la mano.
- Dibuja puntos marcadores sobre el contorno detectado.
- Usa un marcador activo rojo para modificar el radio de una vasija 3D.
- Suaviza el perfil de la pieza mientras se deforma.
- Muestra vista de webcam, mascara de deteccion y modelo 3D en la misma ventana.
- Exporta la pieza actual como archivo STL.

## Capturas de las librerias necesarias

Instala estas dos librerias desde el Contribution Manager de Processing.

### OpenCV for Processing

![OpenCV for Processing](docs/images/opencv-library.png)

### Video Library for Processing 4

![Video Library for Processing 4](docs/images/video-library.png)

## Requisitos

- Processing en Java Mode.
- Una webcam conectada y con permisos de uso.
- Libreria `Video Library for Processing 4`.
- Libreria `OpenCV for Processing`.

El sketch fue probado con Processing 4.5.2 en Windows.

## Manual de instalacion

1. Abre Processing.
2. Ve a `Sketch > Import Library... > Manage Libraries...`.
3. En la pestana `Libraries`, busca `video`.
4. Selecciona `Video Library for Processing 4` de `The Processing Foundation`.
5. Presiona `Install`.
6. En el mismo gestor, busca `openc`.
7. Selecciona `OpenCV for Processing`.
8. Presiona `Install`.
9. Cierra el Contribution Manager cuando ambas librerias esten instaladas.
10. Abre el archivo `webcam_generator/webcam_generator.pde`.
11. Ejecuta el sketch con el boton `Run`.

## Estructura recomendada para GitHub

```text
demoprocessing/
  README.md
  .gitignore
  docs/
    images/
      opencv-library.png
      video-library.png
  webcam_generator/
    webcam_generator.pde
```

## Uso

Al ejecutar el sketch se abre una ventana con:

- A la izquierda: vista de webcam con marcadores sobre la mano.
- Al centro: mascara de deteccion usada por OpenCV.
- A la derecha: vasija 3D editable.

Controles:

| Tecla | Accion |
| --- | --- |
| `S` | Exporta la pieza actual como STL |
| `R` | Reinicia la vasija |
| `Espacio` | Activa o desactiva el esculpido |

## Exportacion STL

Presiona `S` durante la ejecucion. El programa crea un archivo con nombre similar a:

```text
webcam_vase_20260510_182806.stl
```

El archivo se guarda en la carpeta del sketch. Los STL generados estan ignorados por Git mediante `.gitignore`, porque pueden ser pesados y normalmente son archivos de salida.

## Consejos para mejorar la deteccion

- Usa buena iluminacion frontal.
- Evita fondos con colores parecidos a la piel.
- Mantiene la mano completa dentro del encuadre.
- Si la mascara detecta demasiado ruido, cambia el fondo o ajusta la luz.
- Si la mano no aparece, revisa que la webcam este disponible para Processing.

## Problemas comunes

### `ColorSpace cannot be resolved to a variable`

Este sketch ya no usa `ColorSpace`. La version actual usa la API correcta de `OpenCV for Processing`:

```processing
opencv.useColor(HSB);
```

### La webcam no abre

Revisa:

- Que otra aplicacion no este usando la camara.
- Que Windows permita acceso a camara para aplicaciones de escritorio.
- Que la libreria `Video Library for Processing 4` este instalada.

### No detecta bien la mano

La deteccion actual usa un rango HSV simple para tonos de piel. Puede variar segun iluminacion, camara y color de fondo. Si hace falta, ajusta los valores de `Core.inRange()` dentro de `detectHand()`.

## Librerias usadas en el codigo

```processing
import processing.video.*;
import gab.opencv.*;
import org.opencv.core.*;
```

## Estado del proyecto

Prototipo funcional para Processing: deteccion de mano, marcadores, deformacion de vasija 3D y exportacion STL.
