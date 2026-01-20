---
title: Btc Clustering Research
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/blockchain"
---
# Btc Clustering Research

## TL;DR

비트코인 주소 클러스터링 휴리스틱 리서치 및 구현 방향.

- **핵심 휴리스틱**: Multi-input (co-spend), Change-address detection
- **예외 케이스**: CoinJoin 트랜잭션 필터링 필요
- **시각화 방향**: 클러스터 노드 + 사이드패널 상세 정보
- **구현 스택**: Union-Find, Neo4j, BlockSci

⏱️ Reading time: ~12 minutes

---

- 클러스터링 개념 리서치

  # 1) 정의

  **주소 클러스터링**은 블록체인 상의 개별 비트코인 주소들을 같은 실체(entity, 지갑·서비스·사람)가 소유했을 가능성이 높은 그룹(클러스터)으로 묶는 과정입니다. 목적은 ‘주소 단위’가 아니라 ‘실체 단위’로 자금흐름을 추적·분석하기 위함입니다. 이 방식은 Chainalysis 같은 상업 솔루션이 온체인 데이터에 태그(가령 거래소·믹서 등)와 휴리스틱을 결합해 대규모 지식 그래프를 만드는 핵심 단계입니다. ([Chainalysis](https://www.chainalysis.com/blog/chainalysis-data-accuracy/?utm_source=chatgpt.com))
    
  ---

  # 2) 전통적(가장 널리 쓰이는) 휴리스틱들 — 직관과 수식화

  아래 휴리스틱들은 학계·업계에서 널리 사용되는 기본 규칙들입니다.

    1. **Multi-input heuristic (동시입력 휴리스틱)**

       하나의 트랜잭션에 여러 입력(input)이 있을 때, 그 입력들에 적힌 모든 주소는 같은 소유자가 제어한다고 추정한다. (동시에 서명 가능하려면 키 소유자가 같을 확률이 높다는 가정) — Meiklejohn 등 초기 연구가 대표적. ([WIRED](https://www.wired.com/story/27-year-old-codebreaker-busted-myth-bitcoins-anonymity?utm_source=chatgpt.com))

    2. **Change-address heuristic (거스름주소 탐지)**

       보낸 사람이 잔돈을 자기 제어 주소로 돌려받는 패턴(출력 중 하나가 '변경' 주소일 가능성)을 찾아, 해당 변경 출력의 주소를 발신자 클러스터에 합친다. (변경 주소 판별 규칙은 지갑별/시기별로 다양) ([ResearchGate](https://www.researchgate.net/publication/347083664_Heuristic-Based_Address_Clustering_in_Bitcoin/fulltext/60513b7ea6fdccbfeae614d0/Heuristic-Based-Address-Clustering-in-Bitcoin.pdf?utm_source=chatgpt.com))

    3. **Address reuse (주소 재사용)**

       동일 주소의 반복 사용은 같은 소유자라는 강력한 신호. (그러나 재사용을 자주 피하는 현대 지갑 때문에 제한적)

    4. **Behavioral / temporal heuristics**

       거래 타이밍, 금액 패턴, 특정 서비스(예: 특정 거래소의 입금 패턴)와의 반복적 상호작용 등을 이용해 추가 결합.

    5. **Off-chain linking / tags**

       입금/출금 지점에서 얻은 KYC 정보·웹스크래핑으로 얻은 주소 태그를 단서로 클러스터 확장(예: 거래소 입금 주소군 = 그 거래소). Chainalysis 등은 온체인 휴리스틱 + 외부 데이터 결합. ([Chainalysis](https://www.chainalysis.com/blog/chainalysis-data-accuracy/?utm_source=chatgpt.com))


    참고: 휴리스틱은 경험적 규칙이므로 **false positives/negatives**가 발생한다는 점(특히 CoinJoin 등 혼합기법 앞에서는 취약)을 항상 인지해야 합니다. ([IEEE Computer Society](https://www.computer.org/csdl/journal/tq/2024/05/10399884/1TJtM0RZWxO?utm_source=chatgpt.com))
    
    ---
    
    # 3) 구현(실무) — 전체 파이프라인 (단계별)
    
    실제로 클러스터링 시스템을 만들려면 대략 다음 단계로 진행합니다.
    
    1. **데이터 수집/파싱**
        - 비트코인 블록체인(블록/트랜잭션/입출력)을 스캔해서 로컬 DB에 적재. (예: Bitcoin Core RPC, Blockstream API, archive node, BlockSci 등)
    2. **기본 그래프 구성**
        - 노드: 주소(address) 또는 출력(UTXO)
        - 엣지: 같은 트랜잭션에서 동시 입력으로 연결(=co-spend edge), change 후보이면 directed edge 등
    3. **초기 클러스터링 — Union-Find (Disjoint Set)**
        - Multi-input 휴리스틱을 만나면 해당 입력 주소들을 union(합침). 빠르고 incremental 하게 확장 가능. (대용량에 적합)
    4. **Change address detection 적용**
        - 트랜잭션 단위로 change 후보를 판단(예: 출력 수, 앞뒤 관계, 주소형태(P2PKH/P2WPKH 등), 금액 규칙)을 적용해 해당 주소를 발신 클러스터에 merge. (이 단계가 오류를 많이 만들 수 있어 보수적으로 설계) ([IET Research Journal](https://ietresearch.onlinelibrary.wiley.com/doi/am-pdf/10.1049/blc2.12014?utm_source=chatgpt.com))
    5. **그래프 기반 커뮤니티 탐지(옵션)**
        - 초기 union-find로 만든 덩어리를 그래프(주소간 간선 가중치 포함)로 보고 Louvain, Label-Propagation, Connected Components 등으로 추가 정제. (시멘틱한 ‘엔티티’ 분리/합병에 도움) ([Graph Database & Analytics](https://neo4j.com/docs/graph-data-science/current/algorithms/community/?utm_source=chatgpt.com))
    6. **반복적 확장(iterative expansion)**
        - 외부 태그(거래소, 서비스)와 매칭 → 해당 클러스터에 레이블 부여 → 레이블 있는 클러스터와 접촉한 주소를 더 합치는 식의 반복 작업. Chainalysis 스타일은 이 부분이 중요. ([Chainalysis](https://www.chainalysis.com/blog/chainalysis-data-accuracy/?utm_source=chatgpt.com))
    7. **후처리·평가**
        - precision/recall 평가 (표본으로 수동 라벨링), CoinJoin 탐지 결과와 비교, 보수적/공격적 파라미터로 재실행.
    
    ---
    
    # 4) 핵심 알고리즘·자료구조 (구체적 제안)
    
    - **Union-Find (Disjoint Set)**: multi-input 기반의 빠른 병합.
    - **그래프 DB / 라이브러리**: NetworkX(연구, 소규모), Neo4j + GDS(생산용 커뮤니티 탐지), Spark GraphX(대규모 분산). ([Graph Database & Analytics](https://neo4j.com/docs/graph-data-science/current/algorithms/community/?utm_source=chatgpt.com))
    - **Change detection rules (예시)**:
        - 트랜잭션 출력이 2개일 때: 보통 작은 쪽(수수료 제외) 또는 특정 스크립트 타입(예: 입력과 다른 스크립트 타입)이 변경일 가능성 → merge
        - 여러 출력일 때: 금액 패턴(균등 배분 등), 주소 유형 비교 등 복합 규칙 적용.
    - **Pseudo-code (단계요약)**
    
    ```
    for each tx in blockchain:
        inputs = tx.inputs.addresses
        union_all(inputs)   # multi-input heuristic
    
        outputs = tx.outputs.addresses, amounts, type
        change = detect_change(outputs, inputs, tx)
        if change:
            union(change_address, inputs[0])  # merge change with sender cluster
    
    ```
    
    (실제 구현은 UTXO 추적, 스크립트 타입 분석, 주소형식 판별, 입력이 서명된 키 타입 등 추가 정보 필요)
    
    ---
    
    # 5) 평가 지표와 검증 방법
    
    - **정확도(precision)**: 클러스터로 묶인 주소들이 실제로 같은 주체인지(수동 라벨링 또는 KYC 표시된 주소로 확인).
    - **재현율(recall)**: 동일 소유자 주소들을 얼마나 많이 묶어내는지.
    - **거짓 양성(false positive)**: 서로 다른 사용자 주소를 잘못 묶는 경우(특히 CoinJoin에서 발생).
        
        학계·산업계 최근 연구들은 휴리스틱의 한계와 CoinJoin의 영향 등을 정량적으로 평가합니다. ([arXiv](https://arxiv.org/pdf/2403.00523?utm_source=chatgpt.com))
        
    
    ---
    
    # 6) 한계와 회피(공격) 기법 — 무엇을 못하는가 / 무엇에 약한가
    
    - **CoinJoin / 믹서**: 여러 사용자의 입력을 하나로 합치는 CoinJoin 트랜잭션은 multi-input 휴리스틱을 오도(동일 소유로 잘못 병합)하거나, 반대로 클러스터링 품질을 심각히 떨어뜨립니다. 연구는 CoinJoin 탐지·특화 알고리즘을 제안하지만 쉽지 않습니다. ([IEEE Computer Society](https://www.computer.org/csdl/journal/tq/2024/05/10399884/1TJtM0RZWxO?utm_source=chatgpt.com))
    - **비대칭 지갑 행동**: 일부 HD 지갑은 변경주소를 생성하는 방식이 다양해 change heuristics가 틀릴 수 있음.
    - **거래소·중개 서비스의 대규모 풀(pooling)**: 거래소 입출금 방식(핫월렛 풀 등)은 ‘한 클러스터 = 거래소’ 가 되지만 내부 사용자별 구분은 불가.
    - **False positive 위험**: 공격적 규칙을 적용하면 다른 주체를 잘못 묶을 수 있으므로 법적·운영상 리스크 존재.
        
        (최근 논문들이 휴리스틱의 효능/한계와 개선안들을 분석함) ([arXiv](https://arxiv.org/pdf/2403.00523?utm_source=chatgpt.com))
        
    
    ---
    
    # 7) 산업적 관행 — Chainalysis 등은 뭘 더하나
    
    Chainalysis 같은 업체는 단순 휴리스틱 결과 위에 **대규모 태깅(서비스 주소 식별)**, **사건 기반 라벨링(예: 규제 기관·교환 데이터)**, **수동 검증/품질관리**를 더해 최종 ‘엔티티 그래프’를 만듭니다. 즉 자동 클러스터링 결과를 외부 데이터와 결합해 실무에 쓸 수 있는 신뢰도 높은 레이블을 붙이는 과정이 중요합니다. ([Chainalysis](https://www.chainalysis.com/blog/chainalysis-data-accuracy/?utm_source=chatgpt.com))
    
    ---
    
    # 8) 참고 구현 스택(오픈소스/툴)
    
    - **BlockSci**: 온체인 분석(연구용)
    - **Bitcoin Core RPC / Electrum / Blockstream API**: 블록/트랜잭션 로우 데이터 수집
    - **NetworkX / igraph / Neo4j + GDS / Spark GraphX**: 그래프 구성·커뮤니티 탐지
    - **예제 프로젝트**: `BACH`(GitHub) 같은 주소 클러스터링 구현 참고 가능. ([GitHub](https://github.com/semifredd0/Bach?utm_source=chatgpt.com))
    
    ---
    
    # 9) 권장 실습 계획(짧은 로드맵 — 예: PoC 2주)
    
    1. 블록체인 데이터(예: 최근 1M TX) 파싱 스크립트 작성 (Bitcoin Core or block parser).
    2. Multi-input union-find 구현으로 기본 클러스터 생성.
    3. 간단한 change-detection 규칙 1–2개 적용해 확장.
    4. 결과 일부(예: 거래소 알려진 입금 주소)로 precision 검사.
    5. CoinJoin 트랜잭션(Wasabi, JoinMarket 등) 필터링·검출 로직 추가 후 재평가.
    
    ---
    
    # 10) 핵심 출처(권장 읽을거리)
    
    - Chainalysis 블로그: 클러스터링 개념 및 실무 적용 설명. ([Chainalysis](https://www.chainalysis.com/blog/chainalysis-data-accuracy/?utm_source=chatgpt.com))
    - Meiklejohn et al., “A Fistful of Bitcoins” 관련 기사/요약(클러스터링 원조 연구 참고). ([WIRED](https://www.wired.com/story/27-year-old-codebreaker-busted-myth-bitcoins-anonymity?utm_source=chatgpt.com))
    - arXiv/학술 논문: 휴리스틱 평가 및 개선 제안(최근 연구). ([arXiv](https://arxiv.org/pdf/2403.00523?utm_source=chatgpt.com))
    - CoinJoin 관련 연구(효과 · 탐지 한계). ([IEEE Computer Society](https://www.computer.org/csdl/journal/tq/2024/05/10399884/1TJtM0RZWxO?utm_source=chatgpt.com))
    - Neo4j GDS 문서(커뮤니티 탐지 알고리즘 개요). ([Graph Database & Analytics](https://neo4j.com/docs/graph-data-science/current/algorithms/community/?utm_source=chatgpt.com))
- 과거 미팅 히스토리

  ### Action Item

    - 시각화
        - 클러스터의 특징에 대한 처리
            - 동적임
    - 오탐에 대한 안내
        - default clustering에 대해서 수정/해제/재정의 할 수 있는 기능 필요
    - 데이터 작업
        - 휴리스틱 방법론 적용
        - coinjoin tx는 제외하고 클러스터링 하는 방식으로
            - coinjoin인지 아닌지 판별하는 과정에서도 오탐이 발생할 가능성이 있다.
            - 오탐에 대한 리스크는 생길 수 밖에 없음
                - 이를 잘 안내하거나 핸들링 할 수 있는 방법이 잘 준비되어야겠다.

  ### 10월 23일(목) 미팅

    - virtual address를 하나 만들어서 (가상 노드 형태가 될 듯) 그 아래 클러스터에 포함된 노드를 모두 연결시키는 형태로
        - 혹은 라벨로
    - 시각적 표현에 대한 고민
        - Trace map
        - Relation graph

## Clustering 시나리오

- 시나리오
    1. co-spent heuristics를 통해 같은 transaction안에 포함된 Input들을 같은 대상이라고 가정하고 클러스터링 한다.

       ![스크린샷 2025-10-22 오후 6.50.21.png](attachment:9f5f72ae-a33d-4bf4-8bbf-701887a24524:스크린샷_2025-10-22_오후_6.50.21.png)

    2. 이 때 coinjoin transaction은 별도 식별하여 제거한다.
        1. 식별 방법은? Input에 동일한 금액으로 여러 건이 잡힌 경우를 coinjoin으로 인식한다. (?)
    3. 이 때 Input은 1개의 클러스터로 생성되고, output은 m개가 된다.

       (Clustering1 contains A1, A2, A3 addresses)

       ![image.png](attachment:38ecaf71-acfb-4806-9d70-4d9de77b0afc:image.png)

    4. Clustering1 에서 m개의 output으로 전송된 금액들을 추적하기 시작한다.

    ---

  예시

    - 다음 비트코인 트랜잭션에서 발생한 자금흐름에 대한 추적을 수행하고 싶음 (2cddeb8e40086cb8fae1d140ea939af95c9f42f46b2f4e372c7fe855cb9e4afa)
    - 이 때, 클러스터링 되지 않은 조회 결과는 11개의 input과 1개의 output으로 노출됨

      ![image.png](attachment:0745141e-97d9-4852-9ad8-ca88f7b55648:image.png)

    - 이걸 그래프로 추적하면 다음과 같이 나타남.

      ![image.png](attachment:d3a718bf-9fcb-47a0-9243-884e821893ff:image.png)

    - 이 때, input에 있는 주소들이 같은 대상인지 확인되지 않아서 해당 tx에서 금액을 어떻게 배분해 추적해야 하는지 결정하기 어려움
    - 만약 co-spent heuristics를 통해 클러스터링을 하게 되면 input을 동일한 대상으로 묶을 수 있음

      ![image.png](attachment:d791a527-7a94-4127-88c6-2516ed542dda:image.png)

    - 이렇게 클러스터링을 하게되면 2가지 지점에서 이점이 있다.
        - 첫 째, input 주소들을 한 클러스터로 모아 transfer trace를 간편하게 할 수 있음
        - output 2 곳으로 분산한 비율을 명확하게 산정할 수 있음
    - Trace 시에는 FIFO를 이용함
    - Clustering을 통해 Input 주소를 묶은 경우, 타겟 주소까지의 흐름 예시

      ![image.png](attachment:fd2c0984-8c57-494d-9e4b-ef7332a799f0:image.png)

    - 만약 Cluster1에 포함되는 주소가 다음 tx에도 포함되어 있는 경우에는 기존 Cluster에 새로운 주소를 포함시킨다.

      ![image.png](attachment:a5f11334-c08f-41d5-99a8-82b622651e1d:image.png)

      Cluster1 노드로 transaction을 연결한다.

      ![image.png](attachment:0c7d9898-83fe-4db2-82c2-de997e5ef00d:image.png)



---

## 현황

<aside>

- 비트코인 클러스터링을 지원하지 않기 때문에 동일집단 자금 전송등을 추적할 수 없다.
- 비트코인 전송에 대한 명확한 추적이 어렵다.
</aside>

## 개선방향

- 비트코인 클러스터링을 지원한다.
- 여러 방법론 중 co-spent heuristics 기반으로 클러스터링을 수행한다.
    - coinjoin 케이스는 예외처리하기 위한 방침을 세운다.
- 이를 표현하기 위한 시각화를 반영한다.
    - 클러스터 표현을 위한 노드 정의
    - 클러스터 선택, 해제
    - 오탐, 추정에 대한 안내
        - possible cluster, assumed cluster 등으로.

### 1. 검색결과

### 2. 클러스터 노드

<aside>

- 클러스터 노드를 신규 개발해 적용한다.
</aside>

**이런 그래프를**

![image.png](attachment:8be09163-50ff-4a4c-8911-96d593efcd8f:image.png)

**이렇게 변경해서 노출할 수 있도록.**

![image.png](attachment:3ec74026-ca05-4ed8-9e93-03e27fef45b0:image.png)

- 클러스터 노드는 다음과 같은 정보를 갖는다.

  ![image.png](attachment:27da6a77-a81d-4383-b460-fade033ddbff:image.png)

  | idx | 내용 | 설명/예시 |
      | --- | --- | --- |
  | 1 | 노드 디자인 | 클러스터 노드임을 식별할 수 있는 구분된 노드 디자인 필요 |
  | 2 | 비트코인 심볼 | 기존대로 유지 |
  | 3 | 클러스터 심볼 | 클러스터 노드를 식별할 수 있는 심볼 이미지를 만들어 삽입 |
  | 4 | In/Out 정보 | 기존대로 유지 |
  | 5 | Nametag | - Nametag 있는 경우: 해당 클러스터의 이름(대표 라벨 정보)을 보여준다.
    - Nametag 없는 경우: **Cluster Node**라고 표현한다.
      모든 클러스터 노드에 대해서 동일하게 표현 |
      | 6 | Address | **대표 주소 입력이 필요한데,**
    - Cluser1 등으로 cluster ID를 부여할 수 있을지?
    - 혹은 해당 클러스터에 포함된 주소 중 임의의 1개를 표현해야 할지? |

**라벨 정보**

- 클러스터 노드에는 별도의 라벨을 표시하지 않는다.

### 3. 노드 상세 패널

<aside>

- 클러스터 노드를 선택하게 되면 좌측 사이드패널이 노출된다.
- 사이드패널은 기존 노드와는 다른 정보를 보여줘야 한다.
</aside>

1. 클러스터 노드를 선택 시 2개의 depth로 구분해 사이드 패널 정보를 보여준다.
    1. `Depth1` 클러스터에 포함된 주소 목록 및 기본 통계 페이지

       ![image.png](attachment:d0c4794d-a750-41a1-a129-af962baefedd:image.png)

       | idx | 내용 | 설명/예시 |
               | --- | --- | --- |
       | 1 | Nametag | 해당 클러스터를 대표할 수 있는 네임태그.
        없는 경우 Cluster Node |
       | 2 | Address | **대표 주소 입력이 필요한데,**
        - Cluser1 등으로 cluster ID를 부여할 수 있을지?
        - 혹은 해당 클러스터에 포함된 주소 중 임의의 1개를 표현해야 할지? |
          | 3 | 통계 데이터 | 클러스터의 모든 지갑 주소를 대상으로 아래 집계 데이터를 노출한다.
        - Activity
        - Total transferred |
          | 4 | Containing Addresses  | 해당 클러스터에 포함된 주소 목록 |
          | 5 | 주소별 상세로 이동하기 | 각 주소별로 상세 페이지로 이동할 수 있음 |
          | 6 | 페이지네이션 | 페이지네이션 |

    2. `Depth2` 각 주소별 상세 통계 페이지

       ![image.png](attachment:a3bd0939-2a35-4cfc-b2ae-96eae60f756b:image.png)

        - 기존과 동일

### 4. 엣지 상세 패널

<aside>

- `클러스터 노드 → Output 주소`로 흘러간 transfer 정보를 노출한다.
- 기존 패널과 큰 차이 없음
</aside>

1. Cluster → Output transfer에 대한 상세 패널

   ![image.png](attachment:cc64eeca-e419-4123-b40e-a48bd83b91d0:image.png)

   | idx | 내용 | 설명/예시 |
       | --- | --- | --- |
   | 1 | Nametag 및 Address 정보 | 클러스터 노드에 대한 정보를 노출 |
   | 2 | 대상 비트코인 주소 정보 | 기존과 동일 |
   | 3 | 해당 엣지의 트랜잭션 정보 | 같은 tx내의 Input을 묶어서 보여주므로 어차피 하나의 tx hash를 갖게 됨.
    다만 Value, Amount는 전체 총합을 보여주어야 함 |

### 5. 그래프 정보
