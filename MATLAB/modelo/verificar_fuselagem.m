function F = verificar_fuselagem(d, A, U)
%VERIFICAR_FUSELAGEM  O tanque de LH₂ cabe num avião de 19 lugares? (folha PC2, secção 11)
%   O Anexo não dá as medidas da fuselagem. Usam-se aviões reais como representativos da classe.
%   O diâmetro do tanque não é escolhido: sai de tanque_lh2 (massa de H₂, L/D e isolamento).
a = d.a;  av = d.l.avioes;
F.nomes = string(av(:,1));
F.largura = [av{:,2}]';  F.altura = [av{:,3}]';                 % m, cabina por dentro
F.D_max = min(F.largura, F.altura);                             % m, maior tanque redondo que cabe
F.De    = A.tq.De;                                              % m, tanque do projeto
F.cabe  = repmat("Não cabe", numel(F.D_max), 1);  F.cabe(F.De <= F.D_max) = "Cabe";

% Mesmo H₂ e mesmo isolamento, mas com o diâmetro da cabina: o tanque fica mais comprido
Di  = F.D_max - 2*(a.e_int + a.isol + a.e_ext)/1000;            % m, por dentro
cil = @(Vint) (Vint - pi*Di.^3/6)./(pi*Di.^2/4);                % m, parte cilíndrica
Lc  = [cil(A.tq.V_int), cil(U.tq.V_int(3))];                    % central, adverso
F.comprimento = Lc(:,1) + F.D_max;                              % m
F.filas  = F.comprimento/d.l.passo;                             % filas de bancos ocupadas
F.volume = pi*F.D_max.^2/4.*Lc + pi*F.D_max.^3/6;               % m³, central e adverso
F.passam = sum(F.volume > d.m.V_lim);                           % quantos passam o limite
end
