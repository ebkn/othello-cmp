// drawing.pde
// methods for drawing

final int FIELD_COLOR = #4CAF50;
final int BLACK_COLOR = #212121;
final int WHITE_COLOR = #E0E0E0;

final int STONE_SIZE = (int)(SIZE * 0.7);

void setFont() {
  PFont font = createFont("SauceCodePro Nerd Font", 60);
  textFont(font);
}

void drawOthelloField(Stone[][] targetField, int currentStone) {
  background(FIELD_COLOR);

  drawLines();
  drawStones(targetField, currentStone);
}

void drawLines() {
  stroke(0);
  for (int i=1; i<8; i++) {
    line(i*SIZE, 0, i*SIZE, height);
    line(0, i*SIZE, width, i*SIZE);
  }
}

void drawStones(Stone[][] targetField, int currentStone) {
  noStroke();
  for (int i=0; i<8; i++) {
    for (int j=0; j<8; j++) {
      drawStone(i, j, targetField, currentStone);
    }
  }
}

void drawStone(int i, int j, Stone[][] targetField, int currentStone) {
  switch (targetField[i][j].getStatus()) {
    case NONE:
      if (targetField[i][j].isHighlighted()) {
        noStroke();
        switch (currentStone) {
          case BLACK:
            fill(BLACK_COLOR, 100);
            break;
          case WHITE:
            fill(WHITE_COLOR, 100);
            break;
          default:
            println("error type");
            return;
        }
        break;
      }
      return;
    case BLACK:
      stroke(BLACK_COLOR);
      fill(BLACK_COLOR);
      break;
    case WHITE:
      stroke(WHITE_COLOR);
      fill(WHITE_COLOR);
      break;
    default: println("error type");
  }
  ellipse((i*2+1)*SIZE/2, (j*2+1)*SIZE/2, STONE_SIZE, STONE_SIZE);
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

void drawFinishDialog(int countA, int countB) {
  String dialog = "";

  if (countA == countB) {
    dialog = "DRAW";
  } else {
    String winner = countA > countB ? "BLACK" : "WHITE";
    int winnerCount = countA > countB ? countA : countB;
    int looserCount = countA > countB ? countB : countA;
    dialog = winnerCount + "vs" + looserCount + " " + winner;
  }
  drawDialog(dialog);
}
