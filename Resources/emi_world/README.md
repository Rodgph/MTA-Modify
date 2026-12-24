# EMI — alcance do mundo de 20 × 20 km

Primeira etapa da ramificação **Fluxograma da mineradora** após compilar o cliente e o servidor. O objetivo é descobrir onde podemos colocar terreno e instalações industriais antes de escolher a tecnologia do mapa.

## Repetir a medição

1. Inicie o servidor com `desenvolvimento.conf` e conecte o cliente local.
2. Fique a pé, em terreno seguro, no exterior. Digite `/mapa20` e aguarde cerca de 28 segundos sem se mover. Repita o comando para interromper.
3. Consulte as linhas `emi_world` em `Bin/server/mods/deathmatch/logs/local_server.log`. O teste retorna à posição inicial. Em caso de queda, use `/spawn`.

O recurso usa a dimensão 2026, com plataformas do modelo 3095 em Z = 100. Após 2,5 segundos, o cliente informa posição, distância da câmera e contato com o chão. Para passar, o personagem precisa estar no chão a menos de 3 m do alvo em cada eixo horizontal, com altura entre 99 e 103 m, câmera a menos de 20 m e divergência cliente-servidor inferior a 2 m. A telemetria é de desenvolvimento e depende do relato do cliente.

## Primeira execução em 91bf72f40

O [registro da primeira execução](baseline-91bf72f40.txt) mostra 3 de 11 pontos aprovados. O centro, X = 3.100 e X = 6.000 passaram. Nos quatro extremos e quatro cantos, o cliente chegou às coordenadas horizontais pedidas e caiu. O servidor recebeu −8.192 ou +8.191 nos eixos afetados.

Em `Shared/sdk/net/SyncStructures.h`, a posição compactada de `SPositionSync` usa `SFloatSync<14, 10>`. A escrita limita a parte inteira com sinal exatamente a esse intervalo antes da transmissão. A validação geral de ±100.000 não recupera o valor descartado. Alterar o formato exige coordenar leitor e escritor e garantir compatibilidade de protocolo.

Na segunda execução, cada amostra inclui duas consultas verticais de colisão, uma no alvo e outra 12 m a leste sobre um objeto criado pelo cliente. Consulte `emi_probe` em `Bin/MTA/logs/console.log`. Um resultado `miss` sozinho não distingue ausência de carregamento de uma limitação na consulta de colisão.

## Protocolo local EMI

Recompile cliente e servidor juntos com o script local `.local\compilar.cmd`. O identificador de rede da compilação customizada mudou de 0x4 para 0xE para separar as escalas de posição. Não misture módulos da versão original com os da EMI.

O código compartilhado usa `SFloatSync<15, 9>` nos campos X e Y compactados de 2D e 3D. Cada eixo continua com 24 bits, agora entre −16.384 e +16.383 m em passos de 1/512 m. O formato de baixa precisão usa 16 bits em ±16.384 m com arredondamento ao valor mais próximo. A altura não mudou.

O teste `SPositionSync.World20km` verifica a ida e volta das três representações em ambos os lados do corte antigo e nas bordas. Os 314 testes do cliente passaram.

Na [primeira rodada após recompilar](world20-1.txt), cliente e servidor concordaram nos 11 pontos e as 22 consultas de colisão detectaram plataformas. Foram 10/11 aprovações. No norte (0, 10000), o personagem estava na altura de 101,6 m, mas o cliente informou `ground=false` no instante da amostra.

A [segunda rodada](world20-2.txt) confirmou a falha no mesmo local. O [diagnóstico do piso](floor-before.txt) registrou contato com o objeto 3095, velocidade vertical zero e colisão em 100,555 m, mas a consulta nativa de altura retornou zero. Fora dos limites originais de ±3 km, o cliente agora confirma retornos zero com uma linha vertical de 4 m, ignorando personagens e veículos. Só substitui a altura se encontrar uma superfície.

Na [rodada final](world20-final.txt), os 11 pontos passaram com os critérios originais. As consultas detectaram as 11 plataformas do servidor e as 11 locais. A altura medida ao norte passou a coincidir com a da colisão. Isso valida os pontos amostrados a pé em uma sessão local.

## O que ainda precisa ser medido

- Cruzar os limites de 3 km de carro, com carregamento e descarregamento contínuos de terreno, e repetir com dois jogadores.
- Comparar objetos comuns com o sistema de prédios. A função `CClientBuildingManager::IsValidPosition` testa ±3.000 em X e Y. O gerenciador de água também usa esse intervalo em várias operações. Aumentar uma constante isolada não valida os índices internos.
- Medir FPS, memória, colisão, radar e navegação antes de distribuir as regiões produtivas.
- Para o primeiro circuito econômico, ligar a importação de máquinas à extração na mineradora, remuneração do funcionário, estoque da empresa e escolha entre entrega à indústria local e exportação pelo porto.
