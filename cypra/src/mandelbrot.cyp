# CLBG::Mandelbrot: a picture with one bit for each pixel
from bench import Benchmark, config_i64, run_benchmarks
from helper import checksum_bytes

ITER = 50
LIMIT = 2.0

class Mandelbrot(Benchmark):
    w: int = 0
    h: int = 0
    picture: list[u8] = []

    def prepare(self):
        self.w = config_i64(self.name, "w")
        self.h = config_i64(self.name, "h")

    def run(self, iteration: int):
        w, h = self.w, self.h
        self.picture.extend(f"P4\n{w} {h}\n".encode())
        bits = byte = 0
        for y in range(h):
            ci = 2.0 * y / h - 1.0
            for x in range(w):
                cr = 2.0 * x / w - 1.5
                zr = zi = tr = ti = 0.0
                i = 0
                while i < ITER and tr + ti <= LIMIT * LIMIT:
                    zi = 2.0 * zr * zi + ci
                    zr = tr - ti + cr
                    tr = zr * zr
                    ti = zi * zi
                    i += 1
                byte = byte << 1 | (1 if tr + ti <= LIMIT * LIMIT else 0)
                bits += 1
                if x == w - 1 and bits < 8:                # the last byte of a line is filled up
                    byte <<= 8 - bits
                    bits = 8
                if bits == 8:
                    self.picture.append(u8(byte))
                    bits = byte = 0

    def checksum(self) -> u32: return checksum_bytes(self.picture)

def benchmarks() -> dict[str, Benchmark]:
    return {"CLBG::Mandelbrot": Mandelbrot()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
