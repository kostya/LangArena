# CLBG::Fannkuchredux: the most flips of a pancake pile, over all permutations
from bench import Benchmark, config_i64, run_benchmarks

def fannkuch(n: int) -> (int, int):
    first = list(range(n))               # the current permutation
    count = [0] * n
    most, total, number = 0, 0, 0
    r = n
    while True:
        while r > 1:
            count[r - 1] = r
            r -= 1

        pile = first.copy()
        flips = 0
        while (k := pile[0]) != 0:
            i = 0
            while i < k:
                pile[i], pile[k] = pile[k], pile[i]
                i += 1
                k -= 1
            flips += 1
        most = max(most, flips)
        total += flips if number % 2 == 0 else -flips

        while True:
            if r == n:
                return total, most
            bottom = first[0]
            for i in range(r):
                first[i] = first[i + 1]
            first[r] = bottom
            count[r] -= 1
            if count[r] > 0:
                break
            r += 1
        number += 1

class Fannkuchredux(Benchmark):
    n: int = 0

    def prepare(self):
        self.n = config_i64(self.name, "n")

    def run(self, iteration: int):
        checksum, flips = fannkuch(self.n)
        self.result = self.result +% u32(checksum * 100 + flips)

def benchmarks() -> dict[str, Benchmark]:
    return {"CLBG::Fannkuchredux": Fannkuchredux()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
