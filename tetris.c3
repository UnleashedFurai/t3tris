import nc;
import pcs;

const int HEIGHT = 20;
const int WIDTH  = 10;
const int WIDTHMOD = 2;

const CChar* FILLED = "[]\0";
const CChar* EMPTY = ". \0";

bool[HEIGHT][WIDTH] board = {};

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

fn bool collisionCheckX(int p, int r, int x) {
	int[<4>] pmeta = pcs::PIECE_META[p][r];
	return WIDTH>=x+pmeta[1] && x-pmeta[3]>=0;
}

fn bool collisionCheckY(int p, int r, int y) {
	int[<4>] pmeta = pcs::PIECE_META[p][r];
	return HEIGHT>=y+pmeta[0] && y-pmeta[2]>=0;
}	

fn void main() {
	void* scr = nc::initscr();
	nc::curs_set(0);
	nc::noecho();

	int y = nc::getmaxy(scr);
	int x = nc::getmaxx(scr);
	void* tet = nc::derwin(scr, HEIGHT+2, (WIDTH*WIDTHMOD)+2, y/2-HEIGHT/2, x/2-WIDTH/2);

	drawBoard(tet);
	nc::refresh();

	do GAMELOOP: {
		int p=0;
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
			case 'j': py++; act=2;
			case 's': r=safeinc(r, 4); act=3;
			case 'd': r=safedec(r, 4); act=4;

			case 'n': p=safeinc(p, 7); r=0;
			case 'r': px=WIDTH/2; py=1;
			}

			nc::clear();

			bool cx = collisionCheckX(p, r, px);
			bool cy = collisionCheckY(p, r, py);

			if (!(cx && cy)) {
				switch (act) {
				case 0: px++;
				case 1: px--;
				case 2: py--;
				case 3: nextcase;
				case 4: if (!cy) {
						while(!collisionCheckY(p, r, py)) py--;
					} else if (!cx) {
						if (px>WIDTH/2)
							{ while(!collisionCheckX(p, r, px)) px--; }
						else { while(!collisionCheckX(p, r, px)) px++; }
					}
				}
				c=-1;
			}

			drawBoard(tet);
			drawPiece(tet, p, r, px, py);
			
			nc::refresh();
		}
	};
	nc::getch();
	nc::endwin();
}
