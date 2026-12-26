# Maze: cells that refer to their neighbours; a maze is dug, then searched breadth-first and with A*
import heapq
from collections import deque
from bench import Benchmark, config_i64, run_benchmarks
from helper import next_int

enum Kind:
    Wall
    Space
    Start
    Finish
    Border
    Path

    def is_walkable(self) -> bool:
        return self == Kind.Space or self == Kind.Start or self == Kind.Finish

    def value(self) -> u32:
        match self:
            case Wall: return 0
            case Space: return 1
            case Start: return 2
            case Finish: return 3
            case Border: return 4
            case Path: return 5

class Cell:
    x: i32
    y: i32
    kind: Kind = Kind.Wall
    neighbors: list[Cell] = []

    def add_neighbor(self, cell: Cell):
        self.neighbors.append(cell)

    def shuffle_neighbors(self):
        cells = self.neighbors
        for _ in range(4):
            i = next_int(4)
            j = next_int(4)
            if i != j:
                cells[i], cells[j] = cells[j], cells[i]

    def reset(self):
        if self.kind == Kind.Space:
            self.kind = Kind.Wall

    def walkable_neighbors(self) -> int:
        walkable = 0
        for neighbor in self.neighbors:
            if neighbor.kind.is_walkable():
                walkable += 1
        return walkable

