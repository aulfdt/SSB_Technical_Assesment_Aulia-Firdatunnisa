# SSB Technical Assesment
### Aulia Firdatunnisa

## Ringkasan
Analisis penjualan dan profitabilitas outlet F&B periode Januari-Maret 2026. Terdarapat 8.455 transaksi valid dari 8.520 baris mentah dengan pendapatan Rp278.785.802. Terdapat 8.256 transaksi yang memiliki COGS, laba kotor sekitar Rp144,82 juta dan margin 52.46%

## 1. Eksplorasi Data (`01_data_exploration.sql`)
| Table Name | Total Records | Grain (Level of Detail) | Primary Key / Candidate Key |
|---|---:|---|---|
| `mst_outlet` | 10 | Satu outlet | `outlet_id` |
| `mst_menu` | 30 | Satu menu | `menu_id` |
| `mst_ingredient` | 50 | Satu bahan baku | `ingredient_id` |
| `menu_recipe` | 135 | Satu kombinasi menu–bahan | `menu_id` + `ingredient_id` |
| `menu_price_history` | 50 | Satu periode harga per menu | `price_history_id` |
| `trx_sales` | 8.520 | Satu item dalam pesanan | `sales_id` (setelah deduplikasi) |

Relasi: sales terhubung ke outlet (`outlet_id`) dan (`menu_id`). `menu` terhubung ke `recipe` dan `price_history`, kemudian `recipe` terhubung ke (`ingredient_id`).

Catatan: `outlet_id` bertipe DOUBLE di sales dan BIGINT di master outlet, sehingga perlu penyesuaian saat melakukan JOIN.

## 2. Pemeriksaan Kualitas Data dan Data Cleaning
(`02_data_quality.sql` dan `03_data_cleaning.sql`)
Data mentah tidak diubah dan tetap disimpan. Nilai-nilai kosong yang tidak dapat terverifikasi tidak diisi secara ditebak atau dikoreksi, guna menjaga integritas data.

| Temuan | Jumlah | Penanganan |
|---|---:|---|
| Exact duplicate (`sales_id`) | 20 pasang | Hapus satu salinan per pasang |
| `menu_id = 999` tidak ada di master | 10 | Keluarkan dari analisis |
| `qty <= 0` (8 bernilai -1, 7 bernilai 0) | 15 | Label `INVALID_QTY`, keluarkan |
| `total_amount` ≠ `qty × unit_price − discount_amount` | 35 | Label `AMOUNT_MISMATCH`, keluarkan |
| `outlet_id` NULL | 10 | Pertahankan sebagai Unknown Outlet |
| Pisang Goreng (`menu_id = 23`) tanpa resep | 1 menu | Pertahankan penjualan, COGS NULL |

Temuan: 1. Sebanyak 15 transaksi `INVALID_QTY` mengalami selisih nominal sehingga total transaksi yang dikeluarkan pada tahap ini adalah 35. Quantity negatif tidak dianggap retur karena tidak ada penandanya.

Tidak ditemukan anomali pada referensi outlet yang terisi, keterkaitan data recipe dan price history, kuantitas resep, harga bahan baku, periode berlaku harga (termasuk potensi overlap), maupun kesesuaian harga transaksi dengan riwayat harga pada menu yang valid.

Alur baris: 8.520 mentah → 8.500 setelah deduplikasi → 8.490 setelah validasi menu → 8.455 valid (sales_analysis).

## 3. Sales Transformation dan Analisis Bisnis (`04_sales_transformation.sql` dan `05_analytical_dataset.sql`)

• COGS = SUM(`qty × quantity_needed × price_per_unit`)
• Gross Profit (GP) = Revenue − COGS
• Gross Margin (GM) = GP / Revenue × 100%, hanya untuk transaksi yang memiliki COGS

