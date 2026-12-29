// PolyAttack
// Written by Jordan Wang
// Written on Apr 5, 2025

// All help from https://processing.org/reference
// *Note: There exists a chance such that the project does not run on your computer. If so please contact me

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
    shrinkRate = log(wave+10)/10-log(11)/10;
  }
  void move() { // Moves window and adjusts window size towards target
    if (upgrading) {
      return;
    }
    left += (targetLeft-left)*0.15;
    right += (targetRight-right)*0.15;
    up += (targetUp-up)*0.15;
    down += (targetDown-down)*0.15;
    windowMove(int(left), int(up));
    windowResize(int(right-left), int(down-up));
  }
  void shrink() { // Slowly shrinks the window
    if (upgrading) {
      return;
    }
    targetLeft += shrinkRate;
    targetRight -= shrinkRate;
    targetUp += shrinkRate;
    targetDown -= shrinkRate;
  }
  void drawGrid(int gridSize) {
    strokeWeight(0);
    stroke(0);
    for (float i = gridSize-window.left%gridSize; i<window.right-window.left; i+=gridSize) { // Vertical lines
      line(i, 0, i, window.down-window.up);
    }
    for (float i = gridSize-window.up%gridSize; i<window.down-window.up; i+=gridSize) { // Horizontal lines
      line(0, i, window.right-window.left, i);
    }
  }
}// End of class
class Laser {
  // Attributes
  float x, y, dx, dy, speed, damage;
  FloatList enemiesHit = new FloatList();
  Laser(float _x, float _y, float _dx, float _dy, float _speed, float _damage) { // Setup laser
    x = _x;
    y = _y;
    dx = _dx;
    dy = _dy;
    speed = _speed;
    damage = _damage;
  }
  boolean move() { // Moves laser
    if (upgrading) {
      return false;
    }
    x += dx*speed;
    y += dy*speed;
    if ((x<window.left || x > window.right || y > window.down || y < window.up) && x > 0 && x < 1920 && y > 0 && y < 1000) { // Laser hit wall
      // Expand wall
      if (x<window.left) {
        window.targetLeft = max(window.targetLeft-player.expandRate, -20);
      }
      if (x > window.right) {
        window.targetRight = min(window.targetRight+player.expandRate, 1920);
      }
      if (y > window.down) {
        window.targetDown = min(window.targetDown+player.expandRate, 1000);
      }
      if (y < window.up) {
        window.targetUp = max(window.targetUp-player.expandRate, 0);
      }
      return true; // Return if laser should be deleted
    }
    if (x < -500 || x > 2420 || y < -500 || y > 1500) {
      return true;
    }
    return false;
  }
  void render() { // Draws laser
    strokeWeight(6);
    stroke(5, 150, 255);
    float c = time/1000.0;
    if (player.rainbow == 1) {
      stroke(sin(c)*sin(c)*255, sin(c+0.666*PI)*sin(c+0.666*PI)*255, sin(c+1.333*PI)*sin(c+1.333*PI)*255);
    }
    line(x-window.left, y-window.up, x+dx*15-window.left, y+dy*15-window.up);
    stroke(5, 176, 250);
    c += 500;
    if (player.rainbow == 1) {
      stroke(sin(c)*sin(c)*255, sin(c+0.666*PI)*sin(c+0.666*PI)*255, sin(c+1.333*PI)*sin(c+1.333*PI)*255);
    }
    strokeWeight(3);
    line(x-window.left, y-window.up, x+dx*15-window.left, y+dy*15-window.up);
  }
} // End of class
class Player {
  // Attributes
  float x, y;
  float size = 1;
  int lastShot = -1000;
  int reloadSpeed = 1000;
  int lastReload = 0;
  int chargedLasers = 0;
  int maxChargedLasers = 1;
  float movementSpeed = 1.01;
  float laserDamage = 9;
  float laserSpeed = 5;
  float laserKnockback = 0;
  float bodyKnockback = 2500;
  float laserFreeze = 1;
  float laserStun = 0;
  float bodyDamage = 10;
  float bodyPoison = 0;
  float laserScatter = 0.2;
  float laserPoison = 0;
  float expandRate = 50;
  float criticalHitChance = 0;
  float tripleLaserChance = 0;
  float DMCAChance = 0;
  int laserPenetration = 1;
  int lightningDamage = 0;
  int lightningBounces = 0;
  float auraDamage = 0;
  float auraRange = 0;
  float shrinkRate = 50;
  boolean canEscape = false;
  boolean escapeReady = true;
  float explosion = 0;
  float confusionChance = 0;
  int enemiesKilled = 0;
  float damageDealt = 0;
  int lasersShot = 0;
  float laserShrink = 1;
  float cancerChance = 0;
  float laserExplosion = 0;
  int power = 0;
  int rainbow = 0;
  Player(float _x, float _y) {
    x = _x;
    y = _y;
  }
  void move() {
    if (upgrading) {
      return;
    }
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
    translate(x-window.left, y-window.up);
    fill(255, 25, 0, 50);
    stroke(255, 25, 0);
    strokeWeight(5);
    if (auraRange>0) {
      circle(0, 0, auraRange);
    }
    stroke(0);
    strokeWeight(2);
    fill(209, 144, 4);
    if (player.rainbow == 2) {
      float c = time/1000.0;
      fill(sin(c)*sin(c)*255, sin(c+0.666*PI)*sin(c+0.666*PI)*255, sin(c+1.333*PI)*sin(c+1.333*PI)*255);
    }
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
    stroke(reloadColors[chargedLasers]);
    arc(0, 0, 75, 75, TWO_PI*(time-lastReload)/reloadSpeed, TWO_PI);
    if (chargedLasers<maxChargedLasers) {
      stroke(reloadColors[chargedLasers+1]);
      arc(0, 0, 75, 75, 0, TWO_PI*(time-lastReload)/reloadSpeed);
    } else {
      circle(0, 0, 75);
    }
  }
  void escape() {
    player.x = random(0, 1920);
    player.y = random(0, 1000);
    window.left = min(window.left, max(0, player.x-400));
    window.right = max(window.right, min(1920, player.x+400));
    window.up = min(window.up, max(0, player.y-400));
    window.down = max(window.down, min(1000, player.y+400));
    window.targetLeft = max(0, player.x-400);
    window.targetRight = min(1920, player.x+400);
    window.targetUp = max(0, player.y-400);
    window.targetDown = min(1000, player.y+400);
    for (int j = enemies.size()-1; j>=0; j--) {
      if (sq(enemies.get(j).x-x)+sq(enemies.get(j).y-y)<40000) {
        enemies.get(j).knockback(atan2(enemies.get(j).x-x, enemies.get(j).y-y), 25000);
      }
    }
  }
} // End of class
Player player = new Player(950, 450); // Create a new player
ArrayList<Laser> lasers = new ArrayList<Laser>(); // Create a list of lasers
class Enemy {
  float x, y, targetx, targety, health, size, maxHealth, deathTimer, speed, angle, lastAttack, speedCoefficient = 1, stunBegin = -player.laserStun, stunTime = 0, poison = 0, id = random(1.0), vel = 0, cx, cy, confusion=-5000;
  boolean isBossSummon = false;
  int type;
  Enemy(float _x, float _y, int _type) {
    x = _x;
    y = _y;
    targetx = x;
    targety = y;
    deathTimer = 0;
    type = _type;
    lastAttack = 0;
    if (type == 17 || type == 18) {
      type = 16;
    }
    if (type > 19) {
      type = 19;
    }
    if (type == 0) {
      size = 30;
      maxHealth = 100000;
      speed = 0;
    }
    if (type == 1) {
      size = 30;
      maxHealth = 30;
      speed = 1;
    }
    if (type == 2) {
      size = 20;
      maxHealth = 15;
      speed = 1.6;
    }
    if (type == 3) {
      size = 35;
      maxHealth = 55;
      speed = 0.8;
    }
    if (type == 4) {
      size = 50;
      maxHealth = 80;
      speed = 1;
    }
    if (type == 5) {
      size = 40;
      maxHealth = 60;
      speed = 7;
    }
    if (type == 6) {
      size = 40;
      maxHealth = 75;
      speed = 5;
    }
    if (type == 7) {
      size = 100;
      maxHealth = 200;
      speed = 0.1;
    }
    if (type == 8) {
      size = 35;
      maxHealth = 50;
      speed = 2;
    }
    if (type == 9) {
      size = 80;
      maxHealth = 200;
      speed = 0;
    }
    if (type == 10) {
      size = 35;
      maxHealth = 150;
      speed = 0.2;
    }
    if (type == 11) {
      size = 75;
      maxHealth = 225;
      speed = 2;
    }
    if (type == 12) {
      size = 75;
      maxHealth = 750;
      speed = 0.5;
    }
    if (type == 13) {
      size = 50;
      maxHealth = 1000;
      speed = 0;
    }
    if (type == 14) {
      size = 65;
      maxHealth = 2048;
      speed = 10;
    }
    if (type == 15) {
      size = 80;
      maxHealth = 800;
      speed = 4;
    }
    if (type == 16) {
      size = 40;
      maxHealth = 4000;
      speed = 4;
    }
    if (type == 19) {
      size = 30;
      maxHealth = 1;
      speed = 0;
    }
    if (type == -8) {
      size = 20;
      maxHealth = 1;
      speed = 19;
    }
    if (type == -5) {
      size = 60;
      maxHealth = 700;
      speed = 4;
    }
    if (type == -6) {
      size = 16;
      maxHealth = 400;
      speed = 4;
    }
    if (type == -7) {
      size = 60;
      maxHealth = 10000;
      speed = 10;
    }
    if (type == -1) {
      size = 20;
      maxHealth = 10;
      speed = 2.5;
    }
    if (type == -2) {
      size = 20;
      maxHealth = 30;
      speed = 3;
    }
    if (type == -3) {
      size = 20;
      maxHealth = 10;
      speed = 2.5;
    }
    if (type == -4) {
      size = 30;
      maxHealth = 1024;
      speed = 16;
    }
    if (type == -10) {
      size = 100;
      maxHealth = 400;
      speed = 3;
    }
    if (type == -11) {
      size = 50;
      maxHealth = 100;
      speed = 6;
    }
    if (type == -12) {
      size = 25;
      maxHealth = 25;
      speed = 9;
    }
    if (type == -20) {
      size = 120;
      maxHealth = 350;
      speed = 3;
    }
    if (type == -21) {
      size = 120;
      maxHealth = 350;
      speed = 3;
    }
    if (type == -22) {
      size = 48;
      maxHealth = 30;
      speed = 5;
    }
    if (type == -30) {
      size = 200;
      maxHealth = 1500;
      speed = 3;
    }
    if (type == -40) {
      size = 200;
      maxHealth = 4000;
      speed = 1;
    }
    if (type == -41) {
      size = 100;
      maxHealth = 1000;
      speed = 1;
    }
    if (type == -50) {
      size = 30;
      maxHealth = 100000;
      speed = 7;
    }
    if (random(1.0)<0.04&&type>0) {
      size *= 2;
      maxHealth *= 2;
      speed *= 0.8;
    }
    if (random(1.0)<0.001&&type>0) {
      size *= 4;
      maxHealth *= 4;
      speed *= 0.2;
    }
    health = maxHealth;
  }
  Enemy(float _x, float _y, int _type, float _angle) {
    this(_x, _y, _type);
    angle = _angle;
  }
  Enemy(float _x, float _y, int _type, boolean _isBossSummon) {
    this(_x, _y, _type);
    isBossSummon = _isBossSummon;
  }
  void move() {
    if (upgrading) {
      return;
    }
    if (size<10) {
      size = 10;
    }
    if (speed > 20) {
      speed = 20;
    }
    float px = player.x;
    float py = player.y;
    if (time<confusion+5000) {
      px = cx;
      py = cy;
    }
    if (x<-300||x>2120||y<-300||y>1300) {
      deathTimer += 1;
    }
    if (health > maxHealth) {
      health = maxHealth;
    }
    if (deathTimer == 0) {
      damage(poison/60, 2);
      if (sq((px-x))+sq((py-y))<sq(size+player.auraRange/2)) {
        damage(player.auraDamage/60, 7);
      }
    }
    float dir = atan2(x-px, y-py);
    if (type == -50) {
      x += sin(atan2(targetx-x, targety-y))*speed;
      y += cos(atan2(targetx-x, targety-y))*speed;
    } else if (type == -30) {
      if (lastAttack == 1) {
        x += sin(atan2(targetx-x, targety-y))*25;
        y += cos(atan2(targetx-x, targety-y))*25;
      }
    } else if (type == 5) {
      x += (targetx-x)*0.2;
      y += (targety-y)*0.2;
    } else if (type == 10) {
      x -= sin(angle)*vel;
      y -= cos(angle)*vel;
    } else {
      x += (targetx-x)*0.1;
      y += (targety-y)*0.1;
    }
    if (time-stunBegin<stunTime&&type!=-30) {
      return;
    }
    if (type == -40 || type == -41) {
      angle += 0.03;
    }
    speed = speed*speedCoefficient;
    if (type == 9) {
      angle+=0.01;
      if (time-lastAttack>max(25*health, 500)) {
        lastAttack = time;
        for (float a = PI/4; a < TWO_PI; a += PI/4) {
          enemies.add(new Enemy(x-sin(a+angle) * size, y-cos(a+angle) * size, -3, a+angle));
        }
      }
    }
    if (type == 12 && time-lastAttack>2000) {
      lastAttack = time;
      enemies.add(new Enemy(x, y, int(random(1.0, 9.0))));
    }
    if (type == 11) {
      angle += 0.04;
    }
    if (type == 13) {
      if (time-lastAttack>1000) {
        lastAttack = time;
        for (int i = 0; i<enemies.size(); i++) {
          if (enemies.get(i).type != 13 && enemies.get(i).maxHealth - enemies.get(i).health > 1 && sq(enemies.get(i).x-x)+sq(enemies.get(i).y-y)<sq(5*size)) {
            damageNumbers.add(new DamageNumber(enemies.get(i).x, enemies.get(i).y, (Integer.toString(int(min(128, enemies.get(i).maxHealth - enemies.get(i).health)))), #00e016));
            enemies.get(i).health += 128;
          }
        }
      }
    }
    if (type == 14) {
      if (time - lastAttack>2000) {
        lastAttack = time;
        enemies.add(new Enemy(x, y, -4, dir));
        float randomAngle = random(0, TWO_PI);
        if (random(1.0)<0.8) {
          targetx = px + cos(randomAngle)*300;
          targety = py + sin(randomAngle)*300;
        } else {
          targetx = px + cos(randomAngle)*800;
          targety = py + sin(randomAngle)*800;
        }
      }
    }
    if (type == 15) {
      angle += 0.03;
    }
    if (type == -5) {
      angle += 0.06;
    }
    if (type == -6) {
      angle += 0.09;
    }
    if (type == 16) {
      lastAttack = (lastAttack + 16)%4000;
      if (lastAttack<3000&&lastAttack>=2984) {
        enemies.add(new Enemy(x, y, -7, dir));
      }
    }
    if (type == -7) {
      speed = 10;
    }
    if (type == -50) {
      angle += 0.03;
      for (int i = 0; i<16; i++) {
        if (finalBossSummons[i]<time-100) {
          enemies.add(new Enemy(x, y, i+1, true));
          finalBossSummons[i] = time;
        }
      }
    }
    if (type == -50) {
      if (pow(targetx-x, 2)+pow(targety-y, 2)<5000) {
        targetx = random(0, 1920);
        targety = random(0, 1000);
      }
      if (time-lastAttack>2500) {
        lastAttack = time;
      }
    }
    if (type == 19) {
      if (time-lastAttack>500) {
        lastAttack = time;
        enemies.add(new Enemy(x, y, -8));
      }
    }
    if (type == 6) {
      targetx += cos(dir)*speed;
      targety -= sin(dir)*speed;
      targetx -= sin(dir)*speed/2;
      targety -= cos(dir)*speed/2;
      if (time-lastAttack>4000) {
        lastAttack = time;
        enemies.add(new Enemy(x, y, 2));
      }
    } else if (type == -1 || type == -3 || type == -22 || type == -4 || type == -7) {
      targetx += cos(angle+PI/2)*speed;
      targety -= sin(angle+PI/2)*speed;
      if (x<0||x>1920||y<0||y>1000) {
        deathTimer += 1;
      }
    } else if (type == 8) {
      if (pow(px-x, 2)+pow(py-y, 2)>50000) {
        targetx -= sin(dir)*speed;
        targety -= cos(dir)*speed;
      } else {
        targetx += sin(dir)*speed;
        targety += cos(dir)*speed;
      }
      if (time-lastAttack>2500) {
        lastAttack = time;
        enemies.add(new Enemy(x, y, -2, dir));
      }
    } else if (type == 10) {
      if (lastAttack == 0) {
        lastAttack = 1;
        targetx = px - 300*sin(dir);
        targety = py - 300*cos(dir);
        angle = dir;
      } else if (lastAttack == 1) {
        vel += speed;
        if (sq(targetx-x) + sq(targety-y) < sq(vel*vel)) {
          lastAttack = 2;
        }
      } else if (lastAttack == 2) {
        vel -= speed*2;
        if (vel <= 0) {
          lastAttack = 0;
        }
      }
    } else if (type == 11) {
      if (lastAttack == 0) {
        if (health < maxHealth*0.4) {
          lastAttack = 1;
        }
        targetx -= sin(dir)*speed;
        targety -= cos(dir)*speed;
      } else if (lastAttack == 1) {
        if (health > 0.95*maxHealth) {
          lastAttack = 0;
        }
        health += maxHealth *0.01;
        targetx += sin(dir)*speed/2;
        targety += cos(dir)*speed/2;
      }
    } else if (type == -40) {
      if (lastAttack == 0) {
        if (health < maxHealth*0.1) {
          lastAttack = 1;
        }
        if (health < 0.5 * maxHealth) {
          health += maxHealth *0.001;
        }
        targetx -= sin(dir)*speed;
        targety -= cos(dir)*speed;
      } else if (lastAttack == 1) {
        if (health > 0.95*maxHealth) {
          lastAttack = 0;
          for (float a = 0; a < TWO_PI; a += 2*PI/5) {
            enemies.add(new Enemy(x, y, -41, a));
          }
        }
        health += maxHealth *0.05;
        targetx += sin(dir)*speed/2;
        targety += cos(dir)*speed/2;
      }
    } else if (type == -41) {
      for (int i = 0; i<enemies.size(); i++) {
        if (enemies.get(i).type == -40) {
          targetx = enemies.get(i).x + sin(angle) * enemies.get(i).size;
          targety = enemies.get(i).y + cos(angle) * enemies.get(i).size;
          break;
        }
      }
      if (health < 0.95 * maxHealth) {
        health += maxHealth *0.002;
      }
    } else if (type == -10||type == -11||type == -12) {
      if (x<size||x>1920-size||y<size||y>1000-size) {
        angle = atan2(x-px, y-py);
      }
      targetx -= sin(angle)*speed;
      targety -= cos(angle)*speed;
    } else if (type == -20) {
      angle += 0.01;
      targetx = cos(angle)*500+px;
      targety = sin(angle)*500+py;
      if (random(1.0)<0.001) {
        enemies.add(new Enemy(x, y, 4));
      }
      if (time-lastAttack>1500) {
        lastAttack = time;
        for (float a = PI/3; a < TWO_PI; a += PI/3) {
          enemies.add(new Enemy(x-sin(a+angle) * size, y-cos(a+angle) * size, -22, a+angle));
        }
      }
    } else if (type == -21) {
      angle += 0.01;
      targetx = cos(angle+PI)*500+px;
      targety = sin(angle+PI)*500+py;
      if (time-lastAttack>1500) {
        lastAttack = time;
        for (float a = PI/3; a < TWO_PI; a += PI/3) {
          enemies.add(new Enemy(x-sin(a+angle) * size, y-cos(a+angle) * size, -22, a+angle));
        }
      }
      if (random(1.0)<0.001) {
        enemies.add(new Enemy(x, y, 4));
      }
    } else if (type == -30) {
      if (lastAttack == 0) {
        if (size > 20) {
          size -= 2;
        } else {
          size = 20;
          lastAttack = 1;
          targetx = 1.9*px - 0.9*x;
          targety = 1.9*py - 0.9*y;
        }
      } else if (lastAttack == 1) {
        if (sq(targetx-x) + sq(targety-y) < 630) {
          if (random(1.0)<0.5) {
            lastAttack = 2;
          } else {
            targetx = 1.9*px - 0.9*x;
            targety = 1.9*py - 0.9*y;
          }
        }
      } else if (lastAttack == 2) {
        if (size < 200) {
          size += 2;
        } else {
          size = 200;
          lastAttack = 0;
          enemies.add(new Enemy(x, y, 7));
        }
      }
    } else {
      targetx -= sin(dir)*speed;
      targety -= cos(dir)*speed;
    }
    if (isBossSummon) {
      for (int i = 0; i<enemies.size(); i++) {
        if (enemies.get(i).type == -50) {
          targetx = enemies.get(i).x + sin(enemies.get(i).angle+type*TWO_PI/16) * 200*(sin(time/1000.0)+1.3);
          targety = enemies.get(i).y + cos(enemies.get(i).angle+type*TWO_PI/16) * 200*(sin(time/1000.0)+1.3);
          break;
        }
      }
      finalBossSummons[type-1] = time;
    }
    speed = speed/speedCoefficient;
  }
  void render() {
    float px = player.x;
    float py = player.y;
    if (time<confusion+5000) {
      px = cx;
      py = cy;
    }
    resetMatrix();
    stroke(0, 0, 0, 255-255*deathTimer);
    strokeWeight(size/10);
    strokeCap(ROUND);
    size = size*0.9;
    translate(x-window.left, y-window.up);
    if (type == 0) {
      fill(0, 255-255*deathTimer);
      rect(-size, -size, size, size);
      rect(0, 0, size, size);
      fill(150, 255-255*deathTimer);
      rect(-size, 0, size, size);
      rect(0, -size, size, size);
    }
    if (type == 1) {
      fill(200, 200, 200, 255-255*deathTimer);
      rect(-size, -size, size*2, size*2);
    }
    if (type == 2) {
      fill(245, 66, 245, 255-255*deathTimer);
      rect(-size, -size, size*2, size*2);
    }
    if (type == 3) {
      fill(66, 135, 245, 255-255*deathTimer);
      beginShape();
      for (float a = 0; a < TWO_PI; a += TWO_PI / 5) {
        vertex(sin(a) * size, cos(a) * size);
      }
      endShape(CLOSE);
    }
    if (type == 4) {
      fill(255, 174, 0, 255-255*deathTimer);
      beginShape();
      for (float a = 0; a < TWO_PI; a += PI / 3) {
        vertex(sin(a) * size, cos(a) * size);
      }
      endShape(CLOSE);
    }
    if (type == 5) {
      fill(55, 240, 86, 255-255*deathTimer);
      quad(0, size, size/2, 0, 0, -size, -size/2, 0);
    }
    if (type == 6) {
      fill(245, 220, 0, 255-255*deathTimer);
      quad(0, size, size, 0, 0, -size, -size, 0);
      fill(245, 66, 245, 255-255*deathTimer);
      rect(-size/2, -size/2, size, size);
    }
    if (type == 7) {
      speed = min((maxHealth-health)/20, 3);
      size = max(health/maxHealth*100, 10);
      fill(255, 255, 255, 255-255*deathTimer);
      circle(0, 0, 2*size);
    }
    if (type == 8) {
      fill(66, 245, 230, 255-255*deathTimer);
      rotate(-atan2(px-x, py-y)+PI);
      quad(-size/2, 0, size/2, 0, size, size, -size, size);
      rotate(atan2(px-x, py-y)-PI);
    }
    if (type == 9) {
      fill(148, 3, 252, 255-255*deathTimer);
      beginShape();
      for (float a = 0; a < TWO_PI; a += PI / 4) {
        vertex(sin(a+angle) * size, cos(a+angle) * size);
      }
      endShape(CLOSE);
    }
    if (type == 10) {
      fill(255, 196, 0, 255-255*deathTimer);
      beginShape();
      vertex(size, 0);
      vertex(size/4, size/4);
      vertex(0, size);
      vertex(-size/4, size/4);
      vertex(-size, 0);
      vertex(-size/4, -size/4);
      vertex(0, -size);
      vertex(size/4, -size/4);
      vertex(size, 0);
      endShape();
    }
    if (type == 11) {
      fill(245, 0, 90, 255-255*deathTimer);
      beginShape();
      for (float a = 0; a < TWO_PI; a += TWO_PI/5) {
        vertex(cos(a+angle)*size, sin(a+angle)*size);
        vertex(cos(a+TWO_PI/10+angle)*size/2, sin(a+TWO_PI/10+angle)*size/2);
      }
      endShape(CLOSE);
    }
    if (type == 12) {
      fill(0, 34, 255, 255-255*deathTimer);
      quad(0, size, size/2, -size/4, 0, -size, -size/2, -size/4);
    }
    if (type == 13) {
      noStroke();
      fill(207, 0, 0, (sin(time/500.0)+1.1)*50);
      circle(0, 0, size*10);
      stroke(0, 0, 0, 255-255*deathTimer);
      strokeWeight(size/10);
      strokeCap(ROUND);
      fill(207, 0, 0, 255-255*deathTimer);
      beginShape();
      vertex(-size/4, size);
      vertex(size/4, size);
      vertex(size/4, size/4);
      vertex(size, size/4);
      vertex(size, -size/4);
      vertex(size/4, -size/4);
      vertex(size/4, -size);
      vertex(-size/4, -size);
      vertex(-size/4, -size/4);
      vertex(-size, -size/4);
      vertex(-size, size/4);
      vertex(-size/4, size/4);
      endShape(CLOSE);
    }
    if (type == 14) {
      fill(224, 82, 0, 255-255*deathTimer);
      rotate(PI/4);
      beginShape();
      vertex(size, 0);
      vertex(size/4, size/4);
      vertex(0, size);
      vertex(-size/4, size/4);
      vertex(-size, 0);
      vertex(-size/4, -size/4);
      vertex(0, -size);
      vertex(size/4, -size/4);
      vertex(size, 0);
      endShape();
      rotate(-PI/4);
      beginShape();
      vertex(size, 0);
      vertex(size/4, size/4);
      vertex(0, size);
      vertex(-size/4, size/4);
      vertex(-size, 0);
      vertex(-size/4, -size/4);
      vertex(0, -size);
      vertex(size/4, -size/4);
      vertex(size, 0);
      endShape();
    }
    if (type == 15) {
      fill(0, 69, 207, 255-255*deathTimer);
      rotate(angle);
      rect(-size, -size, size*2, size*2);
      fill(0, 131, 207, 255-255*deathTimer);
      rotate(angle);
      rect(-size*0.75, -size*0.75, size*1.5, size*1.5);
      fill(0, 186, 207, 255-255*deathTimer);
      rotate(angle);
      rect(-size*0.5, -size*0.5, size, size);
      rotate(-3*angle);
    }
    if (type == 16) {
      fill(255);
      stroke(225, 255-255*deathTimer);
      circle(0, 0, size*1.5);
      fill(140, 140, 140, 255-255*deathTimer);
      stroke(0, 0, 0, 255-255*deathTimer);
      strokeWeight(size/10);
      float split;
      float rotate = 0;
      if (lastAttack < 2000) {
        split = size/7;
      } else if (lastAttack < 3000) {
        split = size*(lastAttack - 2000)/2000 + size/7;
        rotate = (lastAttack - 2000)/1000*TWO_PI/3;
      } else if (lastAttack < 4000) {
        split = size*(4000-lastAttack)/2000 + size/7;
      } else {
        split = size/7;
      }
      rotate(rotate);
      for (int i = 0; i< 3; i++) {
        quad(0, split, size*0.86602540378, size/2+split, 0, size+split, -size*0.86602540378, size/2+split);
        rotate(TWO_PI/3);
      }
      rotate(-rotate);
    }
    if (type == 19) {
      stroke(225, (sin(time/500.0)+1.1)*50);
      fill(255, (sin(time/500.0)+1.1)*50);
      quad(size, 0, 0, size, -size, 0, 0, -size);
    }
    if (type == -7) {
      fill(255);
      stroke(225, 255-255*deathTimer);
      circle(0, 0, size);
    }
    if (type == -5) {
      fill(0, 131, 207, 255-255*deathTimer);
      rotate(angle);
      rect(-size, -size, size*2, size*2);
      fill(0, 186, 207, 255-255*deathTimer);
      rotate(angle);
      rect(-size*2/3, -size*2/3, size*4/3, size*4/3);
      rotate(-2*angle);
    }
    if (type == -6) {
      fill(0, 186, 207, 255-255*deathTimer);
      rotate(angle);
      rect(-size, -size, size*2, size*2);
      rotate(-angle);
    }
    if (type == -1) {
      fill(255, 174, 0, 255-255*deathTimer);
      beginShape();
      for (float a = 0; a < TWO_PI; a += TWO_PI / 3) {
        vertex(-sin(a+angle) * size, -cos(a+angle) * size);
      }
      endShape(CLOSE);
    }
    if (type == -8) {
      angle = atan2(x-px, y-py);
      stroke(225, (sin(time/500.0)+1.1)*50);
      fill(255, (sin(time/500.0)+1.1)*50);
      beginShape();
      for (float a = 0; a < TWO_PI; a += TWO_PI / 3) {
        vertex(-sin(a+angle) * size, -cos(a+angle) * size);
      }
      endShape(CLOSE);
    }
    if (type == -2) {
      angle = atan2(x-px, y-py);
      fill(66, 245, 230, 255-255*deathTimer);
      beginShape();
      for (float a = 0; a < TWO_PI; a += TWO_PI / 3) {
        vertex(-sin(a+angle) * size, -cos(a+angle) * size);
      }
      endShape(CLOSE);
    }
    if (type == -10||type == -11||type == -12) {
      fill(200, 200, 200, 255-255*deathTimer);
      rect(-size, -size, size*2, size*2);
    }
    if (type == -3) {
      fill(148, 3, 252, 255-255*deathTimer);
      beginShape();
      for (float a = 0; a < TWO_PI; a += TWO_PI / 3) {
        vertex(-sin(a+angle) * size, -cos(a+angle) * size);
      }
      endShape(CLOSE);
    }
    if (type == -4) {
      fill(224, 82, 0, 255-255*deathTimer);
      rotate(PI/4);
      beginShape();
      vertex(size, 0);
      vertex(size/4, size/4);
      vertex(0, size);
      vertex(-size/4, size/4);
      vertex(-size, 0);
      vertex(-size/4, -size/4);
      vertex(0, -size);
      vertex(size/4, -size/4);
      vertex(size, 0);
      endShape();
      rotate(-PI/4);
      beginShape();
      vertex(size, 0);
      vertex(size/4, size/4);
      vertex(0, size);
      vertex(-size/4, size/4);
      vertex(-size, 0);
      vertex(-size/4, -size/4);
      vertex(0, -size);
      vertex(size/4, -size/4);
      vertex(size, 0);
      endShape();
    }
    if (type == -20 || type == -21) {
      fill(255, 174, 0, 255-255*deathTimer);
      beginShape();
      for (float a = 0; a < TWO_PI; a += PI / 3) {
        vertex(sin(a+angle) * size, cos(a+angle) * size);
      }
      endShape(CLOSE);
    }
    if (type == -22) {
      fill(255, 174, 0, 255-255*deathTimer);
      beginShape();
      for (float a = 0; a < TWO_PI; a += TWO_PI / 3) {
        vertex(-sin(a+angle) * size, -cos(a+angle) * size);
      }
      endShape(CLOSE);
    }
    if (type == -30) {
      fill(255, 255, 255, 255-255*deathTimer);
      circle(0, 0, 2*size);
    }
    if (type == -40 || type == -41) {
      fill(245, 0, 90, 255-255*deathTimer);
      beginShape();
      for (float a = 0; a < TWO_PI; a += TWO_PI/5) {
        vertex(cos(a+angle)*size, sin(a+angle)*size);
        vertex(cos(a+TWO_PI/10+angle)*size/2, sin(a+TWO_PI/10+angle)*size/2);
      }
      endShape(CLOSE);
    }
    if (type == -50) {
      stroke(225, (sin(time/500.0)+1.1)*50);
      fill(255, (sin(time/500.0)+1.1)*50);
      quad(size, 0, 0, size, -size, 0, 0, -size);
    }
    size = size/0.9;
    if (deathTimer == 0 && type != -7 && type != 19 && type != -8) {
      scale(1);
      strokeWeight(10);
      stroke(100);
      line(-size+5, -size-12, +size-5, -size-12);
      stroke(6, 181, 0);
      strokeWeight(11);
      line(-size+5, -size-12, -size+5+health/maxHealth*(2*size-10), -size-12);
    }
    resetMatrix();
  }
  void damage(float amount, int damageType) {
    if (deathTimer > 0) {
      return;
    }
    if (type == -50 || lastAttack < 2000 && type == 16 || type == 19 || type == -8) return;
    float px = player.x;
    float py = player.y;
    if (time<confusion+5000) {
      px = cx;
      py = cy;
    }
    if (damageType == 1) {
      speedCoefficient = player.laserFreeze;
      if (time-stunBegin>stunTime + 500) {
        stunBegin = time;
        stunTime = player.laserStun;
      }
      size *= player.laserShrink;
      speed /= player.laserShrink;
      maxHealth *= player.laserShrink;
      health *= player.laserShrink;
      if (random(1.0)<player.cancerChance && type > 0) {
        type = int(random(1, type));
      }
      poison = max(poison, player.laserPoison);
      if (random(1.0)<player.confusionChance) {
        if (time>confusion+5000 && type > 0 && type < 16) {
          confusion = time;
          cx = random(200, 1720);
          cy = random(200, 800);
        }
      }
      float radius = sq(20*player.laserExplosion+size);
      for (int j = enemies.size()-1; j>=0; j--) {
        if (sq(enemies.get(j).x-x)+sq(enemies.get(j).y-y)<radius&&this!=enemies.get(j)) {
          enemies.get(j).knockback(atan2(enemies.get(j).x-x, enemies.get(j).y-y), 100*player.laserExplosion*((radius-sq(enemies.get(j).x-x)-sq(enemies.get(j).y-y))/radius));
          enemies.get(j).damage(player.laserExplosion*sq((radius-sq(enemies.get(j).x-x)-sq(enemies.get(j).y-y))/radius), 5);
        }
      }
      noStroke();
      fill(255);
      circle(x-window.left, y-window.up, player.laserExplosion*20+size);
    }
    if (type == 16 && damageType == 1 && lastAttack < 2000) {
      return;
    }
    player.damageDealt += amount;
    int damageColor = #c80000;
    if (damageType == 2) {
      damageColor = #b300ff;
    } else if (damageType == 3) {
      damageColor = #00eef2;
    } else if (damageType == 5) {
      damageColor = #404040;
    }
    if (amount>=1 && type != -7 && damageType != 7) {
      damageNumbers.add(new DamageNumber(x, y, Integer.toString(int(amount)), damageColor));
    }
    if (type == 5&&damageType==1&&health>0) {
      float randomAngle = random(0, TWO_PI);
      targetx = px + cos(randomAngle)*600;
      targety = py + sin(randomAngle)*600;
    }
    if (type == 8&&damageType==1) {
      float dir = atan2(x-px, y-py);
      targetx += cos(dir)*random(-100, 100);
      targety += sin(dir)*random(-100, 100);
    }
    if (damageType == 2&&int(health/player.laserPoison)-int((health-amount)/player.laserPoison) > 0) {
      damageNumbers.add(new DamageNumber(x, y, Integer.toString(int(player.laserPoison)), damageColor));
    }
    health -= amount;
    if (health <= 0) {
      deathTimer = 0.1;
      if (damageType == 1) {
        float radius = sq(20*player.explosion);
        for (int j = enemies.size()-1; j>=0; j--) {
          if (sq(enemies.get(j).x-x)+sq(enemies.get(j).y-y)<radius&&this!=enemies.get(j)) {
            enemies.get(j).knockback(atan2(enemies.get(j).x-x, enemies.get(j).y-y), 100*player.explosion*((radius-sq(enemies.get(j).x-x)-sq(enemies.get(j).y-y))/radius));
            enemies.get(j).damage(player.explosion*sq((radius-sq(enemies.get(j).x-x)-sq(enemies.get(j).y-y))/radius), 5);
          }
        }
        noStroke();
        fill(255);
        circle(x-window.left, y-window.up, player.explosion*20+size);
      }
      if (type == 4) {
        for (float a = PI/6; a < TWO_PI; a += PI/3) {
          enemies.add(new Enemy(x+sin(a) * 20, y+cos(a) * 20, -1, a));
        }
      }
      if (type == 15) {
        enemies.add(new Enemy(x, y, -5, angle));
      }
      if (type == -5) {
        enemies.add(new Enemy(x, y, -6, angle));
      }
      if (type == -10) {
        enemies.add(new Enemy(x-size/2, y-size/2, -11, angle));
        enemies.add(new Enemy(x-size/2, y+size/2, -11, angle));
        enemies.add(new Enemy(x+size/2, y-size/2, -11, angle));
        enemies.add(new Enemy(x+size/2, y+size/2, -11, angle));
      }
      if (type == -11) {
        enemies.add(new Enemy(x-size/2, y-size/2, -12, angle));
        enemies.add(new Enemy(x-size/2, y+size/2, -12, angle));
        enemies.add(new Enemy(x+size/2, y-size/2, -12, angle));
        enemies.add(new Enemy(x+size/2, y+size/2, -12, angle));
      }
      if (type == -20 || type == -21) {
        for (float a = PI/6; a < TWO_PI; a += PI/3) {
          enemies.add(new Enemy(x+sin(a) * 20, y+cos(a) * 20, -22, a));
        }
      }
    }
  }
  void knockback(float angle, float amount) {
    if (type == -7 || type == -50 || type == 16 && lastAttack < 2000 || type == -8) return;
    targetx += sin(angle)*amount/size/2;
    targety += cos(angle)*amount/size/2;
  }
} // End of class


class DamageNumber {
  float x, y, life, dx, dy;
  int rgb;
  String value;
  DamageNumber(float _x, float _y, String _value, int _color) {
    x = _x;
    y = _y;
    value = _value;
    rgb = _color;
    life = 255;
    dx = random(-1, 1.0);
    dy = random(-1, -2);
  }
  void process() {
    life -= 5;
    x += dx;
    y += dy;
    dy += 0.1;
    translate(x-window.left, y-window.up);
    textFont(font2);
    textSize(20);
    if (value == "DMCA") {
      textSize(30);
    }
    fill(rgb, life);
    text(value, 0, 0);
    resetMatrix();
  }
}

void processLasers() {
  for (int i = lasers.size()-1; i>=0; i--) { // Process each laser
    if (lasers.get(i).move()) {
      lasers.remove(i); // Remove laser if laser hit wall
    } else { // Render Laser
      lasers.get(i).render();
      for (int j = enemies.size()-1; j>=0; j--) { // Loop through enemies
        if ((lasers.get(i).x-enemies.get(j).x)*(lasers.get(i).x-enemies.get(j).x)+(lasers.get(i).y-enemies.get(j).y)*(lasers.get(i).y-enemies.get(j).y)<enemies.get(j).size*enemies.get(j).size&&!lasers.get(i).enemiesHit.hasValue(enemies.get(j).id)) {
          if (enemies.get(j).deathTimer == 0) {
            if (random(1.0)<player.DMCAChance) {
              enemies.get(j).deathTimer = 0.1;
              damageNumbers.add(new DamageNumber(enemies.get(j).x, enemies.get(j).y, "DMCA", #ffd900));
            } else {
              enemies.get(j).damage(lasers.get(i).damage, 1);
            }
            enemies.get(j).knockback(atan2(enemies.get(j).x-lasers.get(i).x, enemies.get(j).y-lasers.get(i).y), player.laserKnockback);
            lasers.get(i).enemiesHit.append(enemies.get(j).id);
            if (enemies.get(j).type == 16 && enemies.get(j).lastAttack < 2000 || enemies.get(j).type == -7) {
              float angle = atan2(lasers.get(i).dx, lasers.get(i).dy)+PI+random(-0.5, 0.5);
              lasers.get(i).dx = sin(angle);
              lasers.get(i).dy = cos(angle);
            }
            if (lasers.get(i).enemiesHit.size()>=player.laserPenetration) {
              lasers.remove(i);
            }
            FloatList visited = new FloatList();
            visited.append(enemies.get(j).id);
            float currentX = enemies.get(j).x;
            float currentY = enemies.get(j).y;
            float closest = 1000000000;
            Enemy closestEnemy = null;
            for (int k = 0; k<player.lightningBounces; k++) {
              closest = 1000000000;
              closestEnemy = null;
              for (int l = 0; l<enemies.size(); l++) {
                if (!visited.hasValue(enemies.get(l).id)&&pow(enemies.get(l).x-currentX, 2)+pow(enemies.get(l).y-currentY, 2)<closest&&enemies.get(l).deathTimer == 0) {
                  closest = pow(enemies.get(l).x-currentX, 2)+pow(enemies.get(l).y-currentY, 2);
                  closestEnemy = enemies.get(l);
                }
              }
              if (closestEnemy!=null&&closest<360000) {
                closestEnemy.damage(player.lightningDamage, 3);
                stroke(255);
                strokeWeight(10);
                line(currentX-window.left, currentY-window.up, closestEnemy.x-window.left, closestEnemy.y-window.up);
                visited.append(closestEnemy.id);
                currentX = closestEnemy.x;
                currentY = closestEnemy.y;
              } else {
                break;
              }
            }
            break;
          }
        }
      }
    }
  }
}

void processEnemies () {
  for (int i = enemies.size()-1; i>=0; i--) { // Process each enemy
    if (!gameOver) {
      enemies.get(i).move();
    }
    enemies.get(i).render();
    if (enemies.get(i).deathTimer > 0) {
      enemies.get(i).deathTimer += 0.1;
      enemies.get(i).size *= 1.05;
      if (enemies.get(i).deathTimer > 1) {
        if (enemies.get(i).type>0) {
          player.enemiesKilled += 1;
        }
        enemies.remove(i);
      }
    }
  }
}

void spawnEnemies() {
  if (upgrading) {
    return;
  }
  if (wave == 10) {
    if (!bossSpawned) {
      bossSpawned = true;
      enemies.add(new Enemy(player.x+400, player.y, -10, PI/4));
    }
  } else if (wave == 20) {
    if (!bossSpawned) {
      bossSpawned = true;
      enemies.add(new Enemy(player.x+500, player.y, -20, PI/4));
      enemies.add(new Enemy(player.x-500, player.y, -21, PI/4));
    }
  } else if (wave == 30) {
    if (!bossSpawned) {
      bossSpawned = true;
      enemies.add(new Enemy(player.x+500, player.y, -30, PI/4));
    }
  } else if (wave == 40) {
    if (!bossSpawned) {
      bossSpawned = true;
      enemies.add(new Enemy(player.x+500, player.y, -40, PI/4));
    }
  } else if (wave == 50) {
    if (!bossSpawned) {
      bossSpawned = true;
      enemies.add(new Enemy(player.x+500, player.y, -50, PI/4));
    }
  } else if (spawnNextEnemy<time && time-waveTimer < 30000) { // Spawn enemy randomly
    bossSpawned = false;
    spawnNextEnemy = time + random(5500/(wave/5+1), 10000/(wave/5+1));
    float randx = random(1920);
    float randy = random(1000);
    float randVal = random(0.9);
    int level = 0;
    for (int i=0; i<spawnChance.length; i++) {
      if (randVal>pow(spawnChance[i], pow(1.2, max(wave-5, 0)))) {
        level++;
      }
    }
    if ((randx-player.x)*(randx-player.x)+(randy-player.y)*(randy-player.y) > 40000) { // prevent enemies from spawning on player
      enemies.add(new Enemy(randx, randy, 3*level+int(random(1, 4))));
    }
  }
}

void reloadLasers() {
  if (time - player.lastReload > player.reloadSpeed) { // Reload lasers
    player.lastReload = time;
    player.chargedLasers += 1;
    if (player.chargedLasers > player.maxChargedLasers) { // Prevent lasers from going over max
      player.chargedLasers = player.maxChargedLasers;
    }
  }
}

void shootLasers() {
  if (upgrading) {
    return;
  }
  if ((mousePressed && mouseButton == LEFT||keyPressed && key == ' ') && time - player.lastShot > 50 && player.chargedLasers > 0) { // Shoot laser
    if (player.chargedLasers == player.maxChargedLasers) {
      player.lastReload = time;
    }
    player.lastShot = time;
    float randomAngle = random(-player.laserScatter, player.laserScatter);
    float damageMultiplier = 1;
    if (random(1.0)<player.criticalHitChance) {
      damageMultiplier = 9;
    }
    player.lasersShot += 1;
    lasers.add(new Laser(player.x, player.y, sin(atan2(mouseX-player.x+window.left, mouseY-player.y+window.up)+randomAngle), cos(atan2(mouseX-player.x+window.left, mouseY-player.y+window.up)+randomAngle), player.laserSpeed, damageMultiplier*pow(player.chargedLasers, 1.5)*player.laserDamage));
    if (random(1.0)<player.tripleLaserChance) {
      player.lasersShot += 2;
      lasers.add(new Laser(player.x, player.y, sin(atan2(mouseX-player.x+window.left, mouseY-player.y+window.up)+randomAngle+PI/6), cos(atan2(mouseX-player.x+window.left, mouseY-player.y+window.up)+randomAngle+PI/6), player.laserSpeed, damageMultiplier*pow(player.chargedLasers, 1.5)*player.laserDamage));
      lasers.add(new Laser(player.x, player.y, sin(atan2(mouseX-player.x+window.left, mouseY-player.y+window.up)+randomAngle-PI/6), cos(atan2(mouseX-player.x+window.left, mouseY-player.y+window.up)+randomAngle-PI/6), player.laserSpeed, damageMultiplier*pow(player.chargedLasers, 1.5)*player.laserDamage));
    }
    player.chargedLasers = 0;
  }
}

void detectEnemyCollision() {
  for (int j = enemies.size()-1; j>=0; j--) {
    if ((player.x-enemies.get(j).x)*(player.x-enemies.get(j).x)+(player.y-enemies.get(j).y)*(player.y-enemies.get(j).y)<enemies.get(j).size*enemies.get(j).size) {
      if (enemies.get(j).deathTimer == 0) {
        enemies.get(j).damage(player.bodyDamage, 0);
        enemies.get(j).poison = max(player.bodyPoison, enemies.get(j).poison);
        enemies.get(j).knockback(atan2(enemies.get(j).x-player.x, enemies.get(j).y-player.y), player.bodyKnockback);
        window.targetLeft += player.shrinkRate;
        window.targetRight -= player.shrinkRate;
        window.targetUp += player.shrinkRate;
        window.targetDown -= player.shrinkRate;
      }
    }
  }
}

void drawWaveBar() {
  if (gameOver) {
    waveTimer = time;
  }
  textAlign(CENTER);
  resetMatrix();
  strokeWeight(30);
  stroke(150);
  line(width/2-200, 50, width/2+200, 50);
  strokeWeight(23);
  stroke(6, 181, 0);
  if (wave%10 == 0 && enemies.size() == 0 && time-waveTimer>3000) {
    upgrading = true;
    waveTimer = time;
    wave += 1;
    player.escapeReady = true;
    window.shrinkRate = log(wave+10)/10-log(11)/10;
  } else if (time-waveTimer<waveLength) {
    line(width/2-200, 50, width/2-200+(time-waveTimer)/75*30000/waveLength, 50);
  } else if (time-waveTimer<2*waveLength) {
    if (enemies.size() < 4&&wave%10>0 || enemies.size() == 0) {
      upgrading = true;
      wave += 1;
      waveTimer = time;
      player.escapeReady = true;
      window.shrinkRate = log(wave+10)/10-log(11)/10;
    } else {
      line(width/2-200, 50, width/2+200, 50);
      strokeWeight(23);
      stroke(181, 0, 0);
      line(width/2-200, 50, width/2-200+(time-waveTimer-waveLength)/75*30000/waveLength, 50);
    }
  } else {
    upgrading = true;
    waveTimer = time;
    wave += 1;
    player.escapeReady = true;
    window.shrinkRate = log(wave+10)/10-log(11)/10;
  }
  textFont(font);
  textSize(20);
  fill(0);
  text("Wave "+wave, width/2, 57);
  if (gameOver) {
    if (window.left<0||enemies.size()>50) {
      window.left = -10;
      window.right = 1910;
      window.up = 0;
      window.down = 1000;
    }
    fill(25, 42, 69, 200);
    noStroke();
    rect(0, 0, width, height);
    textSize(100);
    fill(255);
    text("Game Over", width/2, height/2-100+100*cos(min(max((time-gameOverTimer-1000)/500.0, 0), PI)));
    textAlign(LEFT);
    textSize(40);
    fill(255, -3000+time-gameOverTimer);
    text("Waves survived: "+(wave-1), width/2-200, height/2-100);
    fill(255, -3500+time-gameOverTimer);
    text("Enemies killed: "+player.enemiesKilled, width/2-200, height/2-50);
    fill(255, -4000+time-gameOverTimer);
    text("Damage dealt: "+int(player.damageDealt), width/2-200, height/2);
    fill(255, -4500+time-gameOverTimer);
    text("Lasers shot: "+player.lasersShot, width/2-200, height/2+50);
    fill(255, -5000+time-gameOverTimer);
    text("Bosses killed: "+min((wave-1)/10, 5), width/2-200, height/2+100);
    fill(255, -5500+time-gameOverTimer);
    text("Secret boss killed: False", width/2-200, height/2+150);
  }
}

void checkGameOver() {
  if (width<=120 || height<=120) { // Check for gameover
    gameOver = true;
    window.targetLeft = -10;
    window.targetRight = 1910;
    window.targetUp = 0;
    window.targetDown = 1000;
    if (gameOverTimer == 0) {
      gameOverTimer = time;
    }
  }
}


void upgrade() {
  resetMatrix();
  window.left += (-10-window.left)*0.15;
  window.right += (1910-window.right)*0.15;
  window.up += (-window.up)*0.15;
  window.down += (1000-window.down)*0.15;
  windowMove(int(window.left), int(window.up));
  windowResize(int(window.right-window.left), int(window.down-window.up));
  waveTimer = time;
  fill(25, 42, 69, 200);
  noStroke();
  rect(0, 0, width, height);
  strokeWeight(20);
  fill(200);
  stroke(40, 181, 191);
  rect(width/2-200, height/2-250, 400, 600, 20);
  stroke(194, 0, 107);
  rect(width/2-800, height/2-250, 400, 600, 20);
  stroke(0, 204, 88);
  rect(width/2+400, height/2-250, 400, 600, 20);
  textFont(font2);
  textSize(100);
  fill(255);
  text("UPGRADES", width/2, 150);
  if (upgradeDescriptions.length/6>=wave-1) {
    fill(0);
    textSize(50);
    textAlign(CENTER);
    text(upgradeDescriptions[wave*6-12], width/2-600, height/2-150);
    text(upgradeDescriptions[wave*6-10], width/2, height/2-150);
    text(upgradeDescriptions[wave*6-8], width/2+600, height/2-150);
    fill(0, 179, 30);
    textAlign(LEFT);
    textSize(20);
    text(upgradeDescriptions[wave*6-11], width/2-750, height/2+150);
    text(upgradeDescriptions[wave*6-9], width/2-150, height/2+150);
    text(upgradeDescriptions[wave*6-7], width/2+450, height/2+150);
  } else {
    fill(0);
    textSize(50);
    textAlign(CENTER);
    text("Lucky", width/2-600, height/2-150);
    text("Genius", width/2, height/2-150);
    text("Health", width/2+600, height/2-150);
    fill(0, 179, 30);
    textAlign(LEFT);
    textSize(20);
    text("+1 Luck", width/2-750, height/2+150);
    text("+1 IQ", width/2-150, height/2+150);
    text("+1 Health", width/2+450, height/2+150);
  }
}
void renderStartButton() {
}
// Global variabless
ArrayList<Enemy> enemies = new ArrayList<Enemy>();
int waveTimer = 0;
int wave = 1;
boolean gameOver=false;
int time;
PFont font;
PFont font2;
PFont font3;
float spawnNextEnemy=1000;
Window window = new Window(700, 1200, 200, 700);
int[] keys = {0, 0, 0, 0};
int[] reloadColors = {#9e9e9e, #c40000, #2676ff, #14ad00, #dbd144};
float[] spawnChance = {0.9, 0.9831276482, 0.9972555436, 0.9995562441, 0.9999283176, 0.9999884225, 0.999999698011};
ArrayList<DamageNumber>  damageNumbers = new ArrayList<DamageNumber>();
boolean bossSpawned = false;
boolean upgrading = false;
String state = "Menu";
PImage title;
PImage start;
float startButtonSize = 1;
String username = "";
int gameOverTimer = 0;
int[] finalBossSummons = new int[16];
int waveLength = 30000;
String[] upgradeDescriptions = {
  "Reload", "-10% Reload Speed", "Damage", "+1 Damage", "Laser Speed", "+2 Laser Speed",
  "Knockback", "+1 Knockback", "Frozen Lasers", "Slows down enemies. \n-20% movement speed to enemies", "Stun Lasers", "+0.2 seconds of stun time",
  "Reload", "-20% Reload Speed", "Damage", "+2 Damage", "Laser Speed", "+2 Laser Speed",
  "Movement\nSpeed", "+20% movement speed", "Body damage", "+10 Body damage", "Body\nKnockback", "+2.5 knockback when \nenemies hit you",
  "Poison", "+2 poison per second", "Accurate lasers", "-50% laser scatter", "Charged lasers", "+1 laser charge.\nCharged lasers do more damage.\nLet the laser reload more to charge.",
  "Reload", "-25% Reload Speed", "Damage", "+3 Damage", "Laser Speed", "+2 Laser Speed",
  "Knockback", "+1.5 Knockback", "Frozen Lasers", "Slows down enemies. \n-20% movement speed to enemies", "Stun Lasers", "+0.25 seconds of stun time",
  "Critical hit", "+4% chance to do 9x damage", "Triple Lasers", "+20% chance to shoot 3 lasers \nat once", "DMCA", "+1% chance to arrest an\nenemy for plagiarism",
  "Penetration", "+1 laser penetration\npenetration allows the laser\nto go through enemies", "Expand", "+40 wall expand\nLasers will expand the wall more", "Lightning", "+5 Lightning damage\n+2 Lightning bounce",
  "Reload", "-30% Reload Speed", "Damage", "+4 Damage", "Laser Speed", "+2 Laser Speed",
  "Exploding\nEnemies", "+10 explosion\nEnemies will explode upon death", "Body poison", "+7 body poison\nEnemies will get poisoned \nwhen they hit you", "Damage aura", "+5 aura damage\n+300 aura radius\nEnemies near you will take \ndamage",
  "Poison", "+3 poison per second", "Accurate lasers", "-75% laser scatter", "Charged lasers", "+1 laser charge.\nCharged lasers do more damage.\nLet the laser reload more to charge.",
  "Knockback", "+2 Knockback", "Frozen Lasers", "Slows down enemies. \n-25% movement speed to enemies", "Stun Lasers", "+0.3 seconds of stun time",
  "Critical hit", "+4% chance to do 9x damage", "Triple Lasers", "+20% chance to shoot 3 lasers \nat once", "DMCA", "+1% chance to arrest an\nenemy for plagiarism",
  "Movement\nSpeed", "+20% movement speed", "Body damage", "+20 Body damage", "Body\nKnockback", "+5 knockback when \nenemies hit you",
  "Reload", "-30% Reload Speed", "Damage", "+6 Damage", "Laser Speed", "+3 Laser Speed",
  "Armor", "-40% screen shrink", "Lightning", "+4 Lightning damage\n+7 Lightning bounce", "Escape", "Press ENTER to teleport\nto somewhere random\non the map\nRecharges every wave",
  "Exploding\nEnemies", "+12 explosion\nEnemies will explode upon death", "Body poison", "+8 body poison\nEnemies will get poisoned \nwhen they hit you", "Damage aura", "+7 aura damage\n+200 aura radius\nEnemies near you will take \ndamage",
  "Knockback", "+3 Knockback", "Frozen Lasers", "Slows down enemies. \n-25% movement speed to enemies", "Stun Lasers", "+0.35 seconds of stun time",
  "Gambler", "+2% chance to do 9x damage\n+10% chance to shoot 3 lasers \nat once\n+1% chance to arrest an\nenemy for plagiarism", "Attack", "-15% Reload Speed\n+3 Damage\n+1 Laser Speed", "Stop", "+0.5 Knockback\n-10% movement speed to enemies\n+0.1 seconds of stun time",
  "Reload", "-30% Reload Speed", "Damage", "+6 Damage", "Laser Speed", "+3 Laser Speed",
  "Movement\nSpeed", "+20% movement speed", "Body damage", "+20 Body damage", "Body\nKnockback", "+5 knockback when \nenemies hit you",
  "Critical hit", "+4% chance to do 9x damage", "Triple Lasers", "+20% chance to shoot 3 lasers \nat once", "DMCA", "+1% chance to arrest an\nenemy for plagiarism",
  "Trade", "+5% Reload Speed\n+7 Damage", "Trade", "+50% Reload Speed\n+15 Damage", "Trade", "+500% Reload Speed\n+100 Damage",
  "Poison", "+4 poison per second", "Accurate lasers", "-75% laser scatter", "Lightning", "+6 Lightning Damage\n+3 Lightning bounce",
  "Reload", "-25% Reload Speed", "Damage", "+6 Damage", "Laser Speed", "+3 Laser Speed",
  "Sniper", "+1 penetration\n+7 Laser Speed\n-75% Laser Scatter\n1.5x critical hit chance\n+35% Reload Speed", "Minigun", "-50% Reload Speed\n-2 Laser Speed\n+100% Laser Scatter\n-40% Damage", "Rammer", "+30 Body Damage\n+10 Body Poison\n-50% screen shrink\n-6 Damage",
  "Movement\nSpeed", "+20% movement speed", "Body damage", "+20 Body damage", "Body\nKnockback", "+5 knockback when \nenemies hit you",
  "Penetration", "+1 laser penetration\npenetration allows the laser\nto go through enemies", "Expand", "+40 wall expand\nLasers will expand the wall more", "Lightning", "+5 Lightning damage\n+2 Lightning bounce",
  "Knockback", "+3 Knockback", "Frozen Lasers", "Slows down enemies. \n-25% movement speed to enemies", "Stun Lasers", "+0.4 seconds of stun time",
  "Critical hit", "+4% chance to do 9x damage", "Triple Lasers", "+20% chance to shoot 3 lasers \nat once", "DMCA", "+1% chance to arrest an\nenemy for plagiarism",
  "Body poison", "+15 body poison", "Body Damage", "+50 body damage", "Armor", "-60% screen shrink",
  "Reload", "-25% Reload Speed", "Damage", "+6 Damage", "Laser Speed", "+3 Laser Speed",
  "Gambler", "+2% chance to do 9x damage\n+10% chance to shoot 3 lasers \nat once\n+1% chance to arrest an\nenemy for plagiarism", "Attack", "-15% Reload Speed\n+3 Damage\n+1 Laser Speed", "Stop", "+0.5 Knockback\n-10% movement speed to enemies\n+0.1 seconds of stun time",
  "Lightning", "+8 Lightning damage\n+5 Lightning bounce", "Damage aura", "+15 aura damage\n+300 aura radius", "Fat", "-75% screen shrink\n-50% movement speed\n+50% player size",
  "Exploding\nEnemies", "+14 explosion\nEnemies will explode upon death", "Poison", "+8 poison\n+25 body poison", "DMCA", "+2% chance to arrest an\nenemy for plagiarism",
  "Pacifist", "Trades all your damage \nfor reload\n1 damage -> -4% reload", "Expand", "+50 wall expand", "Confusion", "+10% chance to confuse an enemy\nfor 5 seconds",
  "Turtle", "-90% movement speed\n-80% screen shrink", "Laser SPEED", "+10 laser speed\n+1 penetration", "Good night", "+10 seconds of stun time\n+500% laser reload",
  "Shrinker", "-2% enemy size\n-2% enemy health\n+2% enemy speed", "Expander", "+3% enemy size\n+3% enemy health\n-3% enemy speed", "Cancer", "+4% enemy mutate chance",
  "Reload", "-50% Reload Speed", "Damage", "2x Damage", "Poison", "+50 laser Poison",
  "SPEED", "2x Movement speed", "Lightning", "+25 Lightning damage\n+100 lightning bounce", "Damage aura", "+50 aura damage\n+200 aura radius",
  "Exploding\nLasers", "+25 laser explosion", "Armor", "-75% screen shrink", "Damage", "+33 laser damage",
  "Confusion", "+10% chance to confuse an enemy\n for 5 seconds", "Cancer", "+4% enemy mutate chance", "Critical hit", "+12% chance to do 9x damage",
  "Power", "Single use\nPress F to freeze all\nenemies on screen", "Power", "Single use\nPress F to deal 1000\ndamage to all enemies\non screen", "Power", "Single use\nPress F to mutate all\nenemies on screen",
  "Stun", "+1 second of stun time", "Penetration", "+10 laser penetration", "Exploding\nEnemies", "+20 explosion",
  "Body\nKnockback", "+30 body knockback", "Laser\nKnockback", "+10 laser knockback", "Shrinker", "-2% enemy size\n-2% enemy health\n+2% enemy speed",
  "Reload", "-1% reload speed", "Damage", "+1 laser damage", "Laser Speed", "+0.1 laser speed",
  "Rainbow lasers", "Makes lasers rainbow", "Rainbow player", "Makes you rainbow", "No rainbow", "-100 laser damage",
};

void setup() {
  windowTitle("PolyAttack");
  font = createFont("Perpetua Bold", 10);
  font2 = createFont("Leelawadee Bold", 10);
  title = loadImage("polyattacktitle.png");
  start = loadImage("startbutton.png");
  size(150, 150);
  frameRate(60);
  //player.reloadSpeed = 30;
  //player.shrinkRate = 0.01;
  //player.DMCAChance = 1;
  //player.laserPenetration = 10000;
}

// Runs continuously every frame
void draw() {
  time = millis();
  if (state == "Game") {
    background(200);
    window.move();
    checkGameOver();
    //window.drawGrid(40);
    processLasers();
    if (!gameOver) {
      player.move();
      spawnEnemies();
      reloadLasers();
      shootLasers();
      detectEnemyCollision();
      window.shrink();
      player.render();
    }
    processEnemies();
    drawWaveBar();
    for (int i = damageNumbers.size()-1; i>=0; i--) {
      damageNumbers.get(i).process();
      if (damageNumbers.get(i).life<=0) {
        damageNumbers.remove(i);
      }
    }
    if (upgrading) {
      upgrade();
    }
  } else if (state == "Menu") {
    background(200);
    window.left = 50;
    window.right = 1870;
    window.up = 50;
    window.down = 950;
    window.move();
    textSize(20);
    fill(0);
    textAlign(LEFT);
    text("©2025 Jordan Productions", 10, height-10);
    if (mouseX>width/2-200&&mouseX<width/2+200&&mouseY>height-300&&mouseY<height-100) {
      startButtonSize += (1.3 - startButtonSize)*0.15;
    } else {
      startButtonSize += (1 - startButtonSize)*0.15;
    }
    translate(width/2, height-200);
    scale(startButtonSize);
    image(start, -250, -220, 500, 440);
    resetMatrix();
    translate(800, 200);
    rotate(sin(time/1000.0)/6);
    image(title, -400*(sq(sin(time/1000.0))/2+1), -400*(sq(sin(time/1000.0))/2+1), 800*(sq(sin(time/1000.0))/2+1), 800*(sq(sin(time/1000.0))/2+1));
    resetMatrix();
  } else if (state == "Instructions") {
    background(200);
    window.targetLeft = -10;
    window.targetRight = 1910;
    window.targetUp = 0;
    window.targetDown = 1000;
    window.move();
    textFont(font2);
    textSize(100);
    fill(0);
    textAlign(LEFT);
    text("Instructions", 20, 100);
    textSize(30);
    text("Press ASWD to move\n\nMove your mouse to aim\n\nSPACE or CLICK to shoot (Be careful not to click off the window!)\n\nYou get an upgrade after each wave\n\nIf an enemy hits you, the border shrinks\n\nThe border shrinks by itself over time\n\nGood luck!", 20, 160);
    fill(255);
    textSize(20);
    textAlign(CENTER);
    text("(Press ENTER when your ready!)", width/2, height-70);
    stroke(0);
    strokeWeight(5);
    fill(250);
    rect(width/2-200, height-150, 400, 50);
    textFont(font2);
    fill(0);
    textSize(20);
    textAlign(LEFT);
    text("This is the tale of...", width/2-200, height-160);
    textSize(30);
    if (time%800<400) {
      text(username, width/2-195, height-115);
    } else {
      text(username+"|", width/2-195, height-115);
    }
    fill(200);
    noStroke();
    rect(width/2+203, height-150, 400, 50);
  }
} // End of function

// Detects when key down
void keyPressed() {
  // Checks for ASWD movement
  if (state == "Instructions") {
    if (key>=32&&key<127&&username.length()<24) {
      username += key;
    }
    if (key == 8 && username.length()>0) {
      username = username.substring(0, username.length()-1);
    }
  }
  if (key == 'a' || key == 'A') {
    keys[0] = -1;
  }
  if (key == 's' || key == 'S') {
    keys[1] = 1;
  }
  if (key == 'w' || key == 'W') {
    keys[2] = -1;
  }
  if (key == 'd' || key == 'D') {
    keys[3] = 1;
  }
  if (key == 'n' || key == 'N') {
    waveTimer = -60000;
    gameOver = false;
    window.targetLeft = -10;
    window.targetRight = 1910;
    window.targetUp = 0;
    window.targetDown = 1000;
  }
  if ((key == 'f' || key == 'F') && player.power > 0) {
    if (player.power == 1) {
      for (int i = 0; i < enemies.size(); i++) {
        enemies.get(i).stunTime = time += 1000000;
        enemies.get(i).speed = 0;
      }
    }
    if (player.power == 2) {
      for (int i = 0; i < enemies.size(); i++) {
        enemies.get(i).damage(1000, 1);
      }
    }
    if (player.power == 3) {
      for (int i = 0; i < enemies.size(); i++) {
        if (enemies.get(i).type>0) {
          enemies.get(i).type = int(random(1, enemies.get(i).type));
        }
      }
    }
    player.power = 0;
  }
  if (keyCode == ENTER && player.canEscape && player.escapeReady) {
    player.escape();
  }
  if (state == "Instructions"&&keyCode == ENTER) {
    try {
      Integer.parseInt(username);
      wave = Integer.parseInt(username);
    }
    catch (NumberFormatException e) {
    }
    if (username.equals("Fast")) waveLength = 15000;
    if (username.equals("Faster")) waveLength = 10000;
    if (username.equals("Fastest")) waveLength = 5000;
    if (username.equals("Invincible")) player.shrinkRate = 0;
    if (username.equals("Aimbot")) player.laserScatter = 69420;
    if (username.equals("Hard")) {
      for (int i = 0; i<6; i++) {
        spawnChance[i] = pow(spawnChance[i],2);
      }
    }
    if (username.equals("SPEED")) frameRate(240);
    waveTimer = time;
    window.targetLeft = 700;
    window.targetRight = 1200;
    window.targetUp = 200;
    window.targetDown = 700;
    state = "Game";
  }
} // End of function

// Detects when key up
void keyReleased() {
  // Checks for ASWD movement
  if (key == 'a' || key == 'A') {
    keys[0] = 0;
  }
  if (key == 's' || key == 'S') {
    keys[1] = 0;
  }
  if (key == 'w' || key == 'W') {
    keys[2] = 0;
  }
  if (key == 'd' || key == 'D') {
    keys[3] = 0;
  }
} // End of function

void mousePressed() {
  if (upgrading&&mouseY>height/2-250&&mouseY<height/2+350&&(mouseX>width/2-200&&mouseX<width/2+200||mouseX>width/2-800&&mouseX<width/2-400||mouseX>width/2+400&&mouseX<width/2+800)&&state == "Game") {
    upgrading = false;
    if (mouseX < width / 2 - 400) {
      if (wave == 2) player.reloadSpeed *= 0.9;
      if (wave == 3) player.laserKnockback = 1000;
      if (wave == 4) player.reloadSpeed *= 0.8;
      if (wave == 5) player.movementSpeed *= 1.2;
      if (wave == 6) player.laserPoison += 2;
      if (wave == 7) player.reloadSpeed *= 0.75;
      if (wave == 8) player.laserKnockback = 1500;
      if (wave == 9) player.criticalHitChance += 0.03;
      if (wave == 10) player.laserPenetration += 1;
      if (wave == 11) player.reloadSpeed *= 0.70;
      if (wave == 12) player.explosion += 10;
      if (wave == 13) player.laserPoison += 3;
      if (wave == 14) player.laserKnockback += 2000;
      if (wave == 15) player.criticalHitChance += 0.03;
      if (wave == 16) player.movementSpeed *= 1.2;
      if (wave == 17) player.reloadSpeed *= 0.70;
      if (wave == 18) player.shrinkRate *= 0.6;
      if (wave == 19) player.explosion += 12;
      if (wave == 20) player.laserKnockback += 3000;
      if (wave == 21) {
        player.criticalHitChance += 0.02;
        player.tripleLaserChance += 0.1;
        player.DMCAChance += 0.01;
      }
      if (wave == 22) player.reloadSpeed *= 0.70;
      if (wave == 23) player.movementSpeed *= 1.2;
      if (wave == 24) player.criticalHitChance += 0.04;
      if (wave == 25) {
        player.reloadSpeed *= 1.05;
        player.laserDamage += 7;
      }
      if (wave == 26) player.laserPoison += 4;
      if (wave == 27) player.reloadSpeed *= 0.75;
      if (wave == 28) {
        player.laserPenetration += 1;
        player.laserSpeed += 7;
        player.laserScatter *= 0.25;
        player.reloadSpeed *= 1.35;
        player.criticalHitChance *= 1.5;
      }
      if (wave == 29) player.movementSpeed *= 1.2;
      if (wave == 30) player.laserPenetration += 1;
      if (wave == 31) player.laserKnockback += 3000;
      if (wave == 32) player.criticalHitChance += 0.04;
      if (wave == 33) player.bodyPoison += 15;
      if (wave == 34) player.reloadSpeed *= 0.75;
      if (wave == 35) {
        player.criticalHitChance += 0.02;
        player.tripleLaserChance += 0.1;
        player.DMCAChance += 0.01;
      }
      if (wave == 36) {
        player.lightningDamage += 8;
        player.lightningBounces += 5;
      }
      if (wave == 37) player.explosion += 14;
      if (wave == 38) {
        player.reloadSpeed *= pow(0.96, player.laserDamage);
        player.laserDamage = 0;
      }
      if (wave == 39) {
        player.movementSpeed *= 0.1;
        player.shrinkRate *= 0.2;
      }
      if (wave == 40) player.laserShrink *= 0.98;
      if (wave == 41) player.reloadSpeed *= 0.5;
      if (wave == 42) player.movementSpeed *= 2;
      if (wave == 43) player.laserExplosion += 25;
      if (wave == 44) player.confusionChance += 0.1;
      if (wave == 45) player.power = 1;
      if (wave == 46) player.laserStun += 1000;
      if (wave == 47) player.bodyKnockback += 30000;
      if (wave == 48) player.reloadSpeed *= 0.99;
      if (wave == 49) player.rainbow = 1;
    } else if (mouseX < width / 2 + 200) {
      if (wave == 2) player.laserDamage += 1;
      if (wave == 3) player.laserFreeze *= 0.8;
      if (wave == 4) player.laserDamage += 2;
      if (wave == 5) player.bodyDamage += 10;
      if (wave == 6) player.laserScatter *= 0.5;
      if (wave == 7) player.laserDamage += 3;
      if (wave == 8) player.laserFreeze *= 0.8;
      if (wave == 9) player.tripleLaserChance += 0.2;
      if (wave == 10) player.expandRate += 40;
      if (wave == 11) player.laserDamage += 4;
      if (wave == 12) player.bodyPoison += 7;
      if (wave == 13) player.laserScatter *= 0.25;
      if (wave == 14) player.laserFreeze *= 0.75;
      if (wave == 15) player.tripleLaserChance += 0.2;
      if (wave == 16) player.bodyDamage += 20;
      if (wave == 17) player.laserDamage += 6;
      if (wave == 18) {
        player.lightningDamage += 4;
        player.lightningBounces += 7;
      }
      if (wave == 19) player.bodyPoison += 8;
      if (wave == 20) player.laserFreeze *= 0.75;
      if (wave == 21) {
        player.reloadSpeed *= 0.85;
        player.laserDamage += 3;
        player.laserSpeed += 1;
      }
      if (wave == 22) player.laserDamage += 6;
      if (wave == 23) player.bodyDamage += 20;
      if (wave == 24) player.tripleLaserChance += 0.2;
      if (wave == 25) {
        player.reloadSpeed *= 1.5;
        player.laserDamage += 15;
      }
      if (wave == 26) player.laserScatter *= 0.5;
      if (wave == 27) player.laserDamage += 6;
      if (wave == 28) {
        player.laserSpeed -= 2;
        player.laserScatter *= 2;
        player.laserDamage *= 0.6;
        player.reloadSpeed *= 0.5;
      }
      if (wave == 29) player.bodyDamage += 20;
      if (wave == 30) player.expandRate += 40;
      if (wave == 31) player.laserFreeze *= 0.75;
      if (wave == 32) player.tripleLaserChance += 0.2;
      if (wave == 33) player.bodyDamage += 50;
      if (wave == 34) player.laserDamage += 6;
      if (wave == 35) {
        player.reloadSpeed *= 0.85;
        player.laserDamage += 3;
        player.laserSpeed += 1;
      }
      if (wave == 36) {
        player.auraDamage += 15;
        player.auraRange += 300;
      }
      if (wave == 37) {
        player.laserPoison += 8;
        player.bodyPoison += 25;
      }
      if (wave == 38) player.expandRate += 50;
      if (wave == 39) {
        player.laserSpeed += 10;
        player.laserPenetration += 1;
      }
      if (wave == 40) player.laserShrink *= 1.03;
      if (wave == 41) player.laserDamage *= 2;
      if (wave == 42) {
        player.lightningDamage += 25;
        player.lightningBounces += 100;
      }
      if (wave == 43) player.shrinkRate *= 0.25;
      if (wave == 44) player.cancerChance += 0.04;
      if (wave == 45) player.power = 2;
      if (wave == 46) player.laserPenetration += 10;
      if (wave == 47) player.laserKnockback += 10000;
      if (wave == 48) player.laserDamage += 1;
      if (wave == 49) player.rainbow = 2;
    } else {
      if (wave == 2) player.laserSpeed += 2;
      if (wave == 3) player.laserStun += 200;
      if (wave == 4) player.laserSpeed += 2;
      if (wave == 5) player.bodyKnockback += 2500;
      if (wave == 6) player.maxChargedLasers += 1;
      if (wave == 7) player.laserSpeed += 2;
      if (wave == 8) player.laserStun += 250;
      if (wave == 9) player.DMCAChance += 0.01;
      if (wave == 10) {
        player.lightningDamage += 5;
        player.lightningBounces += 2;
      }
      if (wave == 11) player.laserSpeed += 2;
      if (wave == 12) {
        player.auraDamage += 5;
        player.auraRange += 300;
      }
      if (wave == 13) player.maxChargedLasers += 1;
      if (wave == 14) player.laserStun += 300;
      if (wave == 15) player.DMCAChance += 0.01;
      if (wave == 16) player.bodyKnockback += 5000;
      if (wave == 17) player.laserSpeed += 3;
      if (wave == 18) player.canEscape = true;
      if (wave == 19) {
        player.auraDamage += 7;
        player.auraRange += 200;
      }
      if (wave == 20) player.laserStun += 350;
      if (wave == 21) {
        player.laserKnockback += 500;
        player.laserFreeze *= 0.9;
        player.laserStun += 100;
      }
      if (wave == 22) player.laserSpeed += 3;
      if (wave == 23) player.bodyKnockback += 5000;
      if (wave == 24) player.DMCAChance += 0.01;
      if (wave == 25) {
        player.reloadSpeed *= 6;
        player.laserDamage += 100;
      }
      if (wave == 26) {
        player.lightningDamage += 6;
        player.lightningBounces += 3;
      }
      if (wave == 27) player.laserSpeed += 3;
      if (wave == 28) {
        player.bodyDamage += 30;
        player.bodyPoison += 10;
        player.shrinkRate *= 0.5;
        player.laserDamage -= 6;
      }
      if (wave == 29) player.bodyKnockback += 5000;
      if (wave == 30) {
        player.lightningDamage += 5;
        player.lightningBounces += 2;
      }
      if (wave == 31) player.laserStun += 400;
      if (wave == 32) player.DMCAChance += 0.01;
      if (wave == 33) player.shrinkRate *= 0.5;
      if (wave == 34) player.laserSpeed += 3;
      if (wave == 35) {
        player.laserKnockback += 500;
        player.laserFreeze *= 0.9;
        player.laserStun += 100;
      }
      if (wave == 36) {
        player.shrinkRate *= 0.25;
        player.movementSpeed *= 0.5;
        player.size *= 1.5;
      }
      if (wave == 37) {
        player.DMCAChance += 0.02;
      }
      if (wave == 38) {
        player.confusionChance += 0.1;
      }
      if (wave == 39) {
        player.reloadSpeed *= 6;
        player.laserStun += 10000;
      }
      if (wave == 40) player.cancerChance += 0.04;
      if (wave == 41) player.laserPoison += 50;
      if (wave == 42) {
        player.auraDamage += 50;
        player.auraRange += 200;
      }
      if (wave == 43) player.laserDamage += 33;
      if (wave == 44) player.criticalHitChance += 0.12;
      if (wave == 45) player.power = 3;
      if (wave == 46) player.explosion += 20;
      if (wave == 47) player.laserShrink *= 0.98;
      if (wave == 48) player.laserSpeed += 0.1;
      if (wave == 49) player.laserDamage -= 100;
    }
  } else if (state == "Menu") {
    if (mouseX>width/2-200&&mouseX<width/2+200&&mouseY>height-300&&mouseY<height-100) {
      state = "Instructions";
    }
  }
}
