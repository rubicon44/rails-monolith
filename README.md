# README
## いちばん大切にすること
- いちばん大切なのは、ビジネスの目的を達成すること
- そのために、アーキテクチャ、モデルの分け方、メソッドの置き場所などを決めていく。レビューで何を重視するかも、同じ目的から決める
- ただし、モデルが肥大化したり、Viewにロジックが散らばったりすると、変更に時間がかかり、ビジネスの目的を達成しにくくなる。だから、それは避ける
- どんな書き方が正解かは、自分たちで決めればよい。絶対的な正解はない。一般的に良いとされる考え方を知ったうえで、どんなシステムなら保守しやすく、変化にも耐えられるのかを自分たちで考え、それに向かってリファクタリングをしたり、チームを強くしたりしていく

## このプロジェクトの作成目的
- Railsでの「ドメインモデリング・DB設計」の型を、小さな題材で身につけて確立すること

## 得たいもの
- モデリング・DB設計の知見 / 設計書レビューの型 / Fatにしない設計の実践

## 題材とスコープ
- イベント型マッチング（イベント作成 → 申込 → 審査 → 開始 → いいね → 結果発表）。課金は対象外

## 進め方
- 最小限のPoCを作り、フィードバックをもとに段階的に育てる

## 先回りして決めたこと
サービスの成長に伴って起きやすい問題を、最初からルールで防ぐ。

| 先に決めたこと | サービスの成長に伴って起きやすいこと |
| --- | --- |
| レイアウトはViewで決め、Controllerでは指定しない | どこでレイアウトが決まっているのか分からなくなる |
| ロジックの置き場所を、ドメインモデリングで先に決める | 新しい機能が、中心のモデルに直接足され、Fat化が止まらない |
| （予定）状態遷移はモデルの1か所に集める（イベント機能で実践予定） | 状態遷移が複数のControllerやバッチにコピーされ、直し漏れが起きる |
| 画面の領域の名前とモデルの名前を分ける | 名前の衝突や、言葉の取り違えが起きる |
| 書き方はRuboCopに従う | 書き方がばらつき、レビューで迷う |

## ドメインモデリング
### 目的
- ドメインに分けること自体が目的ではなく、変更しやすい単位にすること（変更容易性を高めること）が目的
- 一緒に変わるものは一緒に置き、別々に変わるものは分ける
- 迷ったら、次の2つで考える
  - よく起きる業務の変更が来たとき、直す範囲が1つの単位（ドメインやモデル）に収まるか
  - その単位が、関係のない理由（別の業務の変更、通知の方式の変更など）で変更されないか

### ユビキタス言語（用語集）
会話・設計書・コードで同じ言葉を使う。画面の領域の名前と、モデルの名前は分ける。

| 用語 | 定義 | コード上の名前 | 使わない言葉 |
| --- | --- | --- | --- |
| 会員 | イベントに申し込み、参加する人 | `Member` / `members` | ユーザー（画面の領域の名前と混ざるため） |
| 会員名 | 会員の名前 | `name` | — |
| 性別 | 会員の性別。どちらの定員で数えるかを決める | `gender`（`male`：男性、`female`：女性） | — |
| 管理者 | イベントを作成・運営する人 | `Administrator` / `administrators` | Admin（画面の領域の名前と混ざるため） |
| ユーザー画面 | 会員が使う画面の領域 | `User::`、`/` | — |
| 管理画面 | 管理者が使う画面の領域 | `Admin::`、`/admin` | — |
| イベント | 管理者が開催し、会員が申し込んで参加する催し | `Event` / `events` | パーティー |
| 定員 | イベントに参加できる人数の上限。男性と女性で別々に決める | `male_capacity` / `female_capacity` | — |
| 申込期間 | 会員がイベントに申し込める期間 | `entry_start_at` 〜 `entry_end_at` | — |
| 開催期間 | イベントを開催する期間 | `held_start_at` 〜 `held_end_at` | — |
| 会場の住所 | イベントの開催場所。都道府県名から書く | `venue_address` | — |
| 進行状態 | イベントがどの段階にあるか（開催前、準備完了、開始…） | `status` | — |
| 作成者 | イベントを作成した管理者 | `administrator`（`administrator_id`） | — |
| 受付状態 | 申込期間と現在の日時から決まる、申込を受け付けているかどうか | `entry_status`（`not_yet_open`：受付前、`accepting`：受付中、`closed`：受付終了） | — |
| 受付中のイベント | 受付状態が受付中のイベント（申込開始日時 ≦ 現在 ＜ 申込終了日時）。会員に見せるのは、受付中のイベントだけ | `Event.accepting_entries` | — |
| 申込 | 会員がイベントへの参加を申し込んだ記録。1人の会員は、1つのイベントに1回だけ申し込める | `EventEntry` / `event_entries` | — |
| 申込状態 | 申込が承認されたかどうか | `status`（`pending`：承認待ち、`approved`：承認済み） | — |
| 申込日時 | 会員が申し込んだ日時 | `created_at` | — |
| 参加者 | 申込が承認済みの会員。性別ごとの人数が、定員以内になる | `Event#participant_count(gender)` | — |

- ドメインの言葉（用語集に載っているモデル名・属性名・enum の値）は、`config/locales/ja.yml` で管理し、画面では必ず ja.yml から取り出して表示する（View に直接書かない）
  - モデル名：`Event.model_name.human` → イベント
  - 属性名：`Event.human_attribute_name(:title)` → タイトル
  - enum の値：`Event.human_attribute_name("status.#{event.status}")` → 開催前
  - 理由：用語集と画面の言葉を1か所でそろえ、言葉を変えるときに ja.yml だけを直せば済むようにするため。属性名を ja.yml に書くと、エラーメッセージの項目名も同じ言葉になる
  - `config/locales` にある `.yml` と `.rb` のファイルは、Railsが自動で読み込むので、`config/locales/ja.yml` を読み込ませる設定は不要
    - 参照（`config/locales` のファイルが自動で読み込まれること）：https://guides.rubyonrails.org/i18n.html#configuring-the-load-paths-and-default-locale
  - ただし、標準の言語は英語（`:en`）なので、日本語の訳を使うには `config/application.rb` に `config.i18n.default_locale = :ja` の設定が必要（設定済み）
    - `config/locales/ja.yml` は設定に関係なく読み込まれるが、訳を探すときに使われるのは今の言語（`I18n.locale`）の訳だけ。`default_locale` を `:ja` にすることで、ja.yml の `ja:` の下の訳が使われるようになる（`:en` のままだと、`Event.human_attribute_name(:title)` は英語の「Title」を返す）
    - 参照（`I18n.locale` の初期値は `I18n.default_locale` で、その初期値は `:en`。言語を指定しないと `I18n.locale` が使われる）：https://guides.rubyonrails.org/i18n.html#setting-and-passing-a-locale
    - 参照（`I18n.locale=` などで変えない限り、すべての訳に標準の言語が使われる）：https://guides.rubyonrails.org/i18n.html#managing-the-locale-across-requests
- 画面だけの言葉（ボタン、メッセージ、見出しなど、用語集に載っていない言葉）は、View に直接書いてよい
- 新しい用語を追加するときは、先にこのREADMEの「ユビキタス言語（用語集）」の表に追加し、同じ言葉を `config/locales/ja.yml` に書く（このREADMEの表が正、ja.yml はそれに合わせる）
  - 各機能の設計書の用語集は、その時点の記録。プロジェクトの用語の正は、このREADMEの表
- 参照（`model_name.human` と `human_attribute_name` で、ja.yml からモデル名・属性名を取り出す方法）：https://guides.rubyonrails.org/i18n.html#active-record-models

### ドメインの分け方
- ドメインは、人ではなく業務で分ける
  - 例：いいねを送るのは会員だが、「トークタイム中だけ」「1人だけ」はイベントの進め方のルールなので、イベントドメインに置く
- ルールは「誰の都合で変わるか」で置き場所を決める
  - 例：定員（企画の都合）はイベント、メールの送り方（運用の都合）は通知、パスワードの条件（セキュリティの都合）はログインに置く
- 操作する人や経路を変えても残るルールは、独立したドメインに置く
  - 例：イベントの開始は管理者の手動とバッチの自動の2つの入口があるが、「準備完了からしか開始できない」はどちらでも同じなので `Event` に置く
- 人のドメインには、その人自身のこと（名前、ログインなど）だけを置く（`has_many` などの関連の宣言は、他のドメインのものを置くことには当たらないので、このルールの対象外）
  - 例：会員には名前・性別・ログインを置き、「申し込んだイベント」や「送ったいいね」は会員ではなくイベントドメインに置く
- コアドメインのModelは、サブドメイン（通知、ログインの方式、外部連携など）に依存させない。サブドメインの側がコアに合わせる
  - 例：イベントのModelの中にメール送信を書かない
- Railsにはユースケース層がないため、Controllerが処理の組み立て（ユースケースのオーケストレーション）を担う。サブドメインへの依存は、Modelではなく、ここで許容する
  - 例：Controllerで申込を作ったあと、作った申込を通知用のクラスに渡してメールを送る
  - 同じ組み立てが複数の入口（Controller、バッチ、外部連携など）で必要になったら、POROに切り出す
    - 例：会員画面と外部サービスの両方から申込を受け付けるなら、「申込を作る → 通知する」を `EntryApplication.call(event:, member:)` のようなPOROにまとめ、両方から呼ぶ（受付メールを足すときも1か所を直すだけで済む）
    - Concernにしない理由：Controllerの Concern はControllerからしか使えず、バッチや外部連携から呼べない。Modelの Concern にすると、組み立て（通知）がModelの一部になり、コアがサブドメインに依存してしまう
- 1つの集約は、1つのドメインにだけ属する
  - 例：イベント集約は会員と管理者の両方から使われるが、両方のドメインには入れず、イベントドメインにだけ置く（両方に置くと、定員のチェックが2か所に書かれる）

### ドメインモデル図
#### 2026/11/1
https://github.com/user-attachments/assets/afb4edf7-4c31-4efd-a10d-a1f1f6af9cc8

#### 2026/10/25
https://github.com/user-attachments/assets/12aa1082-7ec5-4307-b358-a6ce8dc447db

#### 2026/10/19
https://github.com/user-attachments/assets/31a59c13-1f48-40fd-91a9-c2d0002767a2

#### 2026/10/13
https://github.com/user-attachments/assets/ed618838-3649-42b1-8d44-d1f0bf58fd41

## 設計方針
### ControllerとModelの役割
- Controllerには、HTTPやセッションの処理を書く（パラメーターの受け取り、ログインの確認、セッションの操作、`redirect_to` / `render`、flash）
- Modelには、ドメインロジック（制約・ルール）を書く（バリデーション、業務上の判断や計算、状態遷移）
  - 意味的に分けられる処理（例：料金の計算、状態遷移）は積極的にPOROに切り出し、保守性を継続的に高める

