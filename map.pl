:- include('fact.pl').

<<<<<<< Updated upstream:map.pl
:- dynamic(playerPosition/2).
:- dynamic(grassPosition/2).
:- dynamic(idCounter/1).
:- dynamic(pokemonOnMap/4).
=======
:- dynamic(playerPosition/2). % playerPosition(X, Y)
:- dynamic(grassPosition/2). % grassPosition(X, Y)

:- dynamic(idCounter/1). % idCounter(ID)

:- dynamic(pokemonOnMap/4). % pokemonOnMap(ID, X, Y, Species)
:- dynamic(pokemonEntity/2). % pokemonEntity(ID, Species)

:- dynamic(moveCount/1). % moveCount(Count)
>>>>>>> Stashed changes:src/map.pl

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
    mapSize(Size),
    randomNumber(Size, X0), X is X0 + 1,
    randomNumber(Size, Y0), Y is Y0 + 1.

isOccupied(X,Y) :- 
    grassPosition(X,Y);
    playerPosition(X,Y);
    pokemonOnMap(_,X,Y,_).

calcId(ID) :-
    (idCounter(Count) -> true ; Count = 0),
    ID is Count + 1,
    retractall(idCounter(_)),
    assertz(idCounter(ID)).

emptyTile(X,Y) :-
    mapSize(Size),
    between(1,Size,X), between(1,Size,Y),
    \+ grassPosition(X,Y),
    \+ playerPosition(X,Y),
    \+ pokemonOnMap(_,X,Y,_).

emptyGrass(X, Y) :-
    grassPosition(X, Y),
    \+ playerPosition(X, Y),
    \+ pokemonOnMap(_, X, Y, _).

spawnGrass(0).
spawnGrass(Size) :-
    Size > 0,
    randomPosition(X, Y),
    ( \+ grassPosition(X,Y) ->
        assertz(grassPosition(X,Y)), 
        RemainingGrass is Size - 1,
        spawnGrass(RemainingGrass)
    ;  
        spawnGrass(Size)
    ).

spawnPlayer :-
    repeat,
    randomPosition(X, Y),
    \+ isOccupied(X, Y),
    assertz(playerPosition(X, Y)), !.

spawnPokemon(_, 0).
spawnPokemon(Rarity, Quantity) :-
    listPokemon(Rarity, ListSpecies),
    length(ListSpecies, Len),
    Len > 0,
    randomNumber(Len, Idx),
    nth0(Idx, ListSpecies, Species),
    repeat,
<<<<<<< Updated upstream:map.pl
    randomPosition(X, Y),
    \+isOccupied(X, Y),
    nextID(ID),
    assertz(pokemonOnMap(ID, X, Y, Species)),
    RemainingPokemon is N - 1,
    spawnPokemon(Rarity, RemainingPokemon).
=======
        (
            ( Rarity = common,
              randomPosition(X,Y),   
              emptyTile(X,Y)
            );
            ( (Rarity = rare ; Rarity = epic ; Rarity = legendary),
              emptyGrass(X,Y)
            )

        ),
    !,
    calcId(ID),
    assertz(pokemonEntity(ID, Species)), assertz(pokemonOnMap(ID, X, Y, Species)),
    Remaining is Quantity - 1,
    spawnPokemon(Rarity, Remaining).

isPokemonEncountered :-
    playerPosition(X, Y), \+ grassPosition(X, Y),      
    pokemonOnMap(_, X, Y, Species), rarity(Species, Rarity),
    format('Kamu menemukan pokemon dengan rarity ~w! Pilih opsi:', [Rarity]), nl,
    write('    1. Bertarung'), nl,
    write('    2. Tangkap'), nl,
    write('    3. Kabur (noob)'), nl, !.

isPokemonEncountered :-
    playerPosition(X, Y), grassPosition(X, Y),      
    write('Kamu memasuki semak-semak!'), nl,        
    pokemonOnMap(_, X, Y, Species), rarity(Species, Rarity),
    format('Kamu menemukan pokemon dengan rarity ~w! Pilih opsi:', [Rarity]), nl,
    write('    1. Bertarung'), nl,
    write('    2. Tangkap'), nl,
    write('    3. Kabur (noob)'), nl, !.

isPokemonEncountered :-
    playerPosition(X, Y), grassPosition(X, Y),
    \+ pokemonOnMap(_, X, Y, _),
    write('Sepertinya tidak ada tanda-tanda kehidupan disini...'), nl.

isPokemonEncountered :- !.

showMap :-
    mapSize(Size),
    forall(between(1,Size,Y),
        (
            forall(between(1,Size,_), write('+---')), write('+'), nl,
            forall(between(1,Size,X),
                (
                    write('| '),
                    (
                        playerPosition(X, Y) -> write('P');
                        (pokemonOnMap(_,X,Y,Species), rarity(Species,common)) -> write('C');
                        grassPosition(X, Y) -> write('#');
                        write(' ')
                    ),
                    write(' ')
                )
            ),
            write('|'), nl
        )
    ),
    forall(between(1,Size, _), write('+---')), write('+'), nl.
>>>>>>> Stashed changes:src/map.pl

moveUp :- 
    moveCount(Count), Count > 0,
    playerPosition(X, Y), 
    NewPos is Y - 1,
    mapSize(_), NewPos > 0,
    retractall(playerPosition(_, _)), assertz(playerPosition(X, NewPos)),
    NewCount is Count - 1,
    retractall(moveCount(_)), assertz(moveCount(NewCount)),
    write('Bergerak ke atas'), nl,
    format('Move left: ~w', [NewCount]), nl,
    isPokemonEncountered,
    showMap, !.

moveUp :-
    write('Gagal bergerak ke atas!'), nl,
    write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl, !, fail.

moveRight :- 
    moveCount(Count), Count > 0,
    playerPosition(X, Y), 
    NewPos is X + 1,
    mapSize(Size), NewPos =< Size,
    retractall(playerPosition(_, _)), assertz(playerPosition(NewPos, Y)),
    NewCount is Count - 1,
    retractall(moveCount(_)), assertz(moveCount(NewCount)),
    write('Bergerak ke kanan'), nl,
    format('Move left: ~w', [NewCount]), nl,
    isPokemonEncountered,
    showMap, !.

moveRight :-
    write('Gagal bergerak ke kanan!'), nl,
    write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl, !, fail.

moveLeft :- 
    moveCount(Count), Count > 0,
    playerPosition(X, Y), 
    NewPos is X - 1,
    mapSize(_), NewPos > 0,
    retractall(playerPosition(_, _)), assertz(playerPosition(NewPos, Y)),
    NewCount is Count - 1,
    retractall(moveCount(_)), assertz(moveCount(NewCount)),
    write('Bergerak ke kiri'), nl,
    format('Move left: ~w', [NewCount]), nl,
    isPokemonEncountered,
    showMap, !.

moveLeft :-
    write('Gagal bergerak ke kiri!'), nl,
    write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl, !, fail.

moveDown :-         
    moveCount(Count), Count > 0,
    playerPosition(X, Y),
    NewPos is Y + 1,
    mapSize(Size), NewPos =< Size,
    retractall(playerPosition(_, _)), assertz(playerPosition(X, NewPos)),
    NewCount is Count - 1,
    retractall(moveCount(_)), assertz(moveCount(NewCount)),
    write('Bergerak ke bawah'), nl,
    format('Move left: ~w', [NewCount]), nl,
    isPokemonEncountered,
    showMap, !.

moveDown :-
    write('Gagal bergerak ke bawah!'), nl,
    write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl, !, fail.