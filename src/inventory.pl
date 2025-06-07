% :- include('fact.pl').
% :- include('skills.pl').
% :- include('util.pl').
% :- include('map.pl').

:- dynamic(itemsInBag/2). % itemsInBag(List, Count)
:- dynamic(itemCount/1). % itemCount(N)

/* Deklarasi Fakta */
% Items ID
pokeballId(-1).
potionId(-2).
superPotionId(-3).
hyperPotionId(-4).

% Bag Facts
pokeballQuantity(20).
bagSize(40).
itemsPerRow(5).
boxLength(20).

% ID to String converter
idToString(-1, 'Pokeball').
idToString(-2, 'Potion').
idToString(-3, 'S. Potion').
idToString(-4, 'H. Potion').
idToString(ID, String):-
    pokemonEntity(ID, Species),
    pokemonName(Species, String).

makeListPokeball(_, 0, []) :- !.

makeListPokeball(ID, N, [ID|Tail]) :-
    N > 0,
    N1 is N - 1,
    makeListPokeball(ID, N1, Tail).

makeBag :- % Initialize bag with 20 pokeballs
    retractall(itemsInBag(_,_)),
    pokeballId(ID),
    pokeballQuantity(N),
    makeListPokeball(ID, N, Pokeball),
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
                IndexAt is (RowAt - 1) * Col + ColAt - 1,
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
                            nth0(IndexAt, ListItems, ItemId),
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

deleteItemAt(Indeks) :-
    itemsInBag(Bag, ItemCount),
    Indeks < ItemCount,
    deleteListAt(Indeks, Bag, NewBag),
    NewItemCount is ItemCount - 1,
    retractall(itemsInBag(_,_)),
    assertz(itemsInBag(NewBag, NewItemCount)).

deleteListAt(0, [_H|T], Result):-
    Result = T, !.
deleteListAt(1, [H,_|T], Result):-
    Result = [H|T], !.
deleteListAt(Indeks, [H|T], Result):-
    Indeks > 1,
    Indeks1 is Indeks-1,
    deleteListAt(Indeks1, T, Result1),
    Result = [H|Result1].

usePotion(IdxBag) :- % Ketika IdxBag tidak valid
    bagSize(BagSize),
    LastOption is BagSize - 1,
    (IdxBag < 0; IdxBag > LastOption),
    write('IdxBag tidak valid'), nl, !.
usePotion(IdxBag) :- % Ketika item yang dipilih tidak valid
    itemsInBag(Bag, _ItemCount),
    nth0(IdxBag, Bag, ItemId),
    (ItemId < -4; ItemId > -2),
    write('Item bukan merupakan potion'), nl, !.
usePotion(IdxBag) :- % Ketika item berupa potion
    itemsInBag(Bag, _ItemCount),
    nth0(IdxBag, Bag, ItemId),
    idToString(ItemId, ItemString),
    format('Pilih pokemon yang ingin diberi ~w.~n', [ItemString]),
    showParty,
    write('(-1. Cancel)'), nl,
    readIntValidation(-1, 3, Input),
    IdxParty is Input,
    (
        partyDeck(IdxParty, PokemonId) ->
            (
                hp(PokemonId, MaxHp),
                (
                    ItemId =:= -2 -> AddHp is MaxHp * 2 // 10;
                    ItemId =:= -3 -> AddHp is MaxHp * 5 // 10;
                    ItemId =:= -4 -> AddHp is MaxHp
                ),
                idToString(PokemonId, PokemonString),
                format('~w berhasil diberi ~w!~n', [PokemonString, ItemString]),
                changeHp(PokemonId, AddHp),
                deleteItemAt(IdxBag)
            );
        Input =:= -1 -> write('Canceled.'), nl, !;
        \+ partyDeck(IdxParty, PokemonId) ->
            (
                format('Tidak ada pokemon di urutan ~d.~n', [Input])
            )
    ), !.

itemDrop(Number):-
    Number < 75, !.
itemDrop(_Number):-
    itemsInBag(_Bag, ItemCount),
    bagSize(BagSize),
    ItemCount >= BagSize,
    !.
itemDrop(_Number):-
    randomNumber(99, Random),
    (
        (Random < 50) -> ItemToInsert is -1;
        (Random >= 50, Random < 80) -> ItemToInsert is -2;
        (Random >= 80, Random < 95) -> ItemToInsert is -3;
        (Random >= 95, Random < 100) -> ItemToInsert is -4
    ),
    insertItem(ItemToInsert),
    idToString(ItemToInsert, ItemString),
    format('Item ditemukan: ~w~n', [ItemString]),
    format('~w telah disimpan ke dalam inventory~n', [ItemString]),
    !.