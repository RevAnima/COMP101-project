// Maze — a small 2D maze game you can drop into any Processing sketch.
//
// Put this file in your sketch folder (it shows up as a new tab), then:
//
//   Maze maze;
//
//   void setup() {
//     size(800, 700);
//     maze = new Maze(200, 50);          // top-left corner of the 400 x 600 game area
//   }
//
//   void draw() {
//     background(244);
//     // ... your own drawing, including your button ...
//     maze.display();                    // draws nothing while the maze is closed
//   }
//
//   void mousePressed() {
//     if (yourButtonWasClicked && !maze.isOpen()) maze.open();
//   }
//
//   void keyPressed() {
//     maze.keyPressed();                 // arrow keys / WASD while the maze is open
//   }
//
// The maze closes itself shortly after the player walks out of the exit.

class Maze {
  // Game area
  float x, y;
  float w = 400, h = 600;

  // Grid size
  final int NX = 6;   // columns
  final int NY = 9;   // rows

  final int[] DX = { 0, 1, 0, -1 };
  final int[] DY = { -1, 0, 1, 0 };

  // walls[row][col][d]: d = 0 north, 1 east, 2 south, 3 west; true = wall present
  boolean[][][] walls;
  int px, py;
  boolean open = false;
  boolean done = false;
  int doneAt;
  int closeDelay = 400;   // ms to show the finish before closing

  Maze(float x, float y) {
    this.x = x;
    this.y = y;
  }

  Maze(float x, float y, float w, float h) {
    this(x, y);
    this.w = w;
    this.h = h;
  }

  // Start a new random maze and show it
  void open() {
    generate();
    px = 0;
    py = 0;
    done = false;
    open = true;
  }

  void close() {
    open = false;
  }

  boolean isOpen() {
    return open;
  }

  // Call every frame from draw(), after your own drawing so it sits on top
  void display() {
    if (!open) return;
    if (done && millis() - doneAt > closeDelay) {
      close();
      return;
    }

    // If the host sketch uses rectMode(CENTER), x and y are the center of the
    // game area; otherwise they are its top-left corner.
    float left = (g.rectMode == CENTER) ? x - w / 2 : x;
    float top  = (g.rectMode == CENTER) ? y - h / 2 : y;

    pushStyle();
    rectMode(CORNER);

    // Background panel
    stroke(223, 225, 230);
    strokeWeight(1);
    fill(255);
    rect(left, top, w, h);

    // Maze geometry, centered inside the panel
    float c = min(w * 0.84 / NX, h * 0.84 / NY);
    float padX = left + (w - c * NX) / 2;
    float padY = top + (h - c * NY) / 2;

    // Exit arrow
    noStroke();
    fill(31, 157, 106);
    float ex = padX + NX * c + c * 0.25;
    float ey = padY + (NY - 0.5) * c;
    triangle(ex - c * 0.12, ey - c * 0.18, ex + c * 0.14, ey, ex - c * 0.12, ey + c * 0.18);

    // Walls
    stroke(17, 19, 24);
    strokeWeight(max(2, c * 0.05));
    strokeCap(PROJECT);
    for (int r = 0; r < NY; r++) {
      for (int col = 0; col < NX; col++) {
        float X = padX + col * c, Y = padY + r * c;
        if (walls[r][col][0]) line(X, Y, X + c, Y);
        if (walls[r][col][3]) line(X, Y, X, Y + c);
        if (r == NY - 1 && walls[r][col][2]) line(X, Y + c, X + c, Y + c);
        if (col == NX - 1 && walls[r][col][1]) line(X + c, Y, X + c, Y + c);
      }
    }

    // Player
    noStroke();
    fill(47, 91, 216);
    circle(padX + (px + 0.5) * c, padY + (py + 0.5) * c, c * 0.56);

    popStyle();
  }

  // Call from your sketch's keyPressed(). Returns true if the maze used the key.
  boolean keyPressed() {
    if (!open) return false;
    int d = -1;
    if (key == CODED) {
      if (keyCode == UP) d = 0;
      else if (keyCode == RIGHT) d = 1;
      else if (keyCode == DOWN) d = 2;
      else if (keyCode == LEFT) d = 3;
    } else {
      char k = Character.toLowerCase(key);
      if (k == 'w') d = 0;
      else if (k == 'd') d = 1;
      else if (k == 's') d = 2;
      else if (k == 'a') d = 3;
    }
    if (d < 0) return false;
    move(d);
    return true;
  }

  void move(int d) {
    if (done || walls[py][px][d]) return;
    int nx = px + DX[d], ny = py + DY[d];

    if (nx == NX && ny == NY - 1) {   // walked out of the exit
      px = nx;
      py = ny;
      done = true;
      doneAt = millis();
      return;
    }
    if (nx < 0 || ny < 0 || nx >= NX || ny >= NY) return; // entrance leads nowhere

    px = nx;
    py = ny;
  }

  // Randomized depth-first search
  void generate() {
    walls = new boolean[NY][NX][4];
    for (int r = 0; r < NY; r++)
      for (int col = 0; col < NX; col++)
        for (int d = 0; d < 4; d++)
          walls[r][col][d] = true;

    boolean[][] seen = new boolean[NY][NX];
    ArrayList<int[]> stack = new ArrayList<int[]>();
    stack.add(new int[] { 0, 0 });
    seen[0][0] = true;

    while (stack.size() > 0) {
      int[] cur = stack.get(stack.size() - 1);
      int cx = cur[0], cy = cur[1];

      IntList options = new IntList();
      for (int d = 0; d < 4; d++) {
        int nx = cx + DX[d], ny = cy + DY[d];
        if (nx >= 0 && ny >= 0 && nx < NX && ny < NY && !seen[ny][nx]) options.append(d);
      }

      if (options.size() == 0) {
        stack.remove(stack.size() - 1);
        continue;
      }

      int d = options.get(int(random(options.size())));
      int nx = cx + DX[d], ny = cy + DY[d];
      walls[cy][cx][d] = false;
      walls[ny][nx][(d + 2) % 4] = false;
      seen[ny][nx] = true;
      stack.add(new int[] { nx, ny });
    }

    walls[0][0][3] = false;            // entrance: left side of top-left cell
    walls[NY - 1][NX - 1][1] = false;  // exit: right side of bottom-right cell
  }
}
