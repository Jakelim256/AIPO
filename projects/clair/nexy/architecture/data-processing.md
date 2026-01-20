---
title: Nexy Data Processing Architecture
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/nexy"
  - "topic/data-processing"
triggers:
  - "Nexy Data Processing 확인할 때"
  - "도메인별 데이터 처리 볼 때"
  - "DataProcessor 인터페이스 확인할 때"
related:
  - "./overview.md"
  - "../domains/framl/framl-ontology-spec.md"
---
# Nexy Data Processing Architecture

> KG AI와 LLM 사이에서 데이터를 도메인별로 가공하는 계층

---

## TL;DR

- **역할**: KG AI 응답 → 도메인별 가공 → LLM 프롬프트
- **패턴**: 추상 인터페이스 + 도메인별 구현 (Strategy Pattern)
- **도메인**: `generic` (범용) vs `framl` (블록체인 AML 특화)

---

## 데이터 흐름

```
┌─────────────────────────────────────────────────────────────────┐
│                      NEXY Workflow                               │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  KG AI 응답                                                       │
│      │                                                           │
│      ▼                                                           │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │              DataProcessor (도메인별)                     │    │
│  │  ─────────────────────────────────────────────────────  │    │
│  │  1. extract_entities()      ← 엔티티 추출                 │    │
│  │  2. extract_for_pattern_detection() ← 샘플링 + 변환      │    │
│  │  3. classify_entities()     ← Track A/B 분류 (FrAML)     │    │
│  │  4. format_for_llm()        ← LLM용 포맷팅               │    │
│  └─────────────────────────────────────────────────────────┘    │
│      │                                                           │
│      ▼                                                           │
│  PatternDetector (FrAML 모드만)                                   │
│      │                                                           │
│      ▼                                                           │
│  LLM 프롬프트                                                     │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## DataProcessor 인터페이스

### 추상 클래스 (base.py)

```python
class DataProcessor(ABC):
    """도메인별 데이터 처리를 위한 추상 클래스"""

    @abstractmethod
    def extract_entities(self, query_results: List[Dict]) -> Dict[str, Any]:
        """KG AI 결과에서 도메인별 엔티티 추출"""
        pass

    @abstractmethod
    def extract_for_pattern_detection(self, query_results: List[Dict]) -> List[Dict]:
        """패턴 탐지기용 데이터 변환 (샘플링 포함)"""
        pass

    @abstractmethod
    def classify_entities(self, entities: Dict) -> Tuple[Dict, List]:
        """Track A/B 분류 (도메인별 기준)"""
        pass

    @abstractmethod
    def format_for_llm(self, data: Dict, max_items: int = 50) -> str:
        """LLM이 읽기 좋은 형태로 포맷팅"""
        pass
```

### 도메인 레지스트리 (__init__.py)

```python
PROCESSOR_REGISTRY = {
    "generic": GenericDataProcessor,
    "framl": FrAMLDataProcessor,
}

def get_processor(mode: str) -> DataProcessor:
    processor_class = PROCESSOR_REGISTRY.get(mode, GenericDataProcessor)
    return processor_class()
```

---

## 도메인별 구현

### Generic (범용)

| 메서드 | 동작 |
|--------|------|
| `extract_entities()` | nodes, edges 그대로 추출 |
| `classify_entities()` | 모두 "default" 카테고리 |
| `extract_for_pattern_detection()` | 최소 변환, 균등 샘플링 |
| `format_for_llm()` | 범용 포맷 (타입, ID, 프로퍼티) |

### FrAML (블록체인 AML 특화)

| 메서드 | 동작 |
|--------|------|
| `extract_entities()` | addresses, transactions, tags 추출 |
| `classify_entities()` | **Track A/B 분류** (태그 유무) |
| `extract_for_pattern_detection()` | **고금액 우선 샘플링** |
| `format_for_llm()` | 주소/태그/거래 전용 포맷 |

---

## Track A/B 분류 (FrAML)

```python
def classify_entities(self, entities: Dict) -> Tuple[Dict, List]:
    """
    - Track A: 태그 있는 주소 (알려진 위험)
    - Track B: 태그 없는 주소 (패턴 탐지 필요)
    """
    for addr, info in addresses.items():
        if info.get("tags"):
            track_a_addresses[addr] = info  # 알려진 위험
        else:
            track_b_addresses.append(addr)  # 패턴 탐지 대상
```

---

## 샘플링 전략

### FrAML 고금액 우선 샘플링

대량 데이터(1000+ transfers) 처리 시:

```python
MAX_TRANSFERS = 1000
SAMPLE_SIZE = 500

def _sample_transfers(self, transfers: List[Dict]) -> List[Dict]:
    # 1. 고금액 거래 상위 10% 우선 포함
    high_value = sorted_by_value[:SAMPLE_SIZE // 5]

    # 2. 나머지에서 랜덤 샘플링
    random_sample = random.sample(remaining, ...)

    return high_value + random_sample
```

---

## 소스 코드 경로

| 파일 | 설명 |
|------|------|
| `backend/processors/__init__.py` | 도메인 레지스트리, get_processor() |
| `backend/processors/base.py` | DataProcessor 추상 클래스 |
| `backend/processors/generic.py` | GenericDataProcessor |
| `backend/processors/framl.py` | FrAMLDataProcessor |

> 📂 Nexy 루트: `apps/nexy` (Clair 기준)

---

## 워크플로우 연동

### workflow.py

```python
def create_workflow(mode: str = "generic") -> StateGraph:
    """
    Multi-Domain Support:
    - generic: 범용 AI 분석
    - framl: FrAML 특화 (PatternDetector + 2-Track)
    """
    thinking_ai = ThinkingAI(mode=mode)
```

### thinking_ai.py

```python
class ThinkingAI:
    def __init__(self, mode: str = "generic"):
        self.mode = mode
        self.data_processor = get_processor(mode)  # 도메인별 선택
        self.pattern_detector = get_detector(mode)
```

---

## 확장 가이드

### 새 도메인 추가

1. `processors/{domain}.py` 생성
2. `DataProcessor` 상속하여 4개 메서드 구현
3. `__init__.py` PROCESSOR_REGISTRY에 등록

```python
# processors/marketing.py
class MarketingDataProcessor(DataProcessor):
    def extract_entities(self, query_results):
        # campaigns, orders, metrics 추출
        ...

# processors/__init__.py
PROCESSOR_REGISTRY = {
    "generic": GenericDataProcessor,
    "framl": FrAMLDataProcessor,
    "marketing": MarketingDataProcessor,  # 추가
}
```

---

## 관련 문서

- [Nexy ReAct Architecture](./overview.md) - ReAct 패턴
- [FrAML Ontology Spec](../domains/framl/framl-ontology-spec.md) - FrAML 도메인 스키마

---

*마지막 업데이트: 2025-12-30*
