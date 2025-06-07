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

% Id player : 101
playerActivePokemon(101).
start_game :-
    ascii(title, judul, PrintArt),
    length(PrintArt, TitleLength),
    forall(member(Line, PrintArt), (write(Line), nl)),
    initializeMap,
    makeBag,
    resetStats,
    assertz(isInBattle(0)),
    retractall(pokecenterUsage(_)), assertz(pokecenterUsage(0)),
    write('debug: game started ! '), nl,
    write('pokemon, wow!'), nl,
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
    write('4. Charmeleon'), nl,
    write('5. Wartortle'), nl,
    write('>>> '), readIntValidation(1, 5, Input),
    ( Input =:= 1 -> NewSpecies = charmander, write('Assigned species: '), write(NewSpecies), nl, flush_output
    ; Input =:= 2 -> NewSpecies = squirtle
    ; Input =:= 3 -> NewSpecies = pidgey
    ; Input =:= 4 -> NewSpecies = charmeleon
    ; Input =:= 5 -> NewSpecies = wartortle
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
    