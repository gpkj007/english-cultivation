-- English Cultivation - Initial Schema
-- Run: psql -U dev -d english_cultivation -f migrations/001_init.sql

BEGIN;

-- ========== 账号与角色 ==========
CREATE TABLE accounts (
    id BIGSERIAL PRIMARY KEY,
    phone VARCHAR(20) NOT NULL UNIQUE,
    password_hash VARCHAR(128) NOT NULL,
    role SMALLINT NOT NULL DEFAULT 0,  -- 0=student 1=parent 2=teacher
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);
CREATE INDEX idx_accounts_phone ON accounts(phone) WHERE deleted_at IS NULL;

CREATE TABLE characters (
    id BIGSERIAL PRIMARY KEY,
    account_id BIGINT NOT NULL REFERENCES accounts(id),
    name VARCHAR(50) NOT NULL,
    avatar_url VARCHAR(256),
    school VARCHAR(100),
    grade SMALLINT,
    textbook_ver VARCHAR(20),
    realm_id INT NOT NULL DEFAULT 1,
    sub_stage SMALLINT NOT NULL DEFAULT 1,
    current_exp INT NOT NULL DEFAULT 0,
    total_exp INT NOT NULL DEFAULT 0,
    breakthrough_count INT NOT NULL DEFAULT 0,
    consecutive_days INT NOT NULL DEFAULT 0,
    max_consecutive_days INT NOT NULL DEFAULT 0,
    total_practice_days INT NOT NULL DEFAULT 0,
    spirit_root_id INT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);
CREATE INDEX idx_characters_account ON characters(account_id) WHERE deleted_at IS NULL;

-- ========== 境界 ==========
CREATE TABLE realms (
    id SERIAL PRIMARY KEY,
    name VARCHAR(20) NOT NULL,
    level SMALLINT NOT NULL UNIQUE,
    min_vocab INT NOT NULL DEFAULT 0,
    max_vocab INT NOT NULL DEFAULT 0,
    min_exp INT NOT NULL DEFAULT 0,
    max_exp INT NOT NULL DEFAULT 0,
    target_grade SMALLINT,
    description VARCHAR(255),
    ui_theme VARCHAR(50)
);

CREATE TABLE realm_sub_stages (
    id SERIAL PRIMARY KEY,
    realm_id INT NOT NULL REFERENCES realms(id),
    sub_stage SMALLINT NOT NULL,
    stage_name VARCHAR(30),
    min_vocab INT NOT NULL DEFAULT 0,
    max_vocab INT NOT NULL DEFAULT 0,
    breakthrough_exp INT NOT NULL DEFAULT 0,
    UNIQUE(realm_id, sub_stage)
);

