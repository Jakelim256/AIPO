---
title: Fifo
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/blockchain"
  - "domain/investigation"
---
# FIFO 자금 추적 개념

## TL;DR

FIFO(First-In-First-Out) 기반 자금 추적의 기본 원리입니다.

- **원칙**: 먼저 들어온 자금이 먼저 나감
- **추적 한도**: 입금 금액만큼만 추적
- **예시**: 1000 입금 → 300, 8000, 400 출금 시 → 300 + 700(8000의 일부)만 추적

FIFO 전송은 기본적으로 순차적으로 나간 자산을 확인하되,

1000만큼의 자산만큼 추적해야하면 최대 1000까지 추적을 해야한다.

예를들어, autotrace 의 tx가 1000만큼의 전송될떄, recipient로 부터 다음 전송되는 자금은 1000까지 추적이되어야한다. 그런데, 만약 300, 8000, 400,200 이 있었다면 300, 400, 200 이 아니라 300, 8000 중700만큼만 추적이되어야한다.

