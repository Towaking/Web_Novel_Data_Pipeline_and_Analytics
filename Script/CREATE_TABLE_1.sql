-- =========================
-- SOURCE / RAW TABLE
-- =========================
-- Menyimpan data mentah hasil scraping apa adanya (identik dengan struktur
-- scrapped_novel.csv), belum dinormalisasi, belum memiliki surrogate key,
-- dan kolom multi-nilai (genres, tags, authors, dst) masih berupa string
-- dipisah koma. Tabel ini BUKAN bagian dari star schema (bukan fact/dimensi),
-- melainkan landing area sebelum proses transformasi (lihat test.ipynb & ETL.py).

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
-- DIMENSIONS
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

-- =========================
-- FACT
-- =========================
-- Tabel fakta utama (grain: satu baris = satu novel), sudah dinormalisasi,
-- memiliki surrogate key (novel_key) dan foreign key ke seluruh dimensi
-- sederhana, serta measure numerik (rating, ranking, chapter, dst).

CREATE TABLE fact_novel(

    novel_key INT IDENTITY(1,1) PRIMARY KEY,

    series_id BIGINT NOT NULL UNIQUE,
    title NVARCHAR(500) NOT NULL,
    url NVARCHAR(500),

    language_key INT,
    type_key INT,
    origin_key INT,
    year_key INT,

    chapter_count INT,

    is_completed BIT,
    licensed BIT,
    completely_translated BIT,

    rating_score FLOAT,
    rating_votes INT,

    activity_week_rank INT,
    activity_month_rank INT,
    activity_all_rank INT,

    reading_list_count INT,
    reading_list_month_rank INT,
    reading_list_all_rank INT,

    CONSTRAINT FK_Fact_Language
        FOREIGN KEY(language_key)
        REFERENCES dim_language(language_key),

    CONSTRAINT FK_Fact_Type
        FOREIGN KEY(type_key)
        REFERENCES dim_type(type_key),

    CONSTRAINT FK_Fact_Origin
        FOREIGN KEY(origin_key)
        REFERENCES dim_origin(origin_key),

    CONSTRAINT FK_Fact_Year
        FOREIGN KEY(year_key)
        REFERENCES dim_year(year_key)
);

-- =========================
-- BRIDGE TABLES
-- =========================

CREATE TABLE bridge_novel_author(

    novel_key INT NOT NULL,
    author_key INT NOT NULL,

    PRIMARY KEY(novel_key, author_key),

    FOREIGN KEY(novel_key)
        REFERENCES fact_novel(novel_key),

    FOREIGN KEY(author_key)
        REFERENCES dim_author(author_key)
);

CREATE TABLE bridge_novel_artist(

    novel_key INT NOT NULL,
    artist_key INT NOT NULL,

    PRIMARY KEY(novel_key, artist_key),

    FOREIGN KEY(novel_key)
        REFERENCES fact_novel(novel_key),

    FOREIGN KEY(artist_key)
        REFERENCES dim_artist(artist_key)
);

CREATE TABLE bridge_novel_genre(

    novel_key INT NOT NULL,
    genre_key INT NOT NULL,

    PRIMARY KEY(novel_key, genre_key),

    FOREIGN KEY(novel_key)
        REFERENCES fact_novel(novel_key),

    FOREIGN KEY(genre_key)
        REFERENCES dim_genre(genre_key)
);

CREATE TABLE bridge_novel_tag(

    novel_key INT NOT NULL,
    tag_key INT NOT NULL,

    PRIMARY KEY(novel_key, tag_key),

    FOREIGN KEY(novel_key)
        REFERENCES fact_novel(novel_key),

    FOREIGN KEY(tag_key)
        REFERENCES dim_tag(tag_key)
);

CREATE TABLE bridge_novel_publisher(

    novel_key INT NOT NULL,
    publisher_key INT NOT NULL,

    PRIMARY KEY(novel_key, publisher_key),

    FOREIGN KEY(novel_key)
        REFERENCES fact_novel(novel_key),

    FOREIGN KEY(publisher_key)
        REFERENCES dim_publisher(publisher_key)
);
