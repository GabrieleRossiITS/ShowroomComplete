CREATE TABLE
    carts (
        id SERIAL PRIMARY KEY,
        created_at TIMESTAMP NOT NULL DEFAULT NOW (),
        updated_at TIMESTAMP NOT NULL DEFAULT NOW ()
    );

CREATE TABLE
    users (
        id SERIAL PRIMARY KEY,
        first_name VARCHAR(100) NOT NULL,
        last_name VARCHAR(100) NOT NULL,
        email VARCHAR(255) NOT NULL UNIQUE,
        password_hash VARCHAR(255) NOT NULL,
        is_admin BOOLEAN NOT NULL DEFAULT FALSE,
        cart_id INTEGER UNIQUE REFERENCES carts (id) ON DELETE SET NULL,
        created_at TIMESTAMP NOT NULL DEFAULT NOW (),
        updated_at TIMESTAMP NOT NULL DEFAULT NOW ()
    );

CREATE TABLE
    exhibitions (
        id SERIAL PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        location VARCHAR(255) NOT NULL,
        maps_url VARCHAR(500),
        status VARCHAR(20) NOT NULL CHECK (status IN ('ongoing', 'past', 'upcoming')),
        start_date DATE NOT NULL,
        end_date DATE NOT NULL,
        image_url VARCHAR(255)
    );

CREATE TABLE
    exhibition_translations (
        id SERIAL PRIMARY KEY,
        exhibition_id INTEGER NOT NULL REFERENCES exhibitions (id) ON DELETE CASCADE,
        language_code VARCHAR(2) NOT NULL,
        title VARCHAR(255) NOT NULL,
        description TEXT,
        UNIQUE (exhibition_id, language_code)
    );

CREATE TABLE
    exhibition_time_slots (
        id SERIAL PRIMARY KEY,
        exhibition_id INTEGER NOT NULL REFERENCES exhibitions (id) ON DELETE CASCADE,
        days_of_week INTEGER[] NOT NULL,
        start_time TIME NOT NULL,
        end_time TIME NOT NULL,
        max_capacity INTEGER NOT NULL DEFAULT 50
    );

CREATE TABLE
    artworks (
        id SERIAL PRIMARY KEY,
        archive_id VARCHAR(50) UNIQUE,
        name VARCHAR(255) NOT NULL,
        year INTEGER,
        dimensions VARCHAR(100),
        image_url VARCHAR(255)
    );

CREATE TABLE
    artwork_translations (
        id SERIAL PRIMARY KEY,
        artwork_id INTEGER NOT NULL REFERENCES artworks (id) ON DELETE CASCADE,
        language_code VARCHAR(2) NOT NULL,
        title VARCHAR(255) NOT NULL,
        description TEXT,
        historical_period VARCHAR(100),
        support VARCHAR(100),
        camera VARCHAR(100),
        UNIQUE (artwork_id, language_code)
    );

CREATE TABLE
    artwork_exhibitions (
        artwork_id INTEGER NOT NULL REFERENCES artworks (id) ON DELETE CASCADE,
        exhibition_id INTEGER NOT NULL REFERENCES exhibitions (id) ON DELETE CASCADE,
        PRIMARY KEY (artwork_id, exhibition_id)
    );

CREATE TABLE
    ticket_tiers (
        id SERIAL PRIMARY KEY,
        type VARCHAR(50) NOT NULL,
        description TEXT,
        price DECIMAL(10, 2) NOT NULL
    );

CREATE TABLE
    ticket_tier_translations (
        id SERIAL PRIMARY KEY,
        ticket_tier_id INTEGER NOT NULL REFERENCES ticket_tiers (id) ON DELETE CASCADE,
        language_code VARCHAR(2) NOT NULL,
        name VARCHAR(100) NOT NULL,
        description TEXT,
        UNIQUE (ticket_tier_id, language_code)
    );

CREATE TABLE
    tickets (
        id SERIAL PRIMARY KEY,
        exhibition_id INTEGER NOT NULL REFERENCES exhibitions (id) ON DELETE RESTRICT,
        tier_id INTEGER NOT NULL REFERENCES ticket_tiers (id) ON DELETE RESTRICT,
        user_id INTEGER NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
        visit_date DATE NOT NULL,
        time_slot_id INTEGER NOT NULL REFERENCES exhibition_time_slots (id) ON DELETE RESTRICT,
        purchased_at TIMESTAMP NOT NULL DEFAULT NOW ()
    );

CREATE TABLE
    categories (
        id SERIAL PRIMARY KEY,
        slug VARCHAR(100) NOT NULL UNIQUE,
        name VARCHAR(255) NOT NULL,
        description TEXT
    );

CREATE TABLE
    souvenirs (
        id SERIAL PRIMARY KEY,
        archive_id VARCHAR(50) UNIQUE,
        category_id INTEGER NOT NULL REFERENCES categories (id) ON DELETE RESTRICT,
        price DECIMAL(10, 2) NOT NULL,
        in_stock BOOLEAN NOT NULL DEFAULT TRUE,
        quantity_available INTEGER NOT NULL DEFAULT 0,
        image_url VARCHAR(500),
        specifications JSONB
    );

CREATE TABLE
    souvenirs_translations (
        id SERIAL PRIMARY KEY,
        souvenir_id INTEGER NOT NULL REFERENCES souvenirs (id) ON DELETE CASCADE,
        language_code VARCHAR(2) NOT NULL,
        name VARCHAR(255) NOT NULL,
        short_description VARCHAR(500),
        full_description TEXT,
        specifications JSONB,
        UNIQUE (souvenir_id, language_code)
    );

CREATE TABLE
    cart_items (
        id SERIAL PRIMARY KEY,
        cart_id INTEGER NOT NULL REFERENCES carts (id) ON DELETE CASCADE,
        souvenir_id INTEGER NOT NULL REFERENCES souvenirs (id) ON DELETE CASCADE,
        quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
        UNIQUE (cart_id, souvenir_id)
    );

CREATE TABLE
    orders (
        id SERIAL PRIMARY KEY,
        user_id INTEGER NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
        status VARCHAR(30) NOT NULL DEFAULT 'pending' CHECK (
            status IN (
                'pending',
                'paid',
                'shipped',
                'delivered',
                'cancelled'
            )
        ),
        total_amount DECIMAL(10, 2) NOT NULL,
        created_at TIMESTAMP NOT NULL DEFAULT NOW ()
    );

