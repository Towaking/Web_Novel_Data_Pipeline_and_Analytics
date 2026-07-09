import os
import pandas as pd

def explode_dimension(df, column, key_name):

    temp = (
        df[['series_id', column]]
        .dropna()
        .copy()
    )

    temp[column] = temp[column].astype(str).str.split(',')

    temp = temp.explode(column)

    temp[column] = temp[column].str.strip()

    temp = temp[temp[column] != '']

    dim = (
        temp[[column]]
        .drop_duplicates()
        .reset_index(drop=True)
    )

    dim[key_name] = dim.index + 1

    bridge = temp.merge(
        dim,
        on=column,
        how='left'
    )

    return dim, bridge


def main(df):

    print("Building Dimensions...")

    # =========================
    # Simple Dimensions
    # =========================

    dim_language = (
        df[['language']]
        .drop_duplicates()
        .reset_index(drop=True)
    )
    dim_language['language_key'] = dim_language.index + 1

    dim_type = (
        df[['type']]
        .drop_duplicates()
        .reset_index(drop=True)
    )
    dim_type['type_key'] = dim_type.index + 1

    dim_origin = (
        df[['type_origin']]
        .drop_duplicates()
        .reset_index(drop=True)
    )
    dim_origin['origin_key'] = dim_origin.index + 1

    dim_year = (
        df[['year']]
        .drop_duplicates()
        .sort_values('year')
        .reset_index(drop=True)
    )

    dim_year.columns = ['year_key']

    # =========================
    # Multi Value Dimensions
    # =========================

    dim_author, bridge_author = explode_dimension(
        df,
        'authors',
        'author_key'
    )

    dim_author = dim_author.rename(
        columns={
            'authors': 'author_name'
        }
    )

    dim_artist, bridge_artist = explode_dimension(
        df,
        'artists',
        'artist_key'
    )

    dim_artist = dim_artist.rename(
        columns={
            'artists': 'artist_name'
        }
    )

    dim_genre, bridge_genre = explode_dimension(
        df,
        'genres',
        'genre_key'
    )

    dim_genre = dim_genre.rename(
        columns={
            'genres': 'genre_name'
        }
    )

    dim_tag, bridge_tag = explode_dimension(
        df,
        'tags',
        'tag_key'
    )

    dim_tag = dim_tag.rename(
        columns={
            'tags': 'tag_name'
        }
    )

    dim_publisher, bridge_publisher = explode_dimension(
        df,
        'original_publisher',
        'publisher_key'
    )

    dim_publisher = dim_publisher.rename(
        columns={
            'original_publisher': 'publisher_name'
        }
    )



    # =========================
    # Fact Table
    # =========================

    fact = df.copy()

    fact = fact.merge(
        dim_language,
        on='language',
        how='left'
    )

    fact = fact.merge(
        dim_type,
        on='type',
        how='left'
    )

    fact = fact.merge(
        dim_origin,
        on='type_origin',
        how='left'
    )

    fact['novel_key'] = range(
        1,
        len(fact) + 1
    )

    fact_novel = fact[
        [
            'novel_key',
            'series_id',
            'title',
            'url',

            'language_key',
            'type_key',
            'origin_key',

            'year',

            'chapter_count',

            'is_completed',
            'licensed',
            'completely_translated',

            'rating_score',
            'rating_votes',

            'activity_week_rank',
            'activity_month_rank',
            'activity_all_rank',

            'reading_list_count',
            'reading_list_month_rank',
            'reading_list_all_rank'
        ]
    ].copy()

    fact_novel = fact_novel.rename(
        columns={
            'year': 'year_key'
        }
    )

    # =========================
    # Bridge Tables
    # =========================
    dim_author = dim_author[
        ['author_key', 'author_name']
    ]

    dim_artist = dim_artist[
        ['artist_key', 'artist_name']
    ]

    dim_genre = dim_genre[
        ['genre_key', 'genre_name']
    ]

    dim_tag = dim_tag[
        ['tag_key', 'tag_name']
    ]

    dim_publisher = dim_publisher[
        ['publisher_key', 'publisher_name']
    ]

    novel_lookup = fact_novel[
        ['novel_key', 'series_id']
    ]

    bridge_author = (
        bridge_author
        .merge(
            novel_lookup,
            on='series_id',
            how='left'
        )[
            ['novel_key', 'author_key']
        ]
        .drop_duplicates()
    )

    bridge_artist = (
        bridge_artist
        .merge(
            novel_lookup,
            on='series_id',
            how='left'
        )[
            ['novel_key', 'artist_key']
        ]
        .drop_duplicates()
    )

    bridge_genre = (
        bridge_genre
        .merge(
            novel_lookup,
            on='series_id',
            how='left'
        )[
            ['novel_key', 'genre_key']
        ]
        .drop_duplicates()
    )

    bridge_tag = (
        bridge_tag
        .merge(
            novel_lookup,
            on='series_id',
            how='left'
        )[
            ['novel_key', 'tag_key']
        ]
        .drop_duplicates()
    )

    bridge_publisher = (
        bridge_publisher
        .merge(
            novel_lookup,
            on='series_id',
            how='left'
        )[
            ['novel_key', 'publisher_key']
        ]
        .drop_duplicates()
    )

    dim_language = dim_language.rename(
        columns={'language': 'language_name'}
    )

    dim_language = dim_language[
        ['language_key', 'language_name']
    ]

    dim_type = dim_type.rename(
        columns={'type': 'type_name'}
    )

    dim_type = dim_type[
        ['type_key', 'type_name']
    ]

    dim_origin = dim_origin.rename(
        columns={'type_origin': 'origin_code'}
    )

    dim_origin = dim_origin[
        ['origin_key', 'origin_code']
    ]

    # =========================
    # Export
    # =========================

    print("Saving CSVs...")

    dim_language.to_csv("./dw/dim_language.csv", index=False)
    dim_type.to_csv("./dw/dim_type.csv", index=False)
    dim_origin.to_csv("./dw/dim_origin.csv", index=False)
    dim_year.to_csv("./dw/dim_year.csv", index=False)

    dim_author.to_csv("./dw/dim_author.csv", index=False)
    dim_artist.to_csv("./dw/dim_artist.csv", index=False)
    dim_genre.to_csv("./dw/dim_genre.csv", index=False)
    dim_tag.to_csv("./dw/dim_tag.csv", index=False)
    dim_publisher.to_csv("./dw/dim_publisher.csv", index=False)

    fact_novel.to_csv("./dw/src_novel.csv", index=False)

    bridge_author.to_csv(
        "./dw/bridge_novel_author.csv",
        index=False
    )

    bridge_artist.to_csv(
        "./dw/bridge_novel_artist.csv",
        index=False
    )

    bridge_genre.to_csv(
        "./dw/bridge_novel_genre.csv",
        index=False
    )

    bridge_tag.to_csv(
        "./dw/bridge_novel_tag.csv",
        index=False
    )

    bridge_publisher.to_csv(
        "./dw/bridge_novel_publisher.csv",
        index=False
    )

    print("Done!")

    return {
        "fact_novel": fact_novel,
        "dim_language": dim_language,
        "dim_type": dim_type,
        "dim_origin": dim_origin,
        "dim_year": dim_year,
        "dim_author": dim_author,
        "dim_artist": dim_artist,
        "dim_genre": dim_genre,
        "dim_tag": dim_tag,
        "dim_publisher": dim_publisher
    }


if __name__ == "__main__":
    os.makedirs("./dw", exist_ok=True)

    df = pd.read_csv("./dataset/data_novel.csv")

    df = df.convert_dtypes()
    # Bersihkan string kosong
    string_cols = df.select_dtypes(include=['object', 'string']).columns

    for col in string_cols:
        df[col] = (
            df[col]
            .astype(str)
            .str.strip()
            .replace({
                '': 'Unknown',
                'nan': 'Unknown',
                'None': 'Unknown',
                '<NA>': 'Unknown'
            })
        )

    result = main(df)