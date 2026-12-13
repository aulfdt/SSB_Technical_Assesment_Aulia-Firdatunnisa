# SSB Hj. Hesti – Analisis Kinerja Penjualan dan Bisnis

## 1. Gambaran Umum Proyek

Proyek ini bertujuan untuk menganalisis kinerja penjualan dan profitabilitas bisnis SSB Hj. Hesti berdasarkan data transaksi dan data master selama periode Januari hingga Maret 2026.

Proses analisis dilakukan dengan mengolah data mentah menjadi dataset analitis yang terstruktur, kemudian menggunakannya untuk menghasilkan insight bisnis yang dapat mendukung evaluasi kinerja dan pengambilan keputusan.

Cakupan proyek meliputi eksplorasi data, pemeriksaan kualitas data, pembersihan data, transformasi data penjualan, penyusunan dataset analitis, analisis bisnis, dan pembuatan dashboard interaktif.

## 2. Tujuan Analisis

Analisis dilakukan untuk menjawab beberapa kebutuhan bisnis berikut:

- Mengevaluasi kinerja penjualan secara keseluruhan.
- Memantau tren pendapatan dan laba kotor.
- Membandingkan performa penjualan antar-outlet.
- Mengidentifikasi kategori dan menu dengan kontribusi penjualan tertinggi.
- Mengevaluasi profitabilitas menu berdasarkan HPP (COGS) dan Gross Margin.
- Memahami pola pembelian pelanggan berdasarkan tanggal dan waktu transaksi.

## 3. Tools dan Teknologi

| Tools | Kegunaan |
|---|---|
| SQL | Eksplorasi, pemeriksaan kualitas, pembersihan, transformasi, dan analisis data |
| DuckDB | Database analitis lokal untuk menjalankan kueri SQL |
| Python | Otomatisasi eksekusi skrip SQL |
| Looker Studio | Pembuatan dashboard interaktif |

## 4. Gambaran Dataset

Proyek ini menggunakan enam file CSV sebagai sumber data:

| Dataset | Deskripsi |
|---|---|
| `mst_outlet.csv` | Data master outlet |
| `mst_menu.csv` | Data master menu |
| `mst_ingredient.csv` | Data master bahan baku |
| `menu_recipe.csv` | Relasi menu dengan bahan baku dan resep |
| `menu_price_history.csv` | Riwayat harga menu |
| `trx_sales.csv` | Data transaksi penjualan |

Dataset transaksi awal terdiri dari 8.520 baris sebelum dilakukan pemeriksaan kualitas dan pembersihan data.

**Periode analisis:** 1 Januari – 31 Maret 2026.

## 5. Alur Pengerjaan

Proses pengolahan dan analisis data dibagi menjadi enam tahapan utama:

| Tahap | File SQL | Deskripsi |
|---|---|---|
| 01 | `01_data_exploration.sql` | Mengeksplorasi struktur dataset, atribut, relasi antartabel, dan statistik awal. |
| 02 | `02_data_quality.sql` | Mengidentifikasi duplikasi, nilai kosong, kuantitas tidak valid, dan ketidaksesuaian nilai transaksi. |
| 03 | `03_data_cleaning.sql` | Menerapkan aturan pembersihan dan menyiapkan data transaksi yang valid. |
| 04 | `04_sales_transformation.sql` | Melakukan transformasi data penjualan serta menghitung COGS dan Gross Profit pada transaksi yang memiliki informasi resep. |
| 05 | `05_analytical_dataset.sql` | Menggabungkan data yang relevan menjadi dataset analitis untuk kebutuhan analisis bisnis. |
| 06 | `06_business_analysis.sql` | Menganalisis pendapatan, profitabilitas, performa outlet, performa menu, dan pola pembelian. |

Selain itu, `07_export_for_looker.sql` digunakan untuk menyiapkan hasil dataset analitis agar dapat digunakan pada dashboard Looker Studio.

## 6. Hasil Pengolahan Data

Setelah proses pemeriksaan kualitas, pembersihan, dan transformasi data, diperoleh dataset analitis dengan ringkasan berikut:

| Metrik | Hasil |
|---|---:|
| Jumlah Transaksi Valid | 8.455 |
| Sales ID Unik | 8.455 |
| Total Pesanan | 7.039 |
| Total Kuantitas Terjual | 16.202 |
| Total Pendapatan | Rp279.785.802 |
| Transaksi dengan COGS Tersedia | 8.256 |
| Gross Profit | ± Rp144,82 juta |
| Gross Margin | 52,46% |

**Catatan:** Gross Profit dan Gross Margin hanya dihitung untuk transaksi yang memiliki informasi COGS. Sementara itu, total pendapatan mencakup seluruh transaksi valid.

## 7. Temuan Utama Analisis Bisnis

Berdasarkan hasil analisis, diperoleh beberapa temuan utama:

1. **Kinerja Pendapatan Bulanan**  
   Pendapatan mengalami penurunan pada Februari dibandingkan Januari, kemudian meningkat kembali pada Maret. Maret mencatatkan pendapatan tertinggi selama periode analisis.

2. **Kinerja Kategori Menu**  
   Main Course menjadi kontributor pendapatan terbesar dengan kontribusi sekitar 58,94% dari total pendapatan. Sementara itu, kategori Beverage memiliki Gross Margin tertinggi, yaitu sekitar 65,67%.

