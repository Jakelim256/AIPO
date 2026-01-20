---
title: Pattern Modules
akb_type: node
status: inactive
tags:
  - "type/reference"
  - "domain/investigation"
triggers:
  - "DEX/Bridge/Aggregator function selector 확인할 때"
  - "프로토콜 패턴 매칭 로직 확인할 때"
  - "새 프로토콜 패턴 추가할 때"
related:
  - "./bytecode-analyzer.md"
  - "./tag-management-workflow.md"
  - "../investigation/tag/tag.md"
prerequisite:
  - "./bytecode-analyzer.md"
---
# Pattern Modules

## TL;DR

- **지원 카테고리**: DEX (120+), Bridge (60+), Aggregator (50+), Helper (20+)
- **DEX**: Uniswap V2/V3, Sushiswap, PancakeSwap, Curve
- **Bridge**: Arbitrum, Hop, Polygon, Stargate
- **Aggregator**: 1inch, 0x, MetaMask Swap, OKX
- **신뢰도**: HIGH(5+매칭), MEDIUM(3-4), LOW(<3)

⏱️ Reading time: ~8 minutes

Bytecode Analyzer의 프로토콜 식별을 위한 패턴 모듈 상세 문서

## Overview

각 패턴 모듈은 특정 프로토콜 카테고리의 function selectors를 정의하고, 바이트코드에서 추출된 selectors와 매칭하여 컨트랙트 타입을 식별합니다.

## 1. DEX Patterns

**파일**: `apps/bytecode-analyzer/src/core/dex_patterns.py`

### Supported Protocols

#### Uniswap V2 & V3
```python
UNISWAP_V2_SELECTORS = {
    "0x38ed1739": "swapExactTokensForTokens",
    "0x8803dbee": "swapTokensForExactTokens",
    "0x7ff36ab5": "swapExactETHForTokens",
    "0x18cbafe5": "swapExactTokensForETH",
    "0x4a25d94a": "swapTokensForExactETH",
    # ... 20+ selectors
}

UNISWAP_V3_SELECTORS = {
    "0xc04b8d59": "exactInputSingle",
    "0xb858183f": "exactInput",
    "0xdb3e2198": "exactOutputSingle",
    "0x09b81346": "exactOutput",
    "0x04e45aaf": "exactInputSingleSupportingFeeOnTransferTokens",
    # ... 15+ selectors
}
```

#### Sushiswap
```python
SUSHISWAP_SELECTORS = {
    "0x38ed1739": "swapExactTokensForTokens",
    "0x1f00ca74": "swapExactTokensForTokensSupportingFeeOnTransferTokens",
    # Uniswap V2 호환 + Sushi 고유 함수
}
```

#### PancakeSwap
```python
PANCAKESWAP_SELECTORS = {
    "0x38ed1739": "swapExactTokensForTokens",
    "0xfb3bdb41": "swapETHForExactTokens",
    # BSC 네트워크 전용 변형
}
```

#### Curve Finance
```python
CURVE_SELECTORS = {
    "0x3df02124": "exchange",
    "0xa6417ed6": "exchange_underlying",
    "0x0b4c7e4d": "add_liquidity",
    "0x1a4d01d2": "remove_liquidity",
    # Stableswap 알고리즘 특화
}
```

### Pattern Matching Logic

```python
def identify_dex_protocol(selectors: Set[str]) -> dict:
    """
    DEX 프로토콜 식별

    Returns:
        {
            "protocol": "Uniswap V3",
            "category": "DEX",
            "confidence": "HIGH",
            "matched_selectors": ["0xc04b8d59", ...]
        }
    """
    scores = {
        "uniswap_v3": len(selectors & UNISWAP_V3_SELECTORS),
        "uniswap_v2": len(selectors & UNISWAP_V2_SELECTORS),
        "sushiswap": len(selectors & SUSHISWAP_SELECTORS),
        "pancakeswap": len(selectors & PANCAKESWAP_SELECTORS),
        "curve": len(selectors & CURVE_SELECTORS)
    }

    # 가장 높은 매칭 점수의 프로토콜 선택
    best_match = max(scores.items(), key=lambda x: x[1])

    if best_match[1] >= 5:
        return {"protocol": best_match[0], "confidence": "HIGH"}
    elif best_match[1] >= 3:
        return {"protocol": best_match[0], "confidence": "MEDIUM"}
    else:
        return {"protocol": "UNKNOWN", "confidence": "LOW"}
```

## 2. Bridge Patterns

**파일**: `apps/bytecode-analyzer/src/core/bridge_patterns.py`

### Supported Protocols

#### Arbitrum Bridge
```python
ARBITRUM_BRIDGE_SELECTORS = {
    "0x0f4d14e9": "outboundTransfer",
    "0xd2ce7d65": "outboundTransferCustomRefund",
    "0x8a631aa6": "depositERC20",
    "0xe11013dd": "createRetryableTicket",
    # L1 ↔ L2 브리징 함수
}
```

#### Hop Protocol
```python
HOP_BRIDGE_SELECTORS = {
    "0x7325a44c": "send",
    "0xdeace8f5": "swapAndSend",
    "0xa6bd1b33": "sendToL2",
    "0x6f2789ec": "bondTransferRoot",
    # Cross-chain AMM 브리징
}
```

#### Polygon Bridge
```python
POLYGON_BRIDGE_SELECTORS = {
    "0x058940f3": "depositEtherFor",
    "0xcf2aba50": "depositFor",
    "0x9cd4cda4": "exit",
    # Plasma/PoS 브리징
}
```

