:- include('fact.pl').
:- include('skills.pl').
:- include('util.pl').

:- dynamic(enemyBattlePokemon/1). % enemyBattlePokemon(Id)
:- dynamic(playerBattlePokemon/1). % playerBattlePokemon(Id)
:- dynamic(isInBattle/1). % isInBattle(IB) # 0 is not in battle, 1 is in battle.

:- dynamic(hpLossEffect/3). % hpLossEffect(Id, Amount, TurnsLeft)
:- dynamic(hpGainPercEffect/3). % hpGainPercEffect(Id, Perc, TurnsLeft)
:- dynamic(failAttackEffect/3). % failAttackEffect(Id, Perc, TurnsLeft)
:- dynamic(defendEffect/3). % defendEffect(Id, Perc, TurnsLeft)
:- dynamic(bubbleEffect/1). % bubbleEffect(Id)

:- dynamic(currHp/2). % currHp(Id, HP)

:- dynamic(pokemonOfId/2). % Temporary Id, Pokemon
:- dynamic(levelOfId/2). % Temporary Id, Level

superEfektif(fire, ice).
superEfektif(water, fire).
superEfektif(water, rock).
superEfektif(electric, water).
superEfektif(electric, flying).
superEfektif(rock, fire).
superEfektif(rock, flying).
superEfektif(rock, ice).
superEfektif(ice, flying).

tidakEfektif(fire, water).
tidakEfektif(fire, rock).
tidakEfektif(fire, fire).
tidakEfektif(water, electric).
tidakEfektif(water, water).
tidakEfektif(electric, electric).
tidakEfektif(electric, rock).
tidakEfektif(flying, electric).
tidakEfektif(flying, rock).
tidakEfektif(flying, ice).
tidakEfektif(rock, water).
tidakEfektif(rock, rock).
tidakEfektif(ice, fire).
tidakEfektif(ice, rock).
tidakEfektif(ice, water).
tidakEfektif(ice, ice).
tidakEfektif(normal, rock).

baseExpRarity(common, 20).
baseExpRarity(rare, 30).
baseExpRarity(epic, 40).
baseExpRarity(legendary, 50).

baseExpGivenRarity(common, 10).
baseExpGivenRarity(rare, 20).
baseExpGivenRarity(epic, 30).
baseExpGivenRarity(legendary, 40).

modifierType(_, OldDamage, OldDamage).

modifierType(S1, P2, OldDamage, NewDamage) :-
    skillType(S1, T1),
    type(P2, T2),
    \+ superEfektif(T1, T2),
    \+ tidakEfektif(T1, T2),
    NewDamage is OldDamage.

