function R = a1_ligado(d)
%A1_LIGADO  O modelo do projeto com todas as ligações documentadas entre parâmetros. É o que a GUI usa.
%   No ponto de projeto dá exatamente o mesmo que a1_modelo (e que o Excel). Fora dele, uma alteração
%   propaga-se: por exemplo TIT -> ar mínimo da pá -> ciclo -> consumo -> combustível -> tanque -> folga -> decisão.
%   Cada ligação é uma variação face ao caso base, somada ao valor usado no projeto:
%     1. eficiência do compressor: segue o tamanho das pás (eficiencia_tamanho, Bermperis et al.)
%     2. ar de arrefecimento: segue o mínimo que mantém a pá no limite, no caso adverso (pa_furos)
%     3. consumo da missão: o do PT6A-67D, corrigido pelo nosso ciclo à carga que o cruzeiro pede (carga_parcial)
%     4. energia do LH₂ face à SAF: segue o ciclo com a composição real dos gases (pc4_cp_variavel)
%     5. massa do tanque de LH₂: segue a área da parede e a espuma (verificar_tanque, Tzoumakis et al.)
%     6. pesos da decisão: somam sempre 1; os que não foram alterados encolhem na mesma proporção
%   R.lig guarda os valores destas ligações.
persistent b
if isempty(b)
    b.d = a1_dados();  b.R = a1_modelo(b.d);
    [b.z, b.npc] = pa_minimo(b.d, b.R.M, b.d);  b.k = tanque(b.d, b.R.A.comb(2));
end
if isequaln(d, b.d), R = b.R;  R.lig = resumo(b.d, b.z, b.npc, b.R.L.c);  return, end
q = d;  q.w = pesos(d.w, b.d.w);

%% 1 e 2. Compressor e ar de arrefecimento
M = pc1_missao(d);
[z, npc] = pa_minimo(d, M, b.d);
q.c.npc  = npc - b.npc + b.d.c.npc;
q.t.zeta = min(max(d.t.zeta + z - b.z, 0), 0.20);

%% 3 e 4. Consumo e energia: o ciclo novo face ao do projeto
r = a1_modelo(q);
kc = r.L.c/b.R.L.c;  q.a.c_cr = d.a.c_cr*kc;
q.u.c_inst = d.u.c_inst*kc;  q.u.motores{2,4} = d.u.motores{2,4}*kc;     % os limites do consumo acompanham
q.a.f_H2 = d.a.f_H2 + r.X.dE_H2(1) - b.R.X.dE_H2(1);

%% 5. Tanque de LH₂: a massa por kg de H₂ varia com o tamanho e com o isolamento
H2 = r.A.comb(2)*q.a.c_cr/d.a.c_cr*q.a.f_H2/d.a.f_H2;
k  = tanque(r.d, H2)/b.k;  ig = @(x) 1/(1 + (1/x - 1)*k);
q.a.ig = ig(d.a.ig);  q.u.ig_adv = ig(d.u.ig_adv);  q.u.ig_fav = ig(d.u.ig_fav);

R = a1_modelo(q);
R.lig = resumo(q, z, npc, r.L.c);
end

function L = resumo(q, z, npc, c)
L = struct('z_min',z, 'npc_tam',npc, 'c_ciclo',c, 'zeta',q.t.zeta, 'npc',q.c.npc, 'c_cr',q.a.c_cr*1000, 'f_H2',q.a.f_H2, 'ig',q.a.ig);
end

function [z, npc] = pa_minimo(d, M, d0)
% Ar mínimo e eficiência do compressor na descolagem: as mesmas quatro passagens do varrimento da PC3
c = d.c;  t = d.t;  dn = c.npc - d0.c.npc;  npc = 0.83 + dn;  z = 0.04;
gh = ciclo_turbohelice(entradas_ciclo(d, M, "descolagem")).gh;  t.f_rel = 1 - (2*0.621*0.946*sind(74.2) - 0.621^2)*(gh-1)/(gh+1);
adv = struct('hg',t.erro_h, 'hc',t.erro_h, 'perfil',t.perfil);
for p = 1:4
    e = entradas_ciclo(d, M, "descolagem");  e.npc = npc;  e.zeta = z;  s = ciclo_turbohelice(e);
    ar = M.P_inst/(max(50, s.w)*1000)/2;
    [~, n] = eficiencia_tamanho(ar, s.p3/(d.m.R*s.T3), c);
    b = pa_furos(c.TIT, s.T3, ar*s.gas, s.p4, max(z, 1e-6), t, adv);
    npc = n + dn;  z = b.z_novo;  if b.T_rel <= t.T_lim, z = 0; end
end
end

function k = tanque(d, H2)
% Massa estimada do tanque por kg de H₂: tanque da fonte à escala da área, com a espuma do nosso isolamento
if ~isfield(d.a, 'rho_H2'), d.a.rho_H2 = h2_saturado(d.l.p_max); end
T = tanque_lh2(H2, d.a);  D = T.D;  Di = D + 2*d.a.e_int/1000;
esf = @(x) pi/4*T.Lc*x.^2 + pi/6*x.^3;  espuma = @(mm) d.l.rho_esp*(esf(Di + mm/500) - esf(Di));
k = (d.l.m_fonte*D*(D + T.Lc)/(1.7*(1.7 + 1.95)) + espuma(d.a.isol) - espuma(100))/H2;
end

function w = pesos(w, w0)
n = ["massa" "energia" "trl" "co2"];  x = arrayfun(@(k) w.(k), n);  y = arrayfun(@(k) w0.(k), n);
m = x ~= y;  resto = 1 - sum(x(m));
if any(m)
    if resto >= 0 && any(~m), x(~m) = y(~m)/sum(y(~m))*resto; else, x = x/sum(x); end
end
for k = 1:4, w.(n(k)) = x(k); end
end