-- ========== 词汇 ==========
CREATE TABLE vocabulary (
    id BIGSERIAL PRIMARY KEY,
    word VARCHAR(100) NOT NULL,
    pos VARCHAR(20),
    phonetic VARCHAR(100),
    definition_cn VARCHAR(255),
    definition_en VARCHAR(255),
    example_sentence TEXT,
    example_translation TEXT,
    audio_url VARCHAR(256),
    image_url VARCHAR(256),
    difficulty SMALLINT DEFAULT 1,
    realm_id INT REFERENCES realms(id),
    frequency INT DEFAULT 0,
    textbook_tags VARCHAR(100),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_vocabulary_word ON vocabulary(word);
CREATE INDEX idx_vocabulary_realm ON vocabulary(realm_id);

CREATE TABLE character_vocabulary (
    id BIGSERIAL PRIMARY KEY,
    character_id BIGINT NOT NULL REFERENCES characters(id),
    vocab_id BIGINT NOT NULL REFERENCES vocabulary(id),
    status SMALLINT NOT NULL DEFAULT 0,
    proficiency SMALLINT NOT NULL DEFAULT 0,
    learned_count INT NOT NULL DEFAULT 0,
    correct_count INT NOT NULL DEFAULT 0,
    wrong_count INT NOT NULL DEFAULT 0,
    last_review_at TIMESTAMPTZ,
    next_review_at TIMESTAMPTZ,
    first_learned_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(character_id, vocab_id)
);
CREATE INDEX idx_char_vocab_status ON character_vocabulary(character_id, status);

-- ========== 精力系统 ==========
CREATE TABLE character_energy (
    id BIGSERIAL PRIMARY KEY,
    character_id BIGINT NOT NULL UNIQUE REFERENCES characters(id),
    current_energy INT NOT NULL DEFAULT 100,
    max_energy INT NOT NULL DEFAULT 100,
    fatigue_level SMALLINT NOT NULL DEFAULT 0,
    last_depleted_at TIMESTAMPTZ,
    total_practice_today INT NOT NULL DEFAULT 0,
    today_reset_at DATE NOT NULL DEFAULT CURRENT_DATE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE energy_config (
    id SERIAL PRIMARY KEY,
    key VARCHAR(50) NOT NULL UNIQUE,
    value VARCHAR(100) NOT NULL,
    description VARCHAR(255)
);

-- ========== 灵根 ==========
CREATE TABLE spirit_roots (
    id SERIAL PRIMARY KEY,
    name VARCHAR(20) NOT NULL,
    element VARCHAR(10),
    focus_type VARCHAR(20),
    bonus_rate NUMERIC(3,2) DEFAULT 1.0,
    description VARCHAR(255),
    icon_url VARCHAR(256)
);

CREATE TABLE character_spirit_roots (
    id BIGSERIAL PRIMARY KEY,
    character_id BIGINT NOT NULL UNIQUE REFERENCES characters(id),
    primary_root_id INT NOT NULL REFERENCES spirit_roots(id),
    secondary_root_id INT REFERENCES spirit_roots(id),
    is_rare BOOLEAN DEFAULT FALSE,
    talent_scores JSONB,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ========== 修炼 ==========
CREATE TABLE daily_practice (
    id BIGSERIAL PRIMARY KEY,
    character_id BIGINT NOT NULL REFERENCES characters(id),
    practice_date DATE NOT NULL,
    total_exp_gained INT NOT NULL DEFAULT 0,
    base_exp_gained INT NOT NULL DEFAULT 0,
    avg_energy_multiplier NUMERIC(3,2) DEFAULT 1.0,
    new_words_learned INT DEFAULT 0,
    words_reviewed INT DEFAULT 0,
    listening_done BOOLEAN DEFAULT FALSE,
    reading_done BOOLEAN DEFAULT FALSE,
    grammar_done BOOLEAN DEFAULT FALSE,
    speaking_done BOOLEAN DEFAULT FALSE,
    writing_done BOOLEAN DEFAULT FALSE,
    practice_duration INT DEFAULT 0,
    session_count INT DEFAULT 0,
    is_completed BOOLEAN DEFAULT FALSE,
    UNIQUE(character_id, practice_date)
);

CREATE TABLE practice_sessions (
    id BIGSERIAL PRIMARY KEY,
    character_id BIGINT NOT NULL REFERENCES characters(id),
    practice_type SMALLINT NOT NULL,
    start_energy INT NOT NULL,
    end_energy INT NOT NULL,
    energy_multiplier NUMERIC(3,2) DEFAULT 1.0,
    base_score INT DEFAULT 0,
    final_score INT DEFAULT 0,
    duration INT DEFAULT 0,
    question_count INT DEFAULT 0,
    correct_count INT DEFAULT 0,
    is_interrupted BOOLEAN DEFAULT FALSE,
    practiced_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_sessions_char ON practice_sessions(character_id, practiced_at);

-- ========== 突破 ==========
CREATE TABLE breakthrough_tests (
    id BIGSERIAL PRIMARY KEY,
    character_id BIGINT NOT NULL REFERENCES characters(id),
    realm_id INT NOT NULL REFERENCES realms(id),
    sub_stage SMALLINT,
    test_type SMALLINT NOT NULL,
    score INT DEFAULT 0,
    total_score INT DEFAULT 0,
    passed BOOLEAN DEFAULT FALSE,
    attempt_count INT DEFAULT 0,
    started_at TIMESTAMPTZ,
    finished_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ========== 经济 ==========
CREATE TABLE character_currency (
    id BIGSERIAL PRIMARY KEY,
    character_id BIGINT NOT NULL UNIQUE REFERENCES characters(id),
    ling_shi INT NOT NULL DEFAULT 0,
    total_earned INT NOT NULL DEFAULT 0,
    total_spent INT NOT NULL DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE items (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    type SMALLINT NOT NULL,
    effect_type VARCHAR(30),
    effect_value INT DEFAULT 0,
    duration_min INT DEFAULT 0,
    price INT DEFAULT 0,
    rarity SMALLINT DEFAULT 1,
    icon_url VARCHAR(256)
);

CREATE TABLE character_items (
    id BIGSERIAL PRIMARY KEY,
    character_id BIGINT NOT NULL REFERENCES characters(id),
    item_id INT NOT NULL REFERENCES items(id),
    quantity INT NOT NULL DEFAULT 1,
    acquired_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMPTZ
);

-- ========== 种子数据 ==========
INSERT INTO realms (name, level, min_vocab, max_vocab, min_exp, max_exp, target_grade, description, ui_theme)
VALUES
    ('凡人', 0, 0, 0, 0, 0, NULL, '尚未踏上修炼之路', 'mortal'),
    ('练气期', 1, 0, 900, 0, 10000, 3, '入门修炼，筑基之始', 'lianqi'),
    ('筑基期', 2, 900, 1300, 10000, 30000, 7, '夯实根基，初窥门径', 'zhuji'),
    ('结丹期', 3, 1300, 1700, 30000, 60000, 8, '凝气成丹，功力大涨', 'jiedan'),
    ('元婴期', 4, 1700, 2100, 60000, 100000, 9, '元婴化形，脱胎换骨', 'yuanying'),
    ('化神期', 5, 2100, 2800, 100000, 150000, 10, '神识化形，超凡入圣', 'huashen'),
    ('炼虚期', 6, 2800, 3500, 150000, 210000, 11, '炼虚合道，虚空凝实', 'lianxu'),
    ('合体期', 7, 3500, 4200, 210000, 280000, 12, '天人合一，飞升在即', 'heti');

INSERT INTO energy_config (key, value, description) VALUES
    ('max_energy', '100', '精力上限'),
    ('max_continuous_practice', '1800', '单次最长修炼（秒）'),
    ('energy_per_question', '2', '每道题消耗精力'),
    ('energy_per_minute', '3', '每分钟消耗精力'),
    ('energy_recover_interval', '600', '恢复间隔（秒）'),
    ('energy_recover_amount', '1', '每次恢复量'),
    ('low_energy_threshold', '30', '低精力阈值'),
    ('exhausted_threshold', '5', '力竭阈值');

INSERT INTO spirit_roots (name, element, focus_type, bonus_rate, description) VALUES
    ('金灵根', '金', 'grammar', 1.2, '语法天赋异禀'),
    ('木灵根', '木', 'vocab', 1.2, '词汇记忆超群'),
    ('水灵根', '水', 'listening', 1.2, '听力敏锐过人'),
    ('火灵根', '火', 'speaking', 1.2, '口语表达出众'),
    ('土灵根', '土', 'reading', 1.2, '阅读理解深厚');

COMMIT;
