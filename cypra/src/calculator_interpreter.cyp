# Calculator::Interpreter: evaluates the tree of Calculator::Ast in a new interpreter each time
from bench import Benchmark, config_i64, run_benchmarks
from calculator_ast import Node, Parser, random_program

# Division that rounds towards zero; dividing by zero gives 0
def simple_div(a: int, b: int) -> int:
    if b == 0:
        return 0
    if a >= 0 and b > 0 or a < 0 and b < 0:
        return a // b
    return -(abs(a) // abs(b))

def simple_mod(a: int, b: int) -> int:
    return 0 if b == 0 else a - simple_div(a, b) * b

class Interpreter:
    variables: dict[str, int] = {}

    def evaluate(self, node: Node) -> int:
        match node:
            case Number(value): return value
            case Variable(name): return self.variables.get(name, 0)
            case BinaryOp(op, left, right):
                a, b = self.evaluate(left), self.evaluate(right)
                match op:
                    case 43: return a +% b                          # +
                    case 45: return a -% b                          # -
                    case 42: return a *% b                          # *
                    case 47: return simple_div(a, b)                # /
                    case 37: return simple_mod(a, b)                # %
                    case _: return 0
            case Assignment(name, expr):
                value = self.evaluate(expr)
                self.variables[name] = value
                return value

    def run(self, expressions: list[Node]) -> int:
        result = 0
        for e in expressions:
            result = self.evaluate(e)
        return result

class CalculatorInterpreter(Benchmark):
    ast: list[Node] = []

    def prepare(self):
        self.ast = Parser(random_program(config_i64(self.name, "operations")).encode()).parse()

    def run(self, iteration: int):
        self.result +%= u32(Interpreter().run(self.ast) & 0xFFFFFFFF)

def benchmarks() -> dict[str, Benchmark]:
    return {"Calculator::Interpreter": CalculatorInterpreter()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
