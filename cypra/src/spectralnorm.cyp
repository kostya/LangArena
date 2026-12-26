# CLBG::Spectralnorm: the spectral norm of an endless matrix, by the power method
from math import sqrt
from bench import Benchmark, config_i64, run_benchmarks
from helper import checksum_f64

def a(i: int, j: int) -> float:
    ij = float(i + j)
    return 1.0 / (ij * (ij + 1.0) / 2.0 + i + 1.0)

def a_times(u: list[float]) -> list[float]:
    result = [0.0] * len(u)
    for i in range(len(u)):
        total = 0.0
        for j, x in enumerate(u):
            total += a(i, j) * x
        result[i] = total
    return result

def at_times(u: list[float]) -> list[float]:         # with the transposed matrix
    result = [0.0] * len(u)
    for i in range(len(u)):
        total = 0.0
        for j, x in enumerate(u):
            total += a(j, i) * x
        result[i] = total
    return result

class Spectralnorm(Benchmark):
    u: list[float] = []
    v: list[float] = []

    def prepare(self):
        self.u = [1.0] * config_i64(self.name, "size")

    def run(self, iteration: int):
        self.v = at_times(a_times(self.u))
        self.u = at_times(a_times(self.v))

    def checksum(self) -> u32:
        uv = vv = 0.0
        for x, y in zip(self.u, self.v):
            uv += x * y
            vv += y * y
        return checksum_f64(sqrt(uv / vv))

def benchmarks() -> dict[str, Benchmark]:
    return {"CLBG::Spectralnorm": Spectralnorm()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
