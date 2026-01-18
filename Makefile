#DV1457 Assignment 1330
#Group members: Abdul Hannaan Salik, Muhammad Fazal Raza, Muhammad Ahsan

CC = gcc
CFLAGS = -Wall -O2 -g
LDFLAGS = -lncurses

#For sourcing files
ASM_SRCS = start.asm snake.asm workaround.asm
ASM_OBJS = start.o snake.o workaround.o
C_OBJS = helpers.o
MAIN_OBJ = main.o

#For building targets
all: snake snake-c

#For main executable 
snake: $(ASM_OBJS) $(C_OBJS)
	$(CC) -nostartfiles -no-pie -o $@ $(ASM_OBJS) $(C_OBJS) $(LDFLAGS)

#For alternative executable
snake-c: $(MAIN_OBJ) snake.o workaround.o $(C_OBJS)
	$(CC) -no-pie -o $@ $(MAIN_OBJ) snake.o workaround.o $(C_OBJS) $(LDFLAGS)

#For assembly compilation
%.o: %.asm
	as -gstabs -o $@ $<

#For C compilation  
%.o: %.c
	$(CC) $(CFLAGS) -c -o $@ $<

#For cleaning up
clean:
	rm -f *.o snake snake-c

#For installing dependencies (Ubuntu/Debian)
install-deps:
	sudo apt update && sudo apt install -y build-essential libncurses5-dev

#For quick building and test
test: snake
	./snake 10 5

#For testing C entry point version
test-c: snake-c
	./snake-c 10 5

.PHONY: all clean install-deps test test-c