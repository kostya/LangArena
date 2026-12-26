# Compress::ArithEncode and ArithDecode: arithmetic coding with the frequencies of the bytes
from bisect import bisect_right
from bench import Benchmark, config_i64, run_benchmarks
from compress_data import generate_test_data

HALF = 0x80000000
QUARTER = 0x40000000

class ArithResult:
    data: list[u8] = []
    bit_count: int = 0
    frequencies: list[int] = []

class FreqTable:                         # byte s owns the numbers from low[s] to high[s] - 1
    total: int = 0
    low: list[int] = []
    high: list[int] = []

    def __init__(self, frequencies: list[int]):
        for f in frequencies:
            self.low.append(self.total)
            self.total += f
            self.high.append(self.total)

class BitOutputStream:                   # the highest bit of a byte comes first
    buffer: int = 0
    bit_pos: int = 0
    bytes: list[u8] = []
    bits_written: int = 0

    def write_bit(self, bit: int):
        self.buffer = self.buffer << 1 | bit
        self.bit_pos += 1
        self.bits_written += 1
        if self.bit_pos == 8:
            self.bytes.append(u8(self.buffer))
            self.buffer = 0
            self.bit_pos = 0

    # A bit, and the opposite one for each that had to wait for it
    def write_bits(self, bit: int, pending: int):
        self.write_bit(bit)
        for _ in range(pending):
            self.write_bit(1 - bit)

    def flush(self) -> list[u8]:
        if self.bit_pos > 0:
            self.bytes.append(u8(self.buffer << 8 - self.bit_pos))
        return self.bytes

def arith_encode(data: list[u8]) -> ArithResult:
    frequencies = [0] * 256
    for byte in data:
        frequencies[byte] += 1
    table = FreqTable(frequencies)
    low, high = 0, 0xFFFFFFFF
    pending = 0
    output = BitOutputStream()
    for byte in data:
        size = high - low + 1
        high = low + size * table.high[byte] // table.total - 1
        low += size * table.low[byte] // table.total
        while True:
            if high < HALF:
                output.write_bits(0, pending)
                pending = 0
            elif low >= HALF:
                output.write_bits(1, pending)
                pending = 0
                low -= HALF
                high -= HALF
            elif low >= QUARTER and high < HALF + QUARTER:
                pending += 1
                low -= QUARTER
                high -= QUARTER
            else:
                break
            low = low << 1
            high = (high << 1 | 1) & 0xFFFFFFFF
    output.write_bits(0 if low < QUARTER else 1, pending + 1)
    return ArithResult(output.flush(), output.bits_written, frequencies)

class BitInputStream:                    # zeros follow after the last byte
    bytes: list[u8]
    byte_pos: int = 0
    bit_pos: int = 0
    current_byte: int = 0

    def __init__(self, bytes: list[u8]):
        self.bytes = bytes
        if bytes:
            self.current_byte = bytes[0]

    def read_bit(self) -> int:
        if self.bit_pos == 8:
            self.byte_pos += 1
            self.bit_pos = 0
            self.current_byte = self.bytes[self.byte_pos] if self.byte_pos < len(self.bytes) else 0
        bit = self.current_byte >> 7 - self.bit_pos & 1
        self.bit_pos += 1
        return bit

def arith_decode(encoded: ArithResult) -> list[u8]:
    table = FreqTable(encoded.frequencies)
    total = table.total
    input = BitInputStream(encoded.data)
    value = 0
    for _ in range(32):
        value = value << 1 | input.read_bit()
    low, high = 0, 0xFFFFFFFF
    result = [u8(0)] * total
    for i in range(total):
        size = high - low + 1
        symbol = bisect_right(table.high, ((value - low + 1) * total - 1) // size)
        result[i] = u8(symbol)
        high = low + size * table.high[symbol] // total - 1
        low += size * table.low[symbol] // total
        while True:
            if high < HALF:
                pass
            elif low >= HALF:
                value -= HALF
                low -= HALF
                high -= HALF
            elif low >= QUARTER and high < HALF + QUARTER:
                value -= QUARTER
                low -= QUARTER
                high -= QUARTER
            else:
                break
            low = low << 1
            high = high << 1 | 1
            value = value << 1 | input.read_bit()
    return result

class ArithEncode(Benchmark):
    test_data: list[u8] = []

    def prepare(self):
        self.test_data = generate_test_data(config_i64(self.name, "size"))

    def run(self, iteration: int):
        self.encoded = arith_encode(self.test_data)
        self.result +%= u32(len(self.encoded.data))

class ArithDecode(ArithEncode):
    decoded: list[u8] = []

    def prepare(self):
        super().prepare()
        self.encoded = arith_encode(self.test_data)

    def run(self, iteration: int):
        self.decoded = arith_decode(self.encoded)
        self.result +%= u32(len(self.decoded))

    def checksum(self) -> u32:
        return self.result +% 100000 if self.decoded == self.test_data else self.result

def benchmarks() -> dict[str, Benchmark]:
    return {"Compress::ArithEncode": ArithEncode(), "Compress::ArithDecode": ArithDecode()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
