---
title: User Management System Documentation
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/investigation"
triggers:
  - "사용자 관리 시스템 구조 파악할 때"
  - "User 생성/초대/삭제 로직 확인할 때"
  - "역할(Role) 및 권한(Permission) 체계 알아볼 때"
---

## TL;DR

- **계정 상태**: ACTIVE, INVITED, DELETED, INACTIVE (soft delete 지원)
- **생성 방식**: 직접 생성(ACTIVE) vs 초대(INVITED → 수락 시 ACTIVE)
- **권한 체계**: 92개 세분화된 권한, 역할별 매핑
# User Management System Documentation

## 개요
이 문서는 Clair Investigation API의 사용자 관리 시스템에 대한 전체적인 구조와 동작 방식을 설명합니다. 사용자 생성, 초대, 역할 관리, 권한 체크 등 모든 사용자 관련 로직을 포함합니다.

## 1. 데이터베이스 구조

### 1.1 핵심 테이블
- **users**: 사용자 정보 저장
  - `id`, `username`, `password`, `email`, `account_status`, `deleted_at` 등
  - `unique_email_not_deleted` 인덱스: `deleted_at IS NULL`인 경우만 이메일 유니크 보장
- **roles**: 역할 정의
  - `id`, `name`, `description`, `type`, `is_default`
- **permissions**: 권한 정의
  - 92개의 세분화된 권한 (CREATE_GROUP, VIEW_GROUPS, UPDATE_GROUP 등)
- **users_roles**: 사용자-역할 매핑
- **roles_permissions**: 역할-권한 매핑
- **invitation_tokens**: 초대 토큰 저장
- **user_tokens**: 리프레시 토큰 저장

### 1.2 계정 상태 (AccountStatus)
- `ACTIVE`: 활성 사용자
- `INVITED`: 초대된 상태 (아직 로그인 안함)
- `DELETED`: 삭제된 사용자
- `INACTIVE`: 비활성 사용자

## 2. User 생성 및 초대 방식

### 2.1 직접 생성 (createUser)
```kotlin
// UserService.createUser()
1. 사용자 정보 입력 (username, password, email)
2. 패스워드 BCrypt 암호화
3. AccountStatus.ACTIVE로 생성
4. 기본 역할(Member) 자동 할당
```

### 2.2 초대 방식 (inviteUser)
```kotlin
// UserService.inviteUser()
1. 이메일 주소로 초대
2. 임시 패스워드 자동 생성
3. AccountStatus.INVITED로 생성
4. 초대 이메일 발송 (JWT 토큰 포함)
5. 사용자가 토큰으로 초대 수락 시 ACTIVE로 변경
```

### 2.3 사용자 삭제 및 이메일 재사용

#### 일반 사용자 삭제 (Soft Delete)
```kotlin
// UserService.deleteUser()
1. deleted_at에 현재 시간 설정
2. account_status를 DELETED로 변경
3. 관련 user_tokens 삭제
```

부분 인덱스 `unique_email_not_deleted`가 있어서 `deleted_at IS NULL`인 경우만 이메일 유니크 체크를 하므로, 이메일/username 변경 없이도 삭제된 계정의 이메일을 재사용할 수 있습니다.

#### 초대 취소 (Physical Delete)
```kotlin
// UserService.cancelInvitation()
1. INVITED 상태 사용자만 대상
2. DELETE FROM users로 데이터베이스에서 완전 삭제
3. invitation_tokens도 함께 삭제
```

#### 이메일 재사용을 위한 조회 로직
```kotlin
// UserRepositoryImpl
findByEmail(email: String) {
    // deleted_at IS NULL 조건으로 삭제된 계정 제외
    SELECT * FROM users WHERE email = :email AND deleted_at IS NULL
}

findByUsername(username: String) {
    // deleted_at IS NULL 조건으로 삭제된 계정 제외
    SELECT * FROM users WHERE username = :username AND deleted_at IS NULL
}
```

이러한 구조로 인해:
- 삭제된 계정의 이메일을 새 계정에서 재사용 가능
- 초대 취소 후 동일 이메일로 재초대 가능
- 로그인 시 삭제된 계정으로 인한 중복 오류 방지

## 3. User-Role-Permission 관계

### 3.1 계층 구조
```
User (N) ←→ (N) Role ←→ (N) Permission
```

### 3.2 역할 타입 (RoleType)
- `PREDEFINED`: 시스템 정의 역할 (수정 불가)
- `CUSTOM`: 사용자 정의 역할

### 3.3 기본 역할
- **Admin**: 전체 시스템 관리 권한
- **Member**: 기본 사용자 권한 (신규 사용자 기본값)
- **Viewer**: 읽기 전용 권한

### 3.4 주요 권한 카테고리
- **Manage Groups**: 그룹 관리 권한
- **Manage Members**: 멤버 관리 권한
- **Manage Personal Workspace**: 개인 워크스페이스 권한
- **Manage Projects**: 프로젝트 관리 권한
- **Manage Workspace Tools**: 도구 사용 권한 (AutoTrace, Monitoring 등)
- **Manage Data Access**: 데이터 접근 권한

## 4. JWT 토큰 및 인증/인가 플로우

### 4.1 로그인 프로세스
```kotlin
// AuthenticationServiceImpl.authenticate()
1. 이메일/패스워드로 로그인 요청
2. findByEmail()로 사용자 조회 (deleted_at IS NULL 조건 포함)
3. 패스워드 검증 (BCrypt)
4. 사용자의 effective roles 계산
   - 직접 할당된 역할
   - 그룹을 통해 할당된 역할
5. Access Token 생성 (roleIds 포함)
6. Refresh Token 생성 및 저장
```

