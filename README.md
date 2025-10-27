# AviUtl2InputSample

**AviUtl2InputSample** は、Delphi で作成された **AviUtl2 用入力プラグイン（.aui2）** の最小サンプルです。  
JPEG 画像を 1 フレームの映像として読み込み、AviUtl2 上に表示することができます。  
AviUtl2 β17 SDK の `input2.h` を参考に、Delphi 環境で完全に再現した実装です。

---

## 🔧 機能概要

| 機能 | 説明 |
|------|------|
| 対応形式 | `.jpg`, `.jpeg` |
| 出力形式 | RGBA 32bit (BGRA順) |
| フレーム数 | 固定1フレーム |
| フレームレート | 30fps（固定） |
| 音声 | 非対応 |
| 設定ダイアログ | RGB色設定の簡易サンプルを実装 |
| 言語 | Delphi (RAD Studio / Embarcadero Delphi 10以降推奨) |

---

## 📂 プロジェクト構成

```
AviUtl2InputSample/
├─ AviUtl2InputSample.dpr      # メインソース（本体DLL）
├─ AviUtl2InputSample.dproj    # Delphi プロジェクトファイル
└─ README.md                   # このファイル
```

ビルド後に出力される `AviUtl2InputSample.dll` を  
AviUtl2 の Plugins フォルダにコピーし、拡張子を `.aui2` に変更してください。

例：
```
AviUtl2InputSample.dll → AviUtl2InputSample.aui2
```

---

## 🖼️ 動作例

JPEG ファイルをAviUtl2にドラッグ＆ドロップすると、AviUtl2 の編集タイムライン上に  
静止画として表示されます。画像サイズに合わせたオブジェクトが自動生成されます。

AviUtl2のメニューの設定から入力プラグインの設定、このプラグインをダブルクリックすると
Delphiのメソッドが呼ばれメッセージが表示されます

---

## 💡 コード概要

主要な関数と役割：

| 関数 | 説明 |
|------|------|
| `func_open` | ファイルを開き、ハンドルを返す |
| `func_info_get` | 映像情報（サイズ・ビット深度など）を設定 |
| `func_read_video` | AviUtl に RGBA 画像データを転送 |
| `func_read_audio` | 今回は未使用（常に0を返す） |
| `func_config` | 設定ダイアログのサンプルを表示 |
| `GetInputPluginTable` | プラグイン情報を AviUtl に登録 |

---

## ⚙️ ビルド手順

1. Delphi でプロジェクトを開く  
2. 出力フォルダを AviUtl2 のプラグインフォルダに指定  
3. ビルド後、自動で `.dll → .aui2` にリネームまたはコピー  
4. AviUtl2 を起動すると、プラグイン情報に  
   **「AviUtl2 RGBA JPEG Input Plugin」** が表示されます

---

## 🧩 AviUtl2 SDK との対応

このサンプルは AviUtl2 β17 SDK に含まれる `input2.h` を Delphi へ移植したものです。  
C++ 版と同等の動作を Delphi 環境で実現しています。

---

## 🔍 今後の拡張予定

- [ ] PNG / BMP 対応  
- [ ] PSD 読み込み（レイヤー合成対応）  
- [ ] 透過チャンネル（α値）サポート  
- [ ] メモリキャッシュ最適化  
- [ ] 複数フレームの画像シーケンス入力

---

## 🧑‍💻 開発者情報

**Author:** [VRAMWiz](https://github.com/vramwiz)  
**Language:** Delphi  
**Platform:** Windows 10 / 11  
**License:** MIT License

---

## 📜 ライセンス

このプロジェクトは [MIT License](LICENSE) のもとで公開されています。  
商用・非商用を問わず自由に利用・改変・再配布可能です。  
著作権表記とライセンス条文の保持をお願いします。

---

> 🧠 Delphi製 AviUtl2 プラグイン開発の最初の成功例として、  
> AviUtl2 SDK の解析や独自プラグイン開発の出発点に活用できます。
