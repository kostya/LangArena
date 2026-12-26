# Etc::Words: counts the words of a text and finds the most frequent one
from bench import Benchmark, config_i64, run_benchmarks
from helper import next_int, checksum_str

class Words(Benchmark):
    text: str = ""

    def prepare(self):
        chars = "abcdefghijklmnopqrstuvwxyz"
        word_len = config_i64(self.name, "word_len")
        words: list[str] = []
        for _ in range(config_i64(self.name, "words")):
            size = next_int(word_len) + next_int(3) + 3
            words.append("".join([chars[next_int(len(chars))] for _ in range(size)]))
        self.text = " ".join(words)

    def run(self, iteration: int):
        frequencies: dict[str, int] = {}
        for word in self.text.split():
            frequencies[word] = frequencies.get(word, 0) + 1
        top, most = "", 0
        for word, count in frequencies.items():
            if count > most:
                top, most = word, count
        self.result = self.result +% u32(most) +% checksum_str(top) +% u32(len(frequencies))

def benchmarks() -> dict[str, Benchmark]:
    return {"Etc::Words": Words()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
