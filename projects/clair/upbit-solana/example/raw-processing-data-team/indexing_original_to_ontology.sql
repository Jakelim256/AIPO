SELECT
    'graph/solana/mainnet'                                                                    AS graph,
    '.solana'                                                                                 AS network,
    format('%s/%d/%d', t.signature, t.instruction_index, t.sub_instruction_index)             AS _id,
    format('%012d%08d%08d%08d', t.slot_height, t.transaction_index, t.instruction_index,
           t.sub_instruction_index)                                                           AS _sort_order,
    array[]                                                                                   AS from_address_tags,
    array[]                                                                                   AS to_address_tags,
    if(to_token_account = '', to_address, to_token_account)                                   AS to_address,
    'EOA'                                                                                     AS to_is_ca,
    t.signature                                                                               AS transaction_hash,
    t.sub_instruction_index                                                                   AS log_index,
    t.instruction_index                                                                       AS trace_index,
    if(t.mint_address = 'So11111111111111111111111111111111111111111', 'SOL', t.mint_address) AS token_address,
    if(t.mint_address = 'So11111111111111111111111111111111111111111' OR
       t.mint_address = 'So11111111111111111111111111111111111111112', 9, coalesce(m.decimals, 0))         AS decimals,
    COALESCE(cmc.symbol, '')                                                                  AS symbol,
    'USD'                                                                                     AS currency,
    if(from_token_account = '', from_address, from_token_account)                             AS from_address,
    'EOA'                                                                                     AS from_is_ca,
    t.block_timestamp                                                                         AS block_timestamp,
    t.slot_height                                                                             AS block_number,
    t.amount                                                                                  AS "value",
    CASE
        WHEN cmc.price IS NOT NULL AND m.decimals IS NOT NULL
            THEN cmc.price * CAST(t.amount AS DOUBLE) / power(10, m.decimals)
        WHEN cmc.price IS NOT NULL AND (t.mint_address = 'So11111111111111111111111111111111111111111' OR
                                        t.mint_address = 'So11111111111111111111111111111111111111112')
            THEN cmc.price * CAST(t.amount AS DOUBLE) / power(10, 9)
        END                                                                                   AS usd_value,
    cast(NULL as bigint)                                                                                      AS gas_used,
    cast(NULL as bigint)                                                                                      AS gas
FROM
    (
        SELECT *
        FROM
            lake.clair_operation.solana_mainnet_token_transfers
        WHERE
            block_timestamp >= TIMESTAMP '2025-11-26 19:00:00'
    ) t
        LEFT JOIN
    (
        SELECT
            address,
            decimals
        FROM
            lake.clair_operation.solana_mainnet_token_meta
        WHERE
            block_timestamp >= TIMESTAMP '2025-11-26 19:00:00'
        UNION
        SELECT
            token_address,
            decimals
        FROM
            lake.clair_operation.solana_token_decimals_dane
    ) m
    ON t.mint_address = m.address
        LEFT JOIN (
        SELECT *
        FROM
            (
                SELECT *,
                       row_number() over (PARTITION BY cmc_id, chain_id ORDER BY dt DESC) AS rn
                FROM
                    lake.clair_operation.cmc_token_price_1d_sliding_3d_by_max
                WHERE
                    chain_id = '5426'
            )
        WHERE
            rn = 1
    ) cmc
                  ON t.mint_address = cmc.token_address OR
                     (t.mint_address = 'So11111111111111111111111111111111111111111' AND
                      cmc.token_address = 'SOL')
