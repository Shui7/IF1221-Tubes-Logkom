:- include('fact.pl').
:- include('skills.pl').
:- include('map.pl').
:- include('battle.pl').
:- include('inventory.pl').
:- include('util.pl').
:- include('interact.pl').
:- include('help.pl').
:- include('movement.pl').
/* RULES */

:- dynamic(playerActivePokemon/1).

% Id player : 101
playerActivePokemon(101).
startGame :-
    initializeMap,
    makeBag,
    write('debug: game started ! '), nl,
    !.