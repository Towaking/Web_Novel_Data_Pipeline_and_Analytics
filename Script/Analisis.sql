select * from dim_artist da;

select * from dim_author da;

select * from dim_genre dg;

select * from dim_language dl;

select * from dim_origin do;

select * from dim_publisher dp;

select * from dim_tag dt;

select * from dim_type dt;

select * from dim_year dy;

SELECT *
FROM stg_novel sn;

select * from dim_genre dg;
select * from dim_tag dt;


SELECT TOP 10
    title,
    rating_score,
    rating_votes
FROM fact_novel
ORDER BY rating_score DESC, rating_votes DESC;

SELECT TOP 10
    title,
    reading_list_count
FROM fact_novel
ORDER BY reading_list_count DESC;

SELECT TOP 10
    title,
    activity_week_rank
FROM fact_novel
WHERE activity_week_rank > 0
ORDER BY activity_week_rank ASC;

SELECT
    dl.language_name,
    AVG(fn.rating_score) AS avg_rating
FROM fact_novel fn
JOIN dim_language dl
    ON fn.language_key = dl.language_key
GROUP BY dl.language_name
ORDER BY avg_rating DESC;


SELECT
    year_key,
    SUM(reading_list_count) AS total_reading_list
FROM fact_novel
GROUP BY year_key
ORDER BY year_key;

SELECT
    do.origin_code,
    COUNT(*) AS total_novel
FROM fact_novel fn
JOIN dim_origin do
    ON fn.origin_key = do.origin_key
GROUP BY do.origin_code
ORDER BY total_novel DESC;


SELECT
    dl.language_name,
    COUNT(*) AS total_novel
FROM fact_novel fn
JOIN dim_language dl
    ON fn.language_key = dl.language_key
GROUP BY dl.language_name
ORDER BY total_novel DESC;


SELECT
    year_key,
    COUNT(*) AS total_novel
FROM fact_novel
GROUP BY year_key
ORDER BY year_key;

SELECT
    dt.type_name,
    COUNT(*) AS total_novel
FROM fact_novel fn
JOIN dim_type dt
    ON fn.type_key = dt.type_key
GROUP BY dt.type_name
ORDER BY total_novel DESC;

SELECT
    dp.publisher_name,
    COUNT(*) AS total_novel
FROM bridge_novel_publisher bnp
JOIN dim_publisher dp
    ON bnp.publisher_key = dp.publisher_key
GROUP BY dp.publisher_name
ORDER BY total_novel DESC;


SELECT TOP 20
    dg.genre_name,
    COUNT(*) AS total_novel
FROM bridge_novel_genre bng
JOIN dim_genre dg
    ON bng.genre_key = dg.genre_key
GROUP BY dg.genre_name
ORDER BY total_novel DESC;

SELECT TOP 20
    dt.tag_name,
    COUNT(*) AS total_novel
FROM bridge_novel_tag bnt
JOIN dim_tag dt
    ON bnt.tag_key = dt.tag_key
GROUP BY dt.tag_name
ORDER BY total_novel DESC;

SELECT TOP 20
    da.author_name,
    COUNT(*) AS total_novel
FROM bridge_novel_author bna
JOIN dim_author da
    ON bna.author_key = da.author_key
GROUP BY da.author_name
ORDER BY total_novel DESC;


SELECT TOP 20
    da.artist_name,
    COUNT(*) AS total_novel
FROM bridge_novel_artist bna
JOIN dim_artist da
    ON bna.artist_key = da.artist_key
GROUP BY da.artist_name
ORDER BY total_novel DESC;

SELECT
    dg.genre_name,
    AVG(fn.rating_score) AS avg_rating
FROM fact_novel fn
JOIN bridge_novel_genre bng
    ON fn.novel_key = bng.novel_key
JOIN dim_genre dg
    ON bng.genre_key = dg.genre_key
GROUP BY dg.genre_name
HAVING COUNT(*) >= 10
ORDER BY avg_rating DESC;

SELECT
    da.author_name,
    AVG(fn.rating_score) AS avg_rating
FROM fact_novel fn
JOIN bridge_novel_author bna
    ON fn.novel_key = bna.novel_key
JOIN dim_author da
    ON bna.author_key = da.author_key
GROUP BY da.author_name
HAVING COUNT(*) >= 5
ORDER BY avg_rating DESC;

SELECT
    COUNT(*) AS total_novel,
    AVG(rating_score) AS avg_rating,
    SUM(reading_list_count) AS total_reading_list,
    SUM(rating_votes) AS total_votes
FROM fact_novel;

