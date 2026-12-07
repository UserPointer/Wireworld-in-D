import raylib;
import core.thread;

const size_t CELL_SIZE = 20;

const size_t GRID_WIDTH = 40;
const size_t GRID_HEIGHT = 30;

const size_t WIDTH = GRID_WIDTH * CELL_SIZE;
const size_t HEIGHT = GRID_HEIGHT * CELL_SIZE;

const float MAX_TIMER_UPDATE = 2.0f;
const float MIN_TIMER_UPDATE = 0.1f;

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

void editing(ref CellState[WIDTH][HEIGHT] currentGeneration) {
	Vector2 position = GetMousePosition();
	const int y = cast(int)(position.y / CELL_SIZE);
	const int x = cast(int)(position.x / CELL_SIZE);

	if(y < GRID_HEIGHT && x < GRID_WIDTH) {
		if(IsKeyDown(KeyboardKey.KEY_ONE)) {
			currentGeneration[y][x] = CellState.EMPTY;
		}	
		else if(IsKeyDown(KeyboardKey.KEY_TWO)) {
			currentGeneration[y][x] = CellState.WIRE;
		}	
		else if(IsKeyDown(KeyboardKey.KEY_THREE)) {
			currentGeneration[y][x] = CellState.ELECTRON_HEAD;
		}	
		else if(IsKeyDown(KeyboardKey.KEY_FOUR)) {
			currentGeneration[y][x] = CellState.ELECTRON_TAIL;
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


	Vector2 position = GetMousePosition();
	const int y = cast(int)(position.y / CELL_SIZE);
	const int x = cast(int)(position.x / CELL_SIZE);
	if(y < GRID_HEIGHT && x < GRID_WIDTH) {
		DrawRectangle(cast(int)(x * CELL_SIZE), cast(int)(y * CELL_SIZE), CELL_SIZE, CELL_SIZE, Color(255, 255, 255, 150));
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
	
	bool pause = false;
	float timerUpdate = 0.5f;
	float timer = 0.0f;
	while(!WindowShouldClose()) {
		if(timer >= timerUpdate && !pause) { 
			creatingNewGeneration(currentGeneration);
			timer = 0;
		}
		else {
			timer += GetFrameTime();
		}

		if(IsKeyPressed(KeyboardKey.KEY_SPACE)) {
			pause = !pause;
		}
		if(IsKeyPressed(KeyboardKey.KEY_UP) && timer < MAX_TIMER_UPDATE) {
			timerUpdate += 0.1f;
		}
		if(IsKeyPressed(KeyboardKey.KEY_DOWN) && timer > MIN_TIMER_UPDATE) {
			timerUpdate -= 0.1f;
		}

		editing(currentGeneration);
		draw(currentGeneration);
	}

	CloseWindow();
}
