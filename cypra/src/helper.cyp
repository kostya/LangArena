# The helpers that all languages of LangArena share: the same random numbers and the same checksums
IM, IA, IC, INIT = 139968, 3877, 29573, 42
last = INIT

def reset():
    global last
    last = INIT

def next_int(limit: int) -> int:                     # 0 <= x < limit
    global last
    last = (last * IA + IC) % IM
    return last * limit // IM

def next_range(lo: int, hi: int) -> int:             # lo <= x <= hi
    return next_int(hi - lo + 1) + lo

def next_float(limit: float = 1.0) -> float:
    global last
    last = (last * IA + IC) % IM
    return limit * last / IM

# djb2 over the bytes; numbers of type u32 wrap around with +%
def checksum_bytes(data: list[u8]) -> u32:
    h: u32 = 5381
    for b in data:
        h = (h << 5) +% h +% u32(b)
    return h

def checksum_str(text: str) -> u32: return checksum_bytes(text.encode())
def checksum_f64(x: float) -> u32: return checksum_str(f"{x:.7f}")
