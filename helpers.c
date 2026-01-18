//DV1457 Assignment 1330
//Group members: Abdul Hannaan Salik, Muhammad Fazal Raza, Muhammad Ahsan

#include <ncurses.h>
#include <stdlib.h>
#include <time.h>
#include <unistd.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>

static WINDOW *game_window = NULL;
static int board_width = 70;
static int board_height = 20;
static int ncurses_initialized = 0;

void cleanup_handler(int sig) {
    if (ncurses_initialized) {
        if (game_window) {
            delwin(game_window);
            game_window = NULL;
        }
        endwin();
        ncurses_initialized = 0;
    }
    if (sig != 0) {
        fprintf(stderr, "\nGame terminated by signal %d\n", sig);
        exit(0);
    }
}

void board_init(void) {
    if (ncurses_initialized) return;

    //For setting up signal handlers
    signal(SIGINT, cleanup_handler);
    signal(SIGTERM, cleanup_handler);
    signal(SIGSEGV, cleanup_handler);

    //For initializing ncurses
    if (initscr() == NULL) {
        fprintf(stderr, "Error: Failed to initialize ncurses\n");
        fprintf(stderr, "Make sure TERM environment variable is set correctly\n");
        fprintf(stderr, "Try: export TERM=xterm-256color\n");
        exit(1);
    }

    //For setting up ncurses modes
    cbreak();              
    noecho();              
    curs_set(0);           
    nodelay(stdscr, TRUE); 
    keypad(stdscr, TRUE);  
    
    //For getting screen dimensions
    int max_y, max_x;
    getmaxyx(stdscr, max_y, max_x);
    
    //For using smaller dimensions for safety
    if (max_y > 0 && max_y < board_height) {
        board_height = max_y - 1;
    }
    if (max_x > 0 && max_x < board_width) {
        board_width = max_x - 1;
    }
    
    //For ensuring minimum size
    if (board_height < 15) board_height = 15;
    if (board_width < 40) board_width = 40;

    //For creating game window
    game_window = newwin(board_height, board_width, 0, 0);
    if (!game_window) {
        endwin();
        fprintf(stderr, "Error: Failed to create game window\n");
        exit(1);
    }

    //For setting up window
    keypad(game_window, TRUE);
    nodelay(game_window, TRUE);
    wtimeout(game_window, 0);
    
    ncurses_initialized = 1;
    
    //For clearing and refreshing
    wclear(game_window);
    wrefresh(game_window);
    srand(time(NULL));
}

int board_get_key(void) {
    if (!ncurses_initialized || !game_window)
        return -1;
    
    int ch = wgetch(game_window);
    
    if (ch == ERR)
        return -1;
    
    //For converting ncurses key codes
    switch (ch) {
        case KEY_UP:    return 259;
        case KEY_DOWN:  return 258;
        case KEY_LEFT:  return 260;
        case KEY_RIGHT: return 261;
        case 'q':
        case 'Q':       return 'q';
        default:        return ch;
    }
}

void board_put_char(int x, int y, int ch) {
    if (!ncurses_initialized || !game_window)
        return;
    
    //For bounds checking
    if (x < 0 || x >= board_width || y < 0 || y >= board_height)
        return;
    
    //For drawing character
    mvwaddch(game_window, y, x, ch);
    wrefresh(game_window);
}

void board_put_str(int x, int y, const char *str) {
    if (!ncurses_initialized || !game_window || !str)
        return;
    
    if (x < 0 || x >= board_width || y < 0 || y >= board_height)
        return;
    
    //For calculating safe length
    int max_len = board_width - x;
    if (max_len <= 0)
        return;
    
    //For drawing string with length limit
    int len = strlen(str);
    if (len > max_len)
        len = max_len;
    
    mvwaddnstr(game_window, y, x, str, len);
    wrefresh(game_window);
}

void game_exit(void) {
    if (ncurses_initialized) {
        if (game_window) {
            delwin(game_window);
            game_window = NULL;
        }
        endwin();
        ncurses_initialized = 0;
    }
    printf("\nThanks for playing Snake!\n");
    exit(0);
}
