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
            └── EVALUATION.md         # gate G1-G7 sebelum menyatakan selesai
```

## Cara kerjanya

1. **Claude Code** membaca `CLAUDE.md`, lalu `AGENTS.md`.
2. Saat ada tugas coding, skill `elite-coding` dimuat dari `SKILL.md`.
3. `SKILL.md` memilih modul yang dibutuhkan lewat tabel dispatch, jadi
   tidak semua modul dibaca di setiap tugas.
4. Hasil akhir melewati gate di `EVALUATION.md` sebelum dianggap selesai.

## Alur kerja standar

| Langkah | Isi |
|---------|-----|
| CLASSIFY | Bahasa, domain, ukuran tugas |
| LOAD | Ambil modul yang sesuai dari tabel dispatch |
| READ | Baca file yang ada lebih dulu, baru spesifikasi |
| PLAN | 3-7 langkah |
| BUILD | Satu blok lengkap per file |
| VERIFY | Trace minimal 3 kasus: sukses, gagal, edge |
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

Silakan dipakai dan diubah untuk proyekmu sendiri. Tambahkan lisensi sebelum
dibagikan secara publik.
