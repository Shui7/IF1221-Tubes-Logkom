:- dynamic(playerPosition/2). % playerPosition(X, Y)
:- dynamic(grassPosition/2). % grassPosition(X, Y)
:- dynamic(pokecenterPosition/2). % pokecenterPosition(X, Y)

:- dynamic(idCounter/1). % idCounter(ID)

:- dynamic(pokemonOnMap/4). % pokemonOnMap(ID, X, Y, Species)
:- dynamic(pokemonEntity/2). % pokemonEntity(ID, Species)
:- dynamic(expOfId/2). % expOfId(ID, Exp)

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
    pokecenterPosition(X,Y);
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
    random(3, 15, Level), level(Exp, Species, Level), assertz(expOfId(ID, Exp)),
    Remaining is Quantity - 1,
    spawnPokemon(Rarity, Remaining).

spawnPokecenter :-
    repeat,
    randomPosition(X, Y),
    \+ isOccupied(X, Y),
    \+ grassPosition(X, Y),
    assertz(pokecenterPosition(X, Y)), !.

isPokemonEncountered :- % Bertemu dengan pokemon yang berada di tile kosong
    playerPosition(X, Y), \+ grassPosition(X, Y),      
    pokemonOnMap(_, X, Y, Species), rarity(Species, Rarity),
    format('Kamu menemukan pokemon dengan rarity %s! Pilih opsi:', [Rarity]), nl,
    write('    1. Bertarung'), nl,
    write('    2. Tangkap'), nl,
    write('    3. Kabur (noob)'), nl, !.

isPokemonEncountered :- % Bertemu dengan pokemon yang berada di semak-semak
    playerPosition(X, Y), grassPosition(X, Y),      
    write('Kamu memasuki semak-semak!'), nl,        
    pokemonOnMap(_, X, Y, Species), rarity(Species, Rarity),
    format('Kamu menemukan pokemon dengan rarity %s! Pilih opsi:', [Rarity]), nl,
    write('    1. Bertarung'), nl,
    write('    2. Tangkap'), nl,
    write('    3. Kabur (noob)'), nl, !.

isPokemonEncountered :- % Tidak bertemu dengan pokemon saat memasuki semak-semak
    playerPosition(X, Y), grassPosition(X, Y),
    \+ pokemonOnMap(_, X, Y, _),
    write('Sepertinya tidak ada tanda-tanda kehidupan disini...'), nl.

isPokemonEncountered :- !. % Tidak bertemu dengan pokemon di tile kosong

showMap :-
    moveCount(MoveCount),
    format('Move left: %d', [MoveCount]), nl,
    renderMap.

renderMap :-
    mapSize(Size),    
    write('   '),
    forall(between(1, Size, X), (format(' %2d ', [X]))),
    nl,
    write('   '),
    forall(between(1, Size, _), write('+---')), write('+'), nl,
    forall(between(1, Size, Y),
        (
            format('%2d ', [Y]),
            forall(between(1, Size, X),
                (
                    write('| '),
                    (
                        playerPosition(X, Y) -> write('P');
                        (pokemonOnMap(_,X,Y,Species), rarity(Species,common), \+ grassPosition(X,Y)) -> write('C');
                        grassPosition(X,Y) -> write('#');
                        pokecenterPosition(X,Y) -> write('H');
                        write(' ')
                    ),
                    write(' ')
                )
            ),
            write('|'), nl,
            write('   '),
            forall(between(1, Size, _), write('+---')), write('+'), nl
        )
    ).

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
    spawnPokecenter,
    spawnPlayer,
    spawnPokemon(common, 10),
    spawnPokemon(rare, 5),
    spawnPokemon(epic, 3),
    spawnPokemon(legendary, 1).