{
  "desc": "    LangArena summary json\n\n    lang: language\n    group: \"prod\" - main table; \"hack\" - excluded from the main table because it is slow or uses hack/unsafe flags\n    memory: averaged peak RSS in MB for the run\n    runtime: total benchmark run time in seconds, aggregated over all benchmarks (excludes warmup)\n    performance_points: normalized summary performance in points from 0 to 100 (tagged points: 0 - worst, 50 - average, 90 - avg of the group of fast langs, 100 - perfect)\n    compile: [cold-walltime, cold-usertime, cold-memory, inc-walltime, inc-usertime, inc-memory]\n      (cold/inc - fresh compile without cache vs. compile after a 1-file change\n       walltime: compile waiting time in seconds\n       usertime: compile work time in seconds\n       memory: peak RSS of the compiler in MB\n       empty array [] means no separate compile step: interpreter / JIT-only / no build phase)\n\n    expressiveness: language expressiveness in percent, higher is better\n      (interpreted as: how much more expressive a language is compared to an average language; negative = less expressive than average)\n",
  "date": "2026-12-26",
  "runs": {
    "C/Clang": {
      "lang": "C",
      "group": "prod",
      "runtime": 55.72,
      "memory": 23.35,
      "performance_points": 88.1,
      "compile": [2.68,5.09,152.6,0.04,0.02,96.37]
    },
    "C/Gcc": {
      "lang": "C",
      "group": "prod",
      "runtime": 56.4,
      "memory": 23.4,
      "performance_points": 87.11,
      "compile": [8.34,14.2,305.9,0.07,0.05,37.15]
    },
    "C/Clang/Fast": {
      "lang": "C",
      "group": "hack",
      "runtime": 59.86,
      "memory": 23.48,
      "performance_points": 86.68,
      "compile": [2.88,5.51,155.9,0.04,0.03,96.84]
    },
    "C/Gcc/Fast": {
      "lang": "C",
      "group": "hack",
      "runtime": 55.0,
      "memory": 23.48,
      "performance_points": 87.43,
      "compile": [9.28,17.33,323.6,0.07,0.05,37.25]
    },
    "C/Clang/Unsafe": {
      "lang": "C",
      "group": "hack",
      "runtime": 48.02,
      "memory": 23.35,
      "performance_points": 88.67,
      "compile": [2.88,5.54,155.7,0.04,0.02,96.68]
    },
    "C/Gcc/Unsafe": {
      "lang": "C",
      "group": "hack",
      "runtime": 49.23,
      "memory": 23.48,
      "performance_points": 88.24,
      "compile": [9.16,16.32,324.6,0.07,0.04,38.79]
    },
    "C/mycc/LLVM/Default": {
      "lang": "C",
      "group": "hack",
      "runtime": 63.06,
      "memory": 23.25,
      "performance_points": 83.97,
      "compile": [2.7,5.32,152.6,0.06,0.03,75.98]
    },
    "C/mycc/QBE/Default": {
      "lang": "C",
      "group": "hack",
      "runtime": 76.61,
      "memory": 23.41,
      "performance_points": 76.86,
      "compile": [2.66,3.99,152.5,0.06,0.04,75.5]
    },
    "C/mycc/C-Clang": {
      "lang": "C",
      "group": "hack",
      "runtime": 59.87,
      "memory": 23.34,
      "performance_points": 85.78,
      "compile": [2.74,5.0,153.0,0.07,0.03,91.37]
    },
    "C/mycc/LLVM/Final": {
      "lang": "C",
      "group": "hack",
      "runtime": 56.48,
      "memory": 23.37,
      "performance_points": 87.5,
      "compile": [2.69,5.31,153.0,0.06,0.03,78.19]
    },
    "C/mycc/C-Clang/Final": {
      "lang": "C",
      "group": "hack",
      "runtime": 55.73,
      "memory": 23.38,
      "performance_points": 87.66,
      "compile": [2.69,5.37,152.9,0.07,0.04,91.41]
    },
    "C/mycc/GM": {
      "lang": "C",
      "group": "hack",
      "runtime": 59.86,
      "memory": 23.37,
      "performance_points": 85.34,
      "compile": [2.66,3.96,152.8,0.06,0.03,75.29]
    },
    "C/mycc/GM/Final": {
      "lang": "C",
      "group": "hack",
      "runtime": 55.8,
      "memory": 23.4,
      "performance_points": 87.62,
      "compile": [2.63,4.11,153.2,0.06,0.03,75.31]
    },
    "C/cproc/QBE": {
      "lang": "C",
      "group": "hack",
      "runtime": 87.13,
      "memory": 23.48,
      "performance_points": 74.68,
      "compile": [7.15,9.51,303.6,0.04,0.02,15.75]
    },
    "C/Clang/PGO": {
      "lang": "C",
      "group": "hack",
      "runtime": 57.86,
      "memory": 23.33,
      "performance_points": 86.44,
      "compile": [2.63,4.72,151.5,0.25,1.64,107.9]
    },
    "C/Gcc/PGO": {
      "lang": "C",
      "group": "hack",
      "runtime": 56.42,
      "memory": 23.36,
      "performance_points": 87.25,
      "compile": [8.92,14.89,323.6,0.66,4.37,69.86]
    },
    "C++/Clang++": {
      "lang": "C++",
      "group": "prod",
      "runtime": 59.28,
      "memory": 30.8,
      "performance_points": 88.21,
      "compile": [6.21,19.26,237.3,0.2,0.16,121.8]
    },
    "C++/G++": {
      "lang": "C++",
      "group": "prod",
      "runtime": 60.24,
      "memory": 30.95,
      "performance_points": 87.97,
      "compile": [18.8,44.67,442.8,0.32,0.27,95.14]
    },
    "C++/Clang++/Fast": {
      "lang": "C++",
      "group": "hack",
      "runtime": 61.88,
      "memory": 30.8,
      "performance_points": 88.93,
      "compile": [4.17,18.49,237.0,0.21,0.16,123.0]
    },
    "C++/G++/Fast": {
      "lang": "C++",
      "group": "hack",
      "runtime": 58.23,
      "memory": 30.85,
      "performance_points": 88.18,
      "compile": [13.03,45.12,445.3,0.32,0.27,96.79]
    },
    "C++/Clang++/Unsafe": {
      "lang": "C++",
      "group": "hack",
      "runtime": 50.0,
      "memory": 30.71,
      "performance_points": 90.88,
      "compile": [4.23,18.91,237.2,0.21,0.16,123.1]
    },
    "C++/G++/Unsafe": {
      "lang": "C++",
      "group": "hack",
      "runtime": 52.67,
      "memory": 30.86,
      "performance_points": 89.34,
      "compile": [12.61,42.08,439.9,0.31,0.26,96.84]
    },
    "C++/Clang++/PGO": {
      "lang": "C++",
      "group": "hack",
      "runtime": 61.98,
      "memory": 30.69,
      "performance_points": 86.89,
      "compile": [5.89,18.35,239.1,1.71,12.53,239.0]
    },
    "C++/G++/PGO": {
      "lang": "C++",
      "group": "hack",
      "runtime": 59.91,
      "memory": 31.02,
      "performance_points": 88.18,
      "compile": [20.98,48.31,436.4,3.54,24.19,345.4]
    },
    "C++/CppGM": {
      "lang": "C++",
      "group": "hack",
      "runtime": 60.14,
      "memory": 30.86,
      "performance_points": 88.0,
      "compile": [6.03,12.45,223.2,0.13,0.1,68.88]
    },
    "C++/CppGM/Fast": {
      "lang": "C++",
      "group": "hack",
      "runtime": 56.97,
      "memory": 30.82,
      "performance_points": 90.39,
      "compile": [4.05,10.71,200.4,0.13,0.1,69.12]
    },
    "Goose/Clang": {
      "lang": "Goose",
      "group": "prod",
      "runtime": 39.15,
      "memory": 26.63,
      "performance_points": 95.85,
      "compile": [4.21,4.09,181.1,4.21,4.09,180.8]
    },
    "Goose/Clang/Fast": {
      "lang": "Goose",
      "group": "hack",
      "runtime": 38.67,
      "memory": 26.56,
      "performance_points": 95.96,
      "compile": [4.43,4.3,181.4,4.29,4.17,181.3]
    },
    "Goose/GCC": {
      "lang": "Goose",
      "group": "hack",
      "runtime": 45.49,
      "memory": 26.81,
      "performance_points": 91.99,
      "compile": [7.54,7.31,336.2,7.38,7.2,337.5]
    },
    "Goose/GCC/Fast": {
      "lang": "Goose",
      "group": "hack",
      "runtime": 43.11,
      "memory": 26.66,
      "performance_points": 93.31,
      "compile": [8.85,8.66,341.8,8.85,8.66,341.7]
    },
    "Goose/Go": {
      "lang": "Goose",
      "group": "hack",
      "runtime": 68.3,
      "memory": 32.55,
      "performance_points": 84.3,
      "compile": [3.82,13.28,334.3,1.58,4.43,344.5]
    },
    "Rust": {
      "lang": "Rust",
      "group": "prod",
      "runtime": 54.73,
      "memory": 29.54,
      "performance_points": 90.46,
      "compile": [6.87,52.11,582.6,1.13,6.1,381.5]
    },
    "Rust/WMO": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 54.18,
      "memory": 29.39,
      "performance_points": 90.54,
      "compile": [11.14,35.66,503.4,3.7,3.62,286.9]
    },
    "Rust/WMO/Unchecked": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 54.34,
      "memory": 29.21,
      "performance_points": 90.56,
      "compile": [11.16,35.87,504.3,3.69,3.61,285.1]
    },
    "Rust/MaxPerf/Unsafe": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 53.89,
      "memory": 29.3,
      "performance_points": 90.5,
      "compile": [16.89,35.73,493.9,10.83,10.66,365.5]
    },
    "Rust/WASM/Node": {
      "lang": "Rust",
      "group": "prod",
      "runtime": 71.89,
      "memory": 83.23,
      "performance_points": 85.87,
      "compile": [5.98,38.35,448.6,2.99,16.59,363.7]
    },
    "Rust/WASM/Wasmtime": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 94.99,
      "memory": 147.6,
      "performance_points": 80.47,
      "compile": [2.99,16.61,371.0,2.99,16.56,359.0]
    },
    "Rust/WASM/Wasmer": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 98.48,
      "memory": 192.8,
      "performance_points": 78.98,
      "compile": [3.0,16.52,369.5,3.0,16.49,362.0]
    },
    "Rust/WASM/WasmEdge": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 69.13,
      "memory": 79.64,
      "performance_points": 86.39,
      "compile": [26.37,39.7,364.4,26.43,39.73,370.5]
    },
    "Rust/PGO": {
      "lang": "Rust",
      "group": "hack",
      "runtime": 52.97,
      "memory": 29.62,
      "performance_points": 91.13,
      "compile": [7.17,54.67,592.9,7.01,54.71,576.8]
    },
    "Zig": {
      "lang": "Zig",
      "group": "prod",
      "runtime": 64.55,
      "memory": 31.27,
      "performance_points": 81.24,
      "compile": [25.69,24.92,666.0,19.54,18.53,585.5]
    },
    "Zig/Unchecked": {
      "lang": "Zig",
      "group": "hack",
      "runtime": 51.35,
      "memory": 26.98,
      "performance_points": 89.81,
      "compile": [19.15,18.2,576.6,19.14,18.19,577.5]
    },
    "Crystal": {
      "lang": "Crystal",
      "group": "prod",
      "runtime": 79.38,
      "memory": 67.73,
      "performance_points": 75.77,
      "compile": [22.77,21.71,592.5,22.66,21.54,592.6]
    },
    "Crystal/GCRY": {
      "lang": "Crystal",
      "group": "hack",
      "runtime": 77.27,
      "memory": 74.34,
      "performance_points": 78.7,
      "compile": [53.51,51.42,784.0,53.73,51.75,780.9]
    },
    "Crystal/O3": {
      "lang": "Crystal",
      "group": "hack",
      "runtime": 264.1,
      "memory": 66.64,
      "performance_points": 46.78,
      "compile": [12.49,40.55,905.6,3.72,3.82,564.3]
    },
    "Mojo": {
      "lang": "Mojo",
      "group": "prod",
      "runtime": 64.05,
      "memory": 56.78,
      "performance_points": 86.86,
      "compile": [32.92,81.34,1487,44.85,80.93,1456]
    },
    "D/DMD": {
      "lang": "D",
      "group": "hack",
      "runtime": 117.5,
      "memory": 69.91,
      "performance_points": 59.84,
      "compile": [21.82,18.99,2839,9.72,8.79,1342]
    },
    "D/DMD/Perf": {
      "lang": "D",
      "group": "hack",
      "runtime": 115.2,
      "memory": 69.7,
      "performance_points": 60.68,
      "compile": [8.88,7.9,1343,8.89,8.02,1343]
    },
    "D/LDC": {
      "lang": "D",
      "group": "prod",
      "runtime": 75.94,
      "memory": 66.22,
      "performance_points": 81.11,
      "compile": [37.26,35.49,2619,13.04,12.32,1625]
    },
    "D/LDC/Perf": {
      "lang": "D",
      "group": "hack",
      "runtime": 76.29,
      "memory": 66.65,
      "performance_points": 80.57,
      "compile": [13.33,12.57,1603,13.15,12.45,1605]
    },
    "D/LDC/MaxPerf": {
      "lang": "D",
      "group": "hack",
      "runtime": 76.71,
      "memory": 66.48,
      "performance_points": 80.01,
      "compile": [13.16,12.47,1605,12.81,12.15,1616]
    },
    "Gossamer": {
      "lang": "Gossamer",
      "group": "prod",
      "runtime": 52.88,
      "memory": 29.68,
      "performance_points": 90.6,
      "compile": [1.66,6.19,169.6,1.65,6.21,163.2]
    },
    "V/GCC": {
      "lang": "V",
      "group": "hack",
      "runtime": 95.11,
      "memory": 143.9,
      "performance_points": 73.08,
      "compile": [13.87,13.75,322.4,13.66,13.69,328.3]
    },
    "V/GCC/Perf": {
      "lang": "V",
      "group": "hack",
      "runtime": 94.81,
      "memory": 142.2,
      "performance_points": 72.58,
      "compile": [12.92,12.89,324.0,12.81,12.8,327.3]
    },
    "V/Clang": {
      "lang": "V",
      "group": "prod",
      "runtime": 94.58,
      "memory": 136.7,
      "performance_points": 71.39,
      "compile": [7.46,7.4,325.3,7.39,7.47,312.7]
    },
    "V/Clang/Perf": {
      "lang": "V",
      "group": "hack",
      "runtime": 98.24,
      "memory": 135.4,
      "performance_points": 70.63,
      "compile": [7.63,7.7,324.1,7.59,7.66,325.8]
    },
    "Go": {
      "lang": "Go",
      "group": "prod",
      "runtime": 83.92,
      "memory": 67.62,
      "performance_points": 76.82,
      "compile": [0.87,2.54,138.5,0.32,0.88,116.6]
    },
    "C#/JIT": {
      "lang": "C#",
      "group": "prod",
      "runtime": 79.22,
      "memory": 107.9,
      "performance_points": 79.6,
      "compile": [2.42,0.94,151.4,2.27,0.81,152.1]
    },
    "C#/AOT": {
      "lang": "C#",
      "group": "hack",
      "runtime": 94.81,
      "memory": 83.07,
      "performance_points": 71.98,
      "compile": [42.41,1.14,154.8,6.18,1.12,152.0]
    },
    "C#/SC-JIT": {
      "lang": "C#",
      "group": "hack",
      "runtime": 77.0,
      "memory": 98.65,
      "performance_points": 80.74,
      "compile": [9.29,0.95,152.6,8.45,1.02,153.0]
    },
    "C#/SC-AOT": {
      "lang": "C#",
      "group": "hack",
      "runtime": 94.64,
      "memory": 82.78,
      "performance_points": 71.8,
      "compile": [6.94,1.03,154.2,6.08,0.97,153.5]
    },
    "C#/R2R": {
      "lang": "C#",
      "group": "hack",
      "runtime": 96.46,
      "memory": 100.6,
      "performance_points": 70.53,
      "compile": [17.72,1.1,153.3,11.53,1.17,153.0]
    },
    "C#/AOT-EXTREME": {
      "lang": "C#",
      "group": "hack",
      "runtime": 95.11,
      "memory": 83.39,
      "performance_points": 71.81,
      "compile": [6.71,1.06,153.9,6.12,1.15,153.6]
    },
    "F#/JIT": {
      "lang": "F#",
      "group": "prod",
      "runtime": 88.03,
      "memory": 121.9,
      "performance_points": 75.02,
      "compile": [4.57,1.03,152.7,4.38,0.92,153.7]
    },
    "Nim/GCC": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 102.9,
      "memory": 49.8,
      "performance_points": 75.81,
      "compile": [3.73,20.69,137.2,1.81,1.73,136.9]
    },
    "Nim/GCC/Danger": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 88.95,
      "memory": 49.69,
      "performance_points": 82.27,
      "compile": [3.5,17.28,134.4,1.75,1.66,133.8]
    },
    "Nim/GCC/Max": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 88.88,
      "memory": 49.71,
      "performance_points": 82.35,
      "compile": [3.52,17.97,135.2,1.75,1.66,134.2]
    },
    "Nim/GCC/ARC": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 101.9,
      "memory": 38.17,
      "performance_points": 77.6,
      "compile": [3.57,20.65,134.0,1.79,1.7,134.4]
    },
    "Nim/Clang": {
      "lang": "Nim",
      "group": "prod",
      "runtime": 108.0,
      "memory": 49.55,
      "performance_points": 74.8,
      "compile": [2.4,8.35,137.6,1.64,1.56,138.3]
    },
    "Nim/Clang/Danger": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 91.92,
      "memory": 49.51,
      "performance_points": 82.06,
      "compile": [2.26,7.0,133.4,1.59,1.51,134.3]
    },
    "Nim/Clang/Max": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 92.26,
      "memory": 49.51,
      "performance_points": 81.93,
      "compile": [2.26,7.71,134.3,1.59,1.51,134.8]
    },
    "Nim/Clang/ARC": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 103.4,
      "memory": 37.99,
      "performance_points": 79.29,
      "compile": [2.33,8.26,134.0,1.62,1.53,133.5]
    },
    "Nim++/GCC": {
      "lang": "Nim++",
      "group": "hack",
      "runtime": 139.3,
      "memory": 51.64,
      "performance_points": 69.78,
      "compile": [4.13,27.91,138.0,1.89,1.79,137.9]
    },
    "Nim++/GCC/Danger": {
      "lang": "Nim++",
      "group": "hack",
      "runtime": 90.17,
      "memory": 51.71,
      "performance_points": 81.38,
      "compile": [3.74,22.89,134.1,1.81,1.7,134.6]
    },
    "Nim++/Clang": {
      "lang": "Nim++",
      "group": "hack",
      "runtime": 155.7,
      "memory": 51.5,
      "performance_points": 67.71,
      "compile": [2.46,10.79,137.3,1.67,1.59,137.5]
    },
    "Nim++/Clang/Danger": {
      "lang": "Nim++",
      "group": "hack",
      "runtime": 87.91,
      "memory": 51.67,
      "performance_points": 83.39,
      "compile": [2.37,9.36,134.0,1.61,1.53,134.8]
    },
    "Nim/NLVM": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 93.94,
      "memory": 49.63,
      "performance_points": 81.84,
      "compile": [10.75,10.51,280.6,10.91,10.7,282.0]
    },
    "Nim/NLVM/Danger": {
      "lang": "Nim",
      "group": "hack",
      "runtime": 86.3,
      "memory": 49.64,
      "performance_points": 85.18,
      "compile": [10.01,9.78,272.2,10.05,9.8,274.0]
    },
    "Julia/Default": {
      "lang": "Julia",
      "group": "prod",
      "runtime": 87.59,
      "memory": 469.5,
      "performance_points": 72.77,
      "compile": []
    },
    "Julia/Max": {
      "lang": "Julia",
      "group": "hack",
      "runtime": 119.9,
      "memory": 476.2,
      "performance_points": 72.42,
      "compile": []
    },
    "Swift": {
      "lang": "Swift",
      "group": "prod",
      "runtime": 212.0,
      "memory": 64.99,
      "performance_points": 57.7,
      "compile": [25.89,65.35,588.9,11.93,11.72,351.0]
    },
    "Swift/Unchecked": {
      "lang": "Swift",
      "group": "hack",
      "runtime": 185.3,
      "memory": 64.98,
      "performance_points": 62.0,
      "compile": [24.67,59.2,568.7,11.54,11.36,342.5]
    },
    "Odin/Default": {
      "lang": "Odin",
      "group": "prod",
      "runtime": 64.57,
      "memory": 42.39,
      "performance_points": 85.37,
      "compile": [10.39,10.29,475.3,10.41,10.31,469.0]
    },
    "Odin/Opt": {
      "lang": "Odin",
      "group": "hack",
      "runtime": 63.87,
      "memory": 42.32,
      "performance_points": 84.38,
      "compile": [10.4,9.97,463.8,10.24,9.75,461.8]
    },
    "Odin/MaxPerf": {
      "lang": "Odin",
      "group": "hack",
      "runtime": 63.59,
      "memory": 42.36,
      "performance_points": 83.64,
      "compile": [9.92,9.85,489.5,9.94,9.86,470.2]
    },
    "C3": {
      "lang": "C3",
      "group": "prod",
      "runtime": 70.49,
      "memory": 29.78,
      "performance_points": 78.84,
      "compile": [0.9,5.77,348.8,0.9,5.63,340.9]
    },
    "C3/SingleModule": {
      "lang": "C3",
      "group": "hack",
      "runtime": 68.65,
      "memory": 29.9,
      "performance_points": 81.09,
      "compile": [4.51,4.46,235.0,4.54,4.45,232.5]
    },
    "C3/Fast": {
      "lang": "C3",
      "group": "hack",
      "runtime": 62.74,
      "memory": 29.76,
      "performance_points": 84.93,
      "compile": [3.85,3.79,226.4,3.87,3.81,223.3]
    },
    "C3/Fast/SingleModule": {
      "lang": "C3",
      "group": "hack",
      "runtime": 62.61,
      "memory": 29.56,
      "performance_points": 84.93,
      "compile": [4.06,3.99,224.9,4.11,4.05,226.0]
    },
    "C3/Unsafe": {
      "lang": "C3",
      "group": "hack",
      "runtime": 56.54,
      "memory": 29.64,
      "performance_points": 85.78,
      "compile": [4.2,4.13,224.4,4.2,4.14,224.4]
    },
    "Java/OpenJDK": {
      "lang": "Java",
      "group": "prod",
      "runtime": 83.01,
      "memory": 337.5,
      "performance_points": 80.3,
      "compile": [3.53,19.19,506.5,3.39,19.04,591.5]
    },
    "Java/OpenJDK/EA": {
      "lang": "Java",
      "group": "hack",
      "runtime": 81.24,
      "memory": 329.1,
      "performance_points": 81.2,
      "compile": [3.54,20.15,522.4,3.49,20.5,512.7]
    },
    "Java/OpenJDK/Serial": {
      "lang": "Java",
      "group": "hack",
      "runtime": 84.0,
      "memory": 166.8,
      "performance_points": 81.15,
      "compile": [3.36,18.85,540.7,3.37,18.92,572.7]
    },
    "Java/OpenJDK/Opt": {
      "lang": "Java",
      "group": "hack",
      "runtime": 84.05,
      "memory": 253.0,
      "performance_points": 80.89,
      "compile": [3.33,18.97,586.8,3.37,18.4,575.9]
    },
    "Java/GraalVM/JIT": {
      "lang": "Java",
      "group": "prod",
      "runtime": 77.19,
      "memory": 410.2,
      "performance_points": 81.08,
      "compile": [3.84,23.48,577.6,3.64,23.2,575.9]
    },
    "Java/GraalVM/Serial": {
      "lang": "Java",
      "group": "hack",
      "runtime": 74.84,
      "memory": 322.9,
      "performance_points": 81.77,
      "compile": [3.68,23.17,572.0,3.67,23.37,591.9]
    },
    "Kotlin/JVM/Default": {
      "lang": "Kotlin",
      "group": "prod",
      "runtime": 82.22,
      "memory": 324.9,
      "performance_points": 80.64,
      "compile": [66.96,1.52,180.1,21.38,1.35,142.8]
    },
    "Kotlin/JVM/Opt": {
      "lang": "Kotlin",
      "group": "hack",
      "runtime": 81.16,
      "memory": 2164,
      "performance_points": 81.01,
      "compile": [17.48,63.55,1331,17.57,63.36,1249]
    },
    "Kotlin/JVM/Max": {
      "lang": "Kotlin",
      "group": "hack",
      "runtime": 82.96,
      "memory": 4524,
      "performance_points": 80.88,
      "compile": [17.46,63.69,1327,17.62,64.31,1282]
    },
    "Kotlin/GraalVM/JIT": {
      "lang": "Kotlin",
      "group": "hack",
      "runtime": 76.02,
      "memory": 414.3,
      "performance_points": 81.63,
      "compile": [27.28,2.05,360.4,21.39,2.16,364.4]
    },
    "Scala/JVM/Default": {
      "lang": "Scala",
      "group": "prod",
      "runtime": 90.97,
      "memory": 393.2,
      "performance_points": 74.82,
      "compile": [15.72,70.22,1262,10.3,32.1,939.5]
    },
    "Scala/JVM/Opt": {
      "lang": "Scala",
      "group": "hack",
      "runtime": 91.18,
      "memory": 2172,
      "performance_points": 74.27,
      "compile": [10.27,32.48,951.7,10.28,32.04,953.7]
    },
    "Scala/JVM/Max": {
      "lang": "Scala",
      "group": "hack",
      "runtime": 91.69,
      "memory": 4603,
      "performance_points": 75.1,
      "compile": [10.29,32.6,944.0,10.24,31.63,962.4]
    },
    "Scala/GraalVM/JIT": {
      "lang": "Scala",
      "group": "hack",
      "runtime": 81.78,
      "memory": 443.2,
      "performance_points": 77.65,
      "compile": [17.3,83.04,1228,11.16,41.46,1151]
    },
    "Dart/AOT": {
      "lang": "Dart",
      "group": "hack",
      "runtime": 194.7,
      "memory": 109.7,
      "performance_points": 48.96,
      "compile": [1.71,1.86,138.7,1.72,1.82,138.1]
    },
    "Dart/JIT": {
      "lang": "Dart",
      "group": "prod",
      "runtime": 177.6,
      "memory": 347.9,
      "performance_points": 50.69,
      "compile": []
    },
    "TypeScript/Node/Default": {
      "lang": "Typescript",
      "group": "prod",
      "runtime": 140.4,
      "memory": 256.0,
      "performance_points": 57.63,
      "compile": [1.52,1.78,224.3,1.45,1.74,225.1]
    },
    "TypeScript/Bun/JIT": {
      "lang": "Typescript",
      "group": "prod",
      "runtime": 117.1,
      "memory": 219.4,
      "performance_points": 64.04,
      "compile": []
    },
    "TypeScript/Bun/Compiled": {
      "lang": "Typescript",
      "group": "hack",
      "runtime": 117.1,
      "memory": 215.3,
      "performance_points": 63.98,
      "compile": [0.0,0.0,17.65,0.0,0.0,17.65]
    },
    "TypeScript/Deno/Default": {
      "lang": "Typescript",
      "group": "hack",
      "runtime": 139.6,
      "memory": 244.3,
      "performance_points": 59.31,
      "compile": []
    },
    "Python/PYPY": {
      "lang": "Python",
      "group": "prod",
      "runtime": 300.9,
      "memory": 215.5,
      "performance_points": 43.34,
      "compile": []
    },
    "Ruby/CRuby4/YJIT": {
      "lang": "Ruby",
      "group": "hack",
      "runtime": 2560,
      "memory": 122.1,
      "performance_points": 13.48,
      "compile": []
    },
    "Ruby/Truffle/JVM": {
      "lang": "Ruby",
      "group": "hack",
      "runtime": 349.2,
      "memory": 1456,
      "performance_points": 49.88,
      "compile": []
    },
    "Ruby/Spinel/Clang": {
      "lang": "Ruby",
      "group": "prod",
      "runtime": 423.6,
      "memory": 294.7,
      "performance_points": 42.82,
      "compile": [15.49,15.14,262.5,15.39,15.1,263.4]
    },
    "PHP": {
      "lang": "Php",
      "group": "hack",
      "runtime": 506.2,
      "memory": 131.5,
      "performance_points": 39.58,
      "compile": []
    },
    "JS/Node/Default": {
      "lang": "Js",
      "group": "hack",
      "runtime": 137.0,
      "memory": 259.2,
      "performance_points": 57.8,
      "compile": []
    },
    "JS/Bun/JIT": {
      "lang": "Js",
      "group": "hack",
      "runtime": 118.2,
      "memory": 223.6,
      "performance_points": 64.64,
      "compile": []
    },
    "JS/Deno/Default": {
      "lang": "Js",
      "group": "hack",
      "runtime": 123.8,
      "memory": 248.6,
      "performance_points": 60.63,
      "compile": []
    }
  },
  "expressiveness": {
    "Gossamer": 40.1,
    "Crystal": 37.0,
    "Ruby": 34.5,
    "Scala": 28.9,
    "Kotlin": 25.9,
    "Goose": 25.8,
    "Nim": 24.4,
    "Python": 22.3,
    "F#": 19.6,
    "Go": 13.7,
    "Dart": 12.6,
    "Swift": 12.4,
    "C#": 9.7,
    "Julia": 7.7,
    "Javascript": 5.0,
    "Java": 2.9,
    "Typescript": -4.0,
    "Mojo": -4.2,
    "C++": -7.6,
    "Php": -8.8,
    "D": -10.6,
    "Rust": -13.8,
    "V": -14.8,
    "Odin": -37.4,
    "C3": -74.3,
    "C": -96.8,
    "Zig": -109.2
  }
}