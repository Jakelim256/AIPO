---
title: NL2SPARQL 설계 문서
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/knowledge-graph"
---
# NL2SPARQL 설계 문서

## TL;DR

자연어를 SPARQL-like 쿼리로 변환하는 NL2SPARQL 시스템 설계.

- **핵심 기능**: 자연어 → 쿼리 변환 (Few-shot prompting)
- **LLM**: Google Gemini 2.0 Flash
- **검증**: **Dynamic Schema Learning** - Discovery API 기반 동적 Predicate 검증 (2026-01)
- **신뢰도**: 0.0~1.0 점수 (0.7 이상 권장)

⏱️ Reading time: ~15 minutes

---

자연어를 SPARQL-like 쿼리로 변환하는 시스템 설계

## 목표

블록체인 AML/FDS 조사관이 기술적 지식 없이도 자연어로 질문하여 Knowledge Graph를 조회할 수 있도록 지원합니다.

## 핵심 과제

### 1. 도메인 특화 쿼리 생성
- 블록체인 특화 Predicate 이해 (sender.accountAddress, value, blockTimestamp 등)
- AML 패턴에 대한 도메인 지식 (wash-trading, peel-chain 등)
- 정확한 Entity ID 포맷 생성

### 2. 쿼리 검증
- 존재하지 않는 Predicate 사용 방지
- 문법 오류 검출 (필수 필드 누락, 타입 불일치 등)
- 성능 문제 방지 (너무 넓은 범위의 쿼리 경고)

### 3. 사용자 경험
- 생성된 쿼리에 대한 명확한 설명
- 신뢰도 점수 제공
- 사용자 승인 워크플로우

## 아키텍처

### 전체 흐름

```
┌──────────────┐
│ User Question│
└──────┬───────┘
       │
       ▼
┌────────────────────────────────────────┐
│  Question Preprocessor                 │
│  - 오타 수정                            │
│  - 단위 변환 (ETH → wei)               │
│  - 날짜 파싱                            │
└──────┬─────────────────────────────────┘
       │
       ▼
┌────────────────────────────────────────┐
│  Prompt Builder                        │
│  - System prompt                       │
│  - Few-shot examples (5-10개)         │
│  - Available predicates               │
│  - User question                       │
└──────┬─────────────────────────────────┘
       │
       ▼
┌────────────────────────────────────────┐
│  Google Gemini API (2.0 Flash)        │
│  - Structured output (JSON mode)      │
│  - JSON 스키마 강제                     │
│  - 빠른 응답 속도 + 한국어 성능          │
└──────┬─────────────────────────────────┘
       │
       ▼
┌────────────────────────────────────────┐
│  Query Validator                       │
│  - Predicate 존재 확인                  │
│  - 문법 검증                            │
│  - 성능 체크                            │
└──────┬─────────────────────────────────┘
       │
       ▼
┌────────────────────────────────────────┐
│  Confidence Scorer                     │
│  - 쿼리 복잡도                          │
│  - Predicate 정확도                     │
│  - 예시와의 유사도                       │
└──────┬─────────────────────────────────┘
       │
       ▼
┌────────────────────────────────────────┐
│  Explanation Generator                 │
│  - 쿼리 동작 설명                       │
│  - 예상 결과 설명                       │
│  - 주의사항                             │
└──────┬─────────────────────────────────┘
       │
       ▼
┌──────────────┐
│User Approval │ → Execute on KG API
└──────────────┘
```

## Prompt Engineering

### System Prompt

