# Compress::LZWEncode and LZWDecode: Lempel-Ziv-Welch with codes of 16 bits
from bench import Benchmark, config_i64, run_benchmarks
from compress_data import generate_test_data

def put_code(result: list[u8], code: int):
    result.append(u8(code >> 8 & 0xFF))
    result.append(u8(code & 0xFF))

# A phrase is a text here, one character for each byte: a list cannot be the key of a dict
def lzw_encode(input: list[u8]) -> list[u8]:
    result: list[u8] = []
    if not input:
        return result
    codes = {chr(i): i for i in range(256)}
    current = chr(input[0])
    for byte in input[1:]:
        longer = current + chr(byte)
        if longer in codes:
            current = longer
        else:
            put_code(result, codes[current])
            codes[longer] = len(codes)
            current = chr(byte)
    put_code(result, codes[current])
    return result

# Phrases are bytes here: a str is UTF-8 and would write two bytes for a value above 127
def lzw_decode(encoded: list[u8]) -> list[u8]:
    result: list[u8] = []
    if not encoded:
        return result
    phrases: list[list[u8]] = [[u8(i)] for i in range(256)]
    old = phrases[int(encoded[0]) << 8 | encoded[1]]
    result += old
    for pos in range(2, len(encoded), 2):
        code = int(encoded[pos]) << 8 | encoded[pos + 1]
        if code > len(phrases):
            return []
        new = phrases[code] if code < len(phrases) else old + old[:1]
        result += new
        phrases.append(old + new[:1])
        old = new
    return result

class LZWEncode(Benchmark):
    test_data: list[u8] = []
    encoded: list[u8] = []

    def prepare(self):
        self.test_data = generate_test_data(config_i64(self.name, "size"))

    def run(self, iteration: int):
        self.encoded = lzw_encode(self.test_data)
        self.result +%= u32(len(self.encoded))

class LZWDecode(LZWEncode):
    decoded: list[u8] = []

    def prepare(self):
        super().prepare()
        self.encoded = lzw_encode(self.test_data)

    def run(self, iteration: int):
        self.decoded = lzw_decode(self.encoded)
        self.result +%= u32(len(self.decoded))

    def checksum(self) -> u32:
        return self.result +% 100000 if self.decoded == self.test_data else self.result

def benchmarks() -> dict[str, Benchmark]:
    return {"Compress::LZWEncode": LZWEncode(), "Compress::LZWDecode": LZWDecode()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
