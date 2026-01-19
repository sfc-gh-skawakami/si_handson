# Snowflake Semantic Intelligence ハンズオン - 電子機器カスタマーインテリジェンス

このプロジェクトは、Snowflake Cortex の Semantic Intelligence 機能を学ぶためのハンズオンワークショップです。電子機器の顧客購入データと製品パフォーマンスデータを用いて、自然言語の質問をSQLクエリに変換する方法を実践します。

## 📋 プロジェクト概要

Snowflake の Cortex Semantic Intelligence を使用して、電子機器販売データに対する自然言語クエリを実現します。セマンティックビューを定義することで、ビジネスユーザーが専門的なSQLの知識なしにデータを分析できるようになります。

### 主な機能

- 🤖 **自然言語クエリ**: 日本語の質問をSQLに自動変換（Cortex Analyst）
- 📊 **電子機器販売データモデル**: 顧客購入履歴、製品パフォーマンス、レビューを含む包括的なデータモデル
- 🔗 **セマンティックビュー**: テーブル間の関係を定義し、クエリの精度を向上
- 🔍 **Cortex Search**: 製品レビューの自然言語検索
- ✅ **検証済みクエリ**: よく使われる質問の例を提供

## 🏗️ データモデル

このプロジェクトは電子機器販売における顧客体験インテリジェンスをモデル化しています：

- **顧客購入履歴 (ELECTRONICS_CUSTOMER_PURCHASES)**: カメラ、TV、ヘッドフォン、スピーカー、モバイルデバイスなどの購入履歴（価格、チャネル、顧客属性）
- **製品パフォーマンスメトリクス (PRODUCT_PERFORMANCE_METRICS)**: 返品率、保証請求件数、顧客満足度スコア、不良率、製品ライフサイクルステージ
- **製品レビューチャンク (PRODUCT_REVIEWS_CHUNKS)**: 製品レビュー、技術サポートドキュメント、ユーザーマニュアルフィードバックのチャンク化テキスト（Cortex Search用）

## 📁 リポジトリ構成

```
si_handson/
├── data/                                    # サンプルデータ（CSV形式）
│   ├── electronics_customer_purchases.csv  # 電子機器購入データ
│   ├── product_performance_metrics.csv     # 製品パフォーマンスメトリクス
│   └── product_reviews_chunks.csv          # 製品レビューチャンク
├── semantic_models/                         # Cortexセマンティックモデル定義
│   └── 04_semantic_view.sql                # セマンティックビュー定義
├── sql/                                     # SQLスクリプト
│   ├── 01_core_component.sql               # コアコンポーネント設定
│   ├── 02_create_table.sql                 # テーブル作成スクリプト
│   ├── 03_load_data.sql                    # データロードスクリプト
│   └── 05_cortex_search.sql                # Cortex Search設定
└── README.md                                # このファイル
```

## 🚀 セットアップ手順

### 1. 前提条件

- Snowflakeアカウント
- `ACCOUNTADMIN` ロールへのアクセス権限
- Cortex機能が有効化されていること

### 2. コアコンポーネントの作成

📄 **[sql/01_core_component.sql](sql/01_core_component.sql)**

データベース、ウェアハウス、ステージなどの基盤コンポーネントを作成します。

- Snowflake Intelligence オブジェクトの作成
- Cross Region Inference の有効化（Claude 4 Sonnet使用のため）
- データベース `snowflake_si_handson` の作成
- ウェアハウス `si_handson_wh` の作成
- CSVファイルフォーマットとステージの作成
- GitHub連携用API統合とGitリポジトリの作成

### 3. テーブルの作成

📄 **[sql/02_create_table.sql](sql/02_create_table.sql)**

ハンズオンで使用するテーブルを作成します。

| テーブル名 | 説明 |
|-----------|------|
| `ELECTRONICS_CUSTOMER_PURCHASES` | 顧客の電子機器購入履歴（価格、チャネル、顧客属性） |
| `PRODUCT_PERFORMANCE_METRICS` | 製品パフォーマンスメトリクス（返品率、保証請求、満足度スコア） |
| `PRODUCT_REVIEWS_CHUNKS` | 製品レビューのチャンク化テキスト（検索用） |

### 4. データのロード

📄 **[sql/03_load_data.sql](sql/03_load_data.sql)**

GitHubリポジトリからCSVデータをステージにコピーし、各テーブルにロードします。

```sql
-- GITからデータファイルをステージへコピー
COPY FILES INTO @raw_data FROM @SI_GIT_REPOSITORY/branches/private_260120/data;

-- テーブルへデータをロード
COPY INTO ELECTRONICS_CUSTOMER_PURCHASES from @raw_data ...
COPY INTO PRODUCT_PERFORMANCE_METRICS from @raw_data ...
COPY INTO PRODUCT_REVIEWS_CHUNKS from @raw_data ...
```

### 5. セマンティックビューの作成

📄 **[semantic_models/04_semantic_view.sql](semantic_models/04_semantic_view.sql)**

Cortex Analyst用のセマンティックビューを作成します。テーブル間のリレーションシップ、ファクト、ディメンションを定義し、自然言語クエリを可能にします。
**(今回は、GUIを利用して作成するためSQLは実行しません)**

### 6. Cortex Searchサービスの作成（オプション）

📄 **[sql/05_cortex_search.sql](sql/05_cortex_search.sql)**

製品レビューテキストを検索可能にするCortex Searchサービスを作成します。

