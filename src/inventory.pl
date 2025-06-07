% :- include('fact.pl').
% :- include('skills.pl').
% :- include('util.pl').
% :- include('map.pl').

:- dynamic(itemsInBag/2). % itemsInBag(List, Count)
:- dynamic(itemCount/1). % itemCount(N)

/* Deklarasi Fakta */
pokeballId(-1).
pokeballQuantity(20).
bagSize(40).
itemsPerRow(5).
idToString(-1, 'Pokeball').
idToString(ID, String):-
    pokemonEntity(ID, Species),
    pokemonName(Species, String).
boxLength(20).

% makeListEmpty(List, Size) :-
%     bagSize(Size),
%     length(List, Size).
% 
% makeListBase(List) :-
%     pokeballId(ID),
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

makeBag :-
    retractall(itemsInBag(_,_)),
    pokeballId(ID),
    pokeballQuantity(N),
    % bagSize(Size),

    % Remainder is Size - N,

    makeListPokeball(ID, N, Pokeball),

    % length(Empty, Remainder), maplist(=(0), Empty),

    % append(Pokeball, Empty, Bag),
    assertz(itemsInBag(Pokeball, N)).

showBag :-
    bagSize(Size),
    boxLength(BoxLength),
    itemsPerRow(Col),
    Row is Size // Col,
    itemsInBag(ListItems, ItemCount),
    forall(between(1, Row, RowAt), (
        % Print top border
        forall(between(1, Col, _), (write('+'), forall(between(1, BoxLength, _), write('-')))),
        write('+'), nl,
        write('|'),
        % Print box with item
        forall(between(1, Col, ColAt), (
            write(' '),
            (
                IndexAt is (RowAt - 1) * Col + ColAt,
                number_atom(IndexAt, IndexString),
                atom_length(IndexString, NumberLength),
                IndexLength is NumberLength + 3, % '(', ')', and ' '
                (
                    (RowAt-1)*Col + ColAt > ItemCount ->
                        (
                            Padding is BoxLength - IndexLength - 1,
                            forall(between(1, Padding, _), write(' ')),
                            format('(%s) ', [IndexString])
                        )
                    ;
                        (
                            nth(IndexAt, ListItems, ItemId),
                            idToString(ItemId, String),
                            write(String),
                            atom_length(String, StringLength),
                            Padding is BoxLength - 1 - StringLength - IndexLength,
                            forall(between(1, Padding, _), write(' ')),
                            format('(%s) ', [IndexString])
                        )
                )
            ),
            write('|')
        )),
        nl
    )),
    % Print bottom border
    forall(between(1, Col, _), (write('+'), forall(between(1, BoxLength, _), write('-')))),
    write('+'), nl, !.

insertItem(ItemId) :-
    itemsInBag(Bag, ItemCount),
    bagSize(BagSize),
    ItemCount < BagSize,
    NewItemCount is ItemCount + 1,
    NewBag = [ItemId|Bag],
    retractall(itemsInBag(_,_)),
    assertz(itemsInBag(NewBag, NewItemCount)).

deleteItemAt(Indeks):-
    itemsInBag(Bag, ItemCount),
    Indeks =< ItemCount,
    deleteListAt(Indeks, Bag, NewBag),
    NewItemCount is ItemCount - 1,
    retractall(itemsInBag(_,_)),
    assertz(itemsInBag(NewBag, NewItemCount)).

deleteListAt(1, [_H|T], Result):-
    Result = T, !.
deleteListAt(Indeks, [H|T], Result):-
    Indeks > 1,
    Indeks1 is Indeks-1,
    deleteListAt(Indeks1, T, Result1),
    Result = [H|Result1].