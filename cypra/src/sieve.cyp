# Etc::Sieve: counts the prime numbers up to a limit
from bench import Benchmark, config_i64, run_benchmarks

class Sieve(Benchmark):
    limit: int = 0

    def prepare(self):
        self.limit = config_i64(self.name, "limit")

    def run(self, i: int):
        prime = [True] * (self.limit + 1)
        prime[0] = prime[1] = False
        p = 2
        while p * p <= self.limit:
            if prime[p]:
                for k in range(p * p, self.limit + 1, p):
                    prime[k] = False
            p += 1
        last, count = 2, 1
        for n in range(3, self.limit + 1, 2):
            if prime[n]:
                last = n
                count += 1
        self.result = self.result +% u32(last + count)

def benchmarks() -> dict[str, Benchmark]:
    return {"Etc::Sieve": Sieve()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
