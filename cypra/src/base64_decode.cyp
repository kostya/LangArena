# Base64::Decode with the module base64
import base64
from base64_encode import preview
from bench import Benchmark, config_i64, run_benchmarks
from helper import checksum_str

class Decode(Benchmark):
    encoded: bytes = b""
    data: bytes = b""

    def prepare(self):
        self.encoded = base64.b64encode(b"a" * config_i64(self.name, "size"))
        self.data = base64.b64decode(self.encoded)

    def run(self, iteration: int):
        self.data = base64.b64decode(self.encoded)
        self.result = self.result +% u32(len(self.data))

    def checksum(self) -> u32:
        encoded = preview(self.encoded.decode())
        decoded = preview(self.data.decode())
        return checksum_str(f"decode {encoded} to {decoded}: {self.result}")

def benchmarks() -> dict[str, Benchmark]:
    return {"Base64::Decode": Decode()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
