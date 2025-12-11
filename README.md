# EcoDefense

As mudanças climáticas representam uma das maiores ameaças do século XXI, e geram diversos impactos negativos no planeta Terra. Dados da OMM, mostram que a probabilidade de ultrapassarmos um aquecimento de 1,5°C nos próximos cinco anos já é de 70%, o que desencadeará impactos muito mais graves do que os que já vemos hoje. Logo, para a futura geração, isso significa herdar um planeta com recursos escassos e sistemas naturais desestabilizados, exigindo que ela enfrente crises climáticas mais frequentes e árduas. Essa realidade destaca a situação de vulnerabilidade em que a próxima geração se encontra e a urgência de prepará-la para ter que enfrentar esse futuro marcado pela crise climática.

Para que nossa aplicação pudesse proporcionar essa preparação, idealizamos o EcoDefense, um jogo de Tower Defense, voltado para crianças a partir dos 6 anos, em que o objetivo é defender o planeta Terra de inimigos que personificam as causas do aquecimento global, escolhendo adequadamente as defesas que simbolizam as soluções para estes problemas. Assim, transformamos o aprendizado sobre as mudanças climáticas em uma experiência divertida e acessível para crianças, contribuindo diretamente com duas metas de dois Objetivos de Desenvolvimento Sustentável da ONU:
* A **meta 13.3 do ODS 13**, de Ação Contra a Mudança Global do Clima, que busca melhorar a educação e a conscientização sobre mitigação e redução dos impactos das mudanças do clima. 
* A **meta 4.7 do ODS 4**, de Educação de Qualidade, que busca garantir que os alunos adquiram conhecimentos e habilidades necessárias para promover o desenvolvimento sustentável por meio da educação. 

## Alunos integrantes da equipe

* Filipi Pereira de Mesquita Faria
* Julio Cesar Thurow Buzzi
* Lucas Fernandes Marinho
* Matheus Filipe Rocha Viana
* Pedro Hosken Fernandes Guimarães
* Sofia Grossi Vieira Santos 

## Professores responsáveis

* Cristiane Neri Nobre
* Cristiano Neves Rodrigues
* Ilo Amy Saldanha Rivero
* Pedro Henrique Ramos Costa
* Rosilane Ribeiro da Mota

## Descrição Geral do Projeto

O jogo apresenta uma mecânica simplificada de Tower Defense, onde o mapa é segmentado em faixas independentes, adequando a dificuldade estratégica ao público infantil. O jogador deve gerenciar recursos (solzinhos) para posicionar defesas e impedir que hordas de inimigos alcancem o final do mapa. A progressão é gerenciada por uma estrutura de dados de grafo direcionado acíclico, que calcula dinamicamente os níveis disponíveis e o desbloqueio de novos personagens (inimigos e defesas) à medida que o jogador avança.

Um dos grandes destaques é a implementação de Inteligência Artificial para enriquecer a experiência educacional. Utilizamos um modelo de IA generativa (API Gemini) para criar quizzes personalizados e dinâmicos sobre o tema, que premiam o jogador com moedas do jogo. Além disso, visando a acessibilidade para crianças em fase de alfabetização, integramos a tecnologia de text-to-speech (API da OpenAI), permitindo que os textos e cards informativos sejam narrados.

Para garantir robustez e flexibilidade, o projeto utiliza uma arquitetura de armazenamento híbrida. O Firebase gerencia a persistência em nuvem, login e métricas de desempenho (como a evolução do conhecimento ambiental do jogador), enquanto o Shared Preferences assegura o funcionamento de preferências locais e progresso para usuários offline. Essa combinação transforma o aprendizado sobre mudanças climáticas em uma jornada imersiva, divertida e tecnologicamente avançada.

## Funcionalidades Principais

- **Mecânica de Tower Defense Simplificada:** Jogabilidade em faixas independentes (lanes) onde o jogador deve associar corretamente as defesas (soluções) aos inimigos (problemas climáticos).

- **Quizzes Gerados por IA (Gemini):** Sistema de perguntas e respostas contextualizadas, geradas via processamento de linguagem natural, que testam o aprendizado e oferecem recompensas in-game.

- **Acessibilidade via Text-to-Speech:** Integração com a API da OpenAI para narração de textos e cards dos personagens, garantindo inclusão para crianças que ainda não sabem ler.

- **Sistema de Progressão via Grafos:** Utilização de um grafo direcionado acíclico para lógica de desbloqueio de fases e personagens.

- **Cards Informativos Educacionais:** Personagens personificados com fichas técnicas que explicam as causas e soluções reais do aquecimento global.

- **Sincronização em Nuvem e Métricas:** Autenticação e banco de dados via Firebase para salvar o progresso entre dispositivos e gerar métricas de desempenho e aprendizado do usuário.

