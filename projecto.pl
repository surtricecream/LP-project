% lp24 - ist1113780 - projecto 
:- use_module(library(clpfd)). % para poder usar transpose/2
:- set_prolog_flag(answer_write_options,[max_depth(0)]). % ver listas completas
:- [puzzles]. % Ficheiro dado. A avaliação terá mais puzzles.
:- [codigoAuxiliar]. % Ficheiro dado. Não alterar.
% Atenção: nao deves copiar nunca os puzzles para o teu ficheiro de código
% Nao remover nem modificar as linhas anteriores. Obrigado.
% Segue-se o código
%%%%%%%%%%%%

%------------------------------------------------
% Visualização
% visualiza(Lista) 
% Escreve, por linha, cada elemento da lista "Lista"
% Lista -> lista de elementos
visualiza([]) :- !.
visualiza([H|T]) :-
    write(H), nl,
    visualiza(T).
%------------------------------------------------
% visualizaLinha(Lista)
% Escreve, por linha, cada elemento da lista "Lista", com o respetivo número de cada linha antes
% Lista -> lista de elementos
visualizaLinha(Lista) :-
    visualizaLinha(Lista, 1).
visualizaLinha([], _) :- !.
visualizaLinha([H|T], Pos) :-
    write(Pos), write(": "), write(H), nl,
    ProxPos is Pos + 1,
    visualizaLinha(T, ProxPos).

%------------------------------------------------
% Inserção de estrelas e pontos
% insereObjeto((L, C), Tabuleiro, Obj) 
% Substitui o elemento de coordenadas (L, C), caso seja variável, pelo objecto "Obj"
% (L, C) -> coordenadas do elemento
% Tabuleiro -> lista com sublistas
% Obj -> objecto
insereObjecto((L, C), Tabuleiro, Obj) :-
    length(Tabuleiro, LinhasTab),
    L > 0, L =< LinhasTab,
    nth1(L, Tabuleiro, Linha),
    length(Linha, ColunasTab),
    C > 0, C =< ColunasTab,
    nth1(C, Linha, Elem),
    var(Elem),
    Elem = Obj, !.
insereObjecto((_, _), _, _) :- !.
%------------------------------------------------
% insereVariosObjectos(ListaCoords, Tabuleiro, ListaObjs)
% Substitui os elementos de coordenadas presentes na "ListaCoords", pelos objectos na "ListaObjs", caso estas tenham o mesmo tamanho
% ListaCoords -> lista de coordenadas
% Tabuleiro -> lista com sublistas
% ListaObjs -> lista de objectos
insereVariosObjectos(ListaCoords, Tabuleiro, ListaObjs) :-
    length(ListaCoords, LenCoords),
    length(ListaObjs, LenObjs),
    LenCoords =:= LenObjs, !, %compara tamanho das listas
    verificarListaCoords(ListaCoords), !,
    verificarListaObjs(ListaObjs), !,
    insereVariosObjectosAux(ListaCoords, Tabuleiro, ListaObjs).
insereVariosObjectos(_, _, _) :- !, fail.
% AUX
verificarListaCoords([]).
verificarListaCoords([(X, Y)|T]) :- %verifica se os elementos da lista são coordenadas
    number(X), 
    number(Y),
    verificarListaCoords(T).

verificarListaObjs([]).
verificarListaObjs(ListaObjs) :- %verifica se a ListaObjs é uma lista
    is_list(ListaObjs).

insereVariosObjectosAux([], _, []).
insereVariosObjectosAux([(L, C)|T1], Tabuleiro, [Obj|T2]) :- %subsituí os elementos de coordenadas (L, C) pelos objectos da lista
    insereObjecto((L, C), Tabuleiro, Obj),
    insereVariosObjectosAux(T1, Tabuleiro, T2).
%------------------------------------------------
% inserePontosVolta(Tabuleiro, (L, C))
% Substitui os elementos adjacentes à coordenada (L, C) por pontos
% Tabuleiro -> lista com sublistas
% (L, C) -> coordenadas do elemento
inserePontosVolta(Tabuleiro, (L, C)) :-
    L1 is L-1, L2 is L+1,
    C1 is C-1, C2 is C+1,
    PontosAdja = [
        (L1, C1), (L1, C), (L1, C2), 
        (L, C1), (L, C2),
        (L2, C1), (L2, C), (L2, C2)
    ], %coordenadas dos elementos adjacentes
    inserePontosVoltaAux(PontosAdja, Tabuleiro).
