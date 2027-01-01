# Operação por palete • 0.5.4

## Do recebimento à entrega

1. Em **Nova carreira**, defina razão social, nome fantasia, cor principal, faixa e símbolo. Um PNG pode substituir a marca desenhada.
2. Alugue o Macuco. Para a primeira entrega, instale doca mista, prateleira, bancada, triagem, expedição, mesa e cadeira, computador e sistema fiscal. Contrate auxiliar, motorista e assistente fiscal. Um utilitário atende serviços leves.
3. Para observar o ciclo dos paletes, escolha um VUC, uma carga de pelo menos seis volumes de transporte comum e uma prateleira com vagas suficientes. Compre a paleteira manual por R$ 880, instale a niveladora e contrate um operador. Outra opção é treinar o auxiliar no uso da paleteira por R$ 450 em **Equipe → Tarefas da equipe**. Deixe uma passagem livre entre as áreas.
4. Em **Contratos**, confira os bloqueios antes de aceitar. O cliente chega com placa EX e veículo neutro. O auxiliar também possui as qualificações iniciais de conferência, separação e estoque. A empresa pode contratar especialistas e dar prioridade a eles.
5. Abra **Gestão → Operação → Paletes** ou clique no grupo no galpão. Consulte os identificadores, a proteção, a posição, o peso bruto e a viagem. **Mais volumes** percorre as caixas de oito em oito. O palete acrescenta 20 kg de tara uma única vez.
6. Solicite os documentos ou ative **Despacho automático**. O fiscal usa o posto da unidade. A nota do cliente aparece como referência. A transportadora registra os documentos do serviço e valida a carga de cada viagem. Tudo ocorre dentro da simulação.
7. Autorize a saída. Acompanhe a placa e o nome da empresa no mapa. Consulte os recibos da entrega e o lançamento financeiro ao retornar.

## Regras da operação

- A van e o VUC levam até dois paletes. Cada parada tem grupos próprios. Cargas frágeis ficam em uma camada. O sistema considera peso, altura, volume e vagas.
- Paleteiras manuais e elétricas dependem de nivelamento, exceto no caminhão leve com plataforma. Empilhadeiras compatíveis podem fazer a operação. Em transferências novas, a filial precisa de máquina, acesso e funcionário habilitado. A transferência de um palete só se completa após conferir todos os volumes.
- Os veículos próprios recebem a identidade da empresa. O modelo de dados distingue também aluguel, terceirização, cliente e tráfego urbano. A loja oferece compra e financiamento. As opções comerciais de aluguel e terceirização ainda não estão disponíveis.
- No Macuco, a lancha e o rebocador usam trajetos próprios sob o tabuleiro. O cargueiro permanece na bacia externa. Os canais são trajetórias locais da cena. O mapa da Baixada é aproximado e o acesso industrial de Cubatão segue bloqueado conforme o cadastro de vias.
- O turno clássico continua separado da carreira. Os arquivos da carreira desta edição usam o sufixo 054. O jogo procura versões anteriores ao abrir uma partida. Os contratos já iniciados antes desta edição conservam o fluxo anterior de descarga na filial.

## Verificação

Na raiz do projeto importado no Godot 4.8, use um perfil de teste separado e execute os comandos abaixo.

```sh
godot --headless -s tests/turno53.gd
godot --headless -s tests/operacao54.gd
godot --headless -s tests/modalidades.gd
godot --headless -s tests/build5.gd
godot --headless -s tests/capturas53.gd
```

O ensaio de distribuição usa 37 caixas frágeis em três viagens, invalida o peso e a documentação na saída e verifica a recuperação. O ensaio de modalidades confere a máquina e o operador de destino pelos recibos. O teste de telas cobre a navegação na lista de volumes. Com uma janela gráfica, também grava 17 imagens para inspeção.

Os pacotes Windows são exportados sem assinatura digital. O roteiro de verificação pelo Godot em Linux não testa a execução nativa no Windows, o atalho ou os drivers gráficos do computador do jogador.
