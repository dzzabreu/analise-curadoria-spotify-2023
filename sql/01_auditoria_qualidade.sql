-- ============================================================================
-- ETAPA 1: AUDITORIA DE QUALIDADE DOS DADOS (METAS 02, 03 E 05)
-- ============================================================================

-- 1. Censo de nulos ocultos (falhas de conversão com SAFE_CAST)
SELECT
    COUNT(*) AS total_linhas,
    COUNTIF(in_spotify_playlists IS NOT NULL AND SAFE_CAST(in_spotify_playlists AS INT64) IS NULL) AS nulos_ocultos_playlists
FROM `analise-spotify-513020.spotify.track_in_spotify_ativa_BR`;

SELECT
    COUNT(*) AS total_linhas,
    COUNTIF(track_id IS NOT NULL AND SAFE_CAST(track_id AS INT64) IS NULL) AS nulos_ocultos_track_id
FROM `analise-spotify-513020.spotify.track_in_competition_ativa_BR`;

-- 2. Auditoria de duplicatas por ID e por obra musical (música + artista)
SELECT
    track_id,
    COUNT(*) AS total_ocorrencias
FROM `analise-spotify-513020.spotify.track_in_spotify_ativa_BR`
GROUP BY track_id
HAVING COUNT(*) > 1;

SELECT
    LOWER(TRIM(track_name)) AS musica,
    LOWER(TRIM(artists_name)) AS artista,
    COUNT(*) AS total_ocorrencias
FROM `analise-spotify-513020.spotify.track_in_spotify_ativa_BR`
GROUP BY musica, artista
HAVING COUNT(*) > 1;

-- 3. Varredura de limites e médias (MIN, AVG, MAX)
SELECT
    MIN(streams) AS min_streams,
    ROUND(AVG(streams), 0) AS avg_streams,
    MAX(streams) AS max_streams,
    MIN(SAFE_CAST(in_spotify_playlists AS INT64)) AS min_playlists_spotify,
    ROUND(AVG(SAFE_CAST(in_spotify_playlists AS INT64)), 0) AS avg_playlists_spotify,
    MAX(SAFE_CAST(in_spotify_playlists AS INT64)) AS max_playlists_spotify
FROM `analise-spotify-513020.spotify.track_in_spotify_ativa_BR`;