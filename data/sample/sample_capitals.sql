-- Sample data: 11 capital cities of the Arab region (WGS 84, longitude latitude).
-- Coordinates are rounded to about 0.0001 degrees. Re-running this file is safe.

CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE IF NOT EXISTS public.sample_capitals (
    id      integer PRIMARY KEY,
    name    text NOT NULL,
    country text NOT NULL,
    geom    geometry(Point, 4326) NOT NULL
);

TRUNCATE public.sample_capitals;

INSERT INTO public.sample_capitals (id, name, country, geom) VALUES
    (1,  'Cairo',       'Egypt',        ST_SetSRID(ST_MakePoint(31.2357, 30.0444), 4326)),
    (2,  'Riyadh',      'Saudi Arabia', ST_SetSRID(ST_MakePoint(46.6753, 24.7136), 4326)),
    (3,  'Amman',       'Jordan',       ST_SetSRID(ST_MakePoint(35.9239, 31.9539), 4326)),
    (4,  'Baghdad',     'Iraq',         ST_SetSRID(ST_MakePoint(44.3661, 33.3152), 4326)),
    (5,  'Beirut',      'Lebanon',      ST_SetSRID(ST_MakePoint(35.5018, 33.8938), 4326)),
    (6,  'Rabat',       'Morocco',      ST_SetSRID(ST_MakePoint(-6.8498, 34.0209), 4326)),
    (7,  'Tunis',       'Tunisia',      ST_SetSRID(ST_MakePoint(10.1815, 36.8065), 4326)),
    (8,  'Khartoum',    'Sudan',        ST_SetSRID(ST_MakePoint(32.5599, 15.5007), 4326)),
    (9,  'Muscat',      'Oman',         ST_SetSRID(ST_MakePoint(58.3829, 23.5880), 4326)),
    (10, 'Kuwait City', 'Kuwait',       ST_SetSRID(ST_MakePoint(47.9783, 29.3759), 4326)),
    (11, 'Doha',        'Qatar',        ST_SetSRID(ST_MakePoint(51.5310, 25.2854), 4326));

CREATE INDEX IF NOT EXISTS sample_capitals_geom_idx ON public.sample_capitals USING GIST (geom);
ANALYZE public.sample_capitals;
