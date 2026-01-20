---
title: NEXY FrAML 시나리오 테스트
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/nexy"
triggers:
  - "FrAML 시나리오 테스트할 때"
  - "Smurfing/Mixer 쿼리 예제 볼 때"
  - "NEXY AI 테스트 curl 명령 찾을 때"
related:
  - "./framl-ontology-spec.md"
  - "./2-track-analysis.md"
---
# NEXY FrAML 시나리오 테스트

## TL;DR

- **목적**: NEXY의 FrAML 쿼리 능력 검증을 위한 테스트 시나리오
- **대상**: KG AI (NL2SPARQL + ReAct 자가수정)
- **엔드포인트**: `POST http://localhost:8004/api/v1/ai/graph-query`

---

## 1. 서버 실행

```bash
# 1. KG API (Port 8003)
cd ~/clair/clair-service-api-v2
SPRING_PROFILES_ACTIVE=local-local ./gradlew :apps:knowledge-graph:api:bootRun &

# 2. KG AI (Port 8004)
cd apps/knowledge-graph/ai-assistant
source .venv/bin/activate
python main.py &

# 3. NEXY Backend (Port 8005) - 필요시
cd apps/nexy/backend
source .venv/bin/activate
python main.py &
```

---

## 2. 테스트 시나리오

### 시나리오 1: Smurfing 탐지

**자연어 질문**:
```
"0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb 주소로 들어온 입금 패턴 분석해줘"
```

**기대 동작**:
1. BlockchainTransferAction 조회
2. recipient.accountAddress 필터링
3. sender별 그룹핑 및 금액 집계
4. 소액 다수 입금 패턴 식별

**curl 테스트**:
```bash
curl -X POST http://localhost:8004/api/v1/ai/graph-query \
  -H "Content-Type: application/json" \
  -d '{
    "question": "0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb 주소로 들어온 입금 패턴 분석해줘",
    "entity_types": ["BlockchainTransferAction"],
    "max_retries": 3
  }'
```

---

### 시나리오 2: Mixer 연관 거래 조회

**자연어 질문**:
```
"Mixer 태그가 있는 계정의 거래 내역 보여줘"
```

**기대 동작**:
1. BlockchainAccount에서 entityTag.name = 'Mixer' 필터
2. 해당 계정의 주소 추출
3. TransferAction에서 sender/recipient 매칭
4. 관련 거래 목록 반환

**curl 테스트**:
```bash
curl -X POST http://localhost:8004/api/v1/ai/graph-query \
  -H "Content-Type: application/json" \
  -d '{
    "question": "Mixer 태그가 있는 계정의 거래 내역 보여줘",
    "entity_types": ["BlockchainAccount", "BlockchainTransferAction"],
    "max_retries": 3
  }'
```

---

### 시나리오 3: Bridge Hopper 추적

**자연어 질문**:
```
"Polygon에서 Ethereum으로 브릿지된 자금 추적해줘"
```

**기대 동작**:
1. BridgeDepositAction (network=Polygon) 조회
2. recipient.network = Ethereum 필터
3. BridgeWithdrawAction 연결
4. 크로스체인 자금 흐름 시각화

**curl 테스트**:
```bash
curl -X POST http://localhost:8004/api/v1/ai/graph-query \
  -H "Content-Type: application/json" \
  -d '{
    "question": "Polygon에서 Ethereum으로 브릿지된 자금 추적해줘",
    "entity_types": ["BlockchainBridgeDepositAction", "BlockchainBridgeWithdrawAction"],
    "max_retries": 3
  }'
```

---

### 시나리오 4: Fan-out 탐지

**자연어 질문**:
```
"특정 주소에서 짧은 시간 내 여러 지갑으로 보낸 거래 찾아줘"
```

**기대 동작**:
1. TransferAction에서 sender.accountAddress 그룹핑
2. 동일 시간대(blockTimestamp) 필터
3. recipient 수 집계
4. Fan-out 패턴 식별

**curl 테스트**:
```bash
curl -X POST http://localhost:8004/api/v1/ai/graph-query \
  -H "Content-Type: application/json" \
  -d '{
    "question": "특정 주소에서 짧은 시간 내 여러 지갑으로 보낸 거래 찾아줘",
    "entity_types": ["BlockchainTransferAction"],
    "max_retries": 3
  }'
```

---

### 시나리오 5: OFAC 제재 연관 조회

**자연어 질문**:
```
"OFAC 제재 주소와 거래한 계정 조회해줘"
```

**기대 동작**:
1. BlockchainAccount에서 entityTag.source = 'OFAC' 필터
2. 해당 계정의 TransferAction 조회
3. 상대방 계정 목록 추출
4. 연관 위험 분석

**curl 테스트**:
```bash
curl -X POST http://localhost:8004/api/v1/ai/graph-query \
  -H "Content-Type: application/json" \
  -d '{
    "question": "OFAC 제재 주소와 거래한 계정 조회해줘",
    "entity_types": ["BlockchainAccount", "BlockchainTransferAction"],
    "max_retries": 3
  }'
```

