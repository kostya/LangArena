# Etc::TextRaytracer: three spheres and a light, drawn with letters
from math import sqrt
from bench import Benchmark, config_i64, run_benchmarks

struct Vector:
    x: float
    y: float
    z: float

    def __add__(self, o: Vector) -> Vector:
        return Vector(self.x + o.x, self.y + o.y, self.z + o.z)

    def __sub__(self, o: Vector) -> Vector:
        return Vector(self.x - o.x, self.y - o.y, self.z - o.z)

    def scale(self, s: float) -> Vector:
        return Vector(self.x * s, self.y * s, self.z * s)

    def dot(self, o: Vector) -> float:
        return self.x * o.x + self.y * o.y + self.z * o.z

    def magnitude(self) -> float: return sqrt(self.dot(self))
    def normalize(self) -> Vector: return self.scale(1.0 / self.magnitude())

struct Color:
    r: float
    g: float
    b: float

    def __add__(self, o: Color) -> Color:
        return Color(self.r + o.r, self.g + o.g, self.b + o.b)

    def scale(self, s: float) -> Color:
        return Color(self.r * s, self.g * s, self.b * s)

struct Ray:
    orig: Vector
    dir: Vector

struct Light:
    position: Vector
    color: Color

struct Sphere:
    center: Vector
    radius: float
    color: Color

    def normal(self, at: Vector) -> Vector:
        return (at - self.center).normalize()

LIGHT = Light(Vector(0.7, -1, 1.7), Color(1, 1, 1))
SCENE = [
    Sphere(Vector(-1, 0, 3), 0.3, Color(1, 0, 0)),
    Sphere(Vector(0, 0, 3), 0.8, Color(0, 1, 0)),
    Sphere(Vector(1, 0, 3), 0.4, Color(0, 0, 1)),
]
SHADES = ".-+*XM"

def intersect(ray: Ray, center: Vector, radius: float) -> float?:
    l = center - ray.orig
    tca = l.dot(ray.dir)
    if tca < 0:
        return None
    d2 = l.dot(l) - tca * tca
    r2 = radius * radius
    if d2 > r2:
        return None
    t0 = tca - sqrt(r2 - d2)
    if t0 > 10000:
        return None
    return t0

def diffuse_shading(at: Vector, obj: Sphere, light: Light) -> Color:
    lam = (light.position - at).normalize().dot(obj.normal(at))
    return light.color.scale(max(0.0, min(lam, 1.0)) * 0.5) + obj.color.scale(0.3)

def shade(ray: Ray, obj: Sphere, t: float) -> int:
    color = diffuse_shading(ray.orig + ray.dir.scale(t), obj, LIGHT)
    return int((color.r + color.g + color.b) / 3 * 6)

class TextRaytracer(Benchmark):
    w: int = 0
    h: int = 0

    def prepare(self):
        self.w = config_i64(self.name, "w")
        self.h = config_i64(self.name, "h")

    def run(self, iteration: int):
        fw, fh = float(self.w), float(self.h)
        for j in range(self.h):
            for i in range(self.w):
                direction = Vector((i - fw / 2) / fw, (j - fh / 2) / fh, 1).normalize()
                ray = Ray(Vector(0, 0, 0), direction)
                pixel = " "
                for obj in SCENE:
                    t = intersect(ray, obj.center, obj.radius)
                    if t is not None:
                        pixel = SHADES[shade(ray, obj, t)]
                        break
                self.result = self.result +% u32(ord(pixel))

def benchmarks() -> dict[str, Benchmark]:
    return {"Etc::TextRaytracer": TextRaytracer()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
