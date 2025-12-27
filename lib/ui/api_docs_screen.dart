import 'package:flutter/material.dart';
import 'package:glitch_garden/ui/widgets/ui_glitch_text.dart';

class ApiDocsScreen extends StatefulWidget {
  const ApiDocsScreen({super.key});

  @override
  State<ApiDocsScreen> createState() => _ApiDocsScreenState();
}

class _ApiDocsScreenState extends State<ApiDocsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const UIGlitchText(
          text: 'GAME GUIDE',
          style: TextStyle(
            color: Color(0xFF00F0FF),
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.cyanAccent),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF00F0FF),
          labelColor: const Color(0xFF00F0FF),
          unselectedLabelColor: Colors.grey,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
          tabs: const [
            Tab(text: 'ENEMIES'),
            Tab(text: 'WEAPONS'),
            Tab(text: 'POWERS'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildBugsTab(), _buildTowersTab(), _buildPowersTab()],
      ),
    );
  }

  Widget _buildBugsTab() {
    final bugs = [
      {
        'name': 'Green Glitch', // Syntax Error
        'type': 'glitch',
        'desc': 'Basic glitch in the system. Weak but numerous.',
        'stats': 'HP: Low | Speed: Medium',
        'weakness': 'None',
        'image': 'assets/images/syntax_bug.png',
      },
      {
        'name': 'Red Tank', // Logic Crash
        'type': 'crash',
        'desc': 'A heavy logic error. Slow but extremely durable.',
        'stats': 'HP: High | Speed: Slow',
        'weakness': 'Constant Damage',
        'image': 'assets/images/logic_bug.png',
      },
      {
        'name': 'Ghost Bug', // Null Pointer
        'type': 'void',
        'desc': 'A ghostly reference. Fast and hard to hit.',
        'stats': 'HP: Low | Speed: High | Dodge Chance',
        'weakness': 'Splash Damage',
        'image': 'assets/images/ghost_bug_sprite.png',
      },
      {
        'name': 'Speedster', // Race Condition
        'type': 'race_condition',
        'desc': 'Execution order issue. Extremely fast and erratic.',
        'stats': 'HP: Very Low | Speed: Very High',
        'weakness': 'Rapid Fire',
        'image': 'assets/images/race_condition.png',
      },
      {
        'name': 'Mega Boss', // Kernel Panic
        'type': 'kernel_panic',
        'desc': 'Critical system failure. A massive boss unit.',
        'stats': 'HP: Extreme | Speed: Slow',
        'weakness': 'Heavy Ordinance',
        'image': 'assets/images/kernel_panic.png',
      },
      {
        'name': 'Trojan Horse',
        'type': 'trojan',
        'desc': 'Malicious payload container. Spawns bugs on death.',
        'stats': 'HP: High | Speed: Medium',
        'weakness': 'Focus Fire',
        'image': 'assets/images/trojan.png',
      },
      {
        'name': 'Bit Thief', // Spyware
        'type': 'spyware',
        'desc': 'Data thief. Steals your bits periodically.',
        'stats': 'HP: Medium | Speed: Fast',
        'weakness': 'Priority Target',
        'image': 'assets/images/spyware.png',
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bugs.length,
      itemBuilder: (context, index) {
        final bug = bugs[index];
        return _buildEntryCard(bug);
      },
    );
  }

  Widget _buildTowersTab() {
    final towers = [
      {
        'name': 'Fast Blaster', // IF Statement
        'desc': 'Single condition turret. Rapid fire, low damage.',
        'type': 'if',
        'stats': 'DMG: 4 | Range: 100 | Rate: Fast',
        'special': 'Standard execution.',
        'image': 'assets/images/if_tower.png',
      },
      {
        'name': 'Blast Cannon', // FOR Loop
        'desc': 'Iterative cannon. Deals splash damage to groups.',
        'type': 'for',
        'stats': 'DMG: 10 | Range: 120 | Rate: Slow',
        'special': 'Splash Damage (Area of Effect).',
        'image': 'assets/images/for_tower.png',
      },
      {
        'name': 'Slow Beam', // BOOLEAN
        'desc': 'Logic gate. Slows down enemies.',
        'type': 'boolean',
        'stats': 'DMG: 6 | Range: 110 | Rate: Medium',
        'special': 'Applies Slow Effect.',
        'image': 'assets/images/boolean_tower.png',
      },
      {
        'name': 'Chain Laser', // RECURSION
        'desc': 'Self-calling function. Ramps up damage over time.',
        'type': 'recursion',
        'stats': 'DMG: 15 | Range: 150 | Rate: Medium',
        'special': 'Chain Damage.',
        'image': 'assets/images/recursion_tower.png',
      },
      {
        'name': 'Shockwave', // BROADCAST
        'desc': 'Signal emmiter. Damages all enemies in range.',
        'type': 'broadcast',
        'stats': 'DMG: 40 | Range: 90 | Rate: Very Slow',
        'special': 'Area Shockwave.',
        'image': 'assets/images/broadcast_tower.png',
      },
      {
        'name': 'Super Sniper', // SUDO
        'desc': 'Super User command. Massive single target damage.',
        'type': 'sudo',
        'stats': 'DMG: 100 | Range: 200 | Rate: Extremly Slow',
        'special': 'Instakill small bugs.',
        'image': 'assets/images/sudo_tower.png',
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: towers.length,
      itemBuilder: (context, index) {
        final tower = towers[index];
        return _buildEntryCard(tower);
      },
    );
  }

  Widget _buildPowersTab() {
    final powers = [
      {
        'name': 'Overclock (O.C.)',
        'desc':
            'Boosts system performance. Towers fire 2x faster for 5 seconds.',
        'stats': 'Cooldown: 45s | Duration: 5s',
        'image': 'assets/images/overclock_icon.png', // Placeholder or use Icon
        'icon': 'speed',
        'color': '0xFFFFD700', // Amber
      },
      {
        'name': 'Garbage Collection (GC)',
        'desc':
            'Cleans up memory. Instantly executes all weak enemies (< 30% HP).',
        'stats': 'Cooldown: 60s | Threshold: 30% HP',
        'image': 'assets/images/gc_icon.png', // Placeholder
        'icon': 'delete_forever',
        'color': '0xFFFF5555', // Red
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: powers.length,
      itemBuilder: (context, index) {
        final power = powers[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Color(int.parse(power['color']!)).withValues(alpha: 0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(int.parse(power['color']!)).withValues(alpha: 0.1),
                blurRadius: 15,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Color(
                      int.parse(power['color']!),
                    ).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    power['icon'] == 'speed'
                        ? Icons.speed
                        : Icons.delete_forever,
                    color: Color(int.parse(power['color']!)),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        power['name']!.toUpperCase(),
                        style: TextStyle(
                          color: Color(int.parse(power['color']!)),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        power['desc']!,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Color(
                            int.parse(power['color']!),
                          ).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          power['stats']!,
                          style: TextStyle(
                            color: Color(int.parse(power['color']!)),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEntryCard(Map<String, String> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00F0FF).withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image / Icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
            ),
            child: Center(
              child: Image.asset(
                data['image']!,
                width: 64,
                height: 64,
                errorBuilder: (c, e, s) =>
                    const Icon(Icons.bug_report, color: Colors.red),
              ),
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['name']!.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF00F0FF),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data['desc']!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00F0FF).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      data['stats']!,
                      style: const TextStyle(
                        color: Color(0xFF00F0FF),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  if (data.containsKey('weakness')) ...[
                    const SizedBox(height: 4),
                    Text(
                      'WEAKNESS: ${data['weakness']}',
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  if (data.containsKey('special')) ...[
                    const SizedBox(height: 4),
                    Text(
                      'SPECIAL: ${data['special']}',
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
