```sql
-- =====================================================
-- Modul 9 - Agregasi Data
-- Database : akad_077
-- NPM     : 25430077
-- Nama    : Divva Ramadhan Puja Pratama
-- =====================================================

USE akad_077;


-- =====================================================
-- F.1 Jumlah mahasiswa berdasarkan tahun ajaran dan semester
-- =====================================================

SET SESSION sql_mode = IF(
    FIND_IN_SET('ONLY_FULL_GROUP_BY', @@SESSION.sql_mode) = 0,
    CONCAT(@@SESSION.sql_mode, ',ONLY_FULL_GROUP_BY'),
    @@SESSION.sql_mode
);

SELECT
    s.tahun_ajaran,
    s.semester_ke,
    COUNT(DISTINCT k.NIM) AS jumlah_mahasiswa
FROM semester s
LEFT JOIN krs k
    ON k.id_semester = s.id_semester
GROUP BY
    s.tahun_ajaran,
    s.semester_ke
ORDER BY
    s.tahun_ajaran ASC,
    s.semester_ke ASC;


-- =====================================================
-- F.2 Jumlah mahasiswa pada setiap mata kuliah
-- =====================================================

SET SESSION sql_mode = IF(
    FIND_IN_SET('ONLY_FULL_GROUP_BY', @@SESSION.sql_mode) = 0,
    CONCAT(@@SESSION.sql_mode, ',ONLY_FULL_GROUP_BY'),
    @@SESSION.sql_mode
);

SELECT
    mk.kode_mk,
    mk.nama_mk,
    COUNT(DISTINCT k.NIM) AS jumlah_mahasiswa
FROM krs k
JOIN detail_krs dk
    ON dk.id_krs = k.id_krs
JOIN kelas_kuliah kl
    ON kl.id_kelas = dk.id_kelas
JOIN `mata_kuliah` mk
    ON mk.kode_mk = kl.kode_mk
GROUP BY
    mk.kode_mk,
    mk.nama_mk
ORDER BY
    jumlah_mahasiswa DESC;


-- =====================================================
-- F.3 Rata-rata nilai akhir setiap mata kuliah
-- =====================================================

SET SESSION sql_mode = IF(
    FIND_IN_SET('ONLY_FULL_GROUP_BY', @@SESSION.sql_mode) = 0,
    CONCAT(@@SESSION.sql_mode, ',ONLY_FULL_GROUP_BY'),
    @@SESSION.sql_mode
);

SELECT
    mk.kode_mk,
    mk.nama_mk,
    COUNT(n.nilai_akhir) AS jumlah_nilai,
    AVG(n.nilai_akhir) AS rata_rata
FROM nilai n
JOIN kelas_kuliah kl
    ON kl.id_kelas = n.id_kelas
JOIN `mata_kuliah` mk
    ON mk.kode_mk = kl.kode_mk
GROUP BY
    mk.kode_mk,
    mk.nama_mk
ORDER BY
    rata_rata DESC;


-- =====================================================
-- F.4 Mata kuliah dengan minimal 4 mahasiswa (HAVING)
-- =====================================================

SET SESSION sql_mode = IF(
    FIND_IN_SET('ONLY_FULL_GROUP_BY', @@SESSION.sql_mode) = 0,
    CONCAT(@@SESSION.sql_mode, ',ONLY_FULL_GROUP_BY'),
    @@SESSION.sql_mode
);

SELECT
    mk.kode_mk,
    mk.nama_mk,
    COUNT(DISTINCT k.NIM) AS jumlah_mahasiswa
FROM krs k
JOIN detail_krs dk
    ON dk.id_krs = k.id_krs
JOIN kelas_kuliah kl
    ON kl.id_kelas = dk.id_kelas
JOIN `mata_kuliah` mk
    ON mk.kode_mk = kl.kode_mk
GROUP BY
    mk.kode_mk,
    mk.nama_mk
HAVING
    COUNT(DISTINCT k.NIM) >= 4
ORDER BY
    jumlah_mahasiswa DESC;


-- =====================================================
-- F.5 Rekap nilai mahasiswa per semester (WITH ROLLUP)
-- =====================================================

SET SESSION sql_mode = IF(
    FIND_IN_SET('ONLY_FULL_GROUP_BY', @@SESSION.sql_mode) = 0,
    CONCAT(@@SESSION.sql_mode, ',ONLY_FULL_GROUP_BY'),
    @@SESSION.sql_mode
);

SELECT
    s.tahun_ajaran,
    s.semester_ke,
    COUNT(DISTINCT CASE
        WHEN n.nilai_akhir IS NOT NULL THEN k.NIM
    END) AS jumlah_mahasiswa,
    AVG(n.nilai_akhir) AS rata_rata_nilai
FROM nilai n
JOIN detail_krs dk
    ON dk.id_krs = n.id_krs
    AND dk.id_kelas = n.id_kelas
JOIN krs k
    ON k.id_krs = dk.id_krs
JOIN semester s
    ON s.id_semester = k.id_semester
GROUP BY
    s.tahun_ajaran,
    s.semester_ke
WITH ROLLUP;
```