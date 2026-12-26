-- Modul 11: Subquery dan operasi himpunan Kopma
-- Nama: Riska Nur Jazilah 
-- NPM: 25430032 
-- Basis data: kopma_dumy

-- [D.1] Subquery skalar: barang yang harganya di atas rata-rata semua barang
-- SS: p11_kopma_d1_subquery_skalar.png
-- Harapan: 9 baris (rata-rata harga 6783.33), dipimpin ATK-009 Kertas HVS A4 (rim) 55000.00,
-- lalu ATK-007 Spidol Papan 9000, MNM-010 Yogurt Botol 9000, MKN-009 Pisang Sale 8000,
-- MNM-003 Kopi Susu Kaleng 8000, ATK-008 Stabilo 7500, MKN-002 Keripik Singkong 7000,
-- MNM-006 Minuman Isotonik 7000, MNM-008 Air Mineral 1500 7000.
SELECT kode_barang, nama_barang, harga_jual_barang
FROM barang
WHERE harga_jual_barang > (SELECT AVG(harga_jual_barang) FROM barang)
ORDER BY harga_jual_barang DESC, kode_barang;

-- [D.2 cara 1] NOT IN: anggota yang tidak pernah berbelanja
-- SS: p11_kopma_d2_not_in_kosong.png
-- Harapan: 0 baris, karena 6 nota pembeli umum punya id_anggota NULL (jebakan NOT IN).
SELECT no_anggota, nama_anggota FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan);

-- [D.2 cara 2] NOT EXISTS: anggota yang tidak pernah berbelanja
-- SS: p11_kopma_d2_not_exists.png
-- Harapan: 13 baris: A-0503, A-0504, A-0507, A-0509, A-0511, A-0516, A-0519,
-- A-0522, A-0525, A-0527, A-0528, A-0529, A-0530.
SELECT a.no_anggota, a.nama_anggota, a.status_anggota
FROM anggota a
WHERE NOT EXISTS (SELECT 1 FROM penjualan p WHERE p.id_anggota = a.id_anggota)
ORDER BY a.no_anggota;

-- [TA1] Perbaikan NOT IN tanpa mengganti operatornya: buang NULL dari daftar subquery
-- SS: p11_kopma_ta1_not_in_diperbaiki.png
-- Harapan: 13 baris, sama dengan cara NOT EXISTS.
SELECT no_anggota, nama_anggota, status_anggota FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan WHERE id_anggota IS NOT NULL)
ORDER BY no_anggota;

-- [D.3] Tabel turunan: rata-rata total per nota
-- SS: p11_kopma_d3_tabel_turunan.png
-- Harapan: rata_nota = 23800 (714000 dibagi 30 nota).
SELECT ROUND(AVG(t.total), 0) AS rata_nota
FROM (SELECT d.id_penjualan,
             SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total
      FROM detail_penjualan d GROUP BY d.id_penjualan) AS t;

-- [TA2] AVG langsung pada tabel detail (untuk penjelasan di laporan, tanpa screenshot)
-- Harapan: 11900, karena yang dirata-ratakan adalah 60 baris detail, bukan 30 nota.
SELECT AVG(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS rata_per_baris
FROM detail_penjualan d;

-- [D.4a] INTERSECT: barang yang pernah dibeli dari pemasok dan pernah terjual
-- SS: p11_kopma_d4_intersect.png
-- Harapan: 19 baris: id_barang 1, 3, 4, 5, 6, 8, 10, 11, 12, 13, 14, 15, 17, 18, 20, 21, 23, 24, 26.
SELECT id_barang FROM detail_pembelian
INTERSECT
SELECT id_barang FROM detail_penjualan
ORDER BY id_barang;

-- [D.4b] EXCEPT: barang yang dibeli tetapi belum pernah terjual
-- SS: p11_kopma_d4_except.png
-- Harapan: 6 baris: id_barang 2, 9, 19, 25, 28, 30
-- (Buku Tulis 58, Kertas HVS A4 (rim), Pisang Sale, Jus Jeruk Kotak, Air Mineral 1500, Yogurt Botol).
SELECT id_barang FROM detail_pembelian
EXCEPT
SELECT id_barang FROM detail_penjualan
ORDER BY id_barang;

-- [E1-a] INTERSECT ditulis ulang memakai IN (tanpa screenshot)
-- Harapan: 19 baris, sama dengan D.4a.
SELECT DISTINCT id_barang FROM detail_pembelian
WHERE id_barang IN (SELECT id_barang FROM detail_penjualan)
ORDER BY id_barang;

-- [E1-b] INTERSECT ditulis ulang memakai EXISTS (tanpa screenshot)
-- Harapan: 19 baris, sama dengan D.4a.
SELECT DISTINCT b.id_barang FROM detail_pembelian b
WHERE EXISTS (SELECT 1 FROM detail_penjualan p WHERE p.id_barang = b.id_barang)
ORDER BY b.id_barang;

-- [E1-c] Ketiga versi dibandingkan dalam satu hasil
-- SS: p11_kopma_e1_tiga_versi.png
-- Harapan: versi_intersect 19, versi_in 19, versi_exists 19.
SELECT (SELECT COUNT(*) FROM (SELECT id_barang FROM detail_pembelian
                              INTERSECT
                              SELECT id_barang FROM detail_penjualan) AS a) AS versi_intersect,
       (SELECT COUNT(DISTINCT id_barang) FROM detail_pembelian
        WHERE id_barang IN (SELECT id_barang FROM detail_penjualan)) AS versi_in,
       (SELECT COUNT(DISTINCT b.id_barang) FROM detail_pembelian b
        WHERE EXISTS (SELECT 1 FROM detail_penjualan p WHERE p.id_barang = b.id_barang)) AS versi_exists;

-- [E2] UNION ALL: kontak gabungan anggota dan pemasok (tanpa screenshot)
-- Harapan: 60 baris (30 anggota + 30 pemasok), 8 di antaranya kontaknya kosong (NULL).
SELECT nama_anggota AS nama, no_hp_anggota AS kontak, 'anggota' AS jenis FROM anggota
UNION ALL
SELECT nama_pemasok, telepon_pemasok, 'pemasok' FROM pemasok
ORDER BY nama;