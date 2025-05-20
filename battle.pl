:- include('fact.pl').
:- include('skills.pl').

:- dynamic(currentEnemy/1). %currentEnemy(Id)
:- dynamic(pickedPokemon/1). %pickedPokemon(Id)
:- dynamic(isInBattle/1). %isInBattle(IB) # 0 is not in battle, 1 is in battle.

:- dynamic(hpLossEffect/2). %hpLossEffect(Id, Amount, TurnsLeft)
:- dynamic(hpGainPercEffect/2). %hpGainPercEffect(Id, Perc, TurnsLeft)
:- dynamic(failAttackEffect/2). %failAttackEffect(Id, Perc, TurnsLeft)

pokemonOfId(Id, Pokemon) :- !. # Temporary
levelOfId(Id, Pokemon) :- !. # Temporary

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
    NewDamage is OldDamage  + (OldDamage / 2).

modifierType(S1, P2, OldDamage, NewDamage) :-
    skillType(S1, T1),
    type(P2, T2),
    \+ superEfektif(T1, T2),
    tidakEfektif(T1, T2),
    NewDamage is OldDamage / 2.

appliedDamage(Id1, S1, Id2, Damage) :-    
    pokemonOfId(Id1, P1),
    pokemonOfId(Id1, P2),
    skillPower(S1, Power),
    currAtk(Id1, Atk),
    currDef(Id2, Def),
    Damage1 is Power * Atk // Def // 5,
    modifierType(S1, P2, Damage1, Damage).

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

currHp(Id1, HP) :-
    pokemonOfId(Id1, P),
    hp(P, HP1),
    HP is HP1 + 2 * (Level - 5).

currAtk(Id1, Atk) :-
    pokemonOfId(Id1, P),
    atk(P, ATK1),
    Atk is ATK1 + (Level - 5).

currAtk(Id1, Def) :-
    pokemonOfId(Id1, P),
    def(P, DEF1),
    Def is DEF1 + (Level - 5).

attack :-
    isInBattle(1),    
    enemyTurn(0).

defend :-
    isInBattle(1),        
    enemyTurn(1).

switch(IdDeck, IdTas) :-
    isInBattle(1),
    # If tas is already implemented

skill(SkillOrder) :-
    SkillOrder = 0,
    isInBattle(1),
    enemyTurn(2).

skill(SkillOrder) :-
    SkillOrder = 0,
    isInBattle(1),
    enemyTurn(3).

enemyTurn(PlayerDecision) :-
    isInBattle(1),
    # bla bla bla
    random(0, 5, EnemyDecision),
    processBattle(PlayerDecision, EnemyDecision).

# PlayerDecision and EnemyDecision each correlates to:
# 1. attack
# 2. defend
# 3. skill 1
# 4. skill 2
processBattle(PlayerDecision, EnemyDecision) :-
    EnemyDecision == 3,

processEnemy(EnemyDecision) :-
