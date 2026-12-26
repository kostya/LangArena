# Json::ParseMapping: json.loads() reads the text straight into the types of the program
import json
from bench import Benchmark, config_i64, run_benchmarks
from helper import checksum_f64
from json_generate import coordinates, to_text

struct Point:
    x: float
    y: float
    z: float

struct Document:
    coordinates: list[Point]

def parse(text: str) -> list[Point]:
    document: Document = json.loads(text)
    return document.coordinates

def average(points: list[Point]) -> Point:
    x = y = z = 0.0
    for p in points:
        x += p.x
        y += p.y
        z += p.z
    n = len(points)
    return Point(x / n, y / n, z / n)

class ParseMapping(Benchmark):
    json_text: str = ""

    def prepare(self):
        self.json_text = to_text(coordinates(config_i64(self.name, "coords")))

    def run(self, iteration: int):
        p = average(parse(self.json_text))
        self.result = self.result +% checksum_f64(p.x) +% checksum_f64(p.y) +% checksum_f64(p.z)

def benchmarks() -> dict[str, Benchmark]:
    return {"Json::ParseMapping": ParseMapping()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