CREATE TABLE
    order_items (
        id SERIAL PRIMARY KEY,
        order_id INTEGER NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
        souvenir_id INTEGER NOT NULL REFERENCES souvenirs (id) ON DELETE RESTRICT,
        quantity INTEGER NOT NULL,
        unit_price DECIMAL(10, 2) NOT NULL
    );

INSERT INTO carts DEFAULT VALUES RETURNING id;
INSERT INTO carts DEFAULT VALUES RETURNING id;
INSERT INTO carts DEFAULT VALUES RETURNING id;
INSERT INTO carts DEFAULT VALUES RETURNING id;
INSERT INTO carts DEFAULT VALUES RETURNING id;

INSERT INTO users (first_name, last_name, email, password_hash, is_admin, cart_id) VALUES
('Gabriele', 'Rossi',     'gabrielerossi@mail.it',    'password', FALSE, 1),
('Navpreet', 'Singh',     'navpreetsingh@mail.it',    'password', FALSE, 2),
('Lorenzo',  'Veneruzzo', 'lorenzoveneruzzo@mail.it', 'password', FALSE, 3),
('Ruben',    'Ranghiuc',  'rubenranghiuc@mail.it',    'password', FALSE, 4),
('Admin',    'Admin',     'admin@mail.it',             'admin', TRUE, 5);

INSERT INTO exhibitions (name, location, maps_url, status, start_date, end_date, image_url) VALUES
('Robert Doisneau',    'Galleria Harry Bertoia, Pordenone', 'https://maps.app.goo.gl/oJsGPYMUEjJfkkDj6', 'ongoing', '2025-11-22', '2026-04-06', '/media/Robert_Doisneau/preview.png'),
('Olivia Arthur',      'Galleria Harry Bertoia, Pordenone', 'https://maps.app.goo.gl/oJsGPYMUEjJfkkDj6', 'ongoing', '2025-11-22', '2026-04-26', '/media/Olivia_Arthur/preview.png'),
('Stefanie Moshammer', 'Galleria Harry Bertoia, Pordenone', 'https://maps.app.goo.gl/oJsGPYMUEjJfkkDj6', 'ongoing', '2026-02-14', '2026-04-26', '/media/Stefanie_Moshammer/preview.png'),
('Seiichi Furuya',     'Galleria Harry Bertoia, Pordenone', 'https://maps.app.goo.gl/oJsGPYMUEjJfkkDj6', 'past',    '2025-11-22', '2026-02-08', '/media/Seiichi_Furuya/preview.png');

INSERT INTO exhibition_translations (exhibition_id, language_code, title, description) VALUES
(1, 'en', 'Robert Doisneau – The Poetry of the Street',
 'A retrospective dedicated to Robert Doisneau, one of the most celebrated French photographers of the 20th century. Spanning over five decades of work, the exhibition brings together iconic images of Parisian life, capturing everyday moments with warmth, irony and humanity. From the lovers frozen in a kiss to the children playing in the streets, Doisneau''s gaze transformed the ordinary into poetry.'),
(1, 'it', 'Robert Doisneau – La Poesia della Strada',
 'Una retrospettiva dedicata a Robert Doisneau, uno dei fotografi francesi più celebri del XX secolo. Attraverso oltre cinque decenni di lavoro, la mostra raccoglie immagini iconiche della vita parigina, catturando momenti quotidiani con calore, ironia e umanità. Dagli amanti immortalati in un bacio ai bambini che giocano per strada, lo sguardo di Doisneau ha trasformato l''ordinario in poesia.'),
(2, 'en', 'Olivia Arthur – Between Worlds',
 'Olivia Arthur is a British photographer and Magnum member whose work explores the lives of women living between cultures. This exhibition brings together images from her projects in the Persian Gulf, India and Europe, revealing the tensions and freedoms found at the intersection of tradition and modernity.'),
(2, 'it', 'Olivia Arthur – Tra Due Mondi',
 'Olivia Arthur è una fotografa britannica e membro di Magnum Photos il cui lavoro esplora le vite delle donne che vivono tra culture diverse. Questa mostra raccoglie immagini dei suoi progetti nel Golfo Persico, in India e in Europa, rivelando le tensioni e le libertà che si incontrano al crocevia tra tradizione e modernità.'),
(3, 'en', 'Stefanie Moshammer – Lucky You',
 'Austrian photographer Stefanie Moshammer turns her lens on outsiders, dreamers and those living on the margins of society. Her intimate and colourful images oscillate between documentary and fiction, building a universe of characters who drift through neon-lit nights and sun-bleached afternoons.'),
(3, 'it', 'Stefanie Moshammer – Lucky You',
 'La fotografa austriaca Stefanie Moshammer punta il suo obiettivo sugli emarginati, i sognatori e coloro che vivono ai margini della società. Le sue immagini intime e colorate oscillano tra documentario e finzione, costruendo un universo di personaggi che si muovono tra notti al neon e pomeriggi sbiaditi dal sole.'),
(4, 'en', 'Seiichi Furuya – Mémoires',
 'A deeply personal retrospective by Japanese photographer Seiichi Furuya, chronicling fifteen years of photographs of his wife Christine Gössler. Shot across divided Europe from 1978 to 1985, the series is an intimate portrait of a woman, a marriage, and a continent on the brink of transformation.'),
(4, 'it', 'Seiichi Furuya – Mémoires',
 'Una retrospettiva profondamente personale del fotografo giapponese Seiichi Furuya, che documenta quindici anni di fotografie della moglie Christine Gössler. Scattata attraverso un''Europa divisa dal 1978 al 1985, la serie è un ritratto intimo di una donna, di un matrimonio e di un continente sull''orlo della trasformazione.');

INSERT INTO exhibition_time_slots (exhibition_id, days_of_week, start_time, end_time, max_capacity) VALUES
(1, ARRAY[3,4,5], '15:00', '19:00', 50),
(1, ARRAY[6,7],   '10:00', '13:00', 50),
(1, ARRAY[6,7],   '15:00', '19:00', 50),
(2, ARRAY[3,4,5], '15:00', '19:00', 50),
(2, ARRAY[6,7],   '10:00', '13:00', 50),
(2, ARRAY[6,7],   '15:00', '19:00', 50),
(3, ARRAY[3,4,5], '15:00', '19:00', 50),
(3, ARRAY[6,7],   '10:00', '13:00', 50),
(3, ARRAY[6,7],   '15:00', '19:00', 50),
(4, ARRAY[3,4,5], '15:00', '19:00', 50),
(4, ARRAY[6,7],   '10:00', '13:00', 50),
(4, ARRAY[6,7],   '15:00', '19:00', 50);

