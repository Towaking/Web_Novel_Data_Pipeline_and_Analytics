-- =====================================================================
-- REDESAIN STAR SCHEMA BERDASARKAN 3 PROSES BISNIS (ENTERPRISE BUS MATRIX)
-- =====================================================================
-- Skema tunggal (fact_novel) pada CREATE_TABLE_2.sql dipecah menjadi TIGA
-- fact table yang masing-masing merepresentasikan satu proses bisnis,
-- dengan dimensi yang tetap CONFORMED (dipakai bersama lintas fact table):
--   1. fact_rating_popularity        -> Proses Penilaian & Popularitas Novel
--   2. fact_publishing_production    -> Proses Penerbitan & Produksi Konten
--   3. fact_categorization_discovery -> Proses Kategorisasi, Monetizing & Discovery
--
-- novel_key bersifat KONFORMAN: nilai novel_key untuk novel yang sama akan
-- selalu identik di ketiga fact table karena dibangkitkan satu kali dari
-- daftar novel bersih (data_novel.csv) sebelum data dipisah per proses,
-- sehingga ketiga fact table tetap bisa di-drill-across satu sama lain.

-- =========================
-- SOURCE / RAW TABLE (tetap, tidak berubah)
-- =========================
CREATE TABLE src_novel (
    title NVARCHAR(500),
    genres NVARCHAR(MAX),
    url NVARCHAR(500),
    series_id BIGINT,
    type NVARCHAR(100),
    type_origin NVARCHAR(50),
    tags NVARCHAR(MAX),
    language NVARCHAR(100),
    authors NVARCHAR(MAX),
    artists NVARCHAR(MAX),
    original_publisher NVARCHAR(MAX),
    english_publisher NVARCHAR(500),
    year INT,
    status_coo NVARCHAR(MAX),
    chapter_count INT,
    is_completed BIT,
    licensed BIT,
    completely_translated BIT,
    release_frequency NVARCHAR(100),
    rating_score FLOAT,
    rating_votes INT,
    activity_week_rank INT,
    activity_month_rank INT,
    activity_all_rank INT,
    reading_list_count INT,
    reading_list_month_rank INT,
    reading_list_all_rank INT
);

-- =========================
-- DIMENSI CONFORMED (dipakai bersama oleh ketiga proses bisnis)
-- =========================

CREATE TABLE dim_language(
    language_key INT IDENTITY(1,1) PRIMARY KEY,
    language_name NVARCHAR(100) NOT NULL
);

CREATE TABLE dim_type(
    type_key INT IDENTITY(1,1) PRIMARY KEY,
    type_name NVARCHAR(100) NOT NULL
);

CREATE TABLE dim_origin(
    origin_key INT IDENTITY(1,1) PRIMARY KEY,
    origin_code NVARCHAR(50) NOT NULL
);

CREATE TABLE dim_year(
    year_key INT PRIMARY KEY
);

CREATE TABLE dim_author(
    author_key INT IDENTITY(1,1) PRIMARY KEY,
    author_name NVARCHAR(500) NOT NULL
);

CREATE TABLE dim_artist(
    artist_key INT IDENTITY(1,1) PRIMARY KEY,
    artist_name NVARCHAR(500) NOT NULL
);

CREATE TABLE dim_genre(
    genre_key INT IDENTITY(1,1) PRIMARY KEY,
    genre_name NVARCHAR(200) NOT NULL
);

CREATE TABLE dim_tag(
    tag_key INT IDENTITY(1,1) PRIMARY KEY,
    tag_name NVARCHAR(500) NOT NULL
);

CREATE TABLE dim_publisher(
    publisher_key INT IDENTITY(1,1) PRIMARY KEY,
    publisher_name NVARCHAR(500) NOT NULL
);

-- =====================================================================
-- PROSES BISNIS 1: PENILAIAN DAN POPULARITAS NOVEL (RATING & POPULARITY)
-- Grain: 1 baris = 1 novel (snapshot rating & popularitas saat scraping)
-- Jenis proses: ANALITIK
-- =====================================================================
CREATE TABLE fact_rating_popularity(

    novel_key INT PRIMARY KEY,          -- konforman, sama di 3 fact table

    series_id BIGINT NOT NULL UNIQUE,
    title NVARCHAR(500) NOT NULL,
    url NVARCHAR(500),

    language_key INT,
    type_key INT,
    origin_key INT,
    year_key INT,

    rating_score FLOAT,
    rating_votes INT,

    activity_week_rank INT,
    activity_month_rank INT,
    activity_all_rank INT,

    reading_list_count INT,
    reading_list_month_rank INT,
    reading_list_all_rank INT,

    CONSTRAINT FK_Rating_Language FOREIGN KEY(language_key) REFERENCES dim_language(language_key),
    CONSTRAINT FK_Rating_Type     FOREIGN KEY(type_key)     REFERENCES dim_type(type_key),
    CONSTRAINT FK_Rating_Origin   FOREIGN KEY(origin_key)   REFERENCES dim_origin(origin_key),
    CONSTRAINT FK_Rating_Year     FOREIGN KEY(year_key)     REFERENCES dim_year(year_key)
);

