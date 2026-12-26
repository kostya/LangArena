# Json::Generate: json.dumps() writes the fields of the classes
import json
from bench import Benchmark, config_i64, run_benchmarks
from helper import next_float, next_int

class Coordinate:
    x: float
    y: float
    z: float
    name: str
    opts: dict[str, (int, bool)]

struct Document:
    coordinates: list[Coordinate]
    info: str

def coordinates(n: int) -> list[Coordinate]:
    return [Coordinate(round(next_float(), 8), round(next_float(), 8), round(next_float(), 8),
                       f"{next_float():.7f} {next_int(10000)}", {"1": (1, True)}) for _ in range(n)]

def to_text(data: list[Coordinate]) -> str:
    return json.dumps(Document(data, "some info"), separators=(",", ":"))

class Generate(Benchmark):
    data: list[Coordinate] = []
    text: str = ""

    def prepare(self):
        self.data = coordinates(config_i64(self.name, "coords"))

    def run(self, iteration: int):
        self.text = to_text(self.data)
        if self.text.startswith('{"coordinates":'):
            self.result += 1

def benchmarks() -> dict[str, Benchmark]:
    return {"Json::Generate": Generate()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
