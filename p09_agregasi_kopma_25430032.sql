-- p09_agregasi_kopma_25430032.sql | Modul 9: agregasi dan GROUP BY Kopma
-- Nama: Riska Nur Jazilah | NPM: 25430032
-- Data: kopma_dumy_OK.sql

-- [D.1] Memeriksa data
-- Harapan: 30 nota, awal 2026-09-01 08:00:00, akhir 2026-10-27 09:13:00.
SELECT COUNT(*) AS nota, MIN(tgl_penjualan) AS awal, MAX(tgl_penjualan) AS akhir
FROM penjualan;

-- [D.2] Total satu nota
-- Harapan: PJ-2609-0001 dengan jumlah 10500.
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;

-- [TA1-salah] no_nota_penjualan dihapus dari GROUP BY
-- Harapan: ERROR 1055 ... isn't in GROUP BY (dijalankan manual, dijadikan komentar
-- agar berkas ini tetap bisa dijalankan sekaligus)
-- SELECT p.no_nota_penjualan,
--        SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
-- FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
-- WHERE p.no_nota_penjualan = 'PJ-2609-0001'
-- GROUP BY p.id_penjualan;

-- [D.3a] KI-01: omzet harian minggu pertama September dengan ROLLUP
-- Harapan: 09-01 (1 nota, 10500), 09-02 (2, 59000), 09-04 (1, 14000),
--          09-07 (1, 11500), baris total NULL (5 nota, 95000).
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- [D.3b] KI-01: omzet per bulan
-- Harapan: 2026-09 (18 nota, 470500), 2026-10 (12, 243500), total (30, 714000).
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;

-- [TA2] COUNT(*) melawan COUNT(DISTINCT) pada September
-- Harapan: jumlah_baris 36, jumlah_nota 18 (satu nota punya banyak baris detail).
SELECT COUNT(*) AS jumlah_baris,
       COUNT(DISTINCT p.id_penjualan) AS jumlah_nota
FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-10-01';

-- [D.4a] HAVING: kasir yang melayani lebih dari 20 nota
-- Harapan: 0 baris (kasir terbanyak hanya 8 nota).
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20;

-- [D.4a-variasi] ambang diturunkan agar ada isinya
-- Harapan: 3 baris (K01 Dimas, K02 Sari, K03 Rina, masing-masing 8 nota).
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 5;

-- [D.4b] HAVING: barang dengan total qty terjual kurang dari 10
-- Harapan: 19 baris, terkecil ATK-005 Map Plastik (1).
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS total_qty
FROM barang b JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING SUM(d.qty_detail_penjualan) < 10
ORDER BY total_qty;

-- [TA3] "anggota saja" ditulis di WHERE (menyaring baris sebelum dikelompokkan)
-- Harapan: rata-rata belanja per nota anggota 24937.5 dari 24 nota.
SELECT AVG(t.total) AS rata_belanja_anggota, COUNT(*) AS nota
FROM (SELECT p.id_penjualan,
             SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total
      FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
      WHERE p.id_anggota IS NOT NULL
      GROUP BY p.id_penjualan) t;

-- [E1] Total nota dengan diskon 5% untuk anggota aktif (AB-02), dibanding bayar_penjualan
-- Harapan: 12 nota dengan kembalian lebih dari 4000
-- (PJ-2609-0010 dan PJ-2609-0015 kembaliannya tepat 4000, jadi tidak ikut).
SELECT * FROM (
  SELECT p.no_nota_penjualan, a.status_anggota, t.total,
         ROUND(IF(a.status_anggota = 'aktif', t.total * 0.95, t.total), 0) AS tagihan,
         p.bayar_penjualan,
         p.bayar_penjualan
           - ROUND(IF(a.status_anggota = 'aktif', t.total * 0.95, t.total), 0) AS kembalian
  FROM penjualan p
  JOIN (SELECT id_penjualan,
               SUM(qty_detail_penjualan * harga_satuan_detail_penjualan) AS total
        FROM detail_penjualan GROUP BY id_penjualan) t ON t.id_penjualan = p.id_penjualan
  LEFT JOIN anggota a ON a.id_anggota = p.id_anggota
) x
WHERE kembalian > 4000
ORDER BY no_nota_penjualan;

-- [E2] Omzet per kategori barang per bulan dengan ROLLUP
-- Harapan: 10 baris; ATK 303500, makanan 275500, minuman 135000, total NULL/NULL 714000.
-- NULL di kolom bulan = subtotal satu kategori; NULL di kedua kolom = total keseluruhan.
SELECT b.kategori_barang,
       DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY b.kategori_barang, DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;