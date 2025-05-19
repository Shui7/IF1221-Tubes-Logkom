:- include('fact.pl').

:- dynamic(currentPokeExp/2). %currentPokeExp(Id, Exp)

:- dynamic(currentEnemy/1). %currentEnemy(Id)
:- dynamic(pickedPokemon/1). %pickedPokemon(Id)
:- dynamic(playerBattleDecision/1). %playerBattleDecision(PBD) # 0 is attack, 1 is defend, 2 is switch, 3 is skill.
:- dynamic(playerSkill/1). %playerSkill(PS)
:- dynamic(enemyBattleDecision/1). %enemyBattleDecision(EBD) # 0 is attack, 1 is defend, 2 is switch, 3 is skill.
:- dynamic(enemySkill/1). %enemySkill(ES)
:- dynamic(turn/1). %turn(T) # 0 is player's turn, 1 is enemy's turn.

:- dynamic(hpLossEffect/2). %hpLossEffect(Id, Amount, TurnsLeft)
:- dynamic(hpGainPercEffect/2). %hpGainPercEffect(Id, Perc, TurnsLeft)
:- dynamic(failAttackEffect/2). %failAttackEffect(Id, Perc, TurnsLeft)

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

modifierDamage(P1, P2, OldDamage, NewDamage) :-
    type(P1, T1),
    type(P2, T2),
    \+ superEfektif(T1, T2),
    \+ tidakEfektif(T1, T2),
    NewDamage is OldDamage.

modifierDamage(P1, P2, OldDamage, NewDamage) :-
    type(P1, T1),
    type(P2, T2),
    superEfektif(T1, T2),
    \+ tidakEfektif(T1, T2),
    NewDamage is OldDamage  + (OldDamage / 2).

modifierDamage(P1, P2, OldDamage, NewDamage) :-
    type(P1, T1),
    type(P2, T2),
    \+ superEfektif(T1, T2),
    tidakEfektif(T1, T2),
    NewDamage is OldDamage / 2.

level(Exp, Pokemon, Level) :-
    integer(Exp),
    rarity(Pokemon, Rarity),
    baseExpRarity(Rarity, BaseExp),
    level_acc(Exp, BaseExp, 0, Level).
level(Exp, Pokemon, Level) :-
    integer(Level),
    Level > 0,
    rarity(Pokemon, Rarity),
    baseExpRarity(Rarity, BaseExp),
    L1 is Level - 1,
    Exp is BaseExp * (L1 * Level) // 2.

level_acc(Exp, BaseExp, Acc, Acc) :-
    Exp < BaseExp * Acc.
level_acc(Exp, BaseExp, Acc, Level) :-
    Exp >= BaseExp * Acc,
    Exp2 is Exp - BaseExp * Acc,
    Acc2 is Acc + 1,
    level_acc(Exp2, BaseExp, Acc2, Level).