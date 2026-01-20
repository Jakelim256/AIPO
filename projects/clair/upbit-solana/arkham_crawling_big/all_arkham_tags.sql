-- Arkham Intelligence Tags (Team Data Service Result)
-- Generated: 2025-11-27T20:26:47.273692
-- Total Tags: 253

-- 기존 arkham 태그 삭제 (선택사항)
-- DELETE FROM custom_tags WHERE provider = 'arkham' AND network = 'solana';

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '56527776-8375-453e-bc4c-6b792f4bde11',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'AQrpuddRvJeVvbBbtQrUdV8YFeh3om9eyBQX2h5ojKh2',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '0b5111bc-38d1-4085-b624-53809759d30d',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'GpMZbSM2GgvTKHJirzeGfMFoaZ8UR2X7F4v8vHTvxFbL',
    'solana',
    '{"label": "Vault Authority", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '5e708d81-f3bd-4295-89e2-9b609e314a0d',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '7jzdRNd8rutdT38CKGkSeuaBmQDyucFJfbh6WEfwnDss',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'a6caa2a8-9a51-4acc-95fa-d32f2f680dd0',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '9B67BXnxvwSb4XxPedmURbuciYHtnX7EmbVMeNGHCB4C',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to"], "transactions": 3, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '718ed3f6-09ac-468c-9c94-2230ab02a6e6',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '4UcZrPsyYVaY4Rt4ebCPwEyxn1VAhw5nXhF3e3PGCB4v',
    'solana',
    '{"label": "Market", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to_owner", "from_owner"], "transactions": 6, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '3f5d7a1b-2119-42e5-91fa-59f84df7a837',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '5rJ5PvB5MyxsyV9VSid2esNLJUykRiq9xcGxnMmoDJhh',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '453ecaa3-2edf-447d-99ec-d7827b4e5efa',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    'C8Gr6AUuq9hEdSYJzoEpNcdjpojPZwqG5MtQbeouNNwg',
    'solana',
    '{"label": "Market", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '75423573-e057-49ab-ad4e-902263f04036',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '4dmvFGeQH2eqa3ktNHMgm4wZ8vuTukBiK9M7gxW5oR9F',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 4, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'c6a9881a-e3c3-4b18-bd0a-1fd8e9f65afb',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '5zpyutJu9ee6jFymDGoK7F6S5Kczqtc9FomP3ueKuyA9',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 8, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '17f08707-8403-4dd8-9fa0-20c4fbd7d328',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    'D4uJ9ASY1y1qsQ8g4vgv7V514VVsBK5sdAVJkSYqLYPj',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to"], "transactions": 3, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'b6e8f298-d3f3-4ab3-a462-8ad0bc30872d',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '6oFWm7KPLfxnwMb3z5xwBoXNSPP3JJyirAPqPSiVcnsp',
    'solana',
    '{"label": "Market", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to_owner", "from_owner"], "transactions": 6, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9340a840-a1da-41fd-9209-729dc3c6875e',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '2Qvfdv9ewhwfMzeEGvTceeUQnHHSUS1QMyn7XKvcZkxw',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["from"], "transactions": 3, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '5151460d-8ea6-40f0-ad13-3f3081085ffa',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '37XRwFkmrvrh57MuyHJ651qwXikmsUbcH29Uj5USWq1E',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'be5ab885-9257-45ae-bc22-7710acfc1914',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    'CDxKWsQbe2HWLzvUZ7hAPvhk7381WjFGYMXYVG8Ahdim',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["from"], "transactions": 3, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'c3780848-9ec5-45be-b559-4bf0f9bcb174',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'ES7yhSrYeFo4U1PfJHNRkbfCWxCwPLk2DjrEbmN8bg58',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 4, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'edf14abb-7915-4e60-bd53-7fe60a6e0faf',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '5DaXj8PBS4D4FbYLuRnD7VcbTKLyZrfQiJ2L3B9eMd5m',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["from"], "transactions": 14, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '920d6eb2-3008-4d35-a760-39f6409dac9e',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    'Eio6hAieGTAmKgfvbEfbnXke6o5kfEd74tqHm2Z9SFjf',
    'solana',
    '{"label": "Market", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to_owner", "from_owner"], "transactions": 28, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'ef6e7909-c68c-41a9-9411-b72f64c44deb',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '23n1iw2wJxo2SXF3rpj6kEK4RqErL4ax5AcMofVNFyk5',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to"], "transactions": 14, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '921caec2-64b2-4f40-9327-049432d3804c',
    'Spam',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'AoX3EMzVXCNBdCNvboc7yGM4gsr3wcKd7hGsZ4yXcydU',
    'solana',
    '{"label": "Spam", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 5, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'dc340ef7-3dce-4f1b-94a0-e5c60dc9790f',
    'Phoenix',
    'ACCOUNT',
    'DEX',
    'arkham',
    'FbonD3DrpzRweh2Z65EVjp5wJvVnFrv89RAvp3XvtWZE',
    'solana',
    '{"label": "Pool", "entity": "Phoenix", "entity_type": "dex", "entity_website": "https://www.phoenix.trade", "seen_as": ["to_owner", "to"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '8db926a0-e699-480a-86b4-0836507d42ad',
    'ZeroFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    '8cjeuVV3KQ9k8RqW1JUyCfey2TDAhuo7f4hPDMeGfxv',
    'solana',
    '{"label": "Vault", "entity": "ZeroFi", "entity_type": "dex", "entity_website": "", "seen_as": ["from", "from_owner"], "transactions": 6, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '4a9d1c91-5563-46b5-bf26-5d7848d392a8',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    'DB3sUCP2H4icbeKmK6yb6nUxU5ogbcRHtGuq7W2RoRwW',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["to_owner", "from_owner"], "transactions": 24, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9cfba120-8cf4-4dac-82c8-a2e647802389',
    'ZeroFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    '9MkixYmjT2UbMgnNnPBTYkRjzdmi4zP1jkMdCkR89L67',
    'solana',
    '{"label": "Vault", "entity": "ZeroFi", "entity_type": "dex", "entity_website": "", "seen_as": ["to_owner", "to"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '1df96cff-401e-4f36-9a62-77a1dad03168',
    'Phoenix',
    'ACCOUNT',
    'DEX',
    'arkham',
    '5vkFwKVxAmZWgQ2b4xYJBdBzjkFvPxSCTdLeEs48BsGf',
    'solana',
    '{"label": "Pool", "entity": "Phoenix", "entity_type": "dex", "entity_website": "https://www.phoenix.trade", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd0aefd3b-9cd7-4b12-bf7e-4620266142c9',
    'SolFi (Ellipsis Labs) ',
    'ACCOUNT',
    'DEX',
    'arkham',
    'CRo8DBwrmd97DJfAnvCv96tZPL5Mktf2NZy2ZnhDer1A',
    'solana',
    '{"label": "", "entity": "SolFi (Ellipsis Labs) ", "entity_type": "dex", "entity_website": "", "seen_as": ["from"], "transactions": 26, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '17ee7351-87c3-4487-be3d-bcfbf3b196a0',
    'SolFi (Ellipsis Labs) ',
    'ACCOUNT',
    'DEX',
    'arkham',
    '65ZHSArs5XxPseKQbB1B4r16vDxMWnCxHMzogDAqiDUc',
    'solana',
    '{"label": "", "entity": "SolFi (Ellipsis Labs) ", "entity_type": "dex", "entity_website": "", "seen_as": ["to_owner", "from_owner"], "transactions": 52, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '8110f3db-fe0f-436b-adca-978266a5e823',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '3ScMRoFWtT2AfyXyV9DpwQTGQQmbLAdMv93nHUK1Lgcc',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 25, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'dab32a41-999f-48ce-97b2-677fef7ac932',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '3v2am7LrJD3Vc3XN6b6gH8whQqXbR3u2La3N4BdCzxu3',
    'solana',
    '{"label": "Market", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 50, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'e4cb102f-c7c6-436f-8275-6b734f48b35f',
    'SolFi (Ellipsis Labs) ',
    'ACCOUNT',
    'DEX',
    'arkham',
    'GhFfLFSprPpfoRaWakPMmJTMJBHuz6C694jYwxy2dAic',
    'solana',
    '{"label": "", "entity": "SolFi (Ellipsis Labs) ", "entity_type": "dex", "entity_website": "", "seen_as": ["to"], "transactions": 26, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '49c19f31-4e04-440e-bdb6-27627630d888',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    'AKaBxaHDdaJEJyQSHNRdLu7yN3JbDDkSG189ssTjSGW8',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["from"], "transactions": 4, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '03634586-3b86-4029-8109-a0976b4f535f',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    'hKgG7iEDRFNsJSwLYqz8ETHuZwzh6qMMLow8VXa8pLm',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["to_owner", "from_owner"], "transactions": 8, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '3d41c71c-c8ac-40dd-893e-23567a369981',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '2rMFRuYiEexJu58ugqRrdzV521yUAaF1gghXHzJ44QuT',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 32, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '4326db2d-9e4c-4ee6-b8f4-23c60cfd6d35',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '9n3dSLrERZQp95dHXywft7xV8D8xnGFLaUHtEhQVaXaC',
    'solana',
    '{"label": "Market", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 64, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '876c6d86-f2b3-4b55-bf30-a061fdc3bd68',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    'GRLhXC9eKoZMLBNQqRnNHg62hc4NM2Wm4amm7Aiz4ts',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["to"], "transactions": 4, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'f91cf87c-180d-4041-8a54-33babd926048',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'DJUdw4dRVk8hq1bn1Uf8twdL9HfZUuLCvP81GaC3F1Ra',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 25, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '8748cb87-c388-46c4-a113-5a2ff8888862',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'CKzYCVH5opbXrC9Zt2g4o8Pee1oaKGPbEDozhWdJqRdg',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 32, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '5c2184c0-25f1-40d2-9f2f-d4b144f186db',
    'ZeroFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    'HWcEXBF7Gu2HnjBPfrSYpUKYrV4bBrkMJRWnb5Qn1zUe',
    'solana',
    '{"label": "Vault", "entity": "ZeroFi", "entity_type": "dex", "entity_website": "", "seen_as": ["to_owner", "to"], "transactions": 4, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'f8832af6-2ca2-44d4-84ac-ad5017f7fd05',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'Bq5KzDV5LrDLdeZnHtzB59ozrjtzywN4K4cuuCh1NwbE',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 17, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9dd8a2df-5200-4fa3-87ed-3ba93b8f9fcb',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'HrvrhPtNq8JEGbi7dhMFuXy1Jms49nZrgC6GLjZ3cPyo',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 34, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'c2580504-4649-472f-9d88-c5941bb8d497',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '8Td9X4Xu4qWUJX6EvQTbLHpeDtBhGWchzFhMB81eFF94',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 17, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '262f6290-733c-4b23-9d88-79961fd7e138',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'F25nyBGmRtMYBC7hw7kqmHWzCkwCzBBGWGpzdg8rHxXV',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 20, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'f37fcec1-712d-44c0-b0e2-0d94384956ac',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'Hxw77h9fEx598afiiZunwHaX3vYu9UskDk9EpPNZp1mG',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 40, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'cb6f4ecb-7540-4757-be04-a388f47cde87',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'AGsWEmKndNhRbSFWtrcDVrsxfoM71j8pVmvGuEwJX8a1',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 19, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '5c1c88e6-e8d6-4b13-9235-e5cfb892e055',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '5Z66YYYaTmmx1R4mATAGLSc8aV4Vfy5tNdJQzk1GP9RF',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 38, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'cbc7d6e2-e497-4287-a86e-697fc2825780',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '2kSYyDFRQpWaouveza4JbyGKBVtd3im8E6wQnPYiwgH9',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 19, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '18e3a5c7-2354-467a-ab26-02b1a404cd9c',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'DLZSeiq2xjikgwcniQB6B89uodkbQHrTcco6mJu9UNuK',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 20, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '8e92fb53-576b-45c6-941a-6d0825805768',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '9xE5nckYaxJ2Bq8gt7xcGRKcUMvHWpxUEAWh8ZU3bppQ',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 22, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '77e2f6a7-65fc-4970-85b9-1449c7d693ec',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '8erNF5u3CHrqZJXtkfY8CjSxFYF1yqHmN8uDbAhk6tWM',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 44, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '72a2f2fe-0b6a-4f0d-aca9-fefcea671455',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'DUF7QvdFv69hx44RSzEZxsjegspRHgKED4YkLhqEkfdG',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 22, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '7a853d65-e8db-42de-9d8f-7d92e601d1da',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    'Cv9St5tDTGwpbG5UVvM6QvFmf3FYSXc14W9BYvQN5wAZ',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["from"], "transactions": 5, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '6331ad4c-b146-4b19-b6df-2ff430046857',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    '6n9VhCwQ7EwK6NqFDjnHPzEk6wZdRBTfh43RFgHQWHuQ',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["to_owner", "from_owner"], "transactions": 10, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '1d1452e8-6e81-46bf-8812-1fafdba16b4c',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    '7Rf8Gu8YemSoGjZT3z1cL5BT9HLbGywcyaz8Mrbhd1MH',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["to"], "transactions": 5, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '6efe736e-4919-4a0e-8e3b-0c2297296ca9',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    '3RWFAQBRkNGq7CMGcTLK3kXDgFTe9jgMeFYqk8nHwcWh',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["to"], "transactions": 23, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'e61d952f-6a50-4e52-b0f3-8df3a3941efd',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    'FksffEqnBRixYGR791Qw2MgdU7zNCpHVFYBL4Fa4qVuH',
    'solana',
    '{"label": "Market", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["to_owner", "from_owner"], "transactions": 46, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '14f686b4-f9d2-4709-a664-69c53cdc3546',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    'C3FzbX9n1YD2dow2dCmEv5uNyyf22Gb3TLAEqGBhw5fY',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["from"], "transactions": 23, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '104eb89d-97f6-4bbe-980d-ed4f9c57d578',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    'ECEPWwZJ1U1Vjsj1X5sUbZYETKMSCjYHuoTMVitCn64t',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["from"], "transactions": 6, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '969e4d05-e971-4613-8baa-f9b2d4faa58c',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    'AvGeFw71N5sNfV97mZ1uNrHg4yfufRicCJUrS9j2ehTX',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["to_owner", "from_owner"], "transactions": 12, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'fa56e5b1-da7b-49f9-9649-4adc40bb97a1',
    'HumidiFi',
    'ACCOUNT',
    'DEX',
    'arkham',
    'FBWtVVvzsRuAAzVX8ua1hden9KmgPrC2rFijuwEn1ngJ',
    'solana',
    '{"label": "", "entity": "HumidiFi", "entity_type": "dex", "entity_website": "", "seen_as": ["to"], "transactions": 6, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '1aae8fa1-6259-4957-9839-f3d0b3dea454',
    'Tessera V',
    'ACCOUNT',
    'DEX',
    'arkham',
    '9t4P5wMwfFkyn92Z7hf463qYKEZf8ERVZsGBEPNp8uJx',
    'solana',
    '{"label": "", "entity": "Tessera V", "entity_type": "dex", "entity_website": "", "seen_as": ["to"], "transactions": 34, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'c1b286ee-4e79-4587-b6e4-25fab5ac6a43',
    'Tessera V',
    'ACCOUNT',
    'DEX',
    'arkham',
    '8ekCy2jHHUbW2yeNGFWYJT9Hm9FW7SvZcZK66dSZCDiF',
    'solana',
    '{"label": "", "entity": "Tessera V", "entity_type": "dex", "entity_website": "", "seen_as": ["to_owner", "from_owner"], "transactions": 68, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'af8b78af-7a23-4cdb-b04a-a354e9a0aae3',
    'Tessera V',
    'ACCOUNT',
    'DEX',
    'arkham',
    '5pVN5XZB8cYBjNLFrsBCPWkCQBan5K5Mq2dWGzwPgGJV',
    'solana',
    '{"label": "", "entity": "Tessera V", "entity_type": "dex", "entity_website": "", "seen_as": ["from"], "transactions": 34, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '50bd0e85-b08c-4b30-b7a3-2633b38ad593',
    'Spam',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'FLipG5QHjZe1H12f6rr5LCnrmqjhwuBTBp78GwzxnwkR',
    'solana',
    '{"label": "Spam", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 41, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '2b27c752-d146-4291-ae3b-41eef86787c9',
    'Spam',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'FLipgewPwNeqvwPFW3CvMTLpHTvuX7BQoXC6xhrWiCR3',
    'solana',
    '{"label": "Spam", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 42, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'fd60760a-67dd-4eff-ae4f-0f33f3b1e150',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '7xrEYrFAdU8MARhPZrAUVEBr6F2FFuqRhKn32QqJT1D7',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 17, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'b5199a89-7a49-4ab0-b7fd-c0dcc4f0da48',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '7u3wk63dbFfN6WUdxpJ6SDNMwDixK1ti2J3Q21ws5Vxs',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 34, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '1fd1de3c-1bd5-4878-8e0b-80017721ba32',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'Gd65fcsrL5pTHwJfTDukxJ49eMgZfonnVXrBsvB1JcrT',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 6, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '26fed1bd-bf8b-41e2-805c-f5b641e2f8b8',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '6Szb7hmSEhPBzUYsSrBBCSq6xm2dWKqaf9ef4gDA2ogf',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 12, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '0a5d53af-d80b-4cbc-a93a-7c77e368efc1',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'CZTNRTq6Pt5pjPvd8ybTy2PCFZUZs4cCRhCRbzx9ftAS',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 17, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'e11a1360-4188-42f9-9d31-d9582dc24b89',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'J8dU2JVbqpyW1YFjGANNtyLLsRMXmnbc99hfvQpP4UsM',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 6, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '96aac6bc-0368-4a9a-bfb7-9a1b7eca800a',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '9Jgp8NpqEDFd5d3RQPfuRY7gMgRFByTNFmi68Ph1yvVb',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 6, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '57fcec55-8ad3-4f44-b899-89e1a6188e54',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '2AXXcN6oN9bBT5owwmTH53C7QHUXvhLeu718Kqt8rvY2',
    'solana',
    '{"label": "Market", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 12, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '25ba815f-89c9-4545-b6ac-3e1d7e2c4128',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'CG5uQCcfSHhpSAfxDPPZADQeroCiZ5khtgCZxnfG15UH',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'a371a5be-1792-48c4-a9af-00b96744e109',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '2ntusSb3dL7LBuTys6wG9pAyB3hWvaei1oa2MucX3Pct',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '4b060a4d-af7e-4656-8875-ebbff609d896',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'Be1CFyoPAr8aBGxpvCPD2LD21hdz2vjYNq8EcypnmgGD',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 6, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'e60c2469-aa13-42b3-b3e4-b232b469876f',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '7NCqFU2p8jiTozNWbbtBvyVCCvQYQXruTkGmphrSXGvR',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '5c8bbdb2-99a8-486f-9cf8-415f1cd4c5a4',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '8aZRGcC2onkT61iYCcUtU2z4yeS4S18UFxi5SMyFF1Gq',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '4c22cf47-68a1-41dc-8fd6-3a4a21cc281b',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    'BCJtr7zCmbYqEovXcGZvyJRQcw8RfQFSWCaG3PxrMypH',
    'solana',
    '{"label": "Market", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '6607a3c8-c94f-40aa-95fe-b5397f45e745',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '8tfJVFdcogGMmvW1RA1kDZey2BjwdCznF3MD4Pcxi9xn',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '81de0923-21e4-45e8-8b77-fb1cd8435530',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'Hp53XEtt4S8SvPCXarsLSdGfZBuUr5mMmZmX2DRNXQKp',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '25a05b29-085e-4d08-ae7e-2fa3238eaf84',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'F7tcS67EfP4bBJhWLxCk6ZmPVcsmPnJvPLQcDw5eeR67',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '4d30bbd2-af28-4291-ba45-fcdfff56afba',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '5KEhF6JrDfnaWD2XfE4LkTKmEFKzf3Kmagc6AzofAv4j',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'b8bf1e1e-5496-4b96-aad1-ac7f47b2e309',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '5Y9X3KpMsTAVGbPKq4syuWreUAUCdKczsmGBY8GJzav4',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'ef4e340a-88a6-4f91-a90c-b2f1f1d26efb',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'AmXR6YeshKfnx23gQpJkktUXoGb7cAXi5hWk3w2pw1a3',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '1fec4c27-b138-4583-b339-c4283829d70f',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '8SfmZQUzNi3LY4gTLmYmRRNvKZ1wrnjmBipkwXKyjb2w',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'caed89ab-f046-4c16-8042-aaff86d758e6',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'DBGz35qnsRkEJgFshEpKvdVHxxAvcLEUy2w3xPxNw8xh',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'ccd77c48-06aa-455f-a8f5-29f8fbbd41b2',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'FZ8MJvdTPbp8juhtFCCzb7LsKunhexgzShGQ59SUJkNL',
    'solana',
    '{"label": "Market", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 4, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'a2dbca79-dd35-4353-a1f4-8e479ffcb777',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '6UDR4oYk1F992GUsn3iMJcihWBEnxEUJBv5bHerTpTWE',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd2542f82-0e2a-49ef-846f-59dd9de8047e',
    'Phoenix',
    'ACCOUNT',
    'DEX',
    'arkham',
    '9yFWDDFU6wQdmrfpg1Qvt1UkG2HHtYbfnFFQmW4Vb4Y4',
    'solana',
    '{"label": "Pool", "entity": "Phoenix", "entity_type": "dex", "entity_website": "https://www.phoenix.trade", "seen_as": ["to_owner", "to"], "transactions": 22, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'cf145f71-20a0-4945-9d97-4419bb74ef2d',
    'Phoenix',
    'ACCOUNT',
    'DEX',
    'arkham',
    '2YUpvqq6Epf45RW7p7jqzoj6GAwjNZ7msHyH6uB8qELz',
    'solana',
    '{"label": "Pool", "entity": "Phoenix", "entity_type": "dex", "entity_website": "https://www.phoenix.trade", "seen_as": ["from", "from_owner"], "transactions": 22, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'c4bae9dd-2e5c-4475-8abf-195b473175c9',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'Em6rHi68trYgBFyJ5261A2nhwuQWfLcirgzZZYoRcrkX',
    'solana',
    '{"label": "", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 5, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd7abcf19-7baa-4354-b7c8-76041633e5e4',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '5Q544fKrFoe6tsEbD7S8EmxGTJYAKtTVhAW5Q5pge4j1',
    'solana',
    '{"label": "Authority V4", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 24, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd2bd918c-1dd0-46b2-a6bc-523964b056fe',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'FdmKUE4UMiJYFK5ogCngHzShuVKrFXBamPWcewDr31th',
    'solana',
    '{"label": "", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 5, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '1c49a6c5-fad6-4e8b-8787-888d28573a15',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '3mEFzHsJyu2Cpjrz6zPmTzP7uoLFj9SbbecGVzzkL1mJ',
    'solana',
    '{"label": "", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 5, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '8a4c1c27-6004-4fe0-99fb-824426561ca7',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'Eqrhxd7bDUCH3MepKmdVkgwazXRzY6iHhEoBpY7yAohk',
    'solana',
    '{"label": "", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 5, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '054b4d1d-2c07-4196-ad55-09a3336b0b9b',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '9RK1iWEDStZusZrWAnrY37vCY97FQPiE2Ai4fwwwad7E',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 18, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'f0a2ce21-acb0-4547-9b75-53c45b06952b',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '9c2gpwiZ13T9gYPPEMTNGtzKuSN98anSQF8kF2bA9Vxm',
    'solana',
    '{"label": "Market", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 36, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'ea7880df-7aa1-43e9-85fe-6a08ee9a9685',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '4WHjxiJ36PCQJpkhqFfhuCt4zEWhJsu23DGSqJrA2is5',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 18, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'b5b437d4-c33b-40f0-bb0c-01b34d962117',
    'pump.fun',
    'ACCOUNT',
    'OTHER',
    'arkham',
    '3mz2krBYbGuGdqjRytX53WZqWmG7ECBJvwnTxzni5KTm',
    'solana',
    '{"label": "PumpSwap Pool", "entity": "pump.fun", "entity_type": "meme", "entity_website": "https://pump.fun", "seen_as": ["from"], "transactions": 18, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'dc7bd8bc-8433-4bbb-ad38-b541beed2ace',
    'pump.fun',
    'ACCOUNT',
    'OTHER',
    'arkham',
    '4gBdoceUxqqcyzgAqkN3wC5FivB34FwFJvTvgdUf6vLz',
    'solana',
    '{"label": "PumpSwap Market", "entity": "pump.fun", "entity_type": "meme", "entity_website": "https://pump.fun", "seen_as": ["to_owner", "from_owner"], "transactions": 36, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'b8a23eda-2620-4c3f-921b-0488ac374ba2',
    'pump.fun',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'HR7Sajf5H8QGPv3nVHB4GH9HyG9QMBzy7PGekYTSiX2R',
    'solana',
    '{"label": "PumpSwap Pool", "entity": "pump.fun", "entity_type": "meme", "entity_website": "https://pump.fun", "seen_as": ["to"], "transactions": 18, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd3ecc1dd-c9e4-4b7f-8f7f-5180e599d786',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'D8NbJ2RJrm9YjphCSDhMq31B8EjRxZGRwQk3fSghqpqb',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 9, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '823730c2-3f5a-41cc-810e-6c9d5136e6b2',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'CwHuXNNkj5inuj2ZXaU1DtjA5Nxfoiy4nNoc1PQQJxTR',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 18, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '53ffec8a-fa3b-4f3e-ba5d-8235ed179a4b',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'CjfVNjQPcnZkKWJ8GERFAv8NrqnKJbv5iYbVuf2gyMaa',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 9, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'ae963a38-fc8d-420e-b8ff-32d0a79fbaab',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '855KJcKuAaWTuuHV3UKbbJ5S3Ba8WucP2baNggPegJwo',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 13, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '87791a41-a72c-499d-bde3-7bfa13b93e8e',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '3nNg189ewAxiNeRt3hHuMzTrL6hpwUZ7zXUWTcQhTojq',
    'solana',
    '{"label": "Market", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 26, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'c71836ae-dec3-4007-ac22-d7b0fa7f1b4a',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'GcDNrP4yuNLiZw6eWiCcPJr3WzksRJa5si6kuNpG2Bir',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 13, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'fe1bcdfe-f07a-4a70-a4a7-97371ab8a8a8',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '4EkBsHsozuspkbeotuGH1hGPd8E9BfwWHTNhw8WvmWK9',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to"], "transactions": 13, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '6de9810d-634f-4916-8891-d7b2533ab5ac',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    '2i35yzeYxV5PFjvMNhZYQd6pH8PRXrCQYiv7tUYKXd6C',
    'solana',
    '{"label": "Market", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["to_owner", "from_owner"], "transactions": 26, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '4592f2f4-ba37-43cd-9ae6-bc88fc679b80',
    'Meteora (Prev. Mercurial)',
    'ACCOUNT',
    'DEX',
    'arkham',
    'DihxLpe8z8UyTs5vv9JZGoyQTsUE1moLDtUFr2rusfzh',
    'solana',
    '{"label": "Pool", "entity": "Meteora (Prev. Mercurial)", "entity_type": "dex", "entity_website": "https://www.meteora.ag", "seen_as": ["from"], "transactions": 13, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9461717d-0cf3-468f-bb44-bbb0a38d8da5',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '3NR6qDHq4dvFfXQhsMLCcPmDji871VhRC8DE9JN536Ts',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 9, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '8d4ae93b-d12e-41a6-ae59-c850d77447d4',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'G4LTmHVnARsAmjDYAVukjPoMwae5AVhwWdWpHCjhJcqc',
    'solana',
    '{"label": "Market", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 18, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'f80b8661-cf29-410a-8149-49209e1268b2',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '72GWhribRpj1y2NDGrte4SZJELR7myVgifZNh2v7qZyw',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 9, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'ce2cf70d-1608-4a91-bdce-79de2156fbaf',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '4sD4abKufUZwSk9uCZvNHwxZVRXSNVYWJKn2afBscBvr',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 16, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'e3cb6fd4-de3b-4f30-8729-e1e5aaf2fb35',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'BpzGNsHoSdPkoANBNkrw6syqqLLPX6j38FZg6rJ1QLJ',
    'solana',
    '{"label": "Market", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 32, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '761440b2-a494-48e9-9e4a-fe1dd0acd0a3',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'DksQSfTmkUzeaMBFRciFXSC8yqENwZNsKaL57v65aSVa',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 16, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '103c391b-6914-4f11-badf-a97acdc357d3',
    'Byreal',
    'ACCOUNT',
    'DEX',
    'arkham',
    'BSK4amfwjwvXNQdUKTbsY4oucSRwG4KDhW6aawEzDH8F',
    'solana',
    '{"label": "", "entity": "Byreal", "entity_type": "dex", "entity_website": "https://www.byreal.io", "seen_as": ["from"], "transactions": 16, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '5e7d52e8-268a-4623-87b8-3ba02537a614',
    'Byreal',
    'ACCOUNT',
    'DEX',
    'arkham',
    'GW5JWS9qzUrwDBdatxawsagWqZC8776xQAx4FdHp5wzn',
    'solana',
    '{"label": "", "entity": "Byreal", "entity_type": "dex", "entity_website": "https://www.byreal.io", "seen_as": ["to_owner", "from_owner"], "transactions": 32, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'ea1f6b51-c961-47f9-a67f-b40593dad957',
    'Byreal',
    'ACCOUNT',
    'DEX',
    'arkham',
    'BWTNpRy6Yfj3kFQ3PD2n9rjB2977E9iUJsoEvjCkaSsa',
    'solana',
    '{"label": "", "entity": "Byreal", "entity_type": "dex", "entity_website": "https://www.byreal.io", "seen_as": ["to"], "transactions": 16, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '11cb89c0-f1a5-4ee3-9f3b-dddefb9408cf',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'BhNdEGJef9jSqT1iCEkFZ2bYZCdpC1vuiWtqDt87vBVp',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '940db0ce-3df9-4d8d-a129-9f9ea5e250c3',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '4HqAjFKuQX7tnXEkxsjGQha3G4bcgER8qPXRahn9gj8F',
    'solana',
    '{"label": "", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '6b24ef61-9498-4f28-8b8d-ae6f248061bb',
    'PancakeSwap',
    'ACCOUNT',
    'DEX',
    'arkham',
    '8JL1ZnyMvd48AqF9YTCE4UnEV8dDydU2cYQSa6bzykYP',
    'solana',
    '{"label": "Pool", "entity": "PancakeSwap", "entity_type": "dex", "entity_website": "https://pancakeswap.finance/", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '893a4e89-ad02-4608-b6e2-a6c98ea2259c',
    'PancakeSwap',
    'ACCOUNT',
    'DEX',
    'arkham',
    '4QU2NpRaqmKMvPSwVKQDeW4V6JFEKJdkzbzdauumD9qN',
    'solana',
    '{"label": "Market", "entity": "PancakeSwap", "entity_type": "dex", "entity_website": "https://pancakeswap.finance/", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '95a86637-7b09-496b-8ea6-419cda44ab1b',
    'PancakeSwap',
    'ACCOUNT',
    'DEX',
    'arkham',
    'FVDSv2aymcXu5ubgFePqPmp24nrKiwpUFc21b2Kqh6gC',
    'solana',
    '{"label": "Pool", "entity": "PancakeSwap", "entity_type": "dex", "entity_website": "https://pancakeswap.finance/", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '3532dd1f-bc4a-4bcd-bcde-11927472ed7f',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'GtDzTPATXEuGHrAb4seoW7HR9PkJMDxkPXwLWoqEkGNf',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '7742a14f-a168-49a0-8a30-bdeb51b83326',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'JVoPtWWDsRcLvQosu5fWc2CaNF6jEtJzbxdPtcEuvZo',
    'solana',
    '{"label": "Market", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'a9bc5512-d85a-4b84-b09f-009607a5baf7',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '7oYCy5ax9ss15GQTKR9Zn2SRHvPnfcBg3CqARqfXTXPv',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '67d16f6c-6566-4892-b480-a11c654a97b6',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '4UVvSVdeth9mxpPe4nwwZseXPd2bqqDm4xVaJSve3DXw',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '3ffce0ea-d396-49d3-9932-c44297651bb8',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    'AFz1RoY6NfapWZUZ4VhjaKpaE54RYH3f2gRyeF4NP5Cj',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '36ecdc24-a776-4ad0-bb99-94238cabeeca',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '2uoKbPEidR7KAMYtY4x7xdkHXWqYib5k4CutJauSL3Mc',
    'solana',
    '{"label": "Market", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd6a21a2d-0d11-4677-b51f-aa29939c1353',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'HKqKeYGhZYShJ5fYwK4o33XDuvW3SqviSdbXfoyorsKd',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '159bceea-cf53-468f-9fbf-54abc31b7348',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '5cerU1uk6iPzndEK8AZguamz52e75am4NRXWrL9C19Bw',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'fa2ec1ba-6e2d-465c-9f23-cf027476e78c',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'AVZgewZzC8AQRCeXJTSnzQof25Y4R77tma59Htp5w245',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'cb838fbe-e944-499d-945e-a41bb9a48577',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    'G2FiE1yn9N9ZJx5e1E2LxxMnHvb1H3hCuHLPfKJ98smA',
    'solana',
    '{"label": "Market", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '8ba22714-ad5d-42ac-9446-8eb43aa7e4b4',
    'Orca',
    'ACCOUNT',
    'DEX',
    'arkham',
    '7fku98xvSRXusRHWUh7vEvRRjCq2akzBinipKsQPXg9u',
    'solana',
    '{"label": "Pool", "entity": "Orca", "entity_type": "dex", "entity_website": "https://www.orca.so", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '657c84b1-db4b-457a-abaf-c1dd73ca440f',
    'Raydium',
    'ACCOUNT',
    'DEX',
    'arkham',
    '6HrrQEWJ6atWo1dYV7zvSock7amZ1HC8M64RW1nB55XY',
    'solana',
    '{"label": "Pool", "entity": "Raydium", "entity_type": "dex", "entity_website": "https://raydium.io", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '46b290f9-ab17-45cd-a06e-fb6f12b472bb',
    'Byreal',
    'ACCOUNT',
    'DEX',
    'arkham',
    '3DbStN7JQ7XJJDNhSk8c7NPX2WX5qMtUFFqudjaFjuSU',
    'solana',
    '{"label": "", "entity": "Byreal", "entity_type": "dex", "entity_website": "https://www.byreal.io", "seen_as": ["to_owner", "from_owner"], "transactions": 8, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '5f9cb80e-7339-4ff0-aead-f05628dd0d16',
    'Jupiter',
    'ACCOUNT',
    'OTHER',
    'arkham',
    '3YqCSaNuj9HPEpcfrgx2M9N8w4dNNkHssEbSTDScKtsZ',
    'solana',
    '{"label": "", "entity": "Jupiter", "entity_type": "dex-aggregator", "entity_website": "https://jup.ag", "seen_as": ["to"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '552c4177-52fd-46f0-a0ed-5847b24376db',
    'Jupiter',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'CapuXNQoDviLvU1PxFiizLgPNQCxrsag1uMeyk6zLVps',
    'solana',
    '{"label": "Aggregator Authority", "entity": "Jupiter", "entity_type": "dex-aggregator", "entity_website": "https://jup.ag", "seen_as": ["to_owner", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '95193c15-04f2-4efd-a0b3-56a846ed84b0',
    'Jupiter',
    'ACCOUNT',
    'OTHER',
    'arkham',
    '91bUbswo6Di8235jAPwim1At4cPZLbG2pkpneyqKg4NQ',
    'solana',
    '{"label": "", "entity": "Jupiter", "entity_type": "dex-aggregator", "entity_website": "https://jup.ag", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '7665fd01-1e24-46f1-b478-bf7270c04fbc',
    '"cointool_" on Pump.fun',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'FEG5LbNmeRpU4BMCEz8HA7X8iTxWrGrgEskBPRtjPwmL',
    'solana',
    '{"label": "\"cointool_\" on Pump.fun", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["to"], "transactions": 3, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '0c3f0d70-1fd1-452c-b281-4a672ae3e185',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'FwrAabr7WXxbBE4SgAxcYyHaXE6jAZfB15n9LJzWXL8D',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'a6ef0990-d78b-4474-8005-560e7559632a',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'Gm431Lp7aDAFGWTzt8ZgYje5eLCaiKVe6nsicQiHUJfE',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9effacd1-da4b-452a-ba9e-5a8111f1cd5d',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'DLfKfy1cbd9oPxnCtDB9QmGBQqEp9Kb1FWLGktzak4ZM',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from", "from_owner"], "transactions": 6, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'abe77e61-84fa-47df-8495-1d2ee2874734',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'FDpmazUZ6gp6Xy4Du4xtom5jX13SvWdDsS7REvk4g3sg',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '8f232693-74e7-403a-8f97-822581f12654',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'DCoFQbviAbWyWZ5BeAHcUVwTYSYjRAG2EPWQEDHDX5NW',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'a0afa1b9-13e4-4467-911b-64319b135b08',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'FigyEAbfJy8dGMEJ1oczuqX8118Sp1qStgSZLPJ4SSUK',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '675ed93b-8b4f-46e2-88e7-4c5742d139b3',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'BUZZjbBZRdEZoVmSfPRUTDDsyA55fhnkixxYCoUCWYVH',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '125833b0-689b-44d6-96dc-8e1acd63829c',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'EAFc6r8j3gTvvWvMBz3GQhF6Gexft8xheYFCEsCL7RCy',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '919270d2-c505-4b19-8168-99fc0c5c0ef4',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'EypuTfaqLzXMo4qGC6DFnkNbkMuyAg3AudsR71c5RThr',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '3c1ad706-bfa3-47f1-a837-557d755a2e59',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    '95GTLW9V3hhX5jWykAFfSmcwej68T7jNn4ihgyKy1NuU',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '2006846e-722e-4855-9acb-4aa7b5311ea7',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'BmX9dfmtkdbJyeVTjpADoiGKy9L6j4Vo4rbVMKNCiNWs',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'a2dcb914-703e-43d6-beba-3f813ac8b736',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'H15TjWHyYZ3YHf3yo3aue5iKpMkMY1B1akjZ4YKS7ZCa',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from", "from_owner"], "transactions": 4, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '56bd9a27-10a9-4089-8d99-efde11f7e49e',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'AXwXEVzwds32GKFzd3Ck5k6sDAckdW7rmGXXsqW5Qtda',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'afd68748-d6c0-4194-826b-fa750da655eb',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'DVMboeaZPcgwj2CLGjQxn8PHMpovQfA3oNgSypLTP2HM',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '7f586fba-bcf7-4702-8391-c9c4c07ef5fa',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'Egsoy5QBAdwiLUgabpn3NctxA1LRn7UwJo57AyT7k2fM',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '6a7a3005-a8ad-4e5b-80d9-44ff20a7bd99',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'BkJbee7mfsd4Xj9ejyREx1g1hcBXg98y2ugEJnA6XXcK',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '29a73228-44bb-442a-9af9-cdcd74fefe7b',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'JAfrreJBER6m1f3dXgMQHXbF5Ci3QyBsvTUQkgAxXE8s',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'acde75ac-c794-42dc-9dc7-356e50a14dd1',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    '2Wg87Er4etVqjda5ePiL4a2ZjCDg6F36fzyKguzcdKeR',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd5222ab9-5813-4c28-ad2c-fa839d9653f3',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    '2uUis58HaH7njBtf7uGiqwPnH5HfM5NnqKjzEgffcyoc',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '8dd704f4-d799-4319-a080-89c1f1dee19e',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'ApZYUCnZFo5UKWQcvp2W5xNJW9PMZKrS2WkisDiVm2CE',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '85f4b65d-66a2-4fb0-904f-9d08140dbe09',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'Ac2VvFjzgsVhBpQyTe3FjiSnxd96PwW9HQzPHrK4eEED',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'c1b749fd-07ab-4625-a8af-6c865bac2a8a',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'G73P83eRTVKd5wBN3MLisUXbcaWDvXRSJf7zdgWNiGhY',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '4dd3e135-1621-4317-8a6c-7fe1a3a7a96a',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '4CJ2ru3p47WJsJfKpW74jMGbD3NnoH3rYtdC6iR3FH8m',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '6365b2f2-766b-46c5-bc8f-7d24c81bb785',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    '2k1Q4ExpvztQhLvtvQAop4gHZQm5Ws2cUQCuKywDg6gx',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '0abab45e-6efc-43c8-a994-9f995d172af0',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'AvwWmKf1FcBbnhHEA2ECqxi2VQcJWdnAogYVTRoYc3Vq',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '96d5a93d-d946-4e33-9e07-939e380708f7',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'GzmKsH7SbaAMjRRSQBp9BifjuVCbw1oPfbf9HVFZbq9L',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'fbb0fc23-6316-4f79-9921-8702057c99bb',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'AfecmdgV7TQhCAstq5x1KUoNauFXMnAv7LwcvUHXWxtT',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '1d72558c-c7c9-4b15-ba79-836c740a411c',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'FcLjuYdbEg4FCZon6Xoo9bD5WuKu7SFbTLvmpeg3BYAp',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'f907fdfa-30a8-438f-b2be-b0cee111d7fa',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'C6XMNUnBrT65oFi6sGKnuXpzumd76oRdGTc9ZbrudHax',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '959ee039-10da-4da0-bb21-a7bc343d5bd6',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'JBNKvFeC53r87fTBE7bRGZ9r1z5i6kws7m6VUXr1ZVUw',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'b6bbaeae-7827-4918-b518-9171167d58bb',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'D5fJoGew9BLJWcW6QXMMCtV7UTXpe6PhAgBcM5R1Yu4Z',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '4e0287f0-9180-4853-a4b1-c156d7b9a1d1',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '8A4PTpL7vZbp2W6zW3A6VigUrYK9PxoCv9JczDNG4Vgd',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9fd3f7c5-7959-47c9-9c7b-d1273d1cbb0c',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'GvGLucinAujeSHFbhRpBLzXP8PReocgs8FVX8JRhikwQ',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'c9efa470-4d04-4de8-86d5-7b0a605ed40b',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '7MPaj12HJrKCsgWTryR74NU1ofiERDst7gomPTNf5wuB',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd8b646cb-f6c8-46c4-9308-e0553121ab2c',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'FX4SmTiqddZ8j8RHa3Tm6rEf2HT1vYexVzfwWhzfzRD4',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '5f439c87-1f92-4788-ab30-ac66dd803e71',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'G9HuxkpDPaVNVtwfRBFfR72B2UV2NZ7b76DSdiGEZzeV',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '894a09fd-50b7-402d-9a89-defababa3fac',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'rGwS4qpCnMX77pH7LdmEFZNQwQZGdGzAYZNVAbD2XKS',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 3, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd44d2895-5241-4abe-acc6-8dec587fd8bb',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '2Hj7kiJT6tf8oUmev4CofFtpKppnoEiErzXGdB8AGbAJ',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'f34efba1-9253-4604-990a-155cb92ebb7f',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'FwCqDisrUywjWWAxG39uq9SxrYiQfTYrNChrCp28x2nX',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'e666b5a3-34c3-4c0f-a4f2-1a083dbae848',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '7eTN5ztspKXRDzSftkaXriuKPCdHBZdwcciBDTRe26CM',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '68452553-7bdc-483d-af11-6e17b86c7c6e',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'GREXKjA4QL8ss2qTrZPLve1d3v3YUANTsw6ZdvmZP2wd',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '91a6c56c-6f27-4d76-a370-8cab177ef175',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'FuEKCLhXvcLM6N6vXSstyW2wtaeRCwxdbomjH7Z5mGex',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '3bedb587-cdf5-4955-9b8f-a99f5c40bc30',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    '6xFVRhwdcpggxDbt6UhyqoqYh9QiQMvuQFNgi2LsRgBp',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '245b3e9d-9f51-4072-9319-7fa568338790',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    '9KYMFX54Fx7gRBbT6GD1PttTRzinWVGMpQMEXaNESuTc',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd7156bdd-41e1-4e3d-9c57-a98885218a38',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'HrPuk7pobcxTTSp9iJHYFt4JwJ6XbcxXKLpPYamCjWaU',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '97ad66bf-ce3d-4202-97b2-9592e8d16a42',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    'A3f6VisF2a555jozWQyoBEYSafLgMCKv9dyMjwSrAD39',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'eeee0632-2cf9-42cc-863a-314a7882f8c2',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '3F4aAyqAGDJTuEg6GyNGppWneMhc1nLPFYViz6Tg9wuS',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'b373c88c-bf5a-41fd-9e4d-376fa6bfdf2d',
    'Upbit Deposit',
    'ACCOUNT',
    'OTHER',
    'arkham',
    '8jij9iCMnNh1eytqr4nEUYy8rPTv13SDSeEadi6uCVfa',
    'solana',
    '{"label": "Upbit Deposit", "entity": "", "entity_type": "", "entity_website": "", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '7aef8119-39d7-42d2-a378-0346755bf59b',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'HxodVQpogHbJ5o3iXsLuUvEpW6921NsZFjpVdn3hD45Y',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'ecf1eb24-66de-4c7d-8dba-07d1d33776bb',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'BNyrVkK1PcoaNh6oPB6JNfGo4KVmyTffWVHrLR9NUbhw',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd63e5f58-5d4e-4809-972a-8bfafc39715c',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'G8dczEHraRNTmiHZTnLdarcrVh4qcRYjqzCt8yfzVwCW',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '072a66af-53d1-4949-802e-f4c12ee0d7fb',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '8bQPGbtrunVibgZbcgJw989RNiXAoYdNtLiujbbB2kRX',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '5a592e6d-6cd7-4ff3-b0fc-ef8568a99026',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '8A9YX9SxyRzUynYcAMtCmovpVrkxEaSgi9qe7pXRSd7u',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '6d6a7575-f31e-4585-8e72-78ffe8299a73',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'Fpt5X536ovnkDNWHehtBmQTR57fiJGoFcNbKHJgNQiTK',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '6cb29122-cf03-48cd-86c9-766f8dd4ee94',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'DHZqB3WJRGWHkXqWGsw8FtkzUiB8NWEK8K9CobkSwWDw',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'b3be0dbf-ce60-4121-b24e-42f77a364a6f',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'AYbCrhgrPzM5kZCAnbNTYZnuGL5vmzBxzKN4hzaixrNE',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'b10e3e82-d3ce-43f6-9563-55090a1a5bd5',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '4fmfBCgMcTTS4TwSLfpQt87bekJypp863euatzcetNAa',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '0527bf51-9cc7-4e39-8186-8062a24f8dae',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'GENDRqu7Ev7HmQviAW5vbhNGeDWefWG2sADcTyNR2Um3',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'e57bddce-ad3f-43df-84a6-4b3113083e1e',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'DAoDXdd8zkBL2F1dcXANQFViRwjv5Ucmjz89f7e1kw4A',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '26462ba3-1beb-4e39-8c76-83e1a679ab7b',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '4uvZv2g6ZfRre6VLNCsLyu7GMZ7GAYEjoVv2wCDfx2f4',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '23c7598b-2cc0-42fe-8849-1a299ba96d4e',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'CExPvJJ9s5pybR96cMcUDHXoxojia7Lci7vSg99Dy515',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '992e0bec-b6b3-49f6-bd50-0b8f4e179487',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'C3nZjiTkjgY84ZpJXpEUhFWt7Xe2teXHewkMrpu8EES3',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd43896ba-333a-4a75-9d38-3c6a7ec21e17',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'AQ4Gf2xRdB3nVPbTG216uCeeUy7mCFx1woGD3v4ZW9CC',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '30ea6ceb-7660-417e-8f4d-971eebfcf48e',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '3upGhmciwPBbE3KdfgUup1XACgjiZZ4YPMeK3vmq51T2',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'de1f2ff7-dc33-4e2b-8dae-78d2c96272bc',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '5fHmDxde1b6MsCofCWVwGqGkXobatVM94YVBnbPhQx4o',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '52ac1a53-dde2-4dbe-916a-0cd18d482d47',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'AHEfDw6oBm6bHZuUzXRmLmkKMTxGZttpaUFuEqsxZC2z',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'b0c750ae-2d66-4c48-af36-91cc7dbc4d02',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '9T7SXMzeNhpjehE3q83qzGctPJbf5FwQsK2e2JWwSWA9',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '2891cbfd-6216-4440-8408-f2846caf6faa',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'Fhs2Hds3MNZKPt3g48tZzYH4khbqaop2fpMV5dBSYou2',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '8be5335c-a764-4b63-b9dc-0f25fc667bb4',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '6W1msLLpSwemMcHdyrRperUbJDZsqBruVjzDyBbfyhzA',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '24c6c515-7ead-43b0-bad5-005ab5ab5835',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '5AD1y8BnZbJvNR4MBd8QDE2p5d2aX3uWq8ciCgpWBRh3',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '6e9f7007-f247-4ceb-968a-062f6b093dcc',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '9syztACedkrrSq9GNVDguXh4HH8TgRUB38UwLU7JURuu',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd0cf341f-cff0-4c1d-a1ea-6c8fb3f7d261',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '8tC58LmK4f5stZWiMksUQA414Ak6BGNuuobmdSX1PWhC',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '599c40e7-a114-4d4a-8edd-b2f072db1ef8',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '5yDFdcunBqhBYFve2oueMJn4m71nNJmhEC12kv2VL7qr',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'a0c36786-1ff6-45ac-8eff-82acb31ac269',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'BYLe7wEg6bnZL3bgqTnh8HFzJ4xg2DcVPGeBg3nhvqYV',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'd6ae6edf-29c1-44df-97db-a26eacdcac30',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'BN67uJuFGVYBnssf8GkYLq3m7u2TbBeuBuu9Fz5YvneL',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9fa59fae-0ff7-4b12-b103-f10903e3d116',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '8gzGuURwdUECyJQ4viGJfzJhxwcPWse6HZ2dnBiqTnU1',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'e3badef9-e341-408f-b812-b2fdc4450d32',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '6aGCDGHahjF9uW9qJFJabbyMoEk8STfXgdDpptnUFUcf',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'db268367-1dc6-412f-aece-307fd7ff06db',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'HtjLjkBMivB1n9FRdxeQoVE6oxsySdNZJrHVyZTxBTfM',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '3ec117a0-de95-45cb-aa55-21b4040c26e2',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '49dtr9MTGLuFJNZr5GaTfdsQ1y2VJSjhndn3xyehjMVG',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '7a8b84f5-c17d-4c65-89b6-b586921d1d57',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '2ZsVSdyRypw8K9Wz5917K8gwmMWudnEZ9einzVtGdBpk',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9812b385-7536-490e-8634-88a4052bc966',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '82s3CRh3PwEakgzCTi3ZYK4akVikwgwTFmh8Ps3rYfRj',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '7c3af464-994f-4fa1-b2cd-135ad45e684a',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'BAGa7KzKwqt78arYSY3YDxGRhDtYcLH11SCzey3ni6jG',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '4ff6ed3f-b2dd-48aa-be0a-0bacc265ccd3',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '4mfF9QL8mQDLvE3RvTyGz1Ux68vbY5TZErRE3e764GXc',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '7a58bf33-85cf-4db7-ab4a-37fb214d620d',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '5q1a4aW7v1bxX5XC1XqcLnYxmzUoWQqzkKjKC5mRMUG9',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'cad9f908-4940-4ce1-a80d-5d5f4101942f',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '4nWykzTtXtRVtTQvjFYxmu7egKrKpZMrdXqDgyf2ANhF',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '7f4507c1-be1b-4536-ba28-9d01f19dfd17',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '6Z3wdR1q6MLPqDub7enVZ2NEjf9m7MpnXHnjbXiBNR9t',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'bb2c2cc8-8625-4135-b482-eaae2442074b',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'BV3BwgUGFsnbiTPE44LDvVi3UoFMh1g6u1i1duvLYFjV',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '3aa3a499-0f4a-48f1-94d0-3aa6b04ade03',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '222EXSPFG7o62be9vPZhFMHLnYAeYenyu32wFGTRvVDD',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'f4556170-7691-41a4-923d-a89ecd02017f',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '3w9WHxJkQ2hskRh46UrYFhUkQDLk7nY7Yvs8MtV9t3kN',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from_owner"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '5dd7cce2-0483-4d54-b5f5-98c53beb0d5e',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'EVxxLSuvJ8mYEbQuC8c9mWGxjBaGwAZe1TjmaGhZG9o9',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '3269f53c-0bbf-4825-a2d8-f64feb7cb4dd',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '9v97TuJ4oko7SBAoH6rmPppZn7ohweCtmJ38xZoxXsaD',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '581cd866-2068-4596-8d74-7f18e5e12c1f',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'J4iohzrVaH8hWkae4tQVYuyDDaqZoC6W6Rk3aoydQpJw',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9814a83e-b8b8-4c69-90b1-3ba89a01d139',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '836euAuAeEWdjHFZ87vKhR6n4Vu1V22yMvj1MyzCdVU3',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '611ac133-832b-4386-a8b2-a1851cc3def7',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'EW2PNV4agoVMcRo9KsQuppwDjoaYqxRPSt1h3EDJyF1',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from", "from_owner"], "transactions": 2, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '47340088-fa7d-43c5-ba36-5306115d535a',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '3ZCRVTMYrvgYJA5CBY8sKjNxNZLn75pCkvWpr9SqLMm1',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '76216376-09f8-4f23-ba34-0e035c00b925',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '6VGNcrNuhwCwWZDQoA9QoyJxKtb4FEGLnieScUnLbeKJ',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'f02f1744-5eae-44e6-9974-b9c58c03d03b',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'FfNbZZSMzNvJTwC33NT2fi61vQJ5YUvREfukvVyYTQab',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9c80b246-af1a-414f-acec-03f9596511f2',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'WR87TKyUfMDzGojFvRxq2f1xf7Jcgkvoc7Z2tDVLHdY',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '312fc196-3ee6-49a7-83e1-6f6bb07683b0',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'VkSqidhvaUGxXm9pr86hNaNNs8QgdvpdqeA1pkKuQjp',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '267dbed0-8c37-456c-bb20-6aba4991ed3e',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'FQz71kJA22skWHLkuWcdDKjRZH3sKGLtSprRMwbMfMW5',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '5a8ddea2-4c2b-400d-905e-fa9453116b26',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '2YERiDP8JqbmKDDUhPQtEfWozafQm1cdwi6KrmYo2app',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '1adddd0c-89cd-4975-b723-537613e98b88',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '3jn81xbBK95zf5A1K4jRMzTicWxKM6X8BzYWzhPtFjuF',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '612119e5-8d7b-4f09-9664-7a5b277b246d',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'EUgs4XiNiojcJzjeyTNJPM7kLTtyRsoteSn4etmFB9oK',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9f4bde3e-9e5b-48b0-875d-d1e0937d9e87',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '2kmT6TAgwy2aPt4wtiSmmosyTZ8kVRSXwXxtbgJ8QfLM',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '9a27f979-c9fc-47f4-a3e1-af74db093fed',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '6mearRPb9Bma9Ad9wCKnGtVbTeqDyZQ6PPxDRpBUNdJU',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'caf87b80-d502-4ce9-bfc4-138083469302',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'ExB8m6GpZ7hg8NjSDDoEsg6U4XSvWUVD3wLfTLd51xXY',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '3e532ff5-9312-4c71-b6cc-3e81999e7bd7',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'BJGyq6BDtn4KXrGr1yfBuCXyxToP6CWfA4sYRyDPSEq4',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'ddf36ecd-6e70-4cec-8bf2-58e410030327',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '8jjpnSUhm5UYghznhcdkwwEUFyke6z5TchHEtUUgW8hX',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'f8ec2b51-134d-48c8-8a1c-be969a508b02',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'GKE7UM8kkyNxgLiEAaENCF2LPr4JwYBtBzn1to37VpB1',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '6d0faa73-6b39-4560-a841-0fe828e9d9b9',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'Ahgd7ZczsP6XcWuhsF1Hn7i9W31uHMMPkmffrALL7ers',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    '1f5773bc-eb86-4b84-a97a-15403b2853ee',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'GBmvrqu7awarRom3zYN6q2oEueqv7vFreJABEVyoEa4A',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'bbf80b14-a527-454e-a60b-22e997925988',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    'A5QtrjyeJLZ62HqSZAmiqAboiBJZX3eQbCe4QSLBGXXN',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);

INSERT INTO custom_tags (id, name, type, category, provider, target_id, network, metadata, created_at, updated_at)
VALUES (
    'c5cddd5a-a16f-4552-9385-c071c07be4ec',
    'Upbit',
    'ACCOUNT',
    'CEX',
    'arkham',
    '2nE99H3e9gfbxKaGodnTwixMgZwgTtKg45aoCFwdEfJS',
    'solana',
    '{"label": "Hot Wallet", "entity": "Upbit", "entity_type": "cex", "entity_website": "https://sg.upbit.com", "seen_as": ["from"], "transactions": 1, "source": "Arkham Intelligence", "extracted_date": "2025-11-27"}'::jsonb,
    NOW(),
    NOW()
);
