:- include('fact.pl').
:- include('skills.pl').
:- include('map.pl').
:- include('battle.pl').
:- include('util.pl').
:- include('inventory.pl').
:- include('interact.pl').
:- include('help.pl').
:- include('movement.pl').
:- include('io.pl').
:- include('quest.pl').
:- include('ascii.pl').
/* FACTS */

starterPokemonCount(2).

/* RULES */

:- dynamic(playerActivePokemon/1).
:- dynamic(hasStarted/0).
:- dynamic(playerName/1).

% Id player : 101
playerActivePokemon(101).
start_game :-
    \+ hasStarted, !,
    assertz(hasStarted),
    ascii(title, judul, PrintArt),    
    forall(member(Line, PrintArt), (write(Line), nl)),
    initializeMap,
    makeBag,
    resetStats,
    assertz(isInBattle(0)),
    assertz(pokecoins(0)),
    retractall(pokecenterUsage(_)), assertz(pokecenterUsage(0)),
    write('Selamat datang di dunia Pokemon!'), nl,
    write('Silakan masukkan nama Anda: '), nl,
    readStringValidation(Name),
    assertz(playerName(Name)),
    format('Selamat datang, %s!', [Name]), nl,
    starterPokemonCount(StarterCount),
    forall(between(1,StarterCount, Counter), selectStarterPokemon(Counter)),
    forall(pokemonEntity(Id, _), 
        ( currHp(Id, _)
            ->  true
            ;   hp(Id, HP),
                assertz(currHp(Id, HP))
        )
    ),
    !.

selectStarterPokemon(Urutan) :-
    format('Pilih pokemon awal (%d):',[Urutan]), nl,
    write('1. Charmander'), nl,
    write('2. Squirtle'), nl,
    write('3. Pidgey'), nl,    
    readIntValidation(1, 3, Input),
    ( Input =:= 1 -> NewSpecies = charmander
    ; Input =:= 2 -> NewSpecies = squirtle
    ; Input =:= 3 -> NewSpecies = pidgey    
    ),
    idCounter(ID),
    NextID is ID + 1,
    assertz(pokemonEntity(NextID, NewSpecies)),
    retract(idCounter(ID)),
    assertz(idCounter(NextID)),
    pokemonName(NewSpecies, NewString),
    level(Exp, NewSpecies, 1), assertz(expOfId(NextID, Exp)),
    IdxParty is Urutan - 1,
    assertz(partyDeck(IdxParty, NextID)),
    format('%s berhasil dimasukan ke party Anda!~n', [NewString]).
    