### クラスメソッドとインスタンスメソッド
いちばんの中心にする考え方：オブジェクトからデータを取り出して外で処理せず、そのオブジェクトに「何をしてほしいか」を頼む（オブジェクト指向）
- 例：参加者の人数は、申込を取り出して外で数えず、`event.participant_count(gender)` とイベントに聞く。承認も、`entry.approved!` で外から申込状態を変えず、`event.approve_entry(entry)` とイベントに頼む
- 理由：データと、そのデータを使う処理が、同じオブジェクトにまとまる。だから、ルールを1か所で守れて、中を変えても呼ぶ側を直さずに済む
- 下の手順（どのモデルに置くか、インスタンスメソッドかクラスメソッドか）は、この考え方を、メソッドの置き場所に当てはめたもの
- 参照（公式ドキュメントではなく、副次的な根拠）：https://martinfowler.com/bliki/TellDontAsk.html
  - "rather than asking an object for data and acting on that data, we should instead tell an object what to do."

メソッドの置き場所は、次の順で決める。
1. どのモデルに置くか：インスタンスメソッドかクラスメソッドかに関係なく、ドメインモデリングで決めた「このルールは誰のものか」で、そのルールを持つモデルに置く。置くモデルを間違えると、モデリングで決めた境界がコードで崩れる
   - インスタンスメソッドの例：「申し込めるか」はイベントのルール → `event.can_accept?(member)`。会員に `member.can_apply_to?(event)` と置くと、イベントのルールが会員に入り込む
   - クラスメソッドの例：「受付中のイベントの一覧」はイベントのルール → `Event.accepting_entries`。会員に `Member.accepting_events` と置くと、受付中の条件が会員に入り込む
   - 集約の中のモデルどうし（ルートと、その中のモデル）では、ルールが「1件のルール」か「集約全体のルール」かで置き場所を決める
     - 1件のルール：守れているかを、1件のレコードだけを見て判断できるルール → そのレコードのモデルに置く
       - 例：申込状態は承認待ちか承認済み（申込1件を見る。`entry.approved?`、`EventEntry.approved`）、申込開始 ＜ 申込終了 ≦ 開催開始 ＜ 開催終了（イベント1件を見る）、受付中か（イベント1件を見る。申込を作るときに `EventEntry` のバリデーションで確認するが、見るのはイベントの `entry_status` だけ）
     - 集約全体のルール：守れているかを判断するのに、集約の中の2件以上のレコードを合わせて見る必要があるルール → ルートに置く
       - 例：承認済みの人数は、性別ごとに定員以内（イベントの定員と、同じイベントの承認済みの申込すべてを見る。`event.participant_count(gender)`）
     - 見分け方：「このルールが守れているかを、どれか1件のレコードだけを見て判断できるか」と考える。できれば1件のルール、できなければ集約全体のルール
     - ルートに置くのは、集約全体のルールを判断する処理と、そのルールを破る可能性がある操作
       - 例：承認は人数を増やすので、定員のルールを破る可能性がある → `event.approve_entry(entry)`
     - 理由：どちらに置いても動くことが多く、絶対の正解はない。このプロジェクトでは、次の理由で、集約全体のルールはルートに置くと決める
       - 集約の中のモデルは、機能が増えるにつれて増えていく
       - 集約全体のルールを中のモデルに置くと、中のモデルが増えるほど、ルールを書く場所の候補が増え、ルールが散らばる。ルールを確かめるときも、中のモデルを1つずつ探すことになる
       - ルートは集約に1つだけなので、「集約全体のルールはルートにある」と決めておけば、書く場所も探す場所も1つで済む
     - 同じ操作でも、条件によって置き場所が変わることがある（例：承認待ちの申込のキャンセルは定員に影響しないので `EventEntry`、承認済みの申込のキャンセルは枠が空くので `Event` を通す）
   - 中で別のモデルのデータを使っていても、置き場所は「何について聞いているか」で決める
     - 例：`participant_count(gender)` は、中で申込（`EventEntry`）を数えている。でも、聞いているのは「このイベントの参加者は何人か」なので、`Event` に置く
     - 理由：中の数え方は、後から変わることがある（例：参加者の人数を events テーブルの列に持つようにする）。`Event` に置いておけば、数え方を変えても、呼ぶ側は `event.participant_count(gender)` のままでよい
     - この考え方を「カプセル化」という。呼ぶ側は「イベントに聞けば、参加者の人数がわかる」ことだけを知っていればよく、中で申込を数えていることは知らなくてよい。だから、中を変えても、呼ぶ側を直さずに済む
     - 参照（カプセル化の定義。Ruby や Rails の公式ではなく、Web 技術のドキュメント MDN の用語集）：https://developer.mozilla.org/ja/docs/Glossary/Encapsulation
       - 「カプセル化 (Encapsulation) とは、データと 関数 を一つのコンポーネント（例えば、 クラス ）に閉じ込め、そのコンポーネントへのアクセスを制御することにより、その オブジェクト を「ブラックボックス」にすることです。これにより、そのクラスのユーザーは隠れた実装ではなくインターフェイス（すなわち、そのクラスの外に対して公開されているデータと関数）を知っているだけで済みます。」
     - 参照（公式ドキュメントではなく、副次的な根拠。Tell-Don't-Ask という、近い考え方の説明。ページのタグに encapsulation とあるが、本文に「カプセル化」という言葉はない）：https://martinfowler.com/bliki/TellDontAsk.html
       - "Tell-Don't-Ask is a principle that helps people remember that object-orientation is about bundling data with the functions that operate on that data. It reminds us that rather than asking an object for data and acting on that data, we should instead tell an object what to do."
     - 参照（公式ドキュメントではなく、副次的な根拠。カプセル化で隠すのは、データではなく、後で変わるかもしれない設計上の決定だ、という説明）：https://martinfowler.com/bliki/GetterEradicator.html
       - "For me, the point of encapsulation isn't really about hiding the data, but in hiding design decisions, particularly in areas where those decisions may have to change."
       - "When you are thinking about encapsulation I think it's better to ask yourself “what piece of variability are you hiding and why” rather than “am I exposing data”. (Craig Larman wrote a nice column for me on this.)"
       - このプロジェクトでは、`participant_count` が隠しているのは「参加者の人数を、申込を数えて出す」という決定。これは後で「events テーブルの列に人数を持つ」に変わるかもしれないので、`Event` の中に隠しておく
2. インスタンスメソッドか、クラスメソッドか：そのモデルの中で、1件のデータを使う処理ならインスタンスメソッド、特定の1件ではない処理ならクラスメソッドにする（下の表とルール）

| | クラスメソッド | インスタンスメソッド |
| --- | --- | --- |
| 何に対する処理か | 特定の1件ではない処理（インスタンスを作る、テーブル全体から探す・数える） | 1件のデータを使う処理（その1件を確かめる、変える、保存する） |
| 定義の仕方 | `def self.メソッド名` または `scope` | `def メソッド名` |
| 呼び方 | `Event.new`、`Event.find(1)`、`Event.order(…)`、`Event.accepting_entries` | `event.save`、`event.valid?`、`event.accepting_entries?` |

- 特定の1件ではない処理（作る、探す、数える）は、クラスメソッドにする
  - 例：受付中のイベントの一覧は `scope :accepting_entries`、1件が受付中かは `def accepting_entries?`
  - 理由：インスタンスメソッドは、1件のインスタンスがないと呼べないため
    - 作る：まだ1件もないのに、作るためのメソッドを呼ぶには、先に1件が必要になってしまう
    - 探す・数える：テーブル全体が対象なのに、関係のない1件を作ってから呼ぶことになる（例：`Event.new.find(1)`、`Event.new.count` のような形になる）
- 1件のデータを使う処理は、インスタンスメソッドにする（クラスメソッドに、1件を引数で渡す形にしない）
  - 良い例：`event.accepting_entries?`（イベント本人に「受付中か」を聞く）
  - 悪い例：`Event.accepting_entries?(event)`（クラスに、イベントのデータを渡して判定させる）
  - 理由：データと、そのデータを使う処理を1つのオブジェクトにまとめるため。クラスメソッドで「データを受け取って処理する」形にすると、データさえ手に入ればどこでも同じ判定が書けてしまい、ヘルパー・API・バッチなどに判定がコピーされていく。判定の条件が変わったとき（例：受付の一時停止を追加する）、すべてを探して直す必要が出る
- ただし、「データを外から受け取って処理する」こと自体が悪いわけではない。問題になるのは、その対象自身のルールを、外で、呼び出し側が組み立てたデータで処理すること
  - 見分け方：「その処理は、誰のルールか」で判断する。受け取る対象自身のルールなら、対象のインスタンスメソッドを入口にする。別の関心ごとのルールなら、別のクラスが対象を受け取って処理してよい

    | | OKな形 | NGな形 |
    | --- | --- | --- |
    | 処理しているのは | 別の関心ごと（編集履歴、通知、CSV出力など） | その対象自身のルール（パーティーの料金、イベントの受付中の判定など） |
    | 受け取るもの | 対象のオブジェクトそのもの（`party`） | 呼び出し側が組み立てたバラバラのデータ（性別、ログイン状態、参加回数など） |
    | 必要なデータを集めるのは | 処理する側が、受け取ったオブジェクトから自分で集める | 呼び出し側がそれぞれ集める |
    | 入口 | 1つ | 呼び出し側ごとにバラバラ |

  - OKな例：編集履歴を残す処理が、パーティーを受け取って、編集前と編集後の状態を記録する。「何を記録するか」は編集履歴のルールで、パーティーのルールではない。記録に必要な値は編集履歴の側が自分で集め、内部の処理は `private_constant` で隠して、入口を1つにしている
  - OKな形でも、依存関係には気をつける
    - 向きは「別の関心ごと → 対象」の一方向にする（例：編集履歴はパーティーを知っているが、パーティーは編集履歴を知らない。パーティーのModelの中で編集履歴を作らず、Controllerから呼ぶ）
    - 対象の中身（カラム）を直接たくさん読むより、公開されたメソッドを使う（対象のカラムが変わるたびに、受け取る側も直すことにならないように）
    - 対象のルールを、受け取った側で作り直さない（例：編集履歴の中で受付中かを自分で計算せず、`party.accepting_entries?` を呼ぶ）

#### scope とクラスメソッドの使い分け
- **Relation（`ActiveRecord::Relation`）**：DB への問い合わせの条件をまとめたオブジェクト。`where`、`order`、`joins` などが返す。取ってきたデータそのものではなく、データが必要になったとき（`each`、`count` など）に初めて SQL を実行する
  - Relation を返すメソッドは、後ろに続けて呼べる（例：`Event.accepting_entries.order(:held_start_at)`）。1件のレコードを返すメソッド（`first`、`find` など）は、続けて呼べないので最後に置く
  - 参照（Rails ガイド「3.3 Understanding Method Chaining」の「You can chain methods in a statement when the previous method called returns an ActiveRecord::Relation, like all, where, and joins. Methods that return a single record must be at the end of the statement.」と「the query is sent only when the data is actually needed」）：https://guides.rubyonrails.org/active_record_querying.html#understanding-method-chaining
