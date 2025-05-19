/* ========== PRINT MAP ==========*/

/* ===== Predikat Dinamis ===== */
:- dynamic playerPosition/2.
:- dynamic grassPosition/2.
:- dynamic pokemonEntities/5. % randomPokemon(ID,X, Y, Species, Rarity).
:- dynamic lcgState/1.
:- dynamic idCounter/1.

/* ===== Pembangkit posisi acak dengan menggunakan Linear Congruential Generator (LCG) ===== */
LCG(Max, R) :-
    lcgState(X), % mengambil nilai dari state lcg saat ini 
    A is 1664525, % konstanta perkalian
    C is 1013904223, % konstanta peningkatan
    M is 4294967296, % modulus dari LCG
    NextX is (A * X + C) mod M, % menghitung nilai state berikutnya
    retractall(lcgState(_)), % menghapus state lcg yang lama
    assertz(lcgState(NextX)), % menyimpan state lcg yang baru
    R is NextX mod Max. % menghasilkan nilai acak antara 0 dan Max

/* ===== Predikat Konstan ===== */
mapSize(8).
mapGrassSize(32).
numberOfPokemon(Common, 10).
numberOfPokemon(Rare, 5).
numberOfPokemon(Epic, 3).
numberOfPokemon(Legendary, 1).

/* ===== List Pokemon ===== */
listPokemon(common, [charmander, squirtle, pidgey]).
listPokemon(rare, [pikachu, geodude]).
listPokemon(epic, [snorlax]).
listPokemon(legendary, [articuno]).


/*  ===== Posisi ===== */
randomPosition(X,Y) :-
    mapSize(N),
    LCG(N,X0), LCG(N,Y0),
    X is X0 + 1,
    Y is Y0 + 1,

isOccupied(X,Y) :- 
    grassPosition(X,Y);
    playerPosition(X,Y);
    pokemonEntities(_,X,Y,_,_).

nextID(ID) :-
    (idCounter(count) -> true ; count = 0),
    ID is count + 1,
    retractall(idCounter(_)),
    assertz(idCounter(ID)).

spawnGrass(0).
spawnGrass(N) :-
    randomPosition(X, Y),
    ( \+ grassPosition(X,Y) -> assertz(grassPosition(X,Y)), N1 is N - 1, spawnGrass(N1); spawnGrass(N)).

spawnPlayer :-
    repeat,
    randomPosition(X, Y),
    \+ isOccupied(X, Y),
    assertz(playerPosition(X, Y)), !.

spawnPokemon(_, 0).
spawnPokemon(Rarity, N) :-
    listPokemon(Rarity, L),
    length(L, Len),
    LCG(Len, I),
    nth0(I, L, Species),
    repeat,
    randomPosition(X, Y),
    \+ isOccupied(X, Y),
    nextID(ID),
    assertz(pokemonEntities(ID, X, Y, Species, Rarity)),
    N1 is N - 1, spawnPokemon(Rarity, N1).
    