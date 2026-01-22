---
title: WMS PDA
akb_type: hub
status: active
tags:
  - type/domain
  - domain/wms
  - topic/pda
  - topic/mobile
triggers:
  - WMS PDA
  - PDA 작업
  - 모바일 물류
  - 입고검수 PDA
  - 적치 PDA
related:
  - "[[../wms/wms.md]]"
  - "[[../fms2-prd.md]]"
---

# WMS PDA

## TL;DR

- **목적**: WMS 모바일 디바이스(PDA)를 통한 물류 작업 수행 시스템
- **타겟 유저**: 물류센터 PDA 작업자 (관리자, 임시직)
- **화면 수**: 3개 (입고검수, 입고유통가공, 적치)

---

## 화면 목록

### 입고관리

| 화면                                  | 설명            | WMS 연계             |
| ----------------------------------- | ------------- | ------------------ |
| [입고검수](./receiving-inspection.md)   | 입고 상품 검수 작업   | WMS 입고관리에서 PDA로 검수 |
| [입고유통가공](./receiving-processing.md) | 입고유통가공 SKU 작업 | WMS 입고유통가공현황과 연계   |

### 적치

| 화면 | 설명 | WMS 연계 |
|------|------|----------|
| [적치](./putaway.md) | LP 라벨 기준 적치 작업 | WMS 적치와 연계 |

---

## 작업 플로우

```
입고요청 → [PDA] 입고검수 → [PDA] 입고유통가공 (필요시) → [PDA] 적치 → WMS 재고 반영
```

---

## WMS 시스템 연계

| PDA 화면 | WMS 화면 | 연계 방향 |
|----------|----------|-----------|
| 입고검수 | 입고관리 | WMS → PDA (검수 대상 조회) |
| 입고유통가공 | 입고유통가공현황 | PDA → WMS (작업 결과 반영) |
| 적치 | 적치 | PDA → WMS (적치 완료 반영) |

---

## 권한 체계

| 권한 | 설명 | 특수 기능 |
|------|------|-----------|
| PDA 관리자 | 전체 기능 사용 | 소비기한/제조일자 직접 입력 가능 |
| PDA 임시직 | 기본 작업 수행 | 소비기한/제조일자 입력 불가 (관리자 문의) |

---

## Related Documentation

- **상위**: [FMS 2.0 PRD](../fms2-prd.md)
- **연계**: [WMS](../wms/wms.md) - PC 기반 WMS 시스템
- **공통**: [Common](../common/common.md) - 공통 규칙/패턴

---

## Source

- 원본: 2.0 Domain Product_PRD.pptx
- 페이지: p.146 ~ p.164