- **よく使う探す条件（Relation を返すもの）は、scope で書く**
  - 例：`scope :accepting_entries, -> { ... }`（受付中のイベント）
  - 理由：scope は、条件が合わないとき（`nil` や `false` のとき）も、かわりに全件の Relation を返すので、後ろに続けて呼んでもエラーにならない。条件付きのクラスメソッドは `nil` を返し、続けて呼ぶと `NoMethodError` になる。また、scope は Active Record や Relation がすでに持っているメソッドと同じ名前で定義しようとするとエラーになるので、上書きに気付ける
  - scope は、クラスメソッドを定義する書き方の1つ（`def self.accepting_entries` と書くのとほぼ同じ）。中では `Event.` を付けずに `where(...)` と書く
  - 参照（scope は、よく使うクエリを定義するもの。「Scoping allows you to specify commonly-used queries」）：https://guides.rubyonrails.org/active_record_querying.html#scopes
  - 参照（scope は条件が false でも必ず Relation を返し、クラスメソッドは nil を返す）：https://guides.rubyonrails.org/active_record_querying.html#using-conditionals
  - 参照（scope は、クラスメソッドを追加する糖衣構文。nil か false を返したときは全件の scope を返す）：https://api.rubyonrails.org/classes/ActiveRecord/Scoping/Named/ClassMethods.html#method-i-scope
  - 参照（名前のぶつかりを確認する、Rails 8.0.5 の scope のソース）：https://github.com/rails/rails/blob/v8.0.5/activerecord/lib/active_record/scoping/named.rb
- **1か所でしか使わない条件は、scope にしない**。その条件を使うメソッドの中に書く
  - 例：管理者向けの CSV 出力のためだけに組み立てる絞り込みは、CSV 出力の処理の中に書く
  - 理由：scope は「このモデルをどんな条件で探せるか」の一覧になる。1か所でしか使わない条件まで並べると、一覧が長くなり、業務で意味のある条件（受付中など）が埋もれてしまう
- **数・合計・1件のレコードなど、Relation 以外を返すものは、scope にしない**。クラスメソッドで書く
  - 例：次に開催するイベントを1件返すなら、`def self.next_held` のようなクラスメソッドにする（中で `where(held_start_at: Time.current..).order(:held_start_at).first` のように、Relation を組み立てて最後に1件を取り出すのはよい）
  - 理由：scope は、Relation を返すことを想定しているため（API ドキュメントの「The method is intended to return an ActiveRecord::Relation object」）

### パラメーターの受け取り
- フォームの送信など、必ず送られてくるパラメーターは `params.expect` で受け取る（`require(...).permit(...)` は使わない）
  - 例：`params.expect(event: [ :title, :description ])`
  - 理由：想定外の形のリクエスト（例：ハッシュのはずの `event` に文字列が送られてくる）を、500エラーではなく400エラーにするため
  - 参照：https://api.rubyonrails.org/classes/ActionController/Parameters.html#method-i-expect
  - 参照：https://guides.rubyonrails.org/action_controller_overview.html#strong-parameters
- 検索条件など、送られてこないこともあるパラメーターは、`params.fetch(:キー, {}).permit(...)` で受け取る
  - 例：`params.fetch(:q, {}).permit(:keyword, :status)`
  - 理由：`expect` はキーがないと400エラーになるため。キーがないときは `fetch` で空のハッシュを初期値にする
  - 参照：https://guides.rubyonrails.org/action_controller_overview.html#strong-parameters

### 書き方の選び方
- 動作が同じ書き方が複数あるときは、Rails の仕組みを知らなくても読める書き方を選ぶ
  - 例：関連の外部キーには、関連先のオブジェクトではなく、ID を明示して渡す。`new`、`merge`、`where`、`update` など、値を渡すすべての場所で同じにする
    ```ruby
    # 使う
    EventEntry.new(event_id: event.id, member_id: current_member.id)
    event_params.merge(administrator_id: current_administrator.id)
    EventEntry.where(member_id: current_member.id)

    # 使わない
    EventEntry.new(event: event, member: current_member)
    event_params.merge(administrator: current_administrator)
    EventEntry.where(member: current_member)
    ```
  - 理由：`member:` で渡すと、`belongs_to :member` が用意した `member=` が、会員の `id` を取り出して `member_id` に入れる。この仕組みを知らないと、`member_id` がどこで入るのかをコードから読み取れないため。`member_id:` と書けば、どの列に何が入るかが、そのまま読める
  - 違いが出る点：`member:` で渡すと、手元の `entry.member` が `current_member` と同じオブジェクトになる。`member_id:` で渡すと、`entry.member` を呼んだときに、Rails が会員を DB から読み直す。DB に保存される値は同じ
  - 例外：暗黙の書き方に、動作の違いによる利点があるときは、その書き方を使い、理由をコメントに書く
  - 参照（`member=` が、関連先の主キーを取り出して外部キーに入れること）：https://guides.rubyonrails.org/association_basics.html#methods-added-by-belongs-to-assigning-the-association
    - "The association= method assigns an associated object to this object. Behind the scenes, this means extracting the primary key from the associated object and setting this object's foreign key to the same value."

### レコードの作り方
- レコードは `Model.new` で作り、外部キーも含めて、値をすべて明示して渡す（関連の `build`、関連の `new`、`create` は使わない）
  - 例：`EventEntry.new(event_id: event.id, member_id: current_member.id)`
  - 理由：作り方を1つにそろえ、どの列に何が入るかをコードから読み取れるようにするため（「書き方の選び方」を参照）
  - 関連の `build`（`event.event_entries.build(member_id: current_member.id)`）と比較した結果、`Model.new` を選んだ。`build` には「外部キーを自動で入れるので渡し忘れがない」「イベントの申込として作ることが読み取れる」利点があるが、外部キーが入る仕組みを知らないと読めない。渡し忘れは、下のとおりバリデーションと DB で防げる
- 保存は `save` で行い、戻り値で成功と失敗を分ける
  - `create` を使わない理由：`create` は保存に失敗しても作ったオブジェクトを返すので、成功したかを `if` の形で読み取れないため
- 外部キーを渡し忘れても、`belongs_to` のバリデーションと DB の `NOT NULL` で保存に失敗するので、気づかないまま保存されることはない
  - 参照（`belongs_to` は、初期値で関連先のレコードが存在するかを確認する）：https://guides.rubyonrails.org/association_basics.html#belongs-to
    - "By default belongs_to validates the presence of the associated record to guarantee reference consistency."
  - `belongs_to` のバリデーションも、ほかのバリデーションと同じく、`save`（と `valid?`）のときに実行される。`new` で値を入れた時点では確認されない
    - 参照（バリデーションは、保存の前に実行される）：https://guides.rubyonrails.org/active_record_validations.html
      - "Before saving an Active Record object, Rails runs your validations, and if these validations produce any validation errors, then Rails will not save the object."
    - 「`belongs_to` のバリデーションが保存時に動く」と1文で書いた公式の記述はなく、上の2つの記述を組み合わせた結論（動作でも確認した）
- 参照（`new` は保存しない、`create` は保存する）：https://guides.rubyonrails.org/active_record_basics.html#create
  - "The new method will return a new, non-persisted object, while create will save the object to the database and return it."
- 参照（`create` は、保存に失敗しても、作ったオブジェクトを返す）：https://api.rubyonrails.org/v8.0/classes/ActiveRecord/Persistence/ClassMethods.html#method-i-create
  - "The resulting object is returned whether the object was saved successfully to the database or not."

### ルーティングの名前
- コントローラー名は、モデル名にそろえる。リソース名がモデル名と違うときは、`controller:` でコントローラーを指定する
- リソース名は、URL とパスヘルパーが短く読みやすくなる名前にする。モデル名とそろっていなくてもよい
    ```ruby
    resources :events, only: %i[index] do
      # URL：/events/:event_id/entry、ヘルパー：event_entry_path、コントローラー：EventEntriesController
      resource :entry, only: %i[create], controller: "event_entries"
    end
    # URL：/event_entries、ヘルパー：event_entries_path、コントローラー：EventEntriesController
    resources :event_entries, only: %i[index]
    ```
  - 理由：コントローラー名をモデル名にそろえると、モデルとコントローラーを同じ名前で検索できるため。リソース名までモデル名にそろえると、ネストしたときにヘルパー名が長くなる（例：`resource :event_entry` を `events` の下に置くと、外側の `event_` が付いて `event_event_entry_path` になる）
  - `controller:` を付けたルートには、なぜコントローラー名を指定しているかをコメントに書く（リソース名からは、コントローラー名がわからないため）
- 参照（`controller:` で、リソースに使うコントローラーを指定できる）：https://guides.rubyonrails.org/routing.html#specifying-a-controller-to-use
  - "The :controller option lets you explicitly specify a controller to use for the resource."
- 参照（ルートを書くと、`_path` のヘルパーが Controller と View で使える。ヘルパー名は、`bin/rails routes` の Prefix 列に `_path` を付けたもの）：https://guides.rubyonrails.org/routing.html#path-and-url-helpers
  - "Creating a resourceful route will also expose a number of helpers to controllers and views in your application. For example, adding resources :photos to the route file will generate these _path helpers"
  - "Parameters to the path helpers, such as :id above, are passed to the generated URL, such that edit_photo_path(10) will return /photos/10/edit."
  - "The prefix used before "_path" and "_url" is the route name and can be identified by looking at the "prefix" column of the bin/rails routes command output."
  - このプロジェクトの例（`bin/rails routes -c user/event_entries` の出力）。Prefix の `event_entry` から `event_entry_path`、`event_entries` から `event_entries_path` が作られる
    ```
           Prefix Verb URI Pattern                       Controller#Action
      event_entry POST /events/:event_id/entry(.:format) user/event_entries#create
    event_entries GET  /event_entries(.:format)          user/event_entries#index
    ```
    - `event_entry_path(event)`：会員のイベント一覧の「申し込む」ボタン（`app/views/user/events/index.html.erb`）
    - `event_entries_path`：申込後の移動先（`User::EventEntriesController#create`）と、会員のトップの「申込一覧」リンク（`app/views/user/dashboards/show.html.erb`）
- 参照（ネストしたルートのヘルパー名の例と、外側のオブジェクトを最初の引数に渡すこと）：https://guides.rubyonrails.org/routing.html#nested-resources
  - "This will also create the usual path and url routing helpers such as magazine_ads_url and edit_magazine_ad_path. Since the ads resource is nested below magazines, The ad URLs require a magazine. The helpers can take an instance of Magazine as the first parameter (edit_magazine_ad_path(@magazine, @ad))."
  - 「外側のリソース名がヘルパー名に付く」と書いた文はなく、`ads` を `magazines` の下に置いた例の名前（`magazine_ads_url`）から読み取ったもの。このプロジェクトでは、`events` の下の `entry` が `event_entry_path(event)` になる

### インスタンス変数
Controllerでインスタンス変数を使ってよいのは、インスタンス変数を使ったメモ化（memoization）の場合だけ。Viewへの受け渡し、`before_action` からの値の受け渡し、アクションの中での一時的な値には使わない。

| 用途 | 使うもの |
| --- | --- |
| メソッドの結果を覚えておく（インスタンス変数を使ったメモ化） | `@xxx \|\|= …`（例：`@current_administrator \|\|= Administrator.find_by(…)`） |
| Viewに値を渡す | `render locals:` |
| `before_action` で用意していた値 | 値を返すprivateメソッド |
| Controllerのアクションの中で一時的に使う値 | ローカル変数 |

- メモ化のためのインスタンス変数は、外から直接使わず、メソッドを呼ぶ
  - 例：Viewでは `@current_administrator` ではなく `current_administrator` を呼ぶ（`helper_method` で公開する）
  - 理由：インスタンス変数は、メソッドが先に呼ばれていないと `nil` のままで、エラーにもならず気づきにくいため
