% Classe comum aos documentos do Projeto Integrador A1 (relatório, caderno e declaração de IA)
% Compilar com: latexmk -pdf nome.tex  (pdfLaTeX e Biber)
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{../comum/tpaa}[2026/12/29 Documentos TPAA, Universidade de Aveiro]
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
\ProcessOptions\relax
\LoadClass[11pt,a4paper]{article}

% Língua, letra e página
\RequirePackage[T1]{fontenc}
\RequirePackage[utf8]{inputenc}
\RequirePackage[portuguese]{babel}
\RequirePackage{csquotes}
\RequirePackage{amsmath,amssymb}
\RequirePackage{lmodern}
\RequirePackage{microtype}
\RequirePackage[a4paper,top=2.5cm,bottom=2.3cm,left=2.5cm,right=2.5cm,headheight=14pt]{geometry}
\setlength{\parindent}{0pt}\setlength{\parskip}{6pt plus 1pt minus 1pt}
\emergencystretch=1.5em

% Figuras, quadros e cores
\RequirePackage{graphicx,booktabs,longtable,tabularx,array,multirow,enumitem}
\RequirePackage{xcolor}
\RequirePackage[font=small,labelfont=bf,labelsep=period,skip=5pt]{caption}
\RequirePackage{tcolorbox}\tcbuselibrary{breakable}
\definecolor{tpaaazul}{HTML}{1F3A5F}
\definecolor{tpaaclaro}{HTML}{E8EEF4}
\definecolor{tpaaamarelo}{HTML}{FFF3B0}
\addto\captionsportuguese{\renewcommand{\tablename}{Quadro}\renewcommand{\listtablename}{Lista de quadros}}
\newcolumntype{L}[1]{>{\raggedright\arraybackslash}p{#1}}
\newcolumntype{C}[1]{>{\centering\arraybackslash}p{#1}}
\newcolumntype{Y}{>{\raggedright\arraybackslash}X}
\renewcommand{\arraystretch}{1.18}
\setlength{\LTcapwidth}{\textwidth}
% Legenda dos quadros longos sem o aviso "Overfull" do pacote caption
\def\LT@makecaption#1#2#3{\LT@mcol\LT@cols c{\hbox to\z@{\hss\parbox[t]\LTcapwidth{\centering\small\textbf{#2.} #3\par\vskip5pt}\hss}}}
\setlength{\LTleft}{0pt}\setlength{\LTright}{0pt}
\setlist{nosep,leftmargin=1.4em,topsep=2pt}

% Títulos, cabeçalho e rodapé
\RequirePackage{titlesec}
\titleformat{\section}{\color{tpaaazul}\Large\bfseries}{\thesection}{0.7em}{}
\titleformat{\subsection}{\color{tpaaazul}\large\bfseries}{\thesubsection}{0.6em}{}
\titleformat{\subsubsection}{\bfseries}{\thesubsubsection}{0.6em}{}
\titlespacing*{\section}{0pt}{14pt plus 3pt minus 2pt}{5pt}
\titlespacing*{\subsection}{0pt}{10pt plus 2pt minus 2pt}{3pt}
\RequirePackage{fancyhdr}
\pagestyle{fancy}\fancyhf{}
\renewcommand{\headrulewidth}{0.4pt}
\fancyhead[L]{\small Projeto Integrador A1}
\fancyhead[R]{\small\tpaadocumento}
\fancyfoot[C]{\small\thepage}
\fancypagestyle{plain}{\fancyhf{}\renewcommand{\headrulewidth}{0pt}\fancyfoot[C]{\small\thepage}}

% Referências: o número é o da folha Referências do Excel (campo shorthand)
\RequirePackage[backend=biber,style=numeric,sorting=nyt,giveninits=true,maxbibnames=6,minbibnames=3,date=year]{biblatex}
\addbibresource{../comum/referencias.bib}
\renewcommand*{\bibfont}{\small}
\defbibnote{consulta}{{\small Fontes consultadas pelo grupo entre outubro e dezembro de 2026. Ligações verificadas em 28 e 29/12/2026.\par}}
\setlength{\bibitemsep}{2pt}
\DeclareFieldFormat{titlecase}{#1}
\renewbibmacro{in:}{}

\RequirePackage[hidelinks,unicode]{hyperref}
\urlstyle{same}

% Dados do trabalho
\newcommand{\tpaadocumento}{}\newcommand{\documento}[1]{\renewcommand{\tpaadocumento}{#1}}
\newcommand{\tpaasubtitulo}{}\newcommand{\subtitulo}[1]{\renewcommand{\tpaasubtitulo}{#1}}
\newcommand{\tpaadata}{}\newcommand{\dataentrega}[1]{\renewcommand{\tpaadata}{#1}}

% Repositório na capa: só aparece se o documento usar \repositorio{endereço}
\newcommand{\tpaarepositorio}{}\newcommand{\repositorio}[1]{\renewcommand{\tpaarepositorio}{\\[8pt]\textbf{Repositório}&\url{#1}}}

% Capa
\newcommand{\capa}{%
\begin{titlepage}
\includegraphics[width=5.2cm]{../comum/ua.png}\par
\vspace{0.5cm}
{\normalsize Departamento de Engenharia Mecânica\\ Mestrado em Engenharia Aeroespacial\par}
\vspace{3.6cm}
{\color{tpaaazul}\rule{\textwidth}{1.2pt}\par}
\vspace{0.5cm}
{\raggedright\color{tpaaazul}\huge\bfseries\tpaadocumento\par}
\vspace{0.35cm}
{\raggedright\Large\tpaasubtitulo\par}
\vspace{0.5cm}
{\color{tpaaazul}\rule{\textwidth}{1.2pt}\par}
\vspace{1.2cm}
{\large Tecnologias de Propulsão Aeronáutica e Aeroespacial\\ Projeto Integrador, Anexo A1 · 2026/2027\par}
\vfill
\begin{tabular}{@{}ll@{}}
\textbf{Grupo}&Gustavo Saturno, 111603\\
&Rodrigo Malheiro, 115320\\
&Tulio Gonçalves, 112879\\[8pt]
\textbf{Docentes}&Mónica Oliveira\\
&Fernando Neto\\
&João Serras Dias\tpaarepositorio\\
\end{tabular}\par
\vspace{1.4cm}
Aveiro, \tpaadata
\end{titlepage}}

% Linhas pouco cheias dentro das células dos quadros: sem efeito visível, não geram aviso
\hbadness=10000 \vbadness=10000
% Campo por preencher, texto a escrever pelo grupo e caixa de orientação
\newsavebox{\caixapreencher}
\newcommand{\preencher}[1]{\begingroup\setlength{\fboxsep}{1.5pt}\sbox{\caixapreencher}{#1}%
  \ifdim\wd\caixapreencher>\dimexpr\linewidth-3pt\relax\par\colorbox{tpaaamarelo}{\parbox{\dimexpr\linewidth-3pt}{\raggedright #1}}%
  \else\colorbox{tpaaamarelo}{\usebox{\caixapreencher}}\fi\endgroup}
\newif\iforientacoes\orientacoestrue
\newtcolorbox{caixaorientacao}{breakable,colback=tpaaclaro,colframe=tpaaazul,boxrule=0pt,leftrule=2.5pt,arc=0pt,left=6pt,right=6pt,top=4pt,bottom=4pt,fontupper=\small,before skip=6pt,after skip=6pt}
\newcommand{\orientacao}[1]{\iforientacoes\begin{caixaorientacao}#1\end{caixaorientacao}\fi}
\newtcolorbox{caixaescrever}{breakable,colback=tpaaamarelo,colframe=tpaaamarelo,boxrule=0pt,arc=0pt,left=6pt,right=6pt,top=3pt,bottom=3pt,fontupper=\small,before skip=5pt,after skip=5pt}
\newcommand{\escrever}[1]{\iforientacoes\begin{caixaescrever}\textbf{Texto do grupo.} #1\end{caixaescrever}\fi}

% Símbolos usados em todo o trabalho
\newcommand{\LHd}{\texorpdfstring{LH\textsubscript{2}}{LH2}}
\newcommand{\Hd}{\texorpdfstring{H\textsubscript{2}}{H2}}
\newcommand{\COd}{\texorpdfstring{CO\textsubscript{2}}{CO2}}
\newcommand{\mc}{m\textsuperscript{3}}
\endinput
