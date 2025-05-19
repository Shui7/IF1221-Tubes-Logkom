:- include('fact.pl').

/* ===== Predikat Dinamis ===== */
:- dynamic(playerPosition/2).
:- dynamic(grassPosition/2).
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
    setof(Species, rarity(Pokemon, Rarity), List).

/* ===== Generator Posisi Acak ===== */

randomNumber(Max, R) :-
    random(N),  
    R is floor(N*Max).

randomPosition(X, Y) :-
    mapSize(N),
    randomNumber(N, X0), X is X0 + 1, randomNumber(N, Y0), Y is Y0 + 1.

/* ===== Posisi ===== */
isOccupied(X,Y) :- 
    grassPosition(X,Y);
    playerPosition(X,Y);
    pokemonOnMap(_,X,Y,_).

nextID(ID) :-
    (idCounter(Count) -> true ; Count = 0),
    ID is Count + 1,
    retractall(idCounter(_)),
    assertz(idCounter(ID)).

/* ===== Spawn ===== */
spawnGrass(0).
spawnGrass(N) :-
    N > 0,
    randomPosition(X, Y),
    \+ grassPosition(X,Y)-> assertz(grassPosition(X,Y)), N1 is N - 1,spawnGrass(N1);  
    spawnGrass(N).

spawnPlayer :-
    repeat,
    randomPosition(X, Y),
    \+isOccupied(X, Y),
    assertz(playerPosition(X, Y)), !.

spawnPokemon(_, 0).
spawnPokemon(Rarity, N) :-
    listPokemon(Rarity, L),
    length(L, Len),
    Len > 0,
    randomNumber(Len, I),
    nth0(I, L, Species),
    repeat,
    randomPosition(X, Y),
    \+isOccupied(X, Y),
    nextID(ID),
    assertz(pokemonOnMap(ID, X, Y, Species)),
    N1 is N - 1,
    spawnPokemon(Rarity, N1).
