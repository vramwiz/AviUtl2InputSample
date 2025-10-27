//------------------------------------------------------------------------------
//  AviUtl2InputSample - Delphi で作成した AviUtl2 用入力プラグインサンプル
//------------------------------------------------------------------------------
//  作者  : VRAMWiz
//  言語  : Delphi (RAD Studio / Embarcadero Delphi 10以降)
//  対応  : AviUtl ExEdit2 β17 以降
//  拡張子: .aui2
//
//  概要:
//    このプラグインは、AviUtl2 に JPEG 画像を読み込む最小構成の入力プラグインです。
//    D&D または「ファイル→開く」から JPEG ファイルを選択すると、
//    画像がそのまま1フレームの映像として AviUtl2 に読み込まれます。
//
//  機能:
//    ・JPEG / JPG 画像の入力（1フレーム固定）
//    ・RGBA32bit (BGRA順) 出力
//    ・内部で Vcl.Imaging.Jpeg を使用
//    ・func_config でダイアログ設定サンプルを実装
//
//  注意:
//    ・音声には対応していません。
//    ・画像のサイズに応じて自動で映像サイズが決定されます。
//    ・αチャンネルは常に255で出力されます（不透明）。
//
//  ライセンス:
//    MIT License
//------------------------------------------------------------------------------

library AviUtl2InputSample;

uses
  Winapi.Windows,
  Winapi.MMSystem,
  System.SysUtils,
  Vcl.Graphics,
  Vcl.Imaging.jpeg;

type
  PWAVEFORMATEX = ^WAVEFORMATEX;
  WAVEFORMATEX = record
    wFormatTag: Word;
    nChannels: Word;
    nSamplesPerSec: Cardinal;
    nAvgBytesPerSec: Cardinal;
    nBlockAlign: Word;
    wBitsPerSample: Word;
    cbSize: Word;
  end;

type
  LPCWSTR = PWideChar;
  INPUT_HANDLE = Pointer;
  PBITMAPINFOHEADER = ^BITMAPINFOHEADER;

  TInputInfo = record
    flag: Integer;
    rate, scale: Integer;
    n: Integer;
    format: PBITMAPINFOHEADER;
    format_size: Integer;
    audio_n: Integer;
    audio_format: PWAVEFORMATEX;
    audio_format_size: Integer;
  end;
  PInputInfo = ^TInputInfo;

const
  INPUT_INFO_FLAG_VIDEO = 1;
  INPUT_PLUGIN_FLAG_VIDEO = 1;

type
  TInputPluginTable = record
    flag: Integer;
    name: LPCWSTR;
    filefilter: LPCWSTR;
    information: LPCWSTR;
    func_open: function(fileName: LPCWSTR): INPUT_HANDLE; cdecl;
    func_close: function(ih: INPUT_HANDLE): BOOL; cdecl;
    func_info_get: function(ih: INPUT_HANDLE; info: PInputInfo): BOOL; cdecl;
    func_read_video: function(ih: INPUT_HANDLE; frame: Integer; buf: Pointer): Integer; cdecl;
    func_read_audio: function(ih: INPUT_HANDLE; start, length: Integer; buf: Pointer): Integer; cdecl;
    func_config: function(hwnd: HWND; hinst: HINST): BOOL; cdecl;
    func_set_track: Pointer;
    func_time_to_frame: Pointer;
  end;
  PInputPluginTable = ^TInputPluginTable;

type
  PFileContext = ^TFileContext;
  TFileContext = record
    bitmap: TBitmap;
    info: BITMAPINFOHEADER;
  end;

function func_open(fileName: LPCWSTR): INPUT_HANDLE; cdecl;
var
  jpeg: TJPEGImage;
  bmp: TBitmap;
  ctx: PFileContext;
