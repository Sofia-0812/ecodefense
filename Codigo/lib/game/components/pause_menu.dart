import 'package:flutter/material.dart';
import 'package:ecodefense/game/ecodefense.dart';

class PauseMenuOverlay extends StatefulWidget {
  final MyGame game;

  const PauseMenuOverlay({super.key, required this.game});

  @override
  State<PauseMenuOverlay> createState() => _PauseMenuOverlayState();
}

class _PauseMenuOverlayState extends State<PauseMenuOverlay> {
  double _musicVolume = 0.5; // Volume inicial (0.0 a 1.0)

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Fundo escurecido
        Positioned.fill(
          child: Container(
            color: Colors.black.withOpacity(0.7),
          ),
        ),

        // Menu central
        Center(
          child: Container(
            width: 360, // mais largo
            padding: const EdgeInsets.all(40), // mais gordinho
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 137, 83, 41),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: const Color.fromARGB(255, 70, 42, 21),
                width: 8,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 12,
                  offset: Offset(6, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Título
                const Text(
                  'PAUSE',
                  style: TextStyle(
                    fontFamily: 'VT323',
                    color: Colors.white,
                    fontSize: 46,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        offset: Offset(2, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Controle de som (só slider)
                _buildVolumeControl(),

                const SizedBox(height: 30),

                // Botão Continuar
                _buildMenuButton(
                  icon: Icons.play_arrow,
                  label: 'CONTINUAR',
                  bgColor: const Color.fromARGB(255, 76, 175, 80),
                  borderColor: const Color.fromARGB(255, 46, 125, 50),
                  onTap: () {
                    widget.game.resumeEngine();
                    widget.game.overlays.remove('pause_menu');
                    widget.game.overlays.add('pause_button');
                  },
                ),

                const SizedBox(height: 20),

                // Botão Reiniciar
                _buildMenuButton(
                  icon: Icons.restart_alt,
                  label: 'REINICIAR',
                  bgColor: const Color.fromARGB(255, 255, 152, 0),
                  borderColor: const Color.fromARGB(255, 230, 120, 0),
                  onTap: () {
                    widget.game.resumeEngine();
                    widget.game.overlays.remove('pause_menu');
                    widget.game.overlays.add('pause_button');
                    print('Reiniciar jogo');
                  },
                ),

                const SizedBox(height: 20),

                // Botão Menu Principal
                _buildMenuButton(
                  icon: Icons.home,
                  label: 'MENU',
                  bgColor: const Color.fromARGB(255, 244, 67, 54),
                  borderColor: const Color.fromARGB(255, 198, 40, 40),
                  onTap: () {
                    widget.game.resumeEngine();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVolumeControl() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 220, 200, 170),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color.fromARGB(255, 70, 42, 21),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _musicVolume > 0.5
                    ? Icons.volume_up
                    : _musicVolume > 0
                        ? Icons.volume_down
                        : Icons.volume_off,
                color: const Color.fromARGB(255, 137, 83, 41),
                size: 26,
              ),
              const SizedBox(width: 10),
              const Text(
                'Volume da Música',
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 22,
                  color: Color.fromARGB(255, 50, 30, 15),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          // Slider
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: const Color.fromARGB(255, 137, 83, 41),
              inactiveTrackColor: const Color.fromARGB(255, 190, 135, 93),
              thumbColor: const Color.fromARGB(255, 184, 129, 88),
              overlayColor:
                  const Color.fromARGB(255, 137, 83, 41).withOpacity(0.3),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
              trackHeight: 8,
            ),
            child: Slider(
              value: _musicVolume,
              min: 0.0,
              max: 1.0,
              onChanged: (value) {
                setState(() {
                  _musicVolume = value;
                  //widget.game.setMusicVolume(_musicVolume);
                });
              },
            ),
          ),

          // Porcentagem
          Text(
            '${(_musicVolume * 100).round()}%',
            style: const TextStyle(
              fontFamily: 'VT323',
              fontSize: 20,
              color: Color.fromARGB(255, 50, 30, 15),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20), // mais gordinho
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: borderColor,
            width: 4,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(3, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 26,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'VT323',
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
