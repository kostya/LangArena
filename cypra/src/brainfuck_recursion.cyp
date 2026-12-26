# Brainfuck::Recursion: an interpreter over a tree of operations
from bench import Benchmark, config_s, run_benchmarks

enum Op:
    Dec
    Inc
    Prev
    Next
    Print
    Loop(body: list[Op])

class Tape:
    cells: list[u8] = bytes(30000)
    pos: int = 0

    def get(self) -> u8: return self.cells[self.pos]

    def inc(self):
        self.cells[self.pos] = self.cells[self.pos] +% 1

    def dec(self):
        self.cells[self.pos] = self.cells[self.pos] -% 1

    def prev(self):
        if self.pos > 0:
            self.pos -= 1

    def next(self):
        self.pos += 1
        if self.pos >= len(self.cells):
            self.cells.append(0)

def parse(code: Iterator[str]) -> list[Op]:
    ops: list[Op] = []
    for c in code:
        match c:
            case "-": ops.append(Op.Dec)
            case "+": ops.append(Op.Inc)
            case "<": ops.append(Op.Prev)
            case ">": ops.append(Op.Next)
            case ".": ops.append(Op.Print)
            case "[": ops.append(Op.Loop(parse(code)))
            case "]": break
    return ops

class Machine:
    tape: Tape = Tape()
    result: int = 0

    def execute(self, ops: list[Op]):
        for op in ops:
            match op:
                case Dec: self.tape.dec()
                case Inc: self.tape.inc()
                case Prev: self.tape.prev()
                case Next: self.tape.next()
                case Print: self.result = (self.result << 2) + self.tape.get()
                case Loop(body):
                    while self.tape.get() != 0:
                        self.execute(body)

def run_text(text: str) -> int:
    machine = Machine()
    machine.execute(parse(iter(text)))
    return machine.result

class Brainfuck(Benchmark):
    program: str = ""
    warmup_program: str = ""

    def prepare(self):
        self.program = config_s(self.name, "program")
        self.warmup_program = config_s(self.name, "warmup_program")

    def warmup(self, iterations: int):
        for _ in range(iterations):
            run_text(self.warmup_program)

    def run(self, iteration: int):
        self.result = self.result +% u32(run_text(self.program) & 0xffffffff)

def benchmarks() -> dict[str, Benchmark]:
    return {"Brainfuck::Recursion": Brainfuck()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
