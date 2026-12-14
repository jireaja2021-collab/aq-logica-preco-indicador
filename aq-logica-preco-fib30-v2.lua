-- AQ - Logica do Preco Fib 30 v2
-- Melhorado pela Angel com base no curso Lógica do Preço (Guizera, 34 aulas)
-- e na ficha do Primeiro Registro de Continuação (decisão do Anderson, 23/11/2026).
-- O QUE MUDOU NA V2:
-- 1) SÓ BOLINHAS (mudança 09/12 11:44, pedido dele): o indicador antigo não
--    desenha mais nenhuma linha — nem as 2 de defesa, nem a média. Só as
--    bolinhas e as setas (PR, CM, RT, NVA, NVB, contagem 1/2/3+, COMPRA/
--    VENDA, AGUARDE). As linhas do gráfico agora são só as do Fibonacci,
--    no outro indicador. A lógica das defesas continua igual por dentro.
-- 2) CORES VÍVIDAS: verde vivo #00E676 no suporte, vermelho vivo #FF1744 na
--    resistência, espessura 2.
-- 3) RT (Retirada de Pavio) com a regra do curso (Aula 28): alinhamento PRECISO
--    de ponta de pavio com ponta de pavio de outra região, e NENHUM corpo de
--    vela no meio. Pavio de vela no meio não atrapalha; corpo no meio CANCELA
--    a bolinha amarela — ela não pode ficar pintada. E EM PARZINHO: só o 2º,
--    4º ou 6º pavio da linha pinta; o 1º e o 3º ficam pendentes.
-- 4) Tendência macro (média de 20): sinal só a favor da tendência.
-- 5) Julgamento do Primeiro Registro de Continuação: a vela contrária é FRACA
--    quando NÃO engolfa a anterior e NÃO rompe as defesas; se engolfar ou romper,
--    o padrão cancela (mudança de polaridade).
-- 6) Confluências novas: canal da Vela de Força, Exaustão e Pressão de cores
--    iguais, somadas à contagem de defesas empilhadas (mínimo 3, Aula 8).
-- 7) Vetos do curso: Dupla Posição, Candle Fechado, Nova Alta/Baixa contra e
--    trava da região (nunca comprar colado na resistência, nem vender colado
--    no suporte).
-- 8) Retirada de pavio: só apaga a defesa do nível quando a RT é válida (a
--    mesma regra da bolinha amarela). Sem RT válida, nada se apaga.
-- 9) SÓ BOLINHAS (09/12 11:44, pedido dele): as linhas de defesa e a média
--    defesa não desenham mais nada — o gráfico ficou poluído com as linhas
--    dos dois indicadores juntos. Aqui ficam só as bolinhas (PR, CM, RT,
--    NVA, NVB, contagem 1/2/3+, COMPRA/VENDA, AGUARDE); as linhas do
--    gráfico agora são só as do Fibonacci, no outro indicador. A média
--    de 20 continua calculada porque a tendência usa ela; só não desenha.
-- 10) SINAL 3C (Aula 8, soma de confluências): bolinha "3+" quando o preço
--    termina travado na linha com 3 ou mais confluências somadas, a favor
--    da tendência e sem veto. Gatilho do curso para a próxima vela; não
--    depende do padrão PR. CONTAGEM VISÍVEL (09/12): na vela que testa a
--    linha, a bolinha mostra a quantidade — cinza "1", amarela "2",
--    verde/vermelha "3+". COMPRA/VENDA só a partir de 3; antes disso só
--    a contagem, sem sinal. Os sinais antigos continuam iguais.
-- O sinal continua sendo: PR de Continuação + 3 confluências a favor.
-- Nada aqui promete lucro; é a lógica do curso aplicada no código.
instrument {
name="AQ - Logica do Preco Fib 30 v2",
short_name="AQ-LP-FIB30-v2",
overlay=true
}
janela=input(30,"Janela Candles",input.integer,10,120)
min_sig=input(3,"Min Confluencias Sinal",input.integer,2,6)
zone_pct=input(25,"Largura Zona (% vela)",input.integer,5,60)
wait_all=input(0,"Aguarde em neutro (0/1)",input.integer,0,1)
show_sig=input(1,"Mostrar Siglas PR/CM/RT/NVA (0/1)",input.integer,0,1)
trend_len=input(20,"Periodo Media Tendencia",input.integer,5,60)
use_vetos=input(1,"Usar Vetos do Curso (0/1)",input.integer,0,1)
v_range=high - low
v_corpo=((close - open) >=0) and (close - open) or (open - close)
b_doji=(v_range <=0) or (v_corpo <=(v_range * 0.08))
b_alta=(close > open) and (not b_doji)
b_baixa=(close < open) and (not b_doji)
local topo_atual=high > max(open,close)
local fundo_atual=low < min(open,close)
local rng_base=(v_range > 0) and v_range or (close * 0.001)
local ztol=rng_base * (zone_pct / 100)
local eps=rng_base * 0.01
local tol=rng_base * 0.05
local function perto(a,b,t) local d=(a - b >=0) and (a - b) or (b - a) return d <= t end
-- Tendência macro: média simples e preço acima/abaixo dela (Aula: sinal só a favor da tendência)
local soma=close
for i=1,trend_len-1 do soma=soma+close[i] end
local media=soma / trend_len
local soma_ant=close[1]
for i=2,trend_len do soma_ant=soma_ant+close[i] end
local media_ant=soma_ant / trend_len
local tend_alta=(close > media) and (media >= media_ant)
local tend_baixa=(close < media) and (media <= media_ant)
-- RT (Retirada de Pavio) — regra do curso (Aula 28), precisa:
-- 1) A ponta do pavio atual tem que alinhar com a ponta do pavio de outra
--    vela da região (ponta com ponta; tolerância de 1% da MENOR vela das
--    duas, para uma vela atual grande não afrouxar o alinhamento).
-- 2) NENHUM corpo de vela pode estar no meio do caminho: se o corpo de
--    qualquer vela entre as duas alcançar o nível do alinhamento, a RT
--    CANCELA e a bolinha amarela não pinta. Pavio no meio não atrapalha.
-- 3) EM PARZINHO (Aula 28): numa linha com vários pavios em simetria, a
--    retirada é do 1º com o 2º, do 3º com o 4º... A vela atual só pinta a
--    bolinha se ela for o 2º, 4º ou 6º pavio da linha (número ÍMPAR de
--    pavios válidos antes dela). Se for o 1º ou o 3º, ela fica pendente
--    e NÃO pinta — era isso que pintava bolinha demais no gráfico.
local function corpo_bloqueia_topo(nivel, ate_k, tol)
  for j=1, ate_k-1 do
    if max(open[j],close[j]) >= nivel - tol then return true end
  end
  return false
