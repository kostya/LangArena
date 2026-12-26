# Brainfuck::Array: an interpreter that jumps between matching brackets with a table
from bench import Benchmark, config_s, run_benchmarks

class Tape:
    cells: list[u8] = bytes(30000)
    pos: int = 0

    def get(self) -> u8: return self.cells[self.pos]

    def inc(self):
        self.cells[self.pos] = self.cells[self.pos] +% 1

    def dec(self):
        self.cells[self.pos] = self.cells[self.pos] -% 1

    def advance(self):
        self.pos += 1
        if self.pos >= len(self.cells):
            self.cells.append(0)

    def devance(self):
        if self.pos > 0:
            self.pos -= 1

class Program:
    commands: list[u8]
    jumps: list[int]

    def __init__(self, text: str):
        self.commands = [c for c in text.encode() if c in b"+-><[].,"]
        self.jumps = [0] * len(self.commands)
        open: list[int] = []
        for i, c in enumerate(self.commands):
            if c == ord("["):
                open.append(i)
            elif c == ord("]"):
                if not open:
                    raise ValueError("']' without '['")
                start = open.pop()
                self.jumps[start] = i
                self.jumps[i] = start
        if open:
            raise ValueError("'[' without ']'")

    def run(self) -> u32:
        tape = Tape()
        result: u32 = 0
        pc = 0
        while pc < len(self.commands):
            c = self.commands[pc]
            if c == ord("+"):
                tape.inc()
            elif c == ord("-"):
                tape.dec()
            elif c == ord(">"):
                tape.advance()
            elif c == ord("<"):
                tape.devance()
            elif c == ord("["):
                if tape.get() == 0:
                    pc = self.jumps[pc]
                    continue
            elif c == ord("]"):
                if tape.get() != 0:
                    pc = self.jumps[pc]
                    continue
            elif c == ord("."):
                result = (result << 2) +% u32(tape.get())
            else:
                raise ValueError("',' is not supported")
            pc += 1
        return result

class Brainfuck(Benchmark):
    program: str = ""
    warmup_program: str = ""

    def prepare(self):
        self.program = config_s(self.name, "program")
        self.warmup_program = config_s(self.name, "warmup_program")

    def warmup(self, iterations: int):
        for _ in range(iterations):
            Program(self.warmup_program).run()

    def run(self, iteration: int):
        self.result = self.result +% Program(self.program).run()

def benchmarks() -> dict[str, Benchmark]:
    return {"Brainfuck::Array": Brainfuck()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
