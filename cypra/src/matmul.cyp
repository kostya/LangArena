# Matmul::Single: the product of two square matrices, rows times columns
from bench import Benchmark, config_i64, run_benchmarks
from helper import checksum_f64

type Matrix = list[list[float]]

def matgen(n: int) -> Matrix:
    scale = 1.0 / (n * n)
    return [[scale * (i - j) * (i + j) for j in range(n)] for i in range(n)]

def transpose(m: Matrix) -> Matrix:
    return [[row[j] for row in m] for j in range(len(m))]

# sum() would correct rounding errors, which the other languages do not do
def dot(a: list[float], b: list[float]) -> float:
    s = 0.0
    for x, y in zip(a, b):
        s += x * y
    return s

def matmul(a: Matrix, b: Matrix) -> Matrix:
    columns = transpose(b)
    return [[dot(row, column) for column in columns] for row in a]

class Single(Benchmark):
    a: Matrix = []
    b: Matrix = []

    def prepare(self):
        n = config_i64(self.name, "n")
        self.a = matgen(n)
        self.b = matgen(n)

    def run(self, iteration: int):
        c = matmul(self.a, self.b)
        middle = len(c) // 2
        self.result = self.result +% checksum_f64(c[middle][middle])

def benchmarks() -> dict[str, Benchmark]:
    return {"Matmul::Single": Single()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
