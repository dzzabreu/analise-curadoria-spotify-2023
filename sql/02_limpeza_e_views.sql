-- ============================================================================
-- ETAPA 2: LIMPEZA, PADRONIZAÇÃO E UNIÃO DAS BASES (META 06)
-- ============================================================================

-- 1. View limpa da base principal do Spotify (843 -> 835 registros)
CREATE OR REPLACE VIEW `analise-spotify-513020.spotify.vw_spotify_limpa` AS
WITH deduplicada_id AS (
    -- Remove as 4 cópias exatas por track_id
  SELECT DISTINCT *
    FROM `analise-spotify-513020.spotify.track_in_spotify_ativa_BR`
)
SELECT
    track_id,
    TRIM(track_name) AS track_name,
    TRIM(artists_name) AS artists_name,
    artist_count,

    -- Padroniza gêneros inválidos/grafia e preenche NULL
    CASE
        WHEN main_music_genre IS NULL THEN 'Desconhecido'
        WHEN TRIM(main_music_genre) = 'Disco pop' THEN 'Disco-pop'
        WHEN TRIM(main_music_genre) = 'Main genre' THEN 'Grunge'
        ELSE TRIM(main_music_genre)
    END AS main_music_genre,

    -- Padroniza siglas de países e preenche NULL
    CASE
        WHEN main_country IS NULL THEN 'Desconhecido'
        WHEN TRIM(main_country) = 'MX' THEN 'Mexico'
        WHEN TRIM(main_country) = 'PR' THEN 'Puerto Rico'
        WHEN TRIM(main_country) = 'USA' THEN 'United States'
        ELSE TRIM(main_country)
    END AS main_country,

    released_year,
    released_month,
    released_day,

    -- Converte STRING para INT64 anulando texto corrompido
    SAFE_CAST(in_spotify_playlists AS INT64) AS in_spotify_playlists,
    in_spotify_charts,

    -- Anula streams negativos (-1 -> NULL)
    CASE
        WHEN streams < 0 THEN NULL
        ELSE streams
    END AS streams
FROM deduplicada_id
-- Remove as 4 versões secundárias da mesma obra, mantendo a principal
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY LOWER(TRIM(track_name)), LOWER(TRIM(artists_name))
    ORDER BY streams DESC, SAFE_CAST(in_spotify_playlists AS INT64) DESC
) = 1;

-- 2. View limpa das plataformas concorrentes (953 -> 952 registros)
CREATE OR REPLACE VIEW `analise-spotify-513020.spotify.vw_competition_limpa` AS
SELECT
    SAFE_CAST(track_id AS INT64) AS track_id,
    in_apple_playlists,
    in_apple_charts,
    in_deezer_playlists,
    in_deezer_charts,
    in_shazam_charts
FROM `analise-spotify-513020.spotify.track_in_competition_ativa_BR`
WHERE SAFE_CAST(track_id AS INT64) IS NOT NULL;

-- 3. View final unificada via LEFT JOIN (835 registros íntegros)
CREATE OR REPLACE VIEW `analise-spotify-513020.spotify.vw_spotify_unificada` AS
SELECT
    s.track_id,
    s.track_name,
    s.artists_name,
    s.artist_count,
    s.main_music_genre,
    s.main_country,
    s.released_year,
    s.released_month,
    s.released_day,
    s.in_spotify_playlists,
    s.in_spotify_charts,
    s.streams,
    c.in_apple_playlists,
    c.in_apple_charts,
    c.in_deezer_playlists,
    c.in_deezer_charts,
    c.in_shazam_charts
FROM `analise-spotify-513020.spotify.vw_spotify_limpa` AS s
LEFT JOIN `analise-spotify-513020.spotify.vw_competition_limpa` AS c
    ON s.track_id = c.track_id;

-- 4. Validação de integridade do JOIN
SELECT
    COUNT(*) AS total_linhas_apos_join,
    COUNT(s.track_id) AS total_spotify,
    COUNT(c.track_id) AS total_com_correspondencia_competition,
    COUNT(*) - COUNT(c.track_id) AS total_sem_correspondencia
FROM `analise-spotify-513020.spotify.vw_spotify_limpa` AS s
LEFT JOIN `analise-spotify-513020.spotify.vw_competition_limpa` AS c
    ON s.track_id = c.track_id;