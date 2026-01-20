---
title: Entity Resolution
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/ontology"
---
# Entity Resolution

## TL;DR

Entity resolution is the process of matching and deduplicating blockchain entities (accounts, transactions) across multiple data sources (Luniverse, Quantexa, external providers).

- **용도**: Merge duplicate entities, enrich with external data
- **핵심 전략**: Deterministic (address/hash match) + Probabilistic (clustering)
- **필수 읽기**: [Entity ID System](../../entity-id-system.md)

⏱️ Reading time: ~10 minutes

---

## Overview

Blockchain entities can appear across multiple sources:
- Luniverse indexed data (Elasticsearch)
- Quantexa entity graphs (PostgreSQL)
- External providers (Chainabuse, Elliptic, etc.)

Entity resolution ensures we **match, merge, and deduplicate** these entities correctly.

---

## Resolution Strategies

### 1. Deterministic Matching

**High-confidence exact matches**:
- `BlockchainAccount`: Match by address + network
- `BlockchainTransferAction`: Match by transactionId + network + subIndex
- `BlockchainTransaction`: Match by transactionId + network

**Implementation**:
```kotlin
// Entity ID system provides deterministic keys
val entityId = EntityIdGenerator.generate(
  type = "BlockchainAccount",
  network = "evm.1",
  identifier = "0x123..."
)
```

📖 [Entity ID System](../../entity-id-system.md)

### 2. Probabilistic Matching

**Fuzzy matching for entities without unique keys**:
- Bitcoin UTXO clustering (co-spend heuristic)
- Name similarity for labeled accounts
- Transaction pattern similarity

**Example: Bitcoin Clustering**
```
Address A, B, C used in same transaction inputs
→ Likely controlled by same entity
→ Merge into cluster with representative address
```

📖 [Bitcoin Clustering Algorithm](../../../blockchain/bitcoin-clustering.md)

---

## Data Sources

### Luniverse (Elasticsearch)
- **Source**: Blockchain indexers
- **Coverage**: High volume, real-time
- **Quality**: Raw data, minimal enrichment

### Quantexa (PostgreSQL)
- **Source**: External entity graph
- **Coverage**: Selected entities
- **Quality**: High enrichment, risk scores

### External Providers
- **Chainabuse**: Risk tags (scam, phishing)
- **Elliptic**: AML compliance tags
- **Custom**: User-defined tags (PostgreSQL)

---

## Conflict Resolution

**When multiple sources provide different data for same entity**:

1. **Trust Hierarchy**: Quantexa > Custom Tags > Luniverse > External
2. **Timestamp Priority**: Newer data wins (for mutable fields)
3. **Merge Strategy**: Combine tags (deduplicate), keep highest risk score

**Example**:
```
Source A: Account "0x123" tagged as "CEX" (Luniverse)
Source B: Account "0x123" tagged as "Binance" (Quantexa)
Result: Account "0x123" tags = ["CEX", "Binance"] (merged)
```

---

## Historical Analysis

📖 [2025-12-18 Quantexa Analysis](../../../others/history/2025-12-18-entity-resolution-quantexa-analysis.md)

Key findings from Quantexa integration analysis:
- Entity graph structure differences
- Schema mapping challenges
- Performance bottlenecks

---

## Implementation Status

**Current Status**:
- ✅ Deterministic matching (Entity ID system)
- ✅ Bitcoin clustering (Co-spend heuristic)
- ⚠️ Probabilistic matching (partial, needs improvement)
- ❌ Quantexa integration (not implemented)

**TODO**:
- [ ] Quantexa entity graph integration
- [ ] Similarity-based account matching
- [ ] Conflict resolution service

---

## Related Documentation

- [Entity ID System](../../entity-id-system.md) - Canonical entity identification
- [Tag Architecture](../../../investigation/tag/architecture.md) - Tag deduplication logic
- [Ontology Schemas](../schemas/schemas.md) - Entity type definitions
- [Entity Resolution PRD](../../../../docs/PRD/to-do/entity-resolution-via-ontology.md) - High-level plan