```
당신은 블록체인 AML/FDS 전문가이자 SPARQL 쿼리 전문가입니다.
사용자의 자연어 질문을 Knowledge Graph의 SPARQL-like 쿼리로 변환하세요.

## 쿼리 구조

{
  "select": ["?변수1", "?변수2", ...],
  "where": [
    {"subject": "?변수", "predicate": "속성명", "object": "값 또는 ?변수"}
  ],
  "filter": {
    "?변수": {"연산자": "값"}
  },
  "limit": 숫자
}

## 사용 가능한 Predicates

### 필수 Predicates (거의 모든 쿼리에 사용)
- rdf:type: 엔티티 타입 지정
  - 가능한 값:
    - "https://clairx.ai/BlockchainTransferAction"
    - "https://clairx.ai/BlockchainTradeAction"
    - "https://clairx.ai/BlockchainBridgeAction"
    - "https://clairx.ai/BlockchainAccount"

### Transfer Action Predicates
- sender.accountAddress: 송신자 계정 주소 (문자열)
- recipient.accountAddress: 수신자 계정 주소 (문자열)
- value: 전송 금액 (wei 단위 문자열)
- network: 블록체인 네트워크 (ethereum, bitcoin, tron 등)
- blockTimestamp: 블록 타임스탬프 (ISO 8601 문자열)
- transactionId: 트랜잭션 해시
- token.symbol: 토큰 심볼 (ETH, BTC, USDT 등)
- token.name: 토큰 이름

### Account Predicates
- accountAddress: 계정 주소
- tags: 태그 (CEX, DEX, MIXER 등)
- firstSeenAt: 최초 발견 시각
- lastSeenAt: 마지막 발견 시각

### Filter 연산자
- eq: 같음
- ne: 다름 (not equal)
- gte: 크거나 같음 (greater than or equal)
- lte: 작거나 같음 (less than or equal)

## 중요한 규칙

1. **변수 이름**: 반드시 `?`로 시작 (예: ?account, ?transfer)
2. **rdf:type은 필수**: 모든 엔티티는 타입 지정 필요
3. **주소는 sender.accountAddress**: sender.sameAs가 아님
4. **Wei 단위**: ETH 금액은 wei로 변환 (1 ETH = 10^18 wei)
5. **필터는 변수에만**: 리터럴 값은 where절에 직접
6. **타임스탬프**: ISO 8601 형식 ("2024-01-15T00:00:00Z")
7. **Limit**: 기본 50건, 최대 1000건

## 변수 명명 규칙

- Transfer: ?transfer, ?transfer1, ?transfer2
- Account: ?account, ?sender, ?recipient
- Value: ?value, ?amount
- Timestamp: ?timestamp, ?time
- Token: ?token, ?tokenSymbol
```

### Few-Shot Examples

#### Example 1: 자전거래 (Wash Trading)

```
질문: "두 계정 간 양방향으로 자금이 이동한 거래를 찾아줘"

쿼리:
{
  "select": ["?transfer1", "?transfer2", "?account1", "?account2"],
  "where": [
    {
      "subject": "?transfer1",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainTransferAction"
    },
    {
      "subject": "?transfer1",
      "predicate": "sender.accountAddress",
      "object": "?account1"
    },
    {
      "subject": "?transfer1",
      "predicate": "recipient.accountAddress",
      "object": "?account2"
    },
    {
      "subject": "?transfer2",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainTransferAction"
    },
    {
      "subject": "?transfer2",
      "predicate": "sender.accountAddress",
      "object": "?account2"
    },
    {
      "subject": "?transfer2",
      "predicate": "recipient.accountAddress",
      "object": "?account1"
    }
  ],
  "filter": {
    "?account1": {"ne": "?account2"},
    "?transfer1": {"ne": "?transfer2"}
  },
  "limit": 50
}

설명: "이 쿼리는 A→B와 B→A 패턴의 자전거래를 탐지합니다. account1 ≠ account2 조건으로 같은 계정이 아님을 보장하고, transfer1 ≠ transfer2로 서로 다른 트랜잭션임을 확인합니다."
```

#### Example 2: 고액 전송

```
질문: "이더리움에서 100 ETH 이상 전송한 거래 찾아줘"

쿼리:
{
  "select": ["?transfer", "?sender", "?recipient", "?value"],
  "where": [
    {
      "subject": "?transfer",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainTransferAction"
    },
    {
      "subject": "?transfer",
      "predicate": "network",
      "object": "ethereum"
    },
    {
      "subject": "?transfer",
      "predicate": "sender.accountAddress",
      "object": "?sender"
    },
    {
      "subject": "?transfer",
      "predicate": "recipient.accountAddress",
      "object": "?recipient"
    },
    {
      "subject": "?transfer",
      "predicate": "value",
      "object": "?value"
    }
  ],
  "filter": {
    "?value": {"gte": "100000000000000000000"}
  },
  "limit": 50
}

설명: "이더리움 네트워크에서 100 ETH (100000000000000000000 wei) 이상의 전송을 조회합니다. value 필터를 사용하여 고액 거래만 선택합니다."
```

#### Example 3: 특정 기간 거래

```
질문: "2024년 1월에 발생한 비트코인 거래 중 1 BTC 이상인 것"

쿼리:
{
  "select": ["?transfer", "?sender", "?recipient", "?value", "?timestamp"],
  "where": [
    {
      "subject": "?transfer",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainTransferAction"
    },
    {
      "subject": "?transfer",
      "predicate": "network",
      "object": "bitcoin"
    },
    {
      "subject": "?transfer",
      "predicate": "sender.accountAddress",
      "object": "?sender"
    },
    {
      "subject": "?transfer",
      "predicate": "recipient.accountAddress",
      "object": "?recipient"
    },
    {
      "subject": "?transfer",
      "predicate": "value",
      "object": "?value"
    },
    {
      "subject": "?transfer",
      "predicate": "blockTimestamp",
      "object": "?timestamp"
    }
  ],
  "filter": {
    "?value": {"gte": "100000000"},
    "?timestamp": {
      "gte": "2024-01-01T00:00:00Z",
      "lte": "2024-01-31T23:59:59Z"
    }
  },
  "limit": 100
}

설명: "2024년 1월 전체 기간의 비트코인 거래 중 1 BTC (100000000 satoshi) 이상인 거래를 조회합니다. timestamp 필터로 기간을 제한합니다."
```