end
local function corpo_bloqueia_fundo(nivel, ate_k, tol)
  for j=1, ate_k-1 do
    if min(open[j],close[j]) <= nivel + tol then return true end
  end
  return false
end
local rt_topo=false
local rt_fundo=false
if topo_atual then
  local n=0
  for k=1,9 do
    if high[k] and low[k] and close[k] and open[k] then
      local rk=high[k]-low[k]
      if rk<=0 then rk=close[k]*0.001 end
      local ek=((rng_base < rk) and rng_base or rk) * 0.01
      if high[k] > max(open[k],close[k]) and perto(high,high[k],ek) and (not corpo_bloqueia_topo(high,k,ek)) then n=n+1 end
    end
  end
  if (n % 2)==1 then rt_topo=true end
end
if fundo_atual then
  local n=0
  for k=1,9 do
    if high[k] and low[k] and close[k] and open[k] then
      local rk=high[k]-low[k]
      if rk<=0 then rk=close[k]*0.001 end
      local ek=((rng_base < rk) and rng_base or rk) * 0.01
      if low[k] < min(open[k],close[k]) and perto(low,low[k],ek) and (not corpo_bloqueia_fundo(low,k,ek)) then n=n+1 end
    end
  end
  if (n % 2)==1 then rt_fundo=true end
