import 'package:flame/components.dart';
import 'constants.dart';

class Level {
  final int id;
  final String title;
  final List<Vector2> path;
  final List<Map<String, dynamic>> waves;
  final int startingBits;

  Level({
    required this.id,
    required this.title,
    required this.path,
    required this.waves,
    required this.startingBits,
  });
}

// Helper to scale grid coordinates to world coordinates
Vector2 _grid(double x, double y) => Vector2(x, y) * gridSize + Vector2(16, 16);

final List<Level> gameLevels = [
  // --- WORLD 1: THE BASICS (1-5) ---
  Level(
    id: 1,
    title: "System Entry",
    startingBits: 400,
    path: [_grid(0, 6), _grid(11, 6)],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 10},
        ],
      },
      {
        "delay": 5,
        "bugs": [
          {"type": "glitch", "count": 12},
          {"type": "crash", "count": 3},
        ],
      },
    ],
  ),
  Level(
    id: 2,
    title: "Data Loop",
    startingBits: 450,
    path: [_grid(2, 4), _grid(9, 4), _grid(9, 14), _grid(2, 14), _grid(2, 19)],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 15},
          {"type": "crash", "count": 3},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "crash", "count": 8},
          {"type": "void", "count": 1},
        ],
      },
    ],
  ),
  Level(
    id: 3,
    title: "Spaghetti Code",
    startingBits: 500,
    path: [
      _grid(0, 2),
      _grid(11, 2),
      _grid(11, 6),
      _grid(1, 6),
      _grid(1, 10),
      _grid(11, 10),
      _grid(11, 14),
      _grid(0, 14),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 20},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "crash", "count": 15},
        ],
      },
    ],
  ),
  Level(
    id: 4,
    title: "Memory Leak",
    startingBits: 550,
    path: [
      _grid(0, 0),
      _grid(11, 0),
      _grid(11, 19),
      _grid(0, 19),
      _grid(0, 10),
      _grid(5, 10),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 25},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "crash", "count": 10},
          {"type": "void", "count": 2},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "glitch", "count": 30},
        ],
      },
    ],
  ),
  Level(
    id: 5,
    title: "Stack Overflow",
    startingBits: 600,
    path: [
      _grid(6, 0),
      _grid(6, 6),
      _grid(1, 6),
      _grid(1, 16),
      _grid(11, 16),
      _grid(11, 6),
      _grid(7, 6),
      _grid(7, 19),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 30},
          {"type": "crash", "count": 5},
        ],
      },
      {
        "delay": 12,
        "bugs": [
          {"type": "void", "count": 3},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "crash", "count": 10},
        ],
      },
    ],
  ),

  // --- WORLD 2: COMPLEX ROUTING (6-10) ---
  Level(
    id: 6,
    title: "Race Condition",
    startingBits: 650,
    path: [
      _grid(0, 2),
      _grid(3, 2),
      _grid(3, 6),
      _grid(6, 6),
      _grid(6, 10),
      _grid(9, 10),
      _grid(9, 14),
      _grid(3, 14),
      _grid(3, 19),
      _grid(11, 19),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 40},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "crash", "count": 20},
          {"type": "void", "count": 1},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "crash", "count": 15},
          {"type": "glitch", "count": 20},
        ],
      },
    ],
  ),
  Level(
    id: 7,
    title: "Deadlock",
    startingBits: 700,
    path: [
      _grid(0, 0),
      _grid(11, 0),
      _grid(11, 19),
      _grid(1, 19),
      _grid(1, 4),
      _grid(9, 4),
      _grid(9, 15),
      _grid(3, 15),
      _grid(3, 8),
      _grid(6, 8),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "crash", "count": 30},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "void", "count": 4},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "void", "count": 2},
          {"type": "glitch", "count": 30},
        ],
      },
    ],
  ),
  Level(
    id: 8,
    title: "The Kernel",
    startingBits: 750,
    path: [
      _grid(5, 0),
      _grid(5, 3),
      _grid(1, 3),
      _grid(1, 16),
      _grid(10, 16),
      _grid(10, 3),
      _grid(6, 3),
      _grid(6, 8),
    ],
    waves: [
      {
        "delay": 1,
        "bugs": [
          {"type": "glitch", "count": 50},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "crash", "count": 25},
        ],
      },
      {
        "delay": 12,
        "bugs": [
          {"type": "void", "count": 5},
        ],
      },
    ],
  ),
  Level(
    id: 9,
    title: "Buffer Overflow",
    startingBits: 800,
    path: [
      _grid(11, 1),
      _grid(1, 1),
      _grid(1, 5),
      _grid(11, 5),
      _grid(11, 9),
      _grid(1, 9),
      _grid(1, 13),
      _grid(11, 13),
      _grid(11, 17),
      _grid(6, 17),
      _grid(6, 19),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 60},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "crash", "count": 30},
          {"type": "void", "count": 2},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "glitch", "count": 50},
          {"type": "crash", "count": 10},
        ],
      },
    ],
  ),
  Level(
    id: 10,
    title: "Encryption",
    startingBits: 850,
    path: [
      _grid(2, 0),
      _grid(2, 8),
      _grid(5, 8),
      _grid(5, 2),
      _grid(8, 2),
      _grid(8, 12),
      _grid(4, 12),
      _grid(4, 18),
      _grid(9, 18),
      _grid(9, 19),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 50},
          {"type": "crash", "count": 20},
        ],
      },
      {
        "delay": 15,
        "bugs": [
          {"type": "void", "count": 10},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "void", "count": 5},
          {"type": "crash", "count": 20},
        ],
      },
    ],
  ),

  // --- WORLD 3: HARD MODE (11-15) ---
  Level(
    id: 11,
    title: "Legacy System",
    startingBits: 1000,
    path: [_grid(0, 6), _grid(11, 6)],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "crash", "count": 20},
          {"type": "void", "count": 5},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "glitch", "count": 50},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "glitch", "count": 60},
          {"type": "crash", "count": 10},
        ],
      },
    ],
  ),
  Level(
    id: 12,
    title: "Infinite Recursion",
    startingBits: 1100,
    path: [_grid(2, 4), _grid(9, 4), _grid(9, 14), _grid(2, 14), _grid(2, 19)],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 80},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "crash", "count": 30},
          {"type": "void", "count": 8},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "void", "count": 5},
          {"type": "crash", "count": 30},
        ],
      },
    ],
  ),
  Level(
    id: 13,
    title: "Null Pointer",
    startingBits: 1200,
    path: [
      _grid(0, 2),
      _grid(11, 2),
      _grid(11, 6),
      _grid(1, 6),
      _grid(1, 10),
      _grid(11, 10),
      _grid(11, 14),
      _grid(0, 14),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "void", "count": 10},
        ],
      },
      {
        "delay": 12,
        "bugs": [
          {"type": "crash", "count": 50},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "void", "count": 8},
          {"type": "glitch", "count": 40},
        ],
      },
    ],
  ),
  Level(
    id: 14,
    title: "Blue Screen",
    startingBits: 1300,
    path: [
      _grid(0, 0),
      _grid(11, 0),
      _grid(11, 19),
      _grid(0, 19),
      _grid(0, 10),
      _grid(5, 10),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 100},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "crash", "count": 40},
          {"type": "void", "count": 10},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "crash", "count": 30},
          {"type": "void", "count": 10},
        ],
      },
    ],
  ),
  Level(
    id: 15,
    title: "System Crash",
    startingBits: 1500,
    path: [
      _grid(6, 0),
      _grid(6, 6),
      _grid(1, 6),
      _grid(1, 16),
      _grid(11, 16),
      _grid(11, 6),
      _grid(7, 6),
      _grid(7, 19),
    ],
    waves: [
      {
        "delay": 1,
        "bugs": [
          {"type": "glitch", "count": 100},
          {"type": "crash", "count": 50},
          {"type": "void", "count": 10},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "crash", "count": 40},
          {"type": "void", "count": 15},
          {"type": "race_condition", "count": 20}, // Add some spice
        ],
      },
    ],
  ),

  // --- WORLD 4: ELITE HACKER (16-20) ---
  Level(
    id: 16,
    title: "Packet Loss",
    startingBits: 1600,
    // Dropping signal steps
    path: [
      _grid(0, 2),
      _grid(3, 2),
      _grid(3, 6),
      _grid(0, 6),
      _grid(0, 10),
      _grid(6, 10),
      _grid(6, 2),
      _grid(9, 2),
      _grid(9, 18),
      _grid(11, 18),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "void", "count": 5},
          {"type": "glitch", "count": 20},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "glitch", "count": 80},
          {"type": "crash", "count": 40},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "void", "count": 10},
          {"type": "glitch", "count": 60},
        ],
      },
    ],
  ),
  Level(
    id: 17,
    title: "Trojan Horse",
    startingBits: 1700,
    // The Box
    path: [
      _grid(5, 0),
      _grid(5, 4),
      _grid(1, 4),
      _grid(1, 16),
      _grid(10, 16),
      _grid(10, 4),
      _grid(6, 4),
      _grid(6, 19),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 20},
          {"type": "crash", "count": 20}, // Restored crash
          {"type": "trojan", "count": 5}, // Introduce Trojan
        ],
      },
      {
        "delay": 12,
        "bugs": [
          {"type": "crash", "count": 25},
          {"type": "void", "count": 8}, // Restored void
          {"type": "trojan", "count": 8},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "trojan", "count": 12}, // Trojan Army
          {"type": "crash", "count": 30}, // Restored crash
          {"type": "void", "count": 10},
        ],
      },
    ],
  ),
  Level(
    id: 18,
    title: "DDoS Attack",
    startingBits: 1800,
    // Full screen snake, maximum length
    path: [
      _grid(0, 0),
      _grid(11, 0),
      _grid(11, 2),
      _grid(0, 2),
      _grid(0, 4),
      _grid(11, 4),
      _grid(11, 6),
      _grid(0, 6),
      _grid(0, 8),
      _grid(11, 8),
      _grid(11, 19),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 200},
          {"type": "spyware", "count": 10}, // Sneak in during the chaos
        ],
      }, // Massive swarm
      {
        "delay": 5,
        "bugs": [
          {"type": "crash", "count": 100},
          {"type": "trojan", "count": 10}, // Heavy hitters
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "void", "count": 6},
          {"type": "crash", "count": 15},
          {"type": "spyware", "count": 20},
        ],
      },
    ],
  ),
  Level(
    id: 19,
    title: "Phishing Scam",
    startingBits: 1900,
    // The Hook
    path: [
      _grid(11, 0),
      _grid(11, 16),
      _grid(2, 16),
      _grid(2, 8),
      _grid(8, 8),
      _grid(8, 12),
      _grid(5, 12),
      _grid(5, 19),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "spyware", "count": 5}, // Intro Spyware
          {"type": "glitch", "count": 30},
          {"type": "void", "count": 8}, // Restored void
        ],
      },
      {
        "delay": 12,
        "bugs": [
          {"type": "spyware", "count": 10}, // More stealing!
          {"type": "crash", "count": 40},
          {"type": "glitch", "count": 50}, // Restored glitch
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "spyware", "count": 15},
          {"type": "trojan", "count": 5},
          {"type": "void", "count": 20},
          {"type": "glitch", "count": 40}, // Restored glitch
        ],
      },
    ],
  ),
  Level(
    id: 20,
    title: "404 Not Found",
    startingBits: 2000,
    // The Broken Path (Jagged)
    path: [
      _grid(0, 0),
      _grid(4, 4),
      _grid(8, 0),
      _grid(11, 3),
      _grid(7, 7),
      _grid(11, 11),
      _grid(0, 11),
      _grid(0, 19),
      _grid(11, 19),
    ],
    waves: [
      {
        "delay": 1,
        "bugs": [
          {"type": "void", "count": 15},
          {"type": "glitch", "count": 50},
          {"type": "crash", "count": 20},
          {"type": "spyware", "count": 15}, // Lost bits in the 404
        ],
      }, // Boss level intensity
      {
        "delay": 15,
        "bugs": [
          {"type": "glitch", "count": 200},
          {"type": "crash", "count": 100},
          {"type": "trojan", "count": 20}, // Trojan horse doesn't exist?
        ],
      },
      {
        "delay": 15,
        "bugs": [
          {"type": "void", "count": 25},
          {"type": "crash", "count": 50},
          {"type": "spyware", "count": 30},
          {"type": "trojan", "count": 10},
        ],
      },
    ],
  ),
  // --- WORLD 5: MAINFRAME BREACH (21-25) ---
  Level(
    id: 21,
    title: "Root Access",
    startingBits: 2200,
    path: [
      _grid(0, 0),
      _grid(5, 0),
      _grid(5, 5),
      _grid(0, 5),
      _grid(0, 10),
      _grid(5, 10),
      _grid(5, 15),
      _grid(0, 15),
      _grid(0, 19),
      _grid(11, 19),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "glitch", "count": 50},
          {"type": "race_condition", "count": 30}, // Restored race_condition
          {"type": "spyware", "count": 20}, // Massive theft attempt
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "void", "count": 10},
          {"type": "trojan", "count": 10},
          {"type": "kernel_panic", "count": 2},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "glitch", "count": 80},
          {"type": "crash", "count": 30},
          {"type": "spyware", "count": 30},
        ],
      },
    ],
  ),
  Level(
    id: 22,
    title: "Zero Day",
    startingBits: 2400,
    path: [_grid(11, 0), _grid(11, 19), _grid(0, 19), _grid(0, 0), _grid(5, 5)],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "crash", "count": 100},
          {"type": "kernel_panic", "count": 2},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "race_condition", "count": 100},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "void", "count": 20},
          {"type": "kernel_panic", "count": 3},
        ],
      },
    ],
  ),
  Level(
    id: 23,
    title: "Brute Force",
    startingBits: 2600,
    path: [
      _grid(0, 10),
      _grid(11, 10),
      _grid(11, 5),
      _grid(0, 5),
      _grid(0, 15),
      _grid(11, 15),
    ],
    waves: [
      {
        "delay": 1,
        "bugs": [
          {"type": "race_condition", "count": 300},
        ],
      },
      {
        "delay": 5,
        "bugs": [
          {"type": "glitch", "count": 200},
          {"type": "void", "count": 20},
        ],
      },
      {
        "delay": 8,
        "bugs": [
          {"type": "kernel_panic", "count": 10},
          {"type": "crash", "count": 50},
        ],
      },
    ],
  ),
  Level(
    id: 24,
    title: "Decryption",
    startingBits: 2800,
    path: [
      _grid(2, 0),
      _grid(2, 19),
      _grid(5, 19),
      _grid(5, 0),
      _grid(8, 0),
      _grid(8, 19),
      _grid(11, 19),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "kernel_panic", "count": 10},
          {"type": "glitch", "count": 100},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "void", "count": 30},
          {"type": "crash", "count": 100},
        ],
      },
      {
        "delay": 10,
        "bugs": [
          {"type": "race_condition", "count": 200},
          {"type": "kernel_panic", "count": 5},
        ],
      },
    ],
  ),
  Level(
    id: 25,
    title: "System Shutdown",
    startingBits: 3000,
    path: [
      _grid(6, 0),
      _grid(0, 6),
      _grid(6, 12),
      _grid(11, 6),
      _grid(6, 0),
      _grid(6, 19),
    ],
    waves: [
      {
        "delay": 2,
        "bugs": [
          {"type": "kernel_panic", "count": 10},
          {"type": "void", "count": 25},
          {"type": "race_condition", "count": 100},
        ],
      },
      {
        "delay": 15,
        "bugs": [
          {"type": "kernel_panic", "count": 10},
          {"type": "void", "count": 25},
          {"type": "race_condition", "count": 100},
        ],
      },
      {
        "delay": 15,
        "bugs": [
          {"type": "kernel_panic", "count": 20},
          {"type": "race_condition", "count": 300},
        ],
      },
    ],
  ),
];