% AUX
inserePontosVoltaAux([], _).
inserePontosVoltaAux([(L, C)|T], Tabuleiro) :- %subsituí os elementos de adjacentes por pontos
    insereObjecto((L, C), Tabuleiro, p),
    inserePontosVoltaAux(T, Tabuleiro).
%------------------------------------------------
% inserePontos(Tabuleiro, ListaCoord)
% Substitui os elementos de coordenadas presentes na "ListaCoord" por pontos, casos seja variável
% Tabuleiro -> lista com sublistas
% ListaCoord -> lista de coordenadas
inserePontos(_, []) :- !.
inserePontos(Tabuleiro, [(L, C)|T]) :-
    insereObjecto((L, C), Tabuleiro, p),
    inserePontos(Tabuleiro, T).
%------------------------------------------------
% Consultas
% objectosEmCoordenadas(ListaCoords, Tabuleiro, ListaObjs)
% Devolve a lista de objectos presentes nas coordenadas da "ListaCoords", caso estas pertençam ao "Tabuleiro"
% ListaCoords -> lista de coordenadas
% Tabuleiro -> lista com sublistas
% ListaObjs -> lista de objectos
objectosEmCoordenadas([], _, []) :- !.
objectosEmCoordenadas([(L, C)|T], Tabuleiro, [Elem|ListaObjs]) :-
    length(Tabuleiro, LinhasTab),
    L > 0, L =< LinhasTab, !, %limites do tabuleiro
    nth1(L, Tabuleiro, Linha),
    length(Linha, ColunasTab), 
    C > 0, C =< ColunasTab, !, %limites do tabuleiro
    nth1(C, Linha, Elem),
    objectosEmCoordenadas(T, Tabuleiro, ListaObjs).    
objectosEmCoordenadas(_, _, _) :- !, fail.
%------------------------------------------------
% coordObjectos(Objecto, Tabuleiro, ListaCoords, ListaCoordObjs, NumObjectos)
% Devolve as coordenadas dos objectos com o elemento "Objecto" e o número de objectos encontrados
% Objecto -> objecto
% Tabuleiro -> lista com sublistas
% ListaCoords -> lista de coordenadas
% ListaCoordObjs -> lista de coordenadas dos objectos
% NumObjectos -> número de objectos encontrados
coordObjectos(Objecto, Tabuleiro, ListaCoords, ListaCoordObjs, NumObjectos) :-
    coordObjectos(Objecto, Tabuleiro, ListaCoords, ListaCoordObjs, [], NumObjectos, 0).
coordObjectos(_, _, [], ListaAc, ListaAc, Ac, Ac) :- !.
coordObjectos(Objecto, Tabuleiro, [(L, C)|T], ListaCoordObjs, ListaAc, NumObjectos, Ac) :-
    verificarTabuleiro(Tabuleiro), 
    verificarListaCoords([(L, C)|T]),
    nth1(L, Tabuleiro, Linha),
    nth1(C, Linha, Elem),
    Objecto == Elem, !,
    append(ListaAc, [(L, C)], ListaAc1),
    Ac1 is Ac + 1,
    coordObjectos(Objecto, Tabuleiro, T, ListaCoordObjs, ListaAc1, NumObjectos, Ac1), !.

coordObjectos(Objecto, Tabuleiro, [(L, C)|T], ListaCoordObjs, ListaAc, NumObjectos, Ac) :-
    verificarTabuleiro(Tabuleiro), 
    verificarListaCoords([(L, C)|T]),
    nth1(L, Tabuleiro, Linha),
    nth1(C, Linha, Elem),
    var(Objecto),
    var(Elem),
    append(ListaAc, [(L, C)], ListaAc1),
    Ac1 is Ac + 1, 
    coordObjectos(Objecto, Tabuleiro, T, ListaCoordObjs, ListaAc1, NumObjectos, Ac1), !.

coordObjectos(Objecto, Tabuleiro, [_|T], ListaCoordObjs, ListaAc, NumObjectos, Ac) :-
    coordObjectos(Objecto, Tabuleiro, T, ListaCoordObjs, ListaAc, NumObjectos, Ac), !.
    
% AUX
verificarTabuleiro(Tabuleiro) :- %verifica se o Tabuleiro é uma lista nxn
    length(Tabuleiro, N),
    maplist(verificarLinha(N), Tabuleiro).

