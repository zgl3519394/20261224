# 20261224

CODESYS 磁悬浮防碰撞 7 段 S 曲线测试工程。

## 环境
- IDE: CODESYS V3.5 SP20 Patch 5 (3.5.20.50)

## 目录说明
- `测试防碰撞7段S(用最新运动库.project`：CODESYS 完整工程文件
- `测试防碰撞7段S(用最新运动库.Device.Application.xml`：应用符号配置 XML
- `src/`：从工程导出的可读 Structured Text (`.st`) 源码（POU / Method / Action / GVL / DUT，共 619 个对象）
- [`src/TaskConfiguration.md`](./src/TaskConfiguration.md)：任务配置清单（含周期、优先级、核绑定及 POU 调用顺序）
- [`src/TaskConfiguration.export`](./src/TaskConfiguration.export)：CODESYS 原生任务配置导出文件

## 任务配置概览

| 任务名称 | 周期 | 优先级 | 任务组（Core） | POU 调用顺序 |
| :--- | :---: | :---: | :---: | :--- |
| `EtherCAT_Task` | `4 ms` | `1` | `IEC-Tasks` (Core 0) | `TransferItf` → `MotorItf` → `PRG_MotorITF_Runtime` |
| `Coordiantor` | `10 ms` | `20` | `fun-task` (Core 1) | `SdoRW` → `MAIN` |
| `ExDevice` | `20 ms` | `30` | `fun-task` (Core 1) | `Alarm` → `FileIO` → `WSC` → `HItf` |
