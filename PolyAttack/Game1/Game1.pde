// Cool Game
// Written by Jordan Wang
// Written on Feb 5,2025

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

void setup() {
  size(500, 500);
}

void draw() {
  playerX += keys[0]+keys[3];
  playerY += keys[1]+keys[2];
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
  background(200);
  if (mousePressed && mouseButton == LEFT && millis() - lastShot > 500){
    lastShot = millis();
    laserX.append(playerX);
    laserY.append(playerY);
    laserDx.append(cos(-atan2(mouseX-playerX+windowLeft,mouseY-playerY+windowUp)+PI));
    laserDy.append(sin(-atan2(mouseX-playerX+windowLeft,mouseY-playerY+windowUp)+PI));
  }
  for(int i = laserX.size()-1;i>=0;i--){
    laserX.set(i,laserX.get(i)+laserDx.get(i));
    laserY.set(i,laserY.get(i)+laserDy.get(i));
    if (laserX.get(i)<windowLeft || laserX.get(i) > windowRight || laserY.get(i) > windowDown || laserY.get(i) < windowUp){
      laserX.remove(i);
      laserY.remove(i);
      laserDx.remove(i);
      laserDy.remove(i);
    }else{
      rotate(0);
      translate(0,0);
      stroke(5, 176, 250);
      strokeWeight(5);
      line(laserX.get(i)-windowLeft,laserY.get(i)-windowUp,laserX.get(i)+laserDx.get(i)-windowLeft,laserY.get(i)+laserDy.get(i)-windowDown);
    }
  }
  windowMove(windowLeft, windowUp);
  windowResize(windowRight-windowLeft, windowDown-windowUp);
  stroke(0);
  strokeWeight(2);
  fill(209, 144, 4);
  translate(playerX-windowLeft,playerY-windowUp);
  rotate(-atan2(mouseX-playerX+windowLeft,mouseY-playerY+windowUp)+PI);
  quad(0,-10,-10,18,0,8,10,18);
}

void keyPressed() {
  if (key == 'a') {
    keys[0] = -2;
  }
  if (key == 's') {
    keys[1] = 2;
  }
  if (key == 'w') {
    keys[2] = -2;
  }
  if (key == 'd') {
    keys[3] = 2;
  }
}

void keyReleased() {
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
}



