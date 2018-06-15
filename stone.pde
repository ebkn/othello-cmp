// stone.pde
// stone class

class Stone {
  private int status;
  private boolean highlighted;

  Stone() {
    this.status = NONE;
    this.highlighted = false;
  }

  public int getStatus() {
    return this.status;
  }

  public void setWhite() {
    this.status = WHITE;
    this.turnOffHighlighted();
  }

  public void setBlack() {
    this.status = BLACK;
    this.turnOffHighlighted();
  }

  public void setNone() {
    this.status = NONE;
  }

  public void reverse() {
    if (this.status == NONE) {
      println("error type");
      return;
    }
    this.status = this.status == BLACK ? WHITE : BLACK;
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

  public boolean isHighlighted() {
    return this.highlighted;
  }
}
