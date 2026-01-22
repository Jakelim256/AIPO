---
title: WMS (Warehouse Management System)
akb_type: hub
status: active
tags:
  - type/hub
  - domain/wms
  - project/fassto
---

# WMS (Warehouse Management System)

> 이 Hub는 사람을 위한 TOC입니다.

## TL;DR

- **타겟유저**: 물류작업자 (파스토/파스토풀필먼트/실행사 등 물류 작업을 위해 로그인하는 개인)
- **정의**: 셀러의 요청에 따라 입고/재고/출고 작업 및 물류작업을 진행하는 파스토의 물류시스템
- **원본**: 2.0 Domain Product_PRD.pptx (p.3, p.54 ~ p.140, p.204 ~ p.208, p.225)

---

## 기본 역할

| 역할 | 설명 |
|------|------|
| 파스토 최고관리자 | 전사 관리자 |
| 파스토 일반관리자 | 일반 관리자 |
| 파트너사 일반관리자 | 파트너사 관리자 |
| 파트너사 일반작업자 | 파트너사 현장 작업자 |

---

## 화면 목록

### 시스템

| 화면 | 설명 |
|------|------|
| [조직관리](./organization.md) | 조직 생성/수정, 구성원 관리, 센터 맵핑, 역할 관리 |

### 기준정보

| 화면 | 설명 |
|------|------|
| [센터](./center.md) | 물류센터 기준정보 관리 |
| [Area](./area.md) | 센터 내 대공간 단위 (층/동/지하/지상/블록) 관리 |
| [Dock](./dock.md) | 센터 층별 도크 관리 |
| [Zone](./zone.md) | 구역 관리 (보관존, 피킹존 등) |
| [Location](./location.md) | 로케이션 관리 |
| [물류상품카테고리](./logistics-category.md) | 물류상품 카테고리 관리 |
| [고객사](./customer.md) | WMS 고객사 관리 |

### 상품관리

| 화면 | 설명 |
|------|------|
| [상품](./product.md) | 물류상품 관리 |

### 입고관리

| 화면 | 설명 |
|------|------|
| [입고관리](./inbound.md) | 입고 프로세스 관리 |
| [입고현황](./inbound-status.md) | 물류LOT 기준 입고현황 조회 |
| [LP라벨현황](./lp-label-status.md) | LP라벨 기준 입고 데이터 조회 |
| [입고유통가공현황](./inbound-processing-status.md) | 개봉박스 기준 입고유통가공 현황 |

### 적치

| 화면 | 설명 |
|------|------|
| [적치](./putaway.md) | PC 일괄적치 기능 |

---

## 다음 단계

- FMS 2.0 PRD 전체 → [fms2-prd.md](../fms2-prd.md)
- WMS PDA → [wms-pda.md](../wms-pda/wms-pda.md)
- IPO (고객사 시스템) → [ipo.md](../ipo/ipo.md)
