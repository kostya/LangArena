# Base64::Encode with the module base64
import base64
from bench import Benchmark, config_i64, run_benchmarks
from helper import checksum_str

def preview(s: str) -> str: return s[:4] + "..." if len(s) > 4 else s

class Encode(Benchmark):
    data: bytes = b""
    encoded: bytes = b""

    def prepare(self):
        self.data = b"a" * config_i64(self.name, "size")
        self.encoded = base64.b64encode(self.data)

    def run(self, iteration: int):
        self.encoded = base64.b64encode(self.data)
        self.result = self.result +% u32(len(self.encoded))

    def checksum(self) -> u32:
        data = preview(self.data.decode())
        encoded = preview(self.encoded.decode())
        return checksum_str(f"encode {data} to {encoded}: {self.result}")

def benchmarks() -> dict[str, Benchmark]:
    return {"Base64::Encode": Encode()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
