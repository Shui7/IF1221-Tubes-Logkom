:- dynamic(partyDeck/2). % partyDeck(deckIdx, pokemonId), deckIdx = 0..3

:- dynamic(enemyBattlePokemon/1). % enemyBattlePokemon(Id)
:- dynamic(playerBattlePokemon/1). % playerBattlePokemon(Id)
:- dynamic(isInBattle/1). % isInBattle(IB) # 0 is not in battle, 1 is in battle.

:- dynamic(hpLossEffect/3). % hpLossEffect(Id, Amount, TurnsLeft)
:- dynamic(failAttackEffect/3). % failAttackEffect(Id, Perc, TurnsLeft)
:- dynamic(defendEffect/3). % defendEffect(Id, Perc, TurnsLeft)
:- dynamic(bubbleEffect/1). % bubbleEffect(Id)
:- dynamic(confusedEffect/1). % confusedEffect(Id)
:- dynamic(sleepEffect/2). % sleepEffect(Id, TurnsLeft)

:- dynamic(currHp/2). % currHp(Id, HP)

:- dynamic(skillCooldown/3). % skillCooldown(Id, Skill, TurnsLeft)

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

printHealth(Hp, MaxHp, N) :-
  X is Hp * N // MaxHp,  
  Y is N - X,
  printRepeat(X, '#'), printRepeat(Y, ' ').

printBattle :-
  isInBattle(1),
  playerBattlePokemon(PId), enemyBattlePokemon(EId),
  pokemonEntity(PId, PlayerPokemon), pokemonName(PlayerPokemon, NameP),
  pokemonEntity(EId, EnemyPokemon), pokemonName(EnemyPokemon, NameE),
  currHp(PId, HpP), currHp(EId, HpE),
  hp(PId, MaxHpP), hp(EId, MaxHpE),
  levelOfId(PId, PLevel), levelOfId(EId, ELevel),
  ascii(PlayerPokemon, back, PlayerPrint),
  ascii(EnemyPokemon, front, EnemyPrint),
  length(PlayerPrint, PlayerLength),
  format('|============================================================|', []), printRepeat(38, ' '), writeListMember(EnemyPrint, 0, 100), nl,
  format('|                                                             \\', []),  printRepeat(37, ' '), writeListMember(EnemyPrint, 1, 100), nl,
  format('|  %-10s Level %-2d                                         \\', [NameE, ELevel]), printRepeat(36, ' '), writeListMember(EnemyPrint, 2, 100), nl,
  write('|  ['), printHealth(HpE, MaxHpE, 55), write(']    \\'),  printRepeat(35, ' '), writeListMember(EnemyPrint, 3, 100), nl,  
  format('|                                                  %3d / %-3d     \\', [HpE, MaxHpE]),  printRepeat(34, ' '), writeListMember(EnemyPrint, 4, 100), nl,
  format('|                                                                 \\', []),  printRepeat(33, ' '), writeListMember(EnemyPrint, 5, 100), nl,
  format('|==================================================================|', []), printRepeat(32, ' '), writeListMember(EnemyPrint, 6, 100), nl,
  forall(between(0, 24, I), (
    I2 is I - (32 - PlayerLength), writeListMember(PlayerPrint, I2, 100),
    I3 is I + 7, writeListMember(EnemyPrint, I3, 100),
    nl
  )),
  I2 is 25 - (32 - PlayerLength), writeListMember(PlayerPrint, I2, 100), printRepeat(38, ' '), format('|============================================================|', []), nl,
  I3 is 26 - (32 - PlayerLength), writeListMember(PlayerPrint, I3, 100), printRepeat(37, ' '), format('/                                                             |', []), nl,
  I4 is 27 - (32 - PlayerLength), writeListMember(PlayerPrint, I4, 100), printRepeat(36, ' '), format('/    %-10s Level %-2d                                       |', [NameP, PLevel]), nl,
  I5 is 28 - (32 - PlayerLength), writeListMember(PlayerPrint, I5, 100), printRepeat(35, ' '), write('/    ['), printHealth(HpP, MaxHpP, 55), write(']  |'), nl,
  I6 is 29 - (32 - PlayerLength), writeListMember(PlayerPrint, I6, 100), printRepeat(34, ' '), format('/                                                     %3d / %-3d  |', [HpP, MaxHpP]), nl,
  I7 is 30 - (32 - PlayerLength), writeListMember(PlayerPrint, I7, 100), printRepeat(33, ' '), format('/                                                                 |', []), nl,
  I8 is 31 - (32 - PlayerLength), writeListMember(PlayerPrint, I8, 100), printRepeat(32, ' '), format('|==================================================================|', []), nl.

