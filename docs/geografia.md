# Baixada Santista • 0.6.0

A [nota de versão](Atualizacao_060.md) detalha o catálogo regional, as fontes e os limites da simulação. Os contornos municipais seguem o [recorte histórico de Luiz Pedone com dados do IBGE](Licenca_IBGE_Pedone.md). Cubatão agora tem um galpão industrial fictício, clientes e acesso por corredores simplificados. O cadastro de imóveis reais abaixo permanece como referência histórica.

## Acessos da carreira • 0.4.0

Quatro imóveis da malha existente permitem compra ou locação. A carreira abre a estrutura vazia em qualquer um deles. Estabelecimentos fictícios atendem em vértices de vias existentes, com símbolos de atividade. O cálculo da viagem usa apenas as ligações do grafo. A frota respeita as restrições de peso definidas na simulação. A localização de cada firma e o traçado das ruas são aproximados.

## Cubatão

O cadastro de expansão considera a planície industrial, as encostas da Serra do Mar e os corredores da Anchieta e da Cônego Domênico Rangoni. O mapa atual não inclui o grafo industrial completo, relevo topográfico nem acessos verificados a cada pátio. Os contratos de Cubatão ficam bloqueados mesmo no nível 5.

| Código | Referência pública | Tratamento |
| --- | --- | --- |
| CB-01 | [Avenida Nove de Abril, 1783](https://www.chavesnamao.com.br/imovel/galpao-para-alugar-com-garagem-sp-cubatao-centro-1580m2-RS39500/id-14833249/) | Centro, referência de 650 m² |
| CB-02 | [Rua José Maria Ruivo](https://deztop.com/br/imovel/279066683/galpao-deposito-casqueiro-cubatao-sp) | Casqueiro, 435 m² construídos no descritivo. A ficha também registra outra área. Número e dimensões pendentes de conferência |

Os anúncios servem de referência física. O jogo não afirma que os imóveis estejam disponíveis ou licenciados para o uso simulado.

---

## Referência das edições anteriores e do turno clássico

# Base geográfica e catálogo de imóveis • 0.2.1

## O que está no jogo

O arquivo `data/baixada.json` contém dois polígonos municipais, 21 sequências de vias, dez rótulos de bairros e sete fichas de imóveis. Há 44 nós e 48 trechos. Os seis roteiros partem do Macuco e percorrem os trechos calculados para cada uma das duas paradas. A seleção muda o percurso, o tempo e o combustível. A tabela registra as distâncias de ida do modelo. Os pontos dos destinatários são escolhas de simulação sobre os logradouros. Não identificam clientes reais. **Não use para navegação.**

| Cidade | Roteiro | Primeira parada | Segunda parada | Ida |
| --- | --- | --- | --- | ---: |
| Santos | Gonzaga | Av. Ana Costa | Av. Vicente de Carvalho | 4,36 km |
| Santos | Vila Mathias | Av. Conselheiro Nébias | Rua da Constituição | 4,03 km |
| Santos | Embaré | Av. Siqueira Campos | Av. Bartolomeu de Gusmão | 3,15 km |
| São Vicente | Centro | Av. Presidente Wilson | Rua José Bonifácio | 9,26 km |
| São Vicente | Frei Gaspar | Rua Frei Gaspar | Rua Frei Gaspar, trecho seguinte | 9,85 km |
| São Vicente | Cidade Náutica | Rua Frei Gaspar | Rua Frei Gaspar, próximo ao CD | 13,01 km |

A versão 0.2.1 combina referências da malha existente. A quantidade de ruas mapeadas permanece a mesma. Em remessa de uma só caixa, há uma entrega no ponto final. O algoritmo não troca a rua de um documento autorizado. Uma viagem iniciada na versão 0.2.0 mantém o trajeto anterior até o retorno.

Os limites simplificados vieram da [malha de São Paulo, geodata-br](https://raw.githubusercontent.com/tbrugz/geodata-br/master/geojson/geojs-35-mun.json), feições 3548500 e 3551009. O [repositório identifica o IBGE como origem e CC0 1.0 como dedicação](https://github.com/tbrugz/geodata-br/blob/master/README.md). A versão local arredonda coordenadas a seis casas. Não é uma planta cadastral recente. As geometrias menores, as curvas e a costa perdem detalhe.

Cada longitude e latitude vira um ponto métrico em torno de −46,36°, −23,96°. Usamos 101.780 m por grau horizontal e 110.760 m por grau vertical, com sul para baixo. O grafo liga referências de logradouros por trechos retos, com interseções aproximadas. Nomes e pontos de rua são fatos consultados nas referências abaixo. A geometria das ligações foi desenhada para o jogo. Os nós coincidentes compartilham coordenadas inteiras. A busca de menor distância usa Dijkstra. A malha compacta fica na memória, enquanto a câmera seleciona setores de 800 m com cache de 64 chaves. O desenho e os riscos usam a semente 3548500. O nível de detalhe controla nomes e pictogramas. O cálculo liga a origem à primeira parada e, em seguida, à segunda. O caminho de volta é o inverso da ida. Sentidos únicos e restrições locais ainda precisam de validação.

O [Monte Serrat](https://www.turismosantos.com.br/pt-br/noticias/cidade-em-dez-passeios-imperdiveis) aparece com a cota de 157 m. Os anéis verdes indicam morros de maneira esquemática. As faixas de água e areia remetem aos canais e à orla. Não foi importado modelo digital de elevação. Os prédios pequenos são símbolos de urbanização. Não são parcelas reais. O [acervo municipal](https://www.santos.sp.gov.br/?q=institucional%2Fmapas-de-santos) orientou a distinção entre área insular, continental e setores especiais. As leis urbanísticas e autorizações de obras não foram vetorizadas. Sentidos, limites de velocidade, semáforos, bloqueios, radares e restrições de porte são parâmetros lúdicos. Não afirmam condições reais de tráfego ou segurança.

## Critério para imóveis

A pesquisa encontrou anúncios com logradouro, número, bairro e descrição explícita de galpão. Foram aproveitados fatos de identificação física, sem fotos, marcas, preços pedidos ou contatos. A localização do marcador é uma referência aproximada da rua, não o centro medido do terreno. Um anúncio não comprova disponibilidade atual, regularidade, acesso de caminhão ou propriedade. Os dados comerciais, capacidades, contratos e admissibilidade no jogo são fictícios.

| ID | Evidência do uso | Decisão |
| --- | --- | --- |
| ST-01 | [Almirante Tamandaré, 253](https://www.chavesnamao.com.br/imovel/galpao-para-alugar-com-garagem-sp-santos-macuco-305m2-RS12000/id-42890438/), 305 m² úteis, galpão de esquina | Base alugada com opção de compra. Terreno estimado em 380 m². |
| ST-02 | [Luiza Macuco, 179](https://www.chavesnamao.com.br/imovel/galpao-para-alugar-sp-santos-vila-mathias-250m2-RS4000/id-49139048/), 210 m² úteis em 250 m² totais | Aluguel e posterior opção de compra. |
| SV-01 | [José Bonifácio, 349](https://www.chavesnamao.com.br/imovel/galpao-para-alugar-sp-sao-vicente-centro-650m2-RS35000/id-40798667/), cerca de 745 m² incluindo mezanino | Compra simulada. A área construída excede a área do terreno por causa do mezanino. Sem expansão horizontal. |
| SV-02 | [Frei Gaspar, 3909](https://www.chavesnamao.com.br/imovel/galpao-para-alugar-com-garagem-sp-sao-vicente-cidade-nautica-300m2-RS6000/id-48408748/), 270 m² no térreo, 11,5 × 23,5 m | Aluguel. |
| ST-03 | [Constituição, 307](https://www.chavesnamao.com.br/imovel/galpao-para-alugar-sp-santos-paqueta-400m2-RS8000/id-38435947/), loja e galpão | Ocupado. Compra bloqueada. |
| SV-03 | [Augusto Severo, 986](https://www.chavesnamao.com.br/imovel/galpao-para-alugar-sp-sao-vicente-parque-sao-vicente-RS2500/id-46965952/), descrição estrutural insuficiente | Indisponível. |
| ST-04 | [Armazém 12-A, planta da autoridade portuária](https://intranet.portodesantos.com.br/docpublico/servidao/servidao_77_0.pdf#page=31) | Acesso restrito. Sem coordenada comercial e sem negociação. |

Na ausência de medidas, o jogo estima a largura pela raiz de 62% da área e calcula a profundidade pelo quociente. Os valores totais dos anúncios servem como aproximação da área do lote. A capacidade é de dois volumes por metro quadrado mais equipamentos. O número de docas, o envelope de construção e o acesso são estimativas. A expansão consome 20 m² por etapa e só ocorre em unidade própria, dentro do espaço livre estimado. O catálogo é parcial. Antes de publicar comercialmente, conferir as parcelas e as licenças municipais de cada endereço.

## Importação adicional

O ambiente de compilação não conseguiu resolver os servidores do Overpass e Geofabrik. A versão distribuída não inclui um extrato OSM integral. O utilitário opcional `node tools/importar.mjs recorte.geojson` recebe um GeoJSON local com propriedades simples de OSM, filtra as feições internas e escreve setores em `data/osm/`. A opção `--teste` verifica descarte de dados privados e de elementos fora dos municípios. A lista de saída contém apenas classe, nome de via com prefixo reconhecido, geometria, sentido, restrição de pesado e velocidade. Os polígonos não liberam propriedades automaticamente. O visualizador lê os setores adicionais sob demanda, limitando a memória a 32 setores. A camada opcional é visual e não substitui o grafo jogável. Os nomes de vias importados exigem revisão humana antes de distribuir.

Se o desenvolvedor adicionar dados do [OpenStreetMap](https://www.openstreetmap.org/copyright), deve manter © OpenStreetMap contributors, a indicação ODbL 1.0 e as obrigações de acesso à base derivada. Ver também [Geofabrik Sudeste](https://download.geofabrik.de/south-america/brazil/sudeste/).

## Referências de posição por logradouro

Consultas de 30/12/2026. Os pontos de CEP podem variar ao longo de uma mesma rua.

- Rua José Bonifácio — [Centro de São Vicente](https://cepeddd.com/sp/sao-vicente/bairros/centro/ruas/rua-jose-bonifacio)
- Rua Luiza Macuco Vila Mathias Santos — [ponto 1](https://paginaamarela.com.br/endereco/rua-luiza-macuco/santos/sp), [ponto 2](https://painelcep.com/sp/santos/santos/rua-luiza-macuco)
- Rua Almirante Tamandaré Macuco 253 Santos — [ponto 1](https://www.ruacep.com.br/sp/santos/macuco/11015250-rua-almirante-tamandare/), [ponto 2](https://guiamapa.com/sp/santos/macuco/rua-almirante-tamandare)
- Rua da Constituição Paquetá Santos — [ponto 1](https://www.cepbusca.com.br/cep/11015-471), [ponto 2](https://www.cepbusca.com.br/cep/11015-470)
- Rua Frei Gaspar Cidade Náutica Sao Vicente 3909 — [ponto 1](https://www.cepbusca.com.br/cep/11350-000), [ponto 2](https://www.ruacep.com.br/sp/sao-vicente/cidade-nautica/11350000-rua-frei-gaspar/)
- Avenida Ana Costa Vila Matias Santos — [ponto 1](https://paginaamarela.com.br/endereco/avenida-ana-costa/santos/sp), [ponto 2](https://www.ruacep.com.br/sp/santos/vila-mathias/11060000-avenida-ana-costa/)
- Avenida Ana Costa Gonzaga Santos — [ponto 1](https://www.cepbusca.com.br/cep/11060-002), [ponto 2](https://www.ruacep.com.br/sp/santos/gonzaga/11060001-avenida-ana-costa/)
- Itarare Avenida Manoel da Nobrega São Vicente — [ponto 1](https://guiamapa.com/sp/sao-vicente/itarare/avenida-manoel-da-nobrega), [ponto 2](https://cepeddd.com/sp/sao-vicente/bairros/itarare/ruas)
- Avenida Presidente Wilson Santos José Menino — [ponto 1](https://site.buscarcep.com.br/endereco/11065917), [ponto 2](https://www.cepbusca.com.br/cep/11065-201)
- Avenida Antônio Rodrigues Boa Vista São Vicente — [ponto 1](https://www.ruacep.com.br/sp/sao-vicente/centro/11320410-avenida-antonio-rodrigues/), [ponto 2](https://cepeddd.com/sp/sao-vicente/bairros/centro/ruas/avenida-antonio-rodrigues)
- Avenida Presidente Wilson São Vicente Itarare — [ponto 1](https://www.ruacep.com.br/sp/sao-vicente/itarare/11320001-avenida-presidente-wilson/), [ponto 2](https://paginaamarela.com.br/endereco/avenida-presidente-wilson/sao-vicente/sp)
- Avenida Presidente Wilson São Vicente Centro — [ponto 1](https://paginaamarela.com.br/endereco/avenida-presidente-wilson/sao-vicente/sp), [ponto 2](https://www.ruacep.com.br/sp/sao-vicente/centro/11320000-avenida-presidente-wilson/)
- Avenida Senador Feijó Vila Mathias Santos — [ponto 1](https://www.ruacep.com.br/sp/santos/vila-mathias/11015504-avenida-senador-feijo/), [ponto 2](https://cepeddd.com/sp/santos/bairros/vila-mathias/ruas/avenida-senador-feijo)
- Avenida Conselheiro Nébias Santos Boqueirão — [ponto 1](https://site.buscarcep.com.br/endereco/11045003), [ponto 2](https://cep.guiamais.com.br/cep/11045912)
- Avenida Vicente de Carvalho Boqueirão Santos — [ponto 1](https://paginaamarela.com.br/endereco/avenida-vicente-de-carvalho/santos/sp), [ponto 2](https://www.ruacep.com.br/sp/santos/boqueirao/11045500-avenida-vicente-de-carvalho/)
- Avenida Bernardino de Campos Santos Campo Grande — [ponto 1](https://painelcep.com/sp/santos/campo-grande/avenida-bernardino-de-campos), [ponto 2](https://www.cepbusca.com.br/cep/11065-003)
- Avenida Pinheiro Machado Santos Marapé — [ponto 1](https://www.cepbusca.com.br/cep/11075-001), [ponto 2](https://www.cepbusca.com.br/cep/11075-000)
- Rua Carvalho de Mendonça Campo Grande Santos — [ponto 1](https://cepeddd.com/sp/santos/bairros/campo-grande/ruas/rua-carvalho-de-mendonca), [ponto 2](https://www.santos.sp.gov.br/?q=node%2F165575)
- Avenida Francisco Glicério Santos Pompeia — [ponto 1](https://busmaps.com/pt-BR/brazil/city/Santos-3449433/public_transportation-street-Avenida-General-Francisco-Glycerio_177677080993414), [ponto 2](https://busmaps.com/en/brazil/city/Santos-3449433/public_transportation-street-Avenida-General-Francisco-Glic%C3%A9rio_249525266432520)
- Avenida General Francisco Glicério Gonzaga Santos — [ponto 1](https://paginaamarela.com.br/endereco/avenida-general-francisco-glycerio/santos/sp), [ponto 2](https://busmaps.com/en/brazil/city/Santos-3449433/public_transportation-street-Avenida-General-Francisco-Glic%C3%A9rio_249525266432520)
- Avenida Afonso Pena Macuco Santos — [ponto 1](https://www.ruacep.com.br/sp/santos/macuco/11020001-avenida-affonso-penna/), [ponto 2](https://site.buscarcep.com.br/endereco/11025903)
- Avenida Siqueira Campos Santos Embaré — [ponto 1](https://busmaps.com/pt-BR/brazil/city/Santos-3449433/public_transportation-street-Avenida-Siqueira-Campos_84098527562235), [ponto 2](https://www.cepbusca.com.br/cep/11045-201)
- Avenida Bartolomeu de Gusmão Santos Embaré — [ponto 1](https://cepeddd.com/sp/santos/bairros/embare/ruas/avenida-bartholomeu-de-gusmao), [ponto 2](https://cepeddd.com/sp/santos/bairros/embare/ruas)
- Rua Frei Gaspar centro São Vicente — [ponto 1](https://cepeddd.com/sp/sao-vicente/bairros/centro/ruas/rua-frei-gaspar), [ponto 2](https://painelcep.com/sp/sao-vicente/centro/rua-frei-gaspar)
- Rua Frei Gaspar parque Sao Vicente — [ponto 1](https://cepeddd.com/sp/sao-vicente/bairros/parque-sao-vicente/ruas/rua-frei-gaspar), [ponto 2](https://www.cepbusca.com.br/cep/11340-000)
- Avenida Presidente Wilson São Vicente Gonzaguinha — [ponto 1](https://cepeddd.com/sp/sao-vicente/bairros/boa-vista/ruas/avenida-presidente-wilson), [ponto 2](https://www.ruacep.com.br/sp/sao-vicente/centro/11320000-avenida-presidente-wilson/)
- Av Doutor Augusto Severo Parque Sao Vicente — [ponto 1](https://www.ruacep.com.br/sp/sao-vicente/parque-sao-vicente/11360300-avenida-doutor-augusto-severo/), [ponto 2](https://guiamapa.com/sp/sao-vicente/parque-sao-vicente/avenida-doutor-augusto-severo)
- Avenida São Francisco Centro Santos — [ponto 1](https://paginaamarela.com.br/endereco/avenida-sao-francisco/santos/sp), [ponto 2](https://painelcep.com/sp/santos/santos/avenida-sao-francisco)
- Avenida Senador Pinheiro Machado Santos José Menino — [ponto 1](https://site.buscarcep.com.br/endereco/11075902), [ponto 2](https://site.buscarcep.com.br/endereco/11065605)
