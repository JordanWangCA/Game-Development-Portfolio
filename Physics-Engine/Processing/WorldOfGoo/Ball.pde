class Connection {
  Ball target;
  float stiffness;
  int type;
  float dist;
  float damp;
  Connection(Ball _target, int _type, float _dist, float _damp, float _stiffness) {
    target = _target;
    type = _type;
    stiffness = _stiffness;
    dist = _dist;
    damp = _damp;
  }
}
void connect(Ball b1, Ball b2, float a, float b, float c) {
  b1.connections.add(new Connection(b2, b1.type, a, b, c));
  b2.connections.add(new Connection(b1, b1.type, a, b, c));
  // for triangles
  for (Connection conn1 : b1.connections) {
    Ball other = conn1.target;
    if (other == b2) continue;
    for (Connection conn2 : b2.connections) {
      if (conn2.target == other) {
        triangles.add(new Triangle(b1, b2, other));
        break;
      }
    }
  }
}

void connect(Ball b1, Ball b2) {
  float dist = dist(b1.x, b1.y, b2.x, b2.y);
  float damp = 0.3;
  float strength = 0.5;
  int type = b1.type;
  if (dist<50) dist = 50;
  if (type == 3) {
    strength = 50;
    damp = 50;
  }
  connect(b1, b2, dist, damp, strength);
}


class Ball {
  static final float maxLen = 151;
  int type;
  float x, y, vx = 0, vy = 0, mass = 1, bouncyness = 0.5, radius = 13;
  float id = random(0, 10000.0);
  float forcex = 0, forcey = 0;
  boolean collision = false;
  boolean tickcollision = false;
  boolean onGround = false;
  int minConnections = 2;
  int maxConnections = 2;
  int state = 0;
  boolean remove = false;
  Wall w = new Wall(0, 0, 0, 0, 0);
  ArrayList<Connection> connections = new ArrayList<Connection>();
  ArrayList<Ball> rconnections = new ArrayList<Ball>();
  Ball(int _type, float _x, float _y) {
    type = _type;
    x = _x;
    y = _y;
    if (type == 1) {
      maxConnections = 2;
    }
    if (type == 2) {
      radius = 10;
    }
    if (type == 3) {
      mass = 400;
    }
    if (type == 4) {
      radius = 100;
      mass = 100;
      maxConnections = 0;
    }
  }
  boolean collision() {
    for (Wall w : walls) {
      if (x+radius > w.x && x-radius < w.x+w.w && y+radius > w.y && y-radius < w.y+w.h) {
        return true;
      }
    }
    return false;
  }
  float move(float p, float dp, boolean vertical) {
    float newp = p+dp;
    if (!vertical) {
      if (dp > 0) {
        for (Wall w : walls) {
          if (p+dp+radius > w.x && p+radius < w.x+w.w && y+radius > w.y && y-radius < w.y+w.h) {
            newp = min(p+dp, w.x-radius);
          }
        }
      } else {
        for (Wall w : walls) {
          if (p+dp-radius < w.x+w.w && p-radius > w.x && y+radius > w.y && y-radius < w.y+w.h) {
            newp = max(p+dp, w.x+w.w+radius);
          }
        }
      }
    } else {
      if (dp > 0) {
        for (Wall w : walls) {
          if (p+dp+radius > w.y && p+radius < w.y+w.h && x+radius > w.x && x-radius < w.x+w.w) {
            newp = min(p+dp, w.y-radius);
          }
        }
      } else {
        for (Wall w : walls) {
          if (p+dp-radius < w.y+w.h && p-radius > w.y && x+radius > w.x && x-radius < w.x+w.w) {
            newp = max(p+dp, w.y+w.h+radius);
          }
        }
      }
    }
    collision = false;
    if (newp != p+dp) {
      collision = true;
      tickcollision = true;
    }
    return newp;
  }
  void tick() {
    if (connections.size()>0) {
      state = 1;
    } else {
      state = 0;
    }
    for (Ball b : rconnections) {
      removeConnection(b);
    }
    rconnections.clear();
  }
  void calcForces() {
    if (type == 2) return;
    tickcollision = false;
    forcex = 0;
    forcey = 0;
    forcey += mass*gravity;
    for (Connection c : connections) {
      float dx = x - c.target.x;
      float dy = y - c.target.y;
      float len = dist(dx, dy);
      if (len>c.dist*2 && mouse.dball == null) {
        rconnections.add(c.target);
        continue;
      }
      if (len != 0) {
        float nx = dx / len;
        float ny = dy / len;

        float stretch = len - c.dist;
        float fs = -c.stiffness * stretch;

        float rvx = vx - c.target.vx;
        float rvy = vy - c.target.vy;
        float rv = rvx * nx + rvy * ny;
        float fd = -c.damp*rv;

        float fnet = fs+fd;

        forcex += fnet * nx;
        forcey += fnet * ny;
      } else {
        forcex += random(-1, 1);
        forcey += random(-1, 1);
      }
    }
    // Ball collisions
    for (Ball b : balls) {
      if (b!=this && this!=mouse.dball && mouse.dball!=b && state == b.state) {
        float dx = x-b.x;
        float dy = y-b.y;
        float dist = dist(b, this);
        float ov = radius + b.radius - dist;
        if (dist != 0) {
          if (ov>0) {
            float nx = dx/dist;
            float ny = dy/dist;
            float rvx = vx - b.vx;
            float rvy = vy - b.vy;
            float rv = rvx * nx + rvy * ny;
            float k = 1;
            float fnet = ov*k;
            float fd = -1.0*sqrt(mass*k)*rv;
            fnet += fd;
            forcex += fnet*nx;
            forcey += fnet*ny;
          }
        } else {
          forcex += random(-1, 1);
          forcey += random(-1, 1);
        }
      }
    }


    forcex += -0.01*vx*mass;
    forcey += -0.01*vy*mass;
    if (onGround) {
      if (abs(vx) < 1) {
        forcex += -vx*mass;
      } else {
        forcex += -0.09*vx*mass;
      }
    }
  }
  void move() {
    vx += forcex/mass*dt;
    vy += forcey/mass*dt;
    if (type == 2) {
      vx = 0;
      vy = 0;
    }
    if (this == mouse.dball) {
      vx = (mouse.x-x);
      vy = (mouse.y-y);
    }
    x = move(x, vx*dt, false);
    if (collision) {
      vx = -vx*bouncyness;
    }
    y = move(y, vy*dt, true);
    if (collision) {
      if (vy < 0) {
        onGround = true;
      } else {
        onGround = false;
      }
      vy = -vy*bouncyness;
    } else {
      onGround = false;
    }
    if (this == mouse.dball) {
      vx = 0;
      vy = 0;
    }
  }
  void render() {
    scroll();
    if (type == 1) {
      fill(0);
      strokeWeight(0);
      circle(x, y, radius*2);
    }
    if (type == 2) {
      strokeWeight(2);
      stroke(0);
      fill(30);
      circle(x, y, radius*2);
      fill(0);
      rect(x-radius/2, y-radius/8, radius, radius/4);
      rect(x-radius/8, y-radius/2, radius/4, radius);
    }
    if (type == 3) {
      fill(0);
      strokeWeight(2);
      stroke(255);
      circle(x, y, radius*2);
    }
    if (type == 4) {
      fill(0);
      strokeWeight(0);
      circle(x, y, radius*2);
    }
  }
  void renderConnections() {
    for (Connection c : connections) {
      scroll();
      strokeWeight(5);
      stroke(50);
      line(x, y, c.target.x, c.target.y);
    }
  }
  void delete() {
    remove = true;
    balls.removeIf(b -> b==this);
  }
  boolean connectedTo(Ball b) {
    for (Connection c : connections) {
      if (c.target == b) {
        return true;
      }
    }
    return false;
  }
  void removeConnection(Ball b) {
    connections.removeIf(c -> c.target == b);
    b.connections.removeIf(c -> c.target == this);
  }
}