- Viewで使う値は、Controllerのインスタンス変数ではなく `render locals:` で渡す
  - 例：`render locals: { event: event }`、失敗時は `render :new, locals: { event: event }, status: :unprocessable_entity`
  - 理由：インスタンス変数はController内のどこからでも書き換えられ、値の出どころを追いにくいため
- Viewの先頭で、strict locals（Rails 7.1〜）を使って受け取る値を宣言する（例：`<%# locals: (event:) -%>`）
  - 理由：渡し忘れや名前の間違いを、描画を始めた時点でエラーにするため
  - 受け取る値がないView・パーシャルでも、`<%# locals: () -%>` と宣言する（例：`admin/shared/_frame.html.erb`、`admin/dashboards/show.html.erb`）
    - 理由：「何も受け取らない」のか「宣言を書き忘れた」のかを区別し、うっかり値を渡したときもエラーにするため
  - View内の strict locals の宣言では、初期値を決めない（`<%# locals: (email_address: nil) -%>` のようにしない）。値がない場合は、Controllerから `nil` を明示的に渡す
    - 例：ログイン画面を初めて開いたときは `render locals: { email_address: nil }`
    - 理由：初期値があると、渡し忘れてもエラーにならず初期値のまま表示されるため、渡し忘れに気づけなくなるため
  - 参照：https://guides.rubyonrails.org/action_view_overview.html#strict-locals
- `before_action` でインスタンス変数に値を入れない。必要な値は、値を返すprivateメソッドにする
- Controllerのアクションの中で一時的に使う値は、インスタンス変数ではなくローカル変数にする
  - 理由：Controllerのインスタンス変数は、使うつもりがなくても自動でViewに渡り、Viewから使えてしまうため

### レイアウト（画面の外枠）
- Controllerは「何を返すか」だけを持ち、見た目（どの枠で見せるか）はViewが決める
- Controllerでは `layout` / `render layout:` を使わない
- `layouts/application.html.erb` には、HTMLの骨組み（`<html>` / `<head>` / `<body>`）だけを書く
- View（erb）で共通化したい枠は、`admin/shared/_frame.html.erb` のような共通テンプレートとして作り、各Viewの中でパーシャルレイアウト（partial layouts）を使って `<%= render layout: "admin/shared/frame" do %> … <% end %>` のように呼び出す
  - 参照：https://guides.rubyonrails.org/layouts_and_rendering.html#partial-layouts

### フォーム（form_with）
レコードを作る・更新するフォームは `form_with model:`、それ以外のフォームは `form_with url:` を使う。

| | `form_with model:` | `form_with url:` |
| --- | --- | --- |
| 使う場面 | レコードを作る・更新する（例：イベントの作成・編集） | レコードを作らない・更新しない（例：ログイン、検索） |
| 渡すもの | 作成：`Event.new`（新しいオブジェクト）<br>編集：`Event.find(params[:id])`（保存済みのオブジェクト） | 送信先のURL（例：`admin_login_path`） |
| 送信先 | 渡したオブジェクトから自動で決まる（新しいなら `POST /admin/events`、保存済みなら `PATCH /admin/events/1`） | 渡したURL |
| 入力欄の名前 | モデル名でまとめられる（`event[title]`） | そのまま（`email_address`） |
| 入力欄の初期値 | オブジェクトの値が自動で入る | 自分で `value:` を指定する |
| Controllerでの受け取り方 | `params.expect(event: [ :title, … ])` | `params[:email_address]` |

- 参照（`form_with` の `model:` と `url:` を含む、すべてのオプション）：https://api.rubyonrails.org/classes/ActionView/Helpers/FormHelper.html#method-i-form_with

#### 共通：入力欄の名前と `params` の関係
- 入力欄を作るヘルパー（`form.text_field`、`form.search_field` など）の最初の引数が、入力欄の名前（`name`）になる
- フォームを送信すると、その名前が `params` のキーになり、Controllerで値を受け取れる
- `form.label` の最初の引数は、どの入力欄のラベルかを示すだけ（`for` 属性）で、値は送信されない
- 参照（入力欄の名前と `params` の形の関係）：https://guides.rubyonrails.org/form_helpers.html#form-input-naming-conventions-and-params-hash

#### `form_with url:` の受け取り方
- 入力欄の名前が、そのまま `params` のキーになる
  - 例：`form.email_field :email_address` → `<input name="email_address">` → Controllerで `params[:email_address]`
- 参照（`form_with url:` を使った検索フォームの例）：https://guides.rubyonrails.org/form_helpers.html#a-generic-search-form
- 参照（入力欄の名前が `params` のキーになり、`params[:query]` で受け取れる）：https://guides.rubyonrails.org/form_helpers.html#helpers-for-generating-form-elements

#### `form_with model:` の受け取り方
- 入力欄の名前が、モデル名でまとめられる。Controllerでは、モデル名のキーの中に、すべての値がハッシュで入る
  - 例：`form.text_field :title` → `<input name="event[title]">` → Controllerで `params[:event][:title]`（まとめて `params.expect(event: [ :title, … ])` で受け取る）
- `new` の `Event.new` と `create` の `Event.new` は別物。`new` のものは空のフォームを表示するためだけに使い、`create` には引き継がれない（`create` に届くのはフォームの値だけ）
- 保存に失敗したら、入力された値とエラーを持ったオブジェクトをそのまま渡して、同じ画面を再表示する
- ルーティングは `resources` で書く（送信先を自動で決める仕組みは、`resources` で宣言されていることが前提のため）
- 参照（`form_with model:` にオブジェクトを渡すと、入力欄の名前が `book[...]` でまとめられ、`params[:book]` で受け取れる）：https://guides.rubyonrails.org/form_helpers.html#binding-a-form-to-an-object
- 参照（新しいオブジェクトか保存済みかで送信先が変わる。`resources` で宣言されていることが前提）：https://guides.rubyonrails.org/form_helpers.html#relying-on-record-identification
- 参照（`new` アクションで新しいオブジェクトを作るのは、フォームを表示するため）：https://guides.rubyonrails.org/getting_started.html#creating-products
- 参照（`params.expect` でのパラメーターの受け取り方）：https://guides.rubyonrails.org/action_controller_overview.html#strong-parameters

### フォーム（ログイン）
- メールアドレスの入力欄は `type="email"`（`email_field`）にしたうえで、`autocomplete="username"` を指定する（`email` ではなく `username`）
  - 理由：`username` は、最新のブラウザのパスワードマネージャーに認識されるため
- パスワードの入力欄は `autocomplete="current-password"` を指定する
  - 理由：そのサイト用に保存されている現在のパスワードを使うよう、ブラウザに伝えるため
- `id` は、Railsのフォームヘルパーが作るもの（例：`email_address`、`password`）のままにする。参照先にある `id="email"` や `id="current-password"` には合わせない
  - 理由：参照先でも `id` は補助的な扱いで、`autocomplete` を指定していれば認識されるため。
- 参照：https://web.dev/articles/sign-in-form-best-practices

### パフォーマンス（N+1）
- 目的は、追加のクエリを出しすぎずに、パフォーマンスを悪化させないこと。`includes` などのメソッドを使うこと自体が目的ではない
  - N+1：一覧のレコードN件を1回のクエリで取得したあと、それぞれの関連を取得するために、追加でN回のクエリが発行されてしまうこと（例：イベント一覧で、各イベントの作成者の名前を表示するたびに、管理者を1件ずつ取得する）
- 関連をまとめて読み込むときは、基本的に `includes` を使う。クエリの内容によって、`preload` か `eager_load` を自動で使い分けてくれるため
  - `includes` の自動の選択がクエリに合わない場合は、`preload` や `eager_load` を直接使う
- `includes` などをむやみに付けない。使う関連だけを、使う場面でまとめて読み込む
  - 理由：まとめて読み込んでも、Viewでその関連を使わなければ、取得したデータは無駄になり、かえってパフォーマンスを悪くするため
  - 例：イベント一覧で作成者の名前を表示するなら `includes(:administrator)` を付ける。表示しないなら付けない
- 一覧を作ったときは、開発環境のログで、1回の画面表示で発行されるクエリの数を確認する
  - 理由：strict loading がエラーにするのは「関連の遅延読み込み」で、`includes` による読み込みすぎ（読み込んだのに使っていない）は対象ではないため
    - 読み込みすぎの例：詳細画面の `Event.includes(:administrator, :event_entries)` を一覧に流用すると、一覧で使わない申込まで全件読み込む。strict loading は「読み込んでいない」ときだけエラーにし、「読み込んだのに使っていない」ことは見つけられない
- N+1 に機械的に気づけるよう、strict loading を `:n_plus_one_only` モードで全体に有効にしている

  | 環境 | 設定 | N+1 になる遅延読み込みが起きたとき |
  | --- | --- | --- |
  | 開発・テスト | `strict_loading_by_default = true`、`strict_loading_mode = :n_plus_one_only` | エラーになる（実装中やテストで気づいて直す） |
  | 本番 | 上に加えて `action_on_strict_loading_violation = :log` | エラーにせず、ログに出す（利用者の画面を止めない） |

  - `:n_plus_one_only` にする理由：全部の遅延読み込みを禁止すると（初期値の `:all`）、詳細画面で1件の作成者を表示するだけでもエラーになり、N+1 にならない場面でも `includes` が必要になるため。N+1 になるときだけ報告させる
  - 本番をログだけにする理由：見落としたN+1で利用者の画面がエラーになるのを防ぎつつ、ログから見つけて直せるようにするため
  - 参照（strict loading とは何か、全体で有効にする設定、ログに出す設定）：https://guides.rubyonrails.org/active_record_querying.html#strict-loading
  - 参照（`strict_loading_by_default` の説明と初期値 `false`）：https://guides.rubyonrails.org/v8.0/configuring.html#config-active-record-strict-loading-by-default
  - 参照（`strict_loading_mode` の説明と初期値 `:all`）：https://guides.rubyonrails.org/v8.0/configuring.html#config-active-record-strict-loading-mode
  - 参照（`action_on_strict_loading_violation` の説明と初期値 `:raise`）：https://guides.rubyonrails.org/v8.0/configuring.html#config-active-record-action-on-strict-loading-violation
- 参照（N+1 と、`includes` / `preload` / `eager_load` の使い分け）：https://guides.rubyonrails.org/active_record_querying.html#eager-loading-associations
- 参照（`includes` が推奨されること）：https://guides.rubyonrails.org/active_record_querying.html#includes

### パフォーマンス（インデックス）
- インデックスは、データの取得（`WHERE` での絞り込み）を速くするために付ける。単一列のインデックスでも、複合インデックスでも同じ
  - 並び順に使われるのは、副次的な効果として扱う。インデックスはキーの順に並んでいるので、`ORDER BY` がインデックスの並びと合えば、インデックスを読んだ順がそのまま `ORDER BY` の順になり、DB が並べ替えを省けることがある
    - 「省けることがある」理由：インデックスを読むか、テーブルを読んでから並べ替えるかは、プランナーが決めるため。テーブルの大部分を読む検索では、並べ替えるほうが速いことが多い
  - インデックスを付けても、`ORDER BY` を書かなければ並び順は保証されない。並び順が必要なら、必ず `order` を書く
