-- =====================================================================
-- ANALISIS DATA — DIKELOMPOKKAN PER 3 PROSES BISNIS
-- =====================================================================

-- ---------------------------------------------------------------------
-- CEK DIMENSI CONFORMED
-- ---------------------------------------------------------------------
SELECT * FROM dim_language;
SELECT * FROM dim_type;
SELECT * FROM dim_origin;
SELECT * FROM dim_year;
SELECT * FROM dim_author;
SELECT * FROM dim_artist;
SELECT * FROM dim_genre;
SELECT * FROM dim_tag;
SELECT * FROM dim_publisher;

select * from bridge_novel_artist bna;

-- =====================================================================
-- PROSES BISNIS 1: PENILAIAN DAN POPULARITAS NOVEL
-- (fact_rating_popularity)
-- =====================================================================

select * from fact_rating_popularity;

-- Top 10 novel dengan rating tertinggi
SELECT TOP 10
    title,
    rating_score,
    rating_votes
FROM fact_rating_popularity
ORDER BY rating_score DESC, rating_votes DESC;

-- Top 10 novel paling banyak ditambahkan ke reading list
SELECT TOP 10
    title,
    reading_list_count
FROM fact_rating_popularity
ORDER BY reading_list_count DESC;

-- Top 10 novel dengan peringkat aktivitas mingguan terbaik
SELECT TOP 10
    title,
    activity_week_rank
FROM fact_rating_popularity
WHERE activity_week_rank > 0
ORDER BY activity_week_rank ASC;

-- Rata-rata rating berdasarkan bahasa
SELECT
    dl.language_name,
    AVG(frp.rating_score) AS avg_rating
FROM fact_rating_popularity frp
JOIN dim_language dl
    ON frp.language_key = dl.language_key
GROUP BY dl.language_name
ORDER BY avg_rating DESC;

-- Total reading list per tahun rilis
SELECT
    year_key,
    SUM(reading_list_count) AS total_reading_list
FROM fact_rating_popularity
GROUP BY year_key
ORDER BY year_key;

-- Rata-rata rating per genre (drill-across ke proses 3 lewat novel_key konforman)
SELECT
    dg.genre_name,
    AVG(frp.rating_score) AS avg_rating
FROM fact_rating_popularity frp
JOIN bridge_novel_genre bng
    ON frp.novel_key = bng.novel_key
JOIN dim_genre dg
    ON bng.genre_key = dg.genre_key
GROUP BY dg.genre_name
HAVING COUNT(*) >= 10
ORDER BY avg_rating DESC;

-- Rata-rata rating per author (drill-across ke proses 2 lewat novel_key konforman)
SELECT
    da.author_name,
    AVG(frp.rating_score) AS avg_rating
FROM fact_rating_popularity frp
JOIN bridge_novel_author bna
    ON frp.novel_key = bna.novel_key
JOIN dim_author da
    ON bna.author_key = da.author_key
GROUP BY da.author_name
HAVING COUNT(*) >= 5
ORDER BY avg_rating DESC;

-- Ringkasan keseluruhan rating & popularitas
SELECT
    COUNT(*) AS total_novel,
    AVG(rating_score) AS avg_rating,
    SUM(reading_list_count) AS total_reading_list,
    SUM(rating_votes) AS total_votes
FROM fact_rating_popularity;


-- =====================================================================
-- PROSES BISNIS 2: PENERBITAN DAN PRODUKSI KONTEN
-- (fact_publishing_production, bridge_novel_author, bridge_novel_artist)
-- =====================================================================

-- Distribusi novel berdasarkan tipe (Web Novel, Light Novel, dst)
SELECT
    dt.type_name,
    COUNT(*) AS total_novel
FROM fact_publishing_production fpp
JOIN dim_type dt
    ON fpp.type_key = dt.type_key
GROUP BY dt.type_name
ORDER BY total_novel DESC;

-- Distribusi novel berdasarkan tahun rilis
SELECT
    year_key,
    COUNT(*) AS total_novel
FROM fact_publishing_production
GROUP BY year_key
ORDER BY year_key;

-- Distribusi novel berdasarkan negara asal (origin)
SELECT
    do.origin_code,
    COUNT(*) AS total_novel
FROM fact_publishing_production fpp
JOIN dim_origin do
    ON fpp.origin_key = do.origin_key
GROUP BY do.origin_code
ORDER BY total_novel DESC;

-- Penulis (author) paling produktif
SELECT TOP 20
    da.author_name,
    COUNT(*) AS total_novel
FROM bridge_novel_author bna
JOIN dim_author da
    ON bna.author_key = da.author_key
GROUP BY da.author_name
ORDER BY total_novel DESC;

-- Ilustrator (artist) paling produktif
SELECT TOP 20
    da.artist_name,
    COUNT(*) AS total_novel
FROM bridge_novel_artist bna
JOIN dim_artist da
    ON bna.artist_key = da.artist_key
GROUP BY da.artist_name
ORDER BY total_novel DESC;

-- Status penyelesaian & penerjemahan konten
SELECT
    is_completed,
    completely_translated,
    COUNT(*) AS total_novel,
    AVG(chapter_count) AS avg_chapter
FROM fact_publishing_production
GROUP BY is_completed, completely_translated;


-- =====================================================================
-- PROSES BISNIS 3: KATEGORISASI DAN PENEMUAN KONTEN
-- (Content Categorization, Monetizing, and Discovery)
-- (fact_categorization_discovery, bridge_novel_genre, bridge_novel_tag,
--  bridge_novel_publisher)
-- =====================================================================

-- Distribusi novel berdasarkan bahasa (dipakai untuk filter discovery)
SELECT
    dl.language_name,
    COUNT(*) AS total_novel
FROM fact_categorization_discovery fcd
JOIN dim_language dl
    ON fcd.language_key = dl.language_key
GROUP BY dl.language_name
ORDER BY total_novel DESC;

-- Genre terpopuler (Top 20) untuk kebutuhan discovery/kategorisasi
SELECT TOP 20
    dg.genre_name,
    COUNT(*) AS total_novel
FROM bridge_novel_genre bng
JOIN dim_genre dg
    ON bng.genre_key = dg.genre_key
GROUP BY dg.genre_name
ORDER BY total_novel DESC;

-- Tag terpopuler (Top 20) untuk kebutuhan discovery/kategorisasi
SELECT TOP 20
    dt.tag_name,
    COUNT(*) AS total_novel
FROM bridge_novel_tag bnt
JOIN dim_tag dt
    ON bnt.tag_key = dt.tag_key
GROUP BY dt.tag_name
ORDER BY total_novel DESC;

-- Penerbit (publisher) dengan jumlah novel termonetisasi terbanyak
SELECT
    dp.publisher_name,
    COUNT(*) AS total_novel
FROM bridge_novel_publisher bnp
JOIN dim_publisher dp
    ON bnp.publisher_key = dp.publisher_key
GROUP BY dp.publisher_name
ORDER BY total_novel DESC;

-- Perbandingan jumlah & proporsi novel yang sudah dilisensikan (monetized) vs belum
SELECT
    licensed,
    COUNT(*) AS total_novel,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS persentase
FROM fact_categorization_discovery
GROUP BY licensed;

-- Rata-rata jumlah genre & tag per novel (kedalaman kategorisasi)
SELECT
    AVG(genre_count) AS avg_genre_per_novel
FROM (
    SELECT novel_key, COUNT(*) AS genre_count
    FROM bridge_novel_genre
    GROUP BY novel_key
) g;
