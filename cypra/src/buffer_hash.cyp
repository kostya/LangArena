# Hash::SHA256 and Hash::CRC32: every run changes one byte of a random buffer and hashes all of it
from bench import Benchmark, config_i64, run_benchmarks
from helper import next_int

class BufferHash(Benchmark):
    data: list[u8] = []

    def prepare(self):
        self.data = [u8(next_int(256)) for _ in range(config_i64(self.name, "size"))]

    def hash(self) -> u32:
        raise NotImplementedError("hash")

    def run(self, iteration: int):
        byte = u8(next_int(256))
        self.data[next_int(len(self.data))] = byte
        self.result +%= self.hash()

# Not the real SHA-256: byte i is mixed into number i % 8 of eight numbers of 32 bits
def simple_sha256(data: list[u8]) -> list[u8]:
    hashes: list[u32] = [
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
        0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
    ]
    for i, byte in enumerate(data):
        h = hashes[i % 8]
        h = (h << 5) +% h +% byte
        hashes[i % 8] = (h +% (h << 10)) ^ (h >> 6)
    return [u8(h >> shift & 255) for h in hashes for shift in (24, 16, 8, 0)]

class SHA256(BufferHash):
    def hash(self) -> u32:
        digest = simple_sha256(self.data)
        return u32(digest[0]) | u32(digest[1]) << 8 | u32(digest[2]) << 16 | u32(digest[3]) << 24

# CRC-32 with the bits in reversed order (polynomial 0xEDB88320), one bit after the other
def crc32(data: list[u8]) -> u32:
    crc: u32 = 0xFFFFFFFF
    for byte in data:
        crc ^= byte
        for _ in range(8):
            if crc & 1:
                crc = (crc >> 1) ^ 0xEDB88320
            else:
                crc >>= 1
    return crc ^ 0xFFFFFFFF

class CRC32(BufferHash):
    def hash(self) -> u32: return crc32(self.data)

def benchmarks() -> dict[str, Benchmark]:
    return {"Hash::SHA256": SHA256(), "Hash::CRC32": CRC32()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
