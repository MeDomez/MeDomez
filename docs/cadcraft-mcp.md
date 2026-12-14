# CADCraft MCP กับ Claude

[CADCraft](https://github.com/storytold/cadcraft) (โปรแกรม CAD 2D/3D แบบ open source, MIT/Apache-2.0)
มี MCP server ในตัวผ่านคำสั่ง `cadcraft-cli mcp` (stdio) ทำให้ Claude วาด แก้ ตรวจ และ render แบบได้

เวอร์ชันที่ตรึงไว้: **v0.21.0** (checksum ตรวจกับ `SHA256SUMS.txt` ของ release)

## 1. Claude Code (repo นี้) — ตั้งไว้แล้ว

- `.mcp.json` ลงทะเบียน server ชื่อ `cadcraft` ระดับ project
- `scripts/cadcraft-mcp.sh` จะดาวน์โหลด + ตรวจ SHA-256 + ติดตั้ง `cadcraft-cli` ไว้ที่
  `~/.local/share/cadcraft/0.21.0` ให้อัตโนมัติถ้ายังไม่มี (Linux x86_64/aarch64; ~90 MB, ราว 5–10 วินาที)
  แล้วรัน `cadcraft-cli mcp` แบบ headless
- สิทธิ์ไฟล์ถูกจำกัด: อ่านได้เฉพาะ `cad/` เขียนได้เฉพาะ `cad/out/`
  (เปลี่ยนได้ด้วย env `CADCRAFT_READ_ROOT` / `CADCRAFT_WRITE_ROOT`)

ครั้งแรกที่เปิด `claude` ใน repo นี้ Claude Code จะถามให้อนุมัติ server `cadcraft` จาก `.mcp.json` → กด approve
ตรวจสถานะ:

```bash
claude mcp list
```

macOS / Windows ที่ใช้ Claude Code: ติดตั้ง CADCraft ก่อน (ข้อ 2) ให้ `cadcraft-cli` อยู่ใน PATH
แล้วเพิ่มแบบ user scope (ใช้ได้ทุกโฟลเดอร์):

```bash
claude mcp add --scope user cadcraft -- cadcraft-cli mcp --automation-read-root "$HOME/CAD" --automation-write-root "$HOME/CAD/out"
```

## 2. Claude Desktop (Windows / macOS)

ติดตั้ง CADCraft จาก [releases](https://github.com/storytold/cadcraft/releases/tag/v0.21.0)
(ตรวจว่าเจ้าของ repo คือ `storytold` และ checksum ตรงกับ `SHA256SUMS.txt`):

| OS | ไฟล์ | ตำแหน่ง `cadcraft-cli` หลังติดตั้ง |
|---|---|---|
| Windows (per-user, ค่าเริ่มต้น) | `cadcraft-0.21.0-windows-x64.msi` | `%LOCALAPPDATA%\Programs\ArtCraft\CADCraft\cadcraft-cli.exe` |
| Windows (all users) | MSI + `ALLUSERS=1` | `C:\Program Files\ArtCraft\CADCraft\cadcraft-cli.exe` |
| macOS | `cadcraft-0.21.0-macos-universal.dmg` | `/Applications/CADCraft.app/Contents/MacOS/cadcraft-cli` |

สร้างโฟลเดอร์งาน (เช่น `Documents\CAD` และ `Documents\CAD\out`) แล้วแก้ไฟล์ config
(Claude Desktop › Settings › Developer › Edit Config):

- Windows: `%APPDATA%\Claude\claude_desktop_config.json`
- macOS: `~/Library/Application Support/Claude/claude_desktop_config.json`

**Windows** (แทน `<USER>` ด้วยชื่อผู้ใช้):

```json
{
  "mcpServers": {
    "cadcraft": {
      "command": "C:\\Users\\<USER>\\AppData\\Local\\Programs\\ArtCraft\\CADCraft\\cadcraft-cli.exe",
      "args": [
        "mcp",
        "--automation-read-root", "C:\\Users\\<USER>\\Documents\\CAD",
        "--automation-write-root", "C:\\Users\\<USER>\\Documents\\CAD\\out"
      ]
    }
  }
}
```

**macOS**:

```json
{
  "mcpServers": {
    "cadcraft": {
      "command": "/Applications/CADCraft.app/Contents/MacOS/cadcraft-cli",
      "args": [
        "mcp",
        "--automation-read-root", "/Users/<USER>/Documents/CAD",
        "--automation-write-root", "/Users/<USER>/Documents/CAD/out"
      ]
    }
  }
}
```

ปิด Claude Desktop ให้สนิท (Quit จาก tray/menu bar) แล้วเปิดใหม่ — จะเห็นเครื่องมือ `cadcraft`

> ถ้าอยากให้ Claude ควบคุม**หน้าต่าง CADCraft ที่เปิดอยู่** (มี `screenshot`, `ui_click`) แทน headless:
> เปิดแอปด้วย `cadcraft --control 7979` แล้วเพิ่ม `"--connect", "127.0.0.1:7979", "--lazy"` ใน `args`
> (ตัด `--automation-*` ออก เพราะใช้คู่กับ `--connect` ไม่ได้ และโหมดนี้ไม่จำกัดโฟลเดอร์)

## เครื่องมือที่ได้

`command_line`, `script`, `execute`, `list_commands`, `inspect_drawing`, `query_entities`,
`render` (คืนภาพ PNG), `find_text`, `new_drawing`, `open`, `save` (`.dxf`/`.dwg`, หรือ export `.svg`/`.png`/`.pdf`), `cancel`

ตัวอย่าง prompt: *"วาดแปลนห้อง 4×3 ม. มีประตูกว้าง 0.9 ม. ใส่มิติ แล้ว render ให้ดู และบันทึกเป็น cad/out/room.dxf"*
