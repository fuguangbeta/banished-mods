# 可执行文件补丁工具 · EXE Patch Tool

> 只改 `Application-steam-x64.exe`，与任何 .pkm 模组互不影响。**每一项都可以单独安装、单独还原。**

## 这是什么

游戏里有几个数值上限写在可执行文件里，模组改不到。这个工具把它们做成**一个个独立的开关**，你装哪个、还原哪个都由自己决定。

| 补丁 ID | 作用 | 需要的模组 |
|---|---|---|
| `limit8digit` | 资源上限 999999 → 99999999 | `limit8digit.pkm` |
| `trade99999` | 贸易站每种物资 9999 → 99999 | `limit8digit.pkm` |

两项互不依赖：只想要贸易站，就只装 `trade99999`。

## 怎么用

双击 **`打补丁_Patch.bat`** → 输入游戏目录（含 `Application-steam-x64.exe` 的那一层）→ 按菜单选：

```
1  apply ALL patches      全部安装
2  apply ONE patch        任选一项安装
3  restore ONE patch      任选一项还原
4  restore ALL patches    全部还原
5  refresh status         刷新状态
0  exit                   退出
```

`查看状态_Status.bat` 只看不改；`全部还原_RestoreAll.bat` 一键回到原版（会先让你确认）。

## 安全设计

- **先校验再写盘**：每一项都核对原始 4 字节，对不上就判定「不是 1.0.7 版本」，**一个字节都不改**。
- **全部检查通过才动手**：任何一项校验失败，整次操作中止。
- **自动备份**：每次真正写入前，在游戏目录生成 `Application-steam-x64.exe.backup-年月日-时分秒`，绝不覆盖旧备份。
- **原子写入**：先写临时文件再替换，中途断电不会留下半个文件。
- **游戏在运行就拒绝**：检测到 Banished 进程直接退出，避免文件被占用。
- **可反复执行**：已装过的会跳过，不会重复打补丁。
- **日志**：同目录 `patch-log.txt` 记录每次操作。

## 常见问题

**装完没效果？**
两个补丁都需要配套的 `limit8digit.pkm`，而且要重启游戏。

**想退回原版？**
`全部还原_RestoreAll.bat`，或者手动把任意一个 `.backup-*` 文件改名成 `Application-steam-x64.exe` 覆盖回去。

**换了别的游戏版本？**
工具会拒绝执行（字节对不上）。这些偏移只适用于 **1.0.7 build 170910**。

---

## English

A standalone patcher for the handful of numeric caps that live inside `Application-steam-x64.exe`. Each patch is an independent switch: install only what you need, undo only what you want.

Double-click `打补丁_Patch.bat`, enter the game folder, and pick from the menu.

Safety: every patch verifies its original 4 bytes before anything is written (wrong build ⇒ abort with no changes), a timestamped backup is created before each write, writes are atomic, the tool refuses to run while the game is open, already-applied patches are skipped, and everything is logged to `patch-log.txt`.

Offsets apply to **Banished 1.0.7 build 170910** only.