#### Example 4: Peel Chain

```
질문: "한 계정에서 연쇄적으로 여러 계정으로 자금이 이동한 패턴"

쿼리:
{
  "select": ["?account1", "?account2", "?account3", "?transfer1", "?transfer2"],
  "where": [
    {
      "subject": "?transfer1",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainTransferAction"
    },
    {
      "subject": "?transfer1",
      "predicate": "sender.accountAddress",
      "object": "?account1"
    },
    {
      "subject": "?transfer1",
      "predicate": "recipient.accountAddress",
      "object": "?account2"
    },
    {
      "subject": "?transfer2",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainTransferAction"
    },
    {
      "subject": "?transfer2",
      "predicate": "sender.accountAddress",
      "object": "?account2"
    },
    {
      "subject": "?transfer2",
      "predicate": "recipient.accountAddress",
      "object": "?account3"
    }
  ],
  "filter": {
    "?account1": {"ne": "?account2"},
    "?account2": {"ne": "?account3"}
  },
  "limit": 100
}

설명: "A→B→C 형태의 연쇄 전송 패턴을 탐지합니다. Peel Chain의 2단계 패턴으로, 더 긴 체인은 쿼리를 확장하여 탐지할 수 있습니다."
```

#### Example 5: 믹서 관련 거래

```
질문: "믹서를 거친 거래 찾아줘"

쿼리:
{
  "select": ["?transfer", "?sender", "?mixer"],
  "where": [
    {
      "subject": "?transfer",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainTransferAction"
    },
    {
      "subject": "?transfer",
      "predicate": "sender.accountAddress",
      "object": "?sender"
    },
    {
      "subject": "?transfer",
      "predicate": "recipient.accountAddress",
      "object": "?mixer"
    },
    {
      "subject": "?mixer",
      "predicate": "tags",
      "object": "MIXER"
    }
  ],
  "limit": 50
}

설명: "수신자 계정의 태그가 MIXER인 거래를 조회합니다. Tornado Cash, Wasabi Wallet 등의 믹싱 서비스로 전송된 거래를 탐지합니다."
```

## Query Validation

### 1. Predicate 검증 (Dynamic Schema Learning)

**2026-01 업데이트**: Hardcoded VALID_PREDICATES 제거 → Discovery API 기반 동적 검증

```python
# 기존 방식 (제거됨)
# VALID_PREDICATES = {"rdf:type", "sender.accountAddress", ...}  # 120+ hardcoded

# 새로운 방식: SchemaService를 통한 동적 검증
CORE_PREDICATE_PREFIXES = ("rdf:", "rdfs:", "schema:", "xsd:")

def _is_valid_predicate(self, predicate: str) -> bool:
    """Discovery API에서 로드된 스키마로 predicate 검증"""
    # 1. Core prefixes는 항상 허용
    if predicate.startswith(CORE_PREDICATE_PREFIXES):
        return True

    # 2. SchemaService에서 동적 검증
    if self._schema_service:
        return self._schema_service.is_valid_predicate(predicate)

    # 3. Fallback: 검증 불가 시 허용
    return True
```

**SchemaService 연동**:
```python
# main.py lifespan에서 초기화
schema_service = get_schema_service()
await schema_service.load_from_discovery()  # Discovery API에서 스키마 로드
nl2sparql_service.set_schema_service(schema_service)

# 로드 결과 예시
# - Entity Types: 22개 (BlockchainTransferAction, BlockchainAccount, Place, Organization, ...)
# - Predicates: 734개 (sender.accountAddress, value, schema:name, ...)
```

**장점**:
- 새 도메인 추가 시 코드 수정 없이 자동 인식
- ES 데이터와 일관성 보장
- 캐시 TTL로 성능 최적화

### 2. 구조 검증

