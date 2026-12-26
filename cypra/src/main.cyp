# LangArena in Cypra: main [run.js [part of a name]] runs the benchmarks that the file lists
import binarytrees
import brainfuck_array, brainfuck_recursion
import matmul, matmul_m
import base64_encode, base64_decode
import json_generate, json_parse_dom, json_parse_mapping
import csv_parse
import sieve, text_raytracer, neural_net, cache_simulation, game_of_life, words, log_parser
import template
import sort
import graph_path
import buffer_hash
import calculator_ast, calculator_interpreter
import maze
import fannkuchredux, mandelbrot, nbody, spectralnorm
import bwt, huffman, arith, lzw
import distance
from bench import run_benchmarks

run_benchmarks({
    **binarytrees.benchmarks(),
    **brainfuck_array.benchmarks(),
    **brainfuck_recursion.benchmarks(),
    **matmul.benchmarks(),
    **matmul_m.benchmarks(),
    **base64_encode.benchmarks(),
    **base64_decode.benchmarks(),
    **json_generate.benchmarks(),
    **json_parse_dom.benchmarks(),
    **json_parse_mapping.benchmarks(),
    **csv_parse.benchmarks(),
    **sieve.benchmarks(),
    **text_raytracer.benchmarks(),
    **neural_net.benchmarks(),
    **cache_simulation.benchmarks(),
    **game_of_life.benchmarks(),
    **words.benchmarks(),
    **log_parser.benchmarks(),
    **template.benchmarks(),
    **sort.benchmarks(),
    **graph_path.benchmarks(),
    **buffer_hash.benchmarks(),
    **calculator_ast.benchmarks(),
    **calculator_interpreter.benchmarks(),
    **maze.benchmarks(),
    **fannkuchredux.benchmarks(),
    **mandelbrot.benchmarks(),
    **nbody.benchmarks(),
    **spectralnorm.benchmarks(),
    **bwt.benchmarks(),
    **huffman.benchmarks(),
    **arith.benchmarks(),
    **lzw.benchmarks(),
    **distance.benchmarks(),
}, complete=True)