end
local pr_c=b_alta and (close[1] < open[1])
local pr_v=b_baixa and (close[1] > open[1])
local sem_pab_c=(not fundo_atual) or rt_fundo
local sem_pab_v=(not topo_atual) or rt_topo
local cm_c=b_alta and sem_pab_c
local cm_v=b_baixa and sem_pab_v
local prev_pfc=high[1] > max(open[1],close[1])
local prev_pfv=low[1] < min(open[1],close[1])
local td_c=b_alta and (close[1] > open[1]) and (not (prev_pfc and fundo_atual and (not rt_fundo)))
local td_v=b_baixa and (close[1] < open[1]) and (not (prev_pfv and topo_atual and (not rt_topo)))
local M=16
sv,sp,sba={},{},{}
for i=1,M do
sv[i],sp[i],sba[i]=make_series(),make_series(),make_series()
end
np_prev=make_series()
local is_np=(np_prev[1]==1)
local pool={}
for i=1,M do
local pv=sv[i][1]
local pp=sp[i][1]
local pba=sba[i][1]
if pv and (pv==pv) and (pv > 0) and pp and pba then
local brk=pba
while brk >=10 do brk=brk - 10 end
local age=(pba - brk) / 10 + 1
if age < janela and brk < 2 then
pool[i]={ v=pv,p=pp,b=brk,a=age }
else
pool[i]={ v=0,p=0,b=0,a=0 }
end
else
pool[i]={ v=0,p=0,b=0,a=0 }
end
end
local best_buy_cnt,best_sell_cnt=0,0
for i=1,M do
local d=pool[i]
if d.v > 0 then
local lv=d.v
if b_baixa and d.p==1 and low <=lv + ztol and close >=lv - eps then
local c_z=0
for j=1,M do
local dj=pool[j]
if dj.v > 0 and dj.p==1 and ((dj.v - lv >=0 and dj.v - lv or lv - dj.v) <=ztol) then
c_z=c_z + 1
end
end
if c_z > best_buy_cnt then best_buy_cnt=c_z end
elseif b_alta and d.p==-1 and high >=lv - ztol and close <=lv + eps then
local c_z=0
for j=1,M do
local dj=pool[j]
if dj.v > 0 and dj.p==-1 and ((dj.v - lv >=0 and dj.v - lv or lv - dj.v) <=ztol) then
c_z=c_z + 1
end
end
if c_z > best_sell_cnt then best_sell_cnt=c_z end
end
end
end
local broke_np=false
for i=1,M do
local d=pool[i]
if d.v > 0 then
local br=false
if d.p==1 and close < d.v - eps then
d.b=d.b + 1
d.p=-1
br=true
elseif d.p==-1 and close > d.v + eps then
d.b=d.b + 1
d.p=1
br=true
end
local diff_c=(close - d.v >=0) and (close - d.v) or (d.v - close)
if br or (diff_c <=eps) then broke_np=true end
if d.b >=2 then d.v=0 end
end
end
if broke_np then np_prev:set(1) else np_prev:set(0) end
-- Retirada de pavio (Aula 28): só apaga a defesa do nível quando a RT é
-- válida (alinhamento preciso, sem corpo no meio). Sem RT válida, nada se apaga.
local ret_nivel=0
if rt_topo then ret_nivel=high
elseif rt_fundo then ret_nivel=low end
if ret_nivel > 0 then
for i=1,M do
local d=pool[i]
if d.v > 0 and perto(d.v,ret_nivel,tol) then d.v=0 end
end
end
local function ins_def(val,pol)
if (not val) or (val <=0) then return end
local slot_idx,max_age=1,-1
for i=1,M do
if pool[i].v <=0 then slot_idx=i break end
if pool[i].a > max_age then max_age=pool[i].a slot_idx=i end
end
pool[slot_idx]={ v=val,p=pol,b=0,a=0 }
end
if pr_c then
ins_def(open,1)
if fundo_atual and (not rt_fundo) then ins_def(low,1) end
end
if pr_v then
ins_def(open,-1)
if topo_atual and (not rt_topo) then ins_def(high,-1) end
end
if cm_c then ins_def(open,1) end
if cm_v then ins_def(open,-1) end
if td_c then ins_def(open,1) end
if td_v then ins_def(open,-1) end
if is_np and b_alta then ins_def(open,1) end
if is_np and b_baixa then ins_def(open,-1) end
for i=1,M do
local d=pool[i]
sv[i]:set(d.v)
sp[i]:set(d.p)
sba[i]:set(d.a * 10 + d.b)
end
local sups,ress={},{}
for i=1,M do
local d=pool[i]
if d.v > 0 then
if d.p==1 then sups[#sups + 1]=d.v
elseif d.p==-1 then ress[#ress + 1]=d.v end
end
end
local function av(x) return (x >=0) and x or -x end
local function sort_near(arr)
for i=1,#arr - 1 do
for j=i + 1,#arr do
if av(arr[j] - close) < av(arr[i] - close) then
arr[i],arr[j]=arr[j],arr[i]
end
end
end
end
sort_near(sups)
sort_near(ress)
-- SÓ AS DUAS LINHAS ATUAIS: a defesa mais próxima do preço de cada lado.
-- A linha é reta e contínua (o valor se mantém vela após vela) e se RENOVA
-- quando uma defesa mais atual vira a mais próxima; a linha antiga some.
local sup_atual=sups[1]
local res_atual=ress[1]
s1=make_series()
r1=make_series()
if sup_atual then s1:set(sup_atual) else s1:set(s1[1]) end
if res_atual then r1:set(res_atual) else r1:set(r1[1]) end
-- (A média defesa e a banda dela foram removidas em 09/12 11:44 junto com
-- as linhas: só as bolinhas desenham agora. A média de 20 segue calculada
-- para a tendência.)
-- Canal da Vela de Força (Aulas 12-13): corpo grande que rompe com o corpo e
-- é a favor da operação. Morre quando um corpo fecha além da abertura dela.
local vf_c=b_alta and (v_corpo >= v_range * 0.7) and (close > high[1]) and (close[1] < open[1])
local vf_v=b_baixa and (v_corpo >= v_range * 0.7) and (close < low[1]) and (close[1] > open[1])
canal_c_s=make_series()
canal_v_s=make_series()
local cc_vivo=false
local cv_vivo=false
local cc_prev=canal_c_s[1]
local cv_prev=canal_v_s[1]
if vf_c then canal_c_s:set(open) cc_vivo=true
elseif cc_prev and cc_prev > 0 and close < cc_prev then canal_c_s:set(0)
elseif cc_prev then canal_c_s:set(cc_prev) cc_vivo=(cc_prev > 0)
end
if vf_v then canal_v_s:set(open) cv_vivo=true
elseif cv_prev and cv_prev > 0 and close > cv_prev then canal_v_s:set(0)
elseif cv_prev then canal_v_s:set(cv_prev) cv_vivo=(cv_prev > 0)
end
-- Confluências extras avaliadas na vela de rejeição [1] (a vela contrária)
-- Exaustão (Aula 23): 3 velas da mesma cor, 2ª contida na 1ª, 3ª explode e
-- fecha sem pavio de fechamento, travada em defesas -> reversão contra a cor
local exa_v=(close[1] < open[1]) and (close[2] < open[2]) and (close[3] < open[3]) and ((close[1] - low[1]) <= eps) and (high[2] <= high[3]) and (low[2] >= low[3]) and sup_atual and perto(low[1],sup_atual,ztol)
local exa_c=(close[1] > open[1]) and (close[2] > open[2]) and (close[3] > open[3]) and ((high[1] - close[1]) <= eps) and (high[2] <= high[3]) and (low[2] >= low[3]) and res_atual and perto(high[1],res_atual,ztol)
-- Pressão de cores iguais (Aula 18): pavio supera a anterior da mesma cor e
-- o corpo não confirma -> fraqueza daquela cor -> reversão
local pig_v=(close[1] < open[1]) and (close[2] < open[2]) and (low[1] < low[2]) and (close[1] >= low[2] - eps)
local pig_c=(close[1] > open[1]) and (close[2] > open[2]) and (high[1] > high[2]) and (close[1] <= high[2] + eps)
local conf_buy=best_buy_cnt
local conf_sell=best_sell_cnt
if exa_v then conf_buy=conf_buy + 1 end
if pig_v then conf_buy=conf_buy + 1 end
if cc_vivo then conf_buy=conf_buy + 1 end
if exa_c then conf_sell=conf_sell + 1 end
if pig_c then conf_sell=conf_sell + 1 end
if cv_vivo then conf_sell=conf_sell + 1 end
-- Julgamento do Primeiro Registro de Continuação (ficha 23/11):
-- vela contrária [1] é FRACA quando NÃO engolfa a anterior e NÃO rompe defesas
local engolfa_v=(close[1] < open[1]) and (close[2] > open[2]) and (open[1] >= close[2]) and (close[1] <= open[2])
local engolfa_c=(close[1] > open[1]) and (close[2] < open[2]) and (open[1] <= close[2]) and (close[1] >= open[2])
local fraca_v=(close[1] < open[1]) and (not engolfa_v) and (not (s1[1] and close[1] < s1[1] - eps))
local fraca_c=(close[1] > open[1]) and (not engolfa_c) and (not (r1[1] and close[1] > r1[1] + eps))
local pr_cont_c=tend_alta and pr_c and fraca_v
local pr_cont_v=tend_baixa and pr_v and fraca_c
local prev_alta=close[1] > open[1]
local prev_baixa=close[1] < open[1]
local prev_topo=high[1] > max(open[1],close[1])
local prev_fundo=low[1] < min(open[1],close[1])
local nva=b_alta and prev_alta and topo_atual and fundo_atual and prev_topo and prev_fundo and (close > high[1])
local nvb=b_baixa and prev_baixa and topo_atual and fundo_atual and prev_topo and prev_fundo and (close < low[1])
local press_c=b_baixa and prev_alta and fundo_atual and (not rt_fundo) and (low < low[1])
local press_v=b_alta and prev_baixa and topo_atual and (not rt_topo) and (high > high[1])
local fn_buy=nvb or press_c
local fn_sell=nva or press_v
-- Vetos do curso: Dupla Posição (2ª vela não rompe a máxima/mínima anterior =
-- fraqueza da direção) e Candle Fechado (sem pavio de fechamento = ilusão)
local dp_veto_c=b_alta and prev_alta and (high <= high[1] + eps)
local dp_veto_v=b_baixa and prev_baixa and (low >= low[1] - eps)
local cf_veto_c=b_alta and ((high - close) <= eps)
local cf_veto_v=b_baixa and ((close - low) <= eps)
-- Trava da região (ficha): nunca comprar colado na resistência, nem vender
-- colado no suporte
local trava_c=res_atual and perto(close,res_atual,ztol)
local trava_v=sup_atual and perto(close,sup_atual,ztol)
local veto_c=(use_vetos==1) and (dp_veto_c or cf_veto_c)
local veto_v=(use_vetos==1) and (dp_veto_v or cf_veto_v)
local sig_compra=pr_cont_c and (conf_buy >=min_sig) and (not fn_buy) and (not trava_c) and (not veto_c)
local sig_venda=pr_cont_v and (conf_sell >=min_sig) and (not fn_sell) and (not trava_v) and (not veto_v)
-- SINAL 3C — soma de confluências (Aula 8): o preço terminou TRAVADO na
-- linha com no mínimo 3 defesas/confluências somadas, a favor da tendência
-- e sem veto. É o gatilho do curso para a próxima vela. Não depende do
-- padrão PR: é a soma das confluências que gera o sinal. Os sinais antigos
-- (COMPRA/VENDA do PR) continuam iguais; o 3C só foi somado, nada foi
-- tirado nem mudado neles.
local travado_c=sup_atual and (low <= sup_atual + ztol) and (close > sup_atual - eps)
local travado_v=res_atual and (high >= res_atual - ztol) and (close < res_atual + eps)
local sig_3c_compra=travado_c and tend_alta and (conf_buy >=min_sig) and (not trava_c) and (not veto_c)
local sig_3c_venda=travado_v and tend_baixa and (conf_sell >=min_sig) and (not trava_v) and (not veto_v)
local sig_aguarde=(not sig_compra) and (not sig_venda) and (
((pr_cont_c or pr_cont_v) and ((conf_buy==2) or (conf_sell==2) or (conf_buy >=min_sig and (fn_buy or trava_c or veto_c)) or (conf_sell >=min_sig and (fn_sell or trava_v or veto_v))))
or (wait_all==1)
)
-- LINHAS DESLIGADAS (pedido dele, 09/12 11:44): o indicador antigo fica SÓ
-- com as bolinhas (PR, CM, RT, NVA, NVB, contagem 1/2/3+, COMPRA/VENDA,
-- AGUARDE). As linhas de defesa e a média defesa não desenham mais nada —
-- as linhas do gráfico agora são só as do Fibonacci, no outro indicador.
-- As séries s1/r1 e a média continuam calculadas porque a lógica (travado,
-- confluências, vetos) usa os valores delas; só o desenho foi desligado.
plot_shape((show_sig==1) and pr_c and (not cm_c),"PR C",shape_style.circle,shape_size.normal,"#388E68",shape_location.belowbar,0,"PR","white")
plot_shape((show_sig==1) and pr_v and (not cm_v),"PR V",shape_style.circle,shape_size.normal,"#A34452",shape_location.abovebar,0,"PR","white")
plot_shape((show_sig==1) and cm_c and (not pr_c),"CM C",shape_style.circle,shape_size.normal,"#00D2FF",shape_location.belowbar,0,"CM","white")
plot_shape((show_sig==1) and cm_v and (not pr_v),"CM V",shape_style.circle,shape_size.normal,"#00D2FF",shape_location.abovebar,0,"CM","white")
plot_shape((show_sig==1) and pr_c and cm_c,"PR CM C",shape_style.circle,shape_size.normal,"#00D2FF",shape_location.belowbar,0,"PR CM","white")
plot_shape((show_sig==1) and pr_v and cm_v,"PR CM V",shape_style.circle,shape_size.normal,"#00D2FF",shape_location.abovebar,0,"PR CM","white")
plot_shape((show_sig==1) and rt_topo,"RT Topo",shape_style.circle,shape_size.normal,"#FACC15",shape_location.abovebar,0,"RT","white")
plot_shape((show_sig==1) and rt_fundo,"RT Fundo",shape_style.circle,shape_size.normal,"#FACC15",shape_location.belowbar,0,"RT","white")
plot_shape((show_sig==1) and nva,"NVA",shape_style.circle,shape_size.normal,"#A855F7",shape_location.abovebar,0,"NVA","white")
plot_shape((show_sig==1) and nvb,"NVB",shape_style.circle,shape_size.normal,"#A855F7",shape_location.belowbar,0,"NVB","white")
plot_shape((show_sig==1) and pr_cont_c,"PR CONT C",shape_style.circle,shape_size.large,"#00E676",shape_location.belowbar,0,"PR","white")
plot_shape((show_sig==1) and pr_cont_v,"PR CONT V",shape_style.circle,shape_size.large,"#FF1744",shape_location.abovebar,0,"PR","white")
plot_shape(sig_compra,"COMPRA",shape_style.arrowup,shape_size.large,"#00E676",shape_location.belowbar,0,"COMPRA","white")
plot_shape(sig_venda,"VENDA",shape_style.arrowdown,shape_size.large,"#FF1744",shape_location.abovebar,0,"VENDA","white")
-- CONTAGEM DE CONFLUÊNCIAS (pedido dele 09/12 10:29): a bolinha mostra
-- quantas confluências tem na vela que testa a linha — cinza = 1, amarela
-- = 2, verde/vermelha = 3 ou mais. O sinal (COMPRA/VENDA e o 3+) só sai
-- a partir de 3. Antes de 3, só a contagem, sem sinal.
plot_shape(travado_c and (conf_buy==1),"CONF 1 C",shape_style.circle,shape_size.normal,"#9E9E9E",shape_location.belowbar,0,"1","white")
plot_shape(travado_c and (conf_buy==2),"CONF 2 C",shape_style.circle,shape_size.normal,"#FACC15",shape_location.belowbar,0,"2","black")
plot_shape(sig_3c_compra,"3C COMPRA",shape_style.circle,shape_size.large,"#00E676",shape_location.belowbar,0,"3+","white")
plot_shape(travado_v and (conf_sell==1),"CONF 1 V",shape_style.circle,shape_size.normal,"#9E9E9E",shape_location.abovebar,0,"1","white")
plot_shape(travado_v and (conf_sell==2),"CONF 2 V",shape_style.circle,shape_size.normal,"#FACC15",shape_location.abovebar,0,"2","black")
plot_shape(sig_3c_venda,"3C VENDA",shape_style.circle,shape_size.large,"#FF1744",shape_location.abovebar,0,"3+","white")
plot_shape(sig_aguarde,"AGUARDE",shape_style.circle,shape_size.normal,"#FACC15",shape_location.abovebar,0,"AGUARDE","white")
