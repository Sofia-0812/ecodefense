# EcoDefense

[Escreva um ou dois  parágrafo resumindo o objetivo do seu projeto.]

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
### Execução:
1. **Clone o repositório**:
   ```bash
   git clone https://github.com/ICEI-PUC-Minas-CC-TI/plmg-cc-ti4-2025-2-g05-ecodefense.git
   ```
2. **Entre no diretório do projeto na pasta Codigo**:
   ```bash
   cd seu_diretorio/plmg-cc-ti4-2025-2-g05-ecodefense/Codigo
   ```
3. **Compile e execute o projeto**:
  - No navegador(Web):
     ```bash
    flutter run -d chrome
     ```
  - No Android(Conecte um dispositivo físico ou inicie um emulador):
     ```bash
    flutter run
     ```