verificarLinha(N, Linha) :-
    length(Linha, N).
%------------------------------------------------
% coordenadasVars(Tabuleiro, ListaVars)
% Devolve o Tabuleiro, caso as coordenadas da "ListaVars" sejam variáveis
% Tabuleiro -> lista com sublistas
% ListaVars -> lista de coordenadas
coordenadasVars(Tabuleiro, ListaVars) :-
    obtemCoordsVarsTab(Tabuleiro, Vars),
    Vars = ListaVars, !.

coordenadasVars(Tabuleiro, ListaVars) :-
    \+ is_list(ListaVars), !,
    obtemCoordsVarsTab(Tabuleiro, ListaVars).

% AUX
obtemCoordsVarsTab(Tabuleiro, Vars) :- %obtem as coordenadas das variáveis
    obtemCoordsVarsTab(Tabuleiro, 1, [], Vars).

obtemCoordsVarsTab([], _, Ac, Ac) :- !.
obtemCoordsVarsTab([H|T], L, Ac, Vars) :-
    obtemCoordsVarsLinha(H, L, 1, VarsLinha),
    append(Ac, VarsLinha, Ac1),
    L1 is L + 1,
    obtemCoordsVarsTab(T, L1, Ac1, Vars).

obtemCoordsVarsLinha([], _, _, []) :- !.
obtemCoordsVarsLinha([H|T], L, C, [(L, C)|VarsLinha]) :- %obtem as coordenadas das variáveis (linha)
    var(H), !,
    C1 is C + 1,
    obtemCoordsVarsLinha(T, L, C1, VarsLinha).

obtemCoordsVarsLinha([_|T], L, C, VarsLinha) :-
    C1 is C + 1,
    obtemCoordsVarsLinha(T, L, C1, VarsLinha).
%------------------------------------------------
% Estratégias
% Fechar linhas, colunas ou estruturas
% fechaListaCoordenadas(Tabuleiro, ListaCoord)
% Fecha as coordenadas presentes na "ListaCoord", com estrelas e pontos, segundo as hipóteses h1, h2 e h3
% Tabuleiro -> lista com sublistas
% ListaCoord -> lista de coordenadas
fechaListaCoordenadas(Tabuleiro, ListaCoord) :-
    obtemValor(Tabuleiro, ListaCoord, ListaVal),
    contador(ListaVal, e, NumE),
    contador(ListaVal, var, NumV),
    fechaListaCoordenadasAux(Tabuleiro, ListaVal, NumE, NumV).

% AUX 
obtemValor(_, [], []) :- !.
obtemValor(Tabuleiro, [(L, C)|T], [((L, C), Elem)|ListaVal]) :- %obtem os elementos das coordenadas
    nth1(L, Tabuleiro, Linha),
    nth1(C, Linha, Elem),
    obtemValor(Tabuleiro, T, ListaVal).

contador([], _, 0) :- !.
contador([((_, _), Elem)|T], Obj, Num) :- %conta o número de objectos
    contador(T, Obj, Num1),
    ( (Obj == var, var(Elem)) -> Num is Num1 + 1
    ; Elem == Obj -> Num is Num1 + 1
    ; Num is Num1
    ).
    
fechaListaCoordenadasAux(Tabuleiro, ListaVal, NumE, _) :- %caso h1
    NumE == 2, !,
    filtraCoordenadas(ListaVal, ListaInsereObjecto),
    length(ListaInsereObjecto, LenLIO),
    criaListap(LenLIO, Listap),
    insereVariosObjectos(ListaInsereObjecto, Tabuleiro, Listap).

fechaListaCoordenadasAux(Tabuleiro, ListaVal, NumE, NumV) :- %caso h2
    NumE == 1, NumV == 1, !, 
    filtraCoordenadas(ListaVal, ListaInsereObjecto),
    separaLista(ListaInsereObjecto, Coords),
    insereVariosObjectos(ListaInsereObjecto, Tabuleiro, [e]),
    inserePontosVolta(Tabuleiro, Coords).

fechaListaCoordenadasAux(Tabuleiro, ListaVal, NumE, NumV) :- %caso h3
    NumE == 0, NumV == 2, !, 
    filtraCoordenadas(ListaVal, ListaInsereObjecto),
    separaLista2(ListaInsereObjecto, Coords1, Coords2),
    insereVariosObjectos(ListaInsereObjecto, Tabuleiro, [e, e]),
    inserePontosVolta(Tabuleiro, Coords1),
    inserePontosVolta(Tabuleiro, Coords2).

