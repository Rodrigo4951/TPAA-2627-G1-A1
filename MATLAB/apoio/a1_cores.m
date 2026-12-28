function c = a1_cores()
%A1_CORES  Uma cor por assunto, em toda a interface e em todos os gráficos. As mesmas do Excel.
%   Cada campo tem o nome do que representa. O sufixo _c é o tom claro: a segunda condição ou variante da mesma coisa.
%   Verde, amarelo e vermelho estão reservados para o cumprimento; o losango preto é sempre o projeto.
h = @(s) sscanf(s, '%2x%2x%2x')'/255;
% Arquiteturas: estas três cores não se usam em mais nada
c.saf = h('1F62A8');  c.saf_c = h('A5C4E6');
c.lh2 = h('C4540F');  c.lh2_c = h('EDB894');
c.hib = h('7E4FA8');
% Motor do projeto: ciclo, consumo, potência, energia e combustível (também o critério da energia)
c.motor = h('3F5468');  c.motor_c = h('8FA3B5');  c.motor_cc = h('D3DEE7');
% Motores reais e massa da turbina, que vem de um motor real (também o critério da massa e o kg/kW)
c.real = h('8C8C8C');
% Outras parcelas da massa: verde-azulado para o sistema de LH₂, ocre para a parte elétrica
c.inst = h('D9D9D9');  c.tanque = h('008C8C');  c.alim = h('8FD0CB');  c.perm = h('0B4F4F');
c.bat  = h('A07A10');  c.elet = h('E0C77E');
% Critérios que faltam, parâmetros de voo e modelos de validação
c.trl  = h('D98CB3');  c.co2 = h('7A4A2B');
c.cd0  = h('4CC3E8');  c.helice = h('12506B');
c.cpv  = h('D2B48C');  c.cantera = h('A9825A');
% Neutros, sem ligação a um assunto: pior/melhor valor e peso/influência
c.escuro = h('4D4D4D');  c.claro = h('BFBFBF');
c.lim = h('B00000');  c.tinta = [.1 .1 .1]; c.bordo = [.25 .25 .25];
c.estado = [h('C6E5C3'); h('FFE89A'); h('F4B6B0')];                     % cumpre · folga curta · não cumpre
c.mudou  = h('D6E6F7');                                                 % alterado face à base
c.relev  = [h('A9BACB'); h('DDE5EC')];                                   % relevância elevada · moderada (riscos e limitações)
c.fundo  = [.94 .94 .94];  c.barra = h('DDE1E6');
end
