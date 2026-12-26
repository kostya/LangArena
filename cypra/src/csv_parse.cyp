# CSV::Parse: rows with quoted texts are read into points, whose coordinates are averaged
import csv
from bench import Benchmark, config_i64, run_benchmarks
from helper import next_float, checksum_str, checksum_f64

struct Point:
    x: float
    y: float
    z: float

def parse_points(data: str) -> list[Point]:
    return [Point(x=float(r[1]), y=float(r[5]), z=float(r[3])) for r in csv.records(data)]

class CsvParse(Benchmark):
    data: str = ""

    def prepare(self):
        data = ""
        for i in range(config_i64(self.name, "rows")):
            c = chr(ord("A") + i % 26)
            x, z, y = next_float(), next_float(), next_float()
            flag = "true" if i % 2 == 0 else "false"
            data += (f"\"point {c}\\n, \"\"{i % 100}\"\"\",{x:.10f},,{z:.10f},"
                     f"\"[{flag}\\n, {i % 100}]\",{y:.10f}\n")
        self.data = data

    def run(self, iteration: int):
        points = parse_points(self.data)
        if not points:
            return
        x_sum = y_sum = z_sum = 0.0
        for p in points:
            x_sum += p.x
            y_sum += p.y
            z_sum += p.z
        n = len(points)
        self.result +%= checksum_f64(x_sum / n)
        self.result +%= checksum_f64(y_sum / n)
        self.result +%= checksum_f64(z_sum / n)

    def checksum(self) -> u32: return self.result +% checksum_str(self.data)

def benchmarks() -> dict[str, Benchmark]:
    return {"CSV::Parse": CsvParse()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