modifierType(_, S1, P2, OldDamage, NewDamage) :-
  skillType(S1, T1),
  type(P2, T2),
  \+ superEfektif(T1, T2),
  \+ tidakEfektif(T1, T2), !,
  NewDamage is OldDamage.

modifierType(Id1, S1, P2, OldDamage, NewDamage) :-
  skillType(S1, T1),
  type(P2, T2),
  superEfektif(T1, T2),
  \+ tidakEfektif(T1, T2), !,
  playerBattlePokemon(PId), 
  ( PId == Id1 -> 
    stat(superEfektif, none, OldCount), NewCount is OldCount + 1,
    retract(stat(superEfektif, none, OldCount)), assertz(stat(superEfektif, none, NewCount))
  ; true),  
  NewDamage is OldDamage  + (OldDamage // 2).

modifierType(_, S1, P2, OldDamage, NewDamage) :-
  skillType(S1, T1),
  type(P2, T2),
  \+ superEfektif(T1, T2),
  tidakEfektif(T1, T2), !,
  NewDamage is OldDamage // 2.

/* Skill attack */
calcAppliedDamage(Id1, S1, Id2, Damage) :-
  \+ bubbleEffect(Id1), !,
  pokemonEntity(Id1, P2),
  skillPower(S1, Power), atk(Id1, Atk), def(Id2, Def),
  ( defendEffect(Id2, DefPerc, _) -> Def2 is Def * (100 + DefPerc) // 100 ; Def2 is Def ),
  Damage1 is Power * Atk * 5 // Def2,
  modifierType(Id1, S1, P2, Damage1, Damage).

/* Skill attack, attacker has bubble effect */
calcAppliedDamage(Id1, S1, Id2, Damage) :-
  bubbleEffect(Id1), !,
  pokemonEntity(Id1, P2),
  skillPower(S1, Power), atk(Id1, Atk), def(Id2, Def),
  ( defendEffect(Id2, DefPerc, _) -> Def2 is Def * (100 + DefPerc) // 100 ; Def2 is Def ),
  Damage1 is Power * (Atk - 5) * 5 // Def2,
  modifierType(Id1, S1, P2, Damage1, Damage).

/* Standard attack */
calcAppliedDamage(Id1, Id2, Damage) :-
  \+ bubbleEffect(Id1), !,
  atk(Id1, Atk), def(Id2, Def),
  ( defendEffect(Id2, DefPerc, _) -> Def2 is Def * (100 + DefPerc) // 100 ; Def2 is Def ),
  Damage is Atk * 5 // Def2.

/* Standard attack, attacker has bubble effect */
calcAppliedDamage(Id1, Id2, Damage) :-
  bubbleEffect(Id1), !,
  atk(Id1, Atk), def(Id2, Def),
  ( defendEffect(Id2, DefPerc, _) -> Def2 is Def * (100 + DefPerc) // 100 ; Def2 is Def ),
  Damage is (Atk - 5) * 5 // Def2.

level(Exp, Pokemon, Level) :-
  integer(Exp), !,
  rarity(Pokemon, Rarity),
  baseExpRarity(Rarity, BaseExp),
  levelAcc(Exp, BaseExp, 0, Level).
level(Exp, Pokemon, Level) :-
  integer(Level),
  Level > 0, !,
  rarity(Pokemon, Rarity),
  baseExpRarity(Rarity, BaseExp),
  L1 is Level - 1,
  Exp is BaseExp * (L1 * Level) // 2.

levelAcc(Exp, BaseExp, Acc, Acc) :-
  Exp < BaseExp * Acc, !.
levelAcc(Exp, BaseExp, Acc, Level) :-
  Exp >= BaseExp * Acc,
  Exp2 is Exp - BaseExp * Acc,
  Acc2 is Acc + 1,
  levelAcc(Exp2, BaseExp, Acc2, Level).

expGained(Id, Exp) :-
  pokemonEntity(Id, P),
  levelOfId(Id, Level),
  rarity(P, Rarity),
  baseExpGivenRarity(Rarity, BaseExp),
  Exp is BaseExp + Level * 2.

levelOfId(Id, Level) :-
  expOfId(Id, Exp), pokemonEntity(Id, Pokemon),
  level(Exp, Pokemon, Level).

gainExpFromEnemy(Id1, Id2) :-
  expGained(Id2, ExpDiff), gainExp(Id1, ExpDiff).

gainExp(Id1, ExpDiff) :-
  expOfId(Id1, OldExp),
  NewExp is OldExp + ExpDiff,
  levelOfId(Id1, OldLevel),
  retract(expOfId(Id1, OldExp)), assertz(expOfId(Id1, NewExp)),
  pokemonEntity(Id1, Pokemon), pokemonName(Pokemon, Name), levelOfId(Id1, NewLevel),
  format('%s mendapatkan %d experience!', [Name, ExpDiff]), nl,
  ( OldLevel < NewLevel -> 
    stat(levelUp, none, OldCount), NewCount is OldCount + 1,
    retract(stat(levelUp, none, OldCount)), assertz(stat(levelUp, none, NewCount)),
    format('Level up! %s naik ke level %d!', [Name, NewLevel]), nl,
    write('Stat meningkat: HP +2, ATK +1, DEF +1'), nl,
( NewLevel >= 15 
      ->  evolution(Pokemon, EvolvedPokemon),
          retractall(pokemonEntity(Id1, Pokemon)),
          assertz(pokemonEntity(Id1, EvolvedPokemon)),
          format('%s berevolusi menjadi %s!\n', [Name, EvolvedPokemon])
      ; true )
  ; true ).

gainCoins(Id) :-
  pokemonEntity(Id, P),
  rarity(P, Rarity),
  baseExpGivenRarity(Rarity, BaseExp),
  levelOfId(Id, Level),
  Coins is BaseExp * 2 * Level,
  pokecoins(CoinsOld), CoinsNew is CoinsOld + Coins,
  retract(pokecoins(CoinsOld)), assertz(pokecoins(CoinsNew)),
  format('Kamu mendapatkan %d koin! Koin kamu sekarang: %d\n', [Coins, CoinsNew]).

hp(Id, HP) :-
  pokemonEntity(Id, P),
  levelOfId(Id, Level),
  baseHp(P, HP1),
  HP is HP1 + 2 * Level.

atk(Id, Atk) :-
  pokemonEntity(Id, P),
  levelOfId(Id, Level),
  baseAtk(P, ATK1),
  Atk is ATK1 + Level.

def(Id, Def) :-
  \+ defendEffect(Id, _, _), !,
  pokemonEntity(Id, P),
  levelOfId(Id, Level),
  baseDef(P, DEF1),
  Def is DEF1 + Level.

def(Id, Def) :-
  defendEffect(Id, DefPerc, _), !,
  levelOfId(Id, Level),
  pokemonEntity(Id, P),
  baseDef(P, DEF1),
  Def is (DEF1 + (Level - 5) * (100 + DefPerc) // 100).

attack :-
  isInBattle(1),
  enemyTurn(1).

defend :-
  isInBattle(1),
  enemyTurn(2).

canUseSkill(Id, Skill) :-  
  ( skillCooldown(Id, Skill, _) 
    -> 
      skillName(Skill, NameS),
      format('Skill "%s" sedang cooldown selama 1 turn lagi!\n', [NameS]),
      !, fail
    ; true
  ).

skill(SkillOrder) :-
  SkillOrder == 1, !,
  isInBattle(1),
  playerBattlePokemon(PId), pokemonEntity(PId, Pokemon),
  skill1(Pokemon, Skill1), 
  canUseSkill(PId, Skill1),
  enemyTurn(3).

skill(SkillOrder) :-
  SkillOrder == 2, !,
  isInBattle(1),
  playerBattlePokemon(PId), levelOfId(PId, Level), pokemonEntity(PId, Pokemon),
  Level >= 5,  
  skill2(Pokemon, Skill2),
  canUseSkill(PId, Skill2),
  enemyTurn(4).

enemyTurn(PlayerDecision) :-
  isInBattle(1),
  random(1, 5, EnemyDecision),
  processBattle(PlayerDecision, EnemyDecision).

changeHp(Id, Difference) :-
  Difference \= 0,
  currHp(Id, OldHp),
  hp(Id, MaxHp),
  clamp(OldHp + Difference, 0, MaxHp, NewHp),
  NewHp \= OldHp, !,
  retract(currHp(Id, OldHp)), assertz(currHp(Id, NewHp)),
  pokemonEntity(Id, Pokemon), pokemonName(Pokemon, Name), hp(Id, MaxHp),
  Difference1 is NewHp - OldHp,  
  (enemyBattlePokemon(EId), EId == Id -> (
    stat(damageDealt, none, OldDamage), NewDamage is OldDamage + abs(Difference1),
    retract(stat(damageDealt, none, OldDamage)), assertz(stat(damageDealt, none, NewDamage))
  ) ; true),
  (playerBattlePokemon(PId), PId == Id -> (
    stat(damageTaken, none, OldDamage), NewDamage is OldDamage + abs(Difference1),
    retract(stat(damageTaken, none, OldDamage)), assertz(stat(damageTaken, none, NewDamage))
  ) ; true),
  format('HP %s %d/%d (%d)\n', [Name, NewHp, MaxHp, Difference1]).
changeHp(_, _) :- !.

isEnemyFirst(PlayerDecision, EnemyDecision) :-
  EnemyDecision == 2,
  PlayerDecision \= 2.

applySkillEffect(Id1, _, rest) :- !,
  hp(Id1, HP),
  changeHp(Id1, HP * 40 // 100),
  pokemonEntity(Id1, Pokemon), pokemonName(Pokemon, Name),
  retractall(sleepEffect(Id1, _)), assertz(sleepEffect(Id1, 2)),
  format('%s pulih 40%% HP dan tertidur selama 1 turn.\n', [Name]).

applySkillEffect(_, Id2, Skill) :-
  skillHasEffect(Skill),
  pokemonEntity(Id2, Pokemon), pokemonName(Pokemon, Name),
  Pokemon == mewtwo, !,
  format('%s kebal terhadap semua efek!\n', [Name]).

applySkillEffect(_, Id2, psychicBlast) :- !,
  (random(0, 100, X), X =< 20
  -> retractall(confusedEffect(Id2)), assertz(confusedEffect(Id2)),
     pokemonEntity(Id2, Pokemon), pokemonName(Pokemon, Name),
     format('Memberikan efek bingung ke %s selama 1 turn.\n', [Name])
  ; true).  

applySkillEffect(Id1, Id2, mindShock) :- !,
  assertz(skillCooldown(Id1, mindShock, 2)),
  enemyBattlePokemon(EId),
  (EId == Id1, partyDeck(_, OtherPId), OtherPId \= Id2
    -> forall((partyDeck(_, OtherPId), OtherPId \= Id2),
        (
            calcAppliedDamage(EId, mindShock, OtherPId, DamageToEnemy),
            changeHp(OtherPId, -DamageToEnemy),
            pokemonEntity(OtherPId, Pokemon), pokemonName(Pokemon, Name),
            format('Damage: %d\n', [DamageToEnemy]),
            format('%s terkena area damage!\n', [Name])
        ))
    ; true
  ).

applySkillEffect(_, Id2, ember) :- !,
  retractall(hpLossEffect(Id2, _, _)), assertz(hpLossEffect(Id2, 3, 2)),
  pokemonEntity(Id2, Pokemon), pokemonName(Pokemon, Name),
  format('Memberikan efek burn ke %s selama %d turn. \n', [Name, 2]).

applySkillEffect(_, Id2, fireSpin) :- !,
  retractall(hpLossEffect(Id2, _, _)), assertz(hpLossEffect(Id2, 5, 2)),
  pokemonEntity(Id2, Pokemon), pokemonName(Pokemon, Name),
  format('Memberikan efek fire spin ke %s selama %d turn. \n', [Name, 2]).

applySkillEffect(_, Id2, bubble) :- !,
  retractall(bubbleEffect(Id2)), assertz(bubbleEffect(Id2)),
  pokemonEntity(Id2, Pokemon), pokemonName(Pokemon, Name),
  format('Memberikan efek bubble ke %s selama battle. \n', [Name]).

applySkillEffect(_, Id2, thunderShock) :- !,
  retractall(failAttackEffect(Id2, _, _)), assertz(failAttackEffect(Id2, 30, 1)),
  pokemonEntity(Id2, Pokemon), pokemonName(Pokemon, Name),
  format('Memberikan efek thunder shock ke %s selama %d turn. \n', [Name, 1]).

applySkillEffect(_, _, _) :- !.

attackSucceeds(Id) :-
  \+ sleepEffect(Id, _),
  \+ confusedEffect(Id),
  failAttackEffect(Id, FailPerc, _), !,
  random(0, 100, X), 
  X >= FailPerc.
attackSucceeds(Id) :-
  \+ sleepEffect(Id, _),
  \+ confusedEffect(Id), 
  \+ failAttackEffect(Id, _, _), !.

attackFailReason(Id) :- confusedEffect(Id), !,
  pokemonEntity(Id, Pokemon), pokemonName(Pokemon, Name),
  format('%s sedang bingung!\n', [Name]).
attackFailReason(Id) :- sleepEffect(Id, _), !,
  pokemonEntity(Id, Pokemon), pokemonName(Pokemon, Name),
  format('%s sedang tidur!\n', [Name]).
attackFailReason(Id) :-
  pokemonEntity(Id, Pokemon), pokemonName(Pokemon, Name),  
  format('%s gagal menyerang!\n', [Name]), !.

/*
PlayerDecision and EnemyDecision each correlates to:
1. attack
2. defend
3. skill 1
4. skill 2
*/
processBattle(PlayerDecision, EnemyDecision) :-
  isEnemyFirst(PlayerDecision, EnemyDecision), !,
  processEnemy(EnemyDecision),
  (playerBattlePokemon(PId), currHp(PId, Hp), Hp =< 0 -> printBattle, pickPokemon ; true),
  battleWin, battleLost,
  processPlayer(PlayerDecision),
  battleTick.

processBattle(PlayerDecision, EnemyDecision) :-
  \+ isEnemyFirst(PlayerDecision, EnemyDecision), !,
  processPlayer(PlayerDecision),
  (playerBattlePokemon(PId), currHp(PId, Hp), Hp =< 0 -> printBattle, pickPokemon ; true),
  battleWin, battleLost,
  processEnemy(EnemyDecision),
  battleTick.

processPlayer(PlayerDecision) :-
  PlayerDecision == 1, isInBattle(1), !,
  playerBattlePokemon(PId), enemyBattlePokemon(EId),
  pokemonEntity(PId, PlayerPokemon), pokemonName(PlayerPokemon, NameP),
  pokemonEntity(EId, EnemyPokemon), pokemonName(EnemyPokemon, NameE),
  format('%s menyerang %s!\n', [NameP, NameE]),
  (attackSucceeds(PId)
  ->  calcAppliedDamage(PId, EId, DamageToEnemy),
      format('Damage: %d\n', [DamageToEnemy]),
      changeHp(EId, -DamageToEnemy)
  ;   attackFailReason(PId)
  ).

processPlayer(PlayerDecision) :-
  PlayerDecision == 2, isInBattle(1), !,
  playerBattlePokemon(PId),
  pokemonEntity(PId, PlayerPokemon), pokemonName(PlayerPokemon, NameP),
  format('%s dalam posisi bertahan! Defense naik 30%% untuk 1 turn.\n', [NameP]),
  retractall(defendEffect(PId, _, _)),
  assertz(defendEffect(PId, 30, 1)).

processPlayer(PlayerDecision) :-
  PlayerDecision == 3, isInBattle(1), !,
  playerBattlePokemon(PId), enemyBattlePokemon(EId),
  pokemonEntity(PId, PlayerPokemon), pokemonName(PlayerPokemon, NameP),
  skill1(PlayerPokemon, Skill1), skillName(Skill1, NameS),
  format('%s menggunakan skill "%s"!~n', [NameP, NameS]),
  (attackSucceeds(PId)
  ->  calcAppliedDamage(PId, Skill1, EId, DamageToEnemy),
      format('Damage: %d\n', [DamageToEnemy]),
      once(applySkillEffect(PId, EId, Skill1)),
      changeHp(EId, -DamageToEnemy)
  ;   attackFailReason(PId)
  ).

processPlayer(PlayerDecision) :-
  PlayerDecision == 4, isInBattle(1), !,
  playerBattlePokemon(PId), enemyBattlePokemon(EId),
  pokemonEntity(PId, PlayerPokemon), pokemonName(PlayerPokemon, NameP),
  skill2(PlayerPokemon, Skill2), skillName(Skill2, NameS),
  format('%s menggunakan skill "%s"!\n', [NameP, NameS]),
  (attackSucceeds(PId)
  ->  calcAppliedDamage(PId, Skill2, EId, DamageToEnemy),
      format('Damage: %d\n', [DamageToEnemy]),
      once(applySkillEffect(PId, EId, Skill2)),
      changeHp(EId, -DamageToEnemy)
  ;   attackFailReason(PId)
  ).

processPlayer(_) :- !.

processEnemy(EnemyDecision) :-
  EnemyDecision == 1, isInBattle(1), !,
  enemyBattlePokemon(EId), playerBattlePokemon(PId),
  pokemonEntity(EId, EnemyPokemon), pokemonName(EnemyPokemon, NameE),
  pokemonEntity(PId, PlayerPokemon), pokemonName(PlayerPokemon, NameP),
  format('%s menyerang %s!\n', [NameE, NameP]),
  (attackSucceeds(EId)
  ->  calcAppliedDamage(EId, PId, DamageToPlayer),
      format('Damage: %d\n', [DamageToPlayer]),
      changeHp(PId, -DamageToPlayer)
  ;   attackFailReason(EId)
  ).

processEnemy(EnemyDecision) :-
  EnemyDecision == 2, isInBattle(1), !,
  enemyBattlePokemon(EId),
  pokemonEntity(EId, EnemyPokemon), pokemonName(EnemyPokemon, NameE),
  format('%s dalam posisi bertahan! Defense naik 30%% untuk 1 turn.\n', [NameE]),
  retractall(defendEffect(EId, _, _)), assertz(defendEffect(EId, 30, 1)).

processEnemy(EnemyDecision) :-
  EnemyDecision == 3, isInBattle(1), !,
  enemyBattlePokemon(EId), playerBattlePokemon(PId),
  pokemonEntity(EId, EnemyPokemon), pokemonName(EnemyPokemon, NameE),
  skill1(EnemyPokemon, Skill1), skillName(Skill1, NameS),
  format('%s menggunakan skill "%s"!\n', [NameE, NameS]),
  (attackSucceeds(EId)
  ->  calcAppliedDamage(EId, Skill1, PId, DamageToPlayer),
      format('Damage: %d\n', [DamageToPlayer]),
      once(applySkillEffect(EId, PId, Skill1)),
      changeHp(PId, -DamageToPlayer)
  ;   attackFailReason(EId)
  ).

processEnemy(EnemyDecision) :-
  EnemyDecision == 4, isInBattle(1), !,
  enemyBattlePokemon(EId), playerBattlePokemon(PId),
  pokemonEntity(EId, EnemyPokemon), pokemonName(EnemyPokemon, NameE),
  skill2(EnemyPokemon, Skill2), skillName(Skill2, NameS),
  format('%s menggunakan skill "%s"!\n', [NameE, NameS]),
  (attackSucceeds(EId)
  ->  calcAppliedDamage(EId, Skill2, PId, DamageToPlayer),
      format('Damage: %d\n', [DamageToPlayer]),
      once(applySkillEffect(EId, PId, Skill2)),
      changeHp(PId, -DamageToPlayer)
  ;   attackFailReason(EId)
  ).

processEnemy(_) :- !.

battleExit :-
  (retract(isInBattle(1)) -> assertz(isInBattle(0)) ; true),
  retractall(hpLossEffect(_, _, _)),  
  retractall(failAttackEffect(_, _, _)),
  retractall(defendEffect(_, _, _)),
  retractall(bubbleEffect(_)),
  stat(battleCount, none, OldCount), NewCount is OldCount + 1,
  retract(stat(battleCount, none, OldCount)), assertz(stat(battleCount, none, NewCount)),
  questTick.

battleWin :-
  enemyBattlePokemon(EId), pokemonEntity(EId, EPokemon), pokemonName(EPokemon, Name),
  currHp(EId, HP), HP =< 0, !,  
  printBattle,
  write('Kamu memenangkan pertarungan!\n'),  
  forall(partyDeck(_, Id), gainExpFromEnemy(Id, EId)),
  stat(battleWin, none, OldCount), NewCount is OldCount + 1,
  retract(stat(battleWin, none, OldCount)), assertz(stat(battleWin, none, NewCount)),
  stat(winStreak, none, OldStreak), NewStreak is OldStreak + 1,
  retract(stat(winStreak, none, OldStreak)), assertz(stat(winStreak, none, NewStreak)),
  format('%s sekarang ditangkap.', [Name]), nl,
  capturePokemon(EId, EPokemon),
  randomNumber(99, Number),
  itemDrop(Number),  
  gainCoins(EId),
  moveCount(MoveCount),
  (MoveCount =< 0 
    ->  write('Selamat! Kamu telah menyelesaikan game ini!'), nl
    ;   true
  ),
  battleExit.
battleWin :- !.

battleLost :-
  forall(partyDeck(_, PId), (currHp(PId, HP), HP =< 0)), !,
  printBattle,
  write('Semua Pokemon sudah tidak bisa bertarung!\n'),
  stat(winStreak, none, OldStreak), NewStreak is 0,
  retract(stat(winStreak, none, OldStreak)), assertz(stat(winStreak, none, NewStreak)),
  moveCount(MoveCount),
  (MoveCount =< 0 
    ->  write('Yaah, kamu kalah. Game selesai!'), nl
    ;   true
  ),
  battleExit, !.
battleLost :- !.

battleTick :-
  (playerBattlePokemon(PId), currHp(PId, Hp), Hp =< 0 -> pickPokemon ; true),
  battleWin, battleLost,
  isInBattle(1), !,
  printBattle,
  % apply effects  
  forall(hpLossEffect(Id, Amount, _), changeHp(Id, -Amount)),
  % decrement each effect
  forall(hpLossEffect(Id, Amount, TurnsLeft),
    (retract(hpLossEffect(Id, Amount, TurnsLeft)),
    (TurnsLeft > 1 -> assertz(hpLossEffect(Id, Amount, TurnsLeft - 1)) 
      ; pokemonEntity(Id, Pokemon), pokemonName(Pokemon, Name),
        format('%s sudah tidak lagi burned!\n', [Name])
      ))),
  forall(failAttackEffect(Id, Perc, TurnsLeft),
    (retract(failAttackEffect(Id, Perc, TurnsLeft)),
    (TurnsLeft > 1 -> assertz(failAttackEffect(Id, Perc, TurnsLeft - 1)) 
      ; pokemonEntity(Id, Pokemon), pokemonName(Pokemon, Name),
        format('%s sudah tidak lagi paralyzed!\n', [Name])
    ))),
  forall(defendEffect(Id, Perc, TurnsLeft),
    (retract(defendEffect(Id, Perc, TurnsLeft)),
    (TurnsLeft > 1 -> assertz(defendEffect(Id, Perc, TurnsLeft - 1)) ; true))),
  forall(sleepEffect(Id, TurnsLeft),
    (retract(sleepEffect(Id, TurnsLeft)),
    (TurnsLeft > 1 -> assertz(sleepEffect(Id, TurnsLeft - 1)) 
      ; pokemonEntity(Id, Pokemon), pokemonName(Pokemon, Name),
        format('%s sudah tidak lagi tidur!\n', [Name])
    ))),
  forall(confusedEffect(Id),
    (retract(confusedEffect(Id)),
    pokemonEntity(Id, Pokemon), pokemonName(Pokemon, Name),
    format('%s sudah tidak lagi kebingungan!\n', [Name]))), 
  % decrement skill cooldown
  forall(skillCooldown(Id, Skill, TurnsLeft),
    (retract(skillCooldown(Id, Skill, TurnsLeft)),
    (TurnsLeft > 1 -> assertz(skillCooldown(Id, Skill, TurnsLeft - 1)) ; true))), !.
battleTick :- isInBattle(0), !.

pickPokemon :-  
  \+ (forall(partyDeck(_, PId), (currHp(PId, HP), HP =< 0))), !,
  showParty,
  write('Pilih Pokemon untuk bertarung (0-3): '),
  read(DeckIdxRaw),
  DeckIdx is DeckIdxRaw // 1,
  (partyDeck(DeckIdx, PId) 
    -> 
      (currHp(PId, HP), HP > 0
        ->  retractall(playerBattlePokemon(_)),
            assertz(playerBattlePokemon(PId)),
            pokemonEntity(PId, Pokemon), pokemonName(Pokemon, Name),
            format('%s dipilih!\n', [Name])
          ; pokemonEntity(PId, Pokemon), pokemonName(Pokemon, Name),
            format('%s sudah tidak bisa bertarung!\n', [Name]),
            retractall(playerBattlePokemon(_)),
            pickPokemon)
    ; write('Pokemon tidak ditemukan di deck!\n'), 
      pickPokemon
  ).
pickPokemon :- !.

enterBattle :-
  retractall(hpLossEffect(_, _, _)),  
  retractall(failAttackEffect(_, _, _)),
  retractall(defendEffect(_, _, _)),
  retractall(bubbleEffect(_)),    
  pickPokemon,
  retractall(isInBattle(0)),
  assertz(isInBattle(1)),
  printBattle.

setParty(IdxParty, IdxBag) :-
  isInBattle(0),
  itemsInBag(Bag, ItemCount),
  ( (IdxParty < 0; IdxParty > 3) -> write('IdxParty harus bernilai 0--4'), nl
  ; (IdxBag < 0; IdxBag >= ItemCount) -> write('IdxBag tidak sesuai, gunakan showBag. untuk memastikan'), nl
  ; nth0(IdxBag, Bag, PokemonIdNew),
    ( (PokemonIdNew < 1) -> write('Item yang dipilih bukan pokemon, gunakan showBag. untuk memastikan'), nl
    ; ( partyDeck(IdxParty, PokemonIdOld) -> 
        (
          retract(partyDeck(IdxParty, PokemonIdOld)),
          assertz(partyDeck(IdxParty, PokemonIdNew)),
          idToString(PokemonIdOld, StringOld), idToString(PokemonIdNew, StringNew),
          format('Pemain menukar %s di party dengan %s di bag.~n', [StringOld, StringNew])
        )
      ; assertz(partyDeck(IdxParty, PokemonIdNew)),
        idToString(PokemonIdNew, StringNew),
        format('Pemain memasukkan %s ke dalam party.~n', [StringNew])
      ),      
      deleteItemAt(IdxBag),
      showParty
    )
  ).

showParty :-
  write('Pokemon yang ada di party saat ini:'), nl,
  forall(between(0, 3, IdxParty), (
      partyDeck(IdxParty, PokemonId) -> (
        idToString(PokemonId, String), Number is IdxParty+1, 
        levelOfId(PokemonId, Level), currHp(PokemonId, Hp), hp(PokemonId, MaxHp),
        format('%d. %s (Level: %d, HP: %d/%d)~n', [Number, String, Level, Hp, MaxHp])
      );
      (Number is IdxParty+1, format('%d.~n', [Number]))
    )
  ).
