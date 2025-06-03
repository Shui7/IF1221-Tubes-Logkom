% :- include('map.pl').
% :- include('interact.pl').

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
    interact,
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
    interact,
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
    interact,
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
    interact,
    showMap, !.

moveDown :-
    write('Gagal bergerak ke bawah!'), nl,
    write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl, !, fail.
