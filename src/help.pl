help :-
    isInBattle(0), !,
    write('1. showMap: Memberikan gambar peta dengan posisi player saat ini'), nl,
    write('2. moveUp: Memberikan player arahan untuk bergerak ke atas pada map'), nl,
    write('3. moveRight: Memberikan player arahan untuk bergerak ke kanan pada map'), nl,
    write('4. moveDown: Memberikan player arahan untuk bergerak ke bawah pada map'), nl,
    write('5. moveLeft: Memberikan player arahan untuk bergerak ke kiri pada map'), nl,
    write('6. showBag: Memperlihatkan isi dalam inventory pemain saat ini'), nl,
    write('7. showParty: Memperlihatkan daftar Pokemon dalam deck pemain saat ini'), nl,
    write('8. setParty: Mengatur Pokemon yang akan digunakan dalam pertarungan'), nl,
    write('   -> setParty(IdxParty, IdxBag): Mengatur Pokemon pada indeks IdxParty untuk menggunakan Pokemon dari indeks IdxBag'), nl,
    write('9. showQuests: Memperlihatkan daftar quest yang sedang diikuti oleh pemain'), nl,
    write('10. usePotion: Menggunakan potion (jenis biasa, S., maupun H.) untuk diberikan kepada pokemon yang dipilih dalam party'), nl,
    write('   -> usePotion(IdxBag): Mengambil potion dengan indeks IdxBag dalam bag dan menggunakannya kepada pokemon terpilih dalam party'), nl.

help :-
    isInBattle(1), !,
    write('1. showMap: Memberikan gambar peta dengan posisi player saat ini'), nl,
    write('2. showBag: Memperlihatkan isi dalam inventory pemain saat ini'), nl,
    write('3. showParty: Memperlihatkan daftar Pokemon dalam deck pemain saat ini'), nl,    
    write('4. showQuests: Memperlihatkan daftar quest yang sedang diikuti oleh pemain'), nl,
    write('5. attack: Melakukan serangan terhadap Pokemon lawan'), nl,
    write('6. skill: Menggunakan skill pada Pokemon yang sedang bertarung'), nl,
    write('   -> skill(IdxSkill): Menggunakan skill pada indeks IdxSkill [1, 2]'), nl,
    write('7. defend: Menggunakan skill bertahan pada Pokemon yang sedang bertarung'), nl,
    write('8. usePotion: Menggunakan potion (jenis biasa, S., maupun H.) untuk diberikan kepada pokemon yang dipilih dalam party'), nl,
    write('   -> usePotion(IdxBag): Mengambil potion dengan indeks IdxBag dalam bag dan menggunakannya kepada pokemon terpilih dalam party'), nl.
