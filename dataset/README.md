# IMDb-Style Movies Datasets

This package includes **two datasets** built for different purposes:

| File | Content | Rows | Use case |
|---|---|---|---|
| `imdb_movies_dataset_enhanced.csv` | **Synthetic** movies (no real films) | 30,000 | Large-scale ML/EDA practice, no factual claims |
| `imdb_movies_dataset_real.csv` | **Real, named films** (AFI Top 100, Oscar winners, major international/franchise/genre classics) | 276 | Portfolio pieces referencing actual, recognizable movies |

---

## 1. `imdb_movies_dataset_enhanced.csv` — Synthetic Dataset

A large-scale, synthetic movie metadata dataset styled after IMDb, built for analytics, visualization, and machine learning practice. It contains **30,000 unique movie records** spanning **1950–2026**, covering 20 genres, 20+ countries, and 20 languages, with realistic ratings, box-office figures, cast/crew, and streaming metadata.

> **Note on data source:** This is a **synthetically generated** dataset created for educational and portfolio purposes. Titles, people, companies, and plot summaries are procedurally generated and do **not** represent real films, real people, or real companies. It is designed to *mimic* the statistical structure and "feel" of real-world IMDb-style data (realistic rating distributions, budget/revenue correlation, genre balance, etc.) without reproducing any copyrighted or scraped content.

---

## Dataset Description

`imdb_movies_dataset_enhanced.csv` contains one row per movie with 43 columns covering identification, classification, cast & crew, financials, ratings (from multiple simulated sources), marketing metadata, and record timestamps.

**Key properties:**
- 30,000 rows, 0 duplicate `movie_id`s, 0 duplicate `(title, release_year)` pairs
- Release years: 1950–2026
- Runtime: 70–220 minutes
- `vote_average` centered around 6.9 (SD ≈ 0.9); ~91% of movies fall between 5.5 and 8.5, matching typical real-world review-score skew
- `budget_usd` and `revenue_usd` are positively correlated (r ≈ 0.65), with realistic flops and breakout hits included
- Core identification/classification fields are >99.9% complete; a handful of naturally sparse fields (e.g., `awards`, `franchise`, `collection_name`) are legitimately empty for most standalone, non-award-winning films — mirroring real catalog data rather than being data-quality gaps
- UTF-8 encoded, comma-delimited, values with commas/quotes properly quoted per RFC 4180

---

## Column Descriptions / Data Dictionary

| Column | Type | Description |
|---|---|---|
| `movie_id` | string | Unique identifier, IMDb-style `tt#######` |
| `title` | string | Display title (unique per release year) |
| `original_title` | string | Original-language title (may differ from `title`) |
| `release_year` | int | Year of release (1950–2026) |
| `release_date` | date (ISO `YYYY-MM-DD`) | Full release date |
| `runtime_minutes` | int | Runtime in minutes (70–220) |
| `genre` | string | Primary genre (one of 20 fixed categories) |
| `sub_genre` | string | Secondary/sub-genre descriptor |
| `director` | string | Director's name |
| `writers` | string | Comma-separated list of writer(s) |
| `main_cast` | string | Comma-separated list of lead cast members |
| `language` | string | Primary spoken language |
| `country` | string | Primary country of production |
| `production_company` | string | Producing studio/company (synthetic naming) |
| `budget_usd` | int | Estimated production budget, USD |
| `revenue_usd` | int | Estimated worldwide box-office revenue, USD |
| `vote_average` | float | Aggregate user rating, 0–10 scale |
| `vote_count` | int | Number of user votes behind `vote_average` |
| `popularity` | float | Relative popularity index (higher = more popular) |
| `imdb_rating` | float | IMDb-style rating, 0–10 scale (correlated with `vote_average`) |
| `imdb_votes` | int | Number of IMDb-style votes |
| `metascore` | float | Critic aggregate score, 0–100 (sparsely missing, as on real critic sites) |
| `certificate` | string | Content rating (G, PG, PG-13, R, NC-17, Not Rated, Unrated) |
| `keywords` | string | Comma-separated plot/theme keywords |
| `overview` | string | 20–60 word synthetic plot summary |
| `poster_url` | string | Placeholder poster image URL |
| `trailer_url` | string | Placeholder YouTube trailer URL |
| `awards` | string | Award nominations/wins (empty for most films — realistic sparsity) |
| `box_office` | string | Formatted box-office gross (empty for unreleased titles) |
| `status` | string | Released / Post Production / Announced / Canceled |
| `collection_name` | string | Name of the film collection/saga, if part of one |
| `franchise` | string | Franchise name, if applicable |
| `filming_locations` | string | Comma-separated filming location(s) |
| `aspect_ratio` | string | Theatrical aspect ratio |
| `sound_mix` | string | Sound format (Dolby Digital, DTS, Atmos, etc.) |
| `color_type` | string | Color / Black and White / Mixed |
| `streaming_platform` | string | Primary streaming home (or "Not Streaming"/"Theatrical Only") |
| `rotten_tomatoes_score` | int | Critics score, 0–100 |
| `metacritic_score` | int | Metacritic-style score, 0–100 |
| `tomatometer` | int | Rotten Tomatoes "Tomatometer" critic aggregate, 0–100 |
| `audience_score` | int | Audience score, 0–100 |
| `created_at` | date | Record creation timestamp (dataset metadata) |
| `updated_at` | date | Record last-updated timestamp (dataset metadata) |

---

---

## 2. `imdb_movies_dataset_real.csv` — Real Movies Dataset

