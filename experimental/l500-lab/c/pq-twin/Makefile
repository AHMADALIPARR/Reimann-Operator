CC ?= cc
CFLAGS ?= -std=c11 -O2 -Wall -Wextra -Werror
.PHONY: check clean
pq_twin: pq_twin.c
	$(CC) $(CFLAGS) $$(pkg-config --cflags openssl) $< -o $@ $$(pkg-config --libs openssl)
check: pq_twin
	./pq_twin
clean:
	rm -f pq_twin
