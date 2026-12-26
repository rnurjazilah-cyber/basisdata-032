-- Milestone Proyek 11: kueri analitis klinik
-- Nama: Riska Nur Jazilah 
-- NPM: 25430032 
-- Basis data: klinik_032

-- [Q1] Subquery skalar: pembayaran di atas rata-rata
-- KI: turunan KI-04. SS: p11_milestone_skalar_pembayaran.png
-- Harapan: 5 baris teratas, semuanya jumlah 58280.00 (kunjungan 8, 16, 24, 32, 40),
-- rata_rata 53987.33. Pembayaran yang lolos filter seluruhnya 45 dari 60.
SELECT b.id_pembayaran, b.id_kunjungan, b.jumlah,
       (SELECT ROUND(AVG(jumlah), 2) FROM pembayaran) AS rata_rata
FROM pembayaran b
WHERE b.jumlah > (SELECT AVG(jumlah) FROM pembayaran)
ORDER BY b.jumlah DESC, b.id_kunjungan
LIMIT 5;

-- [Q2] NOT EXISTS: kunjungan yang tidak menghasilkan resep
-- KI: pelengkap KI-05. SS: p11_milestone_not_exists_tanpa_resep.png
-- Harapan: 7 baris, diagnosis "Kondisi sehat, kontrol rutin": kunjungan 5, 13, 21, 29, 37, 45, 53.
SELECT k.id_kunjungan, k.tanggal_waktu, p.diagnosis
FROM kunjungan k
JOIN pemeriksaan p ON p.id_kunjungan = k.id_kunjungan
WHERE NOT EXISTS (SELECT 1 FROM resep r WHERE r.id_pemeriksaan = p.id_pemeriksaan)
ORDER BY k.id_kunjungan;

-- [Q2-JOIN] Versi JOIN untuk kebutuhan yang sama (pembanding di laporan, tanpa screenshot)
-- Harapan: 7 baris yang sama dengan Q2.
SELECT k.id_kunjungan, k.tanggal_waktu, p.diagnosis
FROM kunjungan k
JOIN pemeriksaan p  ON p.id_kunjungan = k.id_kunjungan
LEFT JOIN resep r   ON r.id_pemeriksaan = p.id_pemeriksaan
WHERE r.id_resep IS NULL
ORDER BY k.id_kunjungan;

-- [Q3] Tabel turunan: rata-rata jumlah obat per resep
-- KI: pendukung KI-03. SS: p11_milestone_tabel_turunan_obat_per_resep.png
-- Harapan: rata_obat_per_resep 12.2, resep 53, terkecil 1, terbesar 20.
SELECT ROUND(AVG(t.total_obat), 1) AS rata_obat_per_resep,
       COUNT(*) AS resep,
       MIN(t.total_obat) AS terkecil,
       MAX(t.total_obat) AS terbesar
FROM (SELECT dr.id_resep, SUM(dr.jumlah) AS total_obat
      FROM detail_resep dr GROUP BY dr.id_resep) AS t;

-- [Q4] EXCEPT: obat yang belum pernah diresepkan
-- KI: pendukung KI-03. SS: p11_milestone_except_obat_belum_diresepkan.png
-- Harapan: 2 baris: 2 Amoksisilin 500 mg dan 8 Oralit.
SELECT o.id_obat, o.nama_obat FROM obat o
EXCEPT
SELECT o.id_obat, o.nama_obat FROM obat o JOIN detail_resep dr ON dr.id_obat = o.id_obat
ORDER BY id_obat;

-- [Q5] INTERSECT: obat yang muncul pada resep berstatus Selesai dan juga Menunggu
-- KI: pendukung KI-03. SS: p11_milestone_intersect_obat_dua_status.png
-- Harapan: 4 baris: 4 Ibuprofen 400 mg, 5 Cetirizine 10 mg, 6 Vitamin C 500 mg, 7 Salep Hidrokortison 1%.
SELECT o.id_obat, o.nama_obat
FROM obat o JOIN detail_resep dr ON dr.id_obat = o.id_obat
            JOIN resep r ON r.id_resep = dr.id_resep
WHERE r.status_resep = 'Selesai'
INTERSECT
SELECT o.id_obat, o.nama_obat
FROM obat o JOIN detail_resep dr ON dr.id_obat = o.id_obat
            JOIN resep r ON r.id_resep = dr.id_resep
WHERE r.status_resep = 'Menunggu'
ORDER BY id_obat;

-- ===== Uji jebakan NOT IN pada data klinik =====
-- Kolom pasien.no_Hp boleh NULL (Dewi Lestari, RM-2610-005 tidak punya nomor HP).
-- Kasus uji: tenaga kesehatan yang nomor HP-nya tidak dipakai pasien mana pun.

-- [J1] NOT IN. SS: p11_milestone_not_in_jebakan.png
-- Harapan: 0 baris, padahal seharusnya 6, karena daftar subquery mengandung NULL.
SELECT nama, no_Hp FROM tenaga_kesehatan
WHERE no_Hp NOT IN (SELECT no_Hp FROM pasien);

-- [J2] NOT EXISTS. SS: p11_milestone_not_exists_jebakan.png
-- Harapan: 6 baris, semua tenaga kesehatan (nomor HP-nya tidak ada pada pasien).
SELECT t.nama, t.no_Hp
FROM tenaga_kesehatan t
WHERE NOT EXISTS (SELECT 1 FROM pasien p WHERE p.no_Hp = t.no_Hp)
ORDER BY t.id_tenaga_kesehatan;

-- [J3] NOT IN diperbaiki (untuk laporan, tanpa screenshot)
-- Harapan: 6 baris, sama dengan J2.
SELECT nama, no_Hp FROM tenaga_kesehatan
WHERE no_Hp NOT IN (SELECT no_Hp FROM pasien WHERE no_Hp IS NOT NULL);