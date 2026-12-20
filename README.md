# ローカルAI対話キャラクター導入チュートリアル

ローカルPC上で動作する「話しかけると音声で応答するAIキャラクター」を構築する手順です。
クラウドAPIを使わないため、授業・研究での利用時に入力データが外部へ送信されません。

## 構成

| 役割 | ソフトウェア | 既定ポート |
|---|---|---|
| 言語モデル（LLM）実行 | [Ollama](https://ollama.com/) | 11434 |
| 対話UI・キャラクター管理 | [SillyTavern](https://github.com/SillyTavern/SillyTavern) | 8000 |
| 音声合成（TTS） | [GPT-SoVITS](https://github.com/RVC-Boss/GPT-SoVITS) | 9880（API） / 9874（WebUI） |

```
ユーザー ──▶ SillyTavern ──▶ Ollama（文章生成）
                 │
                 └──▶ GPT-SoVITS（音声合成）──▶ 音声再生
```

## 動作環境の目安

- OS: Windows 10/11、macOS、Linux
- メモリ: 16 GB 以上推奨
- GPU: NVIDIA GPU（VRAM 8 GB 以上）推奨。CPU のみでも動作するが応答は遅い
- 前提ソフト: Git、Node.js（LTS 版）、Python 3.10 系（GPT-SoVITS 用）

各ソフトウェアの要件は更新されるため、導入前に公式ドキュメントを確認してください。

## 手順 0: 環境チェック

本リポジトリのスクリプトで、前提ソフトの有無と各サービスのポート応答を確認できます。

```bash
# macOS / Linux
bash scripts/check-env.sh
```

```bat
:: Windows
scripts\check-env.bat
```

## 手順 1: Ollama の導入とモデル取得

1. 公式サイトからインストールする（Linux は `curl -fsSL https://ollama.com/install.sh | sh`）。
2. モデルを取得し、動作を確認する。

```bash
ollama pull qwen2.5:7b      # 日本語に比較的強い汎用モデルの例
ollama run qwen2.5:7b "こんにちは。自己紹介してください。"
```

3. `http://localhost:11434` にアクセスし、`Ollama is running` と表示されれば完了。

> VRAM が少ない場合は 3B 前後の小型モデルを選ぶ。

## 手順 2: SillyTavern の導入

```bash
git clone https://github.com/SillyTavern/SillyTavern -b release
cd SillyTavern
./start.sh          # Windows は Start.bat
```

ブラウザで `http://localhost:8000` を開く。

### Ollama との接続

1. 上部メニューの「API Connections」（プラグ型アイコン）を開く。
2. API に「Text Completion」、API Type に「Ollama」を選ぶ。
3. API URL に `http://127.0.0.1:11434` を入力し「Connect」。
4. 取得済みモデル（例: `qwen2.5:7b`）を選択する。

## 手順 3: キャラクターの作成

`assets/character-card-example.json` は Character Card V2 形式のサンプルです。

1. SillyTavern の「Character Management」→「Import Character」で JSON を読み込む。
2. `description`、`personality`、`first_mes`、`mes_example` を編集して人物像を調整する。

| 項目 | 内容 |
|---|---|
| `description` | 外見・背景・役割 |
| `personality` | 性格の要約 |
| `scenario` | 会話の状況設定 |
| `first_mes` | 最初の発話 |
| `mes_example` | 口調を示す対話例（`<START>` 区切り） |

## 手順 4: GPT-SoVITS による音声合成

1. GPT-SoVITS を公式リポジトリの手順に従って導入する（Windows は統合パッケージが利用可能）。
2. WebUI（`http://localhost:9874`）で参照音声を用意し、必要に応じて学習を行う。
3. API サーバを起動する。

```bash
python api_v2.py -a 127.0.0.1 -p 9880
```

### SillyTavern との接続

1. 「Extensions」→「TTS」を開き、Enabled にチェックを入れる。
2. TTS Provider で GPT-SoVITS 系の項目を選択し、Provider Endpoint に `http://127.0.0.1:9880` を入力する。
3. キャラクターごとに参照音声（ボイス）を割り当てる。

> 他人の声を無断で学習・使用しないこと。参照音声は本人の同意を得たもの、または利用許諾のある素材に限る。

## 手順 5: 動作確認

1. `scripts/check-env.*` で 3 つのポートがすべて応答することを確認する。
2. SillyTavern でキャラクターを選び、メッセージを送信する。
3. 応答文が表示され、音声が再生されれば完了。

## トラブルシューティング

| 症状 | 確認事項 |
|---|---|
| SillyTavern が Ollama に接続できない | `ollama serve` が起動しているか、URL が `127.0.0.1:11434` か |
| 応答が極端に遅い | モデルサイズを下げる、GPU が使われているか `ollama ps` で確認 |
| 音声が再生されない | `api_v2.py` が起動しているか、TTS 拡張の Endpoint とポートが一致しているか |
| 日本語が不自然 | 日本語対応の強いモデルに変更、`mes_example` に日本語の対話例を追加 |

## 教育利用での留意点

- 生成内容には誤りが含まれ得るため、学習者に事実確認を促す。
- 各ソフトウェアおよびモデルのライセンスを確認したうえで利用する。
- 音声合成は肖像権・パブリシティ権・著作権に配慮して扱う。

## ファイル構成

```
.
├── README.md
├── assets/
│   └── character-card-example.json   # キャラクターカード（V2）サンプル
└── scripts/
    ├── check-env.sh                  # 環境チェック（macOS / Linux）
    └── check-env.bat                 # 環境チェック（Windows）
```
