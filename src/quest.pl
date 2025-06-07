:- dynamic(stat/3). % stat(Type, Type2, Count)

:- dynamic(currentQuests/5). % currentQuests(ID, Type, Type2, Start, Goal)
:- dynamic(questIdCounter/1). % questIdCounter(ID)

questTypes([damageDealt, damageTaken, superEffective, winStreak, battleWin, catchSuccess, catchSuccessRarity, catchSuccessType, battleCount, levelUp]).

resetStats :-
    forall(stat(_, _, _), retractall(stat(_, _, _))),
    retractall(currentQuests(_)),
    retractall(questIdCounter(_)),
    questTypes(QuestTypes),
    forall(member(QuestType, QuestTypes), 
        (   (stat(QuestType, none, 0) 
            ; QuestType = catchSuccessRarity
            ; QuestType = catchSuccessType  ) -> true
        ;   assertz(stat(QuestType, none, 0))
        )
    ),
    (member(catchSuccessRarity, QuestTypes) ->
            findall(Rarity, rarity(_, Rarity), Rarities),
            forall(member(R, Rarities),
                (   stat(catchSuccessRarity, R, 0) -> true
                ;   assertz(stat(catchSuccessRarity, R, 0))
                )
            )
        ;   true
    ),    
    (member(catchSuccessType, QuestTypes) ->
            findall(Type, type(_, Type), Types),
            forall(member(T, Types),
                (   stat(catchSuccessType, T, 0) -> true
                ;   assertz(stat(catchSuccessType, T, 0))
                )
            )
        ;   true
    ),    
    assertz(questIdCounter(0)).

questFormat(damageDealt, 'Serang musuh dengan memberikan damage sebanyak %d').
questFormat(damageTaken, 'Diserang musuh dengan menerima damage sebanyak %d').
questFormat(superEffective, 'Serang musuh dengan memberikan super effective damage %d kali').
questFormat(winStreak, 'Menang bertarung dengan streak %d kali').
questFormat(battleWin, 'Menang bertarung %d kali').
questFormat(catchSuccess, 'Berhasil menangkap pokemon %d kali').
questFormat(catchSuccessRarity, 'Berhasil menangkap pokemon dengan rarity %s sebanyak %d kali').
questFormat(catchSuccessType, 'Berhasil menangkap pokemon dengan type %s sebanyak %d kali').
questFormat(battleCount, 'Bertarung dengan pokemon %d kali').
questFormat(levelUp, 'Level up pokemon %d kali').

printQuest(ID) :-
    currentQuests(ID, Type1, Type2, Start, Goal),
    Type2 = none, !,
    stat(Type1, none, Current), RelativeGoal is Goal - Start, RelativeCurrent is Current - Start,
    questFormat(Type1, Format), format(Format, [RelativeGoal]),
    format('. Saat ini: %d/%d', [RelativeCurrent, RelativeGoal]).
printQuest(ID) :-
    currentQuests(ID, Type1, Type2, Start, Goal),
    Type2 \= none, !,
    stat(Type1, Type2, Current), RelativeGoal is Goal - Start, RelativeCurrent is Current - Start,
    questFormat(Type1, Format), format(Format, [Type2, RelativeGoal]),
    format('. Saat ini: %d/%d', [RelativeCurrent, RelativeGoal]).

showQuests :-
    findall(ID, currentQuests(ID, _, _, _, _), QuestIDs),
    (QuestIDs = [] 
        ->  write('Tidak ada quest saat ini.'), nl 
        ;   write('Daftar quest saat ini:'), nl,
            forall(
                nth1(Idx, QuestIDs, ID),
                (write(Idx), write('. '), printQuest(ID), nl)
            )
    ).

getNextQuestId(ID) :-
    questIdCounter(ID),
    NextID is ID + 1,
    retract(questIdCounter(ID)),
    assertz(questIdCounter(NextID)).

generateQuest :-
    findall(currentQuests(ID, _, _, _, _), currentQuests(ID, _, _, _, _), L),
    length(L, Count),
    Count < 3, !,
    questTypes(QuestTypes),
    randomMember(QuestTypes, QuestType),
    generateQuest(QuestType).
generateQuest :- !.

generateQuestChance :- random(1, 11, Chance), (Chance =< 3 -> generateQuest ; true).

generateQuest(damageDealt) :-
    random(1, 21, X), Goal is X * 100, stat(damageDealt, none, Current),
    NewGoal is Current + Goal,    
    getNextQuestId(Id),
    assertz(currentQuests(Id, damageDealt, none, Current, NewGoal)),
    questFormat(damageDealt, Format),
    write('[Quest baru]: '), format(Format, [Goal]), write('!'), nl.
generateQuest(damageTaken) :-
    random(1, 21, X), Goal is X * 100, stat(damageTaken, none, Current),
    NewGoal is Current + Goal,
    getNextQuestId(Id),
    assertz(currentQuests(Id, damageTaken, none, Current, NewGoal)),
    questFormat(damageTaken, Format),
    write('[Quest baru]: '), format(Format, [Goal]), write('!'), nl.
generateQuest(superEffective) :-
    random(1, 6, Goal), stat(superEffective, none, Current),
    NewGoal is Current + Goal,
    getNextQuestId(Id),
    assertz(currentQuests(Id, superEffective, none, Current, NewGoal)),
    questFormat(superEffective, Format),
    write('[Quest baru]: '), format(Format, [Goal]), write('!'), nl.
