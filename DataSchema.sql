CREATE TABLE player (
    player_id INTEGER GENERATED ALWAYS AS IDENTITY,
    player_name VARCHAR(50) NOT NULL,
    CONSTRAINT player_pk PRIMARY KEY (player_id),
    CONSTRAINT player_name_chk CHECK
    (player_name ~ '^[A-Za-zА-Яа-яІіЇїЄєҐґ'' -]{2,50}$')
);

CREATE TABLE card_set (
    card_set_id INTEGER GENERATED ALWAYS AS IDENTITY,
    set_name VARCHAR(50) NOT NULL,
    theme VARCHAR(100) NOT NULL,
    CONSTRAINT card_set_pk PRIMARY KEY (card_set_id),
    CONSTRAINT card_set_name_uq UNIQUE (set_name),
    CONSTRAINT card_set_name_chk CHECK (char_length(set_name) BETWEEN 3 AND 50),
    CONSTRAINT card_set_theme_chk CHECK (char_length(theme) BETWEEN 3 AND 100)
);

CREATE TABLE card (
    card_id INTEGER GENERATED ALWAYS AS IDENTITY,
    card_set_id INTEGER NOT NULL,
    spanish_text VARCHAR(100) NOT NULL,
    CONSTRAINT card_pk PRIMARY KEY (card_id),
    CONSTRAINT card_set_fk FOREIGN KEY (card_set_id)
    REFERENCES card_set (card_set_id) ON DELETE CASCADE,
    CONSTRAINT card_text_uq UNIQUE (card_set_id, spanish_text),
    CONSTRAINT card_text_chk CHECK
    (spanish_text ~ '^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ¿?¡! ]{1,100}$')
);

CREATE TABLE ar_marker (
    marker_id INTEGER GENERATED ALWAYS AS IDENTITY,
    card_id INTEGER NOT NULL,
    image_file VARCHAR(255) NOT NULL,
    CONSTRAINT ar_marker_pk PRIMARY KEY (marker_id),
    CONSTRAINT ar_marker_card_fk FOREIGN KEY (card_id)
    REFERENCES card (card_id) ON DELETE CASCADE,
    CONSTRAINT ar_marker_card_uq UNIQUE (card_id),
    CONSTRAINT ar_marker_file_uq UNIQUE (image_file),
    CONSTRAINT ar_marker_file_chk CHECK (image_file ~* '^[A-Za-z0-9_/-]+\.png$')
);

CREATE TABLE ar_content (
    content_id INTEGER GENERATED ALWAYS AS IDENTITY,
    card_id INTEGER NOT NULL,
    CONSTRAINT ar_content_pk PRIMARY KEY (content_id),
    CONSTRAINT ar_content_card_fk FOREIGN KEY (card_id)
    REFERENCES card (card_id) ON DELETE CASCADE,
    CONSTRAINT ar_content_card_uq UNIQUE (card_id)
);

CREATE TABLE word_image (
    image_id INTEGER GENERATED ALWAYS AS IDENTITY,
    content_id INTEGER NOT NULL,
    image_file VARCHAR(255) NOT NULL,
    CONSTRAINT word_image_pk PRIMARY KEY (image_id),
    CONSTRAINT word_image_content_fk FOREIGN KEY (content_id)
    REFERENCES ar_content (content_id) ON DELETE CASCADE,
    CONSTRAINT word_image_content_uq UNIQUE (content_id),
    CONSTRAINT word_image_file_chk CHECK
    (image_file ~* '^[A-Za-z0-9_/-]+\.png$')
);

CREATE TABLE translation (
    translation_id INTEGER GENERATED ALWAYS AS IDENTITY,
    content_id INTEGER NOT NULL,
    ukrainian_text VARCHAR(200) NOT NULL,
    CONSTRAINT translation_pk PRIMARY KEY (translation_id),
    CONSTRAINT translation_content_fk FOREIGN KEY (content_id)
    REFERENCES ar_content (content_id) ON DELETE CASCADE,
    CONSTRAINT translation_content_uq UNIQUE (content_id),
    CONSTRAINT translation_text_chk CHECK
    (ukrainian_text ~ '^[А-ЩЬЮЯҐЄІЇа-щьюяґєії'' ,-]{1,200}$')
);

