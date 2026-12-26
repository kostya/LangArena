# Json::ParseDom: json.loads() builds the document, the averages are taken out of it
import json
from bench import Benchmark, config_i64, run_benchmarks
from helper import checksum_f64
from json_generate import coordinates, to_text

def averages(text: str) -> (float, float, float):
    points = json.loads(text)["coordinates"]
    x = y = z = 0.0
    for p in points:
        x += p["x"].as_float()
        y += p["y"].as_float()
        z += p["z"].as_float()
    n = len(points)
    return x / n, y / n, z / n

class ParseDom(Benchmark):
    json_text: str = ""

    def prepare(self):
        self.json_text = to_text(coordinates(config_i64(self.name, "coords")))

    def run(self, iteration: int):
        for average in averages(self.json_text):
            self.result = self.result +% checksum_f64(average)

def benchmarks() -> dict[str, Benchmark]:
    return {"Json::ParseDom": ParseDom()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
