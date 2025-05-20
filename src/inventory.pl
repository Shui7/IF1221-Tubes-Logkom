/* Deklarasi Fakta */
idpokeball(-1).
pokeballQuantity(20).
sizeBag(40).

% makeListEmpty(List, Size) :-
%     sizeBag(Size),
%     length(List, Size).
% 
% makeListBase(List) :-
%     idpokeball(ID),
%     pokeballQuantity(N),
%     makeListBase(ID, N, List).
% 
% makeListBase(_, 0, []) :- !.
% makeListBase(ID, N, [ID|Tail]) :-
%     N > 0,
%     N1 is N - 1,
%     makeListBase(ID, N1, Tail).

makeListPokeball(_, 0, []) :- !.

makeListPokeball(ID, N, [ID|Tail]) :-
    N > 0,
    N1 is N - 1,
    makeListPokeball(ID, N1, Tail).

makeBag(Bag) :-
    idpokeball(ID),
    pokeballQuantity(N),
    sizeBag(Size),

    Remainder is Size - N,

    makeListPokeball(ID, N, Pokeball),

    length(Empty, Remainder),

    append(Pokeball, Empty, Bag).

