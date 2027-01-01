# Histórico de Logistics Empire

## 0.6.2 • Teste 2

- O tutorial acompanha a montagem do galpão, o aceite e a conclusão da primeira armazenagem. F1 permite consultá-lo durante a partida.
- O filtro **Só armazenagem** separa as operações em que o cliente entrega e retira. A Central informa o que falta e destaca a proposta diária local para iniciantes.
- Corrigidos os níveis duplicados, a distância inflada sem veículo, o prazo de retirada, os requisitos cortados e a representação da prateleira girada.
- A instalação usa pasta e atalho próprios. Os arquivos de carreira e o salvamento manual continuam os mesmos.

## 0.6.2 • Carreira por armazenagem

O primeiro galpão pode gerar caixa sem frota. A atualização corrige a expansão do piso e a orientação dos equipamentos, associa as estações às tarefas, distribui os desbloqueios por 50 níveis e introduz o seguro com preço variável. A prévia inclui pontos de retirada e circulação em dois destinos. Consulte as [alterações e pendências](Carreira_062.md) e os [testes](Testes_062.md).

# 0.6.0 • Rede regional e automação

## 0.6.1 • Atlas da Baixada

A carreira recebeu busca de vias, relevo, ZEEC, áreas de conservação e trajetos dirigidos. A passagem de cargas pelas balsas agora considera o modelo e o calendário. A atualização salva em arquivos próprios e mantém as rotas dos contratos que já estavam em andamento. [Controles e limites](Fontes_061.md).

[Alterações, correções, testes e limitações](Atualizacao_060.md). Versão de testes baseada na revisão e44d2af da 0.5.4.

> **0.5.1** · Consulte [fluxo, animações, requisitos e testes atuais](Correcao_051.md). Os registros abaixo descrevem versões anteriores.

# Build 5 • Carreira 0.5.0

- A seleção do menu inicial exibe a versão. A instalação usa uma pasta e um atalho próprios.
- As sete categorias usam mecanismos de carga próprios. A moto pode trabalhar sem doca e tem ofertas de malote local.
- Foram acrescentadas baia de motos, triagem e expedição. A loja passa a ter 18 itens. A distribuição de veículos e a fila seguem a planta de cada filial.
- A empresa pode carregar em três docas simultaneamente e alternar o contrato em foco. As filiais permanecem ativas durante a navegação.
- O saldo abre a Central Financeira. O registro de cada viagem separa recebimento imediato e valor pendente.
- O tutorial tem 15 etapas, metas contextuais, indicador de progresso, atalhos e revisão.
- A migração preserva os arquivos de carreira da Build 4.

---

## 0.4.1 • Abertura da carreira

A nova cena de entrada apresenta a versão antes de instanciar o jogo. O menu principal separa Nova carreira, Continuar carreira e Carregar manual. O galpão equipado da campanha anterior exige uma escolha em Outros modos. A pasta de instalação, o atalho e os nomes distribuídos identificam a revisão. Os arquivos de progresso da série 0.4 foram mantidos.

---

# 0.4.0 • Fundação e carreira

- Opção de fundar uma empresa com nome, marca, cor, proprietário, município, código fictício, capital e tutorial. O terminal clássico foi mantido.
- Quatro imóveis jogáveis, seleção e estoque por unidade, quinze categorias na loja, contratação e veículos dedicados. A instalação confere a planta antes de debitar.
- Quinze clientes, doze modalidades, três concorrentes, sazonalidade, negociação, licitações, confiança, reputação e registros de crescimento.
- Encerramento por contrato, metas de viagem, prestação de contas, XP por sucesso, documentos simulados, títulos a prazo e fechamento mensal.
- Rota por grafo, verificação de compatibilidade do veículo antes de escolhê-lo e distribuição com parada intermediária quando o percurso permite.
- Cadastros de Cubatão sem circulação até a validação dos acessos. Nenhuma operação depende de uma conexão externa.
- Instalador da edição por usuário e opção de atalho. Arquivos de carreira independentes do turno clássico.

## Limites conhecidos

O mapa é esquemático, o ciclo de concorrência é uma simulação econômica por regras e a planta visual é modular. Cada unidade executa um contrato por vez. A seleção do veículo é automática. A equipe da carreira trabalha por cargo. A gestão individual detalhada da versão anterior continua no terminal clássico. O balanceamento das faixas avançadas exige campanhas mais longas.

---

## Referência das edições anteriores e do turno clássico

