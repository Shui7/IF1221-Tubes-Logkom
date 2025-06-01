:- include('fact.pl').
:- include('inventory.pl').
:- include('map.pl').
:- include('battle.pl').
:- include('util.pl').

/* Deklarasi Fakta */
catchRateValue(common, 40).
catchRateValue(rare, 30).
catchRateValue(epic, 25).
catchRateValue(legendary, 280).

interact :-
    playerPosition(X, Y),
    (   pokemonOnMap(PkmId, X, Y, Species)
    ->  rarity(Species, Rarity),
        write('Kamu menemukan pokemon dengan rarity '), write(Rarity), write('! Pilih opsi:'), nl,
        write('1. Bertarung'), nl,
        write('2. Tangkap'), nl,
        write('3. Kabur (noob)'), nl,
        read(Choice),
        interactChoice(Choice, PkmId, Species)
    ;   write('Tidak ada pokemon di sini.'), nl
    ).

/* Battle */
interactChoice(1, PkmId, Species) :-
    write('Persiapkan dirimu!'), nl,
    write('Pertarungan yang epik baru saja dimulai!'), nl,
    enterBattle.

/* Catch */
interactChoice(2, PkmId, Species) :-
    (   hasFreePokeball
    ->  usePokeball,
        rarity(Species, Rarity),
        catchRateValue(Rarity, Base),
        randomNumber(36, Bonus),
        Rate is Base + Bonus,
        write('Hasil catch rate: '), write(Rate), nl,
        (   Rate > 50
        ->  write('Kamu berhasil menangkap pokemon!'), nl,
            capturePokemon(PkmId, Species)
        ;   write('Kamu gagal menangkap pokemon!'), nl,
            write('Persiapkan dirimu!'), nl,
            write('Pertarungan yang epik baru saja dimulai!'), nl,
            enterBattle
        )
    ;   write('Tidak ada pokeball!'), nl
    ).

/* Run */
interactChoice(3, _, _) :-
    write('Kamu memilih kabur!'), nl,
    write('Skill issue.'), nl.

hasFreePokeball :-
    itemsInBag(Bag),
    member(-1, Bag).

usePokeball :-
    itemsInBag(Bag),
    select(-1, Bag, NewBag),
    retract(itemsInBag(Bag)),
    assertz(itemsInBag(NewBag)).

addPokemontoBag(PkmId) :-
    itemsInBag(Bag),
    append(Front, [0|Rest], Bag),
    append(Front, [PkmId|Rest], NewBag),
    retract(itemsInBag(Bag)),
    assertz(itemsInBag(NewBag)).

capturePokemon(PkmId, Species) :-
    retract(pokemonOnMap(PkmId, _, _, Species)),
    addPokemontoBag(PkmId),
    write('Pokemon '), write(Species), write(' berhasil ditangkap!'), nl.
