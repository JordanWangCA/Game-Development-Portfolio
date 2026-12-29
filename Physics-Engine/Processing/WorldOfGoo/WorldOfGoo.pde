class Wall {
  int type;
  float x, y, w, h;
  Wall(int _type, float _x, float _y, float _width, float _height) {
    type = _type;
    x = _x;
    y = _y;
    w = _width;
    h = _height;
  }
  void render() {
    scroll();
    strokeWeight(1);
    stroke(0);
    fill(0);
    rect(x, y, w, h);
  }
}

void wall(int a, float b, float c, float d, float e) {
  walls.add(new Wall(a, b, c, d, e));
}


void scroll() {
  resetMatrix();
  scale(scale, -scale);
  translate(-scrollx+600/scale, scrolly-400/scale);
}

PVector transform(float x, float y) {
  return new PVector((x / scale) + scrollx - 600/scale, -(y / scale) - scrolly + 400/scale);
}
PVector untransform(float X, float Y) {
  return new PVector((X - scrollx + 600/scale) * scale, -(Y + scrolly - 400/scale) * scale);
}


float scrollx = 0;
float scrolly = 0;
float scale = 1;
float gravity = -1;
ArrayList<Wall> walls = new ArrayList<Wall>();
ArrayList<Ball> balls = new ArrayList<Ball>();
int time = 0;
int fps = 30;
float dt = 1.0/fps;
ArrayList<Triangle> triangles = new ArrayList<Triangle>();
Mouse mouse = new Mouse();

void setup() {
  frameRate(fps);
  size(1200, 800);
  wall(1, -2000, 0, 4000, 100);
  wall(1, -550, 0, 50, 500);
  wall(1, 500, 0, 50, 500);
  //wall(1, -250, 500, 500, 50);
  ball(2, 0, 300);
  ball(1, 0, 400);
  ball(1, 100, 400);
  ball(2, 100, 300);
  for (int i = 0; i< 20; i++) ball(1,random(-500,500),random(100,500));
  connect(balls.get(0),balls.get(1));
  connect(balls.get(0),balls.get(2));
  connect(balls.get(0),balls.get(3));
  connect(balls.get(1),balls.get(2));
  connect(balls.get(1),balls.get(3));
  connect(balls.get(2),balls.get(3));
}

void draw() {
  time++;
  background(100);
  mouse.tick();
  for (int i = 0; i < fps; i++) {
    for (Ball b : balls) {
      b.tick();
      b.calcForces();
    }
    for (Ball b : balls) {
      b.move();
    }
  }
  for (Ball b : balls) {
    b.renderConnections();
  }
  for (Wall w : walls) {
    w.render();
  }
  mouse.renderPossibleConnections();
  for (Ball b : balls) {
    b.render();
  }
  mouse.render();
  //if (key == 'p') {
  //   for (Ball b: balls) {
  //     for (Connection c: b.connections) {
  //       c.stiffness = 100;
  //     }
  //   }
  //}
}