-- =====================================================================
-- PROSES BISNIS 2: PENERBITAN DAN PRODUKSI KONTEN (PUBLISHING & PRODUCTION)
-- Grain: 1 baris = 1 novel (status produksi/penerjemahan konten)
-- Jenis proses: OPERASIONAL
-- =====================================================================
CREATE TABLE fact_publishing_production(

    novel_key INT PRIMARY KEY,          -- konforman, sama di 3 fact table

    series_id BIGINT NOT NULL UNIQUE,
    title NVARCHAR(500) NOT NULL,
    url NVARCHAR(500),

    language_key INT,
    type_key INT,
    origin_key INT,
    year_key INT,

    chapter_count INT,
    is_completed BIT,
    completely_translated BIT,

    CONSTRAINT FK_Publish_Language FOREIGN KEY(language_key) REFERENCES dim_language(language_key),
    CONSTRAINT FK_Publish_Type     FOREIGN KEY(type_key)     REFERENCES dim_type(type_key),
    CONSTRAINT FK_Publish_Origin   FOREIGN KEY(origin_key)   REFERENCES dim_origin(origin_key),
    CONSTRAINT FK_Publish_Year     FOREIGN KEY(year_key)     REFERENCES dim_year(year_key)
);

-- Bridge table milik proses 2: siapa yang memproduksi konten (many-to-many)
CREATE TABLE bridge_novel_author(
    novel_key INT NOT NULL,
    author_key INT NOT NULL,
    PRIMARY KEY(novel_key, author_key),
    FOREIGN KEY(novel_key)  REFERENCES fact_publishing_production(novel_key),
    FOREIGN KEY(author_key) REFERENCES dim_author(author_key)
);

CREATE TABLE bridge_novel_artist(
    novel_key INT NOT NULL,
    artist_key INT NOT NULL,
    PRIMARY KEY(novel_key, artist_key),
    FOREIGN KEY(novel_key)  REFERENCES fact_publishing_production(novel_key),
    FOREIGN KEY(artist_key) REFERENCES dim_artist(artist_key)
);

-- =====================================================================
-- PROSES BISNIS 3: KATEGORISASI DAN PENEMUAN KONTEN
-- (CONTENT CATEGORIZATION, MONETIZING, AND DISCOVERY)
-- Grain: 1 baris = 1 novel (status lisensi/monetisasi + atribut discovery)
-- Jenis proses: STRATEGIS
-- =====================================================================
CREATE TABLE fact_categorization_discovery(

    novel_key INT PRIMARY KEY,          -- konforman, sama di 3 fact table

    series_id BIGINT NOT NULL UNIQUE,
    title NVARCHAR(500) NOT NULL,
    url NVARCHAR(500),

    language_key INT,
    type_key INT,
    origin_key INT,
    year_key INT,

    licensed BIT,                       -- status monetizing (lisensi terjemahan resmi)

    CONSTRAINT FK_Cat_Language FOREIGN KEY(language_key) REFERENCES dim_language(language_key),
    CONSTRAINT FK_Cat_Type     FOREIGN KEY(type_key)     REFERENCES dim_type(type_key),
    CONSTRAINT FK_Cat_Origin   FOREIGN KEY(origin_key)   REFERENCES dim_origin(origin_key),
    CONSTRAINT FK_Cat_Year     FOREIGN KEY(year_key)     REFERENCES dim_year(year_key)
);

-- Bridge table milik proses 3: kategorisasi & monetizing (many-to-many)
CREATE TABLE bridge_novel_genre(
    novel_key INT NOT NULL,
    genre_key INT NOT NULL,
    PRIMARY KEY(novel_key, genre_key),
    FOREIGN KEY(novel_key) REFERENCES fact_categorization_discovery(novel_key),
    FOREIGN KEY(genre_key) REFERENCES dim_genre(genre_key)
);

CREATE TABLE bridge_novel_tag(
    novel_key INT NOT NULL,
    tag_key INT NOT NULL,
    PRIMARY KEY(novel_key, tag_key),
    FOREIGN KEY(novel_key) REFERENCES fact_categorization_discovery(novel_key),
    FOREIGN KEY(tag_key)   REFERENCES dim_tag(tag_key)
);

CREATE TABLE bridge_novel_publisher(
    novel_key INT NOT NULL,
    publisher_key INT NOT NULL,
    PRIMARY KEY(novel_key, publisher_key),
    FOREIGN KEY(novel_key)      REFERENCES fact_categorization_discovery(novel_key),
    FOREIGN KEY(publisher_key) REFERENCES dim_publisher(publisher_key)
);
