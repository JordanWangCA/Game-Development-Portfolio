// Cool Game
// Written by Jordan Wang
// Written on Feb 5,2025

// Global Variables
float playerX = 950;
float playerY = 450;
int windowLeft = 700;
int windowRight = 1200;
int windowUp = 200;
int windowDown = 700;
int[] keys = {0, 0, 0, 0};
int lastShot = 0;
FloatList laserX = new FloatList();
FloatList laserY = new FloatList();
FloatList laserDx = new FloatList();
FloatList laserDy = new FloatList();

// Runs once at run time
void setup() {
  size(500, 500);
} // End of function

// Runs continuously every frame
void draw() {
  // Process player movements
  playerX += keys[0]+keys[3];
  playerY += keys[1]+keys[2];
  // Prevent player from going off the window
  if (playerX<windowLeft){
    playerX = windowLeft;
  }
  if (playerX>windowRight){
    playerX = windowRight;
  }
  if (playerY<windowUp){
    playerY = windowUp;
  }
  if (playerY>windowDown){
    playerY = windowDown;
  }
  background(200); // Grey background
  // Shoots laser
  if (mousePressed && mouseButton == LEFT && millis() - lastShot > 1000){
    lastShot = millis();
    laserX.append(playerX); // Spawn laser at player location
    laserY.append(playerY);
    laserDx.append(sin(atan2(mouseX-playerX+windowLeft,mouseY-playerY+windowUp))); // Determines which direction the lasers will move in
    laserDy.append(cos(atan2(mouseX-playerX+windowLeft,mouseY-playerY+windowUp)));
  }
  // Process each laser
  for(int i = laserX.size()-1;i>=0;i--){
    laserX.set(i,laserX.get(i)+laserDx.get(i)*2);
    laserY.set(i,laserY.get(i)+laserDy.get(i)*2);
    if (laserX.get(i)<windowLeft || laserX.get(i) > windowRight || laserY.get(i) > windowDown || laserY.get(i) < windowUp){ // Delete laser
      if (laserX.get(i)<windowLeft){
        windowLeft -= 50;
      }
      if (laserX.get(i) > windowRight){
        windowRight += 50;
      }
      if (laserY.get(i) > windowDown){
        windowUp -= 50;
      }
      if (laserY.get(i) < windowUp){
        windowDown += 50;
      }
      laserX.remove(i);
      laserY.remove(i);
      laserDx.remove(i);
      laserDy.remove(i);
    }else{ // Render Laser
      rotate(0);
      translate(0,0);
      strokeWeight(6);
      stroke(5,150,255);
      line(laserX.get(i)-windowLeft,laserY.get(i)-windowUp,laserX.get(i)+laserDx.get(i)*15-windowLeft,laserY.get(i)+laserDy.get(i)*15-windowUp);
      stroke(5, 176, 250);
      strokeWeight(3);
      line(laserX.get(i)-windowLeft,laserY.get(i)-windowUp,laserX.get(i)+laserDx.get(i)*15-windowLeft,laserY.get(i)+laserDy.get(i)*15-windowUp);
    }
  }
  // Process window location
  windowMove(windowLeft, windowUp);
  windowResize(windowRight-windowLeft, windowDown-windowUp);
  // Render Player
  stroke(0);
  strokeWeight(2);
  fill(209, 144, 4);
  translate(playerX-windowLeft,playerY-windowUp);
  rotate(-atan2(mouseX-playerX+windowLeft,mouseY-playerY+windowUp)+PI);
  quad(0,-10,-10,18,0,8,10,18);
} // End of function

// Detects when key down
void keyPressed() {
  // Checks for ASWD movement
  if (key == 'a') {
    keys[0] = -1;
  }
  if (key == 's') {
    keys[1] = 1;
  }
  if (key == 'w') {
    keys[2] = -1;
  }
  if (key == 'd') {
    keys[3] = 1;
  }
} // End of function

// Detects when key up
void keyReleased() {
  // Checks for ASWD movement
  if (key == 'a') {
    keys[0] = 0;
  }
  if (key == 's') {
    keys[1] = 0;
  }
  if (key == 'w') {
    keys[2] = 0;
  }
  if (key == 'd') {
    keys[3] = 0;
  }
} // End of function