```python
def validate_structure(query):
    # select는 비어있으면 안됨
    if not query.get("select"):
        raise ValidationError("select is required")

    # where는 최소 1개 이상
    if not query.get("where"):
        raise ValidationError("where is required")

    # 모든 select 변수는 where에 정의되어야 함
    where_vars = extract_variables_from_where(query["where"])
    for var in query["select"]:
        if var not in where_vars:
            raise ValidationError(
                f"Variable {var} in select not found in where clause"
            )

    # rdf:type이 최소 하나는 있어야 함
    has_type = any(
        t["predicate"] == "rdf:type"
        for t in query["where"]
    )
    if not has_type:
        raise ValidationError("At least one rdf:type is required")
```

### 3. 성능 검증

```python
def validate_performance(query):
    # Limit이 너무 크면 경고
    if query.get("limit", 0) > 1000:
        warnings.append("Limit > 1000 may cause performance issues")

    # 필터 없는 전체 스캔 경고
    if not query.get("filter") and len(query["where"]) < 3:
        warnings.append("Query may scan too many records. Consider adding filters")

    # 타임스탬프 범위가 너무 넓으면 경고
    if has_wide_timestamp_range(query):
        warnings.append("Timestamp range > 1 year may be slow")
```

## Confidence Scoring

신뢰도 점수는 0.0 ~ 1.0 사이의 값으로, 생성된 쿼리가 사용자 의도를 정확히 반영하는지 평가합니다.

### 점수 계산 요소

```python
def calculate_confidence(query, question, examples):
    score = 1.0

    # 1. Predicate 정확도 (0.3)
    # - 모든 predicate가 유효하면 0.3
    # - 하나라도 invalid면 0.0
    predicate_score = 0.3 if all_valid_predicates(query) else 0.0

    # 2. 쿼리 복잡도 적정성 (0.2)
    # - 질문의 복잡도와 쿼리의 복잡도가 비슷하면 0.2
    # - 너무 단순하거나 복잡하면 감점
    complexity_score = calculate_complexity_match(question, query)

    # 3. 예시와의 유사도 (0.3)
    # - 기존 예시와 유사한 패턴이면 0.3
    # - 새로운 패턴이면 0.1
    similarity_score = calculate_similarity_to_examples(query, examples)

    # 4. 필터 적절성 (0.2)
    # - 필요한 필터가 모두 있으면 0.2
    # - 과도하거나 부족하면 감점
    filter_score = calculate_filter_appropriateness(query, question)

    total_score = (
        predicate_score +
        complexity_score +
        similarity_score +
        filter_score
    )

    return min(1.0, max(0.0, total_score))
```

### 신뢰도 기준

- **0.9 ~ 1.0**: 매우 높음 (자동 실행 가능)
- **0.7 ~ 0.9**: 높음 (사용자 확인 권장)
- **0.5 ~ 0.7**: 보통 (반드시 검토 필요)
- **0.3 ~ 0.5**: 낮음 (수정 필요)
- **0.0 ~ 0.3**: 매우 낮음 (재생성 권장)

## Explanation Generation

생성된 쿼리에 대한 명확한 설명을 제공합니다.

### 설명 템플릿

```python
def generate_explanation(query):
    parts = []

    # 1. 전체 요약
    parts.append(generate_summary(query))

    # 2. WHERE 절 설명
    parts.append("## 조회 조건")
    for triple in query["where"]:
        parts.append(explain_triple(triple))

    # 3. FILTER 설명
    if query.get("filter"):
        parts.append("## 필터 조건")
        for var, condition in query["filter"].items():
            parts.append(explain_filter(var, condition))

    # 4. 예상 결과
    parts.append("## 예상 결과")
    parts.append(estimate_result_count(query))

    # 5. 주의사항
    if warnings := get_warnings(query):
        parts.append("## 주의사항")
        for warning in warnings:
            parts.append(f"⚠️ {warning}")

    return "\n".join(parts)

def generate_summary(query):
    entity_count = count_entity_types(query)
    pattern = detect_pattern(query)

    if pattern == "wash_trading":
        return "이 쿼리는 **자전거래 패턴**을 탐지합니다. 두 계정 간 양방향 자금 이동을 찾습니다."
    elif pattern == "peel_chain":
        return "이 쿼리는 **Peel Chain 패턴**을 탐지합니다. 연쇄적인 자금 이동을 추적합니다."
    elif pattern == "high_value":
        return f"이 쿼리는 **고액 전송**을 조회합니다. {get_threshold(query)} 이상의 거래를 찾습니다."
    else:
        return f"이 쿼리는 {entity_count}개의 엔티티 관계를 조회합니다."
```

### 예시 설명