- インデックスを付けるかどうかは、次の目安で決める
  - カーディナリティ（列の値の種類の数）が高い列に付ける
    - 例：`member_id` は会員の数だけ値の種類があるので付ける。`gender` は2種類しかないので付けない
  - 実際の検索の条件で当たる行の割合（選択率）が、全体の一部（目安：10〜20%以下）になるときに付ける
    - カーディナリティとは別のこと。カーディナリティは「列に値が何種類あるか」、選択率は「その検索の条件で、全体の何割が当たるか」
  - 行数の多いテーブル（目安：数万~数十万行以上）に付ける
    - 理由：行が少ないと、DB はインデックスを使わずに、全件を読むほうを選ぶため
  - 数字は実務の目安で、公式の基準ではない。実際にインデックスを使うかは、PostgreSQL のプランナーが統計情報（`ANALYZE` で集める）をもとに決める。迷ったら `EXPLAIN` で確かめる
- 行が増えて必要になったら、後からインデックスを足す
  - 例：notifications の `[member_id, created_at]` は、会員の数に比例して増えるが、今は行が少ないので付けない
  - 後から足すときは、メンテナンス時間に足すか、`CREATE INDEX CONCURRENTLY`（Rails では `algorithm: :concurrently`）で足す
    - 理由：ふつうに足すと、インデックスを作っている間、テーブルへの書き込みが止まるため。`CONCURRENTLY` なら書き込みは止まらないが、時間がかかり、マイグレーションのトランザクションも外す必要がある（`disable_ddl_transaction!`）
- 重複を防ぎたい列には、一意インデックス（`unique: true`）を付ける
  - 一意インデックスは、正しさ（重複を防ぐ）のために付けるので、行数やカーディナリティの目安に関係なく付ける
  - 一意インデックスは、そもそもインデックスとの相性がよい。すべての値が違う（カーディナリティが最大）ので、全部の列を指定すれば、当たるのは1行以下になるため（公式の記述ではなく、一意の定義からの推論）
  - 一意インデックスも、普通のインデックスと同じ B-tree で、検索にもそのまま使われる。同じ列に、普通のインデックスを別に作らない
    - 理由：作っても重複するだけで、検索は速くならず、書き込みのたびに両方を更新するコストと容量だけが増えるため
  - `uniqueness` のバリデーションとセットにする
    - 理由：バリデーションは「保存の前に SELECT で確かめる」だけなので、同時に届いた2つのリクエストは、どちらも「重複なし」と判断して保存してしまう。一意インデックスなら、2件目の INSERT を DB が拒否する（`ActiveRecord::RecordNotUnique`）
  - 複合の一意インデックスで一意になるのは、列の組み合わせ（それぞれの列は一意でなくてよい）
  - 一意インデックスの列は、値が必ずあるなら `null: false` にする（公式のルールではなく、下の NULL の扱いからの判断）
    - 理由：NULL どうしは同じ値とみなされず、NULL を含む行は、一意インデックスがあっても何行でも入ってしまうため
- 参照（インデックスが `ORDER BY` を並べ替えなしで満たせること、使うかどうかはプランナーが決めること）：https://www.postgresql.org/docs/current/indexes-ordering.html
- 参照（`ORDER BY` がなければ、DB がいちばん速く出せる順で返すこと。SQL は、`ORDER BY` で指定しない限り、特定の順で返すことを約束していないこと）：https://www.postgresql.org/docs/current/sql-select.html#SQL-LIMIT
- 参照（一意にできるのは B-tree インデックスだけであること、一意インデックスは重複を許さないこと、複合の一意は全部の列が同じときだけ拒否すること、NULL は同じとみなされないこと、一意にした列に別のインデックスを作っても重複するだけであること）：https://www.postgresql.org/docs/current/indexes-unique.html
- 参照（インデックスはデータベース全体に負荷を加えるので、考えて使うこと）：https://www.postgresql.org/docs/current/indexes.html
- 参照（一意制約は、それぞれの列ではなく組み合わせで一意にすること、一意制約があっても、列のどれかに NULL を含む行は重複して保存できること）：https://www.postgresql.org/docs/current/ddl-constraints.html#DDL-CONSTRAINTS-UNIQUE-CONSTRAINTS
- 参照（行が少ないとインデックスは使われないこと、`ANALYZE` を先に実行すること）：https://www.postgresql.org/docs/current/indexes-examine.html
- 参照（プランナーは、`WHERE` の条件ごとに当たる行の割合（selectivity：選択率）を見積もること。統計情報には、列の値の種類の数と、よく出る値（`most_common_vals`）が入ること）：https://www.postgresql.org/docs/current/planner-stats.html
- 参照（インデックスを作っている間は、テーブルへの書き込みが止まること、`CONCURRENTLY` はもっと時間がかかること）：https://www.postgresql.org/docs/current/sql-createindex.html#SQL-CREATEINDEX-CONCURRENTLY
- 参照（`uniqueness` のバリデーションだけでは、同時のリクエストを防げないこと）：https://guides.rubyonrails.org/active_record_validations.html#uniqueness
- 参照（`add_index` の `unique` オプション、`algorithm: :concurrently` と、それがトランザクションの中ではできないこと）：https://api.rubyonrails.org/classes/ActiveRecord/ConnectionAdapters/SchemaStatements.html#method-i-add_index

### 外部キー
- 外部キーの列を作る前に、そもそも、その外部キーの列が必要かを見極める
  - 例：notifications は、通知の内容を写して持つので、events への外部キーの列を持たない
- 外部キーの列には、基本的に外部キー制約を必ず付ける
  - 理由：「外部キー制約」の節を参照（`belongs_to` の確認だけでは、参照先の存在を守りきれないため）
  - ただし、次の場合は外部キー制約を付けられない、または付けない
    - ポリモーフィック関連：参照先のテーブルが1つに決まらないので、付けられない
    - 参照先が消えても、ID をそのまま残したいとき：制約があると参照先を削除できず、`on_delete: :nullify` では ID が NULL になるので、付けない（公式の記述ではなく推論）
- 外部キー制約を付けるときは、`t.references` を使う
  - 理由：`references` なら、列・インデックス・外部キー制約を1行で書ける。列のメソッド（`t.bigint` など）には `foreign_key:` オプションがないので、`references` を使わないと、外部キー制約を別の行で足す必要がある
    ```ruby
    # references を使う場合
    t.references :member, null: false, foreign_key: true

    # references を使わない場合（外部キー制約は別の行）
    t.bigint :member_id, null: false, index: true
    t.foreign_key :members
    ```
- 外部キー制約を付けて、その列の単独のインデックスを付けないときも、`t.references` を使い、`index: false` を指定する（`t.bigint` と `t.foreign_key` の組み合わせにしない）
    ```ruby
    t.references :event, null: false, foreign_key: true, index: false
    ```
  - 理由：外部キー制約を付けるときの書き方を `t.references` にそろえるため（このプロジェクトの判断）
- 外部キー制約を付けないときは、`references` を使わず、列のメソッドで書く。インデックスも、付けるかを判断して `index:` で明示する
    ```ruby
    t.bigint :member_id, null: false, index: true
    ```
  - 理由：外部キー制約を付けていないことと、インデックスを付けるかどうかを、コードで見てわかるようにするため（このプロジェクトの判断）。インデックスは、書き込みのたびに更新され、容量も使うので、パフォーマンスに関わる（「パフォーマンス（インデックス）」を参照）
- ポリモーフィック関連（`polymorphic: true`）は、安易に使わない
  - 理由：参照先のテーブルが1つに決まらないので、外部キー制約を付けられず、参照先の存在を DB で守れないため（Rails も `polymorphic` と `foreign_key` を同時に指定するとエラーにする。ドキュメントではなくソースコードで確かめた）
- 参照（`references` は列・インデックス・外部キー制約をまとめて作る短い書き方であること）：https://guides.rubyonrails.org/active_record_migrations.html#creating-associations
- 参照（`references` の `index:` は初期値が `true` で、`false` を指定できること）：https://api.rubyonrails.org/classes/ActiveRecord/ConnectionAdapters/SchemaStatements.html#method-i-add_reference
- 参照（列のメソッドのオプション。`index:` はあるが、`foreign_key:` はないこと）：https://api.rubyonrails.org/classes/ActiveRecord/ConnectionAdapters/TableDefinition.html#method-i-column
- 参照（ポリモーフィック関連）：https://guides.rubyonrails.org/association_basics.html#polymorphic-associations
- 参照（インデックスはデータベース全体に負荷を加えるので、考えて使うこと）：https://www.postgresql.org/docs/17/indexes.html

### 外部キー制約
- 外部キー制約は、参照する側に「参照される側に存在しない ID」を持つ行を作らせない制約
  - 参照する側：ID を持つテーブル。`belongs_to` を書くほう（例：notifications の `member_id`）
  - 参照される側：ID を持たれるテーブル。`has_many` を書くほう（例：members の `id`）
- 参照する側：存在しない ID を持つ行は、DB がエラーにして保存させない。参照する側の行の削除は、そのままできる
- 参照される側：参照されている行は、既定（NO ACTION）では削除できない（消し方と、削除させないときの使い分けは「データ削除時の、参照する側の行の扱い」を参照）
- 関連の列には、外部キー制約を付ける
  - 理由：`belongs_to` の確認はアプリの中だけなので、`delete` や `insert_all` などバリデーションを通らない操作や、同時のリクエストを防げないため
- 外部キー制約を付けるときは、参照する側の列にインデックスを付けるかを判断する。`t.references` は初期値でインデックスを作るので、付けないときは `index: false` を書く
  - 次のどちらかがあり、行が多くなるテーブルなら付ける
    - 参照される側の行を削除する（またはその ID を書き換える）：DB は参照する側のテーブルから、その ID と一致する行を探す（インデックスがなければ、参照する側を全件読むことになる：推論）
      - 参照（https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-FK）の、参照する側の列にインデックスを付ける理由と、自動では作られないこと："Since a DELETE of a row from the referenced table or an UPDATE of a referenced column will require a scan of the referencing table for rows matching the old value, it is often a good idea to index the referencing columns too. Because this is not always needed, and there are many choices available on how to index, the declaration of a foreign key constraint does not automatically create an index on the referencing columns."
    - アプリがその列で検索する（例：`member.notifications` の `WHERE member_id = ?`）
  - 複数の列をまとめたインデックスの、いちばん左の列には、単独のインデックスを付けなくてよい（例：`[event_id, member_id]` のインデックスがあれば、`event_id` だけで探すときもこれが使えるので、`event_id` だけのインデックスは不要）
    - 参照（複合インデックスは、先頭の列に条件があるときに最も効率がよいこと）：https://www.postgresql.org/docs/17/indexes-multicolumn.html
      - "A multicolumn B-tree index can be used with query conditions that involve any subset（部分集合） of the index's columns, but the index is most efficient when there are constraints on the leading (leftmost) columns."
  - 付けないことで避けられるもの：インデックスは、書き込みのたびに更新され、容量も使う（「パフォーマンス（インデックス）」を参照）
  - PostgreSQL は、参照する側のインデックスを自動では作らない。公式は「付けるとよいことが多いが、いつも必要なわけではない」としている
- 参照（外部キー制約の定義、NO ACTION が既定なこと、`CASCADE`、参照する側にインデックスが自動で作られないこと）：https://www.postgresql.org/docs/17/ddl-constraints.html#DDL-CONSTRAINTS-FK
  - 参照する側・参照される側（テーブルと列）の定義："We say that in this situation the orders table is the referencing table and the products table is the referenced table. Similarly, there are referencing and referenced columns."
