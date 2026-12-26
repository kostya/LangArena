# Calculator::Ast: parses a random program of assignments by recursive descent into a tree
from bench import Benchmark, config_i64, run_benchmarks
from helper import next_int, checksum_str

enum Node:
    Number(value: int)
    Variable(name: str)
    BinaryOp(op: u8, left: Node, right: Node)
    Assignment(name: str, expr: Node)

def random_program(n: int) -> str:
    lines = ["v0 = 1"]
    for v in range(1, 11):
        lines.append(f"v{v} = v{v - 1} + {v}")
    for i in range(n):
        v = i + 10
        more = ""
        match next_int(10):
            case 0:
                more = (f"(v{v - 1} / 3) * 4 - {i} / (3 + (18 - v{v - 2})) % v{v - 3}"
                        f" + 2 * ((9 - v{v - 6}) * (v{v - 5} + 7))")
            case 1: more = f"v{v - 1} + (v{v - 2} + v{v - 3}) * v{v - 4} - (v{v - 5} / v{v - 6})"
            case 2: more = f"(3789 - (((v{v - 7})))) + 1"
            case 3: more = f"4/2 * (1-3) + v{v - 9}/v{v - 5}"
            case 4: more = f"1+2+3+4+5+6+v{v - 1}"
            case 5: more = f"(99999 / v{v - 3})"
            case 6: more = f"0 + 0 - v{v - 8}"
            case 7: more = f"((((((((((v{v - 6})))))))))) * 2"
            case 8: more = f"{i} * (v{v - 1}%6)%7"
            case 9: more = f"(1)/(0-v{v - 5}) + (v{v - 7})"
        lines.append(f"v{v} = v{v - 1} + {more}")
    return "\n".join(lines) + "\n"

class Parser:
    input: list[u8]
    pos: int = 0
    current: u8 = 0                      # the byte at pos, 0 at the end

    def __init__(self, input: list[u8]):
        self.input = input
        if input:
            self.current = input[0]

    def parse(self) -> list[Node]:
        expressions: list[Node] = []
        self.skip_whitespace()
        while self.current != 0:
            expressions.append(self.parse_expression())
            self.skip_whitespace()
        return expressions

    def parse_expression(self) -> Node:
        node = self.parse_term()
        while True:
            self.skip_whitespace()
            op = self.current
            if op != ord("+") and op != ord("-"):
                return node
            self.advance()
            node = Node.BinaryOp(op, node, self.parse_term())

    def parse_term(self) -> Node:
        node = self.parse_factor()
        while True:
            self.skip_whitespace()
            op = self.current
            if op != ord("*") and op != ord("/") and op != ord("%"):
                return node
            self.advance()
            node = Node.BinaryOp(op, node, self.parse_factor())

    def parse_factor(self) -> Node:
        self.skip_whitespace()
        if self.is_digit():
            return self.parse_number()
        if self.is_letter():
            return self.parse_variable()
        if self.current == ord("("):
            self.advance()
            node = self.parse_expression()
            self.skip_whitespace()
            if self.current == ord(")"):
                self.advance()
            return node
        self.advance()
        return Node.Number(0)

    def parse_number(self) -> Node:
        start = self.pos
        while self.is_digit():
            self.advance()
        return Node.Number(int(self.input[start:self.pos].decode()))

    def parse_variable(self) -> Node:
        start = self.pos
        while self.is_letter() or self.is_digit():
            self.advance()
        name = self.input[start:self.pos].decode()
        self.skip_whitespace()
        if self.current == ord("="):
            self.advance()
            return Node.Assignment(name, self.parse_expression())
        return Node.Variable(name)

    def advance(self):
        self.pos += 1
        self.current = self.input[self.pos] if self.pos < len(self.input) else 0

    def skip_whitespace(self):
        while (self.current == ord(" ") or self.current == ord("\t") or
               self.current == ord("\n") or self.current == ord("\r")):
            self.advance()

    def is_digit(self) -> bool: return ord("0") <= self.current <= ord("9")

    def is_letter(self) -> bool:
        return ord("a") <= self.current <= ord("z") or ord("A") <= self.current <= ord("Z")

class CalculatorAst(Benchmark):
    text: list[u8] = []
    expressions: list[Node] = []

    def prepare(self):
        self.text = random_program(config_i64(self.name, "operations")).encode()

    def run(self, iteration: int):
        parser = Parser(self.text)
        self.expressions = parser.parse()
        self.result +%= u32(len(self.expressions))
        if self.expressions:
            match self.expressions[-1]:
                case Assignment(name, _): self.result +%= checksum_str(name)
                case _: pass

def benchmarks() -> dict[str, Benchmark]:
    return {"Calculator::Ast": CalculatorAst()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
