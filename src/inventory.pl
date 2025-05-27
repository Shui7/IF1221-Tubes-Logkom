:- include('fact.pl').
:- include('skills.pl').
:- include('util.pl').

:- dynamic(itemsInBag/1). % itemsInBag(List)

/* Deklarasi Fakta */
pokeballId(-1).
pokeballQuantity(20).
bagSize(40).
itemsPerRow(5).
idToString(-1, 'Pokeball').
idToString(ID, String):-
    pokemonOnMap(ID, _, _, Species),
    pokemon(Species, String).
boxLength(15).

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
    pokeballId(ID),
    pokeballQuantity(N),
    bagSize(Size),

    Remainder is Size - N,

    makeListPokeball(ID, N, Pokeball),

    length(Empty, Remainder), maplist(=(0), Empty),

    append(Pokeball, Empty, Bag),
    assertz(itemsInBag(Bag)).

showBag :-
    bagSize(Size),
    boxLength(BoxLength),
    itemsPerRow(Col),
    Row is Size // Col,
    forall(between(1, Row, RowAt), (
        % Print top border
        forall(between(1, Col, _), write('+---------------')),
        write('+'), nl,
        write('|'),
        % Print box with item
        forall(between(1, Col, ColAt), (
            write(' '),
            (
                IndeksAt is (RowAt - 1) * Col + ColAt,
                itemsInBag(ListItems),
                nth(IndeksAt, ListItems, ItemId),
                (
                    ItemId == 0 ->
                        (
                            Padding is BoxLength - 1,
                            forall(between(1, Padding, _), write(' '))
                        )
                    ;
                        (
                            idToString(ItemId, String),
                            write(String),
                            atom_length(String, StringLength),
                            Padding is BoxLength - 1 - StringLength,
                            forall(between(1, Padding, _), write(' '))
                        )
                )
            ),
            write('|')
        )),
        nl
    )),
    % Print bottom border
    forall(between(1, Col, _), write('+---------------')),
    write('+'), nl.