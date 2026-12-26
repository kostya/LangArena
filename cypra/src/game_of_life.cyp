# Etc::GameOfLife: a matrix of cells, and every cell refers to its eight neighbours
from bench import Benchmark, config_i64, run_benchmarks
from helper import next_float

class Cell:
    alive: bool = False
    next_state: bool = False
    neighbors: list[Cell] = []

    def add_neighbor(self, cell: Cell):
        self.neighbors.append(cell)

    def compute_next_state(self):
        alive_neighbors = 0
        for neighbor in self.neighbors:
            if neighbor.alive:
                alive_neighbors += 1
        if self.alive:
            self.next_state = alive_neighbors == 2 or alive_neighbors == 3
        else:
            self.next_state = alive_neighbors == 3

    def update(self):
        self.alive = self.next_state

class Grid:
    width: int
    height: int
    cells: list[list[Cell]]

    def __init__(self, width: int, height: int):
        self.width = width
        self.height = height
        self.cells = [[Cell() for x in range(width)] for y in range(height)]
        self.link_neighbors()

    def link_neighbors(self):
        for y in range(self.height):
            for x in range(self.width):
                cell = self.cells[y][x]
                for dy in range(-1, 2):
                    for dx in range(-1, 2):
                        if dx == 0 and dy == 0:
                            continue
                        ny = (y + dy + self.height) % self.height
                        nx = (x + dx + self.width) % self.width
                        cell.add_neighbor(self.cells[ny][nx])

    def next_generation(self):
        for row in self.cells:
            for cell in row:
                cell.compute_next_state()
        for row in self.cells:
            for cell in row:
                cell.update()

    def count_alive(self) -> int:
        count = 0
        for row in self.cells:
            for cell in row:
                if cell.alive:
                    count += 1
        return count

    def compute_hash(self) -> u32:                   # FNV
        hash: u32 = 2166136261
        for row in self.cells:
            for cell in row:
                hash = (hash ^ u32(cell.alive)) *% 16777619
        return hash

class GameOfLife(Benchmark):
    grid: Grid = Grid(0, 0)

    def prepare(self):
        self.grid = Grid(config_i64(self.name, "w"), config_i64(self.name, "h"))
        for row in self.grid.cells:
            for cell in row:
                if next_float() < 0.1:
                    cell.alive = True

    def run(self, iteration: int):
        self.grid.next_generation()

    def checksum(self) -> u32:
        return self.grid.compute_hash() +% u32(self.grid.count_alive())

def benchmarks() -> dict[str, Benchmark]:
    return {"Etc::GameOfLife": GameOfLife()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