Ball ball(int a, float b, float c) {
  Ball p = new Ball(a, b, c);
  balls.add(p);
  return p;
}
void summonSquare(float x, float y, int type) {
  Ball a = ball(type, x, y);
  Ball b = ball(type, x+100, y);
  Ball c = ball(type, x, y+100);
  Ball d = ball(type, x+100, y+100);
  connect(a, b);
  connect(a, c);
  connect(a, d);
  connect(b, c);
  connect(b, d);
  connect(c, d);
}

float dist(Ball a, Ball b) {
  return dist(a.x, a.y, b.x, b.y);
}
class Triangle {
  Ball a, b, c;
  Triangle(Ball q, Ball w, Ball e) {
    a = q;
    b = w;
    c = e;
  }
  boolean inTriangle(Ball p) {
    if (!a.connectedTo(b)||!b.connectedTo(c)||!c.connectedTo(a)) {
      triangles.remove(this);
      return false;
    }
    float x = p.x;
    float y = p.y;
    float x1 = a.x;
    float y1 = a.y;
    float x2 = b.x;
    float y2 = b.y;
    float x3 = c.x;
    float y3 = c.y;
    float denom = (y2 - y3)*(x1 - x3) + (x3 - x2)*(y1 - y3);
    float alpha = ((y2 - y3)*(x - x3) + (x3 - x2)*(y - y3)) / denom;
    float beta  = ((y3 - y1)*(x - x3) + (x1 - x3)*(y - y3)) / denom;
    float gamma = 1.0 - alpha - beta;
    float m = 0.3;
    return (alpha >= -m) && (beta >= -m) && (gamma >= -m);
  }
}
boolean inAnyTriangle(Ball b) {
  for (int i = triangles.size()-1; i>=0; i--) {
    if (triangles.get(i).inTriangle(b)) {
      return true;
    }
  }
  return false;
}