#### Stargate
```python
STARGATE_SELECTORS = {
    "0x2e2f2728": "swap",
    "0xc1a5d0c5": "swapRemote",
    "0x7b44a939": "sendTokens",
    # LayerZero 기반 cross-chain
}
```

## 3. Aggregator Patterns

**파일**: `apps/bytecode-analyzer/src/core/aggregator_patterns.py`

### Supported Protocols

#### 1inch
```python
ONEINCH_SELECTORS = {
    "0x7c025200": "swap",
    "0x12aa3caf": "unoswap",
    "0xe2c95c82": "clipperSwap",
    "0x84bd6d29": "fillOrderRFQ",
    # DEX 경로 최적화
}
```

#### 0x Protocol
```python
ZEROX_SELECTORS = {
    "0xd9627aa4": "sellToUniswap",
    "0xf7fcd384": "sellToLiquidityProvider",
    "0x415565b0": "fillRfqOrder",
    "0x3598d8ab": "transformERC20",
    # RFQ + 메타 트랜잭션
}
```

#### MetaMask Swap
```python
METAMASK_SWAP_SELECTORS = {
    "0x90411a32": "swap",
    "0xe0c6ce35": "swapExactTokensForTokens",
    # MetaMask 지갑 내장 스왑
}
```

#### OKX DEX
```python
OKX_DEX_SELECTORS = {
    "0x0502b1c5": "unoswap",
    "0xbc80f1a8": "fillOrderTo",
    # CEX 연계 DEX
}
```

### Multi-Protocol Detection

```python
def identify_aggregator(selectors: Set[str]) -> dict:
    """
    Aggregator는 여러 DEX를 통합하므로 복수 프로토콜 식별 가능

    Returns:
        {
            "primary": "1inch",
            "supported_dexs": ["Uniswap V3", "Sushiswap", "Curve"],
            "category": "AGGREGATOR",
            "confidence": "HIGH"
        }
    """
    pass
```

## 4. Helper Patterns

**파일**: `apps/bytecode-analyzer/src/core/helper_patterns.py`

### Supported Utilities

#### Multicall
```python
MULTICALL_SELECTORS = {
    "0xac9650d8": "multicall",
    "0x5ae401dc": "multicallWithDeadline",
    "0x1f0464d1": "multicallWithValue",
    # 배치 호출 최적화
}
```

#### Permit2
```python
PERMIT2_SELECTORS = {
    "0x30f28b7a": "permit",
    "0x2b67b570": "permitTransferFrom",
    "0x36c78516": "permitWitnessTransferFrom",
    # Gasless 승인
}
```

#### Verifiers
```python
VERIFIER_SELECTORS = {
    "0xf5c9d69e": "verifyProof",
    "0x4fc10c3f": "verifyZKProof",
    # ZK 증명 검증
}
```

## Pattern Combination Strategy

### Composite Pattern Matching

일부 컨트랙트는 여러 프로토콜 패턴을 동시에 포함할 수 있습니다:

```python
# 예: Uniswap Universal Router
{
    "primary_pattern": "Uniswap V3",
    "additional_patterns": ["Multicall", "Permit2"],
    "category": "DEX",
    "tags": ["DEX", "ROUTER", "MULTICALL"]
}

# 예: 1inch Aggregation Router
{
    "primary_pattern": "1inch",
    "additional_patterns": ["Uniswap V2", "Uniswap V3", "Curve"],
    "category": "AGGREGATOR",
    "tags": ["AGGREGATOR", "DEX", "ROUTER"]
}
```

### Pattern Scoring Algorithm

```python
def calculate_pattern_score(selectors: Set[str], pattern: dict) -> float:
    """
    패턴 매칭 점수 계산

    Score = (matched_count / total_pattern_selectors) * 100

    - 100%: 완벽한 매칭 (모든 핵심 함수 존재)
    - 70-99%: 높은 신뢰도 (대부분 함수 존재)
    - 50-69%: 중간 신뢰도 (일부 핵심 함수 존재)
    - <50%: 낮은 신뢰도 (소수 함수만 매칭)
    """
    matched = len(selectors & pattern["selectors"])
    total = len(pattern["core_selectors"])  # 핵심 함수만 카운트

    return (matched / total) * 100
```

## Pattern Update Process

새로운 프로토콜 추가 시:

1. **Selector 수집**
   ```bash
   # Etherscan에서 verified contract ABI 다운로드
   # 또는 cast를 사용한 추출
   cast interface <contract_address>
   ```

2. **Pattern 파일 업데이트**
   ```python
   # apps/bytecode-analyzer/src/core/new_protocol_patterns.py
   NEW_PROTOCOL_SELECTORS = {
       "0x12345678": "newFunction1",
       "0x9abcdef0": "newFunction2",
   }
   ```

3. **Matcher 로직 추가**
   ```python
   # apps/bytecode-analyzer/src/core/pattern_matcher.py
   def identify_protocol(selectors):
       # ... 기존 로직

       new_protocol_score = len(selectors & NEW_PROTOCOL_SELECTORS)
       if new_protocol_score >= 3:
           return {"protocol": "NewProtocol", "category": "DEX"}
   ```

## Known Patterns Library

현재 지원하는 총 250+ function selectors:
- **DEX**: ~120 selectors
- **Bridge**: ~60 selectors
- **Aggregator**: ~50 selectors
- **Helper**: ~20 selectors

## Related Documentation

- [Bytecode Analyzer Overview](bytecode-analyzer.md)
- [Tag Management Workflow](tag-management-workflow.md)
- [Custom Tag System](../investigation/tag/tag.md)
