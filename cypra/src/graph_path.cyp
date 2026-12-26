# Graph::BFS, DFS and AStar: the length of the shortest path between two vertices of a random graph
from collections import deque
from heapq import heappush, heappop
from bench import Benchmark, config_i64, run_benchmarks
from helper import next_int

FAR: i32 = 2147483647

class Graph:
    vertices: int
    jumps: int
    jump_len: int
    adj: list[list[i32]]

    def __init__(self, vertices: int, jumps: int, jump_len: int):
        self.vertices = vertices
        self.jumps = jumps
        self.jump_len = jump_len
        self.adj = [[] for _ in range(vertices)]

    def add_edge(self, u: int, v: int):
        if u < len(self.adj) and v < len(self.adj):
            self.adj[u].append(i32(v))
            self.adj[v].append(i32(u))

    def generate_random(self):
        for i in range(1, self.vertices):
            self.add_edge(i, i - 1)
        for v in range(self.vertices):
            for _ in range(next_int(self.jumps)):
                u = v + next_int(self.jump_len) - self.jump_len // 2
                if 0 <= u < self.vertices and u != v:
                    self.add_edge(v, u)

# What the three searches share
class GraphPath(Benchmark):
    def prepare(self):
        vertices = config_i64(self.name, "vertices")
        jumps = config_i64(self.name, "jumps")
        self.graph = Graph(vertices, jumps, config_i64(self.name, "jump_len"))
        self.graph.generate_random()

    # The number of edges between two vertices, or -1
    def shortest_path(self, start: int, target: int) -> int:
        raise NotImplementedError("shortest_path")

    def run(self, iteration: int):
        self.result +%= u32(self.shortest_path(0, self.graph.vertices - 1) & 0xFFFFFFFF)

class BFS(GraphPath):
    def shortest_path(self, start: int, target: int) -> int:
        if start == target:
            return 0
        visited = [False] * self.graph.vertices
        visited[start] = True
        queue = deque([(i32(start), i32(0))])
        while queue:
            v, dist = queue.popleft()
            for neighbor in self.graph.adj[v]:
                if neighbor == target:
                    return int(dist) + 1
                if not visited[neighbor]:
                    visited[neighbor] = True
                    queue.append((neighbor, dist + 1))
        return -1

class DFS(GraphPath):
    def shortest_path(self, start: int, target: int) -> int:
        if start == target:
            return 0
        visited = [False] * self.graph.vertices
        stack = [(i32(start), i32(0))]
        best = FAR
        while stack:
            v, dist = stack.pop()
            if visited[v] or dist >= best:
                continue
            visited[v] = True
            for neighbor in self.graph.adj[v]:
                if neighbor == target:
                    best = min(best, dist + 1)
                elif not visited[neighbor]:
                    stack.append((neighbor, dist + 1))
        return -1 if best == FAR else int(best)

class AStar(GraphPath):
    def heuristic(self, v: i32, target: i32) -> i32: return target - v

    def shortest_path(self, start: int, target: int) -> int:
        if start == target:
            return 0
        g_score = [FAR] * self.graph.vertices
        best_f = [FAR] * self.graph.vertices
        g_score[start] = 0
        best_f[start] = self.heuristic(i32(start), i32(target))
        open_set = [(best_f[start], i32(start))]     # a heap
        while open_set:
            _, v = heappop(open_set)
            if v == target:
                return int(g_score[v])
            for neighbor in self.graph.adj[v]:
                tentative_g = g_score[v] + 1
                if tentative_g < g_score[neighbor]:
                    g_score[neighbor] = tentative_g
                    f_new = tentative_g + self.heuristic(neighbor, i32(target))
                    if f_new < best_f[neighbor]:
                        best_f[neighbor] = f_new
                        heappush(open_set, (f_new, neighbor))
        return -1

def benchmarks() -> dict[str, Benchmark]:
    return {"Graph::BFS": BFS(), "Graph::DFS": DFS(), "Graph::AStar": AStar()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
