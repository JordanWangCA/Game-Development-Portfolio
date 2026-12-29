// Cool Game
// Written by Jordan Wang
// Written on Feb 5,2025

// Classes and variables
class Window {
  // Attributes
  float left, right, up, down, targetLeft, targetRight, targetUp, targetDown, shrinkRate;
  Window(float l, float r, float u, float d) {// Setup window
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
  void move() { // Moves window and adjusts window size towards target
    left += (targetLeft-left)*0.15;
    right += (targetRight-right)*0.15;
    up += (targetUp-up)*0.15;
    down += (targetDown-down)*0.15;
    windowMove(int(left), int(up));
    windowResize(int(right-left), int(down-up));
  }
  void shrink() { // Slowly shrinks the window
    targetLeft += shrinkRate;
    targetRight -= shrinkRate;
    targetUp += shrinkRate;
    targetDown -= shrinkRate;
  }
}// End of class
Window window = new Window(700, 1200, 200, 700); // Create a window
class laser {
  // Attributes
  float x, y, dx, dy, speed, damage;
  laser(float _x, float _y, float _dx, float _dy) { // Setup laser
    x = _x;
    y = _y;
    dx = _dx;
    dy = _dy;
    speed = 5;
    damage = 10;
  }
  boolean move() { // Moves laser
    x += dx*speed;
    y += dy*speed;
    if (x<window.left || x > window.right || y > window.down || y < window.up) { // Laser hit wall
      // Expand wall
      if (x<window.left) {
        window.targetLeft = max(window.targetLeft-50, -20);
      }
      if (x > window.right) {
        window.targetRight = min(window.targetRight+50, 1920);
      }
      if (y > window.down) {
        window.targetDown = min(window.targetDown+50, 1000);
      }
      if (y < window.up) {
        window.targetUp = max(window.targetUp-50, 0);
      }
      return true; // Return if laser should be deleted
    }
    return false;
  }
  void render() { // Draws laser
    strokeWeight(6);
    stroke(5, 150, 255);
    line(x-window.left, y-window.up, x+dx*15-window.left, y+dy*15-window.up); // Inner
    stroke(5, 176, 250);
    strokeWeight(3);
    line(x-window.left, y-window.up, x+dx*15-window.left, y+dy*15-window.up); // Outline
  }
} // End of class
int[] keys = {0, 0, 0, 0};
int[] reloadColors = {#9e9e9e, #c40000, #2676ff, #14ad00, #dbd144};
class Player {
  // Attributes
  float x, y;
  float size = 1;
  int lastShot = -1000;
  int reloadSpeed = 100;
  int lastReload = 0;
  int loadedLasers = 0;
  int maxLoadedLasers = 2;
  int health = 100;
  int maxHealth = 100;
  float movementSpeed = 1.1;
  Player(float _x, float _y) {
    x = _x;
    y = _y;
  }
  void move() {
    // Process player movements
    player.x += (keys[0]+keys[3])*(1-abs(keys[1]+keys[2])*0.29289321881)*movementSpeed;
    player.y += (keys[1]+keys[2])*(1-abs(keys[0]+keys[3])*0.29289321881)*movementSpeed;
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
    scale(size);
    quad(0, -16, -10, 14, 0, 4, 10, 14);
    // Render reload circle
    noFill();
    resetMatrix();
    translate(x-window.left, y-window.up);
    rotate(-HALF_PI);
    strokeWeight(5);
    scale(size);
    stroke(reloadColors[loadedLasers]);
    arc(0, 0, 75, 75, TWO_PI*(millis()-lastReload)/reloadSpeed, TWO_PI);
    if (loadedLasers<maxLoadedLasers) {
      stroke(reloadColors[loadedLasers+1]);
      arc(0, 0, 75, 75, 0, TWO_PI*(millis()-lastReload)/reloadSpeed);
    } else {
      circle(0, 0, 75);
    }
  }
} // End of class
Player player = new Player(950, 450); // Create a new player
ArrayList<laser> lasers = new ArrayList<laser>(); // Create a list of lasers
class Enemy {
  float x, y, health, size, maxHealth, deathTimer;
  Enemy(float _x, float _y) {
    x = _x;
    y = _y;
    size = 30;
    maxHealth = 30;
    health = maxHealth;
    deathTimer = 0;
  }
  void move() {
    x -= sin(atan2(x-player.x, y-player.y));
    y -= cos(atan2(x-player.x, y-player.y));
  }
  void render() {
    noStroke();
    strokeCap(ROUND);
    fill(0, 0, 0, 255-255*deathTimer);
    rect(x-window.left-size, y-window.up-size, size*2, size*2);
    if (deathTimer == 0) {
      strokeWeight(10);
      stroke(100);
      line(x-window.left-size+5, y-window.up-size-12, x-window.left+size-5, y-window.up-size-12);
      stroke(6, 181, 0);
      strokeWeight(11);
      line(x-window.left-size+5, y-window.up-size-12, x-window.left-size+5+health/maxHealth*(2*size-10), y-window.up-size-12);
    }
  }
  void damage(float amount) {
    health -= amount;
    if (health <= 0) {
      deathTimer = 0.1;
    }
  }
} // End of class
ArrayList<Enemy> enemies = new ArrayList<Enemy>();
// Runs once
void setup() {
  windowTitle("Survive");
}
int waveTimer = 0;
int wave = 1;
// Runs continuously every frame
void draw() {
  window.move();
  background(200); // Grey background
  // Background grid
  strokeWeight(0);
  stroke(0);
  //int gridSize = 120;
  //for (float i = gridSize-window.left%gridSize; i<window.right-window.left; i+=gridSize) { // Vertical lines
  //  line(i, 0, i, window.down-window.up);
  //}
  //for (float i = gridSize-window.up%gridSize; i<window.down-window.up; i+=gridSize) { // Horizontal lines
  //  line(0, i, window.right-window.left, i);
  //}
  player.move();
  if (random(255)<0.5*(sqrt(wave+8)-2) && millis()-waveTimer < 30000) { // Spawn enemy randomly
    float randx = random(1920);
    float randy = random(1000);
    if ((randx-player.x)*(randx-player.x)+(randy-player.y)*(randy-player.y) > 10000) { // prevent enemies from spawning on player
      enemies.add(new Enemy(random(1920), random(1000)));
    }
  }
  if (millis() - player.lastReload > player.reloadSpeed) { // Reload lasers
    player.lastReload = millis();
    player.loadedLasers += 1;
    if (player.loadedLasers > player.maxLoadedLasers) { // Prevent lasers from going over max
      player.loadedLasers = player.maxLoadedLasers;
    }
  }
  if ((mousePressed && mouseButton == LEFT||keyPressed && key == ' ') && millis() - player.lastShot > 100 && player.loadedLasers > 0) { // Shoot laser
    if (player.loadedLasers == player.maxLoadedLasers) {
      player.lastReload = millis();
    }
    player.lastShot = millis();
    player.loadedLasers -= 1;
    lasers.add(new laser(player.x, player.y, sin(atan2(mouseX-player.x+window.left, mouseY-player.y+window.up)), cos(atan2(mouseX-player.x+window.left, mouseY-player.y+window.up))));
  }
  for (int i = lasers.size()-1; i>=0; i--) { // Process each laser
    if (lasers.get(i).move()) {
      lasers.remove(i); // Remove laser if laser hit wall
    } else { // Render Laser
      lasers.get(i).render();
      for (int j = enemies.size()-1; j>=0; j--) { // Loop through enemies
        if ((lasers.get(i).x-enemies.get(j).x)*(lasers.get(i).x-enemies.get(j).x)+(lasers.get(i).y-enemies.get(j).y)*(lasers.get(i).y-enemies.get(j).y)<enemies.get(j).size*enemies.get(j).size) {
          if (enemies.get(j).deathTimer == 0) {
            enemies.get(j).damage(lasers.get(i).damage);
            lasers.remove(i);
            break;
          }
        }
      }
    }
  }
  // Check enemy collisions with player
  for (int j = enemies.size()-1; j>=0; j--) {
    if ((player.x-enemies.get(j).x)*(player.x-enemies.get(j).x)+(player.y-enemies.get(j).y)*(player.y-enemies.get(j).y)<enemies.get(j).size*enemies.get(j).size) {
      if (enemies.get(j).deathTimer == 0) {
        enemies.get(j).damage(100);
        window.targetLeft += 50;
        window.targetRight -= 50;
        window.targetUp += 50;
        window.targetDown -= 50;
      }
    }
  }
  for (int i = 0; i<enemies.size(); i++) { // Process each enemy
    enemies.get(i).move();
    enemies.get(i).render();
    if (enemies.get(i).deathTimer > 0) {
      enemies.get(i).deathTimer += 0.1;
      enemies.get(i).size *= 1.05;
      if (enemies.get(i).deathTimer > 1) {
        enemies.remove(i);
      }
    }
  }
  window.shrink();
  player.render();
  resetMatrix();
  strokeWeight(30);
  stroke(150);
  line((window.right-window.left)/2-200, 50, (window.right-window.left)/2+200, 50);
  strokeWeight(23);
  stroke(6, 181, 0);
  if (millis()-waveTimer<30000) {
    line((window.right-window.left)/2-200, 50, (window.right-window.left)/2-200+(millis()-waveTimer)/75, 50);
  } else if (millis()-waveTimer<60000){
    if (enemies.size() < 4){
      wave += 1;
      waveTimer = millis();
    } else {
      line((window.right-window.left)/2-200, 50, (window.right-window.left)/2+200, 50);
      strokeWeight(23);
      stroke(181, 0, 0);
      line((window.right-window.left)/2-200, 50, (window.right-window.left)/2-200+(millis()-waveTimer-30000)/75, 50);
    }
  } else{
    waveTimer = millis();
    wave += 1;
  }
  textSize(20);
  fill(0);
  text("Wave "+wave,(window.right-window.left)/2-25,57);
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


