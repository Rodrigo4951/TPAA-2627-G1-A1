function L = carga_parcial(e, carga)
%CARGA_PARCIAL  O mesmo motor quando não se pede a potência toda (folha PC4, quadro "Carga parcial").
%   e      entradas do ciclo a 100 % (entradas_ciclo)
%   carga  potência pedida / potência disponível nessa condição de voo
%   Turbinas estranguladas (Saravanamuttoo): (T03 − T02)/TIT constante e caudal proporcional a OPR/√TIT.
%   Eficiências das máquinas constantes: ligeiramente otimista.
s0 = ciclo_turbohelice(e);  T = e.TIT;  L.it = zeros(6, 4);
k  = (s0.T3 - s0.T2)/e.TIT;
for i = 1:6
    q = e;  q.TIT = T;  T3 = s0.T2 + k*T;                       % OPR que dá este T03, com o cp entre T02 e T03
    q.OPR = (T3/s0.T2)^(e.npc*(entalpia_ar(T3) - entalpia_ar(s0.T2))/(T3 - s0.T2)/e.R);
    s = ciclo_turbohelice(q);  r = q.OPR/sqrt(T)*s.w/(e.OPR/sqrt(e.TIT)*s0.w);
    L.it(i,:) = [T q.OPR s.c r];  L.s(i) = s;
    T = T*(carga/r)^(1/3.5);                                    % a potência varia com TIT^3,5, aproximadamente
end
L.carga = carga;  L.TIT = L.it(6,1);  L.OPR = L.it(6,2);  L.c = L.it(6,3);  L.aumento = L.c/s0.c - 1;
% Motores publicados: [máxima, cruzeiro máximo] em kW. PW127M e PW124B: folhas da ATR; PW120A: Cameretti et al. (2018)
% Última linha: topo da subida e cruzeiro a 4570 m e M 0,40 (Habermann et al., 2023)
L.ref  = [[2750 2132]*0.7457; 1491 1231; [2400 2088]*0.7457; 1000 800];
L.gama = L.ref(:,2)./L.ref(:,1);
L.dentro = "Não";  if carga >= min(L.gama) && carga <= max(L.gama), L.dentro = "Sim"; end
end
