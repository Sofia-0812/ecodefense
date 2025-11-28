# EcoDefense

As mudanças climáticas representam uma das maiores ameaças do século XXI, e geram diversos impactos negativos no planeta Terra. Dados da OMM, mostram que a probabilidade de ultrapassarmos um aquecimento de 1,5°C nos próximos cinco anos já é de 70%, o que desencadeará impactos muito mais graves do que os que já vemos hoje. Logo, para a futura geração, isso significa herdar um planeta com recursos escassos e sistemas naturais desestabilizados, exigindo que ela enfrente crises climáticas mais frequentes e árduas. Essa realidade destaca a situação de vulnerabilidade em que a próxima geração se encontra e a urgência de prepará-la para ter que enfrentar esse futuro marcado pela crise climática.

Para que nossa aplicação pudesse proporcionar essa preparação, idealizamos o EcoDefense, um jogo de Tower Defense em que o objetivo é defender o planeta Terra de inimigos que representam as causas do aquecimento global, escolhendo adequadamente as defesas que simbolizam as soluções para estes problemas. O jogo possui uma mecânica simplificada de Tower Defense, na qual o mapa é segmentado em faixas de caminho independentes em que os inimigos atacarão. Para ganhar, você precisa sobreviver todas as hordas de inimigos, sem que eles alcançem o final do mapa.  

Em cada nível, um inimigo e uma defesa nova são apresentados e o número de inimigos aumentará, para gerar a progressão de dificuldade. E todos os personagens, tanto inimigos quanto defesas, são personificados e possuem cards informativos sobre eles. 

Assim, transformamos o aprendizado sobre as mudanças climáticas em uma experiência divertida e acessível para crianças, contribuindo diretamente com duas metas de dois Objetivos de Desenvolvimento Sustentável da ONU:
* A meta 13.3 do ODS 13, de Ação Contra a Mudança Global do Clima, que busca melhorar a educação e a conscientização sobre mitigação e redução dos impactos das mudanças do clima. 
* A meta 4.7 do ODS 4, de Educação de Qualidade, que busca garantir que os alunos adquiram conhecimentos e habilidades necessárias para promover o desenvolvimento sustentável por meio da educação. 

Deseja se desafiar e aprender ao mesmo tempo? Jogue EcoDefense!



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
