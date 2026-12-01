import raylib;
import core.thread;

const size_t CELL_SIZE = 20;

const size_t GRID_WIDTH = 40;
const size_t GRID_HEIGHT = 30;

const size_t WIDTH = GRID_WIDTH * CELL_SIZE;
const size_t HEIGHT = GRID_HEIGHT * CELL_SIZE;

enum CellState {
	EMPTY         = Colors.BLACK,
	WIRE          = Colors.YELLOW,
	ELECTRON_HEAD = Colors.BLUE,
	ELECTRON_TAIL = Colors.RED
}

void creatingNewGeneration(ref CellState[WIDTH][HEIGHT] currentGeneration) {
	CellState[WIDTH][HEIGHT] newGeneration;
	
	for(size_t y = 0; y < GRID_HEIGHT; ++y) {
		for(size_t x = 0; x < GRID_WIDTH; ++x) {
			const int START_Y = cast(int)y-1;
			const int START_X = cast(int)x-1;

			const int END_Y = cast(int)y+2;
			const int END_X = cast(int)x+2;

			size_t numberOfElectronHeads = 0;
			for(int yy = START_Y; yy < END_Y; ++yy) {
				for(int xx = START_X; xx < END_X; ++xx) {
					if(yy == y && xx == x) {
						continue;
					} 
					if(yy < 0 || yy >= HEIGHT || xx < 0 || xx >= WIDTH) {
						continue;
					}		
					if(currentGeneration[yy][xx] == CellState.ELECTRON_HEAD) {
						++numberOfElectronHeads;
					}
				}
			}
			if(currentGeneration[y][x] == CellState.EMPTY) {
				newGeneration[y][x] = CellState.EMPTY;
			} else if(currentGeneration[y][x] == CellState.ELECTRON_HEAD) {
				newGeneration[y][x] = CellState.ELECTRON_TAIL;
			} else if(currentGeneration[y][x] == CellState.ELECTRON_TAIL) {
				newGeneration[y][x] = CellState.WIRE;
			} else if(currentGeneration[y][x] == CellState.WIRE) {
				if(numberOfElectronHeads == 1 || numberOfElectronHeads == 2) {
					newGeneration[y][x] = CellState.ELECTRON_HEAD;
				} else {
					newGeneration[y][x] = CellState.WIRE;
				}
			}
		}
	}
	
	for(size_t y = 0; y < GRID_HEIGHT; ++y) {
		for(size_t x = 0; x < GRID_WIDTH; ++x) {
			currentGeneration[y][x] = newGeneration[y][x];
		}
	}
}

void draw(CellState[WIDTH][HEIGHT] currentGeneration) {
	BeginDrawing();
	ClearBackground(Colors.BLACK);

	for(size_t y = 0; y < GRID_HEIGHT; ++y) {
		for(size_t x = 0; x < GRID_WIDTH; ++x) {
			DrawRectangle(cast(int)(x * CELL_SIZE), cast(int)(y * CELL_SIZE), CELL_SIZE, CELL_SIZE, currentGeneration[y][x]);
		}
	}

	EndDrawing();
}

void main() {
	InitWindow(WIDTH, HEIGHT, "Wireworld");
	SetTargetFPS(60);

	CellState[WIDTH][HEIGHT] currentGeneration;
	for(size_t y = 0; y < GRID_HEIGHT; ++y) {
		for(size_t x = 0; x < GRID_WIDTH; ++x) {
			currentGeneration[y][x] = CellState.EMPTY;
		}
	}

	for (size_t x = 10; x < 30; ++x) {
		currentGeneration[8][x]  = CellState.WIRE;
		currentGeneration[21][x] = CellState.WIRE;
	}

	for (size_t y = 8; y <= 21; ++y) {
		currentGeneration[y][10] = CellState.WIRE;
		currentGeneration[y][29] = CellState.WIRE;
	}

	currentGeneration[8][13] = CellState.ELECTRON_HEAD;
	currentGeneration[8][12] = CellState.ELECTRON_TAIL;

	Thread.sleep(dur!("msecs")(100));
	while(!WindowShouldClose()) {
		creatingNewGeneration(currentGeneration);
		draw(currentGeneration);

		Thread.sleep(dur!("msecs")(350));
	}

	CloseWindow();
}
