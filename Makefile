CC = c3c compile
SRCS = $(wildcard *.c3)
TARGET = tetris
LDFLAGS = -l ncurses

all: $(TARGET)

$(TARGET): $(SRCS)
	$(CC) $(SRCS) $(LDFLAGS)

run: $(TARGET)
	./$(TARGET)

clean:
	rm $(TARGET)
