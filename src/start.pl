:- include('fact.pl').
:- include('skills.pl').
:- include('map.pl').
:- include('battle.pl').
:- include('inventory.pl').
:- include('util.pl').

/* RULES */

start_game :-
    initializeMap,
    makeBag,
    !.