- **Modo Visitante (Offline):** Suporte para jogar sem login utilizando armazenamento local, permitindo acesso rápido ao conteúdo.

## Estrutura do Repositório

```text
.
├── Artefatos/                  # Mockups e design visual
├── Divulgacao/                 # Vídeos e materiais de apresentação
├── Documentacao/               # Cronograma e documentação do projeto
└── Codigo/                     # Código fonte do projeto Flutter
    ├── assets/                 # Recursos (Mídia e Configuração)
    │   ├── audio/              # Músicas de fundo
    │   ├── fonts/              # Fontes personalizadas (VT323)
    │   ├── images/
    │   │   ├── actors/         # Sprites de Inimigos, Defesas e Projéteis
    │   │   ├── characters/     # Imagens dos personagens
    │   │   └── basic_tileset/  # Assets visuais dos mapas
    │   ├── json/               # Dados internos do jogo
    │   └── tiles/              # Arquivos de mapa exportados do Tiled
    │
    └── lib/                    # Código Fonte Principal (Dart)
        ├── game/               # Núcleo da Engine Flame
        │   ├── actors/         # Lógica das entidades (Inimigos, Defesas)
        │   ├── components/     # Componentes visuais e lógicos reutilizáveis
        │   └── managers/       # Gerenciadores de Estado, Áudio e Spawns
        │
        ├── screens/            # Telas da UI Flutter 
        ├── routes/             # Configuração de rotas e navegação
        │
        └── tts-backend/        # Microserviço Node.js para Text-to-Speech
```

## Tecnologias utilizadas

- **Flutter** (SDK `^3.8.1`): Framework principal para o desenvolvimento multiplataforma.
- **Dart**: Linguagem de programação utilizada.
- **Flame** (`^1.32.0`): Engine de jogos completa utilizada para o loop do jogo, física e componentes.
- **Flame Tiled** (`^3.0.7`): Integração para renderizar mapas criados no editor Tiled.
- **Flame Audio** (`^2.11.10`): Gerenciamento de música e efeitos sonoros.
- **Flame TexturePacker** (`^5.0.0`): Otimização e carregamento de spritesheets e texturas.
- **Provider** (`^6.1.5+1`): Gerenciamento de estado da aplicação.
- **Google Generative AI** (`^0.4.7`): SDK para integração com a **API Gemini** (geração de conteúdo dinâmico).
- **OpenAI TTS** (`^0.0.3`): Integração com APIs de Text-to-Speech.
- **Firebase** (Core `^4.1.1`, Auth `^6.1.0`, Firestore `^6.0.2`): Autenticação, banco de dados em nuvem e persistência de dados.
- **Shared Preferences** (`^2.5.3`): Persistência de dados locais.
- **Tiled** (Software): Design e criação do mapa.
- **Figma** (Software): Prototipagem e Mockups da interface.

## Capturas de Tela

### Tela Inicial
<img width="100%" alt="inicial" src="https://github.com/user-attachments/assets/7924afd2-aded-48bd-a265-10c9dc9d46d7" />

### Tela de Fases
<img width="100%" alt="fases" src="https://github.com/user-attachments/assets/8254962f-b39c-49b2-850b-0f3c285a9153" />

### Tela de Personagens
<img width="100%" alt="personagens" src="https://github.com/user-attachments/assets/939af992-7068-4adf-baf5-7039cab8ac77" />

### Jogo
<img width="100%" alt="jogo" src="https://github.com/user-attachments/assets/bf8185bc-0651-4ab2-85de-b80c6c635744" />
<img width="100%" alt="jogo2" src="https://github.com/user-attachments/assets/551fe159-07af-43c6-a470-72548b7bfcb9" />
<img width="100%" alt="pause" src="https://github.com/user-attachments/assets/bcd2a02a-7d87-422f-ac1b-6b1653e050be" />

### Quiz
<img width="100%" alt="quiz" src="https://github.com/user-attachments/assets/1fd0d927-1540-4229-afe9-c404ecfb9aa6" />

### Métricas no Perfil
<img width="100%" alt="perfil" src="https://github.com/user-attachments/assets/1f0fc869-029a-4d52-8dda-83bf3f21786b" />

## Instruções de utilização

