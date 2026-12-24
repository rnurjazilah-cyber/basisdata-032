-- Milestone Proyek 10: kueri relasional klinik
-- Nama: Riska Nur Jazilah 
-- NPM: 25430032
-- Kelas:A

-- [M1] Beban kerja dan pembayaran per tenaga kesehatan (JOIN tiga tabel + agregasi)
-- KI: turunan KI-01 dan KI-04. Jalur ERD: tenaga_kesehatan -> kunjungan -> pembayaran
-- SS: p10_milestone_tenaga_pembayaran.png
-- Harapan: 4 baris. dr. Hendra Wibowo (Dokter Umum, 22 kunjungan, 1238920.00),
-- dr. Andini Prameswari (Dokter Umum, 23, 1235160.00), drg. Fajar Nugroho (Dokter Gigi, 8, 436160.00),
-- Bd. Larasati Putri (Bidan, 7, 329000.00). Jumlah semua pembayaran = 3239240.
SELECT t.nama, t.peran,
       COUNT(DISTINCT k.id_kunjungan) AS kunjungan,
       SUM(b.jumlah) AS total_pembayaran
FROM tenaga_kesehatan t
JOIN kunjungan k  ON k.id_tenaga_kesehatan = t.id_tenaga_kesehatan
JOIN pembayaran b ON b.id_kunjungan = k.id_kunjungan
GROUP BY t.id_tenaga_kesehatan, t.nama, t.peran
ORDER BY total_pembayaran DESC;

-- [M2] Lima obat yang paling banyak diberikan pada resep berstatus Selesai (JOIN tiga tabel + agregasi)
-- KI: pendukung KI-03 (pemakaian obat). Jalur ERD: obat -> detail_resep -> resep
-- SS: p10_milestone_obat_diresepkan.png
-- Harapan: Ibuprofen 400 mg (18 resep, 180), Antasida DOEN (8, 120), Vitamin C 500 mg (12, 120),
-- Paracetamol 500 mg (8, 72), Cetirizine 10 mg (4, 40).
SELECT o.nama_obat,
       COUNT(DISTINCT r.id_resep) AS resep,
       SUM(dr.jumlah) AS total_diberikan
FROM obat o
JOIN detail_resep dr ON dr.id_obat = o.id_obat
JOIN resep r         ON r.id_resep = dr.id_resep
WHERE r.status_resep = 'Selesai'
GROUP BY o.id_obat, o.nama_obat
ORDER BY total_diberikan DESC, o.nama_obat
LIMIT 5;

-- [M3] LEFT JOIN: tenaga kesehatan yang belum menangani kunjungan (data tanpa pasangan)
-- KI: pelengkap KI-01. Jalur ERD: tenaga_kesehatan -> kunjungan
-- SS: p10_milestone_tenaga_tanpa_kunjungan.png
-- Harapan: 2 baris dengan kunjungan 0: Apt. Mira Kusuma (Apoteker) dan Ns. Yoga Pratama (Perawat).
SELECT t.nama, t.peran, COUNT(k.id_kunjungan) AS kunjungan
FROM tenaga_kesehatan t
LEFT JOIN kunjungan k ON k.id_tenaga_kesehatan = t.id_tenaga_kesehatan
GROUP BY t.id_tenaga_kesehatan, t.nama, t.peran
HAVING COUNT(k.id_kunjungan) = 0
ORDER BY t.nama;

-- [M4] LEFT JOIN: kunjungan yang tidak menghasilkan resep
-- KI: pelengkap KI-05. Jalur ERD: kunjungan -> pemeriksaan -> resep
-- SS: p10_milestone_kunjungan_tanpa_resep.png
-- Harapan: 7 baris, semuanya diagnosis "Kondisi sehat, kontrol rutin":
-- kunjungan 5, 13, 21, 29, 37, 45, 53.
SELECT k.id_kunjungan, k.tanggal_waktu, p.diagnosis
FROM kunjungan k
JOIN pemeriksaan p  ON p.id_kunjungan = k.id_kunjungan
LEFT JOIN resep r   ON r.id_pemeriksaan = p.id_pemeriksaan
WHERE r.id_resep IS NULL
ORDER BY k.id_kunjungan;

-- [M5] Self join: pasangan tenaga kesehatan dengan peran yang sama (dapat saling menggantikan)
-- KI: pendukung penjadwalan petugas. Jalur ERD: tenaga_kesehatan -> tenaga_kesehatan (kolom peran)
-- SS: p10_milestone_self_join_peran.png
-- Harapan: 1 baris, dr. Andini Prameswari dan dr. Hendra Wibowo (Dokter Umum).
-- Syarat a.id_tenaga_kesehatan < b.id_tenaga_kesehatan mencegah pasangan ganda dan diri sendiri.
SELECT a.nama AS tenaga_1, b.nama AS tenaga_2, a.peran
FROM tenaga_kesehatan a
JOIN tenaga_kesehatan b ON b.peran = a.peran
                       AND a.id_tenaga_kesehatan < b.id_tenaga_kesehatan;