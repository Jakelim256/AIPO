---
title: Enricher Class Diagram
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
---
# Enricher Class Diagram

## TL;DR

Batch/API 모듈별 Enricher 클래스 관계도입니다.

- **Batch**: AutoTraceExecutor → MetadataEnricher → Tag/AccountType Enrichment
- **API**: GraphService/SearchService → TagEnrichmentService
- **공통**: CustomTagCacheService, ProtocolEnricher

```mermaid
classDiagram
    direction TB

    %% ============================================
    %% BATCH MODULE (apps/batch)
    %% ============================================
    namespace Batch_AutoTrace {
        class AutoTraceBatchServiceImpl {
            -autoTraceExecutor: AutoTraceExecutor
            -customTagCacheService: CustomTagCacheService
            +processPendingTasks()
            +executeTask()
        }

        class AutoTraceExecutor {
            -blockchainEntityRepository: BlockchainEntityRepository
            -traversalStrategyFactory: TraversalStrategyFactory
            +executeTaskWithDbStorage()
            +extractClusterSummaries()
        }

        class FIFOStrategy {
            -metadataEnricher: MetadataEnricher_Batch
            -accountTypeEnrichmentService: AccountTypeEnrichmentService
            -transactionTypeHandlerRegistry: TransactionTypeHandlerRegistry
            +execute()
        }

        class TransactionTypeHandlerRegistry {
            -handlers: Map~TransactionGroupType,TransactionTypeHandler~
            +getHandler()
        }

        class DexSwapHandler {
            -transactionPatternDetector: TransactionPatternDetector
            -solanaOwnerService: SolanaOwnerService
            -customTagCacheService: CustomTagCacheService
            +handle()
        }

        class BridgeHandler {
            +handle()
        }

        class MixerHandler {
            +handle()
        }

        class NormalTransactionHandler {
            +handle()
        }

        class BitcoinTransactionHandler {
            +handle()
        }

        class WethWrapHandler {
            +handle()
        }

        class MetadataEnricher_Batch {
            -fiatValueAdjuster: FiatValueAdjuster
            +enrich(MetadataContext): Entity
            +buildTraceMetadata()
        }

        class FiatValueAdjuster {
            +adjustFiatValue()
        }

        class BalanceInfoExtractor {
            +extractBalanceInfo()
            +extractSenderBalance()
            +extractRecipientBalance()
        }

        class ClusterManager {
            -parent: MutableMap
            -rank: MutableMap
            +find(address): String
            +union(addr1, addr2)
            +unionAll(addresses, heuristic)
            +getClusterInfo(): ClusterInfo
            +isSameCluster(): Boolean
        }
    }

    %% ============================================
    %% INVESTIGATION API MODULE (apps/investigation/api)
    %% ============================================
    namespace Investigation_Graph {
        class GraphServiceImpl {
            -metadataEnricher: MetadataEnricher_Lib
            -accountTypeEnrichmentService: AccountTypeEnrichmentService
            -kaiaAccountTypeOverrideService: KaiaAccountTypeOverrideService
            -solanaOwnerService: SolanaOwnerService
            +getTransactionGraph()
            +getAccountGraph()
            +getEntityIdGraph()
        }

        class GraphOrchestrator {
            -graphService: GraphService
            -unifiedTagEnrichmentService: UnifiedTagEnrichmentService
            -bitcoinClusterService: BitcoinClusterService
            -sessionService: SessionService
            +executeActionGraphRequest()
        }

        class GroupCompletionService {
            -metadataEnricher: MetadataEnricher_Lib
            +completeGroup()
        }

        class DetailedGraphRenderer {
            -graphFactory: GraphFactory
            +render()
        }

        class SimpleGraphRenderer {
            -graphFactory: GraphFactory
            +render()
        }
    }

    namespace Investigation_Session {
        class SessionServiceImpl {
            -sessionRepository: SessionRepository
            -graphEntityRepository: GraphEntityRepository
            -caseService: CaseService
            +createSession()
            +getSession()
            +saveSession()
            +trackGraphChanges()
        }

        class SessionHandler {
            -sessionService: SessionService
            -graphOrchestrator: GraphOrchestrator
            -unifiedTagEnrichmentService: UnifiedTagEnrichmentService
            -bitcoinClusterService: BitcoinClusterService
            -solanaOwnerTagService: SolanaOwnerTagService
            +createSession()
            +getSession()
            +saveSession()
            +detectSolanaOwnerClusters()
            +buildAutoTraceCoSpendClusters()
        }

        class HybridSessionRepository {
            +save()
            +findById()
            +delete()
        }
    }

    namespace Investigation_Tag {
        class UnifiedTagEnrichmentService {
            -customTagCacheService: CustomTagCacheService
            -customTagExpander: CustomTagExpander
            -solanaOwnerTagService: SolanaOwnerTagService
            +enrichGraphResponse()
            +enrichNodes()
            +enrichTransactions()
            +enrichAccounts()
            +enrichTraceCursorResult()
        }

        class CustomTagExpander {
            +expandCustomTag()
            +expandCustomTags()
        }

        class CustomTagCacheService {
            +getTagsForAddress()
            +refreshCache()
        }
    }

    namespace Investigation_Cluster {
        class BitcoinClusterService {
            -blockchainEntityRepository: BlockchainEntityRepository
            +getClusterInfo()
            +getClusterInfoBatch()
            +buildGraphClusters(): List~GraphCoSpendCluster~
            +buildAutoTraceClusters(): List~AutoTraceCoSpendCluster~
            +buildAccountMovementsClusterInfo()
            +isCoinJoin()
        }
    }

    namespace Investigation_Solana {
        class SolanaOwnerTagService {
            -solanaOwnerRepository: SolanaTokenAccountOwnerRepository
            -heliusApiClient: HeliusApiClient
            +getOwnerWithTags()
            +getOwnersWithTagsBatch()
            +expandSolanaAddresses()
            +getTokenAccountsByOwner()
        }
    }

    %% ============================================
    %% BLOCKCHAIN LIB MODULE (libs/blockchain)
    %% ============================================
    namespace Blockchain_Enrichment {
        class AccountTypeEnrichmentService {
            -elasticsearchClient: BlockchainEntityRepository
            -noditApiClient: NoditApiClient
            -accountTypeCache: Cache
            -notFoundCache: Cache
            +enrichAccountTypes()
            +enrichAccountTypesForAccountEntities()
            +enrichAccountTypesForActionEntities()
        }

        class KaiaAccountTypeOverrideService {
            -noditApiClient: NoditApiClient
            -cache: Cache
            +overrideAccountTypes()
            +getAccountType()
        }

        class MetadataEnricher_Lib {
            <<interface>>
            +enrichMetadata(Entity, EdgeGroupWithSequence): Entity
        }

        class MetadataEnricherImpl {
            +enrichMetadata()
        }
    }

    namespace Blockchain_Solana {
        class SolanaOwnerService {
            -solanaOwnerRepository: SolanaOwnerRepository
            -heliusApiClient: HeliusApiClient
            -ownerCache: Cache
            +getOwnerWithFallback()
            +getOwnersBatch()
            +getOwnersWithTagsBatch()
            +getTokenAccountsByOwner()
            +expandSolanaAddresses()
        }

        class SolanaOwnerRepository {
            <<interface>>
            +findOwnerByTokenAccount()
            +findByTokenAccountIn()
            +findByOwnerAddress()
            +upsert()
        }

        class SolanaTokenAccountOwner {
            +tokenAccount: String
            +ownerAddress: String
            +mintAddress: String?
            +source: String
        }

        class HeliusApiClient {
            +getAccountInfo()
            +getMultipleAccountsInfo()
        }

        class ControlledAccountResolver {
            -solanaOwnerService: SolanaOwnerService?
            +resolveInternal()
            +resolveSolanaAccountsWithOwner()
        }
    }

    %% ============================================
    %% DTOs
    %% ============================================
    namespace DTOs {
        class GraphCoSpendCluster {
            +clusterId: String
            +transactionId: String
            +memberCount: Int
            +members: List~String~
            +heuristic: String
            +certainty: String
        }

        class AutoTraceCoSpendCluster {
            +clusterId: String
            +transactionId: String
            +memberCount: Int
            +members: List~String~
            +heuristic: String
            +certainty: String
        }

        class SolanaOwnerCluster {
            +clusterId: String
            +ownerAddress: String
            +memberCount: Int
            +members: List~String~
            +confidence: String
        }

        class ClusterSummary {
            +clusterId: String
            +transactionId: String
            +memberCount: Int
            +members: List~String~
        }
    }

    %% ============================================
    %% RELATIONSHIPS
    %% ============================================

    %% Batch Internal
    AutoTraceBatchServiceImpl --> AutoTraceExecutor
    AutoTraceExecutor --> FIFOStrategy
    FIFOStrategy --> TransactionTypeHandlerRegistry
    FIFOStrategy --> MetadataEnricher_Batch
    FIFOStrategy --> AccountTypeEnrichmentService
    FIFOStrategy --> ClusterManager

    TransactionTypeHandlerRegistry --> DexSwapHandler
    TransactionTypeHandlerRegistry --> BridgeHandler
    TransactionTypeHandlerRegistry --> MixerHandler
    TransactionTypeHandlerRegistry --> NormalTransactionHandler
    TransactionTypeHandlerRegistry --> BitcoinTransactionHandler
    TransactionTypeHandlerRegistry --> WethWrapHandler

    MetadataEnricher_Batch --> FiatValueAdjuster
    DexSwapHandler --> SolanaOwnerService
    DexSwapHandler --> ControlledAccountResolver

    %% Investigation Graph
    GraphServiceImpl --> MetadataEnricher_Lib
    GraphServiceImpl --> AccountTypeEnrichmentService
    GraphServiceImpl --> KaiaAccountTypeOverrideService
    GraphServiceImpl --> SolanaOwnerService

    GraphOrchestrator --> GraphServiceImpl
    GraphOrchestrator --> UnifiedTagEnrichmentService
    GraphOrchestrator --> BitcoinClusterService

    GroupCompletionService --> MetadataEnricher_Lib

    %% Investigation Session
    SessionHandler --> SessionServiceImpl
    SessionHandler --> GraphOrchestrator
    SessionHandler --> UnifiedTagEnrichmentService
    SessionHandler --> BitcoinClusterService
    SessionHandler --> SolanaOwnerTagService

    SessionServiceImpl --> HybridSessionRepository

    %% Investigation Tag
    UnifiedTagEnrichmentService --> CustomTagExpander
    UnifiedTagEnrichmentService --> CustomTagCacheService
    UnifiedTagEnrichmentService --> SolanaOwnerTagService

    %% Bitcoin Cluster
    BitcoinClusterService ..> GraphCoSpendCluster : creates
    BitcoinClusterService ..> AutoTraceCoSpendCluster : creates
    ClusterManager ..> ClusterSummary : creates

    %% Solana
    SolanaOwnerTagService --> SolanaOwnerRepository
    SolanaOwnerTagService --> HeliusApiClient
    SolanaOwnerService --> SolanaOwnerRepository
    SolanaOwnerService --> HeliusApiClient
    SolanaOwnerRepository --> SolanaTokenAccountOwner
    ControlledAccountResolver --> SolanaOwnerService

    SessionHandler ..> SolanaOwnerCluster : creates

    %% Blockchain Lib
    MetadataEnricherImpl ..|> MetadataEnricher_Lib
```
