CC = cc
CFLAGS = -std=c11 -Wall -Wextra -O2

all: resolver discharge_token

resolver: resolver.c arena.c
	$(CC) $(CFLAGS) -o resolver resolver.c arena.c

discharge_token: discharge_token.c
	$(CC) $(CFLAGS) -o discharge_token discharge_token.c

clean:
	rm -f resolver discharge_token

.PHONY: all clean