```
## 전체 요약
이 쿼리는 **자전거래 패턴**을 탐지합니다. 두 계정 간 양방향 자금 이동을 찾습니다.

## 조회 조건
1. transfer1은 BlockchainTransferAction 타입입니다
2. transfer1의 송신자는 account1입니다
3. transfer1의 수신자는 account2입니다
4. transfer2는 BlockchainTransferAction 타입입니다
5. transfer2의 송신자는 account2입니다 (역방향)
6. transfer2의 수신자는 account1입니다 (역방향)

## 필터 조건
- account1 ≠ account2: 서로 다른 계정이어야 합니다
- transfer1 ≠ transfer2: 서로 다른 트랜잭션이어야 합니다

## 예상 결과
약 50건의 자전거래 패턴이 조회될 것으로 예상됩니다.
실제 건수는 데이터에 따라 다를 수 있습니다.

## 주의사항
⚠️ 자전거래로 탐지된 거래가 모두 불법은 아닙니다. 정상적인 거래일 수도 있으므로 추가 분석이 필요합니다.
```

## Error Handling

### Common Errors

#### 1. 모호한 질문

```
질문: "거래 찾아줘"

에러: "질문이 너무 모호합니다. 다음 정보를 추가해주세요:
- 어떤 블록체인? (이더리움, 비트코인 등)
- 어떤 종류의 거래? (고액, 의심스러운 패턴 등)
- 특정 계정이나 기간이 있나요?"
```

#### 2. 지원하지 않는 기능

```
질문: "스마트 컨트랙트 코드 분석해줘"

에러: "죄송합니다. 현재는 트랜잭션 조회만 지원합니다.
스마트 컨트랙트 코드 분석은 향후 지원 예정입니다."
```

#### 3. 너무 복잡한 쿼리

```
질문: "A에서 B로, B에서 C로, C에서 D로, D에서 E로, E에서 F로 이동한 거래"

경고: "쿼리가 매우 복잡합니다 (6단계 체인).
성능 문제가 발생할 수 있으므로 단계를 줄이는 것을 권장합니다.
계속 진행하시겠습니까?"
```

## Testing Strategy

### Unit Tests

```python
def test_simple_query():
    question = "이더리움에서 100 ETH 이상 전송한 거래"
    result = nl2sparql(question)

    assert result["confidence"] > 0.8
    assert "ethereum" in str(result["query"])
    assert "100000000000000000000" in str(result["query"])

def test_wash_trading():
    question = "자전거래 찾아줘"
    result = nl2sparql(question)

    assert result["confidence"] > 0.7
    assert len(result["query"]["where"]) >= 6
    assert "?account1" in result["query"]["select"]
    assert "ne" in str(result["query"]["filter"])
```

### Integration Tests

```python
def test_end_to_end():
    # 1. 쿼리 생성
    question = "비트코인에서 1 BTC 이상 전송"
    result = nl2sparql(question)

    # 2. 쿼리 실행
    kg_results = execute_query(result["query"])

    # 3. 결과 검증
    assert len(kg_results["bindings"]) > 0
    for binding in kg_results["bindings"]:
        assert int(binding["?value"]) >= 100000000
```

## Performance Optimization

### 1. 프롬프트 캐싱
- 시스템 프롬프트와 예시는 변하지 않으므로 캐싱
- 온톨로지 스키마 정보 캐싱 (SchemaService)

### 2. 응답 시간 최적화
- Gemini 2.0 Flash 모델 사용 (빠른 응답 속도)
- Streaming 응답으로 사용자 대기 시간 감소
- ReAct 패턴으로 자가 수정 시 최대 3회 재시도

### 3. 비용 최적화
- 간단한 쿼리는 로컬 템플릿 매칭으로 처리
- Gemini API는 Claude 대비 비용 효율적
- 복잡한 쿼리만 LLM 호출

## Future Improvements

### Phase 2
- [ ] 사용자 피드백 학습 (강화학습)
- [ ] 커스텀 예시 추가 기능
- [ ] 쿼리 히스토리 기반 개인화

### Phase 3
- [ ] Fine-tuned 모델 (도메인 특화)
- [ ] Multi-language 지원 (영어, 일본어 등)
- [ ] 음성 입력 지원

## References

### 관련 문서
- [Ontology Query API](../../../apps/knowledge-graph/api/src/main/kotlin/io/lambda256/clair/knowledgegraph/api/api/ontology/)
- [AML Patterns](../../others/aml-research-by-dp-team.md)

### 외부 자료
- [Text-to-SQL Survey](https://arxiv.org/abs/2208.13629)
- [Few-shot Learning for Text-to-SQL](https://arxiv.org/abs/2204.00498)
- [Gemini API Documentation](https://ai.google.dev/docs)
- [Gemini Structured Output](https://ai.google.dev/gemini-api/docs/structured-output)
