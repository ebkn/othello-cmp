// othello.pde
// main program

final int SIZE = 100;
final int NONE = 0;
final int BLACK = 1;
final int WHITE = 2;

Stone[][] field;
boolean blackTurn = true;
int turnCount = 0;
boolean passed = false;
int passingTime = 0;
boolean finished = false;

int blackCount = 0;
int whiteCount = 0;
boolean computerEnabled = true;

void setup() {
  // please set window size as SIZE * 8
  size(800, 800);
  setFont();

  field = new Stone[8][8];
  for (int i=0; i<8; i++) {
    for (int j=0; j<8; j++) {
      field[i][j] = new Stone();
    }
  }
  if (computerEnabled) initializeForComputer();
  setInitialStones();
  // setExample();
  countStones();
  setHighlightedStones();
}

void draw() {
  drawOthelloField(field, currentStone());

  if (finished) finish();

  if (!finished && passingTime > 0) {
    drawPassDialog();
    passingTime++;
    if (passingTime == 60) {
      toggleTurn();
      passingTime = 0;
      setHighlightedStones();
      passed = true;
    }
  }
}

void mousePressed() {
  if (passingTime > 0) return;

  int x = mouseX/SIZE;
  int y = mouseY/SIZE;

  println(x + ", " + y + " was pressed.");
  if (field[x][y].isPresent()) {
    println(x + ", " + y + " has already taken.");
    return;
  }
  if (!canPutAt(x, y, field)) {
    println(x + ", " + y + " can't be put.");
    return;
  }

  setStone(x, y, field);
  reverseStonesBy(x, y, field);
  toggleTurn();

  setHighlightedStones();
  countStones();

  if (computerEnabled) {
    autoPutStone(turnCount);
    toggleTurn();
    setHighlightedStones();
    countStones();
  }
}

int currentStone() {
  return blackTurn ? BLACK : WHITE;
}
int oppositeStone() {
  return blackTurn ? WHITE : BLACK;
}

void toggleTurn() {
  blackTurn = !blackTurn;
  turnCount++;
  println(blackTurn ? "[black]" : "[white]");
}

void setStone(int x, int y, Stone[][] targetField) {
  if (blackTurn) targetField[x][y].setBlack();
  else targetField[x][y].setWhite();
}

boolean canPutAt(int x, int y, Stone[][] targetField) {
  if (targetField[x][y].isPresent()) return false;
  boolean canPut = false;
  for (int j=-1; j<=1; j++) {
    for (int i=-1; i<=1; i++) {
      if (i==0 && j==0) continue;
      canPut = canPut || checkStone(x, y, i, j, targetField);
    }
  }
  return canPut;
}

boolean checkStone(int x, int y, int dx, int dy, Stone[][] targetField) {
  if (x+dx<0 || x+dx>7 || y+dy<0 || y+dy>7) return false;
  Stone nextStone = targetField[x+dx][y+dy];
  if (nextStone.getStatus() != oppositeStone()) return false;

  for (int k=2; k<8; k++) {
    int i=x+dx*k;
    int j=y+dy*k;
    if (i<0 || i>7 || j<0 || j>7) return false;

    switch (targetField[i][j].getStatus()) {
      case NONE: return false;
      case BLACK:
        if (blackTurn) return true;
        break;
      case WHITE:
        if (!blackTurn) return true;
        break;
      default: println("error type");
    }
  }
  return false;
}

void reverseStonesBy(int x, int y, Stone[][] targetField) {
  for (int j=-1; j<=1; j++) {
    for (int i=-1; i<=1; i++) {
      if (i==0 && j==0) continue;
      if (checkStone(x, y, i, j, targetField)) {
        for (int k=1; k<8; k++) {
          int ii=x+i*k;
          int jj=y+j*k;
          if (ii<0 || ii>7 || jj<0 || jj>7 || targetField[ii][jj].getStatus() != oppositeStone()) break;
          targetField[ii][jj].reverse();
        }
      }
    }
  }
}

void setHighlightedStones() {
  int count = 0;
  for (int i=0; i<8; i++) {
    for (int j=0; j<8; j++) {
      if (canPutAt(i, j, field)) {
        field[i][j].turnOnHighlighted();
        count++;
      } else {
        field[i][j].turnOffHighlighted();
      }
    }
  }
  if (count == 0) {
    if (passed) {
      finished = true;
      passed = false;
      return;
    }
    println("[PASS]");
    passingTime++;
  }
}

void countStones() {
  blackCount = 0;
  whiteCount = 0;
  for (int j=0; j<8; j++) {
    for (int i=0; i<8; i++) {
      switch (field[i][j].getStatus()) {
        case BLACK:
          blackCount++;
          break;
        case WHITE:
          whiteCount++;
          break;
        default: break;
      }
    }
  }
  println("[white] " + whiteCount + " [black] " + blackCount);
}

void finish() {
  drawFinishDialog(blackCount, whiteCount);
}


/* set initial stones */

void setInitialStones() {
  field[4][3].setBlack();
  field[3][4].setBlack();
  field[3][3].setWhite();
  field[4][4].setWhite();
}

void setExample() {
  int type = int(random(3));
  switch (type) {
    case 0:
      field[0][3].setBlack();
      for (int i=1; i<7; i++) field[i][3].setWhite();
      break;
    case 1:
      field[0][3].setBlack();
      for (int i=1; i<7; i++) field[i][3].setWhite();
      field[3][3].setBlack();
      break;
    case 2:
      field[0][3].setBlack();
      for (int i=1; i<6; i++) field[i][3].setWhite();
      field[3][3].setBlack();
      break;
    default:
      setInitialStones();
  }
}