- 参照（`references` はインデックスを作り、`foreign_key` で外部キー制約を作ること）：https://guides.rubyonrails.org/active_record_migrations.html#references
- 参照（外部キー制約は、DB で守るほうが安全とされること）：https://guides.rubyonrails.org/active_record_migrations.html#active-record-and-referential-integrity

### データ削除時の、参照する側の行の扱い
- 外部キー制約（既定の NO ACTION）があると、参照されている行は削除できない（「外部キー制約」を参照）。参照される側の行を削除するときは、参照する側の行をどうするかを決める
- 一緒に消すなら、次のどれかにする
  - 先に、参照する側の行をアプリで消す
  - Rails で消す（`has_many` の `dependent:`）。`dependent:` は、参照される側の行を `destroy` で消したときだけ動く（`delete` や SQL で消したときは動かない）
    - `:destroy`：Rails が参照する側の行を1件ずつ `destroy` する。参照する側のコールバックが動くが、件数が多いと重い
    - `:delete_all`：Rails が参照する側の行を DELETE 1文でまとめて消す。参照する側のコールバックは動かない
  - DB で消す（`foreign_key: { on_delete: :cascade }`）。参照される側の行を `destroy`・`delete`・SQL のどれで消しても、DB が参照する側の行を一緒に消す。ただし、参照する側の Rails のコールバックは動かない（推論）
  - NULL にする方法（`:nullify`）は、`null: false` の列では使えない
- 参照されている間は、参照される側の行を削除させないときは、`dependent:` を次のように使い分ける（例：申込のあるイベントは削除させない）
  - `:restrict_with_error`：特別な理由がなければ、これを使う
    - 削除を止めるもの：Rails（DELETE を送る前に、参照する側の行があるかを確認する）
    - 止めたときの結果：`destroy` が `false` を返し、`errors` にエラー文が入る
    - 使う場面：削除できないことが、ユーザーの操作として普通に起こるとき。画面でエラー文を伝える（例：管理者が削除ボタンを押したが、申込がある）
  - `:restrict_with_exception`
    - 削除を止めるもの：Rails（DELETE を送る前に、参照する側の行があるかを確認する）
    - 止めたときの結果：例外 `ActiveRecord::DeleteRestrictionError`
    - 使う場面：削除できないことが、起きるはずがないとき。起きたら、開発者がエラーの通知やログで気づけるようにする（例：申込のあるイベントには削除ボタンを出していない、バッチから削除する）
  - 指定なし
    - 削除を止めるもの：DB の外部キー制約（Rails は確認せずに DELETE を送る）
    - 止めたときの結果：例外 `ActiveRecord::InvalidForeignKey`
    - 使う場面：Rails では何も宣言せず、DB の制約だけで防ぐとき

  ```ruby
  # app/models/event.rb
  has_many :event_entries, dependent: :restrict_with_error

  # 呼ぶ側は、save と同じ形で書ける
  if event.destroy
    # 削除できた（申込が0件）
  else
    event.errors.full_messages # => ["申込があるため削除できません"]
  end
  ```
  - 3つとも、参照されている行は削除されない。違うのは、誰が止めるかと、止めたことの伝え方
  - 使い分けの基準は、公式には書かれていない（このプロジェクトの判断）
  - `dependent:` は `destroy` のときだけ動く。`delete` や SQL で削除したときは、どの指定でも、DB の外部キー制約が止める
  - 参照（`restrict_with_error` と `restrict_with_exception`）：https://guides.rubyonrails.org/association_basics.html#dependent
    - ":restrict_with_exception causes an ActiveRecord::DeleteRestrictionError exception to be raised if there is an associated record"
    - ":restrict_with_error causes an error to be added to the owner if there is an associated object"
  - 参照（指定なしのときは、Rails は何もしないこと）：https://api.rubyonrails.org/v8.0/classes/ActiveRecord/Associations/ClassMethods.html#method-i-has_many
    - ":dependent Controls what happens to the associated objects when their owner is destroyed. ... nil do nothing (default)."
  - 参照（DB が削除を拒否したときの例外）：https://api.rubyonrails.org/v8.0/classes/ActiveRecord/InvalidForeignKey.html
    - "Raised when a record cannot be inserted or updated because it references a non-existent record, or when a record cannot be deleted because a parent record references it."
- 参照（`dependent:` の各値、`:nullify` は `NOT NULL` の列に使わないこと）：https://guides.rubyonrails.org/association_basics.html#dependent
- 参照（`on_delete` オプション）：https://api.rubyonrails.org/classes/ActiveRecord/ConnectionAdapters/SchemaStatements.html#method-i-add_foreign_key

### トランザクション
- トランザクションは、いくつかの SQL をひとまとめにして、「全部 DB に反映する」か「全部なかったことにする」かのどちらかにする仕組み
  - 例：銀行の振込で、「A さんの口座から 100 円引く UPDATE」と「B さんの口座に 100 円足す UPDATE」を実行する。1つ目の UPDATE のあとでエラーが起きると、A さんの口座からお金が減ったまま、B さんの口座は増えない。2つの UPDATE を1つのトランザクションにすると、途中でエラーが起きたときは、DB が1つ目の UPDATE も取り消すので、A さんのお金は減らない
  ```sql
  BEGIN;                                                      -- トランザクションを始める
  UPDATE accounts SET balance = balance - 100 WHERE name = 'A';
  UPDATE accounts SET balance = balance + 100 WHERE name = 'B';
  COMMIT;                                                     -- 2つの UPDATE を DB に反映する（途中で ROLLBACK すると、2つとも取り消す）
  ```
- 参照（トランザクションは、いくつかの手順を「全部か、何もなしか」の1つの操作にまとめる）：https://www.postgresql.org/docs/current/tutorial-transactions.html
  - "The essential point of a transaction is that it bundles multiple steps into a single, all-or-nothing operation."

### ロック
- ロックは、あるトランザクションがテーブルや行にロックをかけている間、ほかのトランザクションが、競合するロックをかけようとすると、DB がそのトランザクションを待たせる仕組み（公式に同じ文はない。下の最初の3つの参照をまとめたもの）
- PostgreSQL のロックには、テーブル全体にかける表ロックと、テーブルの行にかける行ロックがある。PostgreSQL のほとんどのコマンドは、実行中に、コマンドが使っているテーブルを削除されたり、合わない形で変えられたりしないように、自動でロックをかける
- ロックには種類（`ACCESS SHARE`・`ROW EXCLUSIVE`・`FOR UPDATE` など）があり、どの種類とどの種類が競合するかは、PostgreSQL が決めている。競合しない種類どうしなら、複数のトランザクションが、同じテーブルや行に同時にロックをかけられる。組み合わせの一覧は、表ロックは「Table 13.2. Conflicting Lock Modes」、行ロックは「Table 13.3. Conflicting Row-Level Locks」にある
  - 例：普通の `SELECT` は、読むテーブルに表ロック `ACCESS SHARE` をかける。UPDATE・DELETE・INSERT は、書き込むテーブルに表ロック `ROW EXCLUSIVE` をかける。この2つは競合しないので、あるトランザクションが events テーブルを `SELECT` で読んでいる間も、ほかのトランザクションは events テーブルに UPDATE・DELETE・INSERT できる

- 参照（2つのトランザクションは、同じテーブルに、競合するロックを同時に持てない）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-TABLES
  - "Two transactions cannot hold locks of conflicting modes on the same table at the same time."
- 参照（2つのトランザクションは、同じ行に、競合するロックを同時に持てない）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-ROWS
  - "two transactions can never hold conflicting locks on the same row."
- 参照（表ロックでも行ロックでも、ロックを取ろうとするトランザクションは、競合するロックが外れるまで待つ）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-DEADLOCKS
  - "So long as no deadlock situation is detected, a transaction seeking either a table-level or row-level lock will wait indefinitely for conflicting locks to be released."
- 参照（PostgreSQL のほとんどのコマンドは、使うテーブルを削除されたり、合わない形で変えられたりしないように、自動でロックをかける）：https://www.postgresql.org/docs/current/explicit-locking.html#EXPLICIT-LOCKING
  - "Also, most PostgreSQL commands automatically acquire locks of appropriate modes to ensure that referenced tables are not dropped or modified in incompatible ways while the command executes."
- 参照（普通の `SELECT` は、読むテーブルに `ACCESS SHARE` をかける。`ACCESS SHARE` と競合するのは `ACCESS EXCLUSIVE` だけ）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-TABLES
  - "The `SELECT` command acquires a lock of this mode on referenced tables."
  - "Conflicts with the `ACCESS EXCLUSIVE` lock mode only."
- 参照（UPDATE・DELETE・INSERT は、書き込むテーブルに `ROW EXCLUSIVE` をかける）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-TABLES
  - "The commands `UPDATE`, `DELETE`, `INSERT`, and `MERGE` acquire this lock mode on the target table (in addition to `ACCESS SHARE` locks on any other referenced tables)."
- 参照（ロックの種類の違いは、どの種類と競合するかだけ）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-TABLES
  - "The only real difference between one lock mode and another is the set of lock modes with which each conflicts (see Table 13.2)."
- 参照（競合しない種類どうしなら、複数のトランザクションが同時にロックをかけられる）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-TABLES
  - "Non-conflicting lock modes can be held concurrently by many transactions."

#### ロックの種類
- Rails には、悲観ロックと楽観ロックの2つがある
  - 悲観ロック（`ActiveRecord::Locking::Pessimistic`）：PostgreSQL の行ロック（`SELECT ... FOR UPDATE` など）にあたる。DB が行をロックして、ほかのトランザクションを待たせる
  - 楽観ロック（`ActiveRecord::Locking::Optimistic`）：PostgreSQL のロックにあたるものはない。DB のロックは使わず、Rails が、テーブルの `lock_version` 列で、読んだあとにほかの人が更新したかを確かめる。ほかの人が更新していたら、Rails は `ActiveRecord::StaleObjectError` を出して、保存しない
- 参照（Active Record のロックの仕組みは、楽観ロックと悲観ロックの2つ）：https://guides.rubyonrails.org/active_record_querying.html#locking-records-for-update
  - "Active Record provides two locking mechanisms:"
  - "Optimistic Locking"
  - "Pessimistic Locking"
- 参照（Rails の悲観ロックは、`SELECT … FOR UPDATE` などで行ロックをかける）：https://api.rubyonrails.org/classes/ActiveRecord/Locking/Pessimistic.html
  - "Locking::Pessimistic provides support for row-level locking using SELECT … FOR UPDATE and other lock types."
- 参照（楽観ロックは `lock_version` 列で動き、ほかの人が更新していたら `StaleObjectError` を出す）：https://api.rubyonrails.org/classes/ActiveRecord/Locking/Optimistic.html
  - "Active Record supports optimistic locking if the `lock_version` field is present."
  - "an ActiveRecord::StaleObjectError exception is thrown if that has occurred and the update is ignored."
