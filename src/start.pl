:- include('fact.pl').
:- include('skills.pl').
:- include('map.pl').
:- include('battle.pl').
:- include('inventory.pl').
:- include('util.pl').
:- include('interact.pl').
/* RULES */

startGame :-
    initializeMap,
    makeBag,
    !.