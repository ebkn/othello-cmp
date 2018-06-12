// stone.pde

class Stone {
  final int HIGHLIGHTED_COLOR = #FDD835;
  final int BLACK_COLOR = #212121;
  final int WHITE_COLOR = #E0E0E0;

  private int x;
  private int y;
  private int status;
  private boolean highlighted;
  private int size;
  private int stoneSize;

  Stone(int x, int y, int size) {
    this.x = x;
    this.y = y;
    this.status = NONE;
    this.highlighted = false;
    this.size = size;
    this.stoneSize = (int)(size * 0.7);
  }

  public int getStatus() {
    return this.status;
  }

  public void setWhite() {
    this.status = WHITE;
    this.turnOffHighlighted();
    // println(x + ", " + y + " : NONE to WHITE");
  }

  public void setBlack() {
    this.status = BLACK;
    this.turnOffHighlighted();
    // println(x + ", " + y + " : NONE to BLACK");
  }

  public void setNone() {
    this.status = NONE;
    // println(x + ", " + y + " : set NONE");
  }

  public void reverse() {
    if (this.status == NONE) {
      println("error type");
      return;
    }
    this.status = this.status == BLACK ? WHITE : BLACK;
    // println(x + ", " + y + " : reverse to " + this.status);
  }

  public boolean isPresent() {
    return this.status != NONE;
  }

  public void turnOnHighlighted() {
    this.highlighted = true;
  }

  public void turnOffHighlighted() {
    this.highlighted = false;
  }

  public void drawStone(int turn) {
    switch (this.status) {
      case NONE:
        if (this.highlighted) {
          noStroke();
          switch (turn) {
            case BLACK:
              fill(this.BLACK_COLOR, 100);
              break;
            case WHITE:
              fill(this.WHITE_COLOR, 100);
              break;
            default:
              println("error type");
              return;
          }
          break;
        }
        return;
      case BLACK:
        stroke(this.BLACK_COLOR);
        fill(this.BLACK_COLOR);
        break;
      case WHITE:
        stroke(this.WHITE_COLOR);
        fill(this.WHITE_COLOR);
        break;
      default: println("error type");
    }
    ellipse((this.x*2+1)*this.size/2, (this.y*2+1)*this.size/2, this.stoneSize, this.stoneSize);
  }

  public int getStaticWeight() {
    int posX = x < 4 ? x : (7-x);
    int posY = y < 4 ? y : (7-y);
    if (posX + posY == 0) {
      return 30;
    } else if (posX + posY == 1) {
      return -12;
    } else if (posX==1 && posY==1) {
      return -15;
    } else if ((posX + posY == 2) || (posX==2 && posY==2)) {
      return 0;
    } else {
      return -1;
    }
  }
}
