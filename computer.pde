// computer.pde
// methods for computer

Stone[][] expectedField;
int blackStaticValue = 0;
int whiteStaticValue = 0;

void initializeForComputer() {
  expectedField = new Stone[8][8];
  for (int i=0; i<8; i++) {
    for (int j=0; j<8; j++) {
      expectedField[i][j] = new Stone();
    }
  }
}

void autoPutStone(int turnNum) {
  int bestX = -1;
  int bestY = -1;
  int value=0;
  int bestValue = -100;
  int openedValue = 0;

  float rateForStaticValue = 1.0;
  if (turnNum > 50) rateForStaticValue = 0.5;
  else if (turnNum > 40) rateForStaticValue = 0.6;
  else if (turnNum > 30) rateForStaticValue = 0.7;
  else if (turnNum > 20) rateForStaticValue = 0.8;

  syncFieldToExpectedField();
  for (int j=0; j<8; j++) {
    for (int i=0; i<8; i++) {
      if (canPutAt(i, j, expectedField)) {
        println("---------------");
        println("check at " + i + ", " + j);
        openedValue = openedCount(i, j, field);
        println("openedValue : " + openedValue);
        setStone(i, j, expectedField);
        reverseStonesBy(i, j, expectedField);
        updateStaticValues();
        syncFieldToExpectedField();

        if (blackTurn) {
          println("staticValue : " + blackStaticValue);
          value = int((blackStaticValue - whiteStaticValue)*rateForStaticValue) - openedValue;
        } else {
          println("staticValue : " + whiteStaticValue);
          value = int((whiteStaticValue - blackStaticValue)*rateForStaticValue) - openedValue;
        }
        println("value : " + value);
        println("---------------");
        if (value < bestValue) continue;
        bestValue = value;
        bestX = i;
        bestY = j;
      }
    }
  }
  if (bestX==-1 && bestY==-1) {
    println("pass [Auto]");
    return;
  }

  // 一番良いものを置く
  setStone(bestX, bestY, field);
  reverseStonesBy(bestX, bestY, field);
}

void updateStaticValues() {
  blackStaticValue = 0;
  whiteStaticValue = 0;
  for (int j=0; j<8; j++) {
    for (int i=0; i<8; i++) {
      switch (expectedField[i][j].getStatus()) {
        case BLACK:
          blackStaticValue += getStaticValue(i, j);
          break;
        case WHITE:
          whiteStaticValue += getStaticValue(i, j);
          break;
        default: break;
      }
    }
  }
}

int getStaticValue(int x, int y) {
  int posX = x < 4 ? x : (7-x);
  int posY = y < 4 ? y : (7-y);
  if (posX + posY == 0) return 30;
  else if (posX + posY == 1) return -12;
  else if (posX==1 && posY==1) return -15;
  else if ((posX + posY == 2) || (posX==2 && posY==2)) return 0;
  else return -1;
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

int openedCount(int x, int y, Stone[][] targetField) {
  int count = 0;
  boolean visited[][] = new boolean[8][8];
  for (int j=0; j<8; j++) {
    for (int i=0; i<8; i++) {
      visited[i][j] = false;
    }
  }
  for (int j=-1; j<=1; j++) {
    for (int i=-1; i<=1; i++) {
      if (i==0 && j==0) continue;
      if (checkStone(x, y, i, j, targetField)) {
        for (int k=1; k<8; k++) {
          int ii=x+i*k;
          int jj=y+j*k;
          if (ii<0 || ii>7 || jj<0 || jj>7 || targetField[ii][jj].getStatus() != oppositeStone()) break;
          for (int yy=-1; yy<=1; yy++) {
            for (int xx=-1; xx<=1; xx++) {
              int tx=ii+xx;
              int ty=jj+yy;
              if (tx<0 || tx>7 || ty<0 || ty>7) continue;
              if (targetField[tx][ty].getStatus() == NONE && !visited[tx][ty]) {
                visited[tx][ty] = true;
                count++;
              }
            }
          }
        }
      }
    }
  }
  return count;
}
