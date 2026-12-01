{
  "desc": "    LangArena summary json\n\n    lang: language\n    group: \"prod\" - main table; \"hack\" - excluded from the main table because it is slow or uses hack/unsafe flags\n    memory: averaged peak RSS in MB for the run\n    runtime: total benchmark run time in seconds, aggregated over all benchmarks (excludes warmup)\n    performance_points: normalized summary performance in points from 0 to 100 (tagged points: 0 - worst, 50 - average, 90 - avg of the group of fast langs, 100 - perfect)\n    compile: [cold-walltime, cold-usertime, cold-memory, inc-walltime, inc-usertime, inc-memory]\n      (cold/inc - fresh compile without cache vs. compile after a 1-file change\n       walltime: compile waiting time in seconds\n       usertime: compile work time in seconds\n       memory: peak RSS of the compiler in MB\n       empty array [] means no separate compile step: interpreter / JIT-only / no build phase)\n\n    expressiveness: language expressiveness in percent, higher is better\n      (interpreted as: how much more expressive a language is compared to an average language; negative = less expressive than average)\n",
  "date": "2026-11-28",
  "runs": {
    "C/Clang": {
      "lang": "C",
      "group": "prod",
      "runtime": 54.73,
      "memory": 23.37,
      "performance_points": 88.31,
      "compile": [2.68,5.02,124.1,0.05,0.03,59.38]
    },
    "C/Gcc": {
      "lang": "C",
      "group": "prod",
      "runtime": 55.89,
      "memory": 23.35,
      "performance_points": 87.15,
      "compile": [8.07,13.34,317.8,0.08,0.04,54.13]
    },
    "C/Clang/Fast": {
      "lang": "C",
      "group": "hack",
      "runtime": 59.11,
      "memory": 23.35,
      "performance_points": 86.84,
      "compile": [2.9,5.52,127.9,0.05,0.02,61.38]
    },
    "C/Gcc/Fast": {
      "lang": "C",
      "group": "hack",
      "runtime": 54.56,
      "memory": 23.41,
      "performance_points": 87.56,
      "compile": [8.94,16.24,333.1,0.07,0.04,54.08]
    },
    "C/Clang/Unsafe": {
      "lang": "C",
      "group": "hack",
      "runtime": 47.71,
      "memory": 23.35,
      "performance_points": 88.75,
      "compile": [2.87,5.69,129.7,0.05,0.02,61.59]
    },
    "C/Gcc/Unsafe": {
      "lang": "C",
      "group": "hack",
      "runtime": 48.84,
      "memory": 23.48,
      "performance_points": 88.33,
      "compile": [8.97,15.33,333.6,0.07,0.04,54.55]
    },
    "C/mycc/LLVM/Default": {
      "lang": "C",
      "group": "hack",
      "runtime": 62.28,
      "memory": 23.31,
      "performance_points": 84.15,
      "compile": [2.68,4.5,124.2,0.06,0.03,81.39]
    },
    "C/mycc/QBE/Default": {
      "lang": "C",
      "group": "hack",
      "runtime": 75.97,
      "memory": 23.41,
      "performance_points": 77.18,
      "compile": [2.65,4.03,124.4,0.06,0.02,62.46]
    },
    "C/mycc/C-Clang": {
      "lang": "C",
      "group": "hack",
      "runtime": 60.21,
      "memory": 23.28,
      "performance_points": 85.33,
      "compile": [2.74,5.01,124.8,0.08,0.03,62.53]
    },
    "C/mycc/LLVM/Final": {
      "lang": "C",
      "group": "prod",
      "runtime": 55.59,
      "memory": 23.35,
      "performance_points": 87.85,
      "compile": [2.71,5.3,123.9,0.06,0.02,84.27]
    },
    "C/mycc/C-Clang/Final": {
      "lang": "C",
      "group": "hack",
      "runtime": 55.34,
      "memory": 23.29,
      "performance_points": 87.61,
      "compile": [2.72,5.45,124.3,0.07,0.04,62.84]
    },
    "C/mycc/GM": {
      "lang": "C",
      "group": "hack",
      "runtime": 60.14,
      "memory": 23.41,
      "performance_points": 84.99,
      "compile": [2.66,4.04,124.6,0.06,0.02,67.26]
    },
    "C/mycc/GM/Final": {
      "lang": "C",
      "group": "hack",
      "runtime": 55.45,
      "memory": 23.26,
      "performance_points": 87.58,
      "compile": [2.67,4.1,124.4,0.06,0.03,68.01]
    },
    "C/cproc/QBE": {
      "lang": "C",
      "group": "hack",
      "runtime": 86.96,
      "memory": 23.43,
      "performance_points": 75.03,
      "compile": [7.11,7.85,294.5,0.04,0.02,14.59]
    },
    "C/Clang/PGO": {
      "lang": "C",
      "group": "hack",
      "runtime": 57.72,
      "memory": 23.18,
      "performance_points": 86.29,
      "compile": [2.56,4.6,124.0,0.27,1.66,76.39]
    },
    "C/Gcc/PGO": {
      "lang": "C",
      "group": "hack",
      "runtime": 56.11,
      "memory": 23.3,
      "performance_points": 87.28,
      "compile": [8.71,14.13,329.2,0.68,4.4,74.41]
    },
    "C++/Clang++": {
      "lang": "C++",
      "group": "prod",
      "runtime": 59.19,
      "memory": 30.66,
      "performance_points": 88.18,
      "compile": [5.69,19.21,204.5,0.21,0.18,88.7]
    },
    "C++/G++": {
      "lang": "C++",
      "group": "prod",
      "runtime": 59.95,
      "memory": 30.95,
      "performance_points": 88.44,
      "compile": [17.19,41.63,453.3,0.31,0.25,109.9]
    },
    "C++/Clang++/Fast": {
      "lang": "C++",
      "group": "hack",
      "runtime": 61.23,
      "memory": 30.64,
      "performance_points": 89.02,
      "compile": [3.88,18.79,205.0,0.21,0.17,91.29]
    },
    "C++/G++/Fast": {
      "lang": "C++",
      "group": "hack",
      "runtime": 57.92,
      "memory": 30.76,
      "performance_points": 88.4,
      "compile": [11.96,42.48,453.1,0.31,0.25,110.2]
    },
    "C++/Clang++/Unsafe": {
      "lang": "C++",
      "group": "hack",
      "runtime": 49.98,
      "memory": 30.65,
      "performance_points": 90.85,
      "compile": [3.92,19.03,205.1,0.21,0.16,91.96]
    },
    "C++/G++/Unsafe": {
      "lang": "C++",
      "group": "hack",
      "runtime": 51.88,
      "memory": 30.88,
      "performance_points": 90.16,
      "compile": [11.73,39.63,443.7,0.3,0.25,110.0]
    },
    "C++/Clang++/PGO": {
      "lang": "C++",
      "group": "hack",
      "runtime": 61.96,
      "memory": 30.55,
      "performance_points": 86.81,
      "compile": [5.79,18.98,206.6,1.73,12.96,206.5]
    },
    "C++/G++/PGO": {
      "lang": "C++",
      "group": "hack",
      "runtime": 59.26,
      "memory": 30.96,
      "performance_points": 88.44,
      "compile": [18.22,43.15,456.5,2.95,23.75,359.3]
    },
    "C++/CppGM": {
      "lang": "C++",
      "group": "hack",
      "runtime": 59.34,
      "memory": 30.84,
      "performance_points": 88.24,
      "compile": [5.41,11.84,196.3,0.13,0.09,47.24]
    },
    "C++/CppGM/Fast": {
      "lang": "C++",
      "group": "hack",
      "runtime": 56.02,
      "memory": 30.82,
      "performance_points": 90.81,
      "compile": [3.59,10.22,174.7,0.13,0.1,47.12]
    },
    "Goose/Clang": {
      "lang": "Goose",
      "group": "prod",
      "runtime": 38.54,
      "memory": 26.47,
      "performance_points": 95.87,
      "compile": [4.01,3.87,155.9,4.01,3.87,155.5]
    },
    "Goose/Clang/Fast": {
      "lang": "Goose",
      "group": "hack",
      "runtime": 38.05,
      "memory": 26.64,
      "performance_points": 96.19,
      "compile": [4.21,4.08,156.4,4.22,4.09,156.2]
    },
    "Goose/GCC": {
      "lang": "Goose",
      "group": "hack",
      "runtime": 45.02,
      "memory": 26.65,
      "performance_points": 92.2,
      "compile": [7.33,7.11,341.0,7.34,7.13,339.1]
    },
    "Goose/GCC/Fast": {
      "lang": "Goose",
      "group": "hack",
      "runtime": 42.36,
      "memory": 26.6,
      "performance_points": 93.56,
      "compile": [8.74,8.54,342.8,8.76,8.54,342.8]
    },
    "Goose/Go": {
      "lang": "Goose",
      "group": "hack",
      "runtime": 67.91,
      "memory": 32.73,
      "performance_points": 84.75,
      "compile": [3.72,13.25,330.4,1.57,4.48,315.6]
    },
    "Rust": {
      "lang": "Rust",
      "group": "prod",
      "runtime": 54.54,
      "memory": 29.49,
      "performance_points": 90.59,
      "compile": [5.94,40.85,562.2,4.04,20.18,446.9]
    },
    "Rust/WMO": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 54.26,
      "memory": 29.37,
      "performance_points": 90.62,
      "compile": [11.44,37.28,525.1,3.75,3.65,301.3]
    },
    "Rust/WMO/Unchecked": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 54.19,
      "memory": 29.31,
      "performance_points": 90.68,
      "compile": [11.37,36.92,525.9,3.73,3.65,303.3]
    },
    "Rust/MaxPerf/Unsafe": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 53.89,
      "memory": 29.39,
      "performance_points": 90.69,
      "compile": [17.1,36.99,521.1,11.0,10.82,361.0]
    },
    "Rust/WASM/Node": {
      "lang": "Rust",
      "group": "prod",
      "runtime": 72.13,
      "memory": 94.23,
      "performance_points": 85.57,
      "compile": [5.71,38.26,435.2,2.64,16.23,371.5]
    },
    "Rust/WASM/Wasmtime": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 96.41,
      "memory": 148.6,
      "performance_points": 80.64,
      "compile": [2.63,16.22,370.4,2.62,16.3,381.3]
    },
    "Rust/WASM/Wasmer": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 95.23,
      "memory": 192.9,
      "performance_points": 79.4,
      "compile": [2.63,16.32,381.3,2.63,16.38,377.2]
    },
    "Rust/WASM/WasmEdge": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 72.7,
      "memory": 76.84,
      "performance_points": 83.09,
      "compile": [27.58,40.99,379.6,27.63,41.04,375.3]
    },
    "Rust/PGO": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 52.55,
      "memory": 29.43,
      "performance_points": 91.33,
      "compile": [7.17,56.85,591.5,5.89,47.95,596.0]
    },
    "Zig": {
      "lang": "Zig",
      "group": "prod",
      "runtime": 64.18,
      "memory": 31.28,
      "performance_points": 80.94,
      "compile": [20.31,19.86,605.5,19.6,18.58,605.1]
    },
    "Zig/Unchecked": {
      "lang": "Zig",
      "group": "hack",
      "runtime": 51.74,
      "memory": 27.18,
      "performance_points": 89.53,
      "compile": [19.13,18.22,583.8,19.21,18.16,593.2]
    },
    "Crystal": {
      "lang": "Crystal",
      "group": "prod",
      "runtime": 79.22,
      "memory": 68.49,
      "performance_points": 75.78,
      "compile": [22.81,21.77,590.7,22.78,21.79,589.2]
    },
    "Crystal/GCRY": {
      "lang": "Crystal",
      "group": "hack",
      "runtime": 77.33,
      "memory": 73.38,
      "performance_points": 78.33,
      "compile": [53.68,51.54,781.5,53.74,51.66,782.9]
    },
    "Crystal/O3": {
      "lang": "Crystal",
      "group": "hack",
      "runtime": 265.1,
      "memory": 67.11,
      "performance_points": 46.41,
      "compile": [12.62,40.31,896.8,3.69,3.88,561.4]
    },
    "Mojo": {
      "lang": "Mojo",
      "group": "prod",
      "runtime": 79.56,
      "memory": 55.83,
      "performance_points": 79.2,
      "compile": [28.9,63.83,2943,155.1,64.13,2954]
    },
    "D/DMD": {
      "lang": "D",
      "group": "hack",
      "runtime": 117.4,
      "memory": 69.75,
      "performance_points": 59.83,
      "compile": [21.68,18.96,2839,9.67,8.73,1342]
    },
    "D/DMD/Perf": {
      "lang": "D",
      "group": "hack",
      "runtime": 114.8,
      "memory": 70.04,
      "performance_points": 60.21,
      "compile": [8.9,7.96,1344,8.85,7.97,1342]
    },
    "D/LDC": {
      "lang": "D",
      "group": "prod",
      "runtime": 75.81,
      "memory": 66.2,
      "performance_points": 81.11,
      "compile": [36.86,35.39,2698,12.24,11.83,1746]
    },
    "D/LDC/Perf": {
      "lang": "D",
      "group": "hack",
      "runtime": 76.93,
      "memory": 66.68,
      "performance_points": 80.29,
      "compile": [12.52,12.07,1744,12.56,12.07,1746]
    },
    "D/LDC/MaxPerf": {
      "lang": "D",
      "group": "hack",
      "runtime": 76.33,
      "memory": 66.25,
      "performance_points": 80.54,
      "compile": [12.56,12.07,1746,12.55,12.07,1747]
    },
    "Gossamer": {
      "lang": "Gossamer",
      "group": "prod",
      "runtime": 54.95,
      "memory": 35.75,
      "performance_points": 87.85,
      "compile": [1.36,3.14,153.9,1.35,3.13,152.9]
    },
    "V/GCC": {
      "lang": "V",
      "group": "hack",
      "runtime": 101.1,
      "memory": 69.67,
      "performance_points": 72.88,
      "compile": [8.86,8.52,149.5,8.87,8.54,149.7]
    },
    "V/GCC/Perf": {
      "lang": "V",
      "group": "hack",
      "runtime": 101.3,
      "memory": 70.08,
      "performance_points": 73.08,
      "compile": [9.12,8.78,150.2,9.12,8.78,149.9]
    },
    "V/Clang": {
      "lang": "V",
      "group": "prod",
      "runtime": 98.4,
      "memory": 70.23,
      "performance_points": 74.51,
      "compile": [5.08,4.9,146.4,5.07,4.88,145.5]
    },
    "V/Clang/Perf": {
      "lang": "V",
      "group": "hack",
      "runtime": 102.4,
      "memory": 71.23,
      "performance_points": 74.01,
      "compile": [5.19,5.01,146.3,5.18,5.0,146.0]
    },
    "Go": {
      "lang": "Go",
      "group": "prod",
      "runtime": 82.86,
      "memory": 67.81,
      "performance_points": 77.46,
      "compile": [0.79,2.4,118.3,0.31,0.85,119.4]
    },
    "C#/JIT": {
      "lang": "C#",
      "group": "prod",
      "runtime": 77.76,
      "memory": 109.9,
      "performance_points": 79.44,
      "compile": [2.23,0.75,148.3,2.19,0.58,139.9]
    },
    "C#/AOT": {
      "lang": "C#",
      "group": "hack",
      "runtime": 93.98,
      "memory": 82.64,
      "performance_points": 72.09,
      "compile": [6.72,0.99,152.8,6.11,1.13,153.4]
    },
    "C#/SC-JIT": {
      "lang": "C#",
      "group": "hack",
      "runtime": 76.93,
      "memory": 97.8,
      "performance_points": 80.11,
      "compile": [9.33,1.07,153.4,8.41,1.06,152.9]
    },
    "C#/SC-AOT": {
      "lang": "C#",
      "group": "hack",
      "runtime": 94.26,
      "memory": 82.87,
      "performance_points": 71.91,
      "compile": [6.86,1.1,152.6,6.09,1.09,153.1]
    },
    "C#/R2R": {
      "lang": "C#",
      "group": "hack",
      "runtime": 96.86,
      "memory": 100.6,
      "performance_points": 70.23,
      "compile": [12.05,1.1,154.2,11.21,1.11,153.8]
    },
    "C#/AOT-EXTREME": {
      "lang": "C#",
      "group": "hack",
      "runtime": 94.39,
      "memory": 82.52,
      "performance_points": 71.79,
      "compile": [6.85,1.38,154.5,6.1,1.09,153.5]
    },
    "F#/JIT": {
      "lang": "F#",
      "group": "prod",
      "runtime": 88.01,
      "memory": 121.9,
      "performance_points": 74.87,
      "compile": [4.41,1.08,153.8,4.3,0.95,151.4]
    },
    "Nim/GCC": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 102.5,
      "memory": 50.37,
      "performance_points": 76.32,
      "compile": [3.75,20.57,148.1,1.89,1.77,146.3]
    },
    "Nim/GCC/Danger": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 89.41,
      "memory": 50.3,
      "performance_points": 81.65,
      "compile": [3.5,17.08,145.0,1.82,1.73,143.7]
    },
    "Nim/GCC/Max": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 87.99,
      "memory": 50.26,
      "performance_points": 82.34,
      "compile": [3.55,17.73,144.0,1.83,1.73,143.8]
    },
    "Nim/GCC/ARC": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 100.9,
      "memory": 38.18,
      "performance_points": 77.78,
      "compile": [3.61,20.5,144.1,1.87,1.76,142.5]
    },
    "Nim/Clang": {
      "lang": "Nim",
      "group": "prod",
      "runtime": 105.5,
      "memory": 50.22,
      "performance_points": 75.88,
      "compile": [2.51,8.6,147.9,1.73,1.63,147.3]
    },
    "Nim/Clang/Danger": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 90.9,
      "memory": 50.2,
      "performance_points": 82.56,
      "compile": [2.38,7.26,145.0,1.68,1.57,144.1]
    },
    "Nim/Clang/Max": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 92.27,
      "memory": 50.15,
      "performance_points": 81.73,
      "compile": [2.38,7.99,143.4,1.69,1.61,145.3]
    },
    "Nim/Clang/ARC": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 103.7,
      "memory": 37.94,
      "performance_points": 78.67,
      "compile": [2.44,8.49,143.2,1.71,1.6,144.0]
    },
    "Nim++/GCC": {
      "lang": "Nim++",
      "group": "hack",
      "runtime": 135.7,
      "memory": 52.13,
      "performance_points": 69.41,
      "compile": [4.09,27.4,146.3,1.97,1.85,147.3]
    },
    "Nim++/GCC/Danger": {
      "lang": "Nim++",
      "group": "hack",
      "runtime": 90.19,
      "memory": 52.13,
      "performance_points": 81.37,
      "compile": [3.74,22.48,145.3,1.9,1.78,144.9]
    },
    "Nim++/Clang": {
      "lang": "Nim++",
      "group": "hack",
      "runtime": 153.9,
      "memory": 51.95,
      "performance_points": 67.62,
      "compile": [2.59,11.1,146.2,1.76,1.67,147.9]
    },
    "Nim++/Clang/Danger": {
      "lang": "Nim++",
      "group": "hack",
      "runtime": 87.4,
      "memory": 51.88,
      "performance_points": 82.77,
      "compile": [2.46,9.64,143.5,1.71,1.6,144.3]
    },
    "Nim/NLVM": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 93.97,
      "memory": 48.44,
      "performance_points": 81.76,
      "compile": [9.99,9.74,322.2,10.01,9.73,322.3]
    },
    "Nim/NLVM/Danger": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 87.52,
      "memory": 48.48,
      "performance_points": 84.28,
      "compile": [9.45,9.17,316.5,9.46,9.18,316.3]
    },
    "Julia/Default": {
      "lang": "Julia",
      "group": "prod",
      "runtime": 87.08,
      "memory": 471.7,
      "performance_points": 72.34,
      "compile": []
    },
    "Julia/Max": {
      "lang": "Julia",
      "group": "hack",
      "runtime": 120.3,
      "memory": 479.7,
      "performance_points": 72.31,
      "compile": []
    },
    "Swift": {
      "lang": "Swift",
      "group": "prod",
      "runtime": 208.0,
      "memory": 64.97,
      "performance_points": 57.85,
      "compile": [25.34,63.92,589.3,11.92,11.72,349.2]
    },
    "Swift/Unchecked": {
      "lang": "Swift",
      "group": "hack",
      "runtime": 186.5,
      "memory": 64.84,
      "performance_points": 62.51,
      "compile": [24.1,58.47,568.4,11.13,10.92,341.9]
    },
    "Odin/Default": {
      "lang": "Odin",
      "group": "prod",
      "runtime": 65.76,
      "memory": 42.33,
      "performance_points": 84.66,
      "compile": [10.38,10.2,463.3,10.16,10.17,469.3]
    },
    "Odin/Opt": {
      "lang": "Odin",
      "group": "hack",
      "runtime": 65.25,
      "memory": 42.3,
      "performance_points": 84.03,
      "compile": [9.79,9.39,461.6,9.77,9.34,456.2]
    },
    "Odin/MaxPerf": {
      "lang": "Odin",
      "group": "hack",
      "runtime": 65.63,
      "memory": 42.3,
      "performance_points": 85.01,
      "compile": [9.74,9.69,467.5,9.71,9.71,456.1]
    },
    "C3": {
      "lang": "C3",
      "group": "prod",
      "runtime": 70.28,
      "memory": 29.67,
      "performance_points": 78.66,
      "compile": [0.9,5.82,347.3,0.9,5.86,340.5]
    },
    "C3/SingleModule": {
      "lang": "C3",
      "group": "hack",
      "runtime": 68.53,
      "memory": 29.79,
      "performance_points": 80.45,
      "compile": [4.54,4.47,224.4,4.51,4.43,222.9]
    },
    "C3/Fast": {
      "lang": "C3",
      "group": "hack",
      "runtime": 62.7,
      "memory": 29.58,
      "performance_points": 85.01,
      "compile": [3.82,3.76,220.6,3.84,3.77,221.6]
    },
    "C3/Fast/SingleModule": {
      "lang": "C3",
      "group": "hack",
      "runtime": 62.58,
      "memory": 29.6,
      "performance_points": 85.04,
      "compile": [3.85,3.78,220.7,3.85,3.78,221.6]
    },
    "C3/Unsafe": {
      "lang": "C3",
      "group": "hack",
      "runtime": 56.79,
      "memory": 29.19,
      "performance_points": 85.51,
      "compile": [4.02,3.95,218.8,4.04,3.97,220.6]
    },
    "Java/OpenJDK": {
      "lang": "Java",
      "group": "prod",
      "runtime": 83.09,
      "memory": 329.6,
      "performance_points": 79.9,
      "compile": [3.29,17.71,574.9,3.35,18.48,596.3]
    },
    "Java/OpenJDK/EA": {
      "lang": "Java",
      "group": "hack",
      "runtime": 81.14,
      "memory": 329.1,
      "performance_points": 81.3,
      "compile": [3.37,18.81,560.8,3.36,18.76,526.5]
    },
    "Java/OpenJDK/Serial": {
      "lang": "Java",
      "group": "hack",
      "runtime": 83.61,
      "memory": 168.7,
      "performance_points": 81.04,
      "compile": [3.28,18.24,562.8,3.29,17.73,530.9]
    },
    "Java/OpenJDK/Opt": {
      "lang": "Java",
      "group": "hack",
      "runtime": 84.05,
      "memory": 254.1,
      "performance_points": 80.39,
      "compile": [3.3,18.42,583.0,3.29,17.85,564.6]
    },
    "Java/GraalVM/JIT": {
      "lang": "Java",
      "group": "prod",
      "runtime": 76.39,
      "memory": 406.5,
      "performance_points": 81.2,
      "compile": [3.6,22.4,564.7,3.6,22.72,569.8]
    },
    "Java/GraalVM/Serial": {
      "lang": "Java",
      "group": "hack",
      "runtime": 74.31,
      "memory": 320.7,
      "performance_points": 82.13,
      "compile": [3.59,22.53,594.2,3.63,22.72,563.0]
    },
    "Kotlin/JVM/Default": {
      "lang": "Kotlin",
      "group": "prod",
      "runtime": 82.4,
      "memory": 329.2,
      "performance_points": 80.37,
      "compile": [17.57,63.63,1289,17.3,64.41,1355]
    },
    "Kotlin/JVM/Opt": {
      "lang": "Kotlin",
      "group": "hack",
      "runtime": 81.22,
      "memory": 2162,
      "performance_points": 80.62,
      "compile": [17.5,65.05,1312,17.3,62.14,1340]
    },
    "Kotlin/JVM/Max": {
      "lang": "Kotlin",
      "group": "hack",
      "runtime": 82.96,
      "memory": 4524,
      "performance_points": 80.99,
      "compile": [17.5,63.3,1326,17.34,63.82,1382]
    },
    "Kotlin/GraalVM/JIT": {
      "lang": "Kotlin",
      "group": "hack",
      "runtime": 76.14,
      "memory": 411.7,
      "performance_points": 81.72,
      "compile": [16.98,68.0,971.0,16.96,67.34,949.4]
    },
    "Scala/JVM/Default": {
      "lang": "Scala",
      "group": "prod",
      "runtime": 90.38,
      "memory": 393.3,
      "performance_points": 75.01,
      "compile": [15.09,67.67,1220,10.33,31.41,948.3]
    },
    "Scala/JVM/Opt": {
      "lang": "Scala",
      "group": "hack",
      "runtime": 90.93,
      "memory": 2172,
      "performance_points": 73.81,
      "compile": [10.31,32.81,939.9,10.27,31.28,1009]
    },
    "Scala/JVM/Max": {
      "lang": "Scala",
      "group": "hack",
      "runtime": 91.72,
      "memory": 4603,
      "performance_points": 75.03,
      "compile": [10.3,32.25,951.7,10.24,31.66,957.2]
    },
    "Scala/GraalVM/JIT": {
      "lang": "Scala",
      "group": "hack",
      "runtime": 81.87,
      "memory": 432.3,
      "performance_points": 78.02,
      "compile": [16.45,80.82,1211,11.16,42.16,1160]
    },
    "Dart/AOT": {
      "lang": "Dart",
      "group": "hack",
      "runtime": 195.7,
      "memory": 112.2,
      "performance_points": 48.38,
      "compile": [1.69,1.76,137.6,1.7,1.8,137.1]
    },
    "Dart/JIT": {
      "lang": "Dart",
      "group": "prod",
      "runtime": 178.7,
      "memory": 349.6,
      "performance_points": 50.18,
      "compile": []
    },
    "TypeScript/Node/Default": {
      "lang": "Typescript",
      "group": "prod",
      "runtime": 135.8,
      "memory": 258.2,
      "performance_points": 58.12,
      "compile": [1.83,1.71,228.6,1.43,1.73,226.0]
    },
    "TypeScript/Bun/JIT": {
      "lang": "Typescript",
      "group": "prod",
      "runtime": 121.6,
      "memory": 235.0,
      "performance_points": 63.35,
      "compile": []
    },
    "TypeScript/Bun/Compiled": {
      "lang": "Typescript",
      "group": "hack",
      "runtime": 121.0,
      "memory": 239.7,
      "performance_points": 63.6,
      "compile": [0.0,0.0,27.34,0.0,0.0,27.33]
    },
    "TypeScript/Deno/Default": {
      "lang": "Typescript",
      "group": "hack",
      "runtime": 171.1,
      "memory": 264.3,
      "performance_points": 57.39,
      "compile": []
    },
    "Python/PYPY": {
      "lang": "Python",
      "group": "prod",
      "runtime": 302.6,
      "memory": 217.1,
      "performance_points": 43.31,
      "compile": []
    },
    "Ruby/CRuby4/YJIT": {
      "lang": "Ruby",
      "group": "hack",
      "runtime": 2351,
      "memory": 121.3,
      "performance_points": 13.16,
      "compile": []
    },
    "Ruby/Truffle/JVM": {
      "lang": "Ruby",
      "group": "hack",
      "runtime": 331.3,
      "memory": 1538,
      "performance_points": 50.08,
      "compile": []
    },
    "Ruby/Spinel/Clang": {
      "lang": "Ruby",
      "group": "prod",
      "runtime": 249.9,
      "memory": 241.4,
      "performance_points": 51.53,
      "compile": [11.82,11.58,191.5,11.8,11.56,191.5]
    },
    "PHP": {
      "lang": "Php",
      "group": "hack",
      "runtime": 510.4,
      "memory": 131.5,
      "performance_points": 39.59,
      "compile": []
    },
    "JS/Node/Default": {
      "lang": "Js",
      "group": "hack",
      "runtime": 135.9,
      "memory": 250.6,
      "performance_points": 57.99,
      "compile": []
    },
    "JS/Bun/JIT": {
      "lang": "Js",
      "group": "hack",
      "runtime": 122.2,
      "memory": 241.9,
      "performance_points": 63.53,
      "compile": []
    },
    "JS/Deno/Default": {
      "lang": "Js",
      "group": "hack",
      "runtime": 157.1,
      "memory": 268.1,
      "performance_points": 58.35,
      "compile": []
    }
  },
  "expressiveness": {
    "Crystal": 37.4,
    "Ruby": 34.9,
    "Scala": 29.3,
    "Gossamer": 27.5,
    "Kotlin": 26.3,
    "Goose": 26.2,
    "Nim": 24.8,
    "Python": 22.8,
    "F#": 20.0,
    "Go": 14.1,
    "Dart": 13.1,
    "Swift": 12.9,
    "C#": 10.2,
    "Julia": 8.2,
    "Javascript": 5.5,
    "Java": 3.4,
    "Typescript": -3.5,
    "Mojo": -3.7,
    "C++": -7.0,
    "Php": -8.2,
    "D": -10.0,
    "Rust": -13.1,
    "V": -14.1,
    "Odin": -36.6,
    "C3": -73.3,
    "C": -95.7,
    "Zig": -108.1
  }
}