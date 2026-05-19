/*
 * This program is released under the GPL-2.0 license.
 *  For more information, see the LICENSE file.
 */

import std::math::random;

import nc;
import pcs;

const int HEIGHT = 20;
const int WIDTH  = 10;
const int WIDTHMOD = 2;

const CChar* FILLED = "[]";
const CChar* EMPTY = "";
const CChar* SHADOW = ". ";

bool[HEIGHT][WIDTH] board = {};
int lines = 0;
int speed = 150;

macro safeinc(x, m) {
	return (x+1)%m;
}

macro safedec(x, m) {
	return (x+m-1)%m;
}

fn void drawBoard(void* w) {
	nc::box(w, 0, 0);
	for (int i=HEIGHT-1; i>=0; i--) {
		for (int j=WIDTH-1; j>=0; j--) {
			nc::mvwprintw(w, i+1, WIDTHMOD*j+1, (board[j][i] ? FILLED : EMPTY));
		}
	}
}

fn void drawPiece(void* w, int p, int r, int x, int y) {
	int[<2>][4] piece = pcs::PIECES[p][r];
	for (int i=0; i<4; i++) {
		nc::mvwprintw(w, y+piece[i][0], WIDTHMOD*(x+piece[i][1])-1, FILLED);
	}
}

fn void drawShadow(void* w, int p, int r, int x, int y) {
	int[<2>][4] piece = pcs::PIECES[p][r];
	int m = -1;
	for (int i=0; i<4; i++) {
		if(piece[i][0] >m) {m=piece[i][0];}
	}
	while (collisionCheck(p, r, x, ++y+m));
	
	for (int i=0; i<4; i++) {
		int yy = y+m+piece[i][0]-1;
		nc::mvwprintw(w, yy > HEIGHT ? HEIGHT : yy,
					  WIDTHMOD*(x+piece[i][1])-1, SHADOW);
	}
}

fn void drawScore(void* w) {
	nc::box(w, 0, 0);
	nc::mvwprintw(w, 1, 1, "lines: %.3d", lines);
}

fn bool collisionCheck(int p, int r, int x, int y) {
	int[<2>][4] piece = pcs::PIECES[p][r];
	for (int i=0; i<4; i++) {
		if (x+piece[i][1] -1 >= WIDTH || x+piece[i][1] <= 0) return false;
		if (y+piece[i][0]-1 >= HEIGHT || y+piece[i][0] <=0) return false;
		if (board[x+piece[i][1]-1][y+piece[i][0]-1]) return false;
	}
	return true;
}

fn bool collisionCheckX(int p, int r, int x, int y) {
	int[<2>][4] piece = pcs::PIECES[p][r];
	for (int i=0; i<4; i++) {
		if (x+piece[i][1]-1 >= WIDTH || x+piece[i][1] <= 0) return false;
	}
	return true;
}

fn bool collisionCheckY(int p, int r, int x, int y) {
	int[<2>][4] piece = pcs::PIECES[p][r];
	for (int i=0; i<4; i++) {
		if (y+piece[i][0]-1 >= HEIGHT || y+piece[i][0] <= 0) return false;
	}
	return true;
}

fn int dropPiece(int p, int r, int x, int y) {
	int[<2>][4] piece = pcs::PIECES[p][r];
	int m = -1;
	for (int i=0; i<4; i++) {
		if(piece[i][0] >m) {m=piece[i][0];}
	}
	while (collisionCheck(p, r, x, ++y+m));
	return --y+m;
}

fn bool isFloored(int p, int r, int x, int y) {
	int[<2>][4] piece = pcs::PIECES[p][r];
	for (int i=0; i<4; i++) {
		if (y+piece[i][0] >= HEIGHT ||
		board[x+piece[i][1]-1][y+piece[i][0]]) return true;
	}
	return false;
}	

fn bool isLineFilled(int l){
	for (int i=0; i<WIDTH; i++) {
		if (!board[i][l]) return false;
	}
	return true;
}

fn void dropLinesAbove(int l) {
	for (int i=l; i>0; i--) {
		for (int j=0; j<WIDTH; j++) {
			board[j][i] = board[j][i-1];
		}
	}
}

fn void checkLines(int p, int r, int x, int y) {
	int[<2>][4] piece = pcs::PIECES[p][r];
	for (int i=0; i<4; i++) {
		if (isLineFilled(y+piece[i][0]-1)) {
			dropLinesAbove(y+piece[i][0]-1);
			if (++lines%10==0) {
				speed-=speed/10;
				if (speed < 50) speed = 50;
				nc::timeout(speed);
			}
		}
	}
}

fn bool isGameOver() {
	return board[WIDTH/2][0];
}

fn void placePiece(int p, int r, int x, int y) {
	int[<2>][4] piece = pcs::PIECES[p][r];
	for (int i=0; i<4; i++) {
		board[x+piece[i][1]-1][y+piece[i][0]-1] = true;
	}
}

fn void main() {
	void* win = nc::initscr();
	nc::curs_set(0);
	nc::noecho();

	int y = nc::getmaxy(win);
	int x = nc::getmaxx(win);
	void* tet = nc::derwin(win, HEIGHT+2, (WIDTH*WIDTHMOD)+2,
						   y/2-(HEIGHT+2)/2, x/2-((WIDTH*WIDTHMOD)+2)/2);
	void* scr = nc::derwin(win, 3, 12,
						   y/2-(HEIGHT+2)/2-3, x/2-((WIDTH*WIDTHMOD)+2)/2);

	drawBoard(tet);

	nc::mvprintw(y/2+1, x/2-11, " PRESS ANY KEY TO PLAY ");

	nc::refresh();

	nc::getch();

	nc::timeout(speed);
	
	do GAMELOOP: {
		int p=random::rand(7);
		int r=0;
		int px=WIDTH/2;
		int py=1;

		int act=-1;

		while (1) {
			int c = nc::getch();
			switch (c) {
			case 27: /* exit */ break GAMELOOP;
			case 'h': px--; act=0;
			case 'l': px++; act=1;
			case 'j': py=dropPiece(p, r, px, py); act=2;
			case 's': r=safeinc(r, 4); act=3;
			case 'd': r=safedec(r, 4); act=4;

			default: py++;
			}

			if (!collisionCheck(p, r, px, py)) {
				switch (act) {
				case 0: px++;
				case 1: px--;
				case 2: 
				case 3: nextcase;
				case 4: while (!collisionCheckY(p, r, px, py)) py--;
						if (px >= WIDTH/2)
							{ while (!collisionCheckX(p, r, px, py)) px--; }
						else { while (!collisionCheckX(p, r, px, py)) px++; }
				default: py--;
				}
			}
			act=-1;

			if (isFloored(p, r, px, py)) {
				placePiece(p, r, px, py);

				checkLines(p, r, px, py);

				if (isGameOver()) break GAMELOOP;

				p=random::rand(7);
				r=0;
				px=WIDTH/2;
				py=1;
			}

			nc::clear();

			nc::mvprintw(1, 1, "speed: %d", speed);

			drawShadow(tet, p, r, px, py);
			drawBoard(tet);
			drawPiece(tet, p, r, px, py);
			drawScore(scr);
			
			nc::refresh();
		}
	};

	nc::mvprintw(y/2-1, x/2-5, " GAME OVER ");
	nc::mvprintw(y/2, x/2-11, " YOU CLEARED %.3d LINES ", lines);
	nc::mvprintw(y/2+1, x/2-11, " PRESS ANY KEY TO EXIT ");
	nc::refresh();

	nc::timeout(-1);
		
	nc::getch();
	nc::endwin();
}
