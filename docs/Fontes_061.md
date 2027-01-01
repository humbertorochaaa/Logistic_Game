# Atlas da Baixada Santista

O jogo utiliza dados para simulação. As bases são independentes do código do jogo.

- **Vias e trajetos** © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), via [Geofabrik Sudeste](https://download.geofabrik.de/south-america/brazil/sudeste.html). A base derivada de vias, acessos e rotas está disponível em data/atlas61 sob [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Os arquivos são JSON em Gzip, com as coordenadas em metros no sistema local definido em tools/atlas61.py. Acompanham a base os programas de preparação e conversão.
- **Altitudes** [Mapzen Terrain Tiles](https://registry.opendata.aws/terrain-tiles/), formato Terrarium, nível 11, [créditos das fontes](https://github.com/tilezen/joerd/blob/master/docs/attribution.md). Inclui dados SRTM da NASA. O jogo reamostra a superfície para células de 70 metros, em metros inteiros, e representa o mar no nível zero.
- **Ambiente** [ZEEC da Baixada Santista, SEMIL/SP](https://semil.sp.gov.br/sma/gerco/), Decreto 58.996/2013. [CNUC, Ministério do Meio Ambiente e Mudança do Clima](https://dados.mma.gov.br/dataset/unidadesdeconservacao/resource/6ba9a557-87e8-4882-acb7-b3e0f0ea192d), polígonos de agosto de 2025. Cada base tem sua própria camada. A visualização generaliza os contornos e mostra uma zona de cada tipo por célula. Os vetores mantêm sobreposições.
- **Balsas** [Santos–Guarujá](https://acquavias.com.br/santos-guaruja/) e [Bertioga–Guarujá](https://acquavias.com.br/bertioga-guaruja/). [Terminais de referência, edital DH 11/2023](https://semil.sp.gov.br/editais/wp-content/uploads/sites/7/2023/10/Edital-11-2023-DH-servicos-continuos-participacao-ampla-26-04-2023.pdf). Rampas ajustadas à malha viária. Dados consultados em 01/01/2027.

O recorte não serve para navegação, licenciamento ou planejamento de transporte real.
