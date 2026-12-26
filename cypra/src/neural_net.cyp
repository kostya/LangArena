# Etc::NeuralNet: neurons and synapses as objects that point to one another; learns XOR
from math import exp
from bench import Benchmark, run_benchmarks
from helper import checksum_f64, next_float

LEARNING_RATE = 1.0
MOMENTUM = 0.3
RATE = 0.3

class Synapse:
    weight: float
    source: Neuron
    dest: Neuron
    prev_weight: float = 0.0

class Neuron:
    threshold: float
    prev_threshold: float
    output: float = 0.0
    error: float = 0.0
    synapses_in: list[Synapse] = []
    synapses_out: list[Synapse] = []

    def __init__(self):
        self.threshold = self.prev_threshold = next_float() * 2 - 1

    def calculate_output(self):
        activation = 0.0
        for s in self.synapses_in:
            activation += s.weight * s.source.output
        activation -= self.threshold
        self.output = 1.0 / (1.0 + exp(-activation))

    def derivative(self) -> float: return self.output * (1.0 - self.output)

    def output_train(self, rate: float, target: float):
        self.error = (target - self.output) * self.derivative()
        self.update_weights(rate)

    def hidden_train(self, rate: float):
        total = 0.0
        for s in self.synapses_out:
            total += s.prev_weight * s.dest.error
        self.error = total * self.derivative()
        self.update_weights(rate)

    def update_weights(self, rate: float):
        for s in self.synapses_in:
            before = s.weight
            s.weight += ((rate * LEARNING_RATE * self.error * s.source.output) +
                         (MOMENTUM * (s.weight - s.prev_weight)))
            s.prev_weight = before
        before = self.threshold
        self.threshold += ((rate * LEARNING_RATE * self.error * -1) +
                           (MOMENTUM * (self.threshold - self.prev_threshold)))
        self.prev_threshold = before

class Network:
    input_layer: list[Neuron]
    hidden_layer: list[Neuron]
    output_layer: list[Neuron]

    def __init__(self, inputs: int, hidden: int, outputs: int):
        self.input_layer = [Neuron() for _ in range(inputs)]
        self.hidden_layer = [Neuron() for _ in range(hidden)]
        self.output_layer = [Neuron() for _ in range(outputs)]
        self.connect(self.input_layer, self.hidden_layer)
        self.connect(self.hidden_layer, self.output_layer)

    def connect(self, sources: list[Neuron], dests: list[Neuron]):
        for source in sources:
            for dest in dests:
                weight = next_float() * 2 - 1
                s = Synapse(weight, source, dest, weight)
                source.synapses_out.append(s)
                dest.synapses_in.append(s)

    def feed_forward(self, inputs: list[float]):
        for neuron, x in zip(self.input_layer, inputs):
            neuron.output = x
        for neuron in self.hidden_layer:
            neuron.calculate_output()
        for neuron in self.output_layer:
            neuron.calculate_output()

    def train(self, inputs: list[float], targets: list[float]):
        self.feed_forward(inputs)
        for neuron, target in zip(self.output_layer, targets):
            neuron.output_train(RATE, target)
        for neuron in self.hidden_layer:
            neuron.hidden_train(RATE)

    def outputs(self) -> list[float]:
        return [neuron.output for neuron in self.output_layer]

class NeuralNet(Benchmark):
    net: Network = Network(0, 0, 0)

    def prepare(self):
        self.net = Network(2, 10, 1)

    def run(self, iteration: int):
        zero, one = [0.0], [1.0]
        in00, in01, in10, in11 = [0.0, 0.0], [0.0, 1.0], [1.0, 0.0], [1.0, 1.0]
        for _ in range(1000):
            self.net.train(in00, zero)
            self.net.train(in10, one)
            self.net.train(in01, one)
            self.net.train(in11, zero)

    def checksum(self) -> u32:
        total = 0.0
        for inputs in [[0.0, 0.0], [0.0, 1.0], [1.0, 0.0], [1.0, 1.0]]:
            self.net.feed_forward(inputs)
            for x in self.net.outputs():
                total += x
        return checksum_f64(total)

def benchmarks() -> dict[str, Benchmark]:
    return {"Etc::NeuralNet": NeuralNet()}

if __name__ == "__main__":
    run_benchmarks(benchmarks())
