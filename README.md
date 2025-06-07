# IF1221-Tubes-01
> Tugas Besar - IF1221 Logika Komputasional 2025

## Daftar Isi
* [Deskripsi](#deskripsi)
* [Anggota Kelompok](#anggota-kelompok)
* [Cara Menggunakan Program](#cara-menggunakan-program)
* [Compile Program](#compile-program)
* [Setup Program](#setup-program)
* [Commands](#commands)
  
## Deskripsi
Permainan Pokémon ini merupakan rangkaian implementasi aturan dan logika berbasis text-based adventure yang dibuat dengan menggunakan bahasa pemrograman Prolog untuk memenuhi Tugas Besar IF1221 Logika Komputasional.
Dalam permainan ini, pemain akan berperan sebagai seorang trainer Pokémon yang menjelajahi peta untuk menangkap Pokémon liar, bertarung dengan Pokémon liar, dan menyusun strategi dengan logika. Semua mekanisme permainan — mulai dari pergerakan, pertempuran, hingga evolusi Pokémon — dikembangkan menggunakan fakta dan aturan dari Prolog. 

## Anggota Kelompok
1. 13524095 - Jingglang Galih Rinenggan
2. 13524139 - Azri Arzaq Pohan  
3. 13524003 - Faiq Azzam Nafidz
3. 13524013 - Anindya Naufal Pinasthika

## Cara Menggunakan Program
Gunakan GNU Prolog, untuk menjalankan program.
### Compile Program
```shell
consult ('The directory where you saved the source code.').
```
### Setup Program
Permainan akan dimulai saat pemain memasukkan query berikut pada shell GNU Prolog:
```prolog
start_game.
```
### Commands
Daftar command yang dapat digunakan saat di luar pertarungan.
```prolog
help. % Menampilkan daftar commands yang dapat digunakan
```
```prolog
showMap. % Menampilkan peta dan posisi dari Pemain, Pokémon, dan Pokécenter di map
```
```prolog
moveUp. % Menggerakkan pemain ke atas
```
```prolog
moveRight. % Menggerakkan pemain ke kanan
```
```prolog
moveDown. % Menggerakkan pemain ke bawah
```
```prolog
moveLeft. % Menggerakkan pemain ke kiri
```
```prolog
showBag. % Menampilkan inventory dari pemain
```
```prolog
showParty. % Menampilkan daftar Pokémon yang ada dalam party
```
```prolog
setParty(IdxParty, IdxBag). % Menukar Pokémon di party dengan Pokémon di bag
```
```prolog
showQuests. % Menampilkan daftar quest aktif yang dapat dikerjakan oleh pemain
```
```prolog
usePotion(IdxBag). % Menggunakan potion dari index bag ke Pokémon yang dipilih
```
```prolog
heal. % Menyembukan semua Pokémon di party saat berada di Pokécenter
```
```prolog
shop. % Menampilkan barang-barang yang tersedia di Pokécenter
```
```prolog
buy(IdxShop). % Membeli barang di indeks shop dari daftar barang yang dijual
```
Daftar command yang dapat digunakan dalam pertarungan
```prolog
help. % Menampilkan daftar commands yang dapat digunakan
```
```prolog
showMap. % Menampilkan peta dan posisi dari Pemain saat ini
```
```prolog
showBag. % Menampilkan inventory dari pemain
```
```prolog
showParty. %Menampilkan daftar Pokémon yang ada dalam party
```
```prolog
showQuests. % Menampilkan daftar quest aktif yang dapat dikerjakan oleh pemain
```
```prolog
attack. % Menyerang Pokémon lawan dengan serangan biasa
```
```prolog
skill(IdxSkill). % Menggunakan skill dari IdxSkill [1, 2] yang dimiliki oleh Pokémon
```
```prolog
defend. % Menggunakan skill bertahan pada Pokémon yang sedang bertarung
```
```prolog
usePotion(IdxBag). % Menggunakan potion dari IdxBag pada Pokémon yang dipilih
```
