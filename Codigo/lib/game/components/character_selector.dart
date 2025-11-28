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
  void initState() {
    super.initState();
    widget.game.selectedDefenseNotifier.addListener(_onSelectionChanged);
  }

  void _onSelectionChanged() {
    setState(() {
      selectedSlot = widget.game.selectedDefenseNotifier.value;
    });
  }

  @override
  void dispose() {
    widget.game.selectedDefenseNotifier.removeListener(_onSelectionChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final availableDefenses = widget.game.availableDefenses;
    
    return Positioned(
      left: 20,
      top: 100,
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
          child: ValueListenableBuilder<int>(
            valueListenable: widget.game.moneyNotifier,
            builder: (context, currentMoney, child) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  availableDefenses.length,
                  (index) => _buildCharacterSlot(
                    index, 
                    availableDefenses[index], 
                    currentMoney // Passamos o dinheiro atualizado para a função
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCharacterSlot(int index, Map<String, dynamic> defense, int currentMoney) {
    final isSelected = selectedSlot == index;
    final int price = defense['attributes']['price'];
    final bool canAfford = currentMoney >= price;

    return GestureDetector(
      onTap: () {
        if (canAfford) {
          setState(() {
            if (selectedSlot == index) {
              selectedSlot = null;
              widget.game.deselectDefense();
            } else {
              selectedSlot = index;
              widget.game.selectDefense(index);
            }
          });
        }
      },
      child: Opacity(
        opacity: canAfford ? 1.0 : 0.4,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.only(bottom: 8),
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.yellow : const Color.fromARGB(255, 137, 83, 41),
              width: isSelected ? 3 : 2,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Imagem do personagem
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 137, 83, 41),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    defense['image'],
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.image_not_supported,
                        size: 30,
                        color: Colors.white,
                      );
                    },
                  ),
                ),
              ),

              // Badge de custo
              Positioned(
                bottom: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Color.fromARGB(255, 220, 200, 170),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: Text(
                    '${defense['attributes']['price']}',
                    style: TextStyle(
                      fontFamily: 'VT323',
                      fontSize: 20,
                      color: Color.fromARGB(255, 50, 30, 15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}