3. **Kinerja dan Profitabilitas Menu**  
   Nasi Daging menghasilkan pendapatan dan Gross Profit tertinggi. Namun, beberapa menu dengan pendapatan tinggi, seperti Nasi Goreng Daging dan Soto Daging, memiliki Gross Margin relatif rendah sehingga perlu dievaluasi lebih lanjut dari sisi biaya bahan baku, porsi, dan harga jual.

4. **Kinerja Outlet**  
   Solo 1 memiliki kontribusi pendapatan tertinggi di antara outlet yang teridentifikasi. Sementara itu, Magelang mencatatkan Gross Margin tertinggi.

5. **Pola Penjualan Berdasarkan Waktu**  
   Sabtu mencatatkan akumulasi pendapatan tertinggi berdasarkan hari dalam seminggu, sedangkan pukul 16.00 mencatatkan akumulasi pendapatan tertinggi berdasarkan jam transaksi. Nilai tersebut merupakan akumulasi selama periode pengamatan dan belum dinormalisasi berdasarkan jumlah hari atau frekuensi observasi.

## 8. Dashboard Interaktif

Hasil analisis disajikan melalui dashboard interaktif menggunakan Looker Studio untuk memudahkan pemantauan kinerja penjualan dan profitabilitas bisnis.

Dashboard mencakup:

- KPI pendapatan, total pesanan, kuantitas terjual, Gross Profit, Gross Margin, dan jumlah transaksi.
- Tren pendapatan dan Gross Profit harian.
- Perbandingan performa antar-outlet.
- Analisis pendapatan berdasarkan kategori.
- Top 10 menu berdasarkan performa.
- Analisis profitabilitas setiap menu.
- Filter berdasarkan tanggal, outlet, kategori, dan menu.

**Tautan Dashboard:**  
[SSB Hj. Hesti Performance Dashboard](https://datastudio.google.com/reporting/054e3016-40e8-4c8d-80cb-2d2275d9d2b1)

## 9. Keterbatasan dan Pertimbangan Data

Dalam proses analisis, ditemukan beberapa keterbatasan data yang perlu diperhatikan:

- **Outlet Tidak Teridentifikasi:** Terdapat 10 transaksi valid dengan `outlet_id` kosong. Transaksi tersebut tetap dipertahankan dan dikategorikan sebagai `Unknown Outlet`.
- **Informasi Resep Tidak Tersedia:** Sebanyak 199 transaksi Pisang Goreng tidak memiliki informasi resep yang sesuai. Oleh karena itu, COGS dan Gross Profit untuk transaksi tersebut tidak dapat dihitung.
- **Ketersediaan Harga Bahan Baku:** Perhitungan COGS menggunakan harga bahan baku yang tersedia karena riwayat perubahan harga bahan baku tidak tersedia.
- **Cakupan Gross Profit:** Gross Profit merupakan selisih pendapatan dan COGS, bukan laba bersih. Biaya operasional dan pengeluaran bisnis lainnya tidak termasuk dalam perhitungan.
- **Periode Analisis:** Analisis hanya mencakup Januari hingga Maret 2026 sehingga belum dapat menggambarkan kinerja bisnis selama satu tahun penuh.

## 10. Struktur Repository

```text
SSB_Technical_Assessment/
│
├── data/
│   ├── menu_price_history.csv
|   ├── menu_recipe.csv
|   ├── mst_ingredient.csv
│   ├── mst_menu.csv
|   ├── mst_outlet.csv
|   └── trx_sales.csv
|
├── documentation/
│   ├── documentation.md
│   ├── erd-ssb.jpg
|
├── output/
|   └── analytical_dataset.csv
|
├── scripts/
│   └── run_sql.py
|
├── sql/
│   ├── 01_data_exploration.sql
│   ├── 02_data_quality.sql
│   ├── 03_data_cleaning.sql
│   ├── 04_sales_transformation.sql
│   ├── 05_analytical_dataset.sql
│   └── 06_business_analysis.sql
│   
│  
├── visualization/
│   └── Technical_Test_SSB_Hj._Hesti.pdf
|
├── README.md
└── ssb.duckdb
```

*Struktur di atas merupakan contoh susunan repository dan dapat disesuaikan dengan struktur aktual proyek.*

## 11. Cara Menjalankan Analisis

Untuk mereproduksi proses analisis:

1. Unduh atau clone repository.
2. Pastikan Python dan DuckDB telah terpasang.
3. Tempatkan seluruh file CSV sumber pada direktori data yang sesuai.
4. Sesuaikan lokasi file dan konfigurasi database pada skrip eksekusi SQL jika diperlukan.
5. Jalankan skrip SQL secara berurutan mulai dari `01_data_exploration.sql`.
6. Jalankan `07_export_for_looker.sql` untuk menyiapkan dataset yang akan digunakan pada dashboard.
7. Hubungkan dataset hasil ekspor ke Looker Studio untuk melihat visualisasi analisis.

## 12. Dokumentasi Proyek

Dokumentasi lebih rinci untuk setiap tahapan pengerjaan tersedia pada direktori `documentation/`, meliputi:

- Eksplorasi data.
- Pemeriksaan kualitas data.
- Pembersihan data.
- Transformasi data penjualan.
- Penyusunan dataset analitis.
- Analisis bisnis.
- Dokumentasi dashboard.

---

**Proyek:** SSB Hj. Hesti – Analisis Kinerja Penjualan dan Bisnis  
**Periode Analisis:** Januari – Maret 2026  
**Tools:** SQL, DuckDB, Python, Looker Studio