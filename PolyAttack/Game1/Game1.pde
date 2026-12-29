// Cool Game
// Written by Jordan Wang
// Written on Feb 5,2025

// Classes and variables
class Window {
  float left, right, up, down, targetLeft, targetRight, targetUp, targetDown, shrinkRate;
  Window(float l, float r, float u, float d) {
    left = l;
    right = r;
    up = u;
    down = d;
    targetLeft = l;
    targetRight = r;
    targetUp = u;
    targetDown = d;
    shrinkRate = 0.1;
  }
  void move() {
    left += (targetLeft-left)*0.15;
    right += (targetRight-right)*0.15;
    up += (targetUp-up)*0.15;
    down += (targetDown-down)*0.15;
    windowMove(int(left), int(up));
    windowResize(int(right-left), int(down-up));
  }
  void shrink() {
    targetLeft += shrinkRate;
    targetRight -= shrinkRate;
    targetUp += shrinkRate;
    targetDown -= shrinkRate;
  }
}
Window window = new Window(700, 1200, 200, 700);
class laser {
  float x, y, dx, dy, speed;
  laser(float _x, float _y, float _dx, float _dy) {
    x = _x;
    y = _y;
    dx = _dx;
    dy = _dy;
    speed = 5;
  }
  // Moves laser
  boolean move() {
    x += dx*speed;
    y += dy*speed;
    if (x<window.left || x > window.right || y > window.down || y < window.up) { // Laser hit wall
      if (x<window.left) {
        window.targetLeft -= 50;
      }
      if (x > window.right) {
        window.targetRight += 50;
      }
      if (y > window.down) {
        window.targetDown += 50;
      }
      if (y < window.up) {
        window.targetUp -= 50;
      }
      return true; // Return if laser should be deleted
    }
    return false;
  }
  // Draws laser
  void render() {
    rotate(0);
    translate(0, 0);
    strokeWeight(6);
    stroke(5, 150, 255);
    line(x-window.left, y-window.up, x+dx*15-window.left, y+dy*15-window.up);
    stroke(5, 176, 250);
    strokeWeight(3);
    line(x-window.left, y-window.up, x+dx*15-window.left, y+dy*15-window.up);
  }
}
int[] keys = {0, 0, 0, 0};
class Player {
  float x, y;
  float size = 1;
  int lastShot = -1000;
  Player(float _x, float _y) {
    x = _x;
    y = _y;
  }
  void move() {
    // Process player movements
    player.x += keys[0]+keys[3];
    player.y += keys[1]+keys[2];
    // Prevent player from going off the window
    if (player.x<window.left) {
      player.x = window.left;
    }
    if (player.x>window.right) {
      player.x = window.right;
    }
    if (player.y<window.up) {
      player.y = window.up;
    }
    if (player.y>window.down) {
      player.y = window.down;
    }
  }
  void render() {
    // Render Player
    stroke(0);
    strokeWeight(2);
    fill(209, 144, 4);
    translate(x-window.left, y-window.up);
    rotate(-atan2(mouseX-x+window.left, mouseY-y+window.up)+PI);
    quad(0, -10*size, -10*size, 18*size, 0, 8*size, 10*size, 18*size);
  }
}
Player player = new Player(950, 450);
ArrayList<laser> lasers = new ArrayList<laser>();

// Runs continuously every frame
void draw() {
  window.move();
  background(200); // Grey background
  player.move();
  if ((mousePressed && mouseButton == LEFT||keyPressed && key == ' ') && millis() - player.lastShot > 1000) { // Shoot laser
    player.lastShot = millis();
    lasers.add(new laser(player.x, player.y, sin(atan2(mouseX-player.x+window.left, mouseY-player.y+window.up)), cos(atan2(mouseX-player.x+window.left, mouseY-player.y+window.up))));
  }
  for (int i = lasers.size()-1; i>=0; i--) { // Process each laser
    if (lasers.get(i).move()) {
      lasers.remove(i); // Remove laser if laser hit wall
    } else { // Render Laser
      lasers.get(i).render();
    }
  }
  window.shrink();
  player.render();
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



