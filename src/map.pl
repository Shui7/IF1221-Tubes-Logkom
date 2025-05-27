:- include('fact.pl').

:- dynamic(playerPosition/2). % playerPosition(X, Y)
:- dynamic(grassPosition/2). % grassPosition(X, Y)

:- dynamic(idCounter/1). % idCounter(ID)

:- dynamic(pokemonOnMap/4). % pokemonOnMap(ID, X, Y, Species)
:- dynamic(pokemonEntity/2). % pokemonEntity(ID, Species)

:- dynamic(moveCount/1). % moveCount(Count)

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
        (
            ( Rarity = common,
              randomPosition(X,Y)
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

isPokemonEncountered :- % Bertemu dengan pokemon yang berada di tile kosong
    playerPosition(X, Y), \+ grassPosition(X, Y),      
    pokemonOnMap(_, X, Y, Species), rarity(Species, Rarity),
    format('Kamu menemukan pokemon dengan rarity ~w! Pilih opsi:', [Rarity]), nl,
    write('    1. Bertarung'), nl,
    write('    2. Tangkap'), nl,
    write('    3. Kabur (noob)'), nl, !.

isPokemonEncountered :- % Bertemu dengan pokemon yang berada di semak-semak
    playerPosition(X, Y), grassPosition(X, Y),      
    write('Kamu memasuki semak-semak!'), nl,        
    pokemonOnMap(_, X, Y, Species), rarity(Species, Rarity),
    format('Kamu menemukan pokemon dengan rarity ~w! Pilih opsi:', [Rarity]), nl,
    write('    1. Bertarung'), nl,
    write('    2. Tangkap'), nl,
    write('    3. Kabur (noob)'), nl, !.

isPokemonEncountered :- % Tidak bertemu dengan pokemon saat memasuki semak-semak
    playerPosition(X, Y), grassPosition(X, Y),
    \+ pokemonOnMap(_, X, Y, _),
    write('Sepertinya tidak ada tanda-tanda kehidupan disini...'), nl.

isPokemonEncountered :- !. % Tidak bertemu dengan pokemon di tile kosong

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
                        (pokemonOnMap(_,X,Y,Species), rarity(Species,common), \+ grassPosition(X,Y)) -> write('C');
                        grassPosition(X,Y) -> write('#');
                        write(' ')
                    ),
                    write(' ')
                )
            ),
            write('|'), nl
        )
    ),
    forall(between(1,Size, _), write('+---')), write('+'), nl.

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
    write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'), nl,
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
    write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'), nl,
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
    write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'), nl,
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
    write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'), nl,
    isPokemonEncountered,
    showMap, !.

moveDown :-
    write('Gagal bergerak ke bawah!'), nl,
    write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl, !, fail.
initializeMap :-    
    retractall(playerPosition(_, _)),
    retractall(grassPosition(_, _)),
    retractall(pokemonEntity(_, _)),
    retractall(pokemonOnMap(_, _, _, _)),
    retractall(idCounter(_)),
    retractall(moveCount(_)),
    assertz(idCounter(0)),
    assertz(moveCount(20)),
    spawnGrass(32),
    spawnPlayer,
    spawnPokemon(common, 10),
    spawnPokemon(rare, 5),
    spawnPokemon(epic, 3),
    spawnPokemon(legendary, 1).