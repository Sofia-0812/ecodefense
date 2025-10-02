import 'package:ecodefense/game/ecodefense.dart';
import 'package:flutter/material.dart';

class CharacterSelectorOverlay extends StatefulWidget {
  final MyGame game;
  const CharacterSelectorOverlay({super.key, required this.game});

  @override
  State<CharacterSelectorOverlay> createState() => _CharacterSelectorOverlayState();
}

class _CharacterSelectorOverlayState extends State<CharacterSelectorOverlay> {
  int? selectedSlot;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 20,
      top: 150,
      child: Container(
        width: 130,
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 190, 135, 93),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color.fromARGB(255, 137, 83, 41),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 12,
              offset: const Offset(4, 4),
            ),
            BoxShadow(
              color: Colors.amber.shade800.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(-2, -2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(5, (index) => _buildCharacterSlot(index)),
          ),
        ),
      ),
    );
  }

  Widget _buildCharacterSlot(int index) {
    final isSelected = selectedSlot == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedSlot = isSelected ? null : index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 8),
        width: 110,
        height: 80,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.yellow : const Color.fromARGB(255, 137, 83, 41),// só borda amarela
            width: isSelected ? 3 : 2,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Ícone principal
            Container(
              width: 110,
              height: 80,
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 137, 83, 41),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getSlotIcon(index),
                size: 30,
                color: Colors.white,
              ),
            ),

            // Badge de custo
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange.shade600, Colors.orange.shade800],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white, width: 1),
                ),
                child: const Text(
                  "50", // custo fictício
                  style: TextStyle(
                    fontFamily: 'VT323',
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getSlotIcon(int index) {
    switch (index) {
      case 0:
        return Icons.wb_sunny;
      case 1:
        return Icons.shield;
      case 2:
        return Icons.bolt;
      case 3:
        return Icons.science;
      case 4:
        return Icons.eco;
      default:
        return Icons.person;
    }
  }
}
