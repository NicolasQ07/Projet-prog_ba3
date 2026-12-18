CC     = cc
CFLAGS = -std=c11 -Wall -Wextra -Wpedantic -Wconversion -Wvla -g -O2

OCR: OCR.c
	$(CC) $(CFLAGS) -o $@ $<

clean:
	rm -f OCR