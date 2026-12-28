function Q = pc3_consequencias(d, C, S, B)
%PC3_CONSEQUENCIAS  O ar usado é realista? Quanto custa ao consumo? (folha PC3, secções 8 e 10)
c = d.c;  t = d.t;
co = @(nome) S.X(S.nome == nome, 22);                           % consumo em cruzeiro num caso

%% 8. Comparação com motores reais: Grieb (2004), citado em Schneider (2025)
Q.SOT  = [t.SOT c.TIT];
Q.Tref = 0.5*(Q.SOT + C.to.T3);
Q.rotor = [0.03*Q.Tref - 29.684; 0.03*Q.Tref - 28.12]/100;      % [limite inferior; superior]
Q.andar = [0.056*Q.Tref - 55.3;  0.056*Q.Tref - 48.605]/100;
Q.modelo = C.to.zar;                                            % fração do ar do compressor
Q.dif    = Q.modelo./Q.rotor(1,:) - 1;
Q.custo_andar = [co("Andar completo, gás frio") co("Andar completo, gás quente")]/co("Base") - 1;

%% 10. Consequências da decisão
Q.custo_ar    = co("Base")/co("Sem arrefecimento") - 1;         % mesma TIT, com e sem ar
Q.face_projeto = B.melhor(1:2,4)'/B.Bii.c(B.base20) - 1;        % melhor A e melhor B.i, face ao projeto
Q.perda_nasa  = co("ηpt −1 ponto")/co("Base") - 1;
end
