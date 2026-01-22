---
title: Location
akb_type: node
status: active
tags:
  - type/prd
  - domain/wms
  - feature/location
---

# Location

## TL;DR

- **화면 경로**: WMS > 기준정보 > Location
- **목적**: Location을 조회, 등록, 수정, 삭제
- **핵심**: 센터 내 최소 보관 단위, 행추가/저장 방식의 인라인 편집 + 엑셀 일괄업로드 + 라벨출력

---

## 프로세스

### Flow A: Location 조회

1. 검색조건 입력 (Area코드/Area명/Zone유형/Zone코드/Zone명/로케이션유형/로케이션코드/로케이션명/비용부과)
2. 조회 버튼 클릭
3. 조건에 맞는 Location 목록 조회

### Flow B: Location 등록

1. 행 추가 버튼 클릭
2. 신규 행에 Location 정보 입력
3. 저장 버튼 클릭
4. 등록 완료

### Flow C: Location 수정

1. 목록에서 수정할 Location 선택
2. 필드 값 수정
3. 저장 버튼 클릭
4. 수정 완료

> 주의: 로케이션에 주문이나 재고이동 조치가 있을 경우 수정 불가

### Flow D: Location 삭제

1. 삭제할 Location 선택
2. 삭제 버튼 클릭
3. 삭제 성공 또는 실패 메시지 표시

### Flow E: 라벨 출력

1. N개 로우 선택
2. 라벨출력 버튼 클릭
3. N개 라벨 출력

### Flow F: 엑셀 업로드

1. 엑셀업로드 버튼 클릭
2. 엑셀 파일 선택
3. 덮어쓰기로 Location 일괄 등록

---

## 화면 구성

### 검색 필드

| 필드명 | 타입 | 필수 | 설명 |
|--------|------|------|------|
| Area코드 | text | X | Area 코드 검색 |
| Area명 | text | X | Area 명 검색 |
| Zone유형 | select | X | Zone 유형 검색 |
| Zone코드 | text | X | Zone 코드 검색 |
| Zone명 | text | X | Zone 명 검색 |
| 로케이션유형 | select | X | 로케이션 유형 검색 |
| 로케이션코드 | text | X | 로케이션 코드 검색 |
| 로케이션명 | text | X | 로케이션 명 검색 |
| 비용부과 | select | X | 비용부과 여부 검색 |

### 조회 테이블 컬럼

| No | 컬럼명 | 타입 | 필수 | 설명 |
|----|--------|------|------|------|
| 1 | 센터코드 | text | O | 센터 코드 |
| 2 | 센터명 | text | O | 센터 명칭 |
| 3 | Area코드 | text | O | Area 코드 |
| 4 | Zone코드 | text | O | Zone 코드 |
| 5 | Zone유형 | text | O | Zone 유형 |
| 6 | Location코드 | text | O | 영문/숫자/특수문자 최대 20자, 센터 안에서 Unique |
| 7 | Location명 | text | O | 1~50자 |
| 8 | 행 | number | O | 위치정보, 숫자만 1-5자리 |
| 9 | 열 | number | O | 위치정보, 숫자만 1-5자리 |
| 10 | 단 | number | O | 위치정보, 숫자만 1-5자리 |
| 11 | 폭 | number | O | 치수정보, 숫자만 1-5자리 |
| 12 | 길이 | number | O | 치수정보, 숫자만 1-5자리 |
| 13 | 높이 | number | O | 치수정보, 숫자만 1-5자리 |
| 14 | 길이단위 | select | O | cm/m |
| 15 | 로케이션체적 | number | O | 체적 값 |
| 16 | 체적단위 | text | O | 세제곱미터(CBM) |
| 17 | 보관단위 | select | O | 개/박스/팔레트 |
| 18 | 비용부과 | checkbox | O | 비용부과 여부 |
| 19 | 상품혼적가능 | checkbox | O | 상품혼적 가능 여부 |
| 20 | Lot혼적가능 | checkbox | O | Lot혼적 가능 여부 |
| 21 | 적치가능 | checkbox | O | 적치 가능 여부 |
| 22 | 재고가용 | checkbox | O | 재고가용 여부 |
| 23 | 할당가능 | checkbox | O | 할당 가능 여부 |
| 24 | 가상Location | checkbox | O | 가상 Location 여부 |
| 25 | 사용여부 | checkbox | O | 사용 여부 |

### 버튼 동작

| 버튼 | 위치 | 동작 | 조건 |
|------|------|------|------|
| 행 추가 | 테이블 상단 | 테이블에 새로운 빈 행 추가 | 항상 활성화 |
| 저장 | 테이블 상단 | 신규/수정된 Location 정보 저장 | 변경된 데이터가 있을 때 |
| 삭제 | 테이블 상단 | 선택한 Location 삭제 | 행이 선택되어 있을 때 |
| 엑셀업로드 | 테이블 상단 | 엑셀 파일로 Location 일괄 등록 (덮어쓰기) | - |
| 라벨출력 | 테이블 상단 | 선택한 행의 라벨 출력 (N개 선택시 N개 출력) | 행이 선택되어 있을 때 |

---

## 상태 관리

### 로케이션유형

| 값 | 라벨 | 설명 |
|----|------|------|
| PALLET_RACK | 팔레트랙 | 팔레트 보관용 랙 |
| HALF_RACK | 하프랙 | 하프 사이즈 랙 |
| SHELF_RACK | 선반랙 | 선반형 랙 |
| HANGER_RACK | 행거랙 | 행거 보관용 랙 |
| FLOW_RACK | 플로우랙 | 플로우 방식 랙 |
| FLAT_CELL | 평치(Cell) | 셀 단위 평치 |
| FLAT_PLT | 평치(PLT) | 팔레트 단위 평치 |
| AGV | AGV | AGV 전용 위치 |
| ASRS | AS-RS | 자동창고 시스템 |
| FLAT | 평치 | 일반 평치 |

### 단위 Enum

| 유형 | 값 | 설명 |
|------|-----|------|
| 길이단위 | cm, m | 센티미터, 미터 |
| 체적단위 | CBM | 세제곱미터 |
| 보관단위 | 개/박스/팔레트 | EA/BOX/PLT |

### 검증 규칙

| 대상 | 규칙 |
|------|------|
| Location코드 | 필수, 영문/숫자/특수문자, 최대 20자, 센터 안에서 Unique |
| Location명 | 필수, 1~50자 |
| 행/열/단 | 숫자만, 1-5자리 |
| 폭/길이/높이 | 숫자만, 1-5자리 |

### 수정/삭제 정책

| 조건 | 처리 |
|------|------|
| 주문/재고이동 조치 있음 | 수정 불가 (필드 비활성화) |
| 재고 존재 | 삭제 불가 - "해당 Location에 재고데이터가 존재하여 삭제할 수 없습니다" |

---

## 다음 단계

### 관련 화면

- [센터](./center.md) - Location의 최상위 계층
- [Area](./area.md) - Location의 상위 계층
- [Zone](./zone.md) - Location이 속한 Zone
- [적치](./putaway.md) - Location으로 적치 작업

### 기준정보

- 센터 → Area → Zone → Location 계층 구조의 최하위 (실제 보관 위치)

### 공통 규칙

- 인라인 편집: 행 추가 → 데이터 입력 → 저장 방식
- 엑셀 업로드: 덮어쓰기 방식

---

**참고 원본**: 2.0 Domain Product_PRD.pptx (p.92 ~ p.96)
