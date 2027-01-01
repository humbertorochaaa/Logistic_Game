# Desenvolvimento e compilação

Clone a branch de testes e abra a pasta do projeto.

```bash
git clone -b teste --single-branch https://github.com/humbertorochaaa/Logistic_Game.git
cd Logistic_Game
```

Importe `project.godot` no Godot 4.8 estável e abra `inicio.tscn`. Execute pelo editor com F5. O jogo é escrito em GDScript, sem complementos. Os sprites prontos estão em art/ e os dados locais em data/.

## Exportar no Windows

No PowerShell 7, na raiz do projeto, com o jogo e o setup fechados, execute `.\gerar.ps1`. Por padrão o script procura a pasta godotengine da Área de Trabalho e o modelo do usuário em AppData. Para outros caminhos, use a variante de console do Godot com a versão gráfica na mesma pasta.

```powershell
.\gerar.ps1 -Godot 'D:\Godot\Godot_v4.8-stable_win64_console.exe' -Modelo 'D:\Godot\windows_release_x86_64.exe'
```

A pasta `build/0.6.0/` recebe o portátil `LogisticsEmpire.exe` e o instalador `LogisticsEmpire_Setup.exe`. Os arquivos distribuídos incluem o número de versão no nome.

O script usa .NET Framework x64 para preparar os recursos de versão e o ZIP do instalador. A interface do instalador é um segundo projeto Godot em `setup/Godot`. A variante anterior em C# foi preservada para referência. A verificação gráfica requer uma sessão interativa. Dentro de build/ ficam o editor portátil temporário, o perfil isolado, capturas, registros e os resultados. A opção `-RefazerArte` regenera os PNGs com o Roslyn do Visual Studio Build Tools 2022. A importação cartográfica opcional é explicada em [Geografia](geografia.md). Não há download de dados na partida.

## Exportação em outro sistema

Com o modelo Windows x64 da mesma Godot 4.8 disponível, crie a pasta de saída e execute na raiz do projeto. Use caminhos absolutos para os destinos. O script Python só organiza o ZIP e os hashes do instalador.

```bash
mkdir -p build/0.6.0
godot --headless --import
godot --headless --export-release Windows "$PWD/build/0.6.0/LogisticsEmpire.exe"
python3 setup/Godot/empacotar.py build/0.6.0/LogisticsEmpire.exe
godot --headless --path setup/Godot --import
godot --headless --path setup/Godot --export-release Windows "$PWD/build/0.6.0/LogisticsEmpire_Setup.exe"
```

A verificação do pacote embutido em outra plataforma usa `godot --headless --main-pack CAMINHO_DO_EXE -- --verificar`. A abertura nativa dos PE, o atalho e a inspeção visual no Windows continuam sendo testes separados.

## Verificação rápida

Na raiz do projeto, execute os comandos com o Godot 4.8 no PATH. Use um perfil de testes separado das partidas pessoais.

```bash
godot --headless --import
godot --headless --script tests/inicio.gd
godot --headless --script tests/cadeia.gd
godot --headless --script tests/build5.gd
godot --headless --script tests/turno53.gd
godot --headless --script tests/operacao54.gd
godot --headless --script tests/rede60.gd
godot --headless --script tests/guia5.gd
godot --headless --script tests/experiencia52.gd
```

Confira se cada rotina termina com `falhas 0`. A primeira testa o menu e a fundação da empresa. A segunda tenta iniciar entregas sem os pré-requisitos. A terceira percorre os sete modelos de veículo, recarrega partidas e testa docas simultâneas.

Os dois últimos testes cobrem o guia completo e a experiência da 0.6.0. Para a migração, execute `tests/compatibilidade52.gd` como script externo primeiro com o pacote 0.5.1 e depois com o 0.6.0, ambos no mesmo **perfil descartável**. A primeira execução grava uma carreira automática de teste. A segunda verifica a retomada e a integridade do original.

Com uma tela gráfica, `godot --windowed --script tests/capturas52.gd` gera as imagens em `build/previas/`. Em modo headless, o teste só verifica as telas e os botões. O fluxo de capturas no GitHub usa Xvfb. Veja também o [relatório de experiência](Atualizacao_052.md).

## Onde alterar o jogo

| Área | Arquivos principais |
| --- | --- |
| Cena inicial e galpão | [inicio.tscn](../inicio.tscn) e [galpao.tscn](../galpao.tscn) |
| Contratos e expedição | [mercado.gd](../src/mercado.gd), [ordem.gd](../src/ordem.gd) e [patio.gd](../src/patio.gd) |
| Dinheiro e progresso | [caixa.gd](../src/caixa.gd), [carreira.gd](../src/carreira.gd) e [partida.gd](../src/partida.gd) |
| Cenário e animações | [cenario.gd](../src/cenario.gd), [embarque.gd](../src/embarque.gd) e [sprites](../art/) |
| Dados locais | [Mapa, economia e clientes](../data/) |
| Instalador | [Projeto Godot separado](../setup/Godot/) |

A simulação controla os movimentos de estoque e o fechamento dos contratos. A animação representa o estado registrado. Para mudar a capacidade de um veículo, confira a regra na simulação e teste também a representação da carga.

## Branches

O desenvolvimento atual acontece em [teste](https://github.com/humbertorochaaa/Logistic_Game/tree/teste). A [main](https://github.com/humbertorochaaa/Logistic_Game/tree/main) fica reservada às versões aprovadas. A publicação de uma versão para testes não autoriza a promoção para a main.
