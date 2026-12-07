-- ============================================================================
-- ETAPA 3: ANÁLISE DE CORRELAÇÃO DE PEARSON (META 09)
-- ============================================================================

SELECT
    ROUND(CORR(in_spotify_playlists, streams), 4) AS corr_spotify_playlists_streams,
    ROUND(CORR(in_apple_playlists, streams), 4) AS corr_apple_playlists_streams,
    ROUND(CORR(in_deezer_playlists, streams), 4) AS corr_deezer_playlists_streams,
    ROUND(CORR(in_shazam_charts, streams), 4) AS corr_shazam_charts_streams,
    ROUND(CORR(in_spotify_playlists, in_apple_playlists), 4) AS corr_playlists_spotify_apple
FROM `analise-spotify-513020.spotify.vw_spotify_unificada`;