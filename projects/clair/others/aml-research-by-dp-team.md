---
title: 요약
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
---
# 요약

## TL;DR

DataPlatform팀의 AML/FDS 리서치 자료로, Clair 데이터 발전 방향 참고용.

- **핵심 개념**: FRAML (FDS + AML 통합 솔루션)
- **접근 방식**: Rule → ML → Graph-based DL 순차 구현
- **국내외 벤더**: Chainalysis, TRM Labs, Uppsala Security 등 비교
- **데이터 범위**: 온체인 → +마켓데이터 → +오프체인

⏱️ Reading time: ~20 minutes

---

이 문서는 옆팀인 DataPlatform팀의 리서치자료 및 로드맵을 담은 문서이며, clair의 데이터부분이 미래에 어떻게 생성될 정도의 참고용 문서.

## 1. 배경

1. 금융 규제/수사 대응이 `탐지` → `탐지+리포팅` 으로 진화 중인 상황
    - 크립토 생태계에서는 불법 자금을 세탁하는 것도 더 편리해짐
2. 의심 거래(자금 세탁, 이상 거래)에 대한 리포팅에 설득력을 뒷받침할 데이터 플랫폼의 필요성
    - 자금세탁방지(AML, Anti-Money Laundering)와 이상거래탐지시스템(FDS, Fraud Detection System)는 금융 범죄를 막기 위한 시스템이지만 목적과 역할이 다름

| **구분** | **AML (Anti-Money Laundering)** | **FDS (Fraud Detection System)** |
| --- | --- | --- |
| **목적** | '자금 세탁'을 방지하는 것
마약 밀매, 탈세, 테러 자금 조달 등을 막기 위함 | 이상 금융 거래를 탐지 / 차단하는 것
스캠, 피싱 사기 등을 막기 위함 |
| **주요 활동** | 고객 확인 제도(KYC), 거래 확인 제도(KYT), 의심 거래 보고(STR), 고액 현금 거래 보고(CTR) 등 법규 준수를 위한 보고 활동 수행 | 이상 거래를 즉시 차단하고, 고객에게 확인 전화를 하는 등 사기를 예방하기 위한 조치를 취함 |
| **탐지 시점** | 이미 완료된 거래 패턴과 구조를 분석 | 거래 발생 즉시 실시간 탐지 / 차단 중점 |
| **분석 대상** | 고객 정보, 거래 내역, 자금 출처 등 광범위 데이터 분석 | 주소 정보, 거래 정보(평소와 다른 거래 내용) 등 개별 거래 데이터 분석 |

## 2. 결론

어떤 시스템이 필요?

**FRAML(FDS + AML)**

<aside>
💡

범죄 수법의 고도화로 사기와 자금 세탁의 복합적으로 발생하는 경우에 대비해 두 시스템이 서로 보완적인 역할을 수행하도록 FDS와 AML의 기능을 통합한 `FRAML` (FRaud and Anti-Money Laundering) 솔루션

</aside>

- FRAML 플랫폼을 통해 의심 거래, 자금 세탁 거래에 대한 통합된 의사 결정
- 규칙 기반 시스템으로 빠르게 도입 → ML/DL로 정밀도 향상(오탐 지양)을 목표
    - `확장성`을 고려한 하이브리드(Rule+ML) 플랫폼

## 3. 주의

**Challenge**

1. `의심거래 검출 방법`은 대외비로서 사내에서도 일부 조직만이 공유하는 기밀사항
    - 모방 범죄나 활용을 막기 위해, 검출 방식을 내/외부로 유출되지 않도록 관리
    - 즉, 캐치업 전략을 통한 후발 주자 이점이 크지 않다
2. `도메인`에 대한 지식의 중요성
    - 금융권에서는 AML, FDS 전담팀이 각기 존재
    - 순차적 목표 지향 필요: 도메인 이해 → 규칙 정의 → ML/DL 서비스 제공
    - 과거 불법 거래 사례를 바탕으로, 대응 방법에 대한 사내 팀/인력의 지속적인 캐치업 필요

**데이터 범위 별 작업 가능 영역**

| **데이터 범위** | **AML 가능 작업** | **한계** |
| --- | --- | --- |
| 온체인 | KYT/경로점수, 패턴룰(필체인/브리지/DEX), 기본 클러스터링, 경보/대시보드 | 신원 부재, 오탐 관리 필요 |
| +마켓데이터 | 오탐 감소(맥락보정), 시장남용+세탁 결합 탐지, 가치기반 점수 | 계정단위 결론은 여전히 불가 |
| +오프체인 | 계정/고객 단위 AML 결론 | 접근권한, 컴플라이언스, 거버넌스 부담 |

## 4. 방법

순차적인 구현으로 사내 FDS, AML 관련 도메인 지식 향상 도모

- 규칙 기반 접근법 → ML 기반 접근법 → 딥 러닝(+그래프 기반) 접근법

| **방법론** | **장점** | **단점** | **데이터/운영 요구사항** | **성능/리스크** |
| --- | --- | --- | --- | --- |
| Rule-based approach | 규제 친화(재현성/설명 용이), 설정 즉시 효과, 데이터 라벨이 적어도 운용 가능, 임계치/시나리오로 빠른 통제 | 오탐↑(경직된 조건), 수법 변화 적응 느림, 룰 폭증/상충, 우회 용이 | 데이터 품질 관리 + 케이스 운영만으로도 시작 가능, 룰 거버넌스/버전관리 필수 | 초기에 리콜↑/정밀도↓ 경향, FP(거짓양성) 비용 부담, 룰 드리프트/중복 |
| ML-based approach | 확률 출력으로 선별/우선순위화 우수, 비선형/상호작용 포착, 설명력 유지(피처), 비교적 낮은 지연 | 라벨 의존(STR/사건 태깅), 데이터 쉬프팅에 민감, 피처 관리/재현성 관리 필요 | 비교적 정형 파이프라인, 학습/검증/모델위험관리 체계, 합성/시뮬 데이터로 희소 양성 보완 가능 | 잘 튜닝 시 오탐↓/탐지율↑, A/B 챌린저 운영 용이, 해석(피처 기여) 제공 가능 |
| Graph-based Deep Learning approach | 관계/흐름/시계열을 통합 학습(라돈 머니 플로우, 뮬 네트워크 포착), 멀티체인/멀티엔티티 맥락 탐지에 강함 | 인프라/전문성 요구↑, 설명가능성 부담, 온라인 실시간 지연/비용, 데이터 계보/버저닝 복잡 | 트랜잭션 그래프/지식그래프 구축, 피처/서브그래프 추출, MLOps+GraphOps, 고성능 스토리지/캐시,
학습/검증 데이터, MLOps(서빙 아키텍쳐) | 신종 수법 포착력↑, 운영 복잡도↑, 
대응을 위한 국소 설명/사후룰 병행 필요
해석 제공을 위한 방법론 필요성(XAI),
운영 복잡도(모델 레지스트리, Resource) |
- **AML 서비스 기업 제품들**

  **국내**

  | **벤더** | **접근 방식** |
      | --- | --- |
  | Uppsala Security | 하이브리드(ML + 룰) |
  | CODE | 룰 기반 |
  | OCTA Solution | 룰 기반 |
  | S2W (EYEZ) | 룰 기반 |

  **국외**

  | **벤더** | **접근 방식** |
      | --- | --- |
  | Blockchain Intelligence Group (BIG) | 하이브리드(AI + 룰) |
  | Chainalysis | 하이브리드(ML + 룰) |
  | TRM Labs | 하이브리드(ML + 룰) |
  | Elliptic | 하이브리드(ML + 룰) |
  | Merkle Science | ML 기반 |
  | AnChain.AI | ML 기반 |
  | CipherTrace (Mastercard) | 룰 기반 |
  | Crystal (Bitfury) | 룰 기반 |
  | Coinfirm | 룰 기반 |
  | Scorechain | 룰 기반 |
  | VerifyVASP | 룰 기반 |
  | Notabene | 룰 기반 |
  | Sygna (CoolBitX) | 룰 기반 |
  | Shyft Network (Veriscope) | 룰 기반 |
  | TRISA (오픈소스) | 룰 기반 |

