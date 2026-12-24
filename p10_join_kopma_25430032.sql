-- Modul 10: JOIN Kopma
-- Nama: Riska Nur Jazilah 
-- NPM: 25430032 
-- kelas:A
-- Basis data: kopma_dumy

-- [D.1] KI-02: lima barang terlaris Oktober 2026. Jalur ERD: barang -> detail_penjualan -> penjualan
-- SS: p10_kopma_d1_barang_terlaris_okt.png
-- Harapan: Mi Instan Goreng 8, Stabilo 7, Permen Mint 7, Pulpen Gel 0.5 4, Roti Keju 4
-- (urutan seri ditentukan kode_barang agar hasil tetap).
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS terjual
FROM detail_penjualan d
JOIN barang    b ON b.id_barang    = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY terjual DESC, b.kode_barang
LIMIT 5;

-- [TA1] Usulan kueri gabungan: barang di bawah batas minimum beserta penjualan Oktober
-- SS: p10_kopma_ta1_stok_menipis_terjual.png
-- Harapan: 7 baris. Roti Keju (stok 3, min 8, terjual 4), Roti Cokelat (6, 10, 2),
-- Kopi Susu Kaleng (4, 10, 2), Wafer Cokelat (0, 10, 1), lalu Map Plastik, Kertas HVS A4,
-- dan Yogurt Botol dengan terjual 0.
SELECT b.kode_barang, b.nama_barang, b.stok_barang, b.stok_min_barang,
       COALESCE(SUM(CASE WHEN p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
                         THEN d.qty_detail_penjualan END), 0) AS terjual_okt
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
LEFT JOIN penjualan p        ON p.id_penjualan = d.id_penjualan
WHERE b.stok_barang < b.stok_min_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang, b.stok_barang, b.stok_min_barang
ORDER BY terjual_okt DESC, b.kode_barang;

-- [D.2] KI-04: lima anggota dengan belanja terbesar. Jalur ERD: anggota -> penjualan -> detail_penjualan
-- SS: p10_kopma_d2_anggota_terbesar.png
-- Harapan: A-0501 Ahmad F. (4 nota, 76500), A-0502 Bunga L. (3, 69500), A-0508 Intan M. (2, 60500),
-- A-0513 Nurul A. (1, 51000), A-0505 Fajar H. (2, 45000).
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS belanja
FROM anggota a
JOIN penjualan p        ON p.id_anggota   = a.id_anggota
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY belanja DESC
LIMIT 5;

-- [D.3] LEFT JOIN: barang yang belum pernah terjual. Jalur ERD: barang -> detail_penjualan
-- SS: p10_kopma_d3_barang_belum_terjual.png
-- Harapan: 6 baris dengan baris_terjual 0: ATK-002 Buku Tulis 58, ATK-009 Kertas HVS A4 (rim),
-- MKN-009 Pisang Sale, MNM-005 Jus Jeruk Kotak, MNM-008 Air Mineral 1500, MNM-010 Yogurt Botol.
SELECT b.kode_barang, b.nama_barang, COUNT(d.id_barang) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0
ORDER BY b.kode_barang;

-- [TA2-a] COUNT(*) menggantikan COUNT(d.id_barang)
-- SS: p10_kopma_ta2_count_star_kosong.png
-- Harapan: 0 baris. Barang tak laku tetap punya satu baris hasil LEFT JOIN (kolom d berisi NULL),
-- sehingga COUNT(*) bernilai 1 dan tersaring oleh HAVING = 0.
SELECT b.kode_barang, b.nama_barang, COUNT(*) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(*) = 0;

-- [TA2-b] Membandingkan kedua hitungan untuk barang yang belum terjual
-- SS: p10_kopma_ta2_hitungan_null.png
-- Harapan: 6 baris, hitung_bintang = 1 dan hitung_kolom = 0 pada semuanya.
SELECT b.kode_barang, b.nama_barang,
       COUNT(*) AS hitung_bintang, COUNT(d.id_barang) AS hitung_kolom
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0
ORDER BY b.kode_barang;

-- [D.4] Membuktikan perkalian Kartesius
-- SS: p10_kopma_d4_kartesius.png
-- Harapan: baris_penjualan 30, baris_detail 60, kartesius 1800 (30 x 60), dengan_join 60.
SELECT (SELECT COUNT(*) FROM penjualan) AS baris_penjualan,
       (SELECT COUNT(*) FROM detail_penjualan) AS baris_detail,
       (SELECT COUNT(*) FROM penjualan, detail_penjualan) AS kartesius,
       (SELECT COUNT(*) FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan) AS dengan_join;

-- [E1] Nota Oktober dengan nama kasir dan nama anggota ("Umum" untuk pembeli umum)
-- Jalur ERD: penjualan -> petugas, penjualan -> anggota (LEFT JOIN agar nota umum tetap tampil)
-- SS: p10_kopma_e1_nota_oktober.png
-- Harapan: 12 baris. Anggota "Umum" pada PJ-2610-0002, PJ-2610-0007, dan PJ-2610-0011.
SELECT p.no_nota_penjualan, p.tgl_penjualan,
       pt.nama_petugas AS kasir,
       COALESCE(a.nama_anggota, 'Umum') AS anggota
FROM penjualan p
JOIN petugas pt     ON pt.id_petugas = p.id_petugas
LEFT JOIN anggota a ON a.id_anggota  = p.id_anggota
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
ORDER BY p.tgl_penjualan;

-- [E2] Bukti AB-04: harga di nota tidak berubah walau harga barang berubah
-- Jalur ERD: detail_penjualan -> penjualan, detail_penjualan -> barang
-- SS: p10_kopma_e2_ab04_harga.png
-- Harapan: 6 nota Pulpen Gel 0.5. Empat nota sebelum 15 Okt (PJ-2609-0003, PJ-2609-0002,
-- PJ-2609-0010, PJ-2610-0004) bertarif 4000; dua nota sejak 15 Okt (PJ-2610-0008, PJ-2610-0010)
-- bertarif 4500. harga_sekarang = 4500 di semua baris.
SELECT p.no_nota_penjualan, p.tgl_penjualan,
       d.harga_satuan_detail_penjualan AS harga_saat_transaksi,
       b.harga_jual_barang AS harga_sekarang,
       IF(p.tgl_penjualan < '2026-10-15', 'sebelum 15 Okt', 'sejak 15 Okt') AS periode
FROM detail_penjualan d
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
JOIN barang b    ON b.id_barang    = d.id_barang
WHERE b.kode_barang = 'ATK-001'
ORDER BY p.tgl_penjualan;