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
    setof(Species, rarity(Species, Rarity), List).

randomNumber(Max, Result) :-
    random(0, Max, Result).  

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
    listPokemon(Rarity, ListSpecies),
    length(ListSpecies, Len),
    Len > 0,
    randomNumber(Len, Idx),
    nth0(Idx, ListSpecies, Species),
    repeat,
    randomPosition(X, Y),
    \+isOccupied(X, Y),
    nextID(ID),
    assertz(pokemonOnMap(ID, X, Y, Species)),
    RemainingPokemon is N - 1,
    spawnPokemon(Rarity, RemainingPokemon).

moveUp :- 
    playerPosition(X, Y), 
    NewPos is Y-1,
    mapSize(N),
    NewPos > 0,
    retractall(playerPosition(_, _)),
    assertz(playerPosition(X, NewPos)).

moveRight :- 
    playerPosition(X, Y), 
    NewPos is X+1,
    mapSize(N),
    NewPos =< N,
    retractall(playerPosition(_, _)),
    assertz(playerPosition(NewPos, Y)).

moveLeft :- 
    playerPosition(X, Y), 
    NewPos is X-1,
    mapSize(N),
    NewPos > 0,
    retractall(playerPosition(_, _)),
    assertz(playerPosition(NewPos, Y)).

moveDown :-         
    playerPosition(X, Y), 
    NewPos is Y+1,
    mapSize(N),
    NewPos =< N,
    retractall(playerPosition(_, _)),
    assertz(playerPosition(X, NewPos)).                         