fechaListaCoordenadasAux(_, _, _, _) :- !.
filtraCoordenadas([], []) :- !.
filtraCoordenadas([((_, _), Elem)|T], ListaInsereObjecto) :- %obtem as coordenadas dos elementos variáveis
    (Elem == e ; Elem == p), !,
    filtraCoordenadas(T, ListaInsereObjecto).
filtraCoordenadas([((L, C), _)|T], [(L, C)|ListaInsereObjecto]) :-
    filtraCoordenadas(T, ListaInsereObjecto).

criaListap(0, []) :- !.
criaListap(LenLIO, [p|T]) :- %cria uma lista de pontos
    LenLIO > 0,
    LenLIO1 is LenLIO - 1,
    criaListap(LenLIO1, T).

separaLista([(L, C)], (L, C)) :- !. %separa a lista de coordenadas (com um elemento)
separaLista2([(L1, C1), (L2, C2)], (L1, C1), (L2, C2)) :- !. %separa a lista de coordenadas (com dois elementos)
%------------------------------------------------
% fecha(Tabuleiro, ListaListasCoord)
% Aplica o predicado fechaListaCoordenadas a ListaListasCoord (lista com sublistas de coordenadas)
% Tabuleiro -> lista com sublistas
% ListaListasCoord -> lista de listas de coordenadas
fecha(_, []) :- !.
fecha(Tabuleiro, [H|T]) :-
    fechaListaCoordenadas(Tabuleiro, H),
    fecha(Tabuleiro, T).
%------------------------------------------------
% Encontrar Padrões
% encontraSequencia(Tabuleiro, N, ListaCoords, Seq)
% Devolve a sequência de N elementos variáveis, caso exista, nas coordenadas da "ListaCoords"
% Tabuleiro -> lista com sublistas
% N -> número de elementos variáveis
% ListaCoords -> lista de coordenadas
% Seq -> sequência de coordenadas de N elementos variáveis
encontraSequencia(Tabuleiro, N, ListaCoords, Seq) :-
    obtemValor(Tabuleiro, ListaCoords, ListaVal),
    verificaVar(ListaVal, NumVar),
    NumVar == N,
    length(ListaCoords, Len),
    (Len \= N, %se o tamanho da lista de coordenadas for diferente de N
    verificarNaoEs(ListaVal),
    write(ListaVal), nl,
    verificarSeguidos(ListaVal, N, [], ListaBoa) -> encontraSequenciaAux(ListaBoa, [], Seq);
    Len == N -> encontraSequenciaAux(ListaVal, [], Seq); %se o tamanho da lista de coordenadas for igual a N
    fail
    ).

% AUX
verificaVar(ListaVal, NumVar) :- %verifica o número de variáveis
    verificaVarAux(ListaVal, 0, NumVar).
verificaVarAux([], NumVar, NumVar) :- !.
verificaVarAux([((_, _), Elem)|T], Ac, NumVar) :-
    var(Elem), !,
    Ac1 is Ac + 1,
    verificaVarAux(T, Ac1, NumVar).
verificaVarAux([((_, _), _)|T], Ac, NumVar) :-
    verificaVarAux(T, Ac, NumVar).

verificarNaoEs([]) :- !.
verificarNaoEs([((_, _), Elem)|_]) :- %verifica se não existem elementos e
    Elem == e, !, fail.
verificarNaoEs([((_, _), _)|T]) :-
    verificarNaoEs(T).

verificarSeguidos(ListaVal, N, Ac, ListaBoa) :- %verifica se existem N elementos variáveis seguidos
    verificarSeguidos(ListaVal, 0, N, Ac, ListaBoa).
verificarSeguidos([], _, _, Ac, Ac).
verificarSeguidos([((L, C), Elem)|T], Cont, N, Ac, ListaBoa):-
    var(Elem),  
    Cont1 is Cont + 1,
    append(Ac, [((L, C), Elem)], Ac1),
    verificarSeguidos(T, Cont1, N, Ac1, ListaBoa), !.
verificarSeguidos([((_, _), Elem)|T], Cont, N, Ac, ListaBoa) :-
    nonvar(Elem), 
    Cont == 0,
    verificarSeguidos(T, Cont, N, Ac, ListaBoa), !.
