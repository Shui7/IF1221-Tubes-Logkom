moveTick(Msg, WithHeal) :-
    moveCount(Count), Count > 0,
    retractall(moveCount(_)), NewCount is Count - 1, assertz(moveCount(NewCount)),
    questTick,
    generateQuestChance,
    ( NewCount =:= 0 -> 
        write('Mewtwo muncul di depanmu! Bersiaplah untuk bertarung!'), nl,
        idCounter(ID),
        EId is ID + 1,
        retract(idCounter(ID)), assertz(idCounter(EId)),
        assertz(pokemonEntity(EId, mewtwo)),
        level(Exp, mewtwo, 20), assertz(expOfId(EId, Exp)),
        hp(EId, MaxHP), assertz(currHp(EId, MaxHP)),
        retractall(enemyBattlePokemon(_)), assertz(enemyBattlePokemon(EId)),
        enterBattle
    ;   write(Msg), nl,
        format('Move left: %d', [NewCount]), nl,
        ( WithHeal == true ->
            forall(partyDeck(_, PId), 
            (
                hp(PId, MaxHP),
                HpChange is (MaxHP * 20 // 100),
                changeHp(PId, HpChange)
            )
            ),
            write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'), nl
        ; true ),
        interact
    ).

moveFail :-    
    ( isInBattle(1) ->
        write('Tidak bisa bergerak saat sedang dalam battle!'), nl, !, fail
    ;
        write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl, !, fail
    ).

moveUp :- 
    isInBattle(0),
    playerPosition(X, Y), 
    NewPos is Y - 1,
    mapSize(_), NewPos > 0, !,    
    retractall(playerPosition(_, _)), assertz(playerPosition(X, NewPos)),
    moveTick('Bergerak ke atas', true).
moveUp :-
    write('Gagal bergerak ke atas!'), nl,
    moveFail.

moveRight :- 
    isInBattle(0),
    playerPosition(X, Y), 
    NewPos is X + 1,
    mapSize(Size), NewPos =< Size, !,    
    retractall(playerPosition(_, _)), assertz(playerPosition(NewPos, Y)),
    moveTick('Bergerak ke kanan', true).
moveRight :-
    write('Gagal bergerak ke kanan!'), nl,
    moveFail.

moveLeft :- 
    isInBattle(0),
    playerPosition(X, Y), 
    NewPos is X - 1,
    mapSize(_), NewPos > 0, !,      
    retractall(playerPosition(_, _)), assertz(playerPosition(NewPos, Y)),
    moveTick('Bergerak ke kiri', true).
moveLeft :-
    write('Gagal bergerak ke kiri!'), nl,
    moveFail.

moveDown :-         
    isInBattle(0),
    playerPosition(X, Y),
    NewPos is Y + 1,
    mapSize(Size), NewPos =< Size, !,    
    retractall(playerPosition(_, _)), assertz(playerPosition(X, NewPos)),
    moveTick('Bergerak ke bawah', true).
moveDown :-
    write('Gagal bergerak ke bawah!'), nl,
    moveFail.
