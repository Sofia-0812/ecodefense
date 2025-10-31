import 'package:ecodefense/game/ecodefense.dart';
import 'package:flutter/material.dart';

class MoneyDisplayOverlay extends StatefulWidget{
  final MyGame game;
  const MoneyDisplayOverlay({super.key, required this.game});

  @override
  _MoneyDisplayOverlayState createState() => _MoneyDisplayOverlayState();
}

class _MoneyDisplayOverlayState extends State<MoneyDisplayOverlay>{

  @override
  void initState() {
    super.initState();
    // Adiciona listener para atualizar quando o dinheiro mudar
    widget.game.moneyNotifier.addListener(_onMoneyChanged);
  }

  void _onMoneyChanged() {
    setState(() {
      // O setState força a reconstrução do widget com o novo valor
    });
  }

  @override
  void dispose() {
    // Remove o listener quando o widget for destruído
    widget.game.moneyNotifier.removeListener(_onMoneyChanged);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 20,
      left: 20,
      child: Container(
        width: 130, 
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ícone de solzinho
            const Icon(
              Icons.wb_sunny,
              color: Colors.yellow,
              size: 28,
              shadows: [
                Shadow(
                  color: Colors.black54,
                  offset: Offset(1, 1),
                  blurRadius: 2,
                ),
              ],
            ),
            
            const SizedBox(width: 8),
            
            // Valor disponível
            Text(
              widget.game.moneyNotifier.value.toString(),
              style: TextStyle(
                fontFamily: 'VT323',
                color: Colors.white,
                fontSize: 30,
                shadows: [
                  Shadow(
                    color: Colors.black87,
                    offset: Offset(2, 2),
                    blurRadius: 3,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}