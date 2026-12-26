# Compress::BWTEncode and BWTDecode: the Burrows-Wheeler transform and its inverse
from bench import Benchmark, config_i64, run_benchmarks
from compress_data import generate_test_data

class BWTResult:
    transformed: list[u8] = []           # the last column of the sorted rotations
    original_idx: int = 0                # the row of the input itself

# Where the bytes of each value begin when all are sorted
def first_positions(data: list[u8]) -> list[i32]:
    counts = [i32(0)] * 256
    for byte in data:
        counts[byte] += 1
    positions = [i32(0)] * 256
    total: i32 = 0
    for i in range(256):
        positions[i] = total
        total += counts[i]
    return positions

# Sorts by the first 2k characters; `rank` holds the order by the first k. Returns the new ranks
def sort_by_twice(sa: list[i32], rank: list[i32], k: int) -> list[i32]:
    n = len(sa)
    pairs = [(rank[i], rank[(i + k) % n]) for i in range(n)]
    sa.sort(key=lambda i: pairs[i])
    new_rank = [i32(0)] * n
    for i in range(1, n):
        prev, curr = sa[i - 1], sa[i]
        new_rank[curr] = new_rank[prev] + (0 if pairs[prev] == pairs[curr] else 1)
    return new_rank

def bwt_transform(input: list[u8]) -> BWTResult:
    n = len(input)
    if n == 0:
        return BWTResult()
    positions = first_positions(input)
    sa = [i32(0)] * n                    # the rotations in sorted order, by their places
    counts = [i32(0)] * 256
    for i, byte in enumerate(input):
        sa[positions[byte] + counts[byte]] = i32(i)
        counts[byte] += 1

    rank = [i32(0)] * n
    current_rank: i32 = 0
    prev_char = input[sa[0]]
    for i in sa:
        if input[i] != prev_char:
            current_rank += 1
            prev_char = input[i]
        rank[i] = current_rank

    k = 1
    while k < n:                         # the ranks of the first k characters are known
        rank = sort_by_twice(sa, rank, k)
        k *= 2

    return BWTResult([input[i - 1] for i in sa], sa.index(0))

def bwt_inverse(result: BWTResult) -> list[u8]:
    bwt = result.transformed
    positions = first_positions(bwt)
    counts = [i32(0)] * 256
    next = [i32(0)] * len(bwt)
    for i, byte in enumerate(bwt):
        next[positions[byte] + counts[byte]] = i32(i)
        counts[byte] += 1
    output = [u8(0)] * len(bwt)
    idx = i32(result.original_idx)
    for i in range(len(bwt)):
        idx = next[idx]
        output[i] = bwt[idx]
    return output

class BWTEncode(Benchmark):
    test_data: list[u8] = []

    def prepare(self):
        self.test_data = generate_test_data(config_i64(self.name, "size"))

    def run(self, iteration: int):
        self.encoded = bwt_transform(self.test_data)
        self.result +%= u32(len(self.encoded.transformed))

class BWTDecode(Benchmark):
    test_data: list[u8] = []
    decoded: list[u8] = []

    def prepare(self):
        self.test_data = generate_test_data(config_i64(self.name, "size"))
        self.encoded = bwt_transform(self.test_data)

    def run(self, iteration: int):
        self.decoded = bwt_inverse(self.encoded)
        self.result +%= u32(len(self.decoded))

    def checksum(self) -> u32:
        return self.result +% 100000 if self.decoded == self.test_data else self.result

def benchmarks() -> dict[str, Benchmark]:
    return {"Compress::BWTEncode": BWTEncode(), "Compress::BWTDecode": BWTDecode()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
