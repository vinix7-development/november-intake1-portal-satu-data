# PRD: Prototipe Portal Web Terintegrasi "Satu Data Indonesia": Dasbor Interoperabilitas dan Standarisasi Metadata Pemerintah Daerah
Status: **DRAF v0.1**, untuk didiskusikan

## 1. Latar belakang
Kebijakan Satu Data Indonesia (Perpres 39/2019) menuntut data pemerintah memenuhi standar data,
memiliki metadata, interoperabel, dan memakai kode referensi/data induk. Di daerah, dataset
tiap OPD sering tersebar di Excel/PDF dengan metadata tidak lengkap, sehingga sulit dipakai ulang
dan dibagi pakai.

## 2. Tujuan prototipe
- Satu katalog dataset daerah yang bisa dicari publik.
- Walidata bisa memeriksa kelengkapan & kepatuhan metadata sebelum dataset terbit.
- Dasbor yang menunjukkan skor kepatuhan dan interoperabilitas per OPD.

## 3. Pengguna
| Peran | Kebutuhan |
|---|---|
| Produsen data (OPD) | Unggah dataset (CSV) + isi metadata |
| Walidata (mis. Diskominfo) | Verifikasi, minta revisi, terbitkan |
| Pembina data / pimpinan | Lihat dasbor kepatuhan antar-OPD |
| Publik | Cari, lihat, unduh dataset terbit, akses lewat API |

## 4. Ruang lingkup MVP
| # | Fitur | Keterangan |
|---|---|---|
| F1 | Manajemen OPD & pengguna berperan | Produsen, walidata, pembina |
| F2 | Unggah dataset + form metadata | Judul, deskripsi, OPD, frekuensi, periode, satuan, sumber, kontak, lisensi, kode wilayah |
| F3 | Validator metadata & struktur | Cek field wajib, format tanggal, kode wilayah valid, header CSV sesuai definisi |
| F4 | Alur verifikasi | draft → diajukan → revisi / terbit |
| F5 | Katalog publik + API JSON | Pencarian, filter OPD/topik, unduh CSV |
| F6 | Dasbor interoperabilitas | % metadata lengkap, % pakai kode referensi, % format terbuka, jumlah dataset terbit per OPD |

**Di luar lingkup:** SSO pemerintah, integrasi langsung ke portal nasional, visualisasi isi dataset,
tanda tangan elektronik, data yang dikecualikan/rahasia.

## 5. Kebutuhan non-fungsional
- Katalog publik cepat & tahan banyak pengunjung → cache.
- Jejak audit setiap perubahan status dataset.
- Format terbuka (CSV/JSON); API terdokumentasi (OpenAPI).

## 6. Catatan scope (penting)
Ini judul paling besar dari keempatnya. Agar realistis untuk magang:
- Fokus 1 kabupaten/kota fiktif, 3–5 OPD, data contoh.
- Standar metadata: pakai subset field yang disepakati (lihat F2), bukan seluruh standar metadata statistik.
- "Interoperabilitas" diukur dengan indikator sederhana (F6), bukan pertukaran data antar-sistem sungguhan.

## 7. Pertanyaan untuk diskusi
1. Siapa pengusul/pengguna judul ini, dan untuk magang atau untuk materi kelas?
2. Mengacu standar metadata apa: metadata statistik BPS, atau skema katalog seperti DCAT/CKAN?
3. Skor kepatuhan: bobot tiap indikator ditentukan bersama?
4. Apakah perlu impor dari Excel, atau cukup CSV?

## 8. Relasi antar tabel (ERD)
Skema lengkap ada di `db/schema.sql`.

```mermaid
erDiagram
    REGIONS ||--o{ AGENCIES : "wilayah OPD"
    REGIONS |o--o{ DATASETS : "cakupan wilayah"
    AGENCIES ||--o{ USERS : "punya pegawai"
    AGENCIES ||--o{ DATASETS : "menghasilkan"
    TOPICS |o--o{ DATASETS : "mengelompokkan"
    DATASETS ||--o{ DATASET_REVIEWS : "diverifikasi"
    USERS ||--o{ DATASET_REVIEWS : "memeriksa"

```

| Relasi | Kardinalitas | Foreign key | Keterangan |
|---|---|---|---|
| regions → agencies | 1 : N | `agencies.region_code` | OPD berada di satu wilayah (kode referensi) |
| regions → datasets | 1 : N (opsional) | `datasets.region_code` | Cakupan wilayah data |
| agencies → users | 1 : N (opsional) | `users.agency_id` | Produsen data terikat ke OPD; walidata/pembina boleh tanpa OPD |
| agencies → datasets | 1 : N | `datasets.agency_id` | Setiap dataset punya satu OPD pemilik |
| topics → datasets | 1 : N (opsional) | `datasets.topic_id` | Pengelompokan katalog |
| datasets → dataset_reviews | 1 : N | `dataset_reviews.dataset_id` (CASCADE) | Jejak audit perubahan status |
| users → dataset_reviews | 1 : N | `dataset_reviews.reviewer_id` | Siapa yang memverifikasi |

`metadata_rules` berdiri sendiri (tanpa foreign key); tabel ini dibaca validator untuk menghitung `datasets.compliance_score`.

