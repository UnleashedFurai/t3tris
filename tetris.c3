import std::io;

import nc;
import pcs;

const int HEIGHT = 20;
const int WIDTH  = 10;
const int WIDTHMOD = 2;

const CChar* FILLED = "[]\0";
const CChar* EMPTY = ". \0";

bool[HEIGHT][WIDTH] board = {};

fn void drawBoard(void* w) {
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

fn void main() {
	void* scr = nc::initscr();
	nc::curs_set(0);
	nc::noecho();

	if (!nc::has_colors()) {
		io::printn("bad term :(\nbyebye *waves*");
		return;
	}

	nc::mvprintw(1, 1, "Press the __ANY__ key to play!");
	nc::refresh();

	nc::getch();
	nc::clear();

	nc::mvprintw(1, 1, "Welcome to __BLOCK_GAME__!");
	nc::refresh();

	int y = nc::getmaxy(scr);
	int x = nc::getmaxx(scr);
	void* tet = nc::derwin(scr, HEIGHT+2, (WIDTH*WIDTHMOD)+2, y/2-HEIGHT/2, x/2-WIDTH/2);

	do GAMELOOP: {
		int p, r, px, py;
		p=0;
		r=0;
		px=WIDTH/2;
		py=1;

		while (1) {
			int c = nc::getch();
			switch (c) {
			case 27: /* exit */ break GAMELOOP;
			case 'x': r=(r+1)%4;
			case 'z': r=(r+4-1)%4;
			case 'n': p=(p+1)%7; r=0;
			default:
				nc::mvprintw(1, 1, "keycode: %d\0", c);
			}

			nc::clear();

			nc::box(tet, 0, 0);
			drawBoard(tet);
			drawPiece(tet, p, r, px, py);
			
			nc::refresh();
		}
	};
	nc::getch();
	nc::endwin();
}
