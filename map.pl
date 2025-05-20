:- include('fact.pl').

:- dynamic(playerPosition/2).
:- dynamic(grassPosition/2).
:- dynamic(idCounter/1).
:- dynamic(pokemonOnMap/4).

mapSize(8).
mapGrassSize(32).
numberOfPokemon(common, 10).
numberOfPokemon(rare, 5).
numberOfPokemon(epic, 3).
numberOfPokemon(legendary, 1).

listPokemon(Rarity, List) :-
    setof(Species, rarity(Pokemon, Rarity), List).

randomNumber(Max, R) :-
    random(N),  
    R is floor(N*Max).

randomPosition(X, Y) :-
    mapSize(N),
    randomNumber(N, X0), X is X0 + 1, randomNumber(N, Y0), Y is Y0 + 1.

isOccupied(X,Y) :- 
    grassPosition(X,Y);
    playerPosition(X,Y);
    pokemonOnMap(_,X,Y,_).

nextID(ID) :-
    (idCounter(Count) -> true ; Count = 0),
    ID is Count + 1,
    retractall(idCounter(_)),
    assertz(idCounter(ID)).

spawnGrass(0).
spawnGrass(N) :-
    N > 0,
    randomPosition(X, Y),
    \+ grassPosition(X,Y)-> assertz(grassPosition(X,Y)), RemainingGrass is N - 1,spawnGrass(RemainingGrass);  
    spawnGrass(N).

spawnPlayer :-
    repeat,
    randomPosition(X, Y),
    \+isOccupied(X, Y),
    assertz(playerPosition(X, Y)), !.

spawnPokemon(_, 0).
spawnPokemon(Rarity, N) :-
    listPokemon(Rarity, listSpecies),
    length(listSpecies, Len),
    Len > 0,
    randomNumber(Len, idx),
    nth0(idx, listSpecies, Species),
    repeat,
    randomPosition(X, Y),
    \+isOccupied(X, Y),
    nextID(ID),
    assertz(pokemonOnMap(ID, X, Y, Species)),
    RemainingPokemon is N - 1,
    spawnPokemon(Rarity, RemainingPokemon).