- `FOR UPDATE`・`FOR SHARE` は、`SELECT` の最後に付ける句。付けると、PostgreSQL が、その `SELECT` で読んだ行に行ロックをかける。句の名前が、そのまま行ロックの種類の名前になっている
  ```sql
  SELECT * FROM events WHERE id = 1;              -- 普通の SELECT。行ロックはかけない
  SELECT * FROM events WHERE id = 1 FOR UPDATE;   -- 読んだ行（id = 1）に、行ロック FOR UPDATE をかける
  SELECT * FROM events WHERE id = 1 FOR SHARE;    -- 読んだ行（id = 1）に、行ロック FOR SHARE をかける
  ```
  - `FOR UPDATE`（排他ロック）：ほかのトランザクションは、その行を UPDATE・DELETE しようとしても、`FOR UPDATE`・`FOR SHARE` でロックしようとしても、待たされる
  - `FOR SHARE`（共有ロック）：ほかのトランザクションも、同じ行に `FOR SHARE` をかけられる。UPDATE・DELETE・`FOR UPDATE` は待たされる
  - どちらでも、普通の `SELECT` は待たされない
- 参照（`FOR UPDATE`・`FOR SHARE` などを付けると、`SELECT` は、読んだ行を同時の更新から守るためにロックする）：https://www.postgresql.org/docs/current/sql-select.html#SQL-FOR-UPDATE-SHARE
  - "If `FOR UPDATE`, `FOR NO KEY UPDATE`, `FOR SHARE` or `FOR KEY SHARE` is specified, the `SELECT` statement locks the selected rows against concurrent updates."
- 参照（`FOR SHARE` は、排他ロックではなく共有ロックをかける）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-ROWS
  - "Behaves similarly to `FOR NO KEY UPDATE`, except that it acquires a shared lock rather than exclusive lock on each retrieved row."
- 参照（共有ロックは、UPDATE・DELETE・`FOR UPDATE` を待たせるが、`FOR SHARE` は待たせない）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-ROWS
  - "A shared lock blocks other transactions from performing `UPDATE`, `DELETE`, `SELECT FOR UPDATE` or `SELECT FOR NO KEY UPDATE` on these rows, but it does not prevent them from performing `SELECT FOR SHARE` or `SELECT FOR KEY SHARE`."
- 参照（行ロックは、普通の `SELECT` を待たせない）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-ROWS
  - "Row-level locks do not affect data querying; they block only writers and lockers to the same row."
- `with_lock` は悲観ロック。`SELECT ... FOR UPDATE` で、読んだ行に排他ロックをかける。ほかのトランザクションは、その行を UPDATE・DELETE しようとしても、`FOR UPDATE`・`FOR SHARE` などでロックしようとしても、待たされる
- 参照（`with_lock` などが使う `FOR UPDATE` は、排他の行ロック）：https://api.rubyonrails.org/classes/ActiveRecord/Locking/Pessimistic.html#method-i-lock-21
  - "pass true for "FOR UPDATE" (the default, an exclusive row lock)."
- 参照（`FOR UPDATE` でロックした行は、ほかのトランザクションが UPDATE・DELETE・ロックしようとすると、待たされる）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-ROWS
  - "That is, other transactions that attempt UPDATE, DELETE, SELECT FOR UPDATE, SELECT FOR NO KEY UPDATE, SELECT FOR SHARE or SELECT FOR KEY SHARE of these rows will be blocked until the current transaction ends;"

#### 同時に更新されても上限を超えないようにする（`with_lock`）
- 2つのリクエストが同時に「件数を数えて、上限より少なければ更新する」と、両方が同じ件数を数えて、両方とも更新し、上限を超える。これを防ぐときは、`with_lock` を使う
  - 例：申込の承認（`Event#approve_entry`）。events テーブルの、そのイベントの1行をロックしてから人数を数えるので、2人の管理者が同時に承認しても、定員を超えない
  ```ruby
  with_lock do          # BEGIN → SELECT * FROM events WHERE id = ... FOR UPDATE
    # 人数を数えて、申込を承認済みにする
  end                   # COMMIT（ここでロックが外れる）
  ```
- 承認済みの人数が定員を超えないようにするには、次の2つのルールを両方守る（申込の数には上限をかけない。定員で絞るのは承認のとき）
  1. `approve_entry` の中で `with_lock` を使う。`with_lock` がないと、2人の管理者が同時に `approve_entry` で承認したとき、両方が同じ人数を数えて、両方とも承認し、定員を超える
     - `with_lock` は、events テーブルのイベントの行をロックしてから、ブロックの中（人数を数える `SELECT` と、承認の UPDATE）を実行する。ロックは、ブロックが終わって COMMIT するまで外れない。そのため、2人目の `approve_entry` は、ブロックに入る前（イベントの行をロックしようとした時点）で待たされ、人数を数える `SELECT` まで進めない
     - 人数を数える `SELECT` そのものは、ロックをかけない普通の `SELECT`。ただ、2人目がこの `SELECT` を実行するのは1人目の COMMIT のあとになるので、1人目の承認を含めた人数を読む
  2. 承認する処理は、すべて `event.approve_entry(entry)` を通す。`approve_entry` を通らない処理は、events テーブルの行をロックしないので、`approve_entry` の `with_lock` に待たされない。その処理は、普通の `SELECT` で人数を数えるので、ほかの管理者が承認して、まだ COMMIT していない分を数えず、定員を超えることがある
     - `entry.approved!` だけでなく、`entry.update!(status: :approved)`・`update_all(status: :approved)`・Rails コンソールでの承認も、`approve_entry` を通らない承認になる
     - COMMIT 前の変更が、ほかのトランザクションの普通の `SELECT` から見えないこと自体は、PostgreSQL の正しい動き（COMMIT 前の変更は、あとで ROLLBACK で取り消されるかもしれないため。この理由は推論）。問題になるのは、見えない状態のまま「人数を数えて、定員より少なければ承認する」を同時に実行したとき。`with_lock` は、見え方は変えずに、人数を数えるタイミングを相手の COMMIT のあとにずらす。ルール2は、このずらす仕組み（`with_lock`）を、承認するすべての処理に通らせるためのルール
- 参照（`with_lock` は、トランザクションを始めて、その中でロックを取る）：https://api.rubyonrails.org/classes/ActiveRecord/Locking/Pessimistic.html#method-i-with_lock
  - "Wraps the passed block in a transaction, reloading the object with a lock before yielding."
- 参照（行ロックは、普通の `SELECT` を待たせない）：https://www.postgresql.org/docs/current/explicit-locking.html#LOCKING-ROWS
  - "Row-level locks do not affect data querying; they block only writers and lockers to the same row."
- 参照（普通の `SELECT` は、COMMIT 前の変更を見ない）：https://www.postgresql.org/docs/current/transaction-iso.html#XACT-READ-COMMITTED
  - "When a transaction uses this isolation level, a `SELECT` query (without a `FOR UPDATE/SHARE` clause) sees only data committed before the query began; it never sees either uncommitted data or changes committed by concurrent transactions during the query's execution."

### タイムゾーン
- アプリのタイムゾーンを日本時間にする（`config/application.rb` に `config.time_zone = "Tokyo"`。設定済み）。`config.active_record.default_timezone`（DBに保存する日時と、DBから取り出す日時を、UTCとローカルのタイムゾーンのどちらで扱うかを決める設定）は、初期値の `:utc` から変えない
  - ここでの「ローカルのタイムゾーン」は、Railsが動いているサーバー（開発環境では Docker の `app` コンテナ。Dockerfile で `TZ=UTC`）のタイムゾーンで、`config.time_zone` の日本時間とは別のもの

  | | 時刻 | 決める設定 | 例：管理者が開催開始日時に「2026-11-22 18:00」と入力した場合 |
  | --- | --- | --- | --- |
  | 入力の解釈 | 日本時間 | `Time.zone`（＝ `config.time_zone`） | 日本時間の18:00として扱う（公式ドキュメントで直接の記述は見つかっていないが、動作で確認済み） |
  | DBへの保存 | UTC | `config.active_record.default_timezone` | UTCの09:00として保存する |
  | 画面の表示 | 日本時間 | `Time.zone`（＝ `config.time_zone`） | 18:00と表示する |

  - `Time.zone` は、リクエストの中で `Time.zone=` などで設定されていなければ、`config.time_zone` のタイムゾーンになる

  - 理由：会員も管理者も日本にいて、イベントも日本時間で開催されるため。アプリのタイムゾーンをUTCのままにすると、入力された「18:00」がUTCとして解釈され、日本時間では翌日の3:00として保存されてしまう
  - 利用者ごとにタイムゾーンを切り替える方法（アプリはUTCのまま、リクエストごとに利用者のタイムゾーンに切り替える）は採用しない。利用者が複数のタイムゾーンにいるサービス向けの方法で、日本だけのサービスでは、切り替えの仕組みを作るコストに見合わないため。海外の利用者を想定するようになったら移行する（DBはどちらもUTCなので、保存済みのデータを変換する必要はない）
- 現在時刻や日時の文字列は、アプリのタイムゾーンを使うメソッドで扱う

  | 使わない | 使う | 理由 |
  | --- | --- | --- |
  | `Time.now` | `Time.current` | `Time.now` は、Railsが動いているサーバー（開発環境では Docker の `app` コンテナ。Dockerfile で `TZ=UTC`）の時刻を使い、アプリのタイムゾーン（`config.time_zone`）を使わないため |
  | `Date.today` | `Date.current` | `Date.today` はシステム（Railsが動いているサーバー）のタイムゾーンを使い、`Date.current` はアプリのタイムゾーン（`config.time_zone`）を考慮するため。アプリのタイムゾーン（日本時間）はサーバーのタイムゾーン（UTC）より進んでいるので、日本時間の0:00〜9:00は `Date.today` が前日の日付になる（Railsガイドでも「`Date.today` が `Date.yesterday` と等しくなる可能性がある」とされている） |
  | `Time.parse(...)` | `Time.zone.parse(...)` | アプリのタイムゾーンで解釈するため |

- 参照（`config.time_zone` の説明）：https://guides.rubyonrails.org/v8.0/configuring.html#config-time-zone
- 参照（`config.active_record.default_timezone` は、DBから日時を取り出すときに `Time.utc` と `Time.local` のどちらを使うかを決める設定で、初期値は `:utc`）：https://guides.rubyonrails.org/v8.0/configuring.html#config-active-record-default-timezone
- 参照（タイムスタンプは標準でUTCで、`config.active_record.default_timezone = :local` にするとローカルのタイムゾーンになること）：https://api.rubyonrails.org/classes/ActiveRecord/Timestamp.html#module-activerecord-timestamp-active-record-timestamp
- 参照（`datetime` と `time` のカラムは、DBにUTCで保存され、取り出すときに `Time.zone` に変換されること）：https://api.rubyonrails.org/classes/ActiveRecord/Timestamp.html#module-activerecord-timestamp-time-zone-aware-attributes
- 参照（`Time.zone` は、リクエストの中で設定されていなければ `config.time_zone` のタイムゾーンを返すこと）：https://api.rubyonrails.org/classes/Time.html#method-c-zone
- 参照（`Time.current` は、`config.time_zone` が設定されていれば `Time.zone.now` を返すこと）：https://api.rubyonrails.org/classes/Time.html#method-c-current
- 参照（`Time.zone.now` は、`Time.zone` のタイムゾーンでの現在時刻を `ActiveSupport::TimeWithZone` で返すこと）：https://api.rubyonrails.org/classes/ActiveSupport/TimeZone.html#method-i-now
- 参照（`Time.parse` はRubyの標準ライブラリのメソッドで、文字列にタイムゾーンやオフセットがない場合は `zone` 引数で指定すること）：https://docs.ruby-lang.org/en/master/Time.html#method-c-parse
- 参照（`Time.zone.parse` は、文字列を解析して、`Time.zone` のタイムゾーンの時刻を作ること）：https://api.rubyonrails.org/classes/ActiveSupport/TimeZone.html#method-i-parse
- 参照（`Date.current` は、`config.time_zone` が設定されていれば `Time.zone.today` を返すこと）：https://api.rubyonrails.org/classes/Date.html#method-c-current
- 参照（`Date.today` はデフォルトでシステムのタイムゾーンを使うこと、日付を比べるときは `Date.today` ではなく `Date.current` を使うこと、`Date.today` が `Date.yesterday` と等しくなる可能性があること）：https://guides.rubyonrails.org/v8.0/active_support_core_extensions.html#date-current
- 参照（`Time.now` ではなく `Time.current`、`Time.parse` ではなく `Time.zone.parse` を使うこと、利用者ごとにタイムゾーンを切り替える方法。公式ではないが、Railsの分野で広く参照されている thoughtbot の記事「It's About Time (Zones)」）：https://thoughtbot.com/blog/its-about-time-zones