---

### 시나리오 6: 거래소 입출금 패턴

**자연어 질문**:
```
"Binance(Exchange 태그) 계정의 입출금 패턴 분석해줘"
```

**기대 동작**:
1. BlockchainAccount에서 entityTag.name = 'Exchange' 필터
2. 입금(recipient) / 출금(sender) 분리 집계
3. 시간별 트렌드 분석
4. 대량 입출금 이상 징후 탐지

---

### 시나리오 7: DEX 스왑 추적

**자연어 질문**:
```
"0xABC 주소의 DEX 스왑 내역 보여줘"
```

**기대 동작**:
1. BlockchainTradeAction에서 sender.accountAddress 필터
2. sentAmount/receivedAmount 토큰 쌍 분석
3. 스왑 패턴 시각화

---

## 3. 벤치마크 지표

### 3.1 측정 항목

| 지표 | 설명 | 목표 |
|------|------|------|
| 쿼리 성공률 | 유효 결과 반환 비율 | > 80% |
| 평균 재시도 횟수 | 성공까지 시도 횟수 | < 2 |
| 응답 시간 | 첫 응답까지 latency | < 10s |
| 자가수정 효과 | 재시도로 해결된 비율 | > 50% |

### 3.2 결과 기록 템플릿

```json
{
  "scenario": "Smurfing 탐지",
  "question": "0xABC 주소로 들어온 입금 패턴 분석해줘",
  "success": true,
  "retry_count": 1,
  "latency_ms": 3500,
  "result_count": 15,
  "confidence": 0.85,
  "notes": "첫 시도 실패 후 predicate 수정으로 성공"
}
```

---

## 4. 디버깅 가이드

### 4.1 로그 확인

```bash
# KG AI 로그
tail -f apps/knowledge-graph/ai-assistant/logs/ai-assistant.log

# ReAct 사고 과정 확인
grep "ReAct" logs/ai-assistant.log | tail -20
```

### 4.2 쿼리 분석

```bash
# 생성된 SPARQL 확인
grep "Generated query" logs/ai-assistant.log

# 자가수정 과정 확인
grep "Self-correction" logs/ai-assistant.log
```

### 4.3 문제 해결

| 증상 | 원인 | 해결 |
|------|------|------|
| 35% confidence | known_predicates 누락 | blockchain.json 확인 |
| Empty results | 잘못된 entity type | important_notes 참조 |
| Timeout | ES 연결 문제 | KG API 상태 확인 |
| Parse error | JSON 형식 오류 | 쿼리 문법 검증 |

---

## 5. 다음 단계

### 5.1 시나리오 확장
- [ ] Peeling Chain (Bitcoin UTXO)
- [ ] Multi-hop 자금 추적
- [ ] 시간대별 이상 탐지

### 5.2 성능 최적화
- [ ] 쿼리 캐싱
- [ ] 병렬 실행
- [ ] 인덱스 최적화

### 5.3 UI 연동
- [ ] NEXY Frontend 연결
- [ ] 실시간 스트리밍
- [ ] 시각화 대시보드

---

## 6. 2-Track 인사이트 테스트

### 6.1 Track A 테스트 (태그 기반)

**시나리오**: Tornado Cash 믹서 주소 분석
```bash
curl -X POST http://localhost:8005/api/v1/chat \
  -H "Content-Type: application/json" \
  -d '{
    "message": "0x0836222f2b2b24a3f36f98668ed8f0b38d1a872f 주소 위험 분석해줘",
    "session_id": "track-a-test"
  }'
```

**기대 결과**:
```json
{
  "insights": [
    {
      "type": "critical",
      "title": "⚠️ 알려진 위험: Tornado Cash Mixer",
      "track": "A",
      "source": "tag_based"
    }
  ]
}
```

**검증 항목**:
- ✅ `track: "A"` 설정됨
- ✅ `source: "tag_based"` 설정됨
- ✅ 제목에 "⚠️ 알려진 위험:" 포함
- ❌ Track B 인사이트 없음

### 6.2 Track B 테스트 (패턴 탐지)

**시나리오**: 태그 없는 주소의 패턴 분석 (PatternDetector 실행 필요)

**기대 결과** (패턴 탐지 성공 시):
```json
{
  "insights": [
    {
      "type": "high",
      "title": "🔍 패턴 발견: Smurfing 의심",
      "track": "B",
      "source": "ai_detected",
      "evidence": {
        "pattern_type": "smurfing",
        "tx_count": 15
      }
    }
  ]
}
```

**허용된 pattern_type**:
- `smurfing`, `fanout`, `layering`, `time_anomaly`, `rapid_movement`, `round_amount`

📖 **상세 문서**: [2-Track 분석 시스템](./2-track-analysis.md)

---

## Related Documentation

- [2-Track 분석 시스템](./2-track-analysis.md) ⭐ **NEW**
- [FrAML 온톨로지 스펙](./framl-ontology-spec.md)
- [디버깅 인프라](./debugging-infrastructure.md)
- [스트리밍 가이드](../../guides/streaming-guide.md)
