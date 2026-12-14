-- AQ - Fibonacci Logica do Preco
-- Novo indicador, feito pela Angel, com base no curso Lógica do Preço (Guizera, 34 aulas).
-- O QUE ELE FAZ:
-- Traça as linhas de Fibonacci do movimento atual, do ponto mais baixo ao
-- ponto mais alto dos últimos 30 candles (janela ajustável no input).
-- Quando aparece um topo novo ou um fundo novo, as linhas se atualizam
-- sozinhas, sempre no movimento mais atual.
-- COMO LER (lógica do curso — cada linha é uma DEFESA, igual às defesas do curso):
-- QUATRO linhas de retração (38.2 / 50 / 61.8 / 78.6). 61.8% é a retração
-- mais forte: se o preço trava nela com o corpo e volta, é retração e o
-- movimento principal continua. 38.2% e 50% são as retrações mais comuns:
-- travou nelas com o corpo, mesma leitura. Se o corpo FECHAR além da
-- 61.8%, a retração está funda e o movimento pode estar virando. Se fechar
-- além da 78.6%, o movimento provavelmente acabou.
-- NOVA ALTA / NOVA BAIXA: quando o preço rompe o topo ou o fundo dos últimos
-- 30 candles, o Fibonacci inteiro se redesenha a partir do novo extremo.
-- CORES — regra do curso, simples assim (pedido do Anderson, 09/12):
-- verde #00E676 = região de COMPRA; vermelho #FF1744 = região de VENDA.
-- Na perna de alta, as quatro linhas ficam verdes (região de compra);
-- na perna de baixa ficam vermelhas (região de venda). A cor muda
-- sozinha quando a perna vira.
-- SIGLAS E BOLINHAS: não tem — aqui é SÓ as linhas de Fibonacci (pedido
-- dele, 09/12 11:49). As bolinhas ficam só no indicador antigo (PR, CM, RT,
-- NVA, NVB, contagem, COMPRA/VENDA). Cada linha se identifica pelo nome
-- na legenda do indicador (ex.: "Fib 61.8% compra") e pela cor.
-- Nada aqui promete lucro; é a lógica do curso aplicada no código.
instrument {
name="AQ - Fibonacci Logica do Preco",
short_name="AQ-FIB-LP",
overlay=true
}
janela=input(30,"Janela Candles",input.integer,10,120)
-- Topo e fundo da janela (últimos `janela` candles, incluindo o atual)
local topo=high
local fundo=low
local topo_idx=0
local fundo_idx=0
for k=1,janela-1 do
  if high[k] and high[k] > topo then topo=high[k] topo_idx=k end
  if low[k] and low[k] < fundo then fundo=low[k] fundo_idx=k end
end
-- Direção do movimento: topo mais recente que o fundo = perna de alta
local perna_alta=topo_idx < fundo_idx
local amp=topo - fundo
if amp<=0 then amp=close*0.001 end
-- Níveis de retração (0% no início do movimento, 100% no fim)
local function niv(p)
  if perna_alta then return topo - p*amp else return fundo + p*amp end
end
local l382=niv(0.382)
local l50=niv(0.5)
local l618=niv(0.618)
local l786=niv(0.786)
s382,s50,s618,s786=make_series(),make_series(),make_series(),make_series()
s382:set(l382)
s50:set(l50)
s618:set(l618)
s786:set(l786)
-- Quatro linhas de retração. Verde = região de compra, vermelho = região
-- de venda. As quatro seguem a cor da perna.
-- (Padrão usado no outro indicador: série condicional ou `na`, cor fixa.)
plot((perna_alta and s382) or na,"Fib 38.2% compra","#00E676",2)
plot(((not perna_alta) and s382) or na,"Fib 38.2% venda","#FF1744",2)
plot((perna_alta and s50) or na,"Fib 50% compra","#00E676",2)
plot(((not perna_alta) and s50) or na,"Fib 50% venda","#FF1744",2)
plot((perna_alta and s618) or na,"Fib 61.8% compra","#00E676",2)
plot(((not perna_alta) and s618) or na,"Fib 61.8% venda","#FF1744",2)
plot((perna_alta and s786) or na,"Fib 78.6% compra","#00E676",2)
plot(((not perna_alta) and s786) or na,"Fib 78.6% venda","#FF1744",2)
-- Fim: só linhas. As bolinhas (PR, NVA, NVB e o resto) ficam no outro
-- indicador, o AQ-LP-FIB30 v2.