### Rakeタスク
- Railsの機能（モデルやDB）を使うスクリプトは、カスタムRakeタスクとして `lib/tasks/*.rake` に書く（例：管理者の作成 `admin:create`）
- モデルやDBを使うタスクは、`environment` タスクに依存させる（Railsアプリを読み込むため）
  - 参照：https://guides.rubyonrails.org/command_line.html#custom-rake-tasks
- 引数を受け取るタスクは、Rakeのドキュメントの書き方に合わせる（例：`task :create, [ :name, :email_address ] => [ :environment ] do |_, args|`）
  - 参照：https://ruby.github.io/rake/doc/rakefile_rdoc.html#tasks-that-expect-parameters-and-have-prerequisites

### セキュリティ
#### 根拠にする指針（NIST・OWASP）
セキュリティの判断は、NIST の指針を主な根拠にし、OWASP は同じ考え方の補足として使う。

| | NIST | OWASP |
| --- | --- | --- |
| 正式名 | National Institute of Standards and Technology（アメリカ国立標準技術研究所） | Open Worldwide Application Security Project |
| どんな組織か | アメリカ商務省の機関。計測・標準・技術を扱う | ソフトウェアのセキュリティを良くするための、アメリカの非営利団体。資料はすべて無料で公開されている |
| ここで使う資料 | SP 800-63B：ログイン（認証）の要件を定めた指針。もともとは政府のシステム向け | Authentication Cheat Sheet：ログインの作り方の、開発者向けの実践的な指針 |
| 扱い | 主な根拠 | 補足（例：パスワードの長さは、OWASP も NIST SP 800-63B を根拠にしている） |

- 参照（NIST がアメリカ商務省の機関であること）：https://www.nist.gov/about-nist
- 参照（SP 800-63B が、政府のシステムを使う人の認証についての指針であること。冒頭の Abstract の「This guideline focuses on the authentication of subjects who interact with government information systems」）：https://pages.nist.gov/800-63-4/sp800-63b.html
- 参照（OWASP が、ソフトウェアのセキュリティを良くするための非営利団体で、資料が誰でも無料で使えること）：https://owasp.org/about/
- 参照（Cheat Sheet Series が、アプリのセキュリティのテーマごとに、大事な情報を簡潔にまとめたものであること）：https://cheatsheetseries.owasp.org/
- NIST の指針は、要件の強さを SHALL（しなければならない）、SHOULD（すべき）、MAY（してよい）で書き分けている。NIST を根拠にするルールでは、理由にどれにあたるかも書く
  - 参照（大文字の SHALL・SHOULD・MAY が、それぞれ何を意味するか）：https://pages.nist.gov/800-63-4/sp800-63b.html#notations

#### パスワードの長さ
- パスワードだけでログインする場合は、最小15文字にする（例：会員のログイン）
  - 理由：NIST SP 800-63B-4 で、パスワードだけでログインする場合は、最小15文字にしなければならない（SHALL）とされているため
  - 参照（NIST SP 800-63B-4 の 3.1.1.2「Password Verifiers」の箇条書き「Verifiers and CSPs SHALL require passwords that are used as a single-factor authentication mechanism to be a minimum of 15 characters in length.」）：https://pages.nist.gov/800-63-4/sp800-63b.html#passwordver
- 二段階認証を入れた場合は、最小8文字まで短くしてよい
  - 理由：同じ NIST SP 800-63B-4 で、二段階認証の一部として使うパスワードは、短くしてよいが最小8文字にしなければならない（SHALL）とされているため
  - 参照（上と同じ箇条書きの続きの文「Verifiers and CSPs MAY allow passwords that are only used as part of multi-factor authentication processes to be shorter but SHALL require them to be a minimum of eight characters in length.」）：https://pages.nist.gov/800-63-4/sp800-63b.html#passwordver
  - 参考（前の版の NIST SP 800-63B の 5.1.1.2「Memorized Secret Verifiers」の文「Verifiers SHALL require subscriber-chosen memorized secrets to be at least 8 characters in length.」。二段階認証があるかどうかに関係なく最小8文字としていた。「8文字以上」が広まったのはこの版の影響が大きいが、今の版では、パスワードだけでログインする場合は15文字に変わった）：https://pages.nist.gov/800-63-3/sp800-63b.html#-5112-memorized-secret-verifiers
  - 参照（OWASP Authentication Cheat Sheet の「Implement Proper Password Strength Controls」の文「If MFA is enabled passwords shorter than 8 characters are considered to be weak」「If MFA is not enabled passwords shorter than 15 characters are considered to be weak」。NIST と同じ考え方）：https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html#implement-proper-password-strength-controls
- 上限は `has_secure_password` が確認する72バイト（bcrypt が扱える長さ）。英数字なら72文字まで入るので、NIST の「最大の長さは、少なくとも64文字まで許すべき」（SHOULD）も満たす
  - 参照（`has_secure_password` の説明の、パスワードが72バイト以内であることを確認するバリデーション）：https://api.rubyonrails.org/classes/ActiveModel/SecurePassword/ClassMethods.html#method-i-has_secure_password
  - 参照（NIST SP 800-63B-4 の 3.1.1.2「Password Verifiers」の、最小の長さのすぐ下の文「Verifiers and CSPs SHOULD permit a maximum password length of at least 64 characters.」）：https://pages.nist.gov/800-63-4/sp800-63b.html#passwordver

## Modelが大きくなったときの分け方（DDDの知見をRailsに当てはめる）
### 前提：DDDで分ける単位は2段階ある
| 段階 | DDDでの名前 | 分けるもの | このプロジェクトでの例 |
| --- | --- | --- | --- |
| 大きく分ける（戦略的設計） | サブドメイン、境界づけられたコンテキスト | 業務の領域 | 会員ドメイン、管理者ドメイン、イベントドメイン |
| 1つのドメインの中で分ける（戦術的設計） | 集約、エンティティ、値オブジェクト | ルールとデータのまとまり | イベント集約の中の、イベント（エンティティ）と申込期間（値オブジェクト） |

- 「ドメインの分け方」は、上の段の話
- 参照（値オブジェクト：ID を持たず、値そのもので意味が決まるもの）：https://martinfowler.com/bliki/ValueObject.html
- 参照（境界づけられたコンテキスト：同じ言葉が、コンテキストごとに違う意味を持つことがある）：https://martinfowler.com/bliki/BoundedContext.html

### まずは集約の中を分ける
- 呼ぶ側（会員側・管理者側）では分けない。同じルールが2か所に書かれ、片方だけ直して食い違うため
  - 例：受付状態は、会員から呼んでも管理者から呼んでも「申込期間と現在の日時で決まる」という、イベントの業務のルール
- ドメインはそのままにして、集約の中を、業務の概念（変わる理由が同じもの）ごとに値オブジェクトや PORO に切り出す
  - 例：申込期間を `Event::EntryPeriod` に切り出し、受付状態のルールを持たせる。呼ぶ側は `event.entry_period` のように、必ずルート（`Event`）を通して使う
  - 切り出す目安：同じ概念のメソッドが集まってきたとき、その概念だけをテストしにくいとき、1つの概念のルールを直すときに、そのコードが Model のあちこちに散らばっていて、探すために関係のないメソッドまで読むようになったとき

### それでも足りないときは、コンテキストを分ける
- 同じ「イベント」でも、言葉とルールが本当に違い、別々の理由で変わるなら、別のコンテキストの別のモデルにすることがある（例：集客では「売る商品」、運営では「進める催し」）。分ける理由は「誰が呼ぶか」ではなく、言葉とルールが違うかどうか
- 普通の規模の Rails アプリでは、あまり分けない。Active Record はモデルとテーブルが1対1で、Rails の規約も「1つの概念に1つのモデル」を前提にしているため、分けるコストに見合わないことが多い
- 大きな Rails アプリでは、1つのアプリのまま中を区切る（モジュラーモノリス）。このときも、業務の領域（集客、運営、決済など）で分ける
  - 参照（Rails Engine：アプリの一部を、独立した小さなアプリのように切り出す機能）：https://guides.rubyonrails.org/engines.html#what-are-engines-questionmark
  - 参照（Packwerk：アプリの中をパッケージに分け、パッケージの間の依存を確認するツール）：https://github.com/Shopify/packwerk
  - 参照（Shopify が、大きな Rails のモノリスを、分割せずに中を区切って保守しやすくした話）：https://shopify.engineering/deconstructing-monolith-designing-software-maximizes-developer-productivity
- このプロジェクトでは、イベントドメインを1つにし、Model が大きくなったら、まず集約の中を分ける

## 進め方のログ
### これまで（2026/10/12）
1. 全体の大枠を決めた：管理者ドメイン／会員ドメイン／イベントドメイン（コアドメイン）
2. 独立した機能から作った：管理者ログイン（汎用サブドメインのため、モデリングは属性と制約だけの浅いもので進めた）
3. 作りながら命名や設計方針を決め、READMEに残した

### これから（2026/10/12 時点）
1. イベントドメイン（コアドメイン）をしっかりモデリングする：状態遷移、集約の範囲、ルール、ユビキタス言語
2. コアが周りのドメインに求めること（例：会員の性別は必須）を確認する
3. モデリングをもとに、イベント作成から順に実装する
4. 実装やフィードバックで分かったことを、モデルに戻して育てる

### 後から考えること
- 物理削除と論理削除：会員の退会やイベントの削除など、消す機能を作るときに、データごとに決める
  - 物理削除（DELETE）：行が消える。`dependent: :destroy` / `:delete_all`、`on_delete: :cascade` はどれも物理削除
  - 論理削除（行を残し、`withdrawn_at` などの列で消した印を付ける）：外部キー制約を付けたままにできる。ただし、すべての検索で消した行を外す必要があり、一意インデックス（例：members の `email_address`）とぶつかる（避けるには、部分インデックス `WHERE withdrawn_at IS NULL`）
  - 申込の取り消しやイベントの中止は、削除ではなく、状態（`status`）の変化として扱えないかも考える
  - 参照（部分インデックス）：https://www.postgresql.org/docs/17/indexes-partial.html
