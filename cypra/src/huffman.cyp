# Compress::HuffEncode and HuffDecode: Huffman coding; every run builds the tree of codes
from bisect import bisect_left
from bench import Benchmark, config_i64, run_benchmarks
from compress_data import generate_test_data

class HuffmanNode:
    frequency: int
    byte_val: u8 = 0
    is_leaf: bool = False
    left: HuffmanNode? = None
    right: HuffmanNode? = None

class HuffmanCodes:                      # a code: the lowest code_lengths[byte] bits of codes[byte]
    code_lengths: list[int] = [0] * 256
    codes: list[int] = [0] * 256

class EncodedResult:
    data: list[u8] = []
    bit_count: int = 0
    frequencies: list[int] = []

def build_huffman_tree(frequencies: list[int]) -> HuffmanNode?:
    nodes = [HuffmanNode(freq, u8(i), True) for i, freq in enumerate(frequencies) if freq > 0]
    nodes.sort(key=lambda n: n.frequency)
    if len(nodes) == 1:
        empty = HuffmanNode(0, is_leaf=True)
        return HuffmanNode(nodes[0].frequency, left=nodes[0], right=empty)
    while len(nodes) > 1:
        left, right = nodes.pop(0), nodes.pop(0)
        parent = HuffmanNode(left.frequency + right.frequency, left=left, right=right)
        nodes.insert(bisect_left(nodes, parent.frequency, key=lambda n: n.frequency), parent)
    return nodes.pop() if nodes else None

def build_huffman_codes(node: HuffmanNode, code: int, length: int, codes: HuffmanCodes):
    if node.is_leaf:
        if length > 0 or node.byte_val != 0:
            codes.code_lengths[node.byte_val] = length
            codes.codes[node.byte_val] = code
        return
    if node.left:
        build_huffman_codes(node.left, code << 1, length + 1, codes)
    if node.right:
        build_huffman_codes(node.right, code << 1 | 1, length + 1, codes)

def huffman_encode(data: list[u8], codes: HuffmanCodes, frequencies: list[int]) -> EncodedResult:
    result: list[u8] = []
    current_byte = bit_pos = total_bits = 0
    for byte in data:
        code = codes.codes[byte]
        for i in reversed(range(codes.code_lengths[byte])):
            if code & (1 << i):
                current_byte |= 1 << (7 - bit_pos)
            bit_pos += 1
            total_bits += 1
            if bit_pos == 8:
                result.append(u8(current_byte))
                current_byte = bit_pos = 0
    if bit_pos > 0:
        result.append(u8(current_byte))
    return EncodedResult(result, total_bits, frequencies)

def huffman_decode(encoded: list[u8], root: HuffmanNode, bit_count: int) -> list[u8]:
    result: list[u8] = []
    node = root
    bits_processed = 0
    for byte in encoded:
        for bit_pos in reversed(range(8)):
            if bits_processed >= bit_count:
                break
            bits_processed += 1
            node = (node.right if byte >> bit_pos & 1 else node.left)!
            if node.is_leaf:
                result.append(node.byte_val)
                node = root
    return result

class HuffEncode(Benchmark):
    test_data: list[u8] = []

    def prepare(self):
        self.test_data = generate_test_data(config_i64(self.name, "size"))

    def encode(self) -> EncodedResult:
        frequencies = [0] * 256
        for byte in self.test_data:
            frequencies[byte] += 1
        codes = HuffmanCodes()
        if tree := build_huffman_tree(frequencies):
            build_huffman_codes(tree, 0, 0, codes)
        return huffman_encode(self.test_data, codes, frequencies)

    def run(self, iteration: int):
        self.encoded = self.encode()
        self.result +%= u32(len(self.encoded.data))

class HuffDecode(HuffEncode):
    decoded: list[u8] = []

    def prepare(self):
        super().prepare()
        self.encoded = self.encode()

    def run(self, iteration: int):
        if tree := build_huffman_tree(self.encoded.frequencies):
            self.decoded = huffman_decode(self.encoded.data, tree, self.encoded.bit_count)
            self.result +%= u32(len(self.decoded))

    def checksum(self) -> u32:
        return self.result +% 100000 if self.decoded == self.test_data else self.result

def benchmarks() -> dict[str, Benchmark]:
    return {"Compress::HuffEncode": HuffEncode(), "Compress::HuffDecode": HuffDecode()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
