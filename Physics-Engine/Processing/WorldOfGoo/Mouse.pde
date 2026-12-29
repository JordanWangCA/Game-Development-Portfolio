class Mouse {
  float x, y, state;
  float lastx, lasty;
  Ball dball = null;
  Ball cball = null;
  ArrayList<PVector> path = new ArrayList<PVector>();
  ArrayList<Ball> closeBalls = new ArrayList<Ball>();
  Mouse() {
    x = 0;
    y = 0;
    state = 1;
  }
  void tick() {
    lastx = x;
    lasty = y;
    x = transform(mouseX, mouseY).x;
    y = transform(mouseX, mouseY).y;

    // Calculate paths
    for (int i = 0; i< 15; i++) if (path.size()>2) path.remove(0);
    if (path.size()<2) path.add(new PVector(x, y));
    float pathx = path.get(path.size()-1).x;
    float pathy = path.get(path.size()-1).y;
    while (dist(pathx, pathy, x, y)>scale) {
      pathx += scale*(x-pathx)/dist(pathx, pathy, x, y);
      pathy += scale*(y-pathy)/dist(pathx, pathy, x, y);
      path.add(new PVector(pathx, pathy));
    }
    path.add(new PVector(x, y));
    while (path.size()>100) path.remove(1);

    // Get closest ball
    cball = null;
    float closest = 10e9;
    for (Ball b : balls) {
      if (dist(b.x, b.y, mouse.x, mouse.y)<50/scale && dist(b.x, b.y, mouse.x, mouse.y) < closest && (b.state != 1 || key == 'o')) {
        cball = b;
        closest = dist(b.x, b.y, mouse.x, mouse.y);
      }
    }

    // Scroll when mouse on edge
    boolean autoscroll = false;
    if (dball != null) {
      cball = dball;
      if (!autoscroll) {
        float scrollspeed = 30;
        float d;
        d = transform(150, 0).x - cball.x;
        if (d > 0) scrollx -= scale * scrollspeed * (d/150.0);
        d = cball.x - transform(width-150, 0).x;
        if (d > 0) scrollx += scale * scrollspeed * (d/150.0);
        d = transform(0, 150).y-cball.y;
        if (d < 0) scrolly += scale * scrollspeed * (d/150.0);
        d = cball.y-transform(0, height-150).y;
        if (d < 0) scrolly -= scale * scrollspeed * (d/150.0);
      }
    }
    if (autoscroll) {
      float scrollspeed = 30;
      float d;
      d = transform(150, 0).x - x;
      if (d > 0) scrollx -= scale * scrollspeed * (d/150.0);
      d = x - transform(width-150, 0).x;
      if (d > 0) scrollx += scale * scrollspeed * (d/150.0);
      d = transform(0, 150).y-y;
      if (d < 0) scrolly += scale * scrollspeed * (d/150.0);
      d = y-transform(0, height-150).y;
      if (d < 0) scrolly -= scale * scrollspeed * (d/150.0);
    }
    // Find possible connections
    if (dball != null && !inAnyTriangle(dball)) {
      closeBalls.clear();
      for (Ball b : balls) {
        if (b == dball || b.state == 0) continue;
        float d = dist(b,dball);
        //if (d < 50) {
        //  continue;
        //}
        if (d <= Ball.maxLen) {
          closeBalls.add(b);
        }
      }
      if (dball.connections.size()>0) {
        closeBalls.clear();
      } else {
        closeBalls.sort((a, b) -> {
          float da = dist(a,dball);
          float db = dist(b,dball);
          return Float.compare(da, db);
        }
        );
        float sum = 0;
        float largest = Ball.maxLen+1;
        for (Ball b: closeBalls) {
          sum += dist(b,dball);
          if (sum>dball.maxConnections*130.0) {
            largest = dist(b,dball);
            break;
          }
        }
        float l = largest;
        closeBalls.removeIf(b->dist(dball,b)>=l);
      }
    }
    if (dball != null && inAnyTriangle(dball)) closeBalls.clear();
  }
  void releaseBall() {
    boolean lineConnection = false;
    if (closeBalls.size()>=2) {
      for (int i=0; i<closeBalls.size()-1; i++) {
        for (int j=i; j<closeBalls.size(); j++) {
          Ball b1 = closeBalls.get(i);
          Ball b2 = closeBalls.get(j);
          if (abs(atan2(b1.y-dball.y, b1.x-dball.x)-atan2(dball.y-b2.y, dball.x-b2.x))<PI/4 && dist(b1.x, b1.y, b2.x, b2.y)<150) {
            connect(b1,b2);
            dball.delete();
            lineConnection = true;
            break;
          }
        }
        if (lineConnection) break;
      }
    }
    if (!lineConnection && closeBalls.size()>=dball.minConnections) {
      for (int i = 0; i<min(dball.maxConnections, closeBalls.size()); i++) {
        Ball b = closeBalls.get(i);
        connect(b, dball);
      }
    }
    if (closeBalls.size()==0) {
      dball.vx = (x-lastx)/4;
      dball.vy = (y-lasty)/4;
    }
    dball = null;
    cball = null;
  }
  void render() {
    scroll();
    if (cball != null) {
      strokeWeight(2);
      stroke(255);
      fill(0);
      float d = -time/30.0;
      float L = 40;
      float W = 20;
      float T = -15;
      for (int i = 0; i < 4; i++) {
        float angle = d + i * HALF_PI;
        float tipX = cball.x + T * cos(angle);
        float tipY = cball.y + T * sin(angle);
        float baseCX = cball.x - L * cos(angle);
        float baseCY = cball.y - L * sin(angle);
        float bx1 = baseCX + (W/2) * cos(angle + HALF_PI);
        float by1 = baseCY + (W/2) * sin(angle + HALF_PI);
        float bx2 = baseCX + (W/2) * cos(angle - HALF_PI);
        float by2 = baseCY + (W/2) * sin(angle - HALF_PI);
        triangle(tipX, tipY, bx1, by1, bx2, by2);
      }
    } else if (true) {
      float w = 5;
      strokeWeight(w);
      stroke(255);
      for (int i = 0; i<path.size()-1; i++) {
        w += 15.0/(path.size()-1.0);
        strokeWeight(w);
        line(path.get(i).x, path.get(i).y, path.get(i+1).x, path.get(i+1).y);
      }
      w = 3;
      strokeWeight(w);
      stroke(0);
      for (int i = 0; i<path.size()-1; i++) {
        w += 15.0/(path.size()-1.0);
        strokeWeight(w);
        line(path.get(i).x, path.get(i).y, path.get(i+1).x, path.get(i+1).y);
      }
    }
  }
  void renderPossibleConnections() {
    if (dball != null) {
      boolean lineConnection = false;
      if (closeBalls.size()>=2) {
        for (int i=0; i<closeBalls.size()-1; i++) {
          for (int j=i; j<closeBalls.size(); j++) {
            Ball b1 = closeBalls.get(i);
            Ball b2 = closeBalls.get(j);
            if (abs(atan2(b1.y-dball.y, b1.x-dball.x)-atan2(dball.y-b2.y, dball.x-b2.x))<PI/4 && dist(b1.x, b1.y, b2.x, b2.y)<150) {
              strokeWeight(10);
              stroke(255, 100);
              line(b1.x, b1.y, b2.x, b2.y);
              lineConnection = true;
              break;
            }
          }
          if (lineConnection) break;
        }
      }
      if (!lineConnection && closeBalls.size()>=dball.minConnections) {
        for (int i = 0; i<min(dball.maxConnections, closeBalls.size()); i++) {
          Ball b = closeBalls.get(i);
          strokeWeight(10);
          stroke(255, 100);
          line(dball.x, dball.y, b.x, b.y);
        }
      }
    }
  }
}

void mousePressed() {
  if (mouseButton == LEFT) {
    if (mouse.cball != null) {
      mouse.dball = mouse.cball;
    }
  }
  if (mouseButton == RIGHT) {
    ball(1, mouse.x, mouse.y);
  }
}

void mouseDragged() {
  if (mouseButton == CENTER || mouseButton == LEFT && mouse.cball == null) {
    scrollx += (pmouseX-mouseX)/scale;
    scrolly += (pmouseY-mouseY)/scale;
  }
}

void mouseReleased() {
  if (mouse.dball != null) {
    mouse.releaseBall();
  }
}

void mouseWheel(MouseEvent event) {
  PVector oldMouse = transform(mouseX, mouseY);
  scale *= pow(1.1, -event.getCount());
  scale = constrain(scale, 0.1, 10);
  PVector newMouse = transform(mouseX, mouseY);
  scrollx -= newMouse.x-oldMouse.x;
  scrolly += newMouse.y-oldMouse.y;
}
