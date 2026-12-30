%% Figuras do relatório em PDF vetorial, a partir do modelo MATLAB
%  Correr nesta pasta depois de qualquer alteração ao modelo:  gerar_figuras
aqui = fileparts(mfilename('fullpath'));  if isempty(aqui), aqui = pwd; end
mat = getenv('TPAA_MATLAB');  if isempty(mat), mat = fullfile(aqui, '..', '..', 'MATLAB'); end
addpath(mat, fullfile(mat,'modelo'), fullfile(mat,'apoio'));
R = a1_modelo();  I = a1_info();  num = string({I.num});
% figura do projeto, ficheiro, largura e altura (cm)
F = [ ...
     "1.1" "potencia_segmento"   "8"   "6"
     "1.2" "energia_segmento"    "8"   "6"
     "2.1" "massa_arquitetura"   "15"  "7"
     "3.2" "sensibilidade_TIT"   "8"   "6"
     "4.1" "sensibilidade_OPR"   "8"   "6"
     "4.2" "validacao_consumo"   "8"   "6"
     "5.1" "massa_integrada"     "8"   "6.6"
     "6.2" "folga_cenarios"      "8"   "5.6"
     "6.3" "sensibilidade_SAF"   "8"   "6.4"
     "6.4" "sensibilidade_LH2"   "8"   "6.4"
     "7.3" "pareto"              "8"   "6"
     "7.2" "sensibilidade_pesos" "8"   "6"];
for i = 1:size(F,1)
    f = figure('Visible','off', 'Color','w', 'Units','centimeters', 'Position',[2 2 1.6*double(F(i,3:4))]);
    ax = axes(f);  a1_grafico(ax, find(num == F(i,1)), R);
    if any(F(i,1) == ["5.1" "6.2"])          % a meia largura, a legenda fica por baixo
        set(findobj(f,'Type','legend'), 'Location','southoutside', 'NumColumns',2, 'FontSize',9);
    end
    drawnow;
    exportgraphics(f, fullfile(aqui, 'figuras', F(i,2) + ".pdf"), 'ContentType','vector');  close(f);
end
fprintf('%d figuras em %s\n', size(F,1), fullfile(aqui,'figuras'));