class Maze:
    w: int
    h: int
    cells: list[list[Cell]]
    start: Cell
    finish: Cell

    def __init__(self, w: int, h: int):
        self.w = max(w, 5)
        self.h = max(h, 5)
        self.cells = [[Cell(i32(x), i32(y)) for x in range(self.w)] for y in range(self.h)]
        self.start = self.cells[1][1]
        self.finish = self.cells[self.h - 2][self.w - 2]
        self.start.kind = Kind.Start
        self.finish.kind = Kind.Finish
        self.update_neighbors()

    def update_neighbors(self):
        for y in range(self.h):
            for x in range(self.w):
                cell = self.cells[y][x]
                if 0 < x < self.w - 1 and 0 < y < self.h - 1:
                    cell.add_neighbor(self.cells[y - 1][x])
                    cell.add_neighbor(self.cells[y + 1][x])
                    cell.add_neighbor(self.cells[y][x + 1])
                    cell.add_neighbor(self.cells[y][x - 1])
                    cell.shuffle_neighbors()
                else:
                    cell.kind = Kind.Border

    def reset(self):
        for row in self.cells:
            for cell in row:
                cell.reset()
        self.start.kind = Kind.Start
        self.finish.kind = Kind.Finish

    def dig(self, start: Cell):
        stack: list[Cell] = []
        stack.reserve(self.w * self.h)
        stack.append(start)
        while stack:
            cell = stack.pop()
            if cell.walkable_neighbors() == 1:
                cell.kind = Kind.Space
                for neighbor in cell.neighbors:
                    if neighbor.kind == Kind.Wall:
                        stack.append(neighbor)

    def ensure_open_finish(self, cell: Cell):
        cell.kind = Kind.Space
        if cell.walkable_neighbors() > 1:
            return
        for neighbor in cell.neighbors:
            if neighbor.kind == Kind.Wall:
                self.ensure_open_finish(neighbor)

    def generate(self):
        for neighbor in self.start.neighbors:
            if neighbor.kind == Kind.Wall:
                self.dig(neighbor)
        for neighbor in self.finish.neighbors:
            if neighbor.kind == Kind.Wall:
                self.ensure_open_finish(neighbor)

    def middle_cell(self) -> Cell:
        return self.cells[self.h // 2][self.w // 2]

    def checksum(self) -> u32:                       # FNV
        hash: u32 = 2166136261
        for row in self.cells:
            for cell in row:
                if cell.kind == Kind.Space:
                    hash = (hash ^ u32(cell.x * cell.y)) *% 16777619
        return hash

class Generator(Benchmark):
    maze: Maze = Maze(5, 5)

    def prepare(self):
        self.maze = Maze(config_i64(self.name, "w"), config_i64(self.name, "h"))

    def run(self, iteration: int):
        self.maze.reset()
        self.maze.generate()
        self.result +%= self.maze.middle_cell().kind.value()

    def checksum(self) -> u32:
        return self.result +% self.maze.checksum()

class PathFinder(Benchmark):
    maze: Maze = Maze(5, 5)
    path: list[Cell] = []

    def prepare(self):
        self.maze = Maze(config_i64(self.name, "w"), config_i64(self.name, "h"))
        self.maze.generate()

    def find(self, start: Cell, target: Cell) -> list[Cell]:
        raise NotImplementedError("find")

    def run(self, iteration: int):
        self.path = self.find(self.maze.start, self.maze.finish)
        self.result +%= u32(len(self.path))

    def checksum(self) -> u32:
        if not self.path:
            return self.result
        middle = self.path[len(self.path) // 2]
        return self.result +% u32(middle.x * middle.y)

struct PathNode:
    cell: Cell
    parent: i32                                      # index of the node before it

class BFS(PathFinder):
    def find(self, start: Cell, target: Cell) -> list[Cell]:
        if start is target:
            return [start]
        queue = deque([i32(0)])
        visited = [[False] * self.maze.w for _ in range(self.maze.h)]
        path_nodes = [PathNode(start, -1)]
        visited[start.y][start.x] = True

        while queue:
            path_id = queue.popleft()
            for neighbor in path_nodes[path_id].cell.neighbors:
                if neighbor is target:
                    path = [target]
                    current = path_id
                    while current >= 0:
                        path.append(path_nodes[current].cell)
                        current = path_nodes[current].parent
                    path.reverse()
                    return path
                if neighbor.kind.is_walkable() and not visited[neighbor.y][neighbor.x]:
                    visited[neighbor.y][neighbor.x] = True
                    path_nodes.append(PathNode(neighbor, path_id))
                    queue.append(i32(len(path_nodes) - 1))
        return []

class AStar(PathFinder):
    def heuristic(self, a: Cell, b: Cell) -> i32:
        return abs(a.x - b.x) + abs(a.y - b.y)

    def index(self, cell: Cell) -> int:
        return int(cell.y) * self.maze.w + int(cell.x)

    def cell_at(self, index: int) -> Cell:
        return self.maze.cells[index // self.maze.w][index % self.maze.w]

    def find(self, start: Cell, target: Cell) -> list[Cell]:
        if start is target:
            return [start]
        size = self.maze.w * self.maze.h
        far: i32 = 2147483647
        came_from = [i32(-1)] * size
        g_score = [far] * size
        best_f = [far] * size
        start_index = self.index(start)
        target_index = self.index(target)

        f_start = self.heuristic(start, target)
        g_score[start_index] = 0
        best_f[start_index] = f_start
        open_set = [(f_start, i32(start_index))]     # a heap

        while open_set:
            _, current = heapq.heappop(open_set)
            if current == target_index:
                path: list[Cell] = []
                while current != -1:
                    path.append(self.cell_at(current))
                    current = came_from[current]
                path.reverse()
                return path

            tentative_g = g_score[current] + 1
            for neighbor in self.cell_at(current).neighbors:
                if not neighbor.kind.is_walkable():
                    continue
                index = self.index(neighbor)
                if tentative_g < g_score[index]:
                    came_from[index] = current
                    g_score[index] = tentative_g
                    f_new = tentative_g + self.heuristic(neighbor, target)
                    if f_new < best_f[index]:
                        best_f[index] = f_new
                        heapq.heappush(open_set, (f_new, i32(index)))
        return []

def benchmarks() -> dict[str, Benchmark]:
    return {"Maze::Generator": Generator(), "Maze::BFS": BFS(), "Maze::AStar": AStar()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
