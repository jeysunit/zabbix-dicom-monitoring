# Template App DICOM（日本語）

## 概要

本テンプレートは **DICOM モダリティ（PACS / DICOM サーバー）向けの監視テンプレート**です。  
Zabbix Agent 2（Linux / Windows）で実行されるスクリプトを用いて **C-ECHO の応答時間・接続状態・TCP ポート監視** を行います。

DICOM ネットワークの基本的な死活監視から、  
C-ECHO の応答遅延・アソシエーションエラーの検知までを簡単に導入できます。

Zabbix のバージョン **7.2** で動作確認済みです。7.0でも動作すると思われます。

---

## 機能

本テンプレートで提供する監視項目は以下の通りです。

### ◾ DICOM C-ECHO 監視
* C-ECHO 応答時間（秒）
* C-ECHO 成否（成功/失敗）
* C-ECHO RAW 値（エラーコード含む）

### ◾ TCP ポート監視
* DICOM ポート（通常 104）
* HTTP ポート（Orthanc などの Web Console 向け）

### ◾ エラー検知
* 応答タイムアウト
* Association エラー
* echoscu 実行エラー
* 異常時のトリガー発報

### ◾ ダッシュボード
* C-ECHO 応答時間グラフ
* ポート状態アイテム表示
* C-ECHO 成否表示

---

## 要件

### パッケージ要件

本テンプレートの機能は **DCMTKに含まれる `echoscu` コマンドに依存**しています。

| OS | 必要なパッケージ |
| :--- | :--- |
| **Linux** | **Zabbix Agent 2**、**DCMTK** (`echoscu` コマンド) |
| **Windows** | **Zabbix Agent 2**、**DCMTK** (`echoscu.exe` コマンド)、PowerShell |

### Linux (推奨)

* **Zabbix Agent 2** が動作していること。
* **DCMTK** がインストールされていること。
    * `dnf install dcmtk`

### Windows

* **Zabbix Agent 2** が動作していること。
* **PowerShell** で `dicom_pacs_perf.ps1` を実行可能な環境であること。
* **DCMTK** (`echoscu.exe`) がインストールされていること。

#### DCMTK のインストール方法（Windows）

**(A) 公式 Windows バイナリ ZIP（推奨）**
https://dicom.offis.de/dcmtk.php.en

→ ZIP を展開し、**`C:\dcmtk\bin\echoscu.exe`** のように配置してください。`dicom_pacs_perf.ps1` の設定に従ってパスが通っているか、スクリプト内でパスが指定されているか確認してください。

**(B) chocolatey（管理者 PowerShell）**

* `choco install dcmtk`

---

## インストール方法

### 1. Zabbix Agent 側のセットアップ

#### Linux

以下のファイルを所定のパスに配置します。**`dicom_pacs_perf.sh` は `dicom_pacs_perf.py` のラッパースクリプトであり、両方が必須です。**

* `/etc/zabbix/zabbix_agent2.d/userparameters.conf`
* `/opt/zabbix/scripts/dicom_pacs_perf.py`
* `/opt/zabbix/scripts/dicom_pacs_perf.sh`

配置後、権限を設定し、**Zabbix Agent 2を再起動**してください。

* `chmod +x /opt/zabbix/scripts/dicom_pacs_perf.py`
* `chmod +x /opt/zabbix/scripts/dicom_pacs_perf.sh`
* `systemctl restart zabbix-agent2`

#### Windows

以下のファイルを所定のパスに配置し、**Zabbix Agent 2を再起動**してください。

* `C:\Program Files\Zabbix Agent 2\zabbix_agent2.d\userparameters.conf`
* `C:\Program Files\Zabbix Agent 2\scripts\dicom_pacs_perf.ps1`

### 2. テンプレートのインポート

Zabbix フロントエンドより

**設定 → テンプレート → インポート**

を選択し、次のファイルを指定します：
`templates/zabbix-template-dicom.yaml`

### 3. ホストへのテンプレート適用

監視したい DICOM サーバー（Orthanc、PACS 等）のホストに **Template App DICOM** をリンクし、必要なマクロを設定します。

---

## マクロ設定 (必須)

テンプレート内で利用するカスタムマクロは以下の通りです。

| マクロ | 説明 | 例 |
| :--- | :--- | :--- |
| `{$PACS.IP}` | DICOM サーバー IP アドレス | `192.168.1.10` |
| `{$PACS.DICOMPORT}` | DICOM ポート番号 | `104` / `4242` |
| `{$PACS.HTTPPORT}` | Web UI ポート | `8042` |
| `{$PACS.MYAETITLE}` | 呼び出し側（Agent側）の AE Title | `ZABBIX_ECHO` |
| `{$PACS.AEC}` | 接続先（相手側）の AE Title | `ORTHANC` |
| `{$PACS.TIMEOUT}` | C-ECHO タイムアウト秒数 | `5` |

**注意:** すべてのデフォルト値は **CHANGE_ME** となっています。**必ずホストごとに適切な値を設定してください** 
特に `{$PACS.MYAETITLE}` と `{$PACS.AEC}` は、接続先の DICOM 設定と一致している必要があります。

---

## トリガー

本テンプレートに含まれる主要なトリガーは以下の通りです。

| トリガー名 | 内容 | 重要度 |
| :--- | :--- | :--- |
| **C-ECHO is unavailable (AEC ...)** | C-ECHO の応答が失敗 | High |
| **DICOM service is unavailable on port X** | DICOM ポートへの接続不可 | High |
| **HTTP service is unavailable on port X** | HTTP ポートへの接続不可 | Average |

---

## ダッシュボード

ホスト画面の「ダッシュボード」タブで、以下の情報を含む小型ダッシュボードを確認できます。

* C-ECHO 応答時間グラフ
* DICOM TCP ポート状態
* HTTP ポート状態
* C-ECHO 成否

---

## エラーコード（Linux / Windows 共通）

スクリプト実行時の戻り値（エラーコード）は以下の数値として返されます。これらの負の値が返された場合にトリガーが発報します。

| 値 | 意味 |
| :--- | :--- |
| `> 0` | C-ECHO 応答時間（秒） |
| `-1` | タイムアウト（No response from peer） |
| `-2` | Association エラー（AE Title の不一致 / 接続拒否など） |
| `-3` | その他の `echoscu` 実行エラー（異常終了・通信失敗） |
| `-9` | 引数不足または無効（スクリプトへの入力誤り） |

---

## ファイル構成

```
zabbix-dicom-monitoring/
├── agent/
│   ├── linux/
│   │   ├── userparameters.conf
│   │   └── scripts/
│   │   │   ├── dicom_pacs_perf.py
│   │   │   └── dicom_pacs_perf.sh  <-- pythonスクリプトのラッパー
│   └── windows/
│   │   ├── userparameters.conf
│   │   └── scripts/
│   │       └── dicom_pacs_perf.ps1
├── templates/
│   └── zabbix-template-dicom.yaml
├── README.md
└── LICENSE（任意）
```

## 動作確認済みバージョン

* Zabbix Server **7.2**
* Zabbix Agent **2**（Linux / Windows）
* Orthanc (PACS)