### 4.2 JWT Access Token 구조
```json
{
  "sub": "userId",
  "roleId": [1, 2, 3],  // 사용자가 가진 모든 역할 ID
  "iat": 1234567890,
  "exp": 1234567890
}
```

### 4.3 권한 체크 메커니즘

#### 4.3.1 API 라우터 레벨
```kotlin
// UserRouter.kt
.POST("/users") {
    permissionChecker.check(
        userHandler::createUser,
        listOf(Permission.ADD_MEMBER)  // 필요한 권한 명시
    )(it)
}
```

#### 4.3.2 PermissionChecker 동작
```kotlin
// PermissionChecker.check()
1. Authorization 헤더에서 JWT 토큰 추출
2. 토큰에서 roleIds 추출
3. 요구되는 권한들의 ID 조회
4. 사용자 역할이 필요한 권한을 포함하는지 확인
   - rolePermissionRepository로 역할-권한 매핑 확인
5. 권한 있으면 핸들러 실행
6. 권한 없으면 PermissionAccessDeniedException 발생
```

#### 4.3.3 권한 체크 쿼리
```sql
-- 사용자의 역할이 특정 권한을 가지는지 확인
SELECT COUNT(*) FROM roles_permissions 
WHERE role_id IN (userRoleIds) 
AND permission_id IN (requiredPermissionIds)
```

## 5. 세션 격리 및 보안

### 5.1 사용자별 세션 격리
- 각 사용자는 자신의 세션만 접근 가능
- SessionService에서 userId 검증
- 타 사용자 세션 접근 시 UnauthorizedException (403)

### 5.2 토큰 관리
- Access Token: 짧은 유효기간 (기본 1시간)
- Refresh Token: 긴 유효기간 (기본 7일)
- 다중 로그인 방지: 새 로그인 시 기존 토큰 삭제

## 6. 실제 사용 예시

### 6.1 사용자 생성 플로우
```
1. POST /api/v1/users (Permission.ADD_MEMBER 필요)
2. PermissionChecker가 JWT에서 역할 확인
3. 역할이 ADD_MEMBER 권한 포함하는지 검증
4. UserService.createUser() 실행
5. 기본 Member 역할 자동 할당
```

### 6.2 AutoTrace 실행 플로우
```
1. POST /api/v1/autotrace (Permission.ENABLE_AUTO_TRACE 필요)
2. JWT 토큰에서 사용자 역할 추출
3. 역할이 ENABLE_AUTO_TRACE 권한 있는지 확인
4. 권한 있으면 AutoTrace 실행
5. 세션별로 결과 저장 (userId로 격리)
```

## 7. 주요 서비스 및 컴포넌트

### 7.1 UserService
- 사용자 CRUD 작업
- 초대 및 계정 활성화
- 패스워드 변경
- 사용자 삭제 (Soft Delete - 부분 인덱스 활용)
- 초대 취소 (Physical Delete)

### 7.2 UserRoleService
- 사용자-역할 할당/해제
- 기본 역할 자동 할당

### 7.3 AuthenticationServiceImpl
- 로그인/로그아웃
- 토큰 생성 및 검증
- Effective roles 계산

### 7.4 JwtServiceImpl
- JWT 토큰 생성
- 토큰 파싱 및 검증
- 역할 정보 추출

### 7.5 PermissionChecker
- API 엔드포인트 권한 체크
- 역할-권한 매핑 검증
- 접근 로그 기록

### 7.6 UserRepositoryImpl
- 사용자 데이터 접근
- 삭제된 사용자 필터링 (deleted_at IS NULL)
- 부분 인덱스를 활용한 이메일 재사용

## 8. 개발 시 주의사항

### 8.1 새 API 추가 시
- 필요한 권한 정의
- PermissionChecker.check() 래핑
- Swagger 문서에 권한 명시

### 8.2 권한 변경 시
- roles_permissions 테이블 업데이트
- 캐시 무효화 필요

### 8.3 사용자 관리 시
- Soft delete 사용 (deleted_at 설정)
- 부분 인덱스 `unique_email_not_deleted`로 이메일 재사용 자동 처리
- INVITED 상태는 물리적 삭제로 처리
- 관련 토큰 정리 필수

### 8.4 초대 기능 사용 시
- 초대 토큰 만료 시간 확인
- 초대 수락 후 상태 변경 확인
- 초대 취소는 물리적 삭제로 처리됨

### 8.5 로그인 관련
- findByEmail/findByUsername은 삭제된 계정 제외
- 동일 이메일 중복 문제 자동 해결

## 9. 테스트 시나리오

### 9.1 이메일 재사용 테스트
1. 사용자 생성 → 삭제 → 동일 이메일로 새 계정 생성 → 로그인 성공
2. 초대 → 취소 → 동일 이메일로 재초대 → 초대 수락 → 로그인 성공

### 9.2 권한 테스트
1. Member 역할로 Admin 권한 필요 API 호출 → 403 Forbidden
2. Admin 역할로 모든 API 호출 → 성공

### 9.3 토큰 테스트
1. Access Token 만료 → Refresh Token으로 갱신
2. 다중 로그인 시도 → 이전 토큰 무효화 확인

---

**최종 수정일**: 2025-08-22  
**작성자**: Claude Code Assistant