begin
  Result := nil;
  if not FileExists(fileName) then Exit;

  jpeg := TJPEGImage.Create;
  bmp := TBitmap.Create;
  try
    jpeg.LoadFromFile(fileName);
    bmp.Assign(jpeg);
    bmp.PixelFormat := pf32bit;

    New(ctx);
    ctx^.bitmap := bmp;

    FillChar(ctx^.info, SizeOf(ctx^.info), 0);
    ctx^.info.biSize := SizeOf(BITMAPINFOHEADER);
    ctx^.info.biWidth := bmp.Width;
    ctx^.info.biHeight := bmp.Height;
    ctx^.info.biPlanes := 1;
    ctx^.info.biBitCount := 32;
    ctx^.info.biCompression := BI_RGB;
    ctx^.info.biSizeImage := bmp.Width * bmp.Height * 4;

    Result := ctx;
  finally
    jpeg.Free;
  end;
end;

function func_close(ih: INPUT_HANDLE): BOOL; cdecl;
var
  ctx: PFileContext;
begin
  Result := False;
  if ih = nil then Exit;

  ctx := ih;
  ctx^.bitmap.Free;
  Dispose(ctx);
  Result := True;
end;

function func_info_get(ih: INPUT_HANDLE; info: PInputInfo): BOOL; cdecl;
var
  ctx: PFileContext;
begin
  Result := False;
  if (ih = nil) or (info = nil) then Exit;
  ctx := ih;

  FillChar(info^, SizeOf(TInputInfo), 0);
  info^.flag := INPUT_INFO_FLAG_VIDEO;
  info^.rate := 30;
  info^.scale := 1;
  info^.n := 1; // 静止画1フレーム
  info^.format := @ctx^.info;
  info^.format_size := SizeOf(BITMAPINFOHEADER);
  Result := True;
end;

function func_read_video(ih: INPUT_HANDLE; frame: Integer; buf: Pointer): Integer; cdecl;
var
  ctx: PFileContext;
  src, dst: PByte;
  y, x: Integer;
  lineSize: Integer;
  c: PRGBQuad;
begin
  Result := 0;
  if (ih = nil) or (buf = nil) then Exit;
  ctx := ih;

  lineSize := ctx^.bitmap.Width * 4;
  dst := buf;

  // biHeight は正（下→上コピー）
  for y := ctx^.bitmap.Height - 1 downto 0 do
  begin
    src := ctx^.bitmap.ScanLine[y];
    c := PRGBQuad(src);
    for x := 0 to ctx^.bitmap.Width - 1 do
    begin
      // BGRAのA=255に強制設定
      dst^ := c^.rgbBlue;  Inc(dst);
      dst^ := c^.rgbGreen; Inc(dst);
      dst^ := c^.rgbRed;   Inc(dst);
      dst^ := $FF;         Inc(dst); // αチャンネルを255
      Inc(c);
    end;
  end;

  Result := ctx^.info.biSizeImage;
end;

function func_read_audio(ih: INPUT_HANDLE; start, length: Integer; buf: Pointer): Integer; cdecl;
begin
  Result := 0; // 音声なし
end;

function func_config(hwnd: HWND; hinst: HINST): BOOL; cdecl;
begin
  MessageBox(hwnd, 'JPEG Input Plugin (Delphi)', 'AviUtl2InputSample', MB_OK);
  Result := True;
end;

var
  Plugin: TInputPluginTable = (
    flag: INPUT_PLUGIN_FLAG_VIDEO;
    name: 'AviUtl2 JPEG Input Sample';
    filefilter: 'JPEG File (*.jpg;*.jpeg)'#0'*.jpg;*.jpeg'#0;
    information: 'Delphi JPEG Reader for AviUtl2';
    func_open: func_open;
    func_close: func_close;
    func_info_get: func_info_get;
    func_read_video: func_read_video;
    func_read_audio: func_read_audio;
    func_config: func_config;
    func_set_track: nil;
    func_time_to_frame: nil
  );

function GetInputPluginTable: PInputPluginTable; cdecl;
begin
  Result := @Plugin;
end;

exports
  GetInputPluginTable name 'GetInputPluginTable';

begin
end.

