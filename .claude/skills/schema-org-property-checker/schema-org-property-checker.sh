#!/bin/bash
#
# Schema.org Property/Class 검색 도구
#
# 용도: 온톨로지 설계 시 schema.org에 이미 있는 속성/클래스 검색
#
# Usage:
#   ./schema-org-property-checker.sh "user id"
#   ./schema-org-property-checker.sh "membership" --type property
#   ./schema-org-property-checker.sh "organization" --type class
#   ./schema-org-property-checker.sh "location" -n 10
#

TOOLS_DIR="$HOME/agentic-knowledge-base-by-seongsu/tools/schema-org"

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 도움말
show_help() {
    echo -e "${BLUE}Schema.org Property/Class 검색 도구${NC}"
    echo ""
    echo "용도: 온톨로지 설계 시 schema.org에 이미 있는 속성/클래스 검색"
    echo ""
    echo "Usage:"
    echo "  $0 <query> [options]"
    echo ""
    echo "Options:"
    echo "  -n, --n-results NUM   검색 결과 개수 (기본: 5)"
    echo "  -t, --type TYPE       필터: property 또는 class"
    echo "  -j, --json            JSON 형식 출력"
    echo "  -h, --help            도움말"
    echo ""
    echo -e "${GREEN}Examples:${NC}"
    echo "  $0 \"user id\"                    # 'user id' 개념 검색"
    echo "  $0 \"membership\" -t property     # property만 검색"
    echo "  $0 \"organization\" -t class      # class만 검색"
    echo "  $0 \"location\" -n 10             # 상위 10개 결과"
    echo ""
    echo -e "${YELLOW}설계 시나리오:${NC}"
    echo "  1. 새 predicate 정의 전 → 기존 schema.org 속성 확인"
    echo "  2. 새 Entity 타입 정의 전 → 기존 schema.org 클래스 확인"
    echo "  3. 유사도 높으면(≥0.6) schema.org 재사용, 낮으면 clair: 정의"
}

# Vector DB 확인
check_vectordb() {
    if [ ! -d "$TOOLS_DIR/.chromadb" ]; then
        echo -e "${RED}Error: Vector DB not found.${NC}"
        echo "Run: cd $TOOLS_DIR && python3 schema_indexer.py"
        exit 1
    fi
}

# 메인
main() {
    local query=""
    local n_results=5
    local type_filter=""
    local json_output=false

    # 인자 파싱
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -n|--n-results)
                n_results="$2"
                shift 2
                ;;
            -t|--type)
                type_filter="$2"
                shift 2
                ;;
            -j|--json)
                json_output=true
                shift
                ;;
            *)
                if [ -z "$query" ]; then
                    query="$1"
                fi
                shift
                ;;
        esac
    done

    # 쿼리 필수
    if [ -z "$query" ]; then
        echo -e "${RED}Error: Query required.${NC}"
        echo ""
        show_help
        exit 1
    fi

    # Vector DB 확인
    check_vectordb

    # 검색 실행
    local cmd="python3 $TOOLS_DIR/schema_search.py \"$query\" -n $n_results"

    if [ -n "$type_filter" ]; then
        cmd="$cmd --type $type_filter"
    fi

    if [ "$json_output" = true ]; then
        cmd="$cmd --json"
    fi

    eval $cmd
}

main "$@"