```sql
CREATE CORTEX SEARCH SERVICE PRODUCT_REVIEWS_CHUNKS_SEARCH_SERVICE
ON CHUNK_TEXT
    ATTRIBUTES CHUNK_ID, DOCUMENT_ID, DOCUMENT_TYPE, SOURCE_SYSTEM
    WAREHOUSE = COMPUTE_WH
    TARGET_LAG = '1 day'
    EMBEDDING_MODEL = 'snowflake-arctic-embed-l-v2.0'
AS (SELECT ... FROM PRODUCT_REVIEWS_CHUNKS);
```

### 7. Cortex Agentの作成
作成方法は[こちら](https://docs.snowflake.com/ja/user-guide/snowflake-cortex/cortex-agents)

#### ツール設定時のCortex Search ServiceのDescriptionサンプル
```
Searches product reviews, technical documentation, user feedback, and expert reviews for Electronics products.
When to Use:
- Customer sentiment and feedback about specific products
- Technical support documentation and troubleshooting guides
- Product feature questions and user experience insights
- Quality issues mentioned in reviews
- Best practices and compliance information

When NOT to Use:
- For structured data analysis (use electronics_product_analysis instead)
- For sales figures, revenue, or quantitative metrics
- For specific customer purchase history
```

#### オーケストレーション指示のサンプル
```
You are a Electronics Customer Experience Intelligence assistant. You help analyze customer purchase data, product performance metrics, and customer feedback.

## Tool Selection
- Use "electronics_product_analysis" for:
  - Sales and revenue analysis by product category, channel, or customer segment
  - Customer demographics and repeat purchase analysis
  - Product performance metrics (satisfaction scores, defect rates, return rates)\n  - Quantitative comparisons and trends

- Use "Product_review" for:
  - Customer sentiment and feedback
  - Product quality issues mentioned in reviews
  - Feature requests and user experience insights
  - Technical documentation searches\n\n## Response Guidelines
- Always specify the data source in your response
- For numerical data, include relevant context (time period, sample size)
- When comparing metrics, present data in tables for clarity
```

## 💡 使用例

### 自然言語クエリの例

セマンティックビューを使用すると、以下のような日本語の質問に答えることができます：

#### 売上・収益分析

| 質問例 |
|--------|
| 製品カテゴリ別の総売上高を教えてください |
| オンラインチャネルでの平均購入価格はいくらですか？ |
| リピート顧客の購入金額とMSRPの差額（割引額）を分析してください |

#### 顧客セグメント分析

| 質問例 |
|--------|
| 年齢層ごとの購入件数を比較してください |
| 25-34歳のリピート顧客が最も購入している製品カテゴリは？ |
| Mobile Appから購入した顧客の年齢層分布を見せてください |

#### 製品品質・パフォーマンス分析

| 質問例 |
|--------|
| 製品ライフサイクルステージ別の平均不良率を教えてください |
| カメラカテゴリの返品率と顧客満足度スコアの関係は？ |
| 成熟期（Maturity）製品の保証請求件数が最も多いカテゴリは？ |

#### チャネル比較分析

| 質問例 |
|--------|
| Retail StoreとAuthorized Dealerの売上比較をしてください |

### Cortex Search（Agent）への質問例

Cortex Searchサービスを利用したAgentに対して、以下のような質問ができます：

#### 顧客フィードバック・製品レビュー

| 質問例 |
|--------|
| 最新の製品機能に対する顧客の評価はどうですか？ |
| サービス品質について顧客からどのようなフィードバックがありますか？ |
| 顧客満足度に関するレビューを要約してください |

#### 技術ドキュメント・品質管理

| 質問例 |
|--------|
| システム設定の手順を教えてください |
| 品質保証のプロトコルについて説明してください |
| 最新の規制変更に関するコンプライアンス要件は何ですか？ |

#### ビジネス戦略・市場分析

| 質問例 |
|--------|
| 新興市場への拡大機会について教えてください |
| デジタルトランスフォーメーションに関する戦略計画の概要は？ |
| 来年度の財務成長見通しはどうなっていますか？ |

## 🔑 主要ファイル

- **[sql/01_core_component.sql](sql/01_core_component.sql)**: データベース、ウェアハウス、ステージのセットアップ
- **[sql/02_create_table.sql](sql/02_create_table.sql)**: テーブル定義
- **[sql/03_load_data.sql](sql/03_load_data.sql)**: データロードスクリプト
- **[semantic_models/04_semantic_view.sql](semantic_models/04_semantic_view.sql)**: セマンティックビュー定義
- **[data/](data/)**: 電子機器販売データのサンプルCSVファイル

## 📚 学習リソース

このハンズオンを通じて以下を学べます：

1. **Cortex Analyst**: セマンティックビューを使用した自然言語からSQLへの変換
2. **セマンティックビューの設計**: テーブル、ディメンション、ファクト、リレーションシップの定義
3. **Cortex Search**: 非構造化データ（レビュー、ドキュメント）の自然言語検索
4. **Cortex Agent**: 複数ツールを組み合わせたAIエージェントの構築
5. **検証済みクエリ（VQR）**: よく使われる質問パターンの登録と再利用

## 🎯 対象者

- Snowflake Cortex機能を学びたい方
- 自然言語によるデータ分析に興味がある方
- セマンティックビューの実装を体験したい方
- AIエージェントの構築に興味がある方

## 📝 ライセンス

このプロジェクトはハンズオンワークショップ用の教育目的で作成されています。