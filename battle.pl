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

superEfektif(Fire, Ice)
superEfektif(Water, Fire)
superEfektif(Water, Rock)
superEfektif(Electric, Water)
superEfektif(Electric, Flying)
superEfektif(Rock, Fire)
superEfektif(Rock, Flying)
superEfektif(Rock, Ice)
superEfektif(Ice, Flying)

tidakEfektif(Fire, Water)
tidakEfektif(Fire, Rock)
tidakEfektif(Fire, Fire)
tidakEfektif(Water, Electric)
tidakEfektif(Water, Water)
tidakEfektif(Electric, Electric)
tidakEfektif(Electric, Rock)
tidakEfektif(Flying, Electric)
tidakEfektif(Flying, Rock)
tidakEfektif(Flying, Ice)
tidakEfektif(Rock, Water)
tidakEfektif(Rock, Rock)
tidakEfektif(Ice, Fire)
tidakEfektif(Ice, Rock)
tidakEfektif(Ice, Water)
tidakEfektif(Ice, Ice)
tidakEfektif(Normal, Rock)

baseExpRarity(Common, 20)
baseExpRarity(Rare, 30)
baseExpRarity(Epic, 40)
baseExpRarity(Legendary, 50)

baseExpGivenRarity(Common, 10)
baseExpGivenRarity(Rare, 20)
baseExpGivenRarity(Epic, 30)
baseExpGivenRarity(Legendary, 40)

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

level(0, Pokemon, 0)

level(Exp, Pokemon, Level) :-
    rarity(Pokemon, Rarity),
    baseExpRarity(Rarity, BaseExp),
    Exp >= Level * BaseExp,
    Exp2 is Exp - Level * BaseExp,
    Level(Exp2, Pokemon, Level2),
    Level is Level2 + 1.