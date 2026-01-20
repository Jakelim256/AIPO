---
title: Lambda Admin Ontology Architecture
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/ontology"
---
# Lambda Admin Ontology Architecture

## TL;DR

Lambda Admin service uses ontology-based data model for internal operations (user management, workspace permissions, audit logs).

- **용도**: Admin-specific entity types, separate from Investigation domain
- **핵심 차이**: User/Workspace entities vs Blockchain entities
- **필수 읽기**: [Ontology Overview](../ontology.md)

⏱️ Reading time: ~5 minutes

---

## Overview

Lambda Admin manages **non-blockchain entities**:
- Users, Roles, Permissions
- Workspaces, Teams, Memberships
- Audit Logs, System Events

These entities follow the same ontology principles (predicates structure) but have different schemas.

---

## Detailed Documentation

📖 **Complete Admin Architecture**: [apps/lambda_admin/api/pre_knowledge/](../../../../apps/lambda_admin/api/pre_knowledge/)

**Key Documents**:
- Admin entity schemas
- Permission model
- Audit log design

---

## Key Differences from Investigation Ontology

| Aspect | Investigation Domain | Lambda Admin Domain |
|--------|---------------------|-------------------|
| **Entity Types** | BlockchainAccount, BlockchainTransferAction | User, Workspace, AuditLog |
| **Storage** | Elasticsearch (high volume) | PostgreSQL (relational) |
| **Query Pattern** | Graph traversal, SPARQL | SQL joins, permissions |
| **Data Source** | Blockchain indexers | Application events |

---

## Common Patterns

**Both domains use**:
- Predicates structure for flexible properties
- Entity ID system for canonical identification
- Schema validation before storage

**Example: User Entity (Admin)**
```json
{
  "id": "User/1",
  "predicates": [
    {"name": "email", "value_keyword": "user@example.com"},
    {"name": "role", "value_keyword": "ADMIN"}
  ]
}
```

**Example: BlockchainAccount (Investigation)**
```json
{
  "id": "BlockchainAccount/evm.1/0x123.../0",
  "predicates": [
    {"name": "address", "value_keyword": "0x123..."},
    {"name": "network", "value_keyword": "ethereum"}
  ]
}
```

---

## When to Reference Admin Docs

**Admin-specific Tasks**:
- User/Workspace management features
- Permission system design
- Audit log queries

**For these tasks, read**:
1. [Admin Pre-Knowledge](../../../../apps/lambda_admin/api/pre_knowledge/) (if exists)
2. [Ontology Overview](../ontology.md) (for common patterns)

---

## Related Documentation

- [Investigation Ontology Schemas](../schemas/schemas.md) - Blockchain entities
- [Ontology Overview](../ontology.md) - Common ontology principles
