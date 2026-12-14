# AQ - Lógica do Preço (indicador)

Indicador de tela em Lua para plataformas de gráfico que aceitam scripts
personalizados, criado por Anderson (Gregory) com a Angel.

## O que ele faz

- Marca bolinhas de padrão no gráfico: Primeiro Registro de Continuação,
  Nova Posição, contagem de confluências (1, 2, 3+) e sinais de
  compra/venda somente com 3 ou mais confluências a favor da tendência.
- Aplica vetos de proteção: dupla posição, candle fechado e trava de região
  (não comprar colado na resistência, nem vender colado no suporte).
- Indicador companheiro de Fibonacci com quatro linhas (38,2 / 50 / 61,8 /
  78,6), verde para região de compra e vermelho para região de venda.

## Arquivos

- `aq-logica-preco-fib30-v2.lua` — indicador principal (só bolinhas).
- `aq-fibonacci.lua` — linhas de Fibonacci do movimento atual.

## Aviso

Ferramenta de estudo e leitura de gráfico. Não promete lucro, não opera
sozinha e não é recomendação de investimento. Teste sempre em conta de
treinamento antes de qualquer uso real.
