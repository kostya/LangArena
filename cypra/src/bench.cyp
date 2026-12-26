# The harness: runs the benchmarks of a configuration file in its order, prints time and checksum
import json, sys, time
from helper import reset

class Benchmark:
    name: str = ""                       # as in the configuration; set before prepare()
    result: u32 = 0

    def prepare(self):                   # not timed
        pass

    def run(self, iteration: int):       # timed, and called `iterations` times
        raise NotImplementedError("run")

    def warmup(self, iterations: int):
        for i in range(iterations):
            self.run(i)

    def checksum(self) -> u32:
        return self.result

order: list[str] = []
config: dict[str, json.Value] = {}

def load_config():
    with open(sys.argv[1] if len(sys.argv) > 1 else "../run.js") as f:
        for entry in json.load(f):
            name = entry["name"].as_str()
            order.append(name)
            config[name] = entry

def config_entry(name: str) -> json.Value:
    if not config:
        load_config()
    return config[name]

def config_i64(name: str, field: str) -> int:
    return config_entry(name)[field].as_int()

def config_s(name: str, field: str) -> str:
    return config_entry(name)[field].as_str()

def warmup_iterations(name: str) -> int:
    if "warmup_iterations" in config_entry(name):
        return config_i64(name, "warmup_iterations")
    return max(int(config_i64(name, "iterations") * 0.2), 1)

# `complete`: the table should contain everything that the configuration lists
def run_benchmarks(table: dict[str, Benchmark], complete: bool = False):
    wanted = sys.argv[2].lower() if len(sys.argv) > 2 else ""
    print("start:", time.time_ns() // 1_000_000)
    if not config:
        load_config()
    total, ok, fails = 0.0, 0, 0
    for name in order:
        if wanted not in name.lower():
            continue
        if name not in table:
            if complete:
                print(f"Warning: Benchmark '{name}' defined in config but not found in code")
            continue
        b = table.pop(name)              # its memory is free again after its run
        b.name = name
        iterations = config_i64(name, "iterations")
        reset()
        b.prepare()
        b.warmup(warmup_iterations(name))
        reset()
        print(f"{name}: ", end="", flush=True)

        start = time.perf_counter()
        for i in range(iterations):
            b.run(i)
        seconds = time.perf_counter() - start

        actual = b.checksum()
        expected = u32(config_i64(name, "checksum"))
        if actual == expected:
            ok += 1
            print(f"OK in {seconds:.3f}s", flush=True)
        else:
            fails += 1
            print(f"ERR[actual={actual}, expected={expected}] in {seconds:.3f}s", flush=True)
        total += seconds

    if ok + fails > 0:
        print(f"Summary: {total:.4f}s, {ok + fails}, {ok}, {fails}")
    if complete:
        with open("/tmp/recompile_marker", "w") as f:
            f.write("RECOMPILE_MARKER_0")
    if fails > 0:
        exit(1)
