//DV1457 Assignment 1330
//Group members: Abdul Hannaan Salik, Muhammad Fazal Raza, Muhammad Ahsan

#include <stdlib.h>
#include <stdio.h>

//For external function declaration
extern void start_game(int length, int apples);

int main(int argc, char *argv[]) {
    int length = 5;
    int apples = 2;
    
    //For parsing command line arguments
    if (argc > 1) {
        length = atoi(argv[1]);
        //For validating length parameter
        if (length < 1 || length > 50) {
            fprintf(stderr, "Error: Snake length must be between 1 and 50\n");
            fprintf(stderr, "Usage: %s <length> <apples>\n", argv[0]);
            return 1;
        }
    }
    
    if (argc > 2) {
        apples = atoi(argv[2]);
        //For validating apples parameter
        if (apples < 1 || apples > 15) {
            fprintf(stderr, "Error: Number of apples must be between 1 and 15\n");
            fprintf(stderr, "Usage: %s <length> <apples>\n", argv[0]);
            return 1;
        }
    }
    
    //For displaying startup information
    printf("Starting Snake Game...\n");
    printf("Snake Length: %d\n", length);
    printf("Number of Apples: %d\n", apples);
    printf("Controls: Arrow keys to move, Q to quit\n");
    printf("Timer: Game ends when timer reaches 0, resets when eating apples\n\n");
    
    //For calling the assembly game function
    start_game(length, apples);
    
    return 0;
}