verificarSeguidos([((_, _), Elem)|T], Cont, N, Ac, ListaBoa) :-
    nonvar(Elem), 
    Cont == N, 
    verificarSeguidos(T, Cont, N, Ac, ListaBoa), !.
verificarSeguidos([((_, _), _)|_], _, _) :-
    false, !.

encontraSequenciaAux([], Seq, Seq) :- !.
encontraSequenciaAux([((L, C), Elem)|T], Ac, Seq) :-
    var(Elem), !,
    append(Ac, [(L, C)], Ac1),
    encontraSequenciaAux(T, Ac1, Seq).
encontraSequenciaAux([((_, _), Elem)|_], _, _) :- %se as condições não forem satisfeitas
    nonvar(Elem), fail.
%------------------------------------------------
% aplicaPadraoI(Tabuleiro, [(L1, C1), (L2, C2), (L3, C3)])
% Insere estrelas nas coordenadas (L1, C1) e (L3, C3) e pontos à volta das mesmas
% Tabuleiro -> lista com sublistas
% (L1, C1), (L2, C2), (L3, C3) -> coordenadas
aplicaPadraoI(Tabuleiro, [(L1, C1), (_, _), (L3, C3)]) :-
    insereObjecto((L1, C1), Tabuleiro, e),
    insereObjecto((L3, C3), Tabuleiro, e),
    inserePontosVolta(Tabuleiro, (L1, C1)),
    inserePontosVolta(Tabuleiro, (L3, C3)).

%------------------------------------------------
% aplicaPadroes(Tabuleiro, ListaListaCoords)
% Aplica os padrões I, sequência com tamanho 3, e T, sequencia com tamanho 4, ao Tabuleiro
% Tabuleiro -> lista com sublistas
% ListaListaCoords -> lista de listas de coordenadas
aplicaPadroes(Tabuleiro, ListaListaCoords) :-
    aplicaPadroesAux(Tabuleiro, ListaListaCoords).

% AUX
aplicaPadroesAux(_, []) :- !.
aplicaPadroesAux(Tabuleiro, [H|T]) :- %aplica o padrão I
    encontraSequencia(Tabuleiro, 3, H, Seq), !,
    aplicaPadraoI(Tabuleiro, Seq),
    aplicaPadroesAux(Tabuleiro, T), !.
aplicaPadroesAux(Tabuleiro, [H|T]) :- %aplica o padrão T
    encontraSequencia(Tabuleiro, 4, H, Seq),
    aplicaPadraoT(Tabuleiro, Seq),
    aplicaPadroesAux(Tabuleiro, T), !.
aplicaPadroesAux(Tabuleiro, [_|T]) :- %saltar para o próximo caso não se verifiquem as condições
    aplicaPadroesAux(Tabuleiro, T), !.
%------------------------------------------------
% Apoteose final
% resolve(Estruturas, Tabuleiro)
% Resolve o Tabuleiro, aplicando os padrões I e T, e fechando as linhas, colunas e estruturas, até não haver mais alterações
% Estruturas -> lista de números
% Tabuleiro -> lista com sublistas
resolve(Estruturas, Tabuleiro) :-
    copy_term(Tabuleiro, CopiaTabuleiro),
    coordTodas(Estruturas, CoordTodas),
    aplicaPadroes(CopiaTabuleiro, CoordTodas),
    fecha(CopiaTabuleiro, CoordTodas), %aplicamos o aplicapadroes e o fecha à cópia do tabuleiro para ficar "um passo à frente" do tabuleiro, para depois ser possível fazer a comparação
    resolveAux(CoordTodas, Tabuleiro, CopiaTabuleiro).

% AUX
resolveAux(CoordTodas, Tabuleiro, CopiaTabuleiro) :-
    limpaTabuleiro(Tabuleiro, TabuleiroLimpinho), %limpa o tabuleiro
    limpaTabuleiro(CopiaTabuleiro, CopiaTabuleiroLimpinho), %limpa a cópia do tabuleiro
    CopiaTabuleiroLimpinho \= TabuleiroLimpinho, !, %para poder fazer a comparação
    aplicaPadroes(Tabuleiro, CoordTodas),
    fecha(Tabuleiro, CoordTodas), 
    aplicaPadroes(CopiaTabuleiro, CoordTodas), 
    fecha(CopiaTabuleiro, CoordTodas), 
    resolveAux(CoordTodas, Tabuleiro, CopiaTabuleiro).
resolveAux(_, Tabuleiro, Tabuleiro). %caso sejam iguais