CREATE TABLE pronunciation (
    audio_id INTEGER GENERATED ALWAYS AS IDENTITY,
    card_id INTEGER NOT NULL,
    audio_file VARCHAR(255) NOT NULL,
    CONSTRAINT pronunciation_pk PRIMARY KEY (audio_id),
    CONSTRAINT pronunciation_card_fk FOREIGN KEY (card_id)
    REFERENCES card (card_id) ON DELETE CASCADE,
    CONSTRAINT pronunciation_card_uq UNIQUE (card_id),
    CONSTRAINT pronunciation_file_chk CHECK
    (audio_file ~* '^[A-Za-z0-9_/-]+\.mp3$')
);

CREATE TABLE message (
    message_id INTEGER GENERATED ALWAYS AS IDENTITY,
    player_id INTEGER NOT NULL,
    message_text VARCHAR(255) NOT NULL,
    CONSTRAINT message_pk PRIMARY KEY (message_id),
    CONSTRAINT message_player_fk FOREIGN KEY (player_id)
    REFERENCES player (player_id) ON DELETE CASCADE,
    CONSTRAINT message_text_chk CHECK
    (char_length(message_text) BETWEEN 1 AND 255)
);

CREATE TABLE unrecognized_marker_message (
    message_id INTEGER NOT NULL,
    marker_id INTEGER NOT NULL,
    CONSTRAINT umm_pk PRIMARY KEY (message_id),
    CONSTRAINT umm_message_fk FOREIGN KEY (message_id)
    REFERENCES message (message_id) ON DELETE CASCADE,
    CONSTRAINT umm_marker_fk FOREIGN KEY (marker_id)
    REFERENCES ar_marker (marker_id) ON DELETE CASCADE
);

CREATE TABLE missing_audio_message (
    message_id INTEGER NOT NULL,
    card_id INTEGER NOT NULL,
    CONSTRAINT mam_pk PRIMARY KEY (message_id),
    CONSTRAINT mam_message_fk FOREIGN KEY (message_id)
    REFERENCES message (message_id) ON DELETE CASCADE,
    CONSTRAINT mam_card_fk FOREIGN KEY (card_id)
    REFERENCES card (card_id) ON DELETE CASCADE
);

CREATE TABLE player_card_set (
    player_id INTEGER NOT NULL,
    card_set_id INTEGER NOT NULL,
    CONSTRAINT player_card_set_pk PRIMARY KEY (player_id, card_set_id),
    CONSTRAINT pcs_player_fk FOREIGN KEY (player_id)
    REFERENCES player (player_id) ON DELETE CASCADE,
    CONSTRAINT pcs_card_set_fk FOREIGN KEY (card_set_id)
    REFERENCES card_set (card_set_id) ON DELETE CASCADE
);

CREATE TABLE player_card (
    player_id INTEGER NOT NULL,
    card_id INTEGER NOT NULL,
    CONSTRAINT player_card_pk PRIMARY KEY (player_id, card_id),
    CONSTRAINT pc_player_fk FOREIGN KEY (player_id)
    REFERENCES player (player_id) ON DELETE CASCADE,
    CONSTRAINT pc_card_fk FOREIGN KEY (card_id)
    REFERENCES card (card_id) ON DELETE CASCADE
);

CREATE TABLE player_pronunciation (
    player_id INTEGER NOT NULL,
    audio_id INTEGER NOT NULL,
    CONSTRAINT player_pronunciation_pk PRIMARY KEY (player_id, audio_id),
    CONSTRAINT pp_player_fk FOREIGN KEY (player_id)
    REFERENCES player (player_id) ON DELETE CASCADE,
    CONSTRAINT pp_audio_fk FOREIGN KEY (audio_id)
    REFERENCES pronunciation (audio_id) ON DELETE CASCADE
);
