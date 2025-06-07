skillFact(tackle).
skillFact(scratch).
skillFact(ember). % target -3 HP/turn selama 2 turn
skillFact(waterGun).
skillFact(gust). 
skillFact(fireSpin). % Target -5 HP/turn selama 2 turn.
skillFact(bubble). % 10% turunkan ATK lawan (-3 ATK permanen battle)
skillFact(thunderShock). % 10% Paralyze (target 20% gagal serang)
skillFact(quickAttack).
skillFact(rockThrow).
skillFact(rest). % Pulihkan 40% Max HP, tidur 1 turn (skip).
skillFact(iceShard).
skillFact(psychicBlast). % 20% menyebabkan musuh skip 1 turn (confused).
skillFact(mindShock). % Menyerang seluruh tim musuh (area damage).

skillName(tackle, 'Tackle').
skillName(scratch, 'Scratch').
skillName(ember, 'Ember').
skillName(waterGun, 'Water Gun').
skillName(gust, 'Gust').
skillName(fireSpin, 'FireSpin').
skillName(bubble, 'Bubble').
skillName(thunderShock, 'Thunder Shock').
skillName(quickAttack, 'Quick Attack').
skillName(rockThrow, 'Rock Throw').
skillName(rest, 'Rest').
skillName(iceShard, 'Ice Shard').
skillName(psychicBlast, 'Psychic Blast').
skillName(mindShock, 'Mind Shock').

skillType(tackle,normal).
skillType(scratch,normal).
skillType(ember,fire).
skillType(waterGun,water).
skillType(gust,flying).
skillType(fireSpin,fire).
skillType(bubble,water).
skillType(thunderShock,electric).
skillType(quickAttack,normal).
skillType(rockThrow,rock).
skillType(rest,normal).
skillType(iceShard,ice).
skillType(psychicBlast,psychic).
skillType(mindShock,psychic).

skillPower(tackle,35).
skillPower(scratch,35).
skillPower(ember,40).
skillPower(waterGun,40).
skillPower(gust,30).
skillPower(fireSpin,35).
skillPower(bubble,30).
skillPower(thunderShock,40).
skillPower(quickAttack,30).
skillPower(rockThrow,50).
skillPower(rest,0).
skillPower(iceShard,40).
skillPower(psychicBlast,25).
skillPower(mindShock,20).

skillHasEffect(psychicBlast).
skillHasEffect(mindShock).
skillHasEffect(ember).
skillHasEffect(fireSpin).
skillHasEffect(bubble).
skillHasEffect(thunderShock).
skillHasEffect(rest).

skillCooldown(mindShock, 2).