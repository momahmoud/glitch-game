import 'dart:ui';

const double gridSize = 32.0;
const Color pathColor = Color(0xFF1E1E2E);
const Map<String, int> towerCosts = {
  'if': 100,
  'for': 200,
  'boolean': 150,
  'recursion': 300,
  'broadcast': 250,
  'sudo': 500,
};

const int maxTowerLevel = 3;
const double upgradeCostMultiplier = 0.8; // Cost = Base * 0.8
