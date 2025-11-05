DROP TABLE IF EXISTS spotify;
CREATE TABLE spotify (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(50),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel VARCHAR(255),
    views FLOAT,
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    stream BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);
SELECT COUNT(*) FROM spotify




--Q.1 Retrieve the names of all tracks that have more than 1 billion streams.
SELECT * FROM spotify
WHERE stream>1000000000;


--Q.2 List all albums along with their respective artists.
SELECT DISTINCT album, artist 
FROM spotify



--Q.3 Get the total number of comments for tracks where licensed = TRUE.
SELECT SUM(comments) FROM spotify
WHERE licensed = 'true'



--Q.4 Find all tracks that belong to the album type single.
SELECT DISTINCT album_type FROM spotify;

SELECT track FROM spotify
WHERE album_type = 'single'



--Q.5 Count the total number of tracks by each artist.
SELECT artist, COUNT(track)
FROM spotify as total_tracks
GROUP BY artist;


--Q.6 Calculate the average danceability of tracks in each album.
SELECT album, AVG(danceability) FROM spotify
GROUP BY album
ORDER BY 2 DESC;



--Q.7 Find the top 5 tracks with the highest energy values.
SELECT track, artist, MAX(energy)
FROM spotify
GROUP BY track, artist
ORDER BY 3 DESC
LIMIT 5;



--Q.8 List all tracks along with their views and likes where official_video = TRUE.
SELECT track, SUM(views), SUM(likes)
FROM spotify
WHERE official_video= 'true'
GROUP BY 1
ORDER BY 1;



--Q.9 For each album, calculate the total views of all associated tracks.
SELECT album,track, SUM(views)
FROM spotify
GROUP BY 1, 2
ORDER BY 2 DESC;



--.10 Retrieve the track names that have been streamed on Spotify more than YouTube.

SELECT track,  most_played_on
FROM spotify
WHERE most_played_on = 'Spotify'

-- Find the top 3 most-viewed tracks for each artist using window functions.
SELECT artist, track, views, rn
FROM (SELECT track, artist, views,
      Row_NUMBER() OVER(PARTITION BY artist ORDER BY views DESC) AS rn FROM spotify
)ranked
WHERE rn<= 3
ORDER BY artist, views DESC;

-- Write a query to find tracks where the liveness score is above the average.
SELECT track, liveness
FROM spotify
WHERE liveness>(SELECT  AVG(liveness) as avg_liveness FROM spotify);


--Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.
WITH energy_values AS(SELECT album, track,
                              MAX(energy) as highest_energy,
							  MIN(energy) as lowest_energy FROM spotify
							  GROUP BY album, track
)							  
SELECT album, track,
       (highest_energy-lowest_energy) AS energy_diff
FROM energy_values
ORDER BY 3 DESC;


--Find tracks where the energy-to-liveness ratio is greater than 1.2.
WITH cte AS (SELECT track, energy/NULLIF(liveness, 0) AS ratio FROM spotify)
SELECT track, ratio FROM cte
WHERE ratio>(1.2);


--Calculate the cumulative sum of likes for tracks ordered by the number of views, using window functions.
SELECT track, views,likes, SUM(likes) OVER(ORDER BY views  ) AS cumm_likes 
FROM spotify
ORDER BY views;