### Dependências:
1. **Flutter SDK**:
   - **Versão:** Flutter 3.22 ou superior.
   - **Instalação no Windows:**
     - [Baixe o SDK no site oficial](https://adoptium.net/)
     - Extraia o conteúdo em um diretório.
     - Adicione o caminho do Flutter ao PATH nas variáveis de ambiente.
     - Verifique se a instalação foi bem-sucedida:
       ```bash
       flutter doctor
       ```
   - **Instalação no Linux:**
     - Para distribuições baseadas em Debian/Ubuntu:
       ```bash
        sudo apt update
        sudo apt install git curl unzip xz-utils zip libglu1-mesa
        git clone https://github.com/flutter/flutter.git -b stable
        export PATH="$PATH:`pwd`/flutter/bin"
        flutter doctor
       ```
2. **Dart SDK**:
   - **O Dart já vem incluso no Flutter SDK — não é necessário instalar separadamente.**
3. **Flame Engine**:
   - **O Flame é instalado automaticamente via pubspec.yaml**
     - Dependência principal no projeto:
       ```yaml
        dependencies:
          flame: ^1.32.0
       ```
     - Para atualizar as dependências:
       ```bash
        flutter pub get
       ```

4. **Git**:
   - **Instalação no Windows:**
     - [Download do Git](https://git-scm.com/)
     - Verifique a instalação com:
       ```bash
       git --version
       ```
   - **Instalação no Linux:**
     - Para distribuições baseadas em Debian/Ubuntu:
       ```bash
       sudo apt update
       sudo apt install git
       git --version
       ```

5. **Node.js:**
   - **Instalação no Windows**
     - [Download do Node](https://nodejs.org/)
     - Baixe a versão recomendada (LTS) e execute o instalador `.msi`.
     - Verifique a instalação com:
       ```bash
       node -v
       npm -v
       ```
   - **Instalação no Linux**
     - Para distribuições baseadas em Debian/Ubuntu:
        ```bash
        sudo apt update
        sudo apt install nodejs npm
        node -v
        npm -v
        ```

### Execução:
**Rodando o backend p/ consumir a API da OpenAI**
1. **Clone o repositório**:
   ```bash
   git clone https://github.com/ICEI-PUC-Minas-CC-TI/plmg-cc-ti4-2025-2-g05-ecodefense.git
   ```
2. **Entre no diretório do projeto na pasta Codigo**:
   ```bash
   cd seu_diretorio/plmg-cc-ti4-2025-2-g05-ecodefense/Codigo/lib/tts-backend
   ```
3. **Instale as dependências**
   ```bash
   npm install
   ```
4. **Inicie o servidor**
   ```bash
   npm start
   ```

**Rodando o projeto flutter**
1. **Abra outro terminal e entre na pasta**:
  - ```bash
    cd seu_diretorio/plmg-cc-ti4-2025-2-g05-ecodefense/Codigo
    ```
2. **Rodar o projeto**:
  - No navegador(Web):
    ```bash
    flutter run -d chrome
    ```
  - No Android(Conecte um dispositivo físico ou inicie um emulador):
     ```bash
    flutter run
     ```

**Rodando o projeto flutter e o backend ao mesmo tempo (É necessário ter Bash e Make instalados)**
1. **Abra o terminal e entre na pasta**:
  - ```bash
    cd seu_diretorio/plmg-cc-ti4-2025-2-g05-ecodefense/Codigo
    ```
2. **Rodar o projeto pelo makefile**:
  - ```bash
    make run
    ```
## Contribuição de cada integrante

A divisão das tarefas entre os integrantes pode ser vista de forma detalhada no [cronograma de desenvolvimento do projeto](https://planner.cloud.microsoft/webui/plan/SN2ZdSnWSkGu2z89PAOUd2QAFneO/view/board/task/7Uq6HHhqyUaYp1Ia2wZ1smQAFLqW?tid=14cbd5a7-ec94-46ba-b314-cc0fc972a161).

## Limitações e Melhorias Futuras

Como um projeto em contínua evolução, o **EcoDefense** possui atualmente algumas limitações de escopo que pretendemos expandir em versões futuras:

- **Expansão de Conteúdo:** O jogo conta atualmente com **3 fases jogáveis**. Futuramente, pretendemos adicionar mais fases para aumentar a duração do jogo, além de introduzir novos inimigos e defesas para diversificar as estratégias e cobrir mais temas relacionados ao aquecimento global.
- **IA Adaptativa e Personalizada:** Hoje, a IA gera quizzes baseados nos personagens da fase atual. Para o futuro, planejamos implementar um algoritmo de Aprendizado Adaptativo: o sistema analisará o histórico de erros do jogador e instruirá a IA a gerar perguntas focadas especificamente nos tópicos onde a criança apresenta maior dificuldade, personalizando a curva de aprendizado.

## Referência

A estrutura e a mecânica simplificada de Tower Defense do **EcoDefense** foram inspiradas no clássico **Plants vs. Zombies (2009)**, desenvolvido pela **PopCap Games**. A organização do mapa em faixas independentes (*lanes*) e a estratégia de gerenciamento de recursos serviram como base fundamental para criar uma experiência de jogo intuitiva, acessível e adequada para o público infantil.

## Agradecimentos
Agradecemos à Cecília Torres (Instagram: @ceciliatorres.m) que fez as artes dos personagens do jogo. 