**FRAML 운영 모델**

![image.png](attachment:47a55bda-c235-464d-be8d-6c50ae763915:image.png)

1. 공동 조사: 알려진 사기 이벤트, 자동화된 시스템 경보가 공용 사례(AML, FDS) 관리 시스템으로 수집.
2. 자동화된 경보 선별: 개별적인 탐지 이벤트가 공통의 스코어 및 우선순위 지정 방법으로 통합.
3. 오케스트레이션: 외부 데이터(OSINT 등)를 실시간으로 수집 및 현재 프로파일과 과거 데이터를 보완.
4. 포괄적 모니터링: 머신러닝 모델 배포에 모델 거버넌스가 중요.

## 5. Next  step

**규칙 기반 시스템**

**설계 & 단계**

- [Rule based detection system](https://www.notion.so/Rule-based-detection-system-288644f6c0fe80568788c7297850819c?pvs=21)

[타임라인](https://www.notion.so/292644f6c0fe80fda10cf4b5638db0b7?pvs=21)

**주요 메트릭**

- Latency: 검출까지 걸리는 시간
- Explainability: 이상 거래 판단 근거 타당성

---

# 자금세탁방지(AML) 제도

**자금세탁방지**(AML, Anti-Money Laundering)란 불법적으로 취득한 재산을 합법적으로 취득한 것처럼 위장하는 과정을 적발하고 예방하는 제도. 온라인 결제, 전자화폐 등 비대면 거래가 늘어나면서 결제가 더 편리해졌지만, 불법 자금을 세탁하는 것도 더 편리해짐.

- 기존 전통적 자금 세탁 방법은 일반인들은 생성하는 방법도 잘 모르는 대포 통장을 통해 이루어졌지만, blockchain 생태계에서는 EOA를 이용해 누구나 마음먹은만큼 생성할 수 있기 때문에 범죄에 더 쉽게 이용 가능
- 다만, blockchain 생태계는 모든 거래 정보를 담고 있는 원장을 가지고 누구나 들여다 볼 수 있어 불법 거래에 이용된 자금을 추적하는데 용이

- 자금세탁 프로세스
    1. 불법 자금의 유입
    2. 자금 출처 은폐
    3. 합법 자금으로 전환
- 자금세탁방지 카테고리
    1. 고객확인제도: `KYC`(Know Your Customer)
        - 고객의 신원을 확인하고, 거래 목적과 자금의 출처를 파악하며, 위험도를 평가
    2. `KYT`(Know Your Transaction)
        - 금융 거래를 모니터링하고 추적하는데 사용하는 프로세스
    3. 의심거래보고제도: `STR`(Suspicious Transaction Report) or `SAR`
        - 자금 세탁이 의심되는 거래를 발견하면 보고
    4. 고액현금거래보고제도: `CTR`(Currency Transaction Report)
        - 법으로 정해진 기준 초과 자산 거래의 경우 해당 거래 보고 (법적 기준치: https://www.kofiu.go.kr/kor/policy/amls04.do)

---

## 크립토 AML 히스토리

**2009–2013**: 태동기 – 비트코인은 장부가 공개된 현금

- 비트코인은 계정실명은 없지만, 거래장부는 모두 공개
- 정책 변곡점: 2013년 FinCEN 가이드 – 가상통화 교환 AML 의무 적용 선언. 크립토 사업자를 제도권으로 끌어들인 첫 분기점.

**2014–2018**: 위험 인식 – 가상자산 리스크를 규정하기 시작

- FATF 2014 보고서: 가상통화의 정의·리스크 프레이밍. 각국이 법체계 편입 준비.

**2019–2021**: Travel Rule 도입

- FinCEN 2019 종합가이드: CVC(가치가 있는 가상통화) 관련 AML 의무를 체계화.
- FATF Travel Rule을 VASP로 확장: 송/수신자 정보를 함께 전송·보관해야 한다는 국제표준 확립(2021 업데이트에서 스테이블코인/P2P/감독협력까지 상세화). 크립토 AML의 세계 공통 언어가 정해진 시점.
- EU도 동조: TFR(자금이체규정) 2023/1113으로 크립토에 Travel Rule을 직접 적용. MiCA로 발행·서비스 규율.

**2017–2020**: 학문으로서의 온체인 분석 전환

- 오픈 데이터/도구 등장: Elliptic 라벨링 데이터셋(2019) 공개 → 학계가 그래프 신경망(GNN)으로 자금세탁 탐지 연구 폭발. “주소→거래→주소”를 노드와 엣지로 보고 이웃관계, 시계열을 같이 학습.
- 그래프 기반 AML 연구의 출발: FlowScope(2020) 등 그래프, 서브그래프로 패턴을 찾는 접근 확산.

**2022–2023**: 믹서와 제재의 정면충돌

- 제재 집행의 변곡점: OFAC가 Blender.io(22.5), Tornado Cash(22.8), Sinbad(23.11)를 제재. 믹서의 제도권 리스크가 실체화.
- 집행 협력: EUROPOL의 ChipMixer 적발(23). 믹서→브리지, DEX로 우회 전술이 늘어남.

**2023–2025**: 크로스체인, 스테이블코인 시대로 전환

- 체인 호핑(Bridge/DEX/스왑) 급증: [Elliptic 2025](https://www.elliptic.co/hubfs/The%20state%20of%20cross-chain%20crime%202025/The%20state%20of%20cross-chain%20crime%202025%20-%20FINAL.pdf?utm_source=chatgpt.com) —크로스체인 자금세탁이 주류화(누적 218억 달러 이상 식별). 분절된 다중 체인 위를 빠르게 건너뛰는 패턴이 표준화.
- 스테이블코인의 역할: 2024년 불법 거래량의 다수가 스테이블코인에서 관측(Chainalysis). 다만 전체 스테이블코인 거래의 99% 이상은 합법적이라는 평형 시각도 존재(TRM). “리스크가 모이는 곳” vs “규제·동결이 쉬운 토큰”이라는 딜레마가 부각.
- 토네이도캐시 SDN 해제(2025.3.21): OFAC가 프로토콜 제재를 해제(개발자 제재와 형사절차는 별개)

---

## 크립토 AML 전환점

- VASP 규제, Travel Rule
    - FATF(2020) Virtual Assets Red-Flag Indicators – 레드플래그 체크리스트: 가상자산에서 이상 신호는 거래, 패턴, 익명성, 송수신자, 자금원천, 지리로 정리
    - FATF(2021) Updated Guidance for VAs & VASPs – 각국 규제 설계의 뼈대: Travel Rule/스테이블코인/P2P/감독에 대한 운영 지침서
- 온체인 분석(그래프/포렌식)
    - 2017~: 블록체인 클러스터링·포렌식 도구 확산 → 2019 Elliptic 데이터 공개로 학술 붐 → 2020~:  GNN, 서브그래프, 시계열 융합으로 고도화
- 믹서, 프라이버시, 제재
    - 2022~2023: 믹서 제재(Blender, Tornado, Sinbad)로 정책 집행의 시험대. 2025: Tornado SDN 해제로 “코드 제재 가능성” 논쟁에 법적 이정표.
- 크로스체인, 스테이블코인
    - 2024~2025: 체인호핑, 스테이블코인 악용이 두드러짐. 다만, 스테이블코인 전체는 대체로 합법적 사용(약 99%)이 압도적. 동결, 회수 역량과 남용 리스크가 동시에 커짐.

---

# 전통적 AML vs 크립토 AML

- 전통적 AML: 은행 창구(오프체인)에서 사람, 서류를 바라봄
- 크립토 AML: 블록체인(온체인) 위에서 주소→지갑→엔티티를 그래프(네트워크)로 흐름의 패턴을 잡는 일
    - 규제는 Travel Rule 같은 “정보가 함께 이동해야 한다”는 원칙으로 정리
        - Travel Rule

          국제자금세탁방지기구(FATF)의 권고안에 따라 가상자산사업자(VASP)가 일정 금액 이상의 가상자산을 이전할 때 송금인과 수취인 정보를 의무적으로 교환해야 하는 규제

          **목적:** 가상자산 거래의 투명성을 높이고, 자금세탁, 테러자금 조달 등 불법 행위를 방지

          ![image.png](attachment:51af19fc-e0ba-48bf-aeb0-bca94f9700ee:image.png)

            - **정보 교환 의무:** 가상자산을 송금하는 VASP는 수취인 정보를 수신 VASP에게 전달해야 함
            - **고객 신원 확인(KYC):** 송금인과 수취인 모두 자신의 신원을 확인받아야 함
            - **금액 기준:** 특정 금액(국내 100만 원) 이상의 가상자산 거래에 적용되며, 국제 기준은 1,000유로
    - 분석은 그래프+시계열+크로스체인으로 진화

| **항목** | **전통 금융 AML** | **크립토 AML** |
| --- | --- | --- |
| 데이터 가시성 | 비공개 원장(은행 코어, 결제망). SAR/STR 중심 사후 모니터링 | 공개 원장(on‑chain), 주소, 토큰 흐름 전부 열람 가능 |
| 고객 식별(KYC) | 계좌 개설,거래 시점에 금융기관이 직접 수행 | VASP(CEX/커스터디), 발행사, 온/오프램프에서 수행, 트래블 룰 병행 |
| 모니터링 단위 | 고객,계좌,거래 | 주소(Address),클러스터(Entity),UTXO/토큰,스마트컨트랙트 이벤트 |
| 개입 지점 | 은행 내부 룰/제재 스크리닝/상호주의 | 오프램프(현금화), 브리지/DEX(체인 간 이동), 발행사(동결) |
| 규제 프레임 | FATF 40개 권고안, 국가 AML 법제, SAR 체계 | FATF 가상자산, VASP 가이드, EU TFR(2023/1113) MiCA(2023/1114) 등 |
| 핵심 리스크 이동 | TBML, 페이퍼 컴퍼니, 펀넬계좌 | 믹서/코인조인, 체인‑호핑(브리지, 스왑), DeFi 레이어링, 필 체인(peel chain) |

---

## 전통 VS 크립토: 자금 세탁 **패턴과 방지법**

### 전통적 패턴

- 분할입금(Structuring/Smurfing), 차명·페이퍼컴퍼니, 무역기반 자금세탁(TBML), 현금집약 업종 악용 등.
- 방지법: KYC, CDD, 제재, PEP 스크리닝, 룰 기반 모니터링, STR/CTR 체계, FIU-수사공조

---

### 크립토 패턴

![image.png](attachment:3adbe9db-48bd-490c-9613-1cffe200a56f:image.png)

출처: https://proceedings.neurips.cc/paper_files/paper/2023/file/5f38404edff6f3f642d6fa5892479c42-Paper-Datasets_and_Benchmarks.pdf

- Structuring: 보고 의무를 피하기 위해 의도적으로 소액으로 예치하는 것
- Smurfing: 자금 발각을 피하기 위해 거액의 자금을 은닉하기 쉬운 소액으로 쪼개는 것
    - 뻐꾸기 스머핑(Cuckoo sumerfing): 부주의한 사람들의 계좌를 통해 불법 자금을 이체하는 것
- 필 체인(Peel chain): 큰 UTXO에서 일정액을 반복 “벗겨내며” 다수 주소로 분산. 양파껍질 벗기듯 흩뿌리는 전형적 UTXO 세탁법.
- 믹서/코인조인/프라이버시코인: 믹싱, 링서명, 제로지식으로 소스 추적을 약화. 2022–2023년 제재, 단속의 직접 표적이 됨.
- 체인 홉핑 & 브리지/DEX: Travel Rule, KYT를 피하려 멀티체인 경로 세탁. “브리지 → DEX → 스테이블코인” 조합이 흔함.
- 스테이블코인 남용: 속도, 유동성, 가격안정 덕에 악용도 쉬움. 동시에 발행사가 주소 동결로 대응(USDT/USDC).

---

### 크립토 자금 세탁 분석 & 방지 방법

- 그래프 관점: 주소→거래→주소를 노드/엣지로, 클러스터링(같은 엔티티 추정), 커뮤니티 탐지로 엔티티 레벨을 만든 뒤 패턴 파악. Elliptic 데이터로 시작된 GNN 기반 분류가 표준이 됨
- 시간 관점: window 관점으로 급격한 분할, 재조합을 추적(필 체인, 팬인/팬아웃, 급격한 체인 이동).
- 크로스체인 관점: 브리지 이벤트를 기준으로 체인 간 전이(토큰 래핑/스왑) 연결. bridge가 리스크 집중 구간
- 규제 관점: Travel Rule 준수—송/수신자 정보를 VASP 간 전송/보관(FATF). 온체인 지갑주소 정보와 오프체인 KYC를 매칭해야 진짜 엔티티 리스크를 볼 수 있음
- 레드플래그 관점: FATF가 정리한 가상자산 레드플래그(2020): 모니터링 규칙에 필요
    1. **거래 패턴:**
        - **불규칙하고 비정상적인 거래**: 논리적인 사업 설명이 없는 비정상적인 거래 패턴, 특히 빈번하게 발생하거나 규모가 큰 거래.
        - **이해할 수 없는 패턴**: 의도적으로 거래를 분할하거나 복잡한 믹싱 기술을 사용하는 등의 거래 패턴.
    2. **거래 규모:**
        - **비정상적인 규모의 거래**: 사업상 합리적인 설명 없이 대규모로 이루어지거나 자주 발생하는 거래.
    3. **송신자 또는 수신자 프로필:**
        - **비정상적인 행위**: 감시 목록에 있는 인물, 계좌 정보가 불확실한 경우, 또는 다른 자금세탁 징후와 연관된 송신자/수신자의 활동.
    4. **자금원:**
        - **불법 활동과의 연관성**: 자금의 원천이 범죄 행위와 연관될 가능성이 있는 경우.

---

### AML 필요 데이터 사전 정의

크립토 AML을 위한 필요 데이터들을 나열

- 일반 필드
- 주의 필드: 논의 필요 부분

| **카테고리** | **데이터 범위** | **요구 사항** | **예시** | **비고** |
| --- | --- | --- | --- | --- |
| `CTR` | On chain | 특정 주소 A에서 다중 주소(Fan-out)로 특정 기간에 거래한 총 금액 | 일시, 기간, from, to_group, 금액 |  |
| `KYC`  | On chain
(제제 리스트) | 범죄 가담 의심 거래, 계정 or 수 | 일시, 거래 정보, 계정 정보 |  |
| `STR`/`SAR` 후보 (규칙 필) | On chain
(제제 리스트) | 특정 계정의 비정상 패턴 출력 | 주소, 기간, 비정상 거래 ID |  |
| `STR`/`SAR`  | On chain | - 입/출금 내역의 급격한 증감 | 비정상 거래 ID, 시간, from, to, 입/출금 금액 |  |
| `STR`/`SAR`  | On chain | - 이상 시간대에 거래 발생 | 비정상 거래 ID, 시간, from, to, 입/출금 금액 |  |
| `STR`/`SAR` | + Market Dataa | - 인증되지 않은 거래 방식의 거래 발생(신뢰할 수 없는 CEX 이용 등) | 비정상 거래 ID, 시간, from, to, 입/출금 금액, 신뢰할수없는 엔터티 |  |
| `KYT`  | On chain | 특정 거래의 AML 탐지 결과에 대한 경로/규칙/지표 제공 | 유저 ID, 탐지 ID, 규칙 ID, 경로스냅샷, 지표 |  |
| `KYC`  | On chain | 특정 계정의 과거 경고/제재 이력 검색 | 계정, 과거 경고 ID, 일자 |  |
| `KYT`  | On chain | 특정 계정의 거래 내역 정보 검색 
(지정된 날짜 or 기간에 A와 거래한 금액/수 Top N) | 계정 A, 계정 A ↔ Top N 거래 주소, 관계 유형, 금액, 경로, 거래 수, 기간 |  |
| `CTR`  | + Market Data | (대량 현금화 경보) 짧은 기간 거래소 유출 검색 | 일자, 거래소, 최근 기간(N일) 유입/유출 합, 변동률 |  |
| `KYT`  | On chain | 자금세탁 패턴 매칭 | 패턴 ID(예: Scatter-Gather), 매칭점수, 관련tx 집합 |  |
| `KYT`  | On chain | (Scatter-Gatter) A → N명 → B (쪼갠 후 모음) | 일자, from_list, to_group, 기간, 보낸 총 금액, 받은 총 금액, 총량 보존율 |  |
| `KYT`  | On chain | (Layering or Peeling-Chain) 금액 조금씩 떼어내며 연쇄 이동 | 일자, from, 경로 ID, to, 기간, 금액, 잔액 감소 크기, 평균 잔액 감소율 |  |
| `KYT`  | On chain | (Fan-In) 다수 소액을 한 곳으로 모음 | 일자, from_list, to, 기간, 금액 |  |
| `KYT`  | On chain | (Fan-Out) 한 곳에서 다수로 분산 | 일자, 기간, from, to_group, 금액 |  |
| - | On chain | 특정 주소 A에서 특정 주소 B로 거래한 총 금액 | 일시, from, to, 금액 |  |
| `KYT` | On chain | (Cycle/Round-Trip) A → B → … → A | 일시, from, tx 거래 내역, 금액, 총량 보존율 |  |
| `KYT` | On chain | (Structuring) 소액 거래 여러 건 발생 | 일시, from, to_group, 기간, 총 금액, 평균 금액, 거래 수 |  |
| `KYT` | On chain | (Bridge-Hopping) 체인 간 브릿지 경유 세탁
- A(chain1) → bridge → B(chain2) | 일시, from, to, bridge, chain1, chain2, 금액 |  |
| `KYT` | On chain | 비정상 가스/수수료 탐지 | 주소, 가스사용/한도, 평균대비편차 |  |
| `STR`/`SAR` | On chain | 믹서/텀블러 접촉 여부 및 비율 | 주소, 믹서 엔터티, 총유입/출, 비율, 최초/최근시점 |  |
| `KYC` | On chain
(제제 리스트) | 국가/거주지/거점 거래소가 고위험 관할지역 목록과 매칭 | 주소/엔터티, 관할코드 | https://www.fatf-gafi.org/en/topics/high-risk-and-other-monitored-jurisdictions.html

- https://www.fatf-gafi.org/en/publications/High-risk-and-other-monitored-jurisdictions/increased-monitoring-june-2025.html
- https://www.fatf-gafi.org/en/publications/High-risk-and-other-monitored-jurisdictions/Call-for-action-june-2025.html |
  | `KYC` | On chain
  (제제 리스트) | OFAC/UN/EU 등 제재리스트 매칭 | 주소/엔터티, 제재리스트ID, 매칭유형(직접/간접) |  |
  | `KYC` | + Market Data | (거래소 온램프) 피아트 온/오프램프 경유 여부 및 금액 | 주소, 거래소 엔터티, 입/출금합, 거래쌍, 수수료 |  |
  | `KYC` | On chain
  (제제 리스트) | 오염도(taint) 전파율/전이거리 | 소스라벨, 대상주소, 전이비율, 홉수, 경로증거 | 사기 거래 연루 → Taint, 잠재적 의심 표시 |
  | `KYC` | On chain
  (제제 리스트) | 피싱 라벨/도메인/스캠 컨트랙트 접촉 | 피해주소, 스캠계정/도메인, 접촉 tx, 손실액 |  |
  | `STR` | On chain
  (제제 리스트) | (고위험 자산쌍) 토큰 스왑 중 HR 토큰/풀 노출 | DEX풀 ID, 토큰쌍, 가격 이상치, 볼륨 급증 | **HR 토큰: 정책상 고위험**으로 분류된 토큰 리스트

- 직접 페어: USDC ↔ High Risk Token (풀에서 바로 스왑)
- 멀티홉(라우터/어그리게이터) 경우: USDC → WETH → HR Token → WETH → USDT(한 홉이라도 HR 토큰이 있으면 노출)
- LP(Liquidity Pool) 상호작용: HR 토큰이 포함된 풀과 상호작용 → 노출
- 브릿지 래핑/파생: 브릿지에서 만들어진 wrapped HR 자산 → 노출 |
- 데이터 통합 방식 예

  **데이터 일반화를 위한 방법**

  | 영역 | 테이블/뷰 | 핵심 컬럼(예시) |
      | --- | --- | --- |
  | **Actor** | `dim_address` | `address_id, chain_id, address, type(EOA/Contract), first_seen, last_seen` |
  |  | `dim_entity` | `entity_id, category(exchange/protocol/person/company), name?, confidence` |
  |  | `map_entity_address` | `entity_id, address_id, evidence_type, strength, since, until` |
  | **Asset** | `dim_token` | `token_id, chain_id, token_addr, symbol, decimals, risk_tags[HR/…]` |
  |  | `dim_pool` | `pool_id, dex, chain_id, pool_addr, token0_id, token1_id, fee_bps, version` |
  |  | `dim_bridge` | `bridge_id, chain_id, bridge_addr, name` |
  | **Action(사실)** | `fact_tx` | `chain_id, block_number, ts_utc, tx_hash, from_id, to_id, value_raw, value_usd, gas_used, success` |
  |  | `fact_action` *(통합 이벤트)* | `action_id, action_type(Transfer/Swap/Bridge/Approve/Mint/Burn/Stake/Unstake/NFT/Loan/Repay/Liquidate/FlashLoan …), chain_id, tx_hash, log_index, from_id, to_id, token_in_id, token_out_id, amount_in_raw, amount_out_raw, amount_usd, pool_id?, bridge_id?, hop_index?, attrs(JSON)` |
  | **Derived** | `derived_label` | `object_id(address/entity/contract), label_type(sanction/scam/HRJ/cex/bridge …), source, updated_at` |
  |  | `derived_pattern_match` | `match_id, template_id, time_window, subject_id, score, metrics{fanout,…}, evidence_graph_id` |
  |  | `derived_taint` | `subject_id(address/entity), label_id, taint_score, as_of, top_paths_id` |
  | **Aggregates** | `agg_address_day` | `address_id, day, inflow_usd, outflow_usd, tx_count` |
  |  | `agg_entity_day` | `entity_id, day, inflow_usd, outflow_usd, risk_events` |
  | **Market** | `dim_price` | `token_id, ts_utc, price_usd` |
  |  | `dim_gas` | `chain_id, ts_utc, base_fee, avg_gas_price` |

  **이벤트 별 필요 데이터**

  | Action Type | 최소 필드 | 파생 지표(예) | 주 용도 |
      | --- | --- | --- | --- |
  | Transfer | from_id, to_id, token_id, amount_usd, ts | in/out 합계, CTR | CTR/STR, 라벨 전이 |
  | Swap (hop) | trader, pool_id, token_in/out, amount_usd, hop_index | HR 풀 노출, 경로 복원 | 패턴/노출 감지 |
  | Bridge | src_tx, dst_tx, bridge_id, amount_usd | 체인 호핑 | 체인 간 추적 |
  | Approve/TransferFrom | owner, spender, token, allowance | 오퍼레이터 추정 | 엔터티 클러스터링 |
  | Mint/Burn | token_id, amount_usd | 공급변화 | 토큰 리스크 |
  | Stake/Unstake | protocol_id, amount_usd | 자금 이동 단계 | DeFi 행동 분석 |
  | Loan/Repay/Liquidate/FlashLoan | protocol_id, amount_usd | 급전/캐시아웃 | 익스플로잇 대응 |
  | NFT Transfer/Trade | token_id, price_usd | 워시 트레이딩 | FDS |

  **자금세탁 방식 별 필요 데이터 정리**

  | 카테고리 | 정책/규칙(요지) | 필요한 데이터(표준 필드) | 결과(예) |
      | --- | --- | --- | --- |
  | 제재/리스트 | **제재 주소/엔터티 접촉** | `derived_label(sanction)`, `fact_action` | 접촉 여부/횟수/금액 |
  | 관할 리스크 | **고위험 관할지역(HRJ) 엔터티 접촉**(거래소/브리지 소재국) | `dim_entity.jurisdiction`, `map_entity_address` | HRJ 노출 플래그 |
  | 구조화 | **임계치 바로 아래 반복 송금** | `fact_action(Transfer)`, USD 환산 | 구조화 이벤트 |
  | Scatter‑Gather | **분산 후 재집중** | `fact_action(Swap/Transfer)`, 패턴 매칭 | 매칭 스코어+증거 |
  | Peeling Chain | **연쇄 소액 이동** | `fact_action(Transfer)`, 경로 탐색 | 경로/지표 |
  | Mixer 접촉 | **믹서, 프라이버시 서비스 경유** | `derived_label(mixer)`, `fact_action` | 노출 이벤트 |
  | Bridge 호핑 | **브릿지 경유 체인 이동** | `fact_action(Bridge)` | 체인‑호핑 경로 |
  | HR 토큰/풀 노출 | **HR 토큰 포함 풀 경유 스왑** | `dim_token.risk_tags`, `dim_pool`, `fact_action(Swap)` | 노출 이벤트 |
  | Off‑ramp 집중 | **거래소로 대량 유출** | `dim_entity(exchange)`, `agg_entity_day` | 경보(유출 급증) |
  | 라벨 전이 | **오염도 계산(소스→대상)** | `derived_label(source)`, `fact_action(Transfer/Swap/Bridge)` | 대상 스코어+경로 |
  | 피싱/스캠 | **스캠 컨트랙트/도메인 접촉** | `derived_label(scam)`, 텍스트 키워드 | 접촉 이벤트 |
  | 폰지/고수익 스킴 | **재입금, 분배 패턴** | `fact_action`, 패턴 매칭 | 매칭 이벤트 |
  | NFT 워시 | **자전거래** | `fact_action(NFT)`, 상대군 겹침 | 워시 탐지 |
  | DeFi 익스플로잇 캐시아웃 | **공격지갑→브릿지/거래소** | `derived_label(hack)`, `Bridge/Swap` | 유출 경로 |
  | 가격 민감 경보 | **가격 급변 ↔ 대량 이동** | `dim_price`, `agg_entity_day` | 상관 이벤트 |

    - 자금 세탁 의심 거래(STR) 추출 규칙들

      자전거래 추출 규칙 예시(ref. [chainanalysis 2025 report](https://go.chainalysis.com/2025-Crypto-Crime-Report.html))

      ![image.png](attachment:a3ea5df9-2fb3-49aa-aa61-2ec65b81067c:image.png)


---

# 데이터 범위 별 작업 가능 영역

보유 데이터의 범위 별 커버 가능한 AML 영역을 확인하기 위함

| 데이터 범위 | AML 가능 작업 | 한계 | 비고 |
| --- | --- | --- | --- |
| **레벨 1: 온체인만** | KYT/경로점수, 패턴룰(필체인/브리지/DEX), 기본 클러스터링, 경보/대시보드 | 신원 부재, 오탐 관리 필요 | 인프라/ETL 필요 |
| **레벨 2: +마켓데이터** | 오탐 감소(맥락보정), 시장남용+세탁 결합 탐지, 가치기반 점수 | 계정단위 결론은 여전히 불가 | API/저장 최적화 |
| **레벨 3: +오프체인** | 계정/고객 단위 결론, 사건종결, 자동 의사결정 | 접근권한, 컴플라이언스, 거버넌스 부담 | 제휴/감사 체계 |

## 1. Public Chain 데이터

- 블록/트랜잭션/주소(UTXO 또는 Account 모델), 이벤트 로그(예: ERC-20 Transfer), 컨트랙트 코드/바이트코드, 타임스탬프, 가스/수수료
- (EVM의 경우) 트랜잭션 영수증, 토큰 전송 로그, 트레이스(trace)

### 1.1. 작업 가능 영역

- KYT, 패턴 탐지: peel chain, 믹서/브릿지/DEX 등의 서비스 주소와의 접촉, 경로 식별
- 엔티티 추정
    - UTXO: 공동입력/체인지 주소
    - 계정형: Contract 시그니처 + ABI로 DEX, 브릿지 호출 구분
- 크로스체인 / DeFi 경로 요약
    - 체인 호핑 경로 생성: 브릿지 컨트랙트 시퀀스(락/민트, 소각/언락)과 DEX 스왑 이벤트 기반

### 1.2. 한계

- KYC, 거래소 내부 정보, 법집행 정보 등이 없으므로, 누군지 단정하기 어려움 (거래/주소 단위 확률적 판단까지만 가능)
- 오탐 관리 중요: 공개 라벨 데이터는 불완전. 따라서, 범죄자 패턴과 합법적인 사용자 사이의 패턴이 동일할 가능성도 존재

### 1.3. Next Step(무엇을 할 수 있는가?)

- 내부 데이터 적재 (Graph DB 기반 내부 데이터 확보)
- 제재 리스트 / 발행사 동결 관련 데이터는 공개되어있으므로 즉시 적용 가능
    - e.g. 스테이블코인 컨트랙트의 freeze / blacklist 데이터
- **공공 제재 리스트**

  OFAAC의 암호화폐 관련 제재: https://www.chainalysis.com/blog/ofac-sanctions/#2018

    - Chainanalysis (2024)
        - https://www.chainalysis.com/blog/lockbit-takedown-sanctions-february-2024/
        - https://www.chainalysis.com/blog/ofac-sanctions-russia-crypto-foreign-election-influence-2024/
        - https://www.chainalysis.com/blog/israel-nbctf-hezbollah-iran-quds-crypto-seizure/
        - https://www.chainalysis.com/blog/ofac-ofsi-gaza-now-sanctions/
        - https://www.chainalysis.com/blog/ofac-sanctions-russia-war-machine-2024/
        - https://www.chainalysis.com/blog/nca-ofac-sanctions-dmitry-khoroshev-lockbit-ransomware-2024/
        - https://www.chainalysis.com/blog/911-s5-botnet-arrest-ofac-sanctions/
        - https://www.chainalysis.com/blog/ofac-sanctions-nordic-resistance-movement-2024/
        - https://www.chainalysis.com/blog/ofac-sanctions-russian-drone-developer-kb-vostok/
        - https://www.chainalysis.com/blog/ofac-sanctions-russian-exchange-cryptex-uaps-fraud-shop-2024/
        - https://www.chainalysis.com/blog/ofac-designates-russia-based-evil-corp-october-2024/
        - https://www.chainalysis.com/blog/nca-disrupts-multi-billion-dollar-russian-money-laundering-network-2024/
        - https://www.chainalysis.com/blog/ofac-highlights-hundreds-of-millions-of-dollars-in-cryptocurrency-transactions-related-to-irgc-connected-houthi-financier-said-al-jamal/

---

## 2. Public Chain 데이터 + 마켓 데이터

- 현물 가격, 거래량(체인/거래소별), 오더북 스냅샷, 틱 데이터, 펀딩 레이트, 미결제약정(OI), 변동성 지표, 대형 블록트레이드, 거래소 간 스프레드
- DEX 유동성(풀 TVL/슬리피지), 라우터 경로, MEV/가스 시장 상태

### 2.1.  작업 가능 영역

- 시장 맥락 기반 AML 점수: 가격 급등락/유동성 고갈 관련 경보 임계치 동적 조정
- 시장남용+세탁 결합 탐지: 저유동성 토큰의 세탁성 거래 or 시세조작 패턴 감지
- DEX, 브릿지 경유 스킴 구분: 정상 라우팅과 세탁형 라우팅을 슬리피지와 시장 임팩트로 구분
- 가치기반 경로 스코어링: 누적가치, 평균 보유기간, 실현손익까지 반영한 내용을 기반으로 계정 별 행동(돈이 급하다/여유롭다)을 수치화

### 2.2. 한계

- KYC, 개별 계정 관련 작업은 어려움
- 오더북 / 틱은 저장, 처리 비용이 큼. 샘플링 전략, 집계 기준 마련 필요

### 2.3. Next Step(무엇을 할 수 있는가?)

- 가격 / 체결은 무료, 저가 API로도 가능. (오더북, 파생 데이터는 유료 or 제휴 필요)
- Public chain 데이터 기반보다 오탐 감소

---

## 3. 그 이상 데이터(오프체인, 민감/전문 데이터)

- KYC/신원, 기기/IP 지리정보, 로그인, 접속 로그, 거래소 내부 원장(입/출금과 별개인 내부이체), 은행/결제망 거래 정보
- Travel Rule 교환 데이터(발/수신자 정보), 법집행기관/제휴사 케이스 라벨, 상업용 분석벤더의 엔티티 지도(주소→사업자)

### 3.1. 작업 가능 영역

- 계정, 고객 단위 AML: 주소/거래를 고객(KYC)에 귀속, RBA(위험기반 접근) 점수 산출 → 거래허용/지연/거절 자동화
- 사건(케이스) 종결: 입금–환전–출금–은행계좌까지 엔드투엔드로 연결, 자금출처/자금용도 평가 및 보고(STR)
- 여러 채널의 통합 리스크: 거래소/지갑/카드/대출 등 관계사 간 상호 연계 위험 탐지
- 제재, 수사 공조: 법집행, 감독기관과 정확한 엔티티 단위 정보 교환 가능

### 3.2. 한계

- 데이터 접근 권한, 법적 요건 필요. 데이터 보호법, 보안/감사 요건을 갖추고 감독기관/제휴사 신뢰 필요
- 구축, 운영비와 거버넌스(모델설명/이의제기) 비용 큼.

# 연구 카테고리

| 방법론 | 장점 | 단점 | 데이터/운영 요구사항 | 성능/리스크 포인트 |
| --- | --- | --- | --- | --- |
| Rule-based | 규제 친화(재현성/설명 용이), 설정 즉시 효과, 데이터 라벨이 적어도 운용 가능, 임계치/시나리오로 빠른 통제 | 오탐↑(경직된 조건), 수법 변화 적응 느림, 룰 폭증/상충, 우회 용이 | 데이터 품질 관리 + 케이스 운영만으로도 시작 가능, 룰 거버넌스/버전관리 필수 | 초기에 리콜↑/정밀도↓ 경향, FP(거짓양성) 비용 부담, 룰 드리프트/중복 |
| ML-based | 확률 출력으로 선별/우선순위화 우수, 비선형/상호작용 포착, 특징 공학으로 설명력 유지, 비교적 낮은 지연 | 라벨 의존(STR/사건 태깅), 데이터 쉬프팅에 민감, 피처 관리/재현성 관리 필요 | 비교적 정형 파이프라인, 학습/검증/모델위험관리(MRM) 체계, 합성/시뮬 데이터로 희소 양성 보완 가능 | 잘 튜닝 시 오탐↓/탐지율↑, A/B 챌린저 운영 용이, 해석(피처 기여) 제공 가능 |
| Graph-based Deep Learning | 관계/흐름/시계열을 통합 학습(라돈 머니 플로우, 뮬 네트워크 포착), 멀티체인/멀티엔티티 맥락 탐지에 강함 | 인프라/전문성 요구↑, 설명가능성 부담, 온라인 실시간 지연/비용, 데이터 계보/버저닝 복잡 | 트랜잭션 그래프/지식그래프 구축, 피처/서브그래프 추출, MLOps+GraphOps, 고성능 스토리지/캐시,
학습/검증 데이터, MLOps(서빙 아키텍쳐) | 신종 수법 포착력↑, 운영 복잡도↑, 
대응을 위한 국소 설명/사후룰 병행 필요
해석 제공을 위한 방법론을 따로 구축해야 할 가능성 높음(XAI)
운영 복잡도(모델 레지스트리, Resource) |

### **룰 기반**

- 시나리오, 임계치 룰(예: n일 내 m회 분할송금)로 높은 재현성, 규제 친화 장점,
    - 오탐, 적응성 한계
- 룰→ML 전환의 필요성

### 전통 ML

- 로지스틱, 랜덤포레스트, XGBoost 등 지도학습으로 STR 후보를 확률화. 은행 데이터 연구가 축적.
- 합성, 시뮬레이션 데이터로 학습·재현성 개선 시도(IBM AMLSim).

### 딥러닝/그래프

- Elliptic Data Set(2019): GCN 등 GNN으로 온체인 라벨 분류 연구가 폭발. 그래프+시계열을 함께 학습.
- FlowScope(AAAI2020): 은행 이체 그래프에서 흐름 기반 특징으로 세탁 패턴 포착.
- 최근 경향: 지식그래프+GNN, 서브그래프 표현학습, 멀티뷰/관계형(메타그래프), 불균형 라벨·희소양성 대응. 종설·리뷰 다수.

### 그 외(포렌식)

- 필 체인, 믹서 포렌식(DFRWS, USENIX 등의 학회)로 휴리스틱, 탐지 알고리즘

- Papers & Benchmark project

  ### Benchmark project

  | **프로젝트 명** | **내용** | **url** |
      | --- | --- | --- |
  | AMLSim(IBM)  | 거래 데이터 생성기(여러 자금 세탁 패턴 내장).
    모델 실험, 리스크 시뮬레이션 | https://github.com/IBM/AMLSim |
  | Multi‑GNN(IBM) | AML용 GNN 레퍼런스 | ‣ |
  | Pattern-GNN | AML용 GNN 레퍼런스 | ‣ |
  | Elliptic Dataset | 온체인 라벨 데이터, 실습 코드 | https://www.kaggle.com/datasets/ellipticco/elliptic-data-set |

  ### Papers

  | **Method** | **Title** | **Url** | **비고** |
      | --- | --- | --- | --- |
  | Graph-based | Identifying Money Laundering Subgraphs on the Blockchain | https://arxiv.org/pdf/2410.08394 |  |
  | Approach | An approach to anti-money laundering
    compliance for cryptoassets | https://www.bis.org/publ/bisbull111.pdf | 정책, 기술을 잇는 개요: 온체인 특성을 활용해 규정준수와 프라이버시를 함께 잡는 방법론  |
  | Graph-based | Competence of Graph Convolutional Networks for Anti-Money Laundering in Bitcoin Blockchain | https://dl.acm.org/doi/abs/10.1145/3409073.3409080 |  |
  | Graph-based | DenseFlow: Spotting Cryptocurrency Money Laundering in Ethereum Transaction Graphs | https://dl.acm.org/doi/10.1145/3589334.3645692 |  |
  | Graph-based | Advances in Continual Graph Learning for Anti-Money Laundering Systems: A Comprehensive Review | https://arxiv.org/html/2503.24259v1 |  |

  ### **Report**

  | **Title** | **URL** |
      | --- | --- |
  | The Chainalysis 2024 Crypto Crime Report | https://go.chainalysis.com/crypto-crime-2024.html |
  | The Chainalysis 2025 Crypto Crime Report | https://go.chainalysis.com/2025-Crypto-Crime-Report.html |

---

---

# 국내/외 AML 제품

## 국내

- **Non-crypto**

  **AML**

    - OCTA Solution
        - Rule 기반 솔루션 (AI의 어떤 모델을 사용했는지에 대한 상세 내역 부재)

      https://octasolution.co.kr/product/finance/cryptoAML.php

      ![image.png](attachment:aef4a77c-82b1-46bb-8098-a980477974b6:image.png)

      기간계 및 비대면 채널의 WLF, RA 기능을 Realtime Interface를 통해서 수행하고, AML Data Mart 구축을 통해서 STR(혐의거래보고) 및 CTR(고액현금거래보고)를 수행

      **CryptoAML**

      ![image.png](attachment:aabc31b3-c187-4678-bff0-9126c5dadd90:image.png)

      옥타솔루션(AML-PRISM) + 빗썸(Bithumb)의 가상자산거래소의 업무 경험 및 노하우를 반영하여 개발한 가상자산 사업자에 특화된 자금세탁방지 솔루션

        - 코인 관련 거래내역 등을 추가하여 가상 자산의 업무 특성에 맞게 STR 혐의거래 시나리오를 추가

      **CryptoFDS(가상자산 이상거래탐지)**

      ![image.png](attachment:68f6b145-e518-428d-8381-94fdfebe2eef:image.png)

      FDS 룰 시나리오 별 위험 점수 합산에 의해 위험 등급 부여

    - GTONE

      **AMLXpress**

        - Rule 기반 솔루션

      https://www.fin-ncloud.com/marketplace/AMLXPress

      ![image.png](attachment:98e092d0-8a57-4eae-83f4-c1cb1fefd91f:image.png)

      http://www.gtone.co.kr/kr/aml-and-compliance_pg.php

      AML 규제에 대응하기 위한 솔루션으로, 요주의 인물과 혐의거래에 대한 모니터링, 혐의거래분배 및 STR/CTR 자동 생성 등의 기능 제공

    - ELONSOFT
        - Rule 기반 솔루션

      ![image.png](attachment:1b4080c1-b737-4e86-a4d9-85ec3c3040f7:image.png)

      ![image.png](attachment:348affdc-3bc1-4339-bbcc-a14a45da0af2:image.png)

      https://www.elonsoft.co.kr/solution?t=framl

      FRAML 시스템, GreFIN(AML) 시스템 운영


    **FDS**
    
    - 카카오 뱅크(FDS)
        
        https://tech.kakaobank.com/posts/2310-applying-ai-into-fds-system/
        
        ![image.png](attachment:233593bd-f9f6-4b65-904e-b1720e47e75a:image.png)
        
        ![image.png](attachment:6604c7c8-91e1-4c20-a28e-23a3e09fb9ce:image.png)
        
        Kafka → SDA(Stream Data Adapter) → Kafka → Flink → FSH Engine → Gridgain → HBase
        
    - 토스 뱅크(FDS)
        
        https://toss.im/tmc-25/sessions/engineering
        
        ![image.png](attachment:1d11988e-d225-49a4-b475-98abd63c5355:image.png)
        
        ![image.png](attachment:238182e6-1d64-4f6d-8699-a7ed4dd7160f:image.png)
        
        ![image.png](attachment:c2b2d668-6cf9-4677-8cb1-3a9c133a12cb:image.png)
        
        broker: kafka
        
        consumer: flink
        
        feature store & FDS data: scylla db
        
        rule based db: scylla db


**Crypto AML**

| **벤더** | **주요 제공 영역** | **접근 방식** | **강점** | **아키텍처(요약)** |
| --- | --- | --- | --- | --- |
| Uppsala Security | 블록체인 인텔리전스, KYT/리스크 스코어 | 하이브리드(ML + 룰) | 주소/클러스터 위험평가(CARA)와 조사 워크벤치 제공 | 온체인 수집 → 특징/클러스터링 → ML 리스크 스코어 → 알림/API |
| CODE | Travel Rule 네트워크 | 룰 기반(프로토콜/워크플로) | 국내 대표 트래블룰 상호운영 네트워크 | VASP 디스커버리/상호인증 → PII 암호화 교환 → 감사/로깅 → TM 연동 |
| OCTA Solution | VASP 특화 AML(모니터링/보고) | 룰 기반 | 국내 규제보고(STR/CTR) 프로세스 강점 | KYC/제재리스트 → 룰 기반 KYT/TM → 알람심사 → FIU 보고 |
| S2W (EYEZ) | 가상자산 위협 인텔리전스/추적 | 룰 기반(분석 중심) | 온/오프체인 위협정보 융합 인텔리전스 | 온체인+다크웹/OSINT 수집 → 연관/흐름 분석 → 리스크 인사이트 |

## 국외(글로벌)

- **Non-crypto**

  ![image.png](attachment:f9d51b99-394c-40a1-9cd0-f67372be4b45:image.png)

    - [*Chartis Research RiskTech Quadrant for enterprise and payment fraud solutions*](https://www.sas.com/content/dam/sasdam/documents/20250124/vendor-analysis-enterprise-and-payment-fraud-solutions-2025.pdf)

  **FRAML**

    - SAS

      ![image.png](attachment:1e3df558-4246-46c7-85d2-b36d288a1f94:image.png)

      `실시간 탐지/의사결정 → 경보 선별 → 조사/케이스 관리 → 리포팅/개선` 에 이르는 일련의 과정을 하나의 플랫폼에서 제공하는 End-to-end 사기 방지 시스템

      지도/비지도 ML 모델 + 멀티 엔터티 동적 프로파일링(Signatures)로 고객/기기/수취인 관계 및 행동 패턴 분석

        <aside>
        ⚙

      **SAS 엔터프라이즈 사기 솔루션 프로세스**

      사용자가 모바일에서 P2P 송금 시도 시

      → 오케스트레이션이 디바이스, 위치, 행동 신호와 거래 데이터 조합

      → ML 모델 + Signatures가 고객/수취인/기기 관계 그래프와 패턴을 동시에 평가

      (예: 새 기기+고위험 수취인 네트워크)

      → 엔진이 밀리초 내 ‘승인/스텝업 인증/보류’를 결정

      → 의심 경보는 트리아지로 분류되고, 필요 시 케이스로 전환되어 조사, 링크분석 수행

      → 결과는 대시보드/KPI로 집계

      → 룰, 모델을 영향도 분석으로 튜닝하며 성능을 지속 개선

        </aside>

    - Goggle

      https://cloud.google.com/financial-services/anti-money-laundering/docs/concepts/overview?hl=ko

      ![image.png](attachment:7cc7d889-c6cd-42b8-ad1c-dc9752bda444:image.png)

      AML 위험 점수를 책정하는 API (암호화폐 제외)

        - 자세한 모델 스펙은 제공되지 않음
        - 소매 및 상업 은행 고객의 월별 위험 점수를 생성
        - 모델 거버넌스 요구사항을 충족하도록 설계
        - 분석가, 위험 관리자, 감사관, 규제자에게 설명 가능
        - 기존 트랜잭션 모니터링을 대체하거나 보완
        - 고객의 자체 보충 위험 지표로 확장 가능

  **AML**

  **FDS**


**Crypto AML**

| **벤더** | **주요 제공 영역** | **접근 방식** | **강점** | **아키텍처(요약)** |
| --- | --- | --- | --- | --- |
| Blockchain Intelligence Group (BIG) | BitRank(스코어), QLUE(조사) | 하이브리드(AI + 룰) | 실무 친화적 위험점수와 조사 도구 | 온체인 수집 → 위험 스코어(BitRank) → 조사/리포트 |
| Chainalysis | KYT, 조사(그래프), 포렌식 | 하이브리드(ML + 룰) | 정부/대형 기관 채택, 데이터 커버리지 강점 | 멀티체인 ETL/클러스터링 → 리스크 스코어/KYT → 그래프 조사/리포트 |
| TRM Labs | KYT, 포렌식, 행동 시그니처 | 하이브리드(ML + 룰) | 공공/대형 금융 레퍼런스, 보안/컴플라이언스 강조 | 온/오프체인/OSINT → 행동 시그니처 DB → 룰+ML 탐지 → 조사/케이스 |
| Elliptic | 지갑/거래 스크리닝, 조사 | 하이브리드(ML + 룰) | 크로스체인 Holistic Screening | 멀티체인 데이터 엔진 → 근접도/행동 스코어 → API/대시보드/조사 |
| Merkle Science | 예측형 리스크/KYT, 포렌식 | ML 기반 | 클라우드 ML 파이프라인 공개사례 | 클라우드 ETL → ML 리스크 모델 → KYT/리포트 |
| AnChain.AI | AML/리스크/포렌식 | ML 기반 | AI/ML 강조, 거래소/기관 대상 | 온/오프체인 수집 → ML 스코어링 → 경보/조사 API |
| CipherTrace (Mastercard) | Inspector(조사), Traveler(트래블룰) | 룰 기반 | 마스터카드 편입, 은행 연계 생태계 | 클러스터링/휴리스틱 → 위험룰 평가 → 조사/리포트 |
| Crystal (Bitfury) | KYT/제재 스크리닝/조사 | 룰 기반 | 시각화 조사 툴 강점 | 온체인+엔터티 레퍼런스 → 리스크 룰/알림 → 시각화/리포트 |
| Coinfirm | AML 플랫폼(KYT/리포트) | 룰 기반 | 크로스체인 규제리포트 자동화 | 리스크 DB → 룰 기반 모니터링 → 리포트/케이스 |
| Scorechain | 지갑/거래 스크리닝, KYA/KYT | 룰 기반 | 리스크 인디케이터/리포트에 특화 | 체인별 인디케이터 → 실시간 모니터링 → 리포트/탐색 |
| VerifyVASP | Travel Rule 네트워크 | 룰 기반 | 인클레이브 기반 PII 키관리 | VASP 디렉터리 → 인클레이브 키/PII → 정보교환/감사 |
| Notabene | Travel Rule 오케스트레이션 | 룰 기반(워크플로) | 프로토콜 아그노스틱/상호운영 | VASP 탐색/평가 → PII 교환 → 결정/감사 |
| Sygna (CoolBitX) | Travel Rule(Bridge) | 룰 기반(프로토콜) | 아시아 VASP 채택 다수 | 상대 발견 → 메시징(IVMS-101) → 감사/보안 |
| Shyft Network (Veriscope) | Travel Rule(분산형) | 룰 기반(분산 프로토콜) | Discover/Share 구성 | VASP 검증 → PII 교환 → 감사/상호운영 |
| TRISA (오픈소스) | Travel Rule 프로토콜 | 룰 기반(PKI/디렉터리) | 비영리/개방형 | 인증서/디렉터리 → P2P 암호화 메시징 → 로깅 |
