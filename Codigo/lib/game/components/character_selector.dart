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
        width: 120,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.brown.shade700,
              Colors.brown.shade900,
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.amber.shade600,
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Slots de personagens
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: List.generate(5, (index) => 
                  _buildCharacterSlot(index)
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCharacterSlot(int index) {

    final isSelected = selectedSlot == index;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedSlot = isSelected ? null : index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          width: 110,
          height: 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isSelected
                    ? [
                        Colors.yellow.shade300,
                        Colors.orange.shade400,
                      ]
                    : [
                        Colors.green.shade400,
                        Colors.green.shade600,
                      ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                      ? Colors.yellow.shade600
                      : Colors.green.shade700,
              width: 3,
            ),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: Colors.yellow.withOpacity(0.6),
                  blurRadius: 12,
                  spreadRadius: 2,
                )
              else
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 6,
                  offset: const Offset(2, 2),
                ),
            ],
          ),
          child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Ícone principal
                    Container(
                      width: 80,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(1, 1),
                          ),
                        ],
                      ),
                      child: Icon(
                        _getSlotIcon(0),
                        size: 28,
                      ),
                    ),
                    
                    // Badge de custo
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.orange.shade600,
                              Colors.orange.shade800,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.white,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 2,
                              offset: const Offset(1, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Efeito de seleção
                    if(isSelected)
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.5),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
  
  IconData _getSlotIcon(int index) {
    switch (index) {
      case 0:
        return Icons.wb_sunny;
      default:
        return Icons.eco;
    }
  }

}