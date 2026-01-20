---
title: 웹 서비스 보안 헤더 가이드
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/security"
triggers:
  - "HTTP 보안 헤더 설정할 때"
  - "보안팀 점검 전 헤더 확인할 때"
  - "CSP, HSTS 등 웹 보안 헤더 표준 볼 때"
---

## TL;DR

- **필수 헤더**: HSTS, X-Content-Type-Options(nosniff), X-Frame-Options
- **CSP**: script-src, style-src, frame-ancestors 등 세부 정책 설정
- **참고**: Referrer-Policy는 `strict-origin-when-cross-origin` 권장
# 웹 서비스 보안 헤더 가이드

프론트엔드 및 백엔드에서 공통으로 적용해야 할 **HTTP 보안 헤더 표준 가이드**입니다.

보안팀 점검 시 기본 준수 여부를 확인합니다.

---

## 📌 Referrer-Policy

- **설정**: `strict-origin-when-cross-origin`
- **설명**:
    - 동일 출처 요청 → 전체 URL 전달
    - 교차 출처 요청 → 오리진(도메인)까지만 전달
- **이유**: 개인정보/쿼리스트링 노출 방지 + 기본적인 분석 가능
- **참고**: 민감도가 높으면 `no-referrer`로 강화 가능

---

## 📌 Strict-Transport-Security (HSTS)

- **설정 예시**:
    
    `Strict-Transport-Security: max-age=31536000; includeSubDomains; preload`
    
- **설명**: 브라우저가 지정 기간 동안 HTTPS만 허용, HTTP 요청 자동 차단
- **이유**: 중간자 공격 및 다운그레이드 방지
- **주의**: preload 적용 전, **모든 서브도메인 HTTPS 지원 여부 확인 필수**

---

## 📌 X-Content-Type-Options

- **설정**: `nosniff`
- **설명**: 브라우저의 MIME 스니핑 기능을 막음
- **이유**: 잘못된 Content-Type으로 스크립트를 주입하는 공격 방지
- **권장**: 필수 설정

---

## 📌 X-Frame-Options

- **설정**: `SAMEORIGIN`
- **설명**: 동일 오리진 페이지만 iframe 임베드 허용
- **이유**: 클릭재킹 방어
- **참고**: 최신 브라우저는 CSP `frame-ancestors`를 우선 사용

---

## 📌 X-Permitted-Cross-Domain-Policies

- **설정**: `none`
- **설명**: Flash/Adobe 플러그인의 교차 도메인 정책 파일 사용 금지
- **이유**: 구형 플러그인 기반 공격 차단

---

## 📌 X-XSS-Protection

- **현재 설정**: `1`
- **설명**: 구형 브라우저의 XSS 필터 활성화

---

## 📌 Access-Control-Allow-Origin (CORS)

- **현재 설정**: *
- **설명**: 모든 오리진에서 요청 허용
- **주의**: **자격증명(쿠키/Authorization) 없는 리소스에만 허용**
- **권장**: 인증 필요한 API는 정확한 오리진 화이트리스트 지정

---

## 📌 Cross-Origin-Resource-Policy (CORP)

- **설정**: `same-origin`
- **설명**: 동일 오리진 리소스만 다른 사이트에서 임베드 가능
- **주의**: 서브도메인 간 리소스 공유 필요 시 `same-site` 검토

---

## 📌 Cross-Origin-Opener-Policy (COOP)

- **설정**: `same-origin-allow-popups`
- **설명**: 현재 페이지를 독립 브라우징 컨텍스트 그룹으로 격리 + 팝업 허용
- **이유**: 크로스오리진 창 참조(window.opener)로 발생하는 공격 방지

---

## 📌 Content-Security-Policy (CSP)

```
default-src 'none';
base-uri 'none';
font-src 'self' https: data:;
form-action 'self';
frame-ancestors 'self';
img-src 'self' data: https://www.~~~;
object-src 'none';
script-src-attr 'none';
style-src 'self' https: ;
script-src 'self' https://www.~~~~ 'nonce-{RANDOM}' 'strict-dynamic';
upgrade-insecure-requests;
```

- **설명**: 페이지에서 허용할 리소스 출처를 세밀히 지정

---

## 📌 Permissions-Policy

- **설정**: `fullscreen=(self)`
- **설명**: 브라우저 기능 권한 제한
- **이유**: 불필요한 기능 접근 차단
- **권장**: 서비스에 꼭 필요한 권한만 `(self)`로 허용