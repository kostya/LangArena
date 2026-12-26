# Distance::Jaro and Distance::NGram: how similar are two texts? Asked for many random pairs
from bench import Benchmark, config_i64, run_benchmarks
from helper import next_int

def random_text(size: int) -> str:
    return "".join(["abcdefghij"[next_int(10)] for _ in range(size)])

# n pairs of texts of 4 to m + 3 characters
def random_pairs(n: int, m: int) -> list[(str, str)]:
    pairs: list[(str, str)] = []
    for _ in range(n):
        len1, len2 = next_int(m) + 4, next_int(m) + 4
        s1, s2 = random_text(len1), random_text(len2)
        pairs.append((s1, s2))
    return pairs

class Distance(Benchmark):
    pairs: list[(str, str)] = []

    def prepare(self):
        self.pairs = random_pairs(config_i64(self.name, "count"), config_i64(self.name, "size"))

    def similarity(self, s1: str, s2: str) -> float:
        raise NotImplementedError("similarity")

    def run(self, iteration: int):
        for s1, s2 in self.pairs:
            self.result +%= u32(int(self.similarity(s1, s2) * 1000.0))

class Jaro(Distance):
    def similarity(self, s1: str, s2: str) -> float:
        len1, len2 = len(s1), len(s2)
        if len1 == 0 or len2 == 0:
            return 0.0
        match_dist = max(max(len1, len2) // 2 - 1, 0)
        s1_matches = [False] * len1
        s2_matches = [False] * len2
        matches = 0
        for i in range(len1):
            for j in range(max(i - match_dist, 0), min(i + match_dist + 1, len2)):
                if not s2_matches[j] and s1[i] == s2[j]:
                    s1_matches[i] = True
                    s2_matches[j] = True
                    matches += 1
                    break
        if matches == 0:
            return 0.0
        transpositions = 0
        k = 0
        for i in range(len1):
            if s1_matches[i]:
                while k < len2 and not s2_matches[k]:
                    k += 1
                if k < len2:
                    if s1[i] != s2[k]:
                        transpositions += 1
                    k += 1
        transpositions //= 2
        return (matches / len1 + matches / len2 + (matches - transpositions) / matches) / 3.0

N = 4                                    # characters of a gram

# The four characters from place i on as one number
def gram_at(s: str, i: int) -> u32:
    high = u32(ord(s[i])) << 24 | u32(ord(s[i + 1])) << 16
    return high | u32(ord(s[i + 2])) << 8 | u32(ord(s[i + 3]))

class NGram(Distance):
    def similarity(self, s1: str, s2: str) -> float:
        if len(s1) < N or len(s2) < N:
            return 0.0
        grams1: dict[u32, int] = {}
        for i in range(len(s1) - N + 1):
            gram = gram_at(s1, i)
            grams1[gram] = grams1.get(gram, 0) + 1
        grams2: dict[u32, int] = {}
        intersection = 0
        for i in range(len(s2) - N + 1):
            gram = gram_at(s2, i)
            count = grams2.get(gram, 0) + 1
            grams2[gram] = count
            if count <= grams1.get(gram, 0):
                intersection += 1
        return intersection / (len(grams1) + len(grams2))

def benchmarks() -> dict[str, Benchmark]:
    return {"Distance::Jaro": Jaro(), "Distance::NGram": NGram()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
