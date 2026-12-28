function V = pc1_verificacao(d, M, A, C, I)
%PC1_VERIFICACAO  A potência instalada chega? (folha PC1, linhas 80 a 92)
%   Usa o ciclo da PC4 (fração de potência em altitude) e o peso da PC5.
m = d.m;  Pk = M.P_inst/1000;                                               % kW

% Fração da potência ao nível do mar disponível em cruzeiro (caudal corrigido constante)
V.fracao = (C.cr.p2/C.to.p2)*sqrt(C.to.T2/C.cr.T2)*C.cr.w/C.to.w;

% Condições a V2: um motor parado, 35 °C, nível do mar
V.rho2 = 101325/(287.05*308.15);
V.V2   = 1.2*sqrt(2*m.MTOM*m.g/(V.rho2*m.S*m.CLmax));
q2     = 0.5*V.rho2*V.V2^2;
V.CL2  = m.MTOM*m.g/(q2*m.S);

Veq  = m.v_sub*0.514444;
P_topo = (0.5*1.225*Veq^2*m.S*(m.CD0 + m.k*M.subida.CL(5)^2)*Veq*sqrt(1.225/M.rho) ...
          + m.MTOM*m.g*M.subida.razao)/m.np/1000;
V.exigida(1) = M.P_cr/1000/V.fracao;                                        % cruzeiro
V.exigida(2) = P_topo/V.fracao;                                             % topo da subida
V.exigida(3) = V.exigida(2)*m.np/m.np_sub;                                  % idem, hélice real
V.exigida(4) = 2*(q2*m.S*(m.CD0 + m.k*V.CL2^2 + m.dCD) + 0.024*m.MTOM*m.g)*V.V2/m.np_v2/1000;
V.exigida(5) = V.exigida(4)*(I.m_desc(1)/m.MTOM)^1.5;                       % com o peso previsto
V.folga  = Pk./V.exigida - 1;
V.cumpre = veredicto(V.exigida <= Pk);

% Topo da subida: a exigência é razoável? Colunas: ft/min, kW, folga (linhas 117 a 119)
DV  = P_topo*1000*m.np - m.MTOM*m.g*M.subida.razao;             % W, potência para vencer só o arrasto
pot = @(rc) (DV + m.MTOM*m.g*rc*0.00508)/m.np_sub/1000/V.fracao;
rc  = [M.subida.razao/0.00508; m.rc_topo; (M.P_inst*m.np_sub*V.fracao - DV)/(m.MTOM*m.g)/0.00508];
V.topo = [rc pot(rc) Pk./pot(rc) - 1];

% Reserva de 45 min face às regras EASA (5 % da viagem + 30 min)
V.reserva = (0.05*sum(A.comb_seg(2:5)) + 30/45*A.comb_seg(6))/A.comb_seg(6);
V.reserva_cumpre = veredicto(V.reserva <= 1);
end
