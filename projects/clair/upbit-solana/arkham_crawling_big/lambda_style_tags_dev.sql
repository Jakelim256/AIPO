-- Lambda Style Custom Tags for Solana (Dev DB)
-- Generated: 2025-11-27T20:41:39.159977
-- Total Tags: 506 (categorytag + nametag)

-- ⚠️ 주의: 중복 방지를 위해 기존 태그 먼저 삭제 필요
-- Solana 주소는 Base58 형식 (44자 길이)

-- Step 1: 기존 lambda provider Solana 태그 삭제
DELETE FROM custom_tags WHERE provider = 'lambda' AND LENGTH(target_id) = 44;

-- Step 2: 새 태그 삽입

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'AQrpuddRvJeVvbBbtQrUdV8YFeh3om9eyBQX2h5ojKh2',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'AQrpuddRvJeVvbBbtQrUdV8YFeh3om9eyBQX2h5ojKh2',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'GpMZbSM2GgvTKHJirzeGfMFoaZ8UR2X7F4v8vHTvxFbL',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'GpMZbSM2GgvTKHJirzeGfMFoaZ8UR2X7F4v8vHTvxFbL',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '7jzdRNd8rutdT38CKGkSeuaBmQDyucFJfbh6WEfwnDss',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '7jzdRNd8rutdT38CKGkSeuaBmQDyucFJfbh6WEfwnDss',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '9B67BXnxvwSb4XxPedmURbuciYHtnX7EmbVMeNGHCB4C',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '9B67BXnxvwSb4XxPedmURbuciYHtnX7EmbVMeNGHCB4C',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '4UcZrPsyYVaY4Rt4ebCPwEyxn1VAhw5nXhF3e3PGCB4v',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '4UcZrPsyYVaY4Rt4ebCPwEyxn1VAhw5nXhF3e3PGCB4v',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '5rJ5PvB5MyxsyV9VSid2esNLJUykRiq9xcGxnMmoDJhh',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '5rJ5PvB5MyxsyV9VSid2esNLJUykRiq9xcGxnMmoDJhh',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'C8Gr6AUuq9hEdSYJzoEpNcdjpojPZwqG5MtQbeouNNwg',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    'C8Gr6AUuq9hEdSYJzoEpNcdjpojPZwqG5MtQbeouNNwg',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '4dmvFGeQH2eqa3ktNHMgm4wZ8vuTukBiK9M7gxW5oR9F',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '4dmvFGeQH2eqa3ktNHMgm4wZ8vuTukBiK9M7gxW5oR9F',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '5zpyutJu9ee6jFymDGoK7F6S5Kczqtc9FomP3ueKuyA9',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '5zpyutJu9ee6jFymDGoK7F6S5Kczqtc9FomP3ueKuyA9',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'D4uJ9ASY1y1qsQ8g4vgv7V514VVsBK5sdAVJkSYqLYPj',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    'D4uJ9ASY1y1qsQ8g4vgv7V514VVsBK5sdAVJkSYqLYPj',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '6oFWm7KPLfxnwMb3z5xwBoXNSPP3JJyirAPqPSiVcnsp',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '6oFWm7KPLfxnwMb3z5xwBoXNSPP3JJyirAPqPSiVcnsp',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '2Qvfdv9ewhwfMzeEGvTceeUQnHHSUS1QMyn7XKvcZkxw',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '2Qvfdv9ewhwfMzeEGvTceeUQnHHSUS1QMyn7XKvcZkxw',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '37XRwFkmrvrh57MuyHJ651qwXikmsUbcH29Uj5USWq1E',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '37XRwFkmrvrh57MuyHJ651qwXikmsUbcH29Uj5USWq1E',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'CDxKWsQbe2HWLzvUZ7hAPvhk7381WjFGYMXYVG8Ahdim',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    'CDxKWsQbe2HWLzvUZ7hAPvhk7381WjFGYMXYVG8Ahdim',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'ES7yhSrYeFo4U1PfJHNRkbfCWxCwPLk2DjrEbmN8bg58',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'ES7yhSrYeFo4U1PfJHNRkbfCWxCwPLk2DjrEbmN8bg58',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '5DaXj8PBS4D4FbYLuRnD7VcbTKLyZrfQiJ2L3B9eMd5m',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '5DaXj8PBS4D4FbYLuRnD7VcbTKLyZrfQiJ2L3B9eMd5m',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'Eio6hAieGTAmKgfvbEfbnXke6o5kfEd74tqHm2Z9SFjf',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    'Eio6hAieGTAmKgfvbEfbnXke6o5kfEd74tqHm2Z9SFjf',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '23n1iw2wJxo2SXF3rpj6kEK4RqErL4ax5AcMofVNFyk5',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '23n1iw2wJxo2SXF3rpj6kEK4RqErL4ax5AcMofVNFyk5',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'AoX3EMzVXCNBdCNvboc7yGM4gsr3wcKd7hGsZ4yXcydU',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Spam',
    'nametag',
    'OTHER',
    'Spam',
    'lambda',
    'AoX3EMzVXCNBdCNvboc7yGM4gsr3wcKd7hGsZ4yXcydU',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'FbonD3DrpzRweh2Z65EVjp5wJvVnFrv89RAvp3XvtWZE',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Phoenix',
    'nametag',
    'DEX',
    'Phoenix',
    'lambda',
    'FbonD3DrpzRweh2Z65EVjp5wJvVnFrv89RAvp3XvtWZE',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '8cjeuVV3KQ9k8RqW1JUyCfey2TDAhuo7f4hPDMeGfxv',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'ZeroFi',
    'nametag',
    'DEX',
    'ZeroFi',
    'lambda',
    '8cjeuVV3KQ9k8RqW1JUyCfey2TDAhuo7f4hPDMeGfxv',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'DB3sUCP2H4icbeKmK6yb6nUxU5ogbcRHtGuq7W2RoRwW',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    'DB3sUCP2H4icbeKmK6yb6nUxU5ogbcRHtGuq7W2RoRwW',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '9MkixYmjT2UbMgnNnPBTYkRjzdmi4zP1jkMdCkR89L67',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'ZeroFi',
    'nametag',
    'DEX',
    'ZeroFi',
    'lambda',
    '9MkixYmjT2UbMgnNnPBTYkRjzdmi4zP1jkMdCkR89L67',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '5vkFwKVxAmZWgQ2b4xYJBdBzjkFvPxSCTdLeEs48BsGf',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Phoenix',
    'nametag',
    'DEX',
    'Phoenix',
    'lambda',
    '5vkFwKVxAmZWgQ2b4xYJBdBzjkFvPxSCTdLeEs48BsGf',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'CRo8DBwrmd97DJfAnvCv96tZPL5Mktf2NZy2ZnhDer1A',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'SolFi (Ellipsis Labs) ',
    'nametag',
    'DEX',
    'SolFi (Ellipsis Labs) ',
    'lambda',
    'CRo8DBwrmd97DJfAnvCv96tZPL5Mktf2NZy2ZnhDer1A',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '65ZHSArs5XxPseKQbB1B4r16vDxMWnCxHMzogDAqiDUc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'SolFi (Ellipsis Labs) ',
    'nametag',
    'DEX',
    'SolFi (Ellipsis Labs) ',
    'lambda',
    '65ZHSArs5XxPseKQbB1B4r16vDxMWnCxHMzogDAqiDUc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '3ScMRoFWtT2AfyXyV9DpwQTGQQmbLAdMv93nHUK1Lgcc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '3ScMRoFWtT2AfyXyV9DpwQTGQQmbLAdMv93nHUK1Lgcc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '3v2am7LrJD3Vc3XN6b6gH8whQqXbR3u2La3N4BdCzxu3',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '3v2am7LrJD3Vc3XN6b6gH8whQqXbR3u2La3N4BdCzxu3',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'GhFfLFSprPpfoRaWakPMmJTMJBHuz6C694jYwxy2dAic',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'SolFi (Ellipsis Labs) ',
    'nametag',
    'DEX',
    'SolFi (Ellipsis Labs) ',
    'lambda',
    'GhFfLFSprPpfoRaWakPMmJTMJBHuz6C694jYwxy2dAic',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'AKaBxaHDdaJEJyQSHNRdLu7yN3JbDDkSG189ssTjSGW8',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    'AKaBxaHDdaJEJyQSHNRdLu7yN3JbDDkSG189ssTjSGW8',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'hKgG7iEDRFNsJSwLYqz8ETHuZwzh6qMMLow8VXa8pLm',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    'hKgG7iEDRFNsJSwLYqz8ETHuZwzh6qMMLow8VXa8pLm',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '2rMFRuYiEexJu58ugqRrdzV521yUAaF1gghXHzJ44QuT',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '2rMFRuYiEexJu58ugqRrdzV521yUAaF1gghXHzJ44QuT',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '9n3dSLrERZQp95dHXywft7xV8D8xnGFLaUHtEhQVaXaC',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '9n3dSLrERZQp95dHXywft7xV8D8xnGFLaUHtEhQVaXaC',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'GRLhXC9eKoZMLBNQqRnNHg62hc4NM2Wm4amm7Aiz4ts',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    'GRLhXC9eKoZMLBNQqRnNHg62hc4NM2Wm4amm7Aiz4ts',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'DJUdw4dRVk8hq1bn1Uf8twdL9HfZUuLCvP81GaC3F1Ra',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'DJUdw4dRVk8hq1bn1Uf8twdL9HfZUuLCvP81GaC3F1Ra',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'CKzYCVH5opbXrC9Zt2g4o8Pee1oaKGPbEDozhWdJqRdg',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'CKzYCVH5opbXrC9Zt2g4o8Pee1oaKGPbEDozhWdJqRdg',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'HWcEXBF7Gu2HnjBPfrSYpUKYrV4bBrkMJRWnb5Qn1zUe',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'ZeroFi',
    'nametag',
    'DEX',
    'ZeroFi',
    'lambda',
    'HWcEXBF7Gu2HnjBPfrSYpUKYrV4bBrkMJRWnb5Qn1zUe',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'Bq5KzDV5LrDLdeZnHtzB59ozrjtzywN4K4cuuCh1NwbE',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'Bq5KzDV5LrDLdeZnHtzB59ozrjtzywN4K4cuuCh1NwbE',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'HrvrhPtNq8JEGbi7dhMFuXy1Jms49nZrgC6GLjZ3cPyo',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'HrvrhPtNq8JEGbi7dhMFuXy1Jms49nZrgC6GLjZ3cPyo',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '8Td9X4Xu4qWUJX6EvQTbLHpeDtBhGWchzFhMB81eFF94',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '8Td9X4Xu4qWUJX6EvQTbLHpeDtBhGWchzFhMB81eFF94',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'F25nyBGmRtMYBC7hw7kqmHWzCkwCzBBGWGpzdg8rHxXV',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'F25nyBGmRtMYBC7hw7kqmHWzCkwCzBBGWGpzdg8rHxXV',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'Hxw77h9fEx598afiiZunwHaX3vYu9UskDk9EpPNZp1mG',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'Hxw77h9fEx598afiiZunwHaX3vYu9UskDk9EpPNZp1mG',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'AGsWEmKndNhRbSFWtrcDVrsxfoM71j8pVmvGuEwJX8a1',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'AGsWEmKndNhRbSFWtrcDVrsxfoM71j8pVmvGuEwJX8a1',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '5Z66YYYaTmmx1R4mATAGLSc8aV4Vfy5tNdJQzk1GP9RF',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '5Z66YYYaTmmx1R4mATAGLSc8aV4Vfy5tNdJQzk1GP9RF',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '2kSYyDFRQpWaouveza4JbyGKBVtd3im8E6wQnPYiwgH9',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '2kSYyDFRQpWaouveza4JbyGKBVtd3im8E6wQnPYiwgH9',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'DLZSeiq2xjikgwcniQB6B89uodkbQHrTcco6mJu9UNuK',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'DLZSeiq2xjikgwcniQB6B89uodkbQHrTcco6mJu9UNuK',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '9xE5nckYaxJ2Bq8gt7xcGRKcUMvHWpxUEAWh8ZU3bppQ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '9xE5nckYaxJ2Bq8gt7xcGRKcUMvHWpxUEAWh8ZU3bppQ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '8erNF5u3CHrqZJXtkfY8CjSxFYF1yqHmN8uDbAhk6tWM',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '8erNF5u3CHrqZJXtkfY8CjSxFYF1yqHmN8uDbAhk6tWM',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'DUF7QvdFv69hx44RSzEZxsjegspRHgKED4YkLhqEkfdG',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'DUF7QvdFv69hx44RSzEZxsjegspRHgKED4YkLhqEkfdG',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'Cv9St5tDTGwpbG5UVvM6QvFmf3FYSXc14W9BYvQN5wAZ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    'Cv9St5tDTGwpbG5UVvM6QvFmf3FYSXc14W9BYvQN5wAZ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '6n9VhCwQ7EwK6NqFDjnHPzEk6wZdRBTfh43RFgHQWHuQ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    '6n9VhCwQ7EwK6NqFDjnHPzEk6wZdRBTfh43RFgHQWHuQ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '7Rf8Gu8YemSoGjZT3z1cL5BT9HLbGywcyaz8Mrbhd1MH',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    '7Rf8Gu8YemSoGjZT3z1cL5BT9HLbGywcyaz8Mrbhd1MH',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '3RWFAQBRkNGq7CMGcTLK3kXDgFTe9jgMeFYqk8nHwcWh',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    '3RWFAQBRkNGq7CMGcTLK3kXDgFTe9jgMeFYqk8nHwcWh',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'FksffEqnBRixYGR791Qw2MgdU7zNCpHVFYBL4Fa4qVuH',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    'FksffEqnBRixYGR791Qw2MgdU7zNCpHVFYBL4Fa4qVuH',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'C3FzbX9n1YD2dow2dCmEv5uNyyf22Gb3TLAEqGBhw5fY',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    'C3FzbX9n1YD2dow2dCmEv5uNyyf22Gb3TLAEqGBhw5fY',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'ECEPWwZJ1U1Vjsj1X5sUbZYETKMSCjYHuoTMVitCn64t',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    'ECEPWwZJ1U1Vjsj1X5sUbZYETKMSCjYHuoTMVitCn64t',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'AvGeFw71N5sNfV97mZ1uNrHg4yfufRicCJUrS9j2ehTX',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    'AvGeFw71N5sNfV97mZ1uNrHg4yfufRicCJUrS9j2ehTX',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'FBWtVVvzsRuAAzVX8ua1hden9KmgPrC2rFijuwEn1ngJ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'HumidiFi',
    'nametag',
    'DEX',
    'HumidiFi',
    'lambda',
    'FBWtVVvzsRuAAzVX8ua1hden9KmgPrC2rFijuwEn1ngJ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '9t4P5wMwfFkyn92Z7hf463qYKEZf8ERVZsGBEPNp8uJx',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Tessera V',
    'nametag',
    'DEX',
    'Tessera V',
    'lambda',
    '9t4P5wMwfFkyn92Z7hf463qYKEZf8ERVZsGBEPNp8uJx',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '8ekCy2jHHUbW2yeNGFWYJT9Hm9FW7SvZcZK66dSZCDiF',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Tessera V',
    'nametag',
    'DEX',
    'Tessera V',
    'lambda',
    '8ekCy2jHHUbW2yeNGFWYJT9Hm9FW7SvZcZK66dSZCDiF',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '5pVN5XZB8cYBjNLFrsBCPWkCQBan5K5Mq2dWGzwPgGJV',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Tessera V',
    'nametag',
    'DEX',
    'Tessera V',
    'lambda',
    '5pVN5XZB8cYBjNLFrsBCPWkCQBan5K5Mq2dWGzwPgGJV',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'FLipG5QHjZe1H12f6rr5LCnrmqjhwuBTBp78GwzxnwkR',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Spam',
    'nametag',
    'OTHER',
    'Spam',
    'lambda',
    'FLipG5QHjZe1H12f6rr5LCnrmqjhwuBTBp78GwzxnwkR',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'FLipgewPwNeqvwPFW3CvMTLpHTvuX7BQoXC6xhrWiCR3',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Spam',
    'nametag',
    'OTHER',
    'Spam',
    'lambda',
    'FLipgewPwNeqvwPFW3CvMTLpHTvuX7BQoXC6xhrWiCR3',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '7xrEYrFAdU8MARhPZrAUVEBr6F2FFuqRhKn32QqJT1D7',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '7xrEYrFAdU8MARhPZrAUVEBr6F2FFuqRhKn32QqJT1D7',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '7u3wk63dbFfN6WUdxpJ6SDNMwDixK1ti2J3Q21ws5Vxs',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '7u3wk63dbFfN6WUdxpJ6SDNMwDixK1ti2J3Q21ws5Vxs',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'Gd65fcsrL5pTHwJfTDukxJ49eMgZfonnVXrBsvB1JcrT',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'Gd65fcsrL5pTHwJfTDukxJ49eMgZfonnVXrBsvB1JcrT',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '6Szb7hmSEhPBzUYsSrBBCSq6xm2dWKqaf9ef4gDA2ogf',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '6Szb7hmSEhPBzUYsSrBBCSq6xm2dWKqaf9ef4gDA2ogf',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'CZTNRTq6Pt5pjPvd8ybTy2PCFZUZs4cCRhCRbzx9ftAS',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'CZTNRTq6Pt5pjPvd8ybTy2PCFZUZs4cCRhCRbzx9ftAS',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'J8dU2JVbqpyW1YFjGANNtyLLsRMXmnbc99hfvQpP4UsM',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'J8dU2JVbqpyW1YFjGANNtyLLsRMXmnbc99hfvQpP4UsM',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '9Jgp8NpqEDFd5d3RQPfuRY7gMgRFByTNFmi68Ph1yvVb',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '9Jgp8NpqEDFd5d3RQPfuRY7gMgRFByTNFmi68Ph1yvVb',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '2AXXcN6oN9bBT5owwmTH53C7QHUXvhLeu718Kqt8rvY2',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '2AXXcN6oN9bBT5owwmTH53C7QHUXvhLeu718Kqt8rvY2',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'CG5uQCcfSHhpSAfxDPPZADQeroCiZ5khtgCZxnfG15UH',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'CG5uQCcfSHhpSAfxDPPZADQeroCiZ5khtgCZxnfG15UH',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '2ntusSb3dL7LBuTys6wG9pAyB3hWvaei1oa2MucX3Pct',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '2ntusSb3dL7LBuTys6wG9pAyB3hWvaei1oa2MucX3Pct',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'Be1CFyoPAr8aBGxpvCPD2LD21hdz2vjYNq8EcypnmgGD',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'Be1CFyoPAr8aBGxpvCPD2LD21hdz2vjYNq8EcypnmgGD',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '7NCqFU2p8jiTozNWbbtBvyVCCvQYQXruTkGmphrSXGvR',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '7NCqFU2p8jiTozNWbbtBvyVCCvQYQXruTkGmphrSXGvR',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '8aZRGcC2onkT61iYCcUtU2z4yeS4S18UFxi5SMyFF1Gq',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '8aZRGcC2onkT61iYCcUtU2z4yeS4S18UFxi5SMyFF1Gq',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'BCJtr7zCmbYqEovXcGZvyJRQcw8RfQFSWCaG3PxrMypH',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    'BCJtr7zCmbYqEovXcGZvyJRQcw8RfQFSWCaG3PxrMypH',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '8tfJVFdcogGMmvW1RA1kDZey2BjwdCznF3MD4Pcxi9xn',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '8tfJVFdcogGMmvW1RA1kDZey2BjwdCznF3MD4Pcxi9xn',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'Hp53XEtt4S8SvPCXarsLSdGfZBuUr5mMmZmX2DRNXQKp',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'Hp53XEtt4S8SvPCXarsLSdGfZBuUr5mMmZmX2DRNXQKp',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'F7tcS67EfP4bBJhWLxCk6ZmPVcsmPnJvPLQcDw5eeR67',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'F7tcS67EfP4bBJhWLxCk6ZmPVcsmPnJvPLQcDw5eeR67',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '5KEhF6JrDfnaWD2XfE4LkTKmEFKzf3Kmagc6AzofAv4j',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '5KEhF6JrDfnaWD2XfE4LkTKmEFKzf3Kmagc6AzofAv4j',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '5Y9X3KpMsTAVGbPKq4syuWreUAUCdKczsmGBY8GJzav4',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '5Y9X3KpMsTAVGbPKq4syuWreUAUCdKczsmGBY8GJzav4',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'AmXR6YeshKfnx23gQpJkktUXoGb7cAXi5hWk3w2pw1a3',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'AmXR6YeshKfnx23gQpJkktUXoGb7cAXi5hWk3w2pw1a3',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '8SfmZQUzNi3LY4gTLmYmRRNvKZ1wrnjmBipkwXKyjb2w',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '8SfmZQUzNi3LY4gTLmYmRRNvKZ1wrnjmBipkwXKyjb2w',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'DBGz35qnsRkEJgFshEpKvdVHxxAvcLEUy2w3xPxNw8xh',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'DBGz35qnsRkEJgFshEpKvdVHxxAvcLEUy2w3xPxNw8xh',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'FZ8MJvdTPbp8juhtFCCzb7LsKunhexgzShGQ59SUJkNL',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'FZ8MJvdTPbp8juhtFCCzb7LsKunhexgzShGQ59SUJkNL',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '6UDR4oYk1F992GUsn3iMJcihWBEnxEUJBv5bHerTpTWE',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '6UDR4oYk1F992GUsn3iMJcihWBEnxEUJBv5bHerTpTWE',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '9yFWDDFU6wQdmrfpg1Qvt1UkG2HHtYbfnFFQmW4Vb4Y4',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Phoenix',
    'nametag',
    'DEX',
    'Phoenix',
    'lambda',
    '9yFWDDFU6wQdmrfpg1Qvt1UkG2HHtYbfnFFQmW4Vb4Y4',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '2YUpvqq6Epf45RW7p7jqzoj6GAwjNZ7msHyH6uB8qELz',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Phoenix',
    'nametag',
    'DEX',
    'Phoenix',
    'lambda',
    '2YUpvqq6Epf45RW7p7jqzoj6GAwjNZ7msHyH6uB8qELz',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'Em6rHi68trYgBFyJ5261A2nhwuQWfLcirgzZZYoRcrkX',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'Em6rHi68trYgBFyJ5261A2nhwuQWfLcirgzZZYoRcrkX',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '5Q544fKrFoe6tsEbD7S8EmxGTJYAKtTVhAW5Q5pge4j1',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '5Q544fKrFoe6tsEbD7S8EmxGTJYAKtTVhAW5Q5pge4j1',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'FdmKUE4UMiJYFK5ogCngHzShuVKrFXBamPWcewDr31th',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'FdmKUE4UMiJYFK5ogCngHzShuVKrFXBamPWcewDr31th',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '3mEFzHsJyu2Cpjrz6zPmTzP7uoLFj9SbbecGVzzkL1mJ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '3mEFzHsJyu2Cpjrz6zPmTzP7uoLFj9SbbecGVzzkL1mJ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'Eqrhxd7bDUCH3MepKmdVkgwazXRzY6iHhEoBpY7yAohk',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'Eqrhxd7bDUCH3MepKmdVkgwazXRzY6iHhEoBpY7yAohk',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '9RK1iWEDStZusZrWAnrY37vCY97FQPiE2Ai4fwwwad7E',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '9RK1iWEDStZusZrWAnrY37vCY97FQPiE2Ai4fwwwad7E',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '9c2gpwiZ13T9gYPPEMTNGtzKuSN98anSQF8kF2bA9Vxm',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '9c2gpwiZ13T9gYPPEMTNGtzKuSN98anSQF8kF2bA9Vxm',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '4WHjxiJ36PCQJpkhqFfhuCt4zEWhJsu23DGSqJrA2is5',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '4WHjxiJ36PCQJpkhqFfhuCt4zEWhJsu23DGSqJrA2is5',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    '3mz2krBYbGuGdqjRytX53WZqWmG7ECBJvwnTxzni5KTm',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'pump.fun',
    'nametag',
    'OTHER',
    'pump.fun',
    'lambda',
    '3mz2krBYbGuGdqjRytX53WZqWmG7ECBJvwnTxzni5KTm',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    '4gBdoceUxqqcyzgAqkN3wC5FivB34FwFJvTvgdUf6vLz',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'pump.fun',
    'nametag',
    'OTHER',
    'pump.fun',
    'lambda',
    '4gBdoceUxqqcyzgAqkN3wC5FivB34FwFJvTvgdUf6vLz',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'HR7Sajf5H8QGPv3nVHB4GH9HyG9QMBzy7PGekYTSiX2R',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'pump.fun',
    'nametag',
    'OTHER',
    'pump.fun',
    'lambda',
    'HR7Sajf5H8QGPv3nVHB4GH9HyG9QMBzy7PGekYTSiX2R',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'D8NbJ2RJrm9YjphCSDhMq31B8EjRxZGRwQk3fSghqpqb',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'D8NbJ2RJrm9YjphCSDhMq31B8EjRxZGRwQk3fSghqpqb',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'CwHuXNNkj5inuj2ZXaU1DtjA5Nxfoiy4nNoc1PQQJxTR',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'CwHuXNNkj5inuj2ZXaU1DtjA5Nxfoiy4nNoc1PQQJxTR',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'CjfVNjQPcnZkKWJ8GERFAv8NrqnKJbv5iYbVuf2gyMaa',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'CjfVNjQPcnZkKWJ8GERFAv8NrqnKJbv5iYbVuf2gyMaa',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '855KJcKuAaWTuuHV3UKbbJ5S3Ba8WucP2baNggPegJwo',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '855KJcKuAaWTuuHV3UKbbJ5S3Ba8WucP2baNggPegJwo',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '3nNg189ewAxiNeRt3hHuMzTrL6hpwUZ7zXUWTcQhTojq',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '3nNg189ewAxiNeRt3hHuMzTrL6hpwUZ7zXUWTcQhTojq',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'GcDNrP4yuNLiZw6eWiCcPJr3WzksRJa5si6kuNpG2Bir',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'GcDNrP4yuNLiZw6eWiCcPJr3WzksRJa5si6kuNpG2Bir',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '4EkBsHsozuspkbeotuGH1hGPd8E9BfwWHTNhw8WvmWK9',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '4EkBsHsozuspkbeotuGH1hGPd8E9BfwWHTNhw8WvmWK9',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '2i35yzeYxV5PFjvMNhZYQd6pH8PRXrCQYiv7tUYKXd6C',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    '2i35yzeYxV5PFjvMNhZYQd6pH8PRXrCQYiv7tUYKXd6C',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'DihxLpe8z8UyTs5vv9JZGoyQTsUE1moLDtUFr2rusfzh',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Meteora (Prev. Mercurial)',
    'nametag',
    'DEX',
    'Meteora (Prev. Mercurial)',
    'lambda',
    'DihxLpe8z8UyTs5vv9JZGoyQTsUE1moLDtUFr2rusfzh',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '3NR6qDHq4dvFfXQhsMLCcPmDji871VhRC8DE9JN536Ts',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '3NR6qDHq4dvFfXQhsMLCcPmDji871VhRC8DE9JN536Ts',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'G4LTmHVnARsAmjDYAVukjPoMwae5AVhwWdWpHCjhJcqc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'G4LTmHVnARsAmjDYAVukjPoMwae5AVhwWdWpHCjhJcqc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '72GWhribRpj1y2NDGrte4SZJELR7myVgifZNh2v7qZyw',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '72GWhribRpj1y2NDGrte4SZJELR7myVgifZNh2v7qZyw',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '4sD4abKufUZwSk9uCZvNHwxZVRXSNVYWJKn2afBscBvr',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '4sD4abKufUZwSk9uCZvNHwxZVRXSNVYWJKn2afBscBvr',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'BpzGNsHoSdPkoANBNkrw6syqqLLPX6j38FZg6rJ1QLJ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'BpzGNsHoSdPkoANBNkrw6syqqLLPX6j38FZg6rJ1QLJ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'DksQSfTmkUzeaMBFRciFXSC8yqENwZNsKaL57v65aSVa',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'DksQSfTmkUzeaMBFRciFXSC8yqENwZNsKaL57v65aSVa',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'BSK4amfwjwvXNQdUKTbsY4oucSRwG4KDhW6aawEzDH8F',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Byreal',
    'nametag',
    'DEX',
    'Byreal',
    'lambda',
    'BSK4amfwjwvXNQdUKTbsY4oucSRwG4KDhW6aawEzDH8F',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'GW5JWS9qzUrwDBdatxawsagWqZC8776xQAx4FdHp5wzn',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Byreal',
    'nametag',
    'DEX',
    'Byreal',
    'lambda',
    'GW5JWS9qzUrwDBdatxawsagWqZC8776xQAx4FdHp5wzn',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'BWTNpRy6Yfj3kFQ3PD2n9rjB2977E9iUJsoEvjCkaSsa',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Byreal',
    'nametag',
    'DEX',
    'Byreal',
    'lambda',
    'BWTNpRy6Yfj3kFQ3PD2n9rjB2977E9iUJsoEvjCkaSsa',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'BhNdEGJef9jSqT1iCEkFZ2bYZCdpC1vuiWtqDt87vBVp',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'BhNdEGJef9jSqT1iCEkFZ2bYZCdpC1vuiWtqDt87vBVp',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '4HqAjFKuQX7tnXEkxsjGQha3G4bcgER8qPXRahn9gj8F',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '4HqAjFKuQX7tnXEkxsjGQha3G4bcgER8qPXRahn9gj8F',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '8JL1ZnyMvd48AqF9YTCE4UnEV8dDydU2cYQSa6bzykYP',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'PancakeSwap',
    'nametag',
    'DEX',
    'PancakeSwap',
    'lambda',
    '8JL1ZnyMvd48AqF9YTCE4UnEV8dDydU2cYQSa6bzykYP',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '4QU2NpRaqmKMvPSwVKQDeW4V6JFEKJdkzbzdauumD9qN',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'PancakeSwap',
    'nametag',
    'DEX',
    'PancakeSwap',
    'lambda',
    '4QU2NpRaqmKMvPSwVKQDeW4V6JFEKJdkzbzdauumD9qN',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'FVDSv2aymcXu5ubgFePqPmp24nrKiwpUFc21b2Kqh6gC',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'PancakeSwap',
    'nametag',
    'DEX',
    'PancakeSwap',
    'lambda',
    'FVDSv2aymcXu5ubgFePqPmp24nrKiwpUFc21b2Kqh6gC',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'GtDzTPATXEuGHrAb4seoW7HR9PkJMDxkPXwLWoqEkGNf',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'GtDzTPATXEuGHrAb4seoW7HR9PkJMDxkPXwLWoqEkGNf',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'JVoPtWWDsRcLvQosu5fWc2CaNF6jEtJzbxdPtcEuvZo',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'JVoPtWWDsRcLvQosu5fWc2CaNF6jEtJzbxdPtcEuvZo',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '7oYCy5ax9ss15GQTKR9Zn2SRHvPnfcBg3CqARqfXTXPv',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '7oYCy5ax9ss15GQTKR9Zn2SRHvPnfcBg3CqARqfXTXPv',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '4UVvSVdeth9mxpPe4nwwZseXPd2bqqDm4xVaJSve3DXw',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '4UVvSVdeth9mxpPe4nwwZseXPd2bqqDm4xVaJSve3DXw',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'AFz1RoY6NfapWZUZ4VhjaKpaE54RYH3f2gRyeF4NP5Cj',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    'AFz1RoY6NfapWZUZ4VhjaKpaE54RYH3f2gRyeF4NP5Cj',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '2uoKbPEidR7KAMYtY4x7xdkHXWqYib5k4CutJauSL3Mc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '2uoKbPEidR7KAMYtY4x7xdkHXWqYib5k4CutJauSL3Mc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'HKqKeYGhZYShJ5fYwK4o33XDuvW3SqviSdbXfoyorsKd',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'HKqKeYGhZYShJ5fYwK4o33XDuvW3SqviSdbXfoyorsKd',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '5cerU1uk6iPzndEK8AZguamz52e75am4NRXWrL9C19Bw',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '5cerU1uk6iPzndEK8AZguamz52e75am4NRXWrL9C19Bw',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'AVZgewZzC8AQRCeXJTSnzQof25Y4R77tma59Htp5w245',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'AVZgewZzC8AQRCeXJTSnzQof25Y4R77tma59Htp5w245',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    'G2FiE1yn9N9ZJx5e1E2LxxMnHvb1H3hCuHLPfKJ98smA',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    'G2FiE1yn9N9ZJx5e1E2LxxMnHvb1H3hCuHLPfKJ98smA',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '7fku98xvSRXusRHWUh7vEvRRjCq2akzBinipKsQPXg9u',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Orca',
    'nametag',
    'DEX',
    'Orca',
    'lambda',
    '7fku98xvSRXusRHWUh7vEvRRjCq2akzBinipKsQPXg9u',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '6HrrQEWJ6atWo1dYV7zvSock7amZ1HC8M64RW1nB55XY',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Raydium',
    'nametag',
    'DEX',
    'Raydium',
    'lambda',
    '6HrrQEWJ6atWo1dYV7zvSock7amZ1HC8M64RW1nB55XY',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'DEX',
    'categorytag',
    'function',
    'Decentralized Exchange',
    'lambda',
    '3DbStN7JQ7XJJDNhSk8c7NPX2WX5qMtUFFqudjaFjuSU',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Byreal',
    'nametag',
    'DEX',
    'Byreal',
    'lambda',
    '3DbStN7JQ7XJJDNhSk8c7NPX2WX5qMtUFFqudjaFjuSU',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    '3YqCSaNuj9HPEpcfrgx2M9N8w4dNNkHssEbSTDScKtsZ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Jupiter',
    'nametag',
    'OTHER',
    'Jupiter',
    'lambda',
    '3YqCSaNuj9HPEpcfrgx2M9N8w4dNNkHssEbSTDScKtsZ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'CapuXNQoDviLvU1PxFiizLgPNQCxrsag1uMeyk6zLVps',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Jupiter',
    'nametag',
    'OTHER',
    'Jupiter',
    'lambda',
    'CapuXNQoDviLvU1PxFiizLgPNQCxrsag1uMeyk6zLVps',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    '91bUbswo6Di8235jAPwim1At4cPZLbG2pkpneyqKg4NQ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Jupiter',
    'nametag',
    'OTHER',
    'Jupiter',
    'lambda',
    '91bUbswo6Di8235jAPwim1At4cPZLbG2pkpneyqKg4NQ',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'FEG5LbNmeRpU4BMCEz8HA7X8iTxWrGrgEskBPRtjPwmL',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    '"cointool_" on Pump.fun',
    'nametag',
    'OTHER',
    '"cointool_" on Pump.fun',
    'lambda',
    'FEG5LbNmeRpU4BMCEz8HA7X8iTxWrGrgEskBPRtjPwmL',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'FwrAabr7WXxbBE4SgAxcYyHaXE6jAZfB15n9LJzWXL8D',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'FwrAabr7WXxbBE4SgAxcYyHaXE6jAZfB15n9LJzWXL8D',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'Gm431Lp7aDAFGWTzt8ZgYje5eLCaiKVe6nsicQiHUJfE',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'Gm431Lp7aDAFGWTzt8ZgYje5eLCaiKVe6nsicQiHUJfE',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'DLfKfy1cbd9oPxnCtDB9QmGBQqEp9Kb1FWLGktzak4ZM',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'DLfKfy1cbd9oPxnCtDB9QmGBQqEp9Kb1FWLGktzak4ZM',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'FDpmazUZ6gp6Xy4Du4xtom5jX13SvWdDsS7REvk4g3sg',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'FDpmazUZ6gp6Xy4Du4xtom5jX13SvWdDsS7REvk4g3sg',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'DCoFQbviAbWyWZ5BeAHcUVwTYSYjRAG2EPWQEDHDX5NW',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'DCoFQbviAbWyWZ5BeAHcUVwTYSYjRAG2EPWQEDHDX5NW',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'FigyEAbfJy8dGMEJ1oczuqX8118Sp1qStgSZLPJ4SSUK',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'FigyEAbfJy8dGMEJ1oczuqX8118Sp1qStgSZLPJ4SSUK',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'BUZZjbBZRdEZoVmSfPRUTDDsyA55fhnkixxYCoUCWYVH',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'BUZZjbBZRdEZoVmSfPRUTDDsyA55fhnkixxYCoUCWYVH',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'EAFc6r8j3gTvvWvMBz3GQhF6Gexft8xheYFCEsCL7RCy',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'EAFc6r8j3gTvvWvMBz3GQhF6Gexft8xheYFCEsCL7RCy',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'EypuTfaqLzXMo4qGC6DFnkNbkMuyAg3AudsR71c5RThr',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'EypuTfaqLzXMo4qGC6DFnkNbkMuyAg3AudsR71c5RThr',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    '95GTLW9V3hhX5jWykAFfSmcwej68T7jNn4ihgyKy1NuU',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    '95GTLW9V3hhX5jWykAFfSmcwej68T7jNn4ihgyKy1NuU',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'BmX9dfmtkdbJyeVTjpADoiGKy9L6j4Vo4rbVMKNCiNWs',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'BmX9dfmtkdbJyeVTjpADoiGKy9L6j4Vo4rbVMKNCiNWs',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'H15TjWHyYZ3YHf3yo3aue5iKpMkMY1B1akjZ4YKS7ZCa',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'H15TjWHyYZ3YHf3yo3aue5iKpMkMY1B1akjZ4YKS7ZCa',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'AXwXEVzwds32GKFzd3Ck5k6sDAckdW7rmGXXsqW5Qtda',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'AXwXEVzwds32GKFzd3Ck5k6sDAckdW7rmGXXsqW5Qtda',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'DVMboeaZPcgwj2CLGjQxn8PHMpovQfA3oNgSypLTP2HM',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'DVMboeaZPcgwj2CLGjQxn8PHMpovQfA3oNgSypLTP2HM',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'Egsoy5QBAdwiLUgabpn3NctxA1LRn7UwJo57AyT7k2fM',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'Egsoy5QBAdwiLUgabpn3NctxA1LRn7UwJo57AyT7k2fM',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'BkJbee7mfsd4Xj9ejyREx1g1hcBXg98y2ugEJnA6XXcK',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'BkJbee7mfsd4Xj9ejyREx1g1hcBXg98y2ugEJnA6XXcK',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'JAfrreJBER6m1f3dXgMQHXbF5Ci3QyBsvTUQkgAxXE8s',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'JAfrreJBER6m1f3dXgMQHXbF5Ci3QyBsvTUQkgAxXE8s',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    '2Wg87Er4etVqjda5ePiL4a2ZjCDg6F36fzyKguzcdKeR',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    '2Wg87Er4etVqjda5ePiL4a2ZjCDg6F36fzyKguzcdKeR',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    '2uUis58HaH7njBtf7uGiqwPnH5HfM5NnqKjzEgffcyoc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    '2uUis58HaH7njBtf7uGiqwPnH5HfM5NnqKjzEgffcyoc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'ApZYUCnZFo5UKWQcvp2W5xNJW9PMZKrS2WkisDiVm2CE',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'ApZYUCnZFo5UKWQcvp2W5xNJW9PMZKrS2WkisDiVm2CE',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'Ac2VvFjzgsVhBpQyTe3FjiSnxd96PwW9HQzPHrK4eEED',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'Ac2VvFjzgsVhBpQyTe3FjiSnxd96PwW9HQzPHrK4eEED',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'G73P83eRTVKd5wBN3MLisUXbcaWDvXRSJf7zdgWNiGhY',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'G73P83eRTVKd5wBN3MLisUXbcaWDvXRSJf7zdgWNiGhY',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '4CJ2ru3p47WJsJfKpW74jMGbD3NnoH3rYtdC6iR3FH8m',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '4CJ2ru3p47WJsJfKpW74jMGbD3NnoH3rYtdC6iR3FH8m',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    '2k1Q4ExpvztQhLvtvQAop4gHZQm5Ws2cUQCuKywDg6gx',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    '2k1Q4ExpvztQhLvtvQAop4gHZQm5Ws2cUQCuKywDg6gx',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'AvwWmKf1FcBbnhHEA2ECqxi2VQcJWdnAogYVTRoYc3Vq',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'AvwWmKf1FcBbnhHEA2ECqxi2VQcJWdnAogYVTRoYc3Vq',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'GzmKsH7SbaAMjRRSQBp9BifjuVCbw1oPfbf9HVFZbq9L',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'GzmKsH7SbaAMjRRSQBp9BifjuVCbw1oPfbf9HVFZbq9L',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'AfecmdgV7TQhCAstq5x1KUoNauFXMnAv7LwcvUHXWxtT',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'AfecmdgV7TQhCAstq5x1KUoNauFXMnAv7LwcvUHXWxtT',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'FcLjuYdbEg4FCZon6Xoo9bD5WuKu7SFbTLvmpeg3BYAp',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'FcLjuYdbEg4FCZon6Xoo9bD5WuKu7SFbTLvmpeg3BYAp',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'C6XMNUnBrT65oFi6sGKnuXpzumd76oRdGTc9ZbrudHax',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'C6XMNUnBrT65oFi6sGKnuXpzumd76oRdGTc9ZbrudHax',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'JBNKvFeC53r87fTBE7bRGZ9r1z5i6kws7m6VUXr1ZVUw',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'JBNKvFeC53r87fTBE7bRGZ9r1z5i6kws7m6VUXr1ZVUw',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'D5fJoGew9BLJWcW6QXMMCtV7UTXpe6PhAgBcM5R1Yu4Z',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'D5fJoGew9BLJWcW6QXMMCtV7UTXpe6PhAgBcM5R1Yu4Z',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '8A4PTpL7vZbp2W6zW3A6VigUrYK9PxoCv9JczDNG4Vgd',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '8A4PTpL7vZbp2W6zW3A6VigUrYK9PxoCv9JczDNG4Vgd',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'GvGLucinAujeSHFbhRpBLzXP8PReocgs8FVX8JRhikwQ',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'GvGLucinAujeSHFbhRpBLzXP8PReocgs8FVX8JRhikwQ',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '7MPaj12HJrKCsgWTryR74NU1ofiERDst7gomPTNf5wuB',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '7MPaj12HJrKCsgWTryR74NU1ofiERDst7gomPTNf5wuB',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'FX4SmTiqddZ8j8RHa3Tm6rEf2HT1vYexVzfwWhzfzRD4',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'FX4SmTiqddZ8j8RHa3Tm6rEf2HT1vYexVzfwWhzfzRD4',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'G9HuxkpDPaVNVtwfRBFfR72B2UV2NZ7b76DSdiGEZzeV',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'G9HuxkpDPaVNVtwfRBFfR72B2UV2NZ7b76DSdiGEZzeV',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'rGwS4qpCnMX77pH7LdmEFZNQwQZGdGzAYZNVAbD2XKS',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'rGwS4qpCnMX77pH7LdmEFZNQwQZGdGzAYZNVAbD2XKS',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '2Hj7kiJT6tf8oUmev4CofFtpKppnoEiErzXGdB8AGbAJ',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '2Hj7kiJT6tf8oUmev4CofFtpKppnoEiErzXGdB8AGbAJ',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'FwCqDisrUywjWWAxG39uq9SxrYiQfTYrNChrCp28x2nX',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'FwCqDisrUywjWWAxG39uq9SxrYiQfTYrNChrCp28x2nX',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '7eTN5ztspKXRDzSftkaXriuKPCdHBZdwcciBDTRe26CM',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '7eTN5ztspKXRDzSftkaXriuKPCdHBZdwcciBDTRe26CM',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'GREXKjA4QL8ss2qTrZPLve1d3v3YUANTsw6ZdvmZP2wd',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'GREXKjA4QL8ss2qTrZPLve1d3v3YUANTsw6ZdvmZP2wd',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'FuEKCLhXvcLM6N6vXSstyW2wtaeRCwxdbomjH7Z5mGex',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'FuEKCLhXvcLM6N6vXSstyW2wtaeRCwxdbomjH7Z5mGex',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    '6xFVRhwdcpggxDbt6UhyqoqYh9QiQMvuQFNgi2LsRgBp',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    '6xFVRhwdcpggxDbt6UhyqoqYh9QiQMvuQFNgi2LsRgBp',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    '9KYMFX54Fx7gRBbT6GD1PttTRzinWVGMpQMEXaNESuTc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    '9KYMFX54Fx7gRBbT6GD1PttTRzinWVGMpQMEXaNESuTc',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'HrPuk7pobcxTTSp9iJHYFt4JwJ6XbcxXKLpPYamCjWaU',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'HrPuk7pobcxTTSp9iJHYFt4JwJ6XbcxXKLpPYamCjWaU',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    'A3f6VisF2a555jozWQyoBEYSafLgMCKv9dyMjwSrAD39',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    'A3f6VisF2a555jozWQyoBEYSafLgMCKv9dyMjwSrAD39',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '3F4aAyqAGDJTuEg6GyNGppWneMhc1nLPFYViz6Tg9wuS',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '3F4aAyqAGDJTuEg6GyNGppWneMhc1nLPFYViz6Tg9wuS',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'OTHER',
    'categorytag',
    'function',
    'Other',
    'lambda',
    '8jij9iCMnNh1eytqr4nEUYy8rPTv13SDSeEadi6uCVfa',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit Deposit',
    'nametag',
    'OTHER',
    'Upbit Deposit',
    'lambda',
    '8jij9iCMnNh1eytqr4nEUYy8rPTv13SDSeEadi6uCVfa',
    FALSE,
    TRUE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'HxodVQpogHbJ5o3iXsLuUvEpW6921NsZFjpVdn3hD45Y',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'HxodVQpogHbJ5o3iXsLuUvEpW6921NsZFjpVdn3hD45Y',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'BNyrVkK1PcoaNh6oPB6JNfGo4KVmyTffWVHrLR9NUbhw',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'BNyrVkK1PcoaNh6oPB6JNfGo4KVmyTffWVHrLR9NUbhw',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'G8dczEHraRNTmiHZTnLdarcrVh4qcRYjqzCt8yfzVwCW',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'G8dczEHraRNTmiHZTnLdarcrVh4qcRYjqzCt8yfzVwCW',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '8bQPGbtrunVibgZbcgJw989RNiXAoYdNtLiujbbB2kRX',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '8bQPGbtrunVibgZbcgJw989RNiXAoYdNtLiujbbB2kRX',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '8A9YX9SxyRzUynYcAMtCmovpVrkxEaSgi9qe7pXRSd7u',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '8A9YX9SxyRzUynYcAMtCmovpVrkxEaSgi9qe7pXRSd7u',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'Fpt5X536ovnkDNWHehtBmQTR57fiJGoFcNbKHJgNQiTK',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'Fpt5X536ovnkDNWHehtBmQTR57fiJGoFcNbKHJgNQiTK',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'DHZqB3WJRGWHkXqWGsw8FtkzUiB8NWEK8K9CobkSwWDw',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'DHZqB3WJRGWHkXqWGsw8FtkzUiB8NWEK8K9CobkSwWDw',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'AYbCrhgrPzM5kZCAnbNTYZnuGL5vmzBxzKN4hzaixrNE',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'AYbCrhgrPzM5kZCAnbNTYZnuGL5vmzBxzKN4hzaixrNE',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '4fmfBCgMcTTS4TwSLfpQt87bekJypp863euatzcetNAa',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '4fmfBCgMcTTS4TwSLfpQt87bekJypp863euatzcetNAa',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'GENDRqu7Ev7HmQviAW5vbhNGeDWefWG2sADcTyNR2Um3',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'GENDRqu7Ev7HmQviAW5vbhNGeDWefWG2sADcTyNR2Um3',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'DAoDXdd8zkBL2F1dcXANQFViRwjv5Ucmjz89f7e1kw4A',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'DAoDXdd8zkBL2F1dcXANQFViRwjv5Ucmjz89f7e1kw4A',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '4uvZv2g6ZfRre6VLNCsLyu7GMZ7GAYEjoVv2wCDfx2f4',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '4uvZv2g6ZfRre6VLNCsLyu7GMZ7GAYEjoVv2wCDfx2f4',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'CExPvJJ9s5pybR96cMcUDHXoxojia7Lci7vSg99Dy515',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'CExPvJJ9s5pybR96cMcUDHXoxojia7Lci7vSg99Dy515',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'C3nZjiTkjgY84ZpJXpEUhFWt7Xe2teXHewkMrpu8EES3',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'C3nZjiTkjgY84ZpJXpEUhFWt7Xe2teXHewkMrpu8EES3',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'AQ4Gf2xRdB3nVPbTG216uCeeUy7mCFx1woGD3v4ZW9CC',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'AQ4Gf2xRdB3nVPbTG216uCeeUy7mCFx1woGD3v4ZW9CC',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '3upGhmciwPBbE3KdfgUup1XACgjiZZ4YPMeK3vmq51T2',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '3upGhmciwPBbE3KdfgUup1XACgjiZZ4YPMeK3vmq51T2',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '5fHmDxde1b6MsCofCWVwGqGkXobatVM94YVBnbPhQx4o',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '5fHmDxde1b6MsCofCWVwGqGkXobatVM94YVBnbPhQx4o',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'AHEfDw6oBm6bHZuUzXRmLmkKMTxGZttpaUFuEqsxZC2z',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'AHEfDw6oBm6bHZuUzXRmLmkKMTxGZttpaUFuEqsxZC2z',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '9T7SXMzeNhpjehE3q83qzGctPJbf5FwQsK2e2JWwSWA9',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '9T7SXMzeNhpjehE3q83qzGctPJbf5FwQsK2e2JWwSWA9',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'Fhs2Hds3MNZKPt3g48tZzYH4khbqaop2fpMV5dBSYou2',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'Fhs2Hds3MNZKPt3g48tZzYH4khbqaop2fpMV5dBSYou2',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '6W1msLLpSwemMcHdyrRperUbJDZsqBruVjzDyBbfyhzA',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '6W1msLLpSwemMcHdyrRperUbJDZsqBruVjzDyBbfyhzA',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '5AD1y8BnZbJvNR4MBd8QDE2p5d2aX3uWq8ciCgpWBRh3',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '5AD1y8BnZbJvNR4MBd8QDE2p5d2aX3uWq8ciCgpWBRh3',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '9syztACedkrrSq9GNVDguXh4HH8TgRUB38UwLU7JURuu',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '9syztACedkrrSq9GNVDguXh4HH8TgRUB38UwLU7JURuu',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '8tC58LmK4f5stZWiMksUQA414Ak6BGNuuobmdSX1PWhC',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '8tC58LmK4f5stZWiMksUQA414Ak6BGNuuobmdSX1PWhC',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '5yDFdcunBqhBYFve2oueMJn4m71nNJmhEC12kv2VL7qr',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '5yDFdcunBqhBYFve2oueMJn4m71nNJmhEC12kv2VL7qr',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'BYLe7wEg6bnZL3bgqTnh8HFzJ4xg2DcVPGeBg3nhvqYV',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'BYLe7wEg6bnZL3bgqTnh8HFzJ4xg2DcVPGeBg3nhvqYV',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'BN67uJuFGVYBnssf8GkYLq3m7u2TbBeuBuu9Fz5YvneL',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'BN67uJuFGVYBnssf8GkYLq3m7u2TbBeuBuu9Fz5YvneL',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '8gzGuURwdUECyJQ4viGJfzJhxwcPWse6HZ2dnBiqTnU1',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '8gzGuURwdUECyJQ4viGJfzJhxwcPWse6HZ2dnBiqTnU1',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '6aGCDGHahjF9uW9qJFJabbyMoEk8STfXgdDpptnUFUcf',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '6aGCDGHahjF9uW9qJFJabbyMoEk8STfXgdDpptnUFUcf',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'HtjLjkBMivB1n9FRdxeQoVE6oxsySdNZJrHVyZTxBTfM',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'HtjLjkBMivB1n9FRdxeQoVE6oxsySdNZJrHVyZTxBTfM',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '49dtr9MTGLuFJNZr5GaTfdsQ1y2VJSjhndn3xyehjMVG',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '49dtr9MTGLuFJNZr5GaTfdsQ1y2VJSjhndn3xyehjMVG',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '2ZsVSdyRypw8K9Wz5917K8gwmMWudnEZ9einzVtGdBpk',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '2ZsVSdyRypw8K9Wz5917K8gwmMWudnEZ9einzVtGdBpk',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '82s3CRh3PwEakgzCTi3ZYK4akVikwgwTFmh8Ps3rYfRj',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '82s3CRh3PwEakgzCTi3ZYK4akVikwgwTFmh8Ps3rYfRj',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'BAGa7KzKwqt78arYSY3YDxGRhDtYcLH11SCzey3ni6jG',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'BAGa7KzKwqt78arYSY3YDxGRhDtYcLH11SCzey3ni6jG',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '4mfF9QL8mQDLvE3RvTyGz1Ux68vbY5TZErRE3e764GXc',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '4mfF9QL8mQDLvE3RvTyGz1Ux68vbY5TZErRE3e764GXc',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '5q1a4aW7v1bxX5XC1XqcLnYxmzUoWQqzkKjKC5mRMUG9',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '5q1a4aW7v1bxX5XC1XqcLnYxmzUoWQqzkKjKC5mRMUG9',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '4nWykzTtXtRVtTQvjFYxmu7egKrKpZMrdXqDgyf2ANhF',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '4nWykzTtXtRVtTQvjFYxmu7egKrKpZMrdXqDgyf2ANhF',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '6Z3wdR1q6MLPqDub7enVZ2NEjf9m7MpnXHnjbXiBNR9t',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '6Z3wdR1q6MLPqDub7enVZ2NEjf9m7MpnXHnjbXiBNR9t',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'BV3BwgUGFsnbiTPE44LDvVi3UoFMh1g6u1i1duvLYFjV',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'BV3BwgUGFsnbiTPE44LDvVi3UoFMh1g6u1i1duvLYFjV',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '222EXSPFG7o62be9vPZhFMHLnYAeYenyu32wFGTRvVDD',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '222EXSPFG7o62be9vPZhFMHLnYAeYenyu32wFGTRvVDD',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '3w9WHxJkQ2hskRh46UrYFhUkQDLk7nY7Yvs8MtV9t3kN',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '3w9WHxJkQ2hskRh46UrYFhUkQDLk7nY7Yvs8MtV9t3kN',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'EVxxLSuvJ8mYEbQuC8c9mWGxjBaGwAZe1TjmaGhZG9o9',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'EVxxLSuvJ8mYEbQuC8c9mWGxjBaGwAZe1TjmaGhZG9o9',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '9v97TuJ4oko7SBAoH6rmPppZn7ohweCtmJ38xZoxXsaD',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '9v97TuJ4oko7SBAoH6rmPppZn7ohweCtmJ38xZoxXsaD',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'J4iohzrVaH8hWkae4tQVYuyDDaqZoC6W6Rk3aoydQpJw',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'J4iohzrVaH8hWkae4tQVYuyDDaqZoC6W6Rk3aoydQpJw',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '836euAuAeEWdjHFZ87vKhR6n4Vu1V22yMvj1MyzCdVU3',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '836euAuAeEWdjHFZ87vKhR6n4Vu1V22yMvj1MyzCdVU3',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'EW2PNV4agoVMcRo9KsQuppwDjoaYqxRPSt1h3EDJyF1',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'EW2PNV4agoVMcRo9KsQuppwDjoaYqxRPSt1h3EDJyF1',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '3ZCRVTMYrvgYJA5CBY8sKjNxNZLn75pCkvWpr9SqLMm1',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '3ZCRVTMYrvgYJA5CBY8sKjNxNZLn75pCkvWpr9SqLMm1',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '6VGNcrNuhwCwWZDQoA9QoyJxKtb4FEGLnieScUnLbeKJ',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '6VGNcrNuhwCwWZDQoA9QoyJxKtb4FEGLnieScUnLbeKJ',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'FfNbZZSMzNvJTwC33NT2fi61vQJ5YUvREfukvVyYTQab',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'FfNbZZSMzNvJTwC33NT2fi61vQJ5YUvREfukvVyYTQab',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'WR87TKyUfMDzGojFvRxq2f1xf7Jcgkvoc7Z2tDVLHdY',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'WR87TKyUfMDzGojFvRxq2f1xf7Jcgkvoc7Z2tDVLHdY',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'VkSqidhvaUGxXm9pr86hNaNNs8QgdvpdqeA1pkKuQjp',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'VkSqidhvaUGxXm9pr86hNaNNs8QgdvpdqeA1pkKuQjp',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'FQz71kJA22skWHLkuWcdDKjRZH3sKGLtSprRMwbMfMW5',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'FQz71kJA22skWHLkuWcdDKjRZH3sKGLtSprRMwbMfMW5',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '2YERiDP8JqbmKDDUhPQtEfWozafQm1cdwi6KrmYo2app',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '2YERiDP8JqbmKDDUhPQtEfWozafQm1cdwi6KrmYo2app',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '3jn81xbBK95zf5A1K4jRMzTicWxKM6X8BzYWzhPtFjuF',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '3jn81xbBK95zf5A1K4jRMzTicWxKM6X8BzYWzhPtFjuF',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'EUgs4XiNiojcJzjeyTNJPM7kLTtyRsoteSn4etmFB9oK',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'EUgs4XiNiojcJzjeyTNJPM7kLTtyRsoteSn4etmFB9oK',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '2kmT6TAgwy2aPt4wtiSmmosyTZ8kVRSXwXxtbgJ8QfLM',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '2kmT6TAgwy2aPt4wtiSmmosyTZ8kVRSXwXxtbgJ8QfLM',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '6mearRPb9Bma9Ad9wCKnGtVbTeqDyZQ6PPxDRpBUNdJU',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '6mearRPb9Bma9Ad9wCKnGtVbTeqDyZQ6PPxDRpBUNdJU',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'ExB8m6GpZ7hg8NjSDDoEsg6U4XSvWUVD3wLfTLd51xXY',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'ExB8m6GpZ7hg8NjSDDoEsg6U4XSvWUVD3wLfTLd51xXY',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'BJGyq6BDtn4KXrGr1yfBuCXyxToP6CWfA4sYRyDPSEq4',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'BJGyq6BDtn4KXrGr1yfBuCXyxToP6CWfA4sYRyDPSEq4',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '8jjpnSUhm5UYghznhcdkwwEUFyke6z5TchHEtUUgW8hX',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '8jjpnSUhm5UYghznhcdkwwEUFyke6z5TchHEtUUgW8hX',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'GKE7UM8kkyNxgLiEAaENCF2LPr4JwYBtBzn1to37VpB1',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'GKE7UM8kkyNxgLiEAaENCF2LPr4JwYBtBzn1to37VpB1',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'Ahgd7ZczsP6XcWuhsF1Hn7i9W31uHMMPkmffrALL7ers',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'Ahgd7ZczsP6XcWuhsF1Hn7i9W31uHMMPkmffrALL7ers',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'GBmvrqu7awarRom3zYN6q2oEueqv7vFreJABEVyoEa4A',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'GBmvrqu7awarRom3zYN6q2oEueqv7vFreJABEVyoEa4A',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    'A5QtrjyeJLZ62HqSZAmiqAboiBJZX3eQbCe4QSLBGXXN',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    'A5QtrjyeJLZ62HqSZAmiqAboiBJZX3eQbCe4QSLBGXXN',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'CEX',
    'categorytag',
    'function',
    'Centralized Exchange',
    'lambda',
    '2nE99H3e9gfbxKaGodnTwixMgZwgTtKg45aoCFwdEfJS',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (name, type, category, description, provider, target_id, is_stopping_point, continue_tracking, created_at, updated_at)
VALUES (
    'Upbit',
    'nametag',
    'CEX',
    'Upbit',
    'lambda',
    '2nE99H3e9gfbxKaGodnTwixMgZwgTtKg45aoCFwdEfJS',
    TRUE,
    FALSE,
    NOW(),
    NOW()
);
