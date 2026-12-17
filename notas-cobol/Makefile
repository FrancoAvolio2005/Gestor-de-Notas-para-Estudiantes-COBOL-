COBC = cobc
SRC  = src/notas.cob
BIN  = bin/notas

all: $(BIN)

$(BIN): $(SRC)
	mkdir -p bin
	$(COBC) -x -fixed -o $(BIN) $(SRC)

run: all
	./$(BIN)

clean:
	rm -rf bin estudiantes.dat
