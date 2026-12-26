# The input of all Compress benchmarks: so many bytes of a repeated pattern
def generate_test_data(size: int) -> list[u8]:
    pattern = b"ABRACADABRA"
    return [pattern[i % len(pattern)] for i in range(size)]
