# Logistics Empire • Santos & São Vicente

**Carreira empresarial • versão 0.5.1 para Windows x64**

Funde sua transportadora, escolha um imóvel vazio e feche o primeiro contrato. Santos e São Vicente compartilham uma malha regional simplificada. A expansão de Cubatão tem duas fichas de imóveis e clientes industriais bloqueados até a validação das rotas.

## Jogar

Abra **LogisticsEmpire_0.5.1.exe** ou **LogisticsEmpire_Setup_0.5.1.exe**. O instalador e o script de compilação mantêm o nome interno **LogisticsEmpire.exe**. O instalador desta edição grava o jogo e a documentação em `%LOCALAPPDATA%\Programs\LogisticsEmpire-0.5.1`. A instalação é por usuário e o atalho é opcional. O jogo funciona offline. O [guia do primeiro contrato](docs/jogar.md) explica a compra, os controles e as pastas de salvamento.

A tela inicial exibe **CARREIRA 0.5.1**. Selecione **Nova carreira** para fundar a empresa ou **Continuar carreira** para abrir o progresso. A partida clássica fica em **Outros modos**.

O roteiro testado começa com R$ 65.000 e a locação de ST-01 no Macuco. Use **L** para instalar a prateleira, a triagem, a bancada, a expedição e a doca mista. Em **G**, contrate um auxiliar e um motorista e compre um utilitário. Consulte a central com **C**. Use **M** para o mapa, **Tab** para alternar unidades e **F5/F9** para salvar e restaurar. O terminal clássico conserva a campanha anterior.

## Atualização corretiva 0.5.1

Leia [o relatório operacional, mudanças e testes](docs/Correcao_051.md). Os contratos ativos da 0.5.0 entram em regularização. A simulação reagenda a entrada sem repetir o débito do aceite. Os salvamentos anteriores ficam preservados.

## Novidades da Build 5

O saldo abre a Central Financeira. O botão Guia no rodapé acompanha a carreira. Em Operação, use Docas e fila. A frota pode ser escalada por placa ou automaticamente. Os arquivos de progresso 051 são separados dos arquivos 05 e 04.

Consulte [notas de versão, correções e pendências](docs/Build_5.md), [testes](docs/testes.md), [animações](docs/animacoes.md), [histórico](docs/historico.md) e [arquitetura](docs/tecnica.md). Os capítulos identificados por versões anteriores foram mantidos para consulta histórica.

## Abrir e compilar

Extraia o projeto, importe `project.godot` no Godot 4.8 estável e abra `inicio.tscn`. Execute pelo editor com F5. O jogo é escrito em GDScript, sem complementos. Os sprites prontos estão em art/ e os dados locais em data/.

No PowerShell 7, na raiz do projeto, com o jogo e o setup fechados, execute `.\gerar.ps1`. Por padrão o script procura a pasta godotengine da Área de Trabalho e o modelo do usuário em AppData. Para outros caminhos, use a variante de console do Godot com a versão gráfica na mesma pasta.

```powershell
.\gerar.ps1 -Godot 'D:\Godot\Godot_v4.8-stable_win64_console.exe' -Modelo 'D:\Godot\windows_release_x86_64.exe'
```

O script usa .NET Framework x64 para preparar os recursos de versão e o ZIP do instalador. A interface do instalador é um segundo projeto Godot em `setup/Godot`. A variante anterior em C# foi preservada para referência. A verificação gráfica requer uma sessão interativa. Dentro de build/ ficam o editor portátil temporário, o perfil isolado, capturas, registros e os resultados. A opção `-RefazerArte` regenera os PNGs com o Roslyn do Visual Studio Build Tools 2022. A importação cartográfica opcional é explicada em geografia.md. Não há download de dados na partida.

## Exportação em outro sistema

Com o modelo Windows x64 da mesma Godot 4.8 disponível, crie a pasta de saída e execute na raiz do projeto. Use caminhos absolutos para os destinos. O script Python só organiza o ZIP e os hashes do instalador.

```bash
mkdir -p build/0.5.1
godot --headless --import
godot --headless --export-release Windows "$PWD/build/0.5.1/LogisticsEmpire.exe"
python3 setup/Godot/empacotar.py build/0.5.1/LogisticsEmpire.exe
godot --headless --path setup/Godot --import
godot --headless --path setup/Godot --export-release Windows "$PWD/build/0.5.1/LogisticsEmpire_Setup.exe"
```

A verificação do pacote embutido em outra plataforma usa `godot --headless --main-pack CAMINHO_DO_EXE -- --verificar`. A abertura nativa dos PE, o atalho e a inspeção visual no Windows continuam sendo testes separados.

## Documentação

- [Como jogar](docs/jogar.md)
- [História e equipe](docs/lore.md)
- [Arquitetura e persistência](docs/tecnica.md)
- [Direção de arte e catálogo](docs/arte.md)
- [Animações](docs/animacoes.md)
- [Mapa, imóveis, licenças e fontes](docs/geografia.md)
- [Economia e riscos](docs/economia.md)
- [Legislação e simplificações fiscais](docs/legislacao.md)
- [Relatório de testes](docs/testes.md)
- [Histórico e pendências](docs/historico.md)
