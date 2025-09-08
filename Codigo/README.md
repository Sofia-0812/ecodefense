# Código do Projeto

## Estrutura do Projeto

### Estrutura do Código

    lib/
     ├─ main.dart
     ├─ game/
     │   ├─ ecodefense.dart           # classe principal do jogo
     │   ├─ components/               # todos os componentes do Flame (Player, Enemy, Bullet, etc)
     │   ├─ managers/                 # gerenciadores (AudioManager, GameStateManager, etc)
     │   ├─ systems/                  # lógica de física, spawn de inimigos, AI
     │   └─ utils/                    # funções auxiliares, constantes, helpers
     ├─ screens/                      # telas como menu, seleção de fase, pause, gameover
     └─ widgets/                      # widgets Flutter para HUD, botões, overlays

 ### Estrutura de Assets

    assets/
    ├─ audio/
    │   ├─ music/                     # músicas de fundo
    │   └─ sfx/                       # efeitos sonoros (tiro, pulo, colisão)
    ├─ images/
    │   ├─ sprites/
    │   │   ├─ enemies/
    │   │   └─ items/
    │   ├─ ui/                        # botões, ícones, barras de vida
    │   └─ background/                # fundos de mapa ou tela
    └─ maps/                          # arquivos Tiled (.json ou .tmx)

