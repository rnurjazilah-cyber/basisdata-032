-- p09_agresi_25430032.sql  Milestone Proyek 9
-- Nama: Riska Nur Jazilah  
-- NPM : 25430032 
-- Data: kopma_dumy_OK.sql 

-- [L1] KI-01: omzet dan jumlah nota per hari (September 2026), dengan baris total (WITH ROLLUP)
-- Harapan: 17 hari bernota; 2026-09-02 punya 2 nota, hari lain 1 nota;
--          baris total NULL = 18 nota, omzet 470500.
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-10-01'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- [L2] KI-02: lima barang terlaris berdasarkan jumlah terjual
-- Harapan: 5 baris. ATK-008 Stabilo (14), MKN-005 Mi Instan Goreng (12),
--          ATK-001 Pulpen Gel 0.5 (11), MKN-007 Roti Keju (10), MKN-010 Permen Mint (10).
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS total_qty
FROM barang b JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY total_qty DESC, b.kode_barang
LIMIT 5;

-- [L3] KI-03: ringkasan stok per kategori dan jumlah barang di bawah batas minimum
-- Harapan: 3 baris. ATK (10 jenis, stok 587, 2 di bawah minimum),
--          makanan (10, 530, 3), minuman (10, 638, 2).
SELECT kategori_barang,
       COUNT(*) AS jenis_barang,
       SUM(stok_barang) AS total_stok,
       SUM(stok_barang < stok_min_barang) AS di_bawah_minimum
FROM barang
GROUP BY kategori_barang
ORDER BY kategori_barang;

-- [L4] KI-04: anggota dengan belanja terbesar, disaring dengan HAVING (belanja minimal 30000)
-- Harapan: 10 baris. A-0501 Ahmad F. (4 nota, 76500), A-0502 Bunga L. (3, 69500),
--          A-0508 Intan M. (2, 60500), A-0513 Nurul A. (1, 51000), A-0505 Fajar H. (2, 45000),
--          A-0518 Salsa N. (1, 41000), A-0521 Vino G. (1, 38500), A-0524 Zahra F. (1, 35000),
--          A-0512 Mega P. (1, 33000), A-0523 Yoga P. (1, 30000).
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_belanja
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN anggota a ON a.id_anggota = p.id_anggota
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
HAVING SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) >= 30000
ORDER BY total_belanja DESC, a.no_anggota
LIMIT 10;

-- [L5] Pelengkap KI-01: omzet per kasir (petugas)
-- Harapan: 6 baris. K03 Rina (8 nota, 217000), K02 Sari (8, 196500), K01 Dimas (8, 145500),
--          K05 Bella (2, 68000), K06 Cahyo (2, 59000), K04 Andi (2, 28000). Jumlah omzet = 714000.
SELECT pt.kode_petugas, pt.nama_petugas,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
ORDER BY omzet DESC;