generateQuest(winStreak) :-
    random(1, 4, Goal), stat(winStreak, none, Current),    
    retract(stat(winStreak, none, Current)), assertz(stat(winStreak, none, 0)),
    getNextQuestId(Id),
    assertz(currentQuests(Id, winStreak, none, 0, Goal)),
    questFormat(winStreak, Format),
    write('[Quest baru]: '), format(Format, [Goal]), write('!'), nl.
generateQuest(battleWin) :-
    random(1, 6, Goal), stat(battleWin, none, Current),
    NewGoal is Current + Goal,
    getNextQuestId(Id),
    assertz(currentQuests(Id, battleWin, none, Current, NewGoal)),
    questFormat(battleWin, Format),
    write('[Quest baru]: '), format(Format, [Goal]), write('!'), nl.
generateQuest(catchSuccess) :-
    random(1, 6, Goal), stat(catchSuccess, none, Current),
    NewGoal is Current + Goal,
    getNextQuestId(Id),
    assertz(currentQuests(Id, catchSuccess, none, Current, NewGoal)),
    questFormat(catchSuccess, Format),
    write('[Quest baru]: '), format(Format, [Goal]), write('!'), nl.
generateQuest(catchSuccessRarity) :-
    findall(Rarity, rarity(_, Rarity), Rarities),    
    randomMember(Rarities, Rarity),
    generateQuest(catchSuccessRarity, Rarity).
generateQuest(catchSuccessType) :-
    findall(Type, type(_, Type), Types),
    randomMember(Types, Type),
    generateQuest(catchSuccessType, Type).
generateQuest(battleCount) :-
    random(1, 6, Goal), stat(battleCount, none, Current),
    NewGoal is Current + Goal,
    getNextQuestId(Id),
    assertz(currentQuests(Id, battleCount, none, Current, NewGoal)),
    questFormat(battleCount, Format),
    write('[Quest baru]: '), format(Format, [Goal]), write('!'), nl.
generateQuest(levelUp) :-
    random(1, 6, Goal), stat(levelUp, none, Current),
    NewGoal is Current + Goal,
    getNextQuestId(Id),
    assertz(currentQuests(Id, levelUp, none, Current, NewGoal)),
    questFormat(levelUp, Format),
    write('[Quest baru]: '), format(Format, [Goal]), write('!'), nl.

generateQuest(catchSuccessRarity, Rarity) :-    
    stat(catchSuccessRarity, Rarity, Current),
    random(1, 4, Goal), NewGoal is Current + Goal,
    getNextQuestId(Id),
    assertz(currentQuests(Id, catchSuccessRarity, Rarity, Current, NewGoal)),
    questFormat(catchSuccessRarity, Format),
    write('[Quest baru]: '), format(Format, [Rarity, Goal]), write('!'), nl.
generateQuest(catchSuccessType, Type) :-
    stat(catchSuccessType, Type, Current),
    random(1, 4, Goal), NewGoal is Current + Goal,
    getNextQuestId(Id),
    assertz(currentQuests(Id, catchSuccessType, Type, Current, NewGoal)),
    questFormat(catchSuccessType, Format),
    write('[Quest baru]: '), format(Format, [Type, Goal]), write('!'), nl.

isQuestDone(_, Type, none, _, Goal) :- stat(Type, none, Current), Current >= Goal.
isQuestDone(_, Type, Type2, _, Goal) :- stat(Type, Type2, Current), Current >= Goal.

questTick :-
    forall(currentQuests(ID, Type, Type2, Start, Goal), 
        (
            isQuestDone(ID, Type, Type2, Start, Goal) ->
                retract(currentQuests(ID, Type, Type2, Start, Goal)),
                write('Quest selesai: '), 
                questFormat(Type, Format),
                (
                    Type2 = none 
                    ->  format(Format, [Goal]), write('!'), nl
                    ;   format(Format, [Type2, Goal]), write('!'), nl
                ),
                giveQuestReward
            ; true
        )
    ).

giveQuestReward :- random(1, 4, RewardType), giveQuestReward(RewardType).
giveQuestReward(1) :-
    forall(partyDeck(_, PId), 
        (
            expOfId(PId, Exp),
            level(Exp, Species, Level), NewLevel is Level + 1,
            level(NewExp, Species, NewLevel), ExpDiff is NewExp - Exp,
            gainExp(PId, ExpDiff)
        )
    ),
    write('Semua Pokemon di party mendapatkan EXP!'), nl.
giveQuestReward(2) :-
    forall(partyDeck(_, PId), 
        (
            hp(PId, MaxHP),
            HpChange is (MaxHP * 20 // 100),
            changeHp(PId, HpChange)
        )
    ),
    write('Semua Pokemon di party mendapatkan penyembuhan HP sebesar 20% dari total max HP masing-masing.'), nl.
giveQuestReward(3) :-
    itemsInBag(_, Count),
    bagSize(BagSize),
    (Count < BagSize 
        ->  insertItem(-1),
            write('Kamu mendapatkan Pokeball gratis!'), nl
        ;   write('Tas penuh! Tidak dapat memberikan Pokeball gratis.'), nl
    ).