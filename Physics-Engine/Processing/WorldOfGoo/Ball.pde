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
  connect(b1, b2, dist, damp, strength);
}

class Triangle {
  Ball a, b, c;
  Triangle(Ball q, Ball w, Ball e) {
    a = q;
    b = w;
    c = e;
  }
  boolean inTriangle(Ball p) {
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
    float m = 0.5;
    return (alpha >= -m) && (beta >= -m) && (gamma >= -m);
  }
}
boolean inAnyTriangle(Ball b) {
  for (Triangle t : triangles) {
    if (t.inTriangle(b)) {
      return true;
    }
  }
  return false;
}


class Ball {
  int type;
  float x, y, vx = 0, vy = 0, mass, bouncyness = 0.5, radius = 13;
  float id = random(0, 10000.0);
  float forcex = 0, forcey = 0;
  boolean collision = false;
  boolean tickcollision = false;
  boolean onGround = false;
  int minConnections = 2;
  int maxConnections = 2;
  int state = 0;
  Wall w = new Wall(0, 0, 0, 0, 0);
  ArrayList<Connection> connections = new ArrayList<Connection>();
  Ball(int _type, float _x, float _y) {
    type = _type;
    x = _x;
    y = _y;
    if (type == 1) {
      mass = 1;
      maxConnections = 3;
    }
    if (type == 2) mass = 1;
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
    if (connections.size()>0) state = 1;
  }
  void calcForces() {
    tickcollision = false;
    forcex = 0;
    forcey = 0;
    forcey += mass*gravity;
    for (Connection c : connections) {
      float dx = x - c.target.x;
      float dy = y - c.target.y;
      float len = dist(dx, dy, 0, 0);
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
        //forcex += -c.damp*rvx*mass;
        //forcey += -c.damp*rvy*mass;
      } else {
        forcex += random(-1, 1);
        forcey += random(-1, 1);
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
    // move ball out of wall
    //float maxStep = 50;
    //float step = 1;
    //while (collision() && step <= maxStep) {
    //  boolean moved = false;
    //  float[][] directions = {{0,-1},{1/sqrt(2),-1/sqrt(2)},{1,0},{1/sqrt(2),1/sqrt(2)},{0,1},{-1/sqrt(2),1/sqrt(2)},{-1,0},{-1/sqrt(2),-1/sqrt(2)}};
    //  for (int i = 0; i < directions.length; i++) {
    //    x += directions[i][0] * step;
    //    y += directions[i][1] * step;
    //    if (!collision()) {
    //      moved = true;
    //      break;
    //    } else {
    //      x -= directions[i][0] * step;
    //      y -= directions[i][1] * step;
    //    }
    //  }

    //  if (!moved) step += 1;
    //}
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
    fill(0);
    strokeWeight(0);
    circle(x, y, radius*2);
  }
  void renderConnections() {
    for (Connection c : connections) {
      scroll();
      strokeWeight(5);
      stroke(50);
      line(x, y, c.target.x, c.target.y);
    }
  }
}

void ball(int a, float b, float c) {
  balls.add(new Ball(a, b, c));
}