COGS per transaksi disimpan di sales_cogs, sedangkan revenue, COGS, GP, dan GM di `sales_profitability`.
`analytical_dataset` menggabungkan `sales_analysis` dengan outlet, menu, dan `sales_profitability` memakai LEFT JOIN. Grain-nya satu baris per `sales_id`, dilengkapi `transaction_date`, `outlet_status`, dan `cogs_status`.

| Validasi | Hasil |
|---|---:|
| Baris / `sales_id` unik | 8.455 / 8.455 |
| Pesanan unik | 7.039 |
| Kuantitas terjual | 16.202 |
| Total pendapatan | Rp279.785.802 |
| Transaksi dengan COGS | 8.256 (6.918 pesanan) |
| Pendapatan dengan COGS | Rp276.053.302 |
| Total COGS | ±Rp131,24 juta |
| Transaksi tanpa COGS (Pisang Goreng) | 199 (370 porsi, Rp3.732.500) |
| Transaksi tanpa outlet | 10 (9 pesanan, Rp165.932) |

### Analisis Bisnis
#### Tren Bulanan
| Bulan 2026 | Pendapatan | Rata-rata per Hari | Pesanan |
|---|---:|---:|---:|
| Januari | Rp92.117.937 | ±Rp2,97 juta | 2.364 |
| Februari | Rp85.025.177 | ±Rp3,04 juta | 2.133 |
| Maret | Rp102.642.688 | ±Rp3,31 juta | 2.542 |

Total pendapatan turun 7,7% pada Februari lalu naik 20,7% pada Maret. Secara rata-rata harian (dengan asumsi data mencakup bulan penuh), Februari justru naik sekitar 2% dan Maret naik sekitar 9%. GM naik dari 51,32% (Januari) menjadi 53,03% (Maret).

| Kategori | Pendapatan | Kontribusi | GM |
|---|---:|---:|---:|
| Main Course | Rp164.898.348 | 58,94% | 49,38% |
| Snack | Rp37.342.490 | 13,35% | 51,76% |
| Beverage | Rp29.801.196 | 10,65% | 65,67% |
| Side Dish | Rp26.980.535 | 9,64% | 57,95% |
| Dessert | Rp20.763.233 | 7,42% | 51,99% |

Menu, outlet, dan waktu
• Menu: Nasi Daging teratas dalam pendapatan (Rp25.831.020) dan GP (±Rp14,33 juta, GM 55,47%), diikuti dalam pendapatan oleh menu seperti Soto Campur, Mie Goreng, dan Nasi Goreng Daging. GM Nasi Goreng Daging (39,63%) dan Soto Daging (40,01%) relatif rendah.
• Outlet: Kontribusi pendapatan terbesar berasal dari Solo 1 (15,09%), Solo 2 (13,35%), dan Klaten (11,60%). Magelang memiliki GM tertinggi (53,45%).
• Waktu: Akumulasi pendapatan tertinggi terjadi pada Sabtu (Rp50.086.020), disusul Minggu (Rp48.858.598), dan pada pukul 16.00 (Rp23.215.448). Angka ini belum dinormalisasi, sehingga belum cukup untuk dasar penjadwalan staf.

## 5. Rekomendasi
• Jaga ketersediaan menu Main Course sebagai penyumbang pendapatan utama.
•  Uji bundling atau cross-selling dengan Beverage yang marginnya tinggi.
•  Evaluasi biaya bahan, porsi, dan harga Nasi Goreng Daging serta Soto Daging.
•  Pelajari pendorong penjualan Solo 1 dan pengendalian biaya Magelang.
•  Lengkapi resep Pisang Goreng dan pencatatan outlet_id.
## 6. Keterbatasan
• Data hanya mencakup tiga bulan.
• Tidak ada riwayat harga bahan, sehingga COGS historis bersifat perkiraan.
• Penyebab selisih nominal dan arti quantity negatif tidak dapat dipastikan.
• GP dan GM bukan laba bersih karena belum memperhitungkan tenaga kerja, sewa, pajak, dan biaya lainnya.

