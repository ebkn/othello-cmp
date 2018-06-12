// othello.pde

final int SIZE = 100;
final int NONE = 0;
final int BLACK = 1;
final int WHITE = 2;
final int FIELD_COLOR = #4CAF50;

Stone[][] field;
Stone[][] expectedField;
boolean blackTurn = true;
boolean passed = false;
int passingTime = 0;
boolean finished = false;

int blackCount = 0;
int whiteCount = 0;
// for static evaluation
int blackStaticValue = 0;
int whiteStaticValue = 0;

PFont font;

boolean aiEnabled = true;

void setup() {
  // please set window size as SIZE * 8
  size(800, 800);
  field = new Stone[8][8];
  expectedField = new Stone[8][8];
  for (int i=0; i<8; i++) {
    for (int j=0; j<8; j++) {
      field[i][j] = new Stone(i, j, SIZE);
      expectedField[i][j] = new Stone(i, j, SIZE);
    }
  }
  setInitialStones();
  // setExample();
  countStones();
  setHighlightedStones();

  println("[black]");

  font = createFont("SauceCodePro Nerd Font", 60);
  textFont(font);
}

void draw() {
  background(FIELD_COLOR);

  // lines
  stroke(0);
  for (int i=1; i<8; i++) {
    line(i*SIZE, 0, i*SIZE, height);
    line(0, i*SIZE, width, i*SIZE);
  }

  // draw stones
  noStroke();
  for (int i=0; i<8; i++) {
    for (int j=0; j<8; j++) {
      field[i][j].drawStone(currentStone());
    }
  }

  if (passingTime > 0) {
    drawPassDialog();
    passingTime++;
    if (passingTime == 60) {
      toggleTurn();
      passingTime = 0;
      setHighlightedStones();
      passed = true;
    }
  }
  if (finished) {
    finish();
  }
}
void mousePressed() {
  if (passingTime > 0) return;

  int x = mouseX/SIZE;
  int y = mouseY/SIZE;

  println(x + ", " + y + " was pressed");
  if (field[x][y].isPresent()) {
    println(x + ", " + y + " is present");
    return;
  }
  if (!canPutAt(x, y, field)) {
    println(x + ", " + y + " can't be put");
    return;
  }

  setStone(x, y, field);
  reverseStonesBy(x, y, field);
  toggleTurn();

  setHighlightedStones();
  countStones();

  if (aiEnabled) {
    autoPutStone();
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
  println(blackTurn ? "[black]" : "[white]");
}

void setStone(int x, int y, Stone[][] targetField) {
  if (blackTurn) targetField[x][y].setBlack();
  else targetField[x][y].setWhite();
}

void autoPutStone() {
  int bestX = -1;
  int bestY = -1;
  int bestStaticValue = -100;
  syncFieldToExpectedField();
  for (int j=0; j<8; j++) {
    for (int i=0; i<8; i++) {
      if (canPutAt(i, j, expectedField)) {
        setStone(i, j, expectedField);
        reverseStonesBy(i, j, expectedField);
        updateStaticValues();
        syncFieldToExpectedField();

        if (blackTurn) {
          if (blackStaticValue < bestStaticValue) continue;
          bestStaticValue = blackStaticValue;
        } else {
          println(i + " " + j);
          println(whiteStaticValue);
          if (whiteStaticValue < bestStaticValue) continue;
          bestStaticValue = whiteStaticValue;
        }
        bestX = i;
        bestY = j;
      }
    }
  }
  if (bestX==-1 && bestY==-1) {
    println("pass [Auto]");
    return;
  }

  setStone(bestX, bestY, field);
  reverseStonesBy(bestX, bestY, field);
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

void updateStaticValues() {
  blackStaticValue = 0;
  whiteStaticValue = 0;
  for (int j=0; j<8; j++) {
    for (int i=0; i<8; i++) {
      switch (expectedField[i][j].getStatus()) {
        case BLACK:
          blackStaticValue += expectedField[i][j].getStaticWeight();
          break;
        case WHITE:
          println("+" + expectedField[i][j].getStaticWeight());
          whiteStaticValue += expectedField[i][j].getStaticWeight();
          break;
        default: break;
      }
    }
  }
}

void syncFieldToExpectedField() {
  for (int j=0; j<8; j++) {
    for (int i=0; i<8; i++) {
      switch (field[i][j].getStatus()) {
        case BLACK:
          expectedField[i][j].setBlack();
          break;
        case WHITE:
          expectedField[i][j].setWhite();
          break;
        case NONE:
          expectedField[i][j].setNone();
          break;
        default:
          println("error type");
      }
    }
  }
}

void drawDialog(String text) {
  stroke(#E0E0E0, 150);
  fill(#E0E0E0, 150);
  rect(150, 180, width-150*2, height-180*2);
  fill(#212121, 200);
  textAlign(CENTER, CENTER);
  text(text, 150, 180, width-150*2, height-180*2);
}

void drawPassDialog() {
  drawDialog("PASS");
}

void finish() {
  drawFinishDialog();
  println("[Finished]");
  noLoop();
}

void drawFinishDialog() {
  String dialog = "";
  if (blackCount == whiteCount) {
    dialog = "DRAW";
  } else {
    String winner = blackCount > whiteCount ? "BLACK" : "WHITE";
    int winnerCount = blackCount > whiteCount ? blackCount : whiteCount;
    int looserCount = blackCount > whiteCount ? whiteCount : blackCount;
    dialog = winnerCount + "vs" + looserCount + " " + winner;
  }
  drawDialog(dialog);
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
      // draw
      field[0][3].setBlack();
      for (int i=1; i<6; i++) field[i][3].setWhite();
      field[3][3].setBlack();
      break;
    default:
      setInitialStones();
  }
}
