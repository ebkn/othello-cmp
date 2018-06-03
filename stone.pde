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
    if (status != NONE) {
      println("error type");
      return;
    }
    this.status = WHITE;
    this.turnOffHighlighted();
    println(x + ", " + y + " : NONE to WHITE");
  }

  public void setBlack() {
    if (status != NONE) {
      println("error type");
      return;
    }
    this.status = BLACK;
    this.turnOffHighlighted();
    println(x + ", " + y + " : NONE to BLACK");
  }

  public void reverse() {
    if (this.status == NONE) {
      println("error type");
      return;
    }
    this.status = this.status == BLACK ? WHITE : BLACK;
    println(x + ", " + y + " : reverse to " + this.status);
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
}
