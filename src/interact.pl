/* Deklarasi Fakta */
catchRateValue(common,40).
catchRateValue(rare,30).
catchRateValue(epic,25).
catchRateValue(legendary,280).

:- dynamic(pokecenterUsage/1). % pokecenterUsage(Count)

interact :-
    playerPosition(X, Y),
    (   pokemonOnMap(PkmId, X, Y, Species)
    ->  rarity(Species, Rarity),
        write('Kamu menemukan pokemon dengan rarity '), write(Rarity), write('! Pilih opsi:'), nl,
        write('1. Bertarung'), nl,
        write('2. Tangkap'), nl,
        write('3. Kabur (noob)'), nl,
        showMap,
        read(Choice),
        interactChoice(Choice, PkmId, Species)
    ;   grassPosition(X, Y)
    ->  
        write('Kamu memasuki semak-semak!'), nl,
        write('Sepertinya tidak ada tanda-tanda kehidupan disini...'), nl
    ).

/* Battle */
interactChoice(1, PkmId, _) :-
    write('Persiapkan dirimu!'), nl,
    write('Pertarungan yang epik baru saja dimulai!'), nl,    
    retractall(enemyBattlePokemon(_)),
    assertz(enemyBattlePokemon(PkmId)),    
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
            retractall(enemyBattlePokemon(_)),
            assertz(enemyBattlePokemon(PkmId)),
            enterBattle          
        )
    ;   write('Tidak ada pokeball!'), nl
    ).

/* Run */
interactChoice(3, _, _) :-
    write('Kamu memilih kabur!'), nl,
    write('Skill issue.'), nl.

hasFreePokeball :-
    itemsInBag(Bag, _),
    member(-1, Bag).

usePokeball :-
    itemsInBag(Bag, Count),
    select(-1, Bag, NewBag),
    NewCount is Count - 1,
    retract(itemsInBag(Bag, Count)),
    assertz(itemsInBag(NewBag, NewCount)).

addPokemontoBag(PkmId) :-
    itemsInBag(Bag, Count),
    (member(0, Bag)
        ->  append(Front, [0|Rest], Bag), % implisit
            append(Front, [PkmId|Rest], NewBag),
            NewCount is Count
        ;   append(Bag, [PkmId], NewBag), % eksplisit
            NewCount is Count + 1
    ),
    retract(itemsInBag(Bag, Count)),
    assertz(itemsInBag(NewBag, NewCount)).

hasEmptySlot :-
    itemsInBag(Bag, Count),
    bagSize(BagSize),
    (member(0, Bag); Count < BagSize).

capturePokemon(PkmId, Species) :-
    pokemonName(Species, Name),
    (   \+ hasEmptySlot
    ->  write('Tas penuh! Tidak dapat menangkap '), write(Name), nl
    ;   (   hasFreePokeball
        ->  (pokemonOnMap(PkmId, _, _, Species) -> retract(pokemonOnMap(PkmId, _, _, Species)) ; true),
            usePokeball, addPokemontoBag(PkmId),
            rarity(Species, Rarity), type(Species, Type),
            stat(catchSuccess, none, CurrentCatch), NewCatch is CurrentCatch + 1,
            retract(stat(catchSuccess, none, CurrentCatch)), assertz(stat(catchSuccess, none, NewCatch)),
            stat(catchSuccessRarity, Rarity, CurrentRarity), NewRarity is CurrentRarity + 1,
            retract(stat(catchSuccessRarity, Rarity, CurrentRarity)), assertz(stat(catchSuccessRarity, Rarity, NewRarity)),
            stat(catchSuccessType, Type, CurrentType), NewType is CurrentType + 1,
            retract(stat(catchSuccessType, Type, CurrentType)), assertz(stat(catchSuccessType, Type, NewType)),
            write('Pokemon '), write(Name), write(' berhasil ditangkap!'), nl, questTick
        ;   write('Tidak ada pokeball! Tidak dapat menangkap '), write(Name), nl
        )
    ).

heal :-
    isInBattle(0),
    playerPosition(X, Y),
    pokecenterUsage(Count),
    (   pokecenterPosition(X, Y)
    ->  ( Count < 2
        ->
            forall(
                partyDeck(_,PId),
                (   hp(PId,MaxHP),
                    changeHp(PId,MaxHP)
                )
            ),
            NewCount is Count + 1,
            retract(pokecenterUsage(Count)),
            assertz(pokecenterUsage(NewCount)),
            moveTick('Seluruh Pokemon dalam deck telah dipulihkan penuh!', false)
        ;   write('Pokecenter sudah digunakan 2 kali! Tidak bisa digunakan lagi.'), nl
        )
    ;   write('Kamu tidak berada di Pokecenter!'), nl
    ),
    !.