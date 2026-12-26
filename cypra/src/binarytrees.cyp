# Binarytrees: builds a full binary tree and adds up its nodes; as linked objects and as an arena
from bench import Benchmark, config_i64, run_benchmarks

class TreeNode:
    item: i32
    left: TreeNode? = None
    right: TreeNode? = None

def build(item: int, depth: int) -> TreeNode:
    node = TreeNode(i32(item))
    if depth > 0:
        step = 1 << (depth - 1)
        node.left = build(item - step, depth - 1)
        node.right = build(item + step, depth - 1)
    return node

def total(node: TreeNode) -> int:
    n = int(node.item) + 1
    if node.left:
        n += total(node.left)
    if node.right:
        n += total(node.right)
    return n

class Obj(Benchmark):
    depth: int = 0

    def prepare(self):
        self.depth = config_i64(self.name, "depth")

    def run(self, iteration: int):
        self.result = self.result +% u32(total(build(0, self.depth)))

struct ArenaNode:
    item: i32
    left: i32 = -1
    right: i32 = -1

class Arena(Benchmark):
    depth: int = 0
    nodes: list[ArenaNode] = []

    def build(self, item: int, depth: int) -> int:
        index = len(self.nodes)
        self.nodes.append(ArenaNode(i32(item)))
        if depth > 0:
            step = 1 << (depth - 1)
            left = self.build(item - step, depth - 1)
            right = self.build(item + step, depth - 1)
            self.nodes[index].left = i32(left)
            self.nodes[index].right = i32(right)
        return index

    def total(self, index: int) -> int:
        node = self.nodes[index]
        n = int(node.item) + 1
        if node.left >= 0:
            n += self.total(node.left)
        if node.right >= 0:
            n += self.total(node.right)
        return n

    def prepare(self):
        self.depth = config_i64(self.name, "depth")

    def run(self, iteration: int):
        self.nodes = []
        self.build(0, self.depth)
        self.result = self.result +% u32(self.total(0))

def benchmarks() -> dict[str, Benchmark]:
    return {"Binarytrees::Obj": Obj(), "Binarytrees::Arena": Arena()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
