# CLBG::Nbody: the sun and four planets, as objects
from math import pi, sqrt
from bench import Benchmark, run_benchmarks
from helper import checksum_f64

SOLAR_MASS = 4 * pi * pi
DAYS_PER_YEAR = 365.24

class Planet:
    x: float
    y: float
    z: float
    vx: float
    vy: float
    vz: float
    mass: float

    # attracts the planets behind it in the list and is attracted by them, then moves
    def advance(self, bodies: list[Planet], start: int, dt: float):
        for i in range(start, len(bodies)):
            b = bodies[i]
            dx = self.x - b.x
            dy = self.y - b.y
            dz = self.z - b.z
            distance = sqrt(dx * dx + dy * dy + dz * dz)
            mag = dt / (distance * distance * distance)
            mine, other = self.mass * mag, b.mass * mag
            self.vx -= dx * other
            self.vy -= dy * other
            self.vz -= dz * other
            b.vx += dx * mine
            b.vy += dy * mine
            b.vz += dz * mine
        self.x += dt * self.vx
        self.y += dt * self.vy
        self.z += dt * self.vz

def planet(x: float, y: float, z: float, vx: float, vy: float, vz: float, mass: float) -> Planet:
    return Planet(
        x, y, z,
        vx * DAYS_PER_YEAR, vy * DAYS_PER_YEAR, vz * DAYS_PER_YEAR,
        mass * SOLAR_MASS,
    )

def solar_system() -> list[Planet]:
    return [
        planet(0, 0, 0, 0, 0, 0, 1),
        planet(
            4.84143144246472090e+00, -1.16032004402742839e+00, -1.03622044471123109e-01,
            1.66007664274403694e-03, 7.69901118419740425e-03, -6.90460016972063023e-05,
            9.54791938424326609e-04,
        ),
        planet(
            8.34336671824457987e+00, 4.12479856412430479e+00, -4.03523417114321381e-01,
            -2.76742510726862411e-03, 4.99852801234917238e-03, 2.30417297573763929e-05,
            2.85885980666130812e-04,
        ),
        planet(
            1.28943695621391310e+01, -1.51111514016986312e+01, -2.23307578892655734e-01,
            2.96460137564761618e-03, 2.37847173959480950e-03, -2.96589568540237556e-05,
            4.36624404335156298e-05,
        ),
        planet(
            1.53796971148509165e+01, -2.59193146099879641e+01, 1.79258772950371181e-01,
            2.68067772490389322e-03, 1.62824170038242295e-03, -9.51592254519715870e-05,
            5.15138902046611451e-05,
        ),
    ]

def energy(bodies: list[Planet]) -> float:
    e = 0.0
    for i, b in enumerate(bodies):
        e += 0.5 * b.mass * (b.vx * b.vx + b.vy * b.vy + b.vz * b.vz)
        for j in range(i + 1, len(bodies)):
            c = bodies[j]
            dx, dy, dz = b.x - c.x, b.y - c.y, b.z - c.z
            e -= (b.mass * c.mass) / sqrt(dx * dx + dy * dy + dz * dz)
    return e

def offset_momentum(bodies: list[Planet]):
    px = py = pz = 0.0
    for b in bodies:
        px += b.vx * b.mass
        py += b.vy * b.mass
        pz += b.vz * b.mass
    sun = bodies[0]
    sun.vx = -px / SOLAR_MASS
    sun.vy = -py / SOLAR_MASS
    sun.vz = -pz / SOLAR_MASS

class Nbody(Benchmark):
    bodies: list[Planet] = []
    before: float = 0.0

    def prepare(self):
        self.bodies = solar_system()
        offset_momentum(self.bodies)
        self.before = energy(self.bodies)

    def run(self, iteration: int):
        for _ in range(1000):
            for i, b in enumerate(self.bodies):
                b.advance(self.bodies, i + 1, 0.01)

    def checksum(self) -> u32:
        return (checksum_f64(self.before) << 5) & checksum_f64(energy(self.bodies))

def benchmarks() -> dict[str, Benchmark]:
    return {"CLBG::Nbody": Nbody()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