INSERT INTO artworks (archive_id, name, year, dimensions, image_url) VALUES
('RD001', 'The Kiss by the Hotel de Ville',               1950, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD001.jpg'),
('RD002', 'The Sidelong Glance',                          1948, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD002.jpg'),
('RD003', 'The Last Waltz of Bastille Day',               1949, '40 × 50 cm', '/media/Robert_Doisneau/artworks/RD003.jpg'),
('RD004', 'Picasso and His Bread Rolls',                  1952, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD004.jpg'),
('RD005', 'The Poor Children',                            1945, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD005.jpg'),
('RD006', 'The Eiffel Tower Painter',                     1953, '40 × 50 cm', '/media/Robert_Doisneau/artworks/RD006.jpg'),
('RD007', 'The Boules Players of Villeneuve-Saint-Georges',1953,'40 × 50 cm', '/media/Robert_Doisneau/artworks/RD007.jpg'),
('RD008', 'Lovers at the Petit Palais',                   1955, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD008.jpg'),
('RD009', 'Children Playing in the Fountain',             1956, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD009.jpg'),
('RD010', 'The Jazz Cellar',                              1957, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD010.jpg'),
('RD011', 'At the Cafe Chez Fraysse, Rue de Seine',       1958, '40 × 50 cm', '/media/Robert_Doisneau/artworks/RD011.jpg'),
('RD012', 'Renault Factory Workers',                      1945, '40 × 50 cm', '/media/Robert_Doisneau/artworks/RD012.jpg'),
('RD013', 'Ballet on the Rooftops',                       1950, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD013.jpg'),
('RD014', 'The Dog and the Boy',                          1953, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD014.jpg'),
('RD015', 'Sunday Morning in Arcueil',                    1945, '40 × 50 cm', '/media/Robert_Doisneau/artworks/RD015.jpg'),
('RD016', 'The Skaters at the Palais de Chaillot',        1953, '40 × 50 cm', '/media/Robert_Doisneau/artworks/RD016.jpg'),
('RD017', 'Young Lovers in a Bistro',                     1953, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD017.jpg'),
('RD018', 'The Bread Seller',                             1952, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD018.jpg'),
('RD019', 'Children and the Puddle',                      1954, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD019.jpg'),
('RD020', 'The Concierge of the Rue du Dragon',           1945, '30 × 40 cm', '/media/Robert_Doisneau/artworks/RD020.jpg');

INSERT INTO artwork_translations (artwork_id, language_code, title, description, historical_period, support, camera) VALUES
(1,'en','The Kiss by the Hotel de Ville',
 'Perhaps the most reproduced photograph of the 20th century, this image captures a couple kissing on a busy Parisian street. The couple were actually acting models posed at Doisneau''s request, yet the scene blends seamlessly into the real street life around them.',
 'Post-war Paris, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(1,'it','Il Bacio all''Hotel de Ville',
 'Forse la fotografia più riprodotta del XX secolo, questa immagine ritrae una coppia che si bacia in una trafficata strada parigina. La coppia era in realtà composta da modelli in posa su richiesta di Doisneau, eppure la scena si fonde perfettamente con la vita reale della strada.',
 'Parigi del dopoguerra, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(2,'en','The Sidelong Glance',
 'A man and woman pause in front of an art gallery window. While the woman studies a nude painting on display, the man sneaks a furtive glance in the opposite direction. A masterpiece of timing and comic observation.',
 'Post-war Paris, late 1940s','Gelatin silver print','Rolleiflex 2.8'),
(2,'it','Lo Sguardo Obliquo',
 'Un uomo e una donna si fermano davanti alla vetrina di una galleria d''arte. Mentre la donna osserva un dipinto di nudo in mostra, l''uomo lancia uno sguardo furtivo nella direzione opposta. Un capolavoro di tempismo e osservazione comica.',
 'Parigi del dopoguerra, fine anni ''40','Stampa ai sali d''argento','Rolleiflex 2.8'),
(3,'en','The Last Waltz of Bastille Day',
 'Taken during the Bastille Day celebrations of 1949, the photograph shows couples dancing outdoors in a working-class neighbourhood of Paris, evoking the joy and freedom of post-war France.',
 'Post-war Paris, 1940s','Gelatin silver print','Rolleiflex 2.8'),
(3,'it','L''Ultimo Valzer del 14 Luglio',
 'Scattata durante i festeggiamenti del 14 luglio 1949, la fotografia mostra coppie che ballano all''aperto in un quartiere operaio di Parigi, evocando la gioia e la libertà della Francia del dopoguerra.',
 'Parigi del dopoguerra, anni ''40','Stampa ai sali d''argento','Rolleiflex 2.8'),
(4,'en','Picasso and His Bread Rolls',
 'Shot at Picasso''s studio in Vallauris during a birthday lunch, this playful portrait shows the artist holding two bread rolls as makeshift fingers in front of his face — a rare glimpse of humour in the life of a great master.',
 'Post-war France, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(4,'it','Picasso e i Suoi Panini',
 'Scattata nello studio di Picasso a Vallauris durante un pranzo di compleanno, questo ritratto giocoso mostra l''artista con due panini usati come dita finte davanti al viso — un raro scorcio di umorismo nella vita di un grande maestro.',
 'Francia del dopoguerra, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(5,'en','The Poor Children',
 'A group of children in a working-class Paris suburb, their faces alight with curiosity and laughter despite their tattered clothes. One of Doisneau''s most tender images, reflecting his lifelong commitment to documenting ordinary lives.',
 'Post-war Paris, 1940s','Gelatin silver print','Rolleiflex 2.8'),
(5,'it','I Bambini Poveri',
 'Un gruppo di bambini in un sobborgo operaio di Parigi, i visi illuminati dalla curiosità e dal riso nonostante gli abiti logori. Una delle immagini più tenere di Doisneau, che riflette il suo impegno costante nel documentare la vita della gente comune.',
 'Parigi del dopoguerra, anni ''40','Stampa ai sali d''argento','Rolleiflex 2.8'),
(6,'en','The Eiffel Tower Painter',
 'A painter at work on the iron latticework of the Eiffel Tower, suspended high above the Paris rooftops. The image speaks to the hidden labour behind the city''s most celebrated monument.',
 'Paris, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(6,'it','Il Pittore della Torre Eiffel',
 'Un pittore al lavoro sulla struttura in ferro della Torre Eiffel, sospeso in alto sopra i tetti di Parigi. L''immagine racconta il lavoro nascosto che si cela dietro il monumento più celebre della città.',
 'Parigi, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(7,'en','The Boules Players of Villeneuve-Saint-Georges',
 'Elderly men absorbed in a game of boules on a dusty square in the Paris suburb of Villeneuve-Saint-Georges. A quiet study in concentration and French ritual.',
 'Suburban Paris, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(7,'it','I Giocatori di Bocce di Villeneuve-Saint-Georges',
 'Anziani assorti in una partita a bocce su una piazza polverosa nel sobborgo parigino di Villeneuve-Saint-Georges. Un silenzioso studio sulla concentrazione e il rituale francese.',
 'Periferia di Parigi, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(8,'en','Lovers at the Petit Palais',
 'A young couple embraces on the steps of the Petit Palais in Paris, oblivious to the museum visitors around them — a distillation of Doisneau''s romantic vision of Paris as a city made for love.',
 'Paris, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(8,'it','Gli Innamorati al Petit Palais',
 'Una giovane coppia si abbraccia sui gradini del Petit Palais a Parigi, ignara dei visitatori intorno — la sintesi della visione romantica di Doisneau di Parigi come una città fatta per l''amore.',
 'Parigi, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(9,'en','Children Playing in the Fountain',
 'Children splash joyfully in a public fountain on a hot summer''s day. Doisneau''s natural rapport with children allowed him to capture this unguarded moment of pure delight.',
 'Paris, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(9,'it','Bambini che Giocano nella Fontana',
 'I bambini giocano gioiosamente in una fontana pubblica durante una calda giornata estiva. Il rapporto naturale di Doisneau con i bambini gli ha permesso di catturare questo momento spontaneo di pura gioia.',
 'Parigi, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(10,'en','The Jazz Cellar',
 'Musicians and jazz enthusiasts crowd into a low-ceilinged cellar club in Saint-Germain-des-Prés. A regular on the Paris jazz scene, Doisneau captured its smoky, intimate atmosphere with great affection.',
 'Paris, Saint-Germain-des-Prés, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(10,'it','La Cantina Jazz',
 'Musicisti e appassionati di jazz si affollano in un locale sotterraneo dai soffitti bassi a Saint-Germain-des-Prés. Frequentatore abituale della scena jazz parigina, Doisneau ne ha catturato l''atmosfera fumosa e intima con grande affetto.',
 'Parigi, Saint-Germain-des-Prés, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(11,'en','At the Cafe Chez Fraysse, Rue de Seine',
 'A young woman and an older man sit at a zinc bar on the Rue de Seine, their expressions hinting at a story the viewer can only imagine. One of Doisneau''s most narratively rich street photographs.',
 'Paris, late 1950s','Gelatin silver print','Rolleiflex 2.8'),
(11,'it','Al Caffè Chez Fraysse, Rue de Seine',
 'Una giovane donna e un uomo più anziano siedono a un bancone di zinco in Rue de Seine, le loro espressioni suggerendo una storia che lo spettatore può solo immaginare. Una delle fotografie di strada più ricche di narrativa di Doisneau.',
 'Parigi, fine anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(12,'en','Renault Factory Workers',
 'Workers filing out of the Renault factory at Billancourt at the end of a shift. Taken during Doisneau''s years as a house photographer for Renault, the image documents the industrial working-class world that shaped his early career.',
 'Suburban Paris, post-war 1940s','Gelatin silver print','Rolleiflex 2.8'),
(12,'it','Operai della Renault',
 'Operai che escono dalla fabbrica Renault di Billancourt alla fine di un turno. Scattata durante gli anni di Doisneau come fotografo interno alla Renault, l''immagine documenta il mondo operaio industriale che ha plasmato la sua carriera iniziale.',
 'Periferia di Parigi, dopoguerra anni ''40','Stampa ai sali d''argento','Rolleiflex 2.8'),
(13,'en','Ballet on the Rooftops',
 'Ballet dancers rehearse on a Paris rooftop, the city''s chimney pots stretching away behind them — a surreal and beautiful collision of high culture and urban geography.',
 'Paris, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(13,'it','Balletto sui Tetti',
 'Danzatori di balletto provano su un tetto parigino, con i comignoli della città che si allontanano sullo sfondo — una collisione surreale e bellissima tra alta cultura e geografia urbana.',
 'Parigi, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(14,'en','The Dog and the Boy',
 'A small boy reaches up to pat a large dog in a Parisian street, the scale between them making the image both comic and tender. A perfect example of Doisneau''s gift for accidental poetry.',
 'Paris, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(14,'it','Il Cane e il Ragazzo',
 'Un bambino piccolo allunga la mano per accarezzare un grande cane in una strada parigina, la differenza di proporzioni tra i due rendendo l''immagine al tempo stesso comica e tenera. Un esempio perfetto del talento di Doisneau per la poesia accidentale.',
 'Parigi, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(15,'en','Sunday Morning in Arcueil',
 'Empty streets and long shadows on a Sunday morning in the southern Paris suburb of Arcueil, where Doisneau grew up. A meditative, personal image steeped in the quiet of a working-class neighbourhood before it wakes.',
 'Suburban Paris, 1940s','Gelatin silver print','Rolleiflex 2.8'),
(15,'it','Domenica Mattina ad Arcueil',
 'Strade vuote e lunghe ombre in una domenica mattina nel sobborgo meridionale di Parigi di Arcueil, dove Doisneau è cresciuto. Un''immagine meditativa e personale impregnata del silenzio di un quartiere operaio prima che si svegli.',
 'Periferia di Parigi, anni ''40','Stampa ai sali d''argento','Rolleiflex 2.8'),
(16,'en','The Skaters at the Palais de Chaillot',
 'Ice skaters glide across a frozen pool in front of the Palais de Chaillot with the Eiffel Tower visible in the background — a vision of Paris as a living postcard, rendered with characteristic human warmth.',
 'Paris, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(16,'it','I Pattinatori al Palais de Chaillot',
 'I pattinatori scivolano su uno specchio d''acqua ghiacciato davanti al Palais de Chaillot con la Torre Eiffel visibile sullo sfondo — una visione di Parigi come cartolina vivente, resa con il caratteristico calore umano di Doisneau.',
 'Parigi, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(17,'en','Young Lovers in a Bistro',
 'A young couple lost in each other''s company at a small zinc-topped table in a Paris bistro — encapsulating Doisneau''s belief that love was the most compelling subject available to a street photographer.',
 'Paris, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(17,'it','Giovani Innamorati in un Bistrot',
 'Una giovane coppia persa nella compagnia dell''altro a un tavolino con piano di zinco in un bistrot parigino — la sintesi della convinzione di Doisneau che l''amore fosse il soggetto più avvincente per un fotografo di strada.',
 'Parigi, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(18,'en','The Bread Seller',
 'A woman balances a large basket of baguettes on her head as she walks through a morning market. A vivid document of daily life and the food rituals of mid-century France.',
 'Paris, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(18,'it','La Venditrice di Pane',
 'Una donna porta in equilibrio un grande cesto di baguette sulla testa mentre attraversa un mercato mattutino. Un documento vivido della vita quotidiana e dei rituali alimentari della Francia di metà secolo.',
 'Parigi, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(19,'en','Children and the Puddle',
 'A group of children dance around a large puddle in a cobblestone courtyard, their reflections shimmering in the water — an image of uncomplicated joy that became one of Doisneau''s most beloved works.',
 'Paris, 1950s','Gelatin silver print','Rolleiflex 2.8'),
(19,'it','Bambini e la Pozzanghera',
 'Un gruppo di bambini balla attorno a una grande pozzanghera in un cortile acciottolato, i loro riflessi che scintillano nell''acqua — un''immagine di gioia senza riserve che è diventata una delle opere più amate di Doisneau.',
 'Parigi, anni ''50','Stampa ai sali d''argento','Rolleiflex 2.8'),
(20,'en','The Concierge of the Rue du Dragon',
 'A stern-faced concierge peers through the half-open door of an apartment building on the Rue du Dragon — a masterclass in character photography that captures the social fabric of Paris''s residential streets.',
 'Paris, 1940s','Gelatin silver print','Rolleiflex 2.8'),
(20,'it','La Portinaia di Rue du Dragon',
 'Una portinaia dall''espressione severa sbircia attraverso la porta semiaperta di un palazzo in Rue du Dragon — un capolavoro di fotografia di carattere che cattura il tessuto sociale delle strade residenziali di Parigi.',
 'Parigi, anni ''40','Stampa ai sali d''argento','Rolleiflex 2.8');

INSERT INTO artwork_exhibitions (artwork_id, exhibition_id) VALUES
(1,1),(2,1),(3,1),(4,1),(5,1),(6,1),(7,1),(8,1),(9,1),(10,1),
(11,1),(12,1),(13,1),(14,1),(15,1),(16,1),(17,1),(18,1),(19,1),(20,1);

INSERT INTO ticket_tiers (type, description, price) VALUES
('full',    'Full-price admission for all adults.',                                          12.00),
('reduced', 'Reduced admission for groups of 10+, disabled visitors and their companions.',   9.00),
('student', 'Student admission — valid student ID required.',                                 5.00),
('free',    'Free admission for children under 10 and seniors over 65.',                      0.00);

INSERT INTO ticket_tier_translations (ticket_tier_id, language_code, name, description) VALUES
(1,'en','Full Price',  'Full-price admission for all adults.'),
(1,'it','Intero',      'Ingresso a prezzo intero per tutti gli adulti.'),
(2,'en','Reduced',     'Reduced admission for groups of 10 or more, disabled visitors and their companions.'),
(2,'it','Ridotto',     'Ingresso ridotto per gruppi di 10 o più persone, visitatori con disabilità e accompagnatori.'),
(3,'en','Student',     'Student admission — valid student ID required at the entrance.'),
(3,'it','Studenti',    'Ingresso per studenti — tesserino universitario valido richiesto all''ingresso.'),
(4,'en','Free',        'Free admission for children under 10 and seniors over 65.'),
(4,'it','Gratuito',    'Ingresso gratuito per bambini sotto i 10 anni e anziani over 65.');

INSERT INTO tickets (exhibition_id, tier_id, user_id, visit_date, time_slot_id, purchased_at) VALUES
(1, 1, 1, '2026-03-14', 2,  '2026-03-05 10:15:00'),
(1, 3, 2, '2026-03-20', 1,  '2026-03-10 14:22:00'),
(2, 2, 3, '2026-03-22', 5,  '2026-03-12 09:07:00'),
(1, 1, 4, '2026-03-15', 3,  '2026-03-08 18:33:00'),
(2, 1, 1, '2026-03-18', 4,  '2026-03-05 10:17:00'),
(3, 3, 2, '2026-03-21', 8,  '2026-03-11 20:55:00'),
(4, 2, 3, '2026-01-15', 10, '2026-01-10 11:40:00'),
(4, 1, 4, '2026-01-18', 11, '2026-01-12 16:20:00');

INSERT INTO categories (slug, name, description) VALUES
('prints',      'Fine Art Prints',    'High-quality photographic prints from the exhibition, available in various sizes.'),
('books',       'Books & Catalogues', 'Exhibition catalogues, monographs and photo books dedicated to the featured photographers.'),
('postcards',   'Postcards',          'A selection of postcards reproducing iconic images from the exhibition.'),
('apparel',     'Apparel',            'Clothing items featuring artwork and branding from the exhibition.'),
('accessories', 'Accessories',        'A range of accessories and everyday items featuring exhibition imagery.');

INSERT INTO souvenirs (archive_id, category_id, price, in_stock, quantity_available, image_url, specifications) VALUES
('RD-P001', 1, 29.90, TRUE,  40, '/media/Robert_Doisneau/souvenirs/RD-P001.jpg',
 '{"size":"30x40 cm","paper":"Hahnemuhle Photo Rag 308g","finish":"matte","framed":false}'),
('RD-P002', 1, 29.90, TRUE,  35, '/media/Robert_Doisneau/souvenirs/RD-P002.jpg',
 '{"size":"30x40 cm","paper":"Hahnemuhle Photo Rag 308g","finish":"matte","framed":false}'),
('RD-P003', 1, 59.90, TRUE,  15, '/media/Robert_Doisneau/souvenirs/RD-P003.jpg',
 '{"size":"50x70 cm","paper":"Hahnemuhle Photo Rag 308g","finish":"matte","framed":false}'),
('RD-B001', 2, 35.00, TRUE,  25, '/media/Robert_Doisneau/souvenirs/RD-B001.jpg',
 '{"pages":224,"dimensions":"24x28 cm","languages":["it","en"],"publisher":"Silvana Editoriale","cover":"hardcover"}'),
('RD-B002', 2, 45.00, TRUE,  20, '/media/Robert_Doisneau/souvenirs/RD-B002.jpg',
 '{"pages":320,"dimensions":"28x32 cm","languages":["en","fr"],"publisher":"Thames & Hudson","cover":"hardcover"}'),
('RD-B003', 2, 55.00, FALSE,  0, '/media/Robert_Doisneau/souvenirs/RD-B003.jpg',
 '{"pages":400,"dimensions":"30x34 cm","languages":["it","en","fr"],"publisher":"Contrasto","cover":"hardcover"}'),
('RD-C001', 3,  9.90, TRUE, 100, '/media/Robert_Doisneau/souvenirs/RD-C001.jpg',
 '{"quantity":10,"size":"10.5x14.8 cm","finish":"glossy"}'),
('RD-C002', 3,  1.50, TRUE, 200, '/media/Robert_Doisneau/souvenirs/RD-C002.jpg',
 '{"quantity":1,"size":"10.5x14.8 cm","finish":"glossy","image":"The Kiss by the Hotel de Ville"}'),
('RD-C003', 3,  1.50, TRUE, 150, '/media/Robert_Doisneau/souvenirs/RD-C003.jpg',
 '{"quantity":1,"size":"10.5x14.8 cm","finish":"glossy","image":"The Sidelong Glance"}'),
('RD-A001', 4, 25.00, TRUE,  50, '/media/Robert_Doisneau/souvenirs/RD-A001.jpg',
 '{"type":"t-shirt","material":"100% organic cotton","sizes":["XS","S","M","L","XL","XXL"],"colour":"white"}'),
('RD-A002', 4, 15.00, TRUE,  60, '/media/Robert_Doisneau/souvenirs/RD-A002.jpg',
 '{"type":"tote bag","material":"100% cotton canvas","dimensions":"38x42 cm","colour":"natural"}'),
('RD-X001', 5, 12.00, TRUE,  80, '/media/Robert_Doisneau/souvenirs/RD-X001.jpg',
 '{"type":"mug","material":"ceramic","volume_ml":330,"dishwasher_safe":true,"microwave_safe":true}'),
('RD-X002', 5,  8.00, TRUE, 120, '/media/Robert_Doisneau/souvenirs/RD-X002.jpg',
 '{"type":"magnet set","quantity":5,"size_each":"5x7 cm","material":"flexible magnet"}'),
('RD-X003', 5, 10.00, TRUE,  70, '/media/Robert_Doisneau/souvenirs/RD-X003.jpg',
 '{"type":"notebook","pages":192,"dimensions":"14x21 cm","cover":"softcover","ruling":"lined"}');

INSERT INTO souvenirs_translations (souvenir_id, language_code, name, short_description, full_description, specifications) VALUES
(1,'en','Fine Art Print – "The Kiss by the Hotel de Ville" (30×40 cm)',
 'Museum-quality fine art print of Doisneau''s most iconic photograph.',
 'A high-quality fine art print of Robert Doisneau''s legendary photograph "The Kiss by the Hotel de Ville" (1950), printed on Hahnemühle Photo Rag 308g matte paper using archival pigment inks for colour stability exceeding 100 years. Supplied unframed.',
 '{"dimensione":"30x40 cm","carta":"Hahnemuhle Photo Rag 308g","finitura":"opaca","cornice":false}'),
(1,'it','Stampa Fine Art – "Il Bacio all''Hotel de Ville" (30×40 cm)',
 'Stampa fine art di qualità museale della fotografia più iconica di Doisneau.',
 'Una stampa fine art di alta qualità della leggendaria fotografia di Robert Doisneau "Il Bacio all''Hotel de Ville" (1950), stampata su carta opaca Hahnemühle Photo Rag 308g con inchiostri pigmentati di archivio per una stabilità del colore superiore ai 100 anni. Fornita senza cornice.',
 '{"dimensione":"30x40 cm","carta":"Hahnemuhle Photo Rag 308g","finitura":"opaca","cornice":false}'),
(2,'en','Fine Art Print – "The Sidelong Glance" (30×40 cm)',
 'Museum-quality fine art print of Doisneau''s most playful street photograph.',
 'A high-quality fine art print of Robert Doisneau''s celebrated photograph "The Sidelong Glance" (1948), printed on Hahnemühle Photo Rag 308g matte paper with archival pigment inks. Supplied unframed.',
 '{"size":"30x40 cm","paper":"Hahnemuhle Photo Rag 308g","finish":"matte","framed":false}'),
(2,'it','Stampa Fine Art – "Lo Sguardo Obliquo" (30×40 cm)',
 'Stampa fine art di qualità museale della fotografia di strada più celebre di Doisneau.',
 'Una stampa fine art di alta qualità della celebre fotografia di Robert Doisneau "Lo Sguardo Obliquo" (1948), stampata su carta opaca Hahnemühle Photo Rag 308g con inchiostri pigmentati di archivio. Fornita senza cornice.',
 '{"dimensione":"30x40 cm","carta":"Hahnemuhle Photo Rag 308g","finitura":"opaca","cornice":false}'),
(3,'en','Large Format Fine Art Print – "The Kiss by the Hotel de Ville" (50×70 cm)',
 'Large format museum-quality fine art print — ideal as a statement piece.',
 'A large format fine art print of Robert Doisneau''s legendary photograph "The Kiss by the Hotel de Ville" (1950), printed on Hahnemühle Photo Rag 308g matte paper with archival pigment inks. Supplied unframed.',
 '{"size":"50x70 cm","paper":"Hahnemuhle Photo Rag 308g","finish":"matte","framed":false}'),
(3,'it','Stampa Fine Art Grande Formato – "Il Bacio all''Hotel de Ville" (50×70 cm)',
 'Stampa fine art grande formato di qualità museale — ideale come pezzo d''impatto.',
 'Una stampa fine art grande formato della leggendaria fotografia di Robert Doisneau "Il Bacio all''Hotel de Ville" (1950), stampata su carta opaca Hahnemühle Photo Rag 308g con inchiostri pigmentati di archivio. Fornita senza cornice.',
 '{"dimensione":"50x70 cm","carta":"Hahnemuhle Photo Rag 308g","finitura":"opaca","cornice":false}'),
(4,'en','Robert Doisneau: A Life in Pictures – Exhibition Catalogue',
 'The official bilingual catalogue of the retrospective, with 150 full-colour works and critical essays.',
 'The official catalogue of the Robert Doisneau retrospective at the Galleria Harry Bertoia. Features 150 full-colour reproductions accompanied by critical essays by leading photography scholars. Bilingual edition (Italian/English). Published by Silvana Editoriale. 224 pages, 24×28 cm, hardcover.',
 '{"pagine":224,"dimensioni":"24x28 cm","lingue":["it","en"],"editore":"Silvana Editoriale","copertina":"rigida"}'),
(4,'it','Robert Doisneau: Una Vita in Fotografie – Catalogo della Mostra',
 'Il catalogo ufficiale bilingue della retrospettiva, con 150 opere a colori e saggi critici.',
 'Il catalogo ufficiale della retrospettiva di Robert Doisneau alla Galleria Harry Bertoia. Presenta 150 riproduzioni a colori accompagnate da saggi critici dei principali studiosi di fotografia. Edizione bilingue (italiano/inglese). Pubblicato da Silvana Editoriale. 224 pagine, 24×28 cm, copertina rigida.',
 '{"pagine":224,"dimensioni":"24x28 cm","lingue":["it","en"],"editore":"Silvana Editoriale","copertina":"rigida"}'),
(5,'en','Doisneau: Paris – Thames & Hudson Monograph',
 'The definitive monograph on Doisneau''s Paris photographs, published by Thames & Hudson.',
 'The essential monograph on Robert Doisneau''s work in Paris, featuring over 300 photographs spanning five decades with an introductory essay by Brigitte Ollier. English/French bilingual edition. Published by Thames & Hudson. 320 pages, 28×32 cm, hardcover.',
 '{"pages":320,"dimensions":"28x32 cm","languages":["en","fr"],"publisher":"Thames & Hudson","cover":"hardcover"}'),
(5,'it','Doisneau: Parigi – Monografia Thames & Hudson',
 'La monografia definitiva sulle fotografie parigine di Doisneau, pubblicata da Thames & Hudson.',
 'La monografia essenziale sul lavoro di Robert Doisneau a Parigi, con oltre 300 fotografie che abbracciano cinque decenni e un saggio introduttivo di Brigitte Ollier. Edizione bilingue inglese/francese. Pubblicata da Thames & Hudson. 320 pagine, 28×32 cm, copertina rigida.',
 '{"pagine":320,"dimensioni":"28x32 cm","lingue":["en","fr"],"editore":"Thames & Hudson","copertina":"rigida"}'),
(6,'en','Doisneau: The Retrospective – Contrasto',
 'The most comprehensive monograph ever published on Doisneau''s complete works. Currently out of stock.',
 'The most comprehensive retrospective monograph ever published on Robert Doisneau''s complete body of work. Over 400 photographs spanning five decades, from early industrial work for Renault to his celebrated street photography. Trilingual edition (Italian/English/French). Published by Contrasto. 400 pages, 30×34 cm, hardcover. Currently out of stock.',
 '{"pages":400,"dimensions":"30x34 cm","languages":["it","en","fr"],"publisher":"Contrasto","cover":"hardcover"}'),
(6,'it','Doisneau: La Retrospettiva – Contrasto',
 'La monografia retrospettiva più completa mai pubblicata sull''opera di Doisneau. Attualmente esaurita.',
 'La monografia retrospettiva più completa mai pubblicata sull''intera opera di Robert Doisneau. Oltre 400 fotografie che abbracciano cinque decenni, dal primo lavoro industriale per la Renault alla celebre fotografia di strada. Edizione trilingue (italiano/inglese/francese). Pubblicata da Contrasto. 400 pagine, 30×34 cm, copertina rigida. Attualmente esaurita.',
 '{"pagine":400,"dimensioni":"30x34 cm","lingue":["it","en","fr"],"editore":"Contrasto","copertina":"rigida"}'),
(7,'en','Postcard Set – Paris by Doisneau (10 cards)',
 'A set of 10 glossy postcards reproducing iconic Doisneau photographs.',
 'A set of 10 glossy postcards, each reproducing a different iconic photograph by Robert Doisneau. Each card measures 10.5×14.8 cm (A6). Packaged in a branded envelope. Ideal as a gift or keepsake.',
 '{"quantity":10,"size":"10.5x14.8 cm","finish":"glossy"}'),
(7,'it','Set di Cartoline – Parigi di Doisneau (10 cartoline)',
 'Un set di 10 cartoline patinate che riproducono iconiche fotografie di Doisneau.',
 'Un set di 10 cartoline patinate, ognuna con una diversa fotografia iconica di Robert Doisneau. Ogni cartolina misura 10,5×14,8 cm (A6). Confezionate in una busta brandizzata. Ideale come regalo o ricordo.',
 '{"quantita":10,"dimensione":"10.5x14.8 cm","finitura":"lucida"}'),
(8,'en','Postcard – "The Kiss by the Hotel de Ville"',
 'Single glossy postcard of Doisneau''s most celebrated photograph.',
 'A single glossy postcard reproducing Robert Doisneau''s most celebrated photograph, "The Kiss by the Hotel de Ville" (1950). Measures 10.5×14.8 cm (A6). Suitable for sending or display.',
 '{"quantity":1,"size":"10.5x14.8 cm","finish":"glossy"}'),
(8,'it','Cartolina – "Il Bacio all''Hotel de Ville"',
 'Cartolina patinata singola della fotografia più celebre di Doisneau.',
 'Una cartolina patinata singola che riproduce la fotografia più celebre di Robert Doisneau, "Il Bacio all''Hotel de Ville" (1950). Misura 10,5×14,8 cm (A6). Adatta per l''invio o per l''esposizione.',
 '{"quantita":1,"dimensione":"10.5x14.8 cm","finitura":"lucida"}'),
(9,'en','Postcard – "The Sidelong Glance"',
 'Single glossy postcard of one of Doisneau''s most beloved street photographs.',
 'A single glossy postcard reproducing Robert Doisneau''s much-loved street photograph "The Sidelong Glance" (1948). Measures 10.5×14.8 cm (A6). Suitable for sending or display.',
 '{"quantity":1,"size":"10.5x14.8 cm","finish":"glossy"}'),
(9,'it','Cartolina – "Lo Sguardo Obliquo"',
 'Cartolina patinata singola di una delle fotografie di strada più amate di Doisneau.',
 'Una cartolina patinata singola che riproduce la famosa fotografia di strada di Robert Doisneau "Lo Sguardo Obliquo" (1948). Misura 10,5×14,8 cm (A6). Adatta per l''invio o per l''esposizione.',
 '{"quantita":1,"dimensione":"10.5x14.8 cm","finitura":"lucida"}'),
(10,'en','T-Shirt – "The Kiss" (White)',
 'High-quality organic cotton t-shirt featuring "The Kiss by the Hotel de Ville".',
 'A high-quality t-shirt in 100% organic cotton featuring a print of Robert Doisneau''s iconic photograph "The Kiss by the Hotel de Ville". White. Available sizes: XS–XXL. Machine washable at 30°C.',
 '{"type":"t-shirt","material":"100% organic cotton","sizes":["XS","S","M","L","XL","XXL"],"colour":"white"}'),
(10,'it','T-Shirt – "Il Bacio" (Bianca)',
 'T-shirt in cotone biologico di alta qualità con "Il Bacio all''Hotel de Ville".',
 'Una t-shirt di alta qualità in 100% cotone biologico con stampa della fotografia iconica di Robert Doisneau "Il Bacio all''Hotel de Ville". Colore: bianco. Taglie disponibili: XS–XXL. Lavabile in lavatrice a 30°C.',
 '{"tipo":"t-shirt","materiale":"100% cotone biologico","taglie":["XS","S","M","L","XL","XXL"],"colore":"bianco"}'),
(11,'en','Tote Bag – "The Kiss"',
 'Sturdy cotton canvas tote bag featuring "The Kiss by the Hotel de Ville".',
 'A sturdy, spacious tote bag in 100% natural cotton canvas featuring a print of Robert Doisneau''s iconic photograph "The Kiss by the Hotel de Ville". Dimensions: 38×42 cm, handles 70 cm. Machine washable at 30°C.',
 '{"type":"tote bag","material":"100% cotton canvas","dimensions":"38x42 cm","handle_length":"70 cm"}'),
(11,'it','Borsa Tote – "Il Bacio"',
 'Robusta borsa tote in tela di cotone con "Il Bacio all''Hotel de Ville".',
 'Una borsa tote robusta e spaziosa in 100% tela di cotone naturale con stampa della fotografia iconica di Robert Doisneau "Il Bacio all''Hotel de Ville". Dimensioni: 38×42 cm, manici 70 cm. Lavabile in lavatrice a 30°C.',
 '{"tipo":"borsa tote","materiale":"100% tela di cotone","dimensioni":"38x42 cm","lunghezza_manici":"70 cm"}'),
(12,'en','Ceramic Mug – "The Kiss"',
 'A 330ml ceramic mug featuring Robert Doisneau''s most iconic photograph.',
 'A high-quality ceramic mug (330ml) featuring a reproduction of Robert Doisneau''s iconic photograph "The Kiss by the Hotel de Ville". Dishwasher safe and microwave safe.',
 '{"type":"mug","material":"ceramic","volume_ml":330,"dishwasher_safe":true,"microwave_safe":true}'),
(12,'it','Tazza in Ceramica – "Il Bacio"',
 'Una tazza in ceramica da 330ml con la fotografia più iconica di Robert Doisneau.',
 'Una tazza in ceramica di alta qualità (330ml) con una riproduzione della fotografia iconica di Robert Doisneau "Il Bacio all''Hotel de Ville". Adatta a lavastoviglie e microonde.',
 '{"tipo":"tazza","materiale":"ceramica","volume_ml":330,"lavastoviglie":true,"microonde":true}'),
(13,'en','Magnet Set – Paris by Doisneau (5 magnets)',
 'A set of 5 flexible magnets reproducing iconic Doisneau photographs.',
 'A set of 5 flexible magnets, each reproducing a different iconic photograph by Robert Doisneau. Each magnet measures 5×7 cm. Ideal for decorating refrigerators, whiteboards and other metal surfaces.',
 '{"type":"magnet set","quantity":5,"size_each":"5x7 cm","material":"flexible magnet"}'),
(13,'it','Set di Magneti – Parigi di Doisneau (5 magneti)',
 'Un set di 5 magneti flessibili che riproducono iconiche fotografie di Doisneau.',
 'Un set di 5 magneti flessibili, ognuno con una diversa fotografia iconica di Robert Doisneau. Ogni magnete misura 5×7 cm. Ideali per decorare frigoriferi, lavagne e altre superfici metalliche.',
 '{"tipo":"set magneti","quantita":5,"dimensione_singolo":"5x7 cm","materiale":"magnete flessibile"}'),
(14,'en','Softcover Notebook – "The Kiss"',
 'A 192-page lined softcover notebook featuring "The Kiss by the Hotel de Ville" on the cover.',
 'A softcover lined notebook (192 pages, A5 / 14×21 cm) with a reproduction of Robert Doisneau''s iconic photograph "The Kiss by the Hotel de Ville" on the cover. Ideal for notes, sketches and journalling.',
 '{"type":"notebook","pages":192,"dimensions":"14x21 cm","cover":"softcover","ruling":"lined"}'),
(14,'it','Taccuino con Copertina Morbida – "Il Bacio"',
 'Un taccuino a righe da 192 pagine con "Il Bacio all''Hotel de Ville" in copertina.',
 'Un taccuino a righe con copertina morbida (192 pagine, A5 / 14×21 cm) con una riproduzione della fotografia iconica di Robert Doisneau "Il Bacio all''Hotel de Ville" in copertina. Ideale per appunti, schizzi e diari personali.',
 '{"tipo":"taccuino","pagine":192,"dimensioni":"14x21 cm","copertina":"morbida","carta":"a righe"}');

INSERT INTO cart_items (cart_id, souvenir_id, quantity) VALUES
(1,  1, 1),
(1,  7, 1),
(2, 12, 1),
(2, 10, 1),
(3,  4, 1),
(3,  8, 2),
(4,  3, 1),
(4, 11, 1);

INSERT INTO orders (user_id, status, total_amount, created_at) VALUES
(1, 'delivered', 39.80, '2026-01-10 14:23:00'),  
(2, 'shipped',   37.00, '2026-02-05 10:11:00'),  
(3, 'paid',      44.90, '2026-03-01 16:45:00'),  
(4, 'pending',   74.90, '2026-03-20 09:30:00'),  
(1, 'cancelled', 29.90, '2026-02-14 11:00:00');  

INSERT INTO order_items (order_id, souvenir_id, quantity, unit_price) VALUES
(1,  1, 1, 29.90),
(1,  7, 1,  9.90),
(2, 12, 1, 12.00),
(2, 10, 1, 25.00),
(3,  4, 1, 35.00),
(3,  7, 1,  9.90),
(4,  3, 1, 59.90),
(4, 11, 1, 15.00),
(5,  2, 1, 29.90);