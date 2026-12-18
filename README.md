# 42-git-guard

42の課題リポジトリへ Norminette / Linter / 型エラーのあるコードを誤って提出してしまう事故を防ぐための、高速な Git Hook セットアップです。

「コーディング中はエディタのフォーマット警告を一切出さずに書き切り、コミット時に自動整形、プッシュ時に厳格チェックでブロックする」ワークフローに向けて設計しています。

## 特徴

- **高速な Rust 製ツールチェーン:** フックランナーに [`prek`](https://github.com/j178/prek)、Python の整形・検査に [`ruff`](https://github.com/astral-sh/ruff) と [`ty`](https://github.com/astral-sh/ty) を採用し、待ち時間を最小限に抑えています。
- **特定ディレクトリ配下のみ有効:** Git の `includeIf` により、指定したフォルダ（デフォルト `~/42/`）配下のリポジトリにだけ自動適用されます。個人開発の C プロジェクト等には干渉しません。
- **課題リポジトリを汚さない:** 設定ファイルやフック本体はすべて本リポジトリ側に外出しするため、Vogsphere の提出物に余計な設定ファイルが混ざりません。
- **言語の自動判別:** 対象ファイルがある言語のフックだけ発火します（C 課題だけで使う場合、Python 系ツールが入っていなくても動作します）。

## 動作フロー

| タイミング | 言語 | ツール | 内容 |
|---|---|---|---|
| `git commit` | C (`.c`, `.h`) | `c_formatter_42` | ステージ済みファイルの自動整形 |
| `git commit` | Python (`.py`) | `ruff format` | ステージ済みファイルの自動整形（PEP 8 / 79文字） |
| `git push` | C (`.c`, `.h`) | `norminette` | プッシュ対象ファイルの Norm 違反チェック |
| `git push` | Python (`.py`) | `ruff check` | `flake8` 準拠（`E,W,F`, 79文字）＋型注釈の必須チェック（`ANN`） |
| `git push` | Python (`.py`) | `ty check` | `--error-on-warning` による厳格な型チェック |

> **Note (`mypy --strict` との互換性について):**
> `ty` は高速な一方、現時点では `mypy --strict` と完全に同一の単一プリセットを持ちません。本設定では `ty check --error-on-warning` に加え、`ruff` の `ANN` ルールで「引数・戻り値の型注釈漏れ（`disallow_untyped_defs` 相当）」を補完しています。ただし、ジェネリクスの型引数省略（`list` vs `list[int]` 等）など細かな挙動が `mypy --strict` と異なる場合があるため、最終提出前に必要に応じて `mypy --strict` でも確認してください。

## 前提ツール

共通（必須）:
- `git`
- `prek`

使用する言語に応じて、パスが通る状態にしておいてください。

- **C 課題向け:** `c_formatter_42`, `norminette`
- **Python 課題向け:** `ruff`, `ty`

```bash
# 例: uv を使って一括インストール
uv tool install prek
uv tool install ruff
uv tool install ty
uv tool install norminette
uv tool install c-formatter-42
```

## インストール

1. リポジトリを任意の場所に clone します。

```bash
git clone https://github.com/k-symmons/42-git-guard.git ~/.42-git-guard
cd ~/.42-git-guard
```

2. インストーラを実行します（引数に対象ディレクトリを指定可能。省略時は `~/42`）。

```bash
# ~/42/ 配下のリポジトリに適用する場合
./install.sh

# 別のディレクトリを指定する場合
./install.sh ~/projects/42tokyo
```

3. 対象ディレクトリ配下の課題リポジトリへ移動し、フックが認識されているか確認します。

```bash
git config --show-origin core.hooksPath
# -> ~/.42-git-guard/hooks が表示されれば完了
```

## 使い方

通常どおり `git commit` と `git push` を実行するだけです。

1. **コミット時（自動整形）**
   ```bash
   git add .
   git commit -m "implement feature"
   ```
   フォーマッターによる書き換えが発生すると、差分確認のため一度コミットが止まります。内容を確認して再度コミットしてください。
   ```bash
   git diff
   git add -u && git commit -m "implement feature"
   ```

2. **プッシュ時（厳格チェック）**
   ```bash
   git push
   ```
   `norminette` / `ruff check` / `ty check` のいずれかに違反があると push が自動中断されます。エラーを修正・コミットしてから再度 `git push` してください。

> **Tips:** 作業途中のバックアップ等で一時的にチェックを飛ばしたい場合は `git push --no-verify` が使えます（提出前には使用しないでください）。

## カスタマイズ

ルールや使用ツールを変更したい場合は `~/.42-git-guard/config.yaml` を直接編集してください。編集内容は対象ディレクトリ配下の全リポジトリへ即時反映されます。

## アンインストール

1. `~/.gitconfig` から `[includeIf "gitdir:..."]` のセクションを削除します。
2. 生成された設定ファイルとリポジトリを削除します。

```bash
rm -f ~/.gitconfig-42
rm -rf ~/.42-git-guard
```
