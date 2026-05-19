/*
 * This program is released under the GPL-2.0 license.
 *  For more information, see the LICENSE file.
 */

module nc;

extern fn void* initscr();
extern fn int curs_set(int);
extern fn int noecho();
extern fn int getmaxy(void*);
extern fn int getmaxx(void*);
extern fn void* derwin(void*, int, int, int, int);
extern fn void* subwin(void*, int, int, int, int);
extern fn void box(void*, int, int);
extern fn int mvprintw(int, int, CChar*, ...);
extern fn int mvwprintw(void*, int, int, CChar*, ...);
extern fn int refresh();
extern fn void wrefresh(void*);
extern fn int getch();
extern fn int wgetch(void*);
extern fn int endwin();
extern fn bool has_colors();
extern fn int clear();
extern fn int wclear(void*);
extern fn void timeout(int);
extern fn void wtimeout(void*, int);
extern fn int notimeout(void*, bool);