/* ========== PRINT MAP ========== */

:- include('fact.pl').

/* ===== Predikat Dinamis ===== */
:- dynamic(playerPosition/2).
:- dynamic(grassPosition/2).
:- dynamic(lcgState/1).
:- dynamic(idCounter/1).    
:- dynamic(ownedPokemon/2).    
:- dynamic(pokemonOnMap/4).         

/* ===== Konstanta ===== */
mapSize(8).
mapGrassSize(32).
numberOfPokemon(common, 10).
numberOfPokemon(rare, 5).
numberOfPokemon(epic, 3).
numberOfPokemon(legendary, 1).

/* ===== List ===== */
listPokemon(Rarity, List) :-
    setof(Species, pokemonRarity(Species, Rarity), List).

/* ===== Generator ===== */
lcg(Max, R) :-
    lcgState(X),
    A is 1664525,
    C is 12345,
    M is 2^32,
    NextX is (A * X + C) mod M,
    retractall(lcgState(_)),
    assertz(lcgState(NextX)),
    R is NextX mod Max.

randomPosition(X,Y) :-
    mapSize(N),
    lcg(N, X0),
    lcg(N, Y0),
    X is X0 + 1,
    Y is Y0 + 1.

isOccupied(X,Y) :- 
    grassPosition(X,Y);
    playerPosition(X,Y);
    pokemonOnMap(_,X,Y,_).

nextID(ID) :-
    (idCounter(count) -> true ; count = 0),
    ID is count + 1,
    retractall(idCounter(_)),
    assertz(idCounter(ID)).

/* ===== Spawn ===== */
spawnGrass(0).
spawnGrass(N) :-
    randomPosition(X, Y),
    ( \+ grassPosition(X,Y)
      -> assertz(grassPosition(X,Y)),
         N1 is N - 1,
         spawnGrass(N1)
    ;  spawnGrass(N)
    ).

spawnPlayer :-
    repeat,
    randomPosition(X, Y),
    \+ isOccupied(X, Y),
    assertz(playerPosition(X, Y)), !.

spawnPokemon(_, 0).
spawnPokemon(Rarity, N) :-
    listPokemon(Rarity, L),
    length(L, Len),
    lcg(Len, I),
    nth0(I, L, Species),
    repeat,
    randomPosition(X, Y),
    \+ isOccupied(X, Y),
    nextID(ID),
    assertz(pokemonOnMap(ID, X, Y, Species)),
    N1 is N - 1,
    spawnPokemon(Rarity, N1).
