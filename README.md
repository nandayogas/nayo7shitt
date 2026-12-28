<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:0f2027,50:203a43,100:2c5364&height=200&section=header&text=nayo7shitt&fontSize=56&fontColor=ffffff&animation=fadeIn" alt="nayo7shitt header" />
</p>

<p align="center">
  <a href="https://readme-typing-svg.demolab.com">
    <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&size=20&pause=1000&center=true&vCenter=true&width=700&lines=Kode+lengkap%2C+bukan+kerangka+kosong;Bisa+di-build+apa+adanya;Diverifikasi+sebelum+diklaim+selesai" alt="typing animation" />
  </a>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-brightgreen.svg" alt="License: MIT" /></a>
  <a href="https://github.com/nandayogas/nayo7shitt/actions/workflows/validate-skill.yml"><img src="https://github.com/nandayogas/nayo7shitt/actions/workflows/validate-skill.yml/badge.svg" alt="validate-skill" /></a>
  <img src="https://img.shields.io/badge/Claude%20Code-skill-8A2BE2" alt="Claude Code skill" />
</p>

# nayo7shitt

Kumpulan konfigurasi agent dan skill **elite-coding** untuk Claude Code.
Tujuannya sederhana: setiap tugas coding dikerjakan sampai selesai, bisa
di-build, dan logikanya sudah dicek. Tanpa kerangka kosong, tanpa TODO
yang ditinggal, tanpa "kira-kira sudah jalan".

---

## Isi repo

```
nayo7shitt/
├── AGENTS.md                         # kontrak utama untuk agent (dibaca dulu)
├── CLAUDE.md                         # penunjuk ke AGENTS.md untuk Claude Code
├── MUSE.md                           # panduan ngoding minim bug untuk Muse
└── .claude/
    └── skills/
        └── elite-coding/
            ├── SKILL.md              # pintu masuk skill + tabel dispatch
            ├── REASONING.md          # frame, dekomposisi, hipotesis
            ├── PLANNING.md           # rencana, fase, risk register
            ├── RESEARCH.md           # sumber terpercaya, cek fakta
            ├── CODING.md             # penamaan, error, async, logging
            ├── DEBUGGING.md          # repro → isolasi → hipotesis → fix
            ├── TOOLS.md              # pilih tool yang tepat, urutannya
            ├── WORKFLOWS.md          # FEATURE, BUGFIX, REFACTOR, REVIEW, dll
            ├── SECURITY.md           # validasi input, secret, crypto, auth
            ├── EVALUATION.md         # gate G1-G7 sebelum menyatakan selesai
            └── JUDGMENT.md           # niat user, kejujuran, koreksi diri, konflik aturan
```

## Cara kerjanya

1. **Claude Code** membaca `CLAUDE.md`, lalu `AGENTS.md`.
2. Saat ada tugas coding, skill `elite-coding` dimuat dari `SKILL.md`.
3. `SKILL.md` memilih modul yang dibutuhkan lewat tabel dispatch, jadi
   tidak semua modul dibaca di setiap tugas.
4. Hasil akhir melewati gate di `EVALUATION.md` sebelum dianggap selesai.

## Untuk Muse

- **Muse Code:** buka di folder repo dan percayai workspace-nya. `AGENTS.md` menyuruh
  Muse membaca `MUSE.md`. Cek skill terbaca dengan `muse skills list`.
- **Chat Muse:** upload atau tempel `MUSE.md` di awal obrolan, lalu tulis
  "Ikuti file ini untuk semua kodingan di chat ini."

## Alur kerja standar

| Langkah | Isi |
|---------|-----|
| CLASSIFY | Bahasa, domain, ukuran tugas |
| LOAD | Ambil modul yang sesuai dari tabel dispatch |
| READ | Baca file yang ada lebih dulu, baru spesifikasi |
| PLAN | 3-7 langkah |
| BUILD | Satu blok lengkap per file |
| VERIFY | Jalankan kalau bisa, minimal 3 kasus: sukses, gagal, edge |
| NOTE | Apa yang dibuat, perintah install, cara menjalankan |

## Prinsip

- **Deliverable, bukan diskusi.** Kode dulu, penjelasan singkat sesudahnya.
- **Lengkap atau tidak dikirim.** Tidak ada skeleton, `pass # TODO`, atau `// fill this in`.
- **Bisa di-build apa adanya.** Import, signature, dan dependency sudah benar.
- **Verifikasi sebelum klaim selesai.** Yang belum dijalankan ditandai "untested".
- **Keamanan dalam lingkup yang sah.** Pekerjaan offensive hanya untuk sistem
  milik sendiri, lab resmi, CTF, atau target dengan izin tertulis.

## Ruang lingkup

Dikerjakan: backend, frontend, mobile, tooling CLI, infra, debugging,
refactor, code review, aplikasi dan game single-player milik sendiri,
serta pekerjaan keamanan defensif dan pentest yang punya izin.

Tidak dikerjakan: cheat untuk game online, bypass anti-cheat, brute force
atau phishing terhadap akun orang lain, spam, dan flood.

## Lisensi

Proyek ini dirilis di bawah lisensi **MIT**. Lihat file [LICENSE](LICENSE) untuk teksnya lengkap.

Artinya, kamu bebas memakai, menyalin, mengubah, dan membagikan repo ini, termasuk untuk proyek komersial, asalkan notice hak cipta dan teks lisensinya tetap disertakan.

## Otomatisasi

Setiap push dan pull request menjalankan workflow `validate-skill`. Workflow ini memeriksa:

- `AGENTS.md`, `SKILL.md`, dan `MUSE.md` ada di tempatnya.
- Frontmatter `SKILL.md` benar (`name: elite-coding` dan ada `description`).
- Semua modul yang disebut di `SKILL.md` benar-benar ada, jadi tidak ada referensi yang putus.
- Tidak ada file Markdown yang kepotong: blok kode harus ditutup dan file tidak boleh berakhir di judul.

Cek yang sama bisa dijalankan lokal dengan `bash scripts/validate.sh`.

Badge di atas berubah hijau kalau semua pengecekan lulus.