modifierType(S1, P2, OldDamage, NewDamage) :-
    skillType(S1, T1),
    type(P2, T2),
    superEfektif(T1, T2),
    \+ tidakEfektif(T1, T2),
    NewDamage is OldDamage  + (OldDamage // 2).

modifierType(S1, P2, OldDamage, NewDamage) :-
    skillType(S1, T1),
    type(P2, T2),
    \+ superEfektif(T1, T2),
    tidakEfektif(T1, T2),
    NewDamage is OldDamage // 2.

/* Skill attack */
calcAppliedDamage(Id1, S1, Id2, Damage) :-
    \+ bubbleEffect(Id1),
    pokemonOfId(Id1, P2),
    skillPower(S1, Power), atk(Id1, Atk), def(Id2, Def),
    Damage1 is Power * Atk // Def // 5,
    modifierType(S1, P2, Damage1, Damage).

/* Skill attack, attacker has bubble effect */
calcAppliedDamage(Id1, S1, Id2, Damage) :-
    bubbleEffect(Id1),
    pokemonOfId(Id1, P2),
    skillPower(S1, Power), atk(Id1, Atk), def(Id2, Def),
    Damage1 is Power * (Atk - 3) // Def // 5,
    modifierType(S1, P2, Damage1, Damage).

/* Standard attack */
calcAppliedDamage(Id1, Id2, Damage) :-
    \+ bubbleEffect(Id1),
    atk(Id1, Atk), def(Id2, Def),
    Damage is Atk // Def // 5.

/* Standard attack, attacker has bubble effect */
calcAppliedDamage(Id1, Id2, Damage) :-
    bubbleEffect(Id1),
    atk(Id1, Atk), def(Id2, Def),
    Damage is (Atk - 5) // Def // 5.

level(Exp, Pokemon, Level) :-
    integer(Exp),
    rarity(Pokemon, Rarity),
    baseExpRarity(Rarity, BaseExp),
    levelAcc(Exp, BaseExp, 0, Level).
level(Exp, Pokemon, Level) :-
    integer(Level),
    Level > 0,
    rarity(Pokemon, Rarity),
    baseExpRarity(Rarity, BaseExp),
    L1 is Level - 1,
    Exp is BaseExp * (L1 * Level) // 2.

levelAcc(Exp, BaseExp, Acc, Acc) :-
    Exp < BaseExp * Acc.
levelAcc(Exp, BaseExp, Acc, Level) :-
    Exp >= BaseExp * Acc,
    Exp2 is Exp - BaseExp * Acc,
    Acc2 is Acc + 1,
    levelAcc(Exp2, BaseExp, Acc2, Level).

expGained(Id, Exp) :-
    pokemonOfId(Id, P),
    levelOfId(Id, Level),
    rarity(P, Rarity),
    baseExpGivenRarity(Rarity, BaseExp),
    Exp is BaseExp + Level * 2.

hp(Id, HP) :-
    pokemonOfId(Id, P),
    levelOfId(Id, Level),
    baseHp(P, HP1),
    HP is HP1 + 2 * Level.

atk(Id, Atk) :-
    pokemonOfId(Id, P),
    levelOfId(Id, Level),
    baseAtk(P, ATK1),
    Atk is ATK1 + Level.

def(Id, Def) :-
    \+ defendEffect(Id, _, _),
    pokemonOfId(Id, P),
    levelOfId(Id, Level),
    baseDef(P, DEF1),
    Def is DEF1 + Level.

def(Id, Def) :-
    defendEffect(Id, DefPerc, _),
    levelOfId(Id, Level),
    pokemonOfId(Id, P),
    baseDef(P, DEF1),
    Def is (DEF1 + (Level - 5) * (100 + DefPerc) // 100).

attack :-
    isInBattle(1),
    enemyTurn(1).

defend :-
    isInBattle(1),
    enemyTurn(2).

switch(_IdDeck, _IdTas) :-
    isInBattle(1).
    % If tas is already implemented

skill(SkillOrder) :-
    SkillOrder == 1,
    isInBattle(1),
    enemyTurn(3).

skill(SkillOrder) :-
    SkillOrder == 2,
    playerBattlePokemon(PId),
    levelOfId(PId, Level),
    Level >= 5,
    isInBattle(1),
    enemyTurn(4).

enemyTurn(PlayerDecision) :-
    isInBattle(1),
    random(1, 5, EnemyDecision),
    processBattle(PlayerDecision, EnemyDecision).

changeHp(Id, Difference) :-
    currHp(Id, OldHp),
    clamp(OldHp + Difference, 0, 100000, NewHp),
    retract(currHp(Id, OldHp)), assertz(currHp(Id, NewHp)),
    pokemonOfId(Id, Pokemon), pokemonName(Pokemon, Name), hp(Id, MaxHp),
    format('HP ~s ~d/~d\n', [Name, NewHp, MaxHp]).

isEnemyFirst(PlayerDecision, EnemyDecision) :-
    EnemyDecision == 2,
    PlayerDecision \= 2.

applySkillEffect(Id, ember) :-
    retractall(hpLossEffect(Id, _, _)), assertz(hpLossEffect(Id, 3, 2)),
    pokemonOfId(Id, Pokemon), pokemonName(Pokemon, Name),
    format("Applied burn to ~s for ~d turns \n", [Name, 2]).

applySkillEffect(Id, fireSpin) :-
    retractall(hpLossEffect(Id, _, _)), assertz(hpLossEffect(Id, 5, 2)),
    pokemonOfId(Id, Pokemon), pokemonName(Pokemon, Name),
    format("Applied fire spin to ~s for ~d turns \n", [Name, 2]).

applySkillEffect(Id, bubble) :-
    retractall(bubbleEffect(Id)), assertz(bubbleEffect(Id)),
    pokemonOfId(Id, Pokemon), pokemonName(Pokemon, Name),
    format("Applied bubble to ~s for the rest of the battle \n", [Name]).

applySkillEffect(Id, thunderShock) :-
    retractall(failAttackEffect(Id, _, _)), assertz(failAttackEffect(Id, 30, 1)),
    pokemonOfId(Id, Pokemon), pokemonName(Pokemon, Name),
    format("Applied thunder shock to ~s for ~d turns \n", [Name, 1]).

/*
PlayerDecision and EnemyDecision each correlates to:
1. attack
2. defend
3. skill 1
4. skill 2
*/
processBattle(PlayerDecision, EnemyDecision) :-
    isEnemyFirst(PlayerDecision, EnemyDecision),
    processEnemy(EnemyDecision),
    processPlayer(PlayerDecision),
    battleTick.

processBattle(PlayerDecision, EnemyDecision) :-
    \+ isEnemyFirst(PlayerDecision, EnemyDecision),
    processPlayer(PlayerDecision),
    processEnemy(EnemyDecision),
    battleTick.

processPlayer(PlayerDecision) :-
    PlayerDecision == 1,
    playerBattlePokemon(PId),
    pokemonOfId(PId, PlayerPokemon), pokemonName(PlayerPokemon, NameP),
    pokemonOfId(EId, EnemyPokemon), pokemonName(EnemyPokemon, NameE),
    format('~s menyerang ~s!\n', [NameP, NameE]),
    (
        (
            failAttackEffect(PId, FailPerc, _),
            random(0, 100, X),
            X =< FailPerc
        ) ; \+ failAttackEffect(PId, FailPerc, _)
        -> (
            enemyBattlePokemon(EId),
            calcAppliedDamage(PId, EId, DamageToEnemy),
            format('Damage: ~d\n', [DamageToEnemy]),
            changeHp(EId, -DamageToEnemy)
        )
        ; true
    ).

processPlayer(PlayerDecision) :-
    PlayerDecision == 2,
    playerBattlePokemon(PId),
    pokemonOfId(PId, PlayerPokemon), pokemonName(PlayerPokemon, NameP),
    format('~s dalam posisi bertahan! Defense naik 30%% untuk 1 turn.\n', [NameP]),
    retractall(defendEffect(PId, _, _)),
    assertz(defendEffect(PId, 30, 1)).

processPlayer(PlayerDecision) :-
    PlayerDecision == 3,
    playerBattlePokemon(PId),
    pokemonOfId(PId, PlayerPokemon), pokemonName(PlayerPokemon, NameP),
    skill1(PlayerPokemon, Skill1), skillName(Skill1, NameS),
    format('~s menggunakan skill "~s"!\n', [NameP, NameS]),
    enemyBattlePokemon(EId),
    (   
        ( 
            (
                failAttackEffect(PId, FailPerc, _),
                random(0, 100, X),
                X =< FailPerc
            ) ; \+ failAttackEffect(PId, FailPerc, _)
        ) 
        -> (
            pokemonOfId(PId, PlayerPokemon),
            calcAppliedDamage(PId, Skill1, EId, DamageToEnemy),
            format('Damage: ~d\n', [DamageToEnemy]),
            ( applySkillEffect(EId, Skill1); true ),
            changeHp(EId, -DamageToEnemy)
        )
        ; true
    ).

processPlayer(PlayerDecision) :-
    PlayerDecision == 4,
    playerBattlePokemon(PId), enemyBattlePokemon(EId),
    pokemonOfId(PId, PlayerPokemon), pokemonName(PlayerPokemon, NameP),
    skill2(PlayerPokemon, Skill2), skillName(Skill2, NameS),
    format('~s menggunakan skill "~s"!\n', [NameP, NameS]),
    (   
        ( 
            failAttackEffect(PId, FailPerc, _),
            random(0, 100, X),
            X =< FailPerc
        ) ; \+ failAttackEffect(PId, FailPerc, _)
        -> (
            pokemonOfId(PId, PlayerPokemon),
            calcAppliedDamage(PId, Skill2, EId, DamageToEnemy),
            ( applySkillEffect(EId, Skill2); true ),
            format('Damage: ~d\n', [DamageToEnemy]),
            changeHp(EId, -DamageToEnemy)
        )
        ; true
    ).

processEnemy(EnemyDecision) :-
    EnemyDecision == 1,
    enemyBattlePokemon(EId), playerBattlePokemon(PId),
    pokemonOfId(EId, EnemyPokemon), pokemonName(EnemyPokemon, NameE),
    pokemonOfId(PId, PlayerPokemon), pokemonName(PlayerPokemon, NameP),
    format('~s menyerang ~s!\n', [NameE, NameP]),
    playerBattlePokemon(PId),
    (   
        ( 
            failAttackEffect(EId, FailPerc, _),
            random(0, 100, X),
            X =< FailPerc
        ) ; \+ failAttackEffect(PId, FailPerc, _)
        -> (
            calcAppliedDamage(EId, PId, DamageToPlayer),
            format('Damage: ~d\n', [DamageToPlayer]),
            changeHp(PId, -DamageToPlayer)
        ) ; \+ failAttackEffect(EId, FailPerc, _)
        ; true
    ).

processEnemy(EnemyDecision) :-
    EnemyDecision == 2,
    enemyBattlePokemon(EId),
    pokemonOfId(EId, EnemyPokemon), pokemonName(EnemyPokemon, NameE),
    format('~s dalam posisi bertahan! Defense naik 30%% untuk 1 turn.\n', [NameE]),
    retractall(defendEffect(EId, _, _)), assertz(defendEffect(EId, 30, 1)).

processEnemy(EnemyDecision) :-
    EnemyDecision == 3,
    enemyBattlePokemon(EId), playerBattlePokemon(PId),
    pokemonOfId(EId, EnemyPokemon), pokemonName(EnemyPokemon, NameE),
    skill1(EnemyPokemon, Skill1), skillName(Skill1, NameS),
    format('~s menggunakan skill "~s"!\n', [NameE, NameS]),
    (   
        ( 
            failAttackEffect(EId, FailPerc, _),
            random(0, 100, X),
            X =< FailPerc
        ) ; \+ failAttackEffect(EId, FailPerc, _)
        -> (
            pokemonOfId(EId, EnemyPokemon),
            calcAppliedDamage(EId, Skill1, PId, DamageToPlayer),
            format('Damage: ~d\n', [DamageToPlayer]),
            ( applySkillEffect(PId, Skill1); true ),
            changeHp(PId, -DamageToPlayer)
        )
        ; true
    ).

processEnemy(EnemyDecision) :-
    EnemyDecision == 4,
    enemyBattlePokemon(EId), playerBattlePokemon(PId),
    pokemonOfId(EId, EnemyPokemon), pokemonName(EnemyPokemon, NameE),
    skill2(EnemyPokemon, Skill2), skillName(Skill2, NameS),
    format('~s menggunakan skill "~s"!\n', [NameE, NameS]),
    (   
        ( 
            failAttackEffect(EId, FailPerc, _),
            random(0, 100, X),
            X =< FailPerc
        ) ; \+ failAttackEffect(EId, FailPerc, _)
        -> (  
            pokemonOfId(EId, EnemyPokemon),
            calcAppliedDamage(EId, Skill2, PId, DamageToPlayer),
            format('Damage: ~d\n', [DamageToPlayer]),
            ( applySkillEffect(PId, Skill2); true ),
            changeHp(PId, -DamageToPlayer)
        )
        ; true
    ).

battleTick :-
    isInBattle(1),
    % apply effects
    ( hpGainPercEffect(Id, Perc, TurnsLeft),
      currHp(Id, HP),
      changeHp(Id, HP * Perc // 100); true ),
    ( hpLossEffect(Id, Amount, TurnsLeft),
      changeHp(Id, -Amount)
    ; true ),
    % decrement each effect
    ( hpLossEffect(Id, Amount, TurnsLeft) ->
        retract(hpLossEffect(Id, Amount, TurnsLeft)),
        (TurnsLeft > 1 -> assertz(hpLossEffect(Id, Amount, TurnsLeft - 1)) ; true)
    ; true ),
    ( hpGainPercEffect(Id, Perc, TurnsLeft) ->
        retract(hpGainPercEffect(Id, Perc, TurnsLeft)),
        (TurnsLeft > 1 -> assertz(hpGainPercEffect(Id, Perc, TurnsLeft - 1)) ; true)
    ; true ),
    ( failAttackEffect(Id, Perc, TurnsLeft) ->
        retract(failAttackEffect(Id, Perc, TurnsLeft)),
        (TurnsLeft > 1 -> assertz(failAttackEffect(Id, Perc, TurnsLeft - 1)) ; true)
    ; true ),
    ( defendEffect(Id, Perc, TurnsLeft) ->
        retract(defendEffect(Id, Perc, TurnsLeft)),
        (TurnsLeft > 1 -> assertz(defendEffect(Id, Perc, TurnsLeft - 1)) ; true)
    ; true ).

enterBattle :-
    retractall(isInBattle(0)),
    assertz(isInBattle(1)),
    retractall(hpLossEffect(_, _, _)),
    retractall(hpGainPercEffect(_, _, _)),
    retractall(failAttackEffect(_, _, _)),
    retractall(defendEffect(_, _, _)),
    retractall(bubbleEffect(_)),
    retractall(currHp(_, _)),  
    playerBattlePokemon(PId),
    enemyBattlePokemon(EId),  
    ( currHp(PId, _) -> true ; 
        hp(PId, HP1),
        assertz(currHp(PId, HP1)) ),
    ( currHp(EId, _) -> true ; 
        hp(EId, HP2),
        assertz(currHp(EId, HP2)) ).