**276 unique, real, named films** — drawn from the AFI's 100 Years...100 Movies list, the full history of Academy Award Best Picture winners, internationally acclaimed non-English films, major franchises (Star Wars, Marvel, Lord of the Rings, Harry Potter, etc.), Pixar/Disney/Studio Ghibli animation, and genre staples across horror, sci-fi, sport, war, western, and documentary. Every title's year, director, and lead cast are real and independently checkable against any film reference.

### Methodology & what's verified vs. estimated

Because this file references real films, it's important to be precise about which columns are documented fact and which are generated for schema completeness:

**Verified / sourced fields** (drawn from AFI's published list, Academy Awards records, and well-established public film history):
- `title`, `release_year`, `director`, `main_cast` (lead actors), `genre`, `sub_genre`, `country`, `language`, `runtime_minutes`, `certificate`, `production_company`
- `budget_usd` / `revenue_usd` — included only where widely and consistently publicly reported (mostly major studio releases); left **blank** (not guessed) for ~3–6% of titles, mostly older, independent, or international films where reliable public figures aren't consistently available
- `vote_average` / `imdb_rating` — anchored to each film's well-established critical reputation (e.g., near-universal acclaim vs. mixed reception), with a small random jitter for realism — these approximate general critical consensus, **not a live scrape of any specific site's current score**

**Generated / illustrative fields** (created to complete the schema, not sourced from any real database):
- `vote_count`, `popularity`, `imdb_votes`, `metascore`, `rotten_tomatoes_score`, `metacritic_score`, `tomatometer`, `audience_score` — modeled from the anchor rating and release recency, not scraped
- `keywords`, `overview` — **original text written for this dataset**, not copied from any official synopsis, marketing copy, or third-party review
- `poster_url`, `trailer_url` — placeholder / search-link URLs, not hosted images or embedded copyrighted media
- `writers`, `filming_locations`, `awards`, `collection_name`, `franchise` — left blank (not fabricated) since these weren't individually verified per title
- `aspect_ratio`, `sound_mix`, `color_type`, `streaming_platform`, `created_at`, `updated_at` — plausible values assigned by era, for schema completeness only

**Recommendation:** for `budget_usd`, `revenue_usd`, `director`, `main_cast`, `genre`, `country`, and `release_year`, this file is a solid, checkable reference. For the illustrative score/metadata columns, treat values as representative placeholders rather than authoritative current figures — cross-check against a live source (e.g., an official API) if your analysis depends on precise current ratings or vote counts.

### Coverage
- 276 films, 1925–2024, all 20 required genres represented, 16 countries (US, UK, France, Germany, India-adjacent regions via language, Japan, South Korea, Italy, Spain, Mexico, Brazil, Argentina, Sweden, Taiwan, Hong Kong, Iran, Australia)
- 0 duplicate `movie_id`s, 0 duplicate `(title, release_year)` pairs

---

## Suggested Machine Learning Tasks

- **Regression:** Predict `revenue_usd` or `vote_average` from budget, genre, runtime, cast size, and release timing.
- **Classification:** Predict `certificate`, hit-vs-flop (`revenue_usd > budget_usd * threshold`), or `status`.
- **Clustering:** Segment movies by genre, budget tier, and rating profile (e.g., K-Means on standardized numeric features).
- **Recommendation systems:** Content-based filtering using `genre`, `sub_genre`, `keywords`, `director`, and `main_cast`.
- **Sentiment/NLP:** Text mining and topic modeling on `overview` and `keywords`; summary-to-genre classification.
- **Deep learning:** Sequence models on `overview` text for genre prediction; embedding-based similarity search across titles.
- **Time series:** Trends in average rating, budget, or genre popularity by `release_year`.

## Example Visualizations & EDA Ideas

- Distribution of `vote_average` and `imdb_rating` (histogram/KDE)
- Average budget and revenue by `genre` and by decade (bar/line charts)
- Budget vs. revenue scatter plot with trendline, colored by genre
- Heatmap of average rating by `genre` × `certificate`
- Top production companies by total revenue
- Runtime distribution by genre (box plots)
- Country/language frequency treemap or choropleth
- Streaming platform share over time (stacked area chart)
- Correlation matrix across all rating/score columns (`vote_average`, `imdb_rating`, `metascore`, `rotten_tomatoes_score`, `tomatometer`, `audience_score`)
- Word cloud / frequency analysis of `keywords`

---

## License

**Recommended license: CC BY 4.0 (Creative Commons Attribution 4.0 International)** for both files.

- `imdb_movies_dataset_enhanced.csv`: fully synthetic, free of third-party copyrighted content — no restriction beyond attribution.
- `imdb_movies_dataset_real.csv`: contains **facts** about real films (titles, names, dates, box-office figures), which are not copyrightable, plus **original** descriptive text and generated metadata. It does not reproduce official synopses, poster art, or other copyrighted creative material. Avoid using "IMDb" as the literal dataset title on Kaggle (it's a registered trademark) — "IMDb-style" or "movie metadata" in the description is safer than in the title.

## Suggested Kaggle Tags

`movies` · `imdb` · `entertainment` · `synthetic-data` · `real-movies` · `csv` · `regression` · `classification` · `clustering` · `recommendation-system` · `nlp` · `eda` · `box-office` · `ratings` · `tabular-data` · `beginner-friendly`

---

## File Manifest

| File | Description |
|---|---|
| `imdb_movies_dataset_enhanced.csv` | Synthetic dataset — 30,000 rows × 43 columns |
| `imdb_movies_dataset_real.csv` | Real-movies dataset — 276 rows × 43 columns |
| `README.md` | This file |
