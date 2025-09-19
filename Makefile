DIR = bin
TARGET = filcop
MAIN = filcop.adb

all:
	gnatmake $(MAIN) -o $(DIR)/$(TARGET)

run: all
	./$(DIR)/$(TARGET)

clean:
	gnatclean $(MAIN)
	rm -f $(TARGET)