# Histórico de alterações

## 0.3.0 • Avenida, filiais e loja

- A curva do caminhão acompanha a faixa da avenida. No retorno, ele reduz, para e dá ré até o encaixe. A lateral é automática.
- A placa superior e a tecla Tab alternam entre imóveis alugados e comprados. Galpões novos vêm vazios. Três cenários urbanos substituem a paisagem portuária fora do Macuco.
- A loja mostra as peças, valida o espaço, cobra na colocação e permite realocar gratuitamente. Cada planta, a unidade visitada e o estoque entram no salvamento.
- A distribuição está em build/0.3.0/. A revisão preserva o formato das partidas da série 0.2 e a pasta de instalação.

## 0.2.1 • Doca, rastreamento e roteiros

A distribuição desta revisão fica em build/0.2.1/. A pasta build/Fase2/ conserva a 0.2.0. Os arquivos de jogo e do instalador mantêm os nomes originais.

- A recusa e a emissão manual durante o movimento de uma caixa aguardam a conclusão da tarefa. Cancelar desvincula os documentos do lote. A leitura de partidas da versão anterior foi preservada.
- Há seis roteiros, com duas paradas por trajeto completo. As caixas recebem o endereço de uma parada no manifesto. No mapa, o veículo pode ser acompanhado, os imóveis abrem por clique e o jogador pode escolher o percurso antes da emissão.
- A equipe caminha até a posição de carga, coleta as devoluções individualmente e usa o espaço livre do compartimento. Clicar na grade de Expedição abre o histórico da caixa superior.
- O jogo mostra prejuízos em cor distinta, usa vírgula nas medidas, corrige o acesso ao extrato e evita placas repetidas depois de vender veículos.
- O modo automático aguarda a alta do motorista ou escala outro habilitado na doca. O modo manual respeita a escolha do jogador. Veículos incompatíveis são barrados antes de receber uma carga nova.

## 0.2.0 • Fase 2 jogável

Antes das alterações, foi preservado o projeto 0.1 com a distribuição anterior em build/Backup_LogisticsEmpire_0.1.zip na máquina de desenvolvimento. O pacote de fontes novo não inclui esse backup. Os arquivos de distribuição novos ficam em build/Fase2/.

- O terminal inicial e a arte original foram preservados. A cena agora representa o veículo em manobra, as portas, o compartimento, as caixas e a operadora em posição de carga.
- Encomendas têm rastreamento, características físicas e mudanças de custódia. A saída admite autorização manual, recusa e despacho automático. A receita é reconhecida na entrega.
- Mapa regional com divisas, setores, ruas, condições de trânsito e acompanhamento da viagem. Catálogo baseado em evidências de uso logístico e restrições de acesso.
- Equipamentos, expansão, transferências, armazenagem, contratos, reputação, equipe, frota e ocorrências passam a afetar o mesmo caixa.
- Foram adicionados documentos fictícios, três opções tributárias, extrato, títulos, débitos e fechamento. Há doze abas em português, salvamento automático e manual, testes e instruções de reprodução.

## O que ainda falta

1. Ampliar os seis roteiros para uma rede viária integral com sentidos, obras e restrições validados. Incorporar modelo de elevação, polígonos de lotes, edificações e zoneamento verificados. Confirmar novos imóveis antes de habilitar compra.
2. Permitir mais de uma expedição simultânea, rotas livres por cliente, motoristas com escalas completas, recepção animada independente e fluxos internos nas filiais. As filiais atuais operam por transferência e armazenagem. A estrutura e a equipe desenhadas são representativas.
3. Criar carrocerias específicas para todas as categorias, novas poses e o embarque direto de paletes com empilhadeira. Hoje a empilhadeira alimenta a linha e as caixas entram pela doca individualmente.
4. Aprofundar mercado, crédito, concorrência e custos. Rever a transição tributária, tributação municipal e regras de enquadramento, com validação contábil. Documentos e consequências jurídicas são simulações locais.
5. Validar instalações em sistemas limpos, ampliar testes de longa duração, implementar migrações de partidas, revisar requisitos comerciais e preparar publicação. A versão é de teste, sem integração Steam ou assinatura de código.

## 0.1 • Primeiro galpão

Cena isométrica da Baixada Santista com rua, doca, caminhão, estantes, empilhadeira, esteira e equipe. Controles de câmera, dois destinos, reforço temporário, motor e gestão de lotes. Sem persistência entre sessões.
