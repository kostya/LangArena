# Etc::CacheSimulation: an LRU cache, made of a dict and a doubly linked list of nodes
from bench import Benchmark, config_i64, run_benchmarks
from helper import next_int

class Node:
    key: str
    value: str
    prev: Node? = None
    next: Node? = None

class LruCache:
    capacity: int
    cache: dict[str, Node] = {}
    head: Node? = None                   # used last
    tail: Node? = None                   # not used for the longest time
    size: int = 0

    def get(self, key: str) -> str?:
        node = self.cache.get(key)
        if node is None:
            return None
        self.move_to_front(node)
        return node.value

    def put(self, key: str, value: str):
        node = self.cache.get(key)
        if node is not None:
            node.value = value
            self.move_to_front(node)
            return
        if self.size >= self.capacity:
            self.remove_oldest()
        node = Node(key, value)
        self.cache[key] = node
        self.add_to_front(node)
        self.size += 1

    def move_to_front(self, node: Node):
        if node is self.head:
            return
        prev, next = node.prev, node.next
        if prev:
            prev.next = next
        if next:
            next.prev = prev
        if node is self.tail:
            self.tail = prev
        node.prev = None
        self.add_to_front(node)

    def add_to_front(self, node: Node):
        node.next = self.head
        if self.head:
            self.head.prev = node
        self.head = node
        if self.tail is None:
            self.tail = node

    def remove_oldest(self):
        oldest = self.tail
        if oldest is None:
            return
        del self.cache[oldest.key]
        if oldest.prev:
            oldest.prev.next = None
        self.tail = oldest.prev
        if oldest is self.head:
            self.head = None
        self.size -= 1

class CacheSimulation(Benchmark):
    values: int = 0
    hits: u32 = 0
    misses: u32 = 0

    def prepare(self):
        self.values = config_i64(self.name, "values")
        self.cache = LruCache(config_i64(self.name, "size"))

    def run(self, iteration: int):
        for _ in range(1000):
            key = f"item_{next_int(self.values)}"
            if self.cache.get(key) is not None:
                self.hits += 1
                self.cache.put(key, f"updated_{iteration}")
            else:
                self.misses += 1
                self.cache.put(key, f"new_{iteration}")

    def checksum(self) -> u32:
        result: u32 = 5432
        for x in (self.hits, self.misses, u32(self.cache.size)):
            result = (result << 5) +% x
        return result

def benchmarks() -> dict[str, Benchmark]:
    return {"Etc::CacheSimulation": CacheSimulation()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
