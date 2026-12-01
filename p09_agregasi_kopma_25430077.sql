-- =========================================================
-- MODUL 9: AGREGASI KOPMA
-- NIM: 25430077
-- Database: kopma_077
-- =========================================================

-- D.1 Menyiapkan Mode dan Data
-- Mengaktifkan ONLY_FULL_GROUP_BY pada sesi saat ini.
-- Mode ini memastikan kolom non-agregat ditulis dengan benar di GROUP BY.

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- Memeriksa jumlah nota dan rentang tanggal transaksi.
-- Referensi buku: 75 nota, 2 September - 31 Oktober 2026.
-- Hasil aktual mengikuti data yang tersedia di database kopma_077.

SELECT
    COUNT(*) AS nota,
    MIN(tgl_penjualan) AS awal,
    MAX(tgl_penjualan) AS akhir
FROM penjualan;


-- =========================================================
-- D.2 Total Satu Nota
-- Menghitung total harga barang dari satu nota penjualan.
-- Nota yang diuji: PJ-2609-0142

SELECT
    p.no_nota_penjualan,
    SUM(
        d.qty_detail_penjualan *
        d.harga_satuan_detail_penjualan
    ) AS jumlah
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0142'
GROUP BY
    p.id_penjualan,
    p.no_nota_penjualan;


-- D.2 Titik Analisis 1
-- Uji ONLY_FULL_GROUP_BY dengan menghapus
-- no_nota_penjualan dari GROUP BY.
-- Kueri ini sengaja menyebabkan ERROR 1055.

SELECT
    p.no_nota_penjualan,
    SUM(
        d.qty_detail_penjualan *
        d.harga_satuan_detail_penjualan
    ) AS jumlah
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0142'
GROUP BY p.id_penjualan;


-- =========================================================
-- D.3 Laporan Omzet Harian dan Bulanan (KI-01)
-- Laporan omzet harian pada September 2026.
-- WITH ROLLUP menambahkan baris total keseluruhan.

SELECT
    DATE(p.tgl_penjualan) AS tanggal,
    COUNT(DISTINCT p.id_penjualan) AS jumlah_nota,
    SUM(
        d.qty_detail_penjualan *
        d.harga_satuan_detail_penjualan
    ) AS omzet
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-24'
  AND p.tgl_penjualan < '2026-10-01'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;


-- D.3 Laporan Omzet Bulanan (KI-01)
-- Mengelompokkan transaksi berdasarkan bulan.
-- Baris NULL dari ROLLUP menunjukkan total keseluruhan.

SELECT
    DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
    COUNT(DISTINCT p.id_penjualan) AS jumlah_nota,
    SUM(
        d.qty_detail_penjualan *
        d.harga_satuan_detail_penjualan
    ) AS omzet
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01'
  AND p.tgl_penjualan < '2026-11-01'
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;


-- D.3 Titik Analisis 2
-- Membandingkan jumlah nota unik dengan jumlah baris detail
-- pada transaksi bulan September 2026.
-- COUNT(DISTINCT) menghitung nota unik.
-- COUNT(*) menghitung baris hasil JOIN, yaitu baris detail.

SELECT
    COUNT(DISTINCT p.id_penjualan) AS jumlah_nota,
    COUNT(*) AS jumlah_baris_detail
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01'
  AND p.tgl_penjualan < '2026-10-01';


-- =========================================================
-- D.4 Menyaring Kelompok dengan HAVING
-- Menampilkan kasir yang melayani lebih dari 20 nota.
-- HAVING digunakan untuk menyaring hasil pengelompokan.

SELECT
    pt.kode_petugas,
    pt.nama_petugas,
    COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt
    ON pt.id_petugas = p.id_petugas
GROUP BY
    pt.id_petugas,
    pt.kode_petugas,
    pt.nama_petugas
HAVING COUNT(*) > 20;


-- D.4 Menampilkan Barang dengan Total Qty Terjual Kurang dari 10
-- Mengelompokkan penjualan berdasarkan barang.
-- HAVING menyaring barang berdasarkan jumlah penjualan total.

SELECT
    b.nama_barang,
    SUM(d.qty_detail_penjualan) AS total_qty
FROM detail_penjualan d
JOIN barang b
    ON b.id_barang = d.id_barang
GROUP BY
    b.id_barang,
    b.nama_barang
HAVING SUM(d.qty_detail_penjualan) < 10;


-- D.4 Titik Analisis 3
-- Menghitung rata-rata belanja per nota untuk anggota saja.
-- WHERE menyaring transaksi anggota sebelum pengelompokan.
-- Subquery menghitung total masing-masing nota,
-- lalu AVG menghitung rata-rata dari total nota tersebut.

SELECT
    AVG(total_nota) AS rata_belanja_anggota
FROM (
    SELECT
        p.id_penjualan,
        SUM(
            d.qty_detail_penjualan *
            d.harga_satuan_detail_penjualan
        ) AS total_nota
    FROM penjualan p
    JOIN detail_penjualan d
        ON d.id_penjualan = p.id_penjualan
    WHERE p.id_anggota IS NOT NULL
    GROUP BY p.id_penjualan
) AS ringkasan_nota;


-- E.1 Total nota, diskon anggota aktif 5%,
--     total setelah diskon, dan kembalian > Rp4.000

SELECT
    hasil.no_nota_penjualan,
    hasil.status_anggota,
    hasil.total_belanja,
    hasil.diskon,
    hasil.total_setelah_diskon,
    hasil.bayar_penjualan,
    hasil.kembalian
FROM (
    SELECT
        hitung.*,
        (hitung.bayar_penjualan - hitung.total_setelah_diskon) AS kembalian
    FROM (
        SELECT
            p.no_nota_penjualan,
            a.status_anggota,
            SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_belanja,
            CASE
                WHEN a.status_anggota = 'aktif'
                THEN SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) * 0.05
                ELSE 0
            END AS diskon,
            SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)
            -
            CASE
                WHEN a.status_anggota = 'aktif'
                THEN SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) * 0.05
                ELSE 0
            END AS total_setelah_diskon,
            p.bayar_penjualan
        FROM penjualan p
        JOIN detail_penjualan d
            ON d.id_penjualan = p.id_penjualan
        LEFT JOIN anggota a
            ON a.id_anggota = p.id_anggota
        GROUP BY
            p.id_penjualan,
            p.no_nota_penjualan,
            a.status_anggota,
            p.bayar_penjualan
    ) AS hitung
) AS hasil
WHERE hasil.kembalian > 4000;


-- E.2 Omzet per kategori barang per bulan
--     menggunakan WITH ROLLUP

SELECT
    YEAR(p.tgl_penjualan) AS tahun,
    MONTH(p.tgl_penjualan) AS bulan,
    b.kategori_barang,
    SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
JOIN barang b
    ON b.id_barang = d.id_barang
GROUP BY
    YEAR(p.tgl_penjualan),
    MONTH(p.tgl_penjualan),
    b.kategori_barang
WITH ROLLUP;
