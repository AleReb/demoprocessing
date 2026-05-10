import processing.video.*;
import gab.opencv.*;
import org.opencv.core.*;
import java.awt.Rectangle;

Capture cam;
OpenCV opencv;

Contour handContour;
ArrayList<PVector> handMarkers = new ArrayList<PVector>();
PVector handCenter;
PVector activeMarker;
float handArea = 0;

int profileCount = 72;
int radialSegments = 96;
float[] profileRadius = new float[profileCount];

float vesselHeight = 430;
float wheelAngle = 0;
boolean sculpting = true;
String statusText = "";

void settings() {
  size(1280, 720, P3D);
}

void setup() {
  surface.setTitle("Alfareria webcam - mano a STL");
  cam = new Capture(this, 640, 480);
  cam.start();
  opencv = new OpenCV(this, 640, 480);
  resetVessel();
  hint(ENABLE_DEPTH_TEST);
}

void draw() {
  background(18);

  if (cam.available()) {
    cam.read();
  }

  detectHand();

  if (sculpting && activeMarker != null) {
    sculptVessel(activeMarker);
  }

  drawPotteryScene();
  drawCameraPreview();
  drawHud();

  wheelAngle += 0.018;
}

void detectHand() {
  handContour = null;
  handMarkers.clear();
  handCenter = null;
  activeMarker = null;
  handArea = 0;

  opencv.loadImage(cam);
  opencv.useColor();
  opencv.flip(1);
  opencv.blur(7);

  opencv.useColor(HSB);

  Mat hueMask = new Mat();
  Mat hueMaskHigh = new Mat();
  Mat sMask = new Mat();
  Mat vMask = new Mat();

  Core.inRange(opencv.getH(), new Scalar(0), new Scalar(26), hueMask);
  Core.inRange(opencv.getH(), new Scalar(165), new Scalar(180), hueMaskHigh);
  Core.bitwise_or(hueMask, hueMaskHigh, hueMask);
  Core.inRange(opencv.getS(), new Scalar(28), new Scalar(230), sMask);
  Core.inRange(opencv.getV(), new Scalar(50), new Scalar(255), vMask);
  Core.bitwise_and(hueMask, sMask, hueMask);
  Core.bitwise_and(hueMask, vMask, hueMask);

  opencv.setGray(hueMask);
  opencv.dilate();
  opencv.dilate();
  opencv.erode();
  opencv.blur(5);
  opencv.threshold(80);

  ArrayList<Contour> contours = opencv.findContours(true, true);

  for (Contour contour : contours) {
    float area = contour.area();
    Rectangle r = contour.getBoundingBox();
    if (area > handArea && area > 2200 && r.width > 35 && r.height > 35) {
      handArea = area;
      handContour = contour.getPolygonApproximation();
      handCenter = new PVector(r.x + r.width * 0.5, r.y + r.height * 0.5);
    }
  }

  if (handContour == null) {
    return;
  }

  ArrayList<PVector> points = handContour.getPoints();
  for (int i = 0; i < points.size(); i += max(1, points.size() / 24)) {
    handMarkers.add(points.get(i).copy());
  }

  float bestDistance = 999999;
  for (PVector p : points) {
    float distanceToWheel = abs(p.x - cam.width * 0.5);
    if (distanceToWheel < bestDistance) {
      bestDistance = distanceToWheel;
      activeMarker = p.copy();
    }
  }
}

void sculptVessel(PVector marker) {
  int row = round(map(marker.y, 40, cam.height - 35, 0, profileCount - 1));
  row = constrain(row, 0, profileCount - 1);

  float desiredRadius = map(abs(marker.x - cam.width * 0.5), 20, cam.width * 0.45, 45, 190);
  desiredRadius = constrain(desiredRadius, 42, 205);

  int brush = 5;
  for (int i = row - brush; i <= row + brush; i++) {
    if (i < 0 || i >= profileCount) {
      continue;
    }

    float distance = abs(i - row) / float(brush + 1);
    float falloff = cos(distance * HALF_PI);
    profileRadius[i] = lerp(profileRadius[i], desiredRadius, 0.055 * falloff);
  }

  smoothProfile();
}

void smoothProfile() {
  float previous = profileRadius[0];
  for (int i = 1; i < profileRadius.length - 1; i++) {
    float current = profileRadius[i];
    profileRadius[i] = previous * 0.16 + current * 0.68 + profileRadius[i + 1] * 0.16;
    previous = current;
  }
}

void resetVessel() {
  for (int i = 0; i < profileCount; i++) {
    float t = i / float(profileCount - 1);
    float belly = sin(t * PI) * 42;
    float neck = smoothstep(0.66, 1.0, t) * 38;
    float foot = (1.0 - smoothstep(0.0, 0.18, t)) * 18;
    profileRadius[i] = 92 + belly - neck - foot;
  }
}

float smoothstep(float edge0, float edge1, float x) {
  float t = constrain((x - edge0) / (edge1 - edge0), 0, 1);
  return t * t * (3 - 2 * t);
}

void drawPotteryScene() {
  pushMatrix();
  translate(width * 0.62, height * 0.55, -130);
  rotateX(-PI / 7);
  rotateY(wheelAngle);

  lights();
  ambientLight(45, 45, 45);
  directionalLight(230, 220, 205, -0.3, -0.7, -0.5);

  noStroke();
  fill(194, 118, 74);
  drawVesselMesh();

  stroke(255, 170);
  strokeWeight(1);
  noFill();
  drawProfileRings();

  fill(120);
  noStroke();
  pushMatrix();
  translate(0, vesselHeight * 0.54, 0);
  cylinder(230, 18, 80);
  popMatrix();

  popMatrix();
}

void drawVesselMesh() {
  for (int i = 0; i < profileCount - 1; i++) {
    beginShape(QUAD_STRIP);
    for (int j = 0; j <= radialSegments; j++) {
      PVector a = vertexFor(i, j % radialSegments);
      PVector b = vertexFor(i + 1, j % radialSegments);
      normal(a.x, 0, a.z);
      vertex(a.x, a.y, a.z);
      normal(b.x, 0, b.z);
      vertex(b.x, b.y, b.z);
    }
    endShape();
  }
}

void drawProfileRings() {
  for (int i = 0; i < profileCount; i += 6) {
    beginShape();
    for (int j = 0; j <= radialSegments; j++) {
      PVector p = vertexFor(i, j % radialSegments);
      vertex(p.x, p.y, p.z);
    }
    endShape();
  }
}

PVector vertexFor(int row, int segment) {
  float t = row / float(profileCount - 1);
  float angle = TWO_PI * segment / float(radialSegments);
  float r = profileRadius[row];
  float y = map(t, 0, 1, -vesselHeight * 0.5, vesselHeight * 0.5);
  return new PVector(cos(angle) * r, y, sin(angle) * r);
}

void cylinder(float radius, float h, int segments) {
  beginShape(QUAD_STRIP);
  for (int i = 0; i <= segments; i++) {
    float a = TWO_PI * i / float(segments);
    float x = cos(a) * radius;
    float z = sin(a) * radius;
    vertex(x, -h * 0.5, z);
    vertex(x, h * 0.5, z);
  }
  endShape();
}

void drawCameraPreview() {
  hint(DISABLE_DEPTH_TEST);
  camera();
  noLights();

  noFill();
  stroke(200);
  rect(10, 10, 320, 240);

  pushMatrix();
  translate(330, 10);
  scale(-1, 1);
  image(cam, 0, 0, 320, 240);
  popMatrix();

  image(opencv.getOutput(), 340, 10, 320, 240);
  drawHandOverlay(10, 10, 0.5);

  fill(255);
  textSize(14);
  text("Webcam + marcadores", 16, 26);
  text("Mascara", 346, 26);

  hint(ENABLE_DEPTH_TEST);
}

void drawHandOverlay(float x, float y, float scaleFactor) {
  if (handContour == null) {
    return;
  }

  stroke(40, 230, 170);
  strokeWeight(2);
  noFill();
  beginShape();
  for (PVector p : handContour.getPoints()) {
    vertex(x + p.x * scaleFactor, y + p.y * scaleFactor);
  }
  endShape(CLOSE);

  noStroke();
  fill(40, 230, 170);
  for (PVector p : handMarkers) {
    ellipse(x + p.x * scaleFactor, y + p.y * scaleFactor, 7, 7);
  }

  if (activeMarker != null) {
    fill(255, 70, 50);
    ellipse(x + activeMarker.x * scaleFactor, y + activeMarker.y * scaleFactor, 15, 15);
  }
}

void drawHud() {
  hint(DISABLE_DEPTH_TEST);
  camera();
  noLights();

  fill(255);
  textSize(16);
  text("S: exportar STL   R: reiniciar   Espacio: activar/desactivar esculpido", 14, height - 50);

  String handText = activeMarker == null ? "Mano: no detectada" : "Mano: detectada / marker activo";
  text(handText + "   Esculpido: " + (sculpting ? "ON" : "OFF"), 14, height - 26);

  if (statusText.length() > 0) {
    text(statusText, 14, height - 74);
  }

  hint(ENABLE_DEPTH_TEST);
}

void keyPressed() {
  if (key == 's' || key == 'S') {
    exportSTL();
  } else if (key == 'r' || key == 'R') {
    resetVessel();
    statusText = "Pieza reiniciada";
  } else if (key == ' ') {
    sculpting = !sculpting;
  }
}

void exportSTL() {
  String fileName = "webcam_vase_" + year() + nf(month(), 2) + nf(day(), 2) + "_" + nf(hour(), 2) + nf(minute(), 2) + nf(second(), 2) + ".stl";
  PrintWriter out = createWriter(fileName);
  out.println("solid webcam_vase");

  for (int i = 0; i < profileCount - 1; i++) {
    for (int j = 0; j < radialSegments; j++) {
      PVector a = vertexFor(i, j);
      PVector b = vertexFor(i + 1, j);
      PVector c = vertexFor(i + 1, (j + 1) % radialSegments);
      PVector d = vertexFor(i, (j + 1) % radialSegments);
      writeFacet(out, a, b, c);
      writeFacet(out, a, c, d);
    }
  }

  PVector bottomCenter = new PVector(0, -vesselHeight * 0.5, 0);
  PVector topCenter = new PVector(0, vesselHeight * 0.5, 0);
  for (int j = 0; j < radialSegments; j++) {
    writeFacet(out, bottomCenter, vertexFor(0, (j + 1) % radialSegments), vertexFor(0, j));
    writeFacet(out, topCenter, vertexFor(profileCount - 1, j), vertexFor(profileCount - 1, (j + 1) % radialSegments));
  }

  out.println("endsolid webcam_vase");
  out.flush();
  out.close();
  statusText = "STL exportado: " + fileName;
  println(statusText);
}

void writeFacet(PrintWriter out, PVector a, PVector b, PVector c) {
  PVector normal = PVector.sub(b, a).cross(PVector.sub(c, a));
  if (normal.magSq() > 0) {
    normal.normalize();
  }

  out.println("  facet normal " + normal.x + " " + normal.y + " " + normal.z);
  out.println("    outer loop");
  writeVertex(out, a);
  writeVertex(out, b);
  writeVertex(out, c);
  out.println("    endloop");
  out.println("  endfacet");
}

void writeVertex(PrintWriter out, PVector p) {
  out.println("      vertex " + p.x + " " + p.y + " " + p.z);
}

void captureEvent(Capture c) {
  c.read();
}
