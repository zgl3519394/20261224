# 任务配置清单（Task Configuration）

导出自 `Device / Plc Logic / Application / Task Configuration`。

## 任务组与 CPU 核绑定

| 任务组（TaskGroup） | 绑定核心（Core） | 默认组 |
| :--- | :---: | :---: |
| `IEC-Tasks` | Core 0 | 是 |
| `fun-task` | Core 1 | 否 |

## 任务明细与 POU 调用顺序

| 任务名称 | 类型 | 周期（Interval） | 优先级（Priority） | 所属任务组（核） | 看门狗（Watchdog） | 调用 POU 顺序 |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **`EtherCAT_Task`** | Cyclic | `t#4ms` | `1` | `IEC-Tasks`（Core 0） | 关闭 | 1. `TransferItf`<br>2. `MotorItf`<br>3. `PRG_MotorITF_Runtime` |
| **`Coordiantor`** | Cyclic | `t#10ms` | `20` | `fun-task`（Core 1） | 关闭（Sensitivity: 1） | 1. `SdoRW`<br>2. `MAIN` |
| **`ExDevice`** | Cyclic | `t#20ms` | `30` | `fun-task`（Core 1） | 关闭（Sensitivity: 1） | 1. `Alarm`<br>2. `FileIO`<br>3. `WSC`<br>4. `HItf` |

> 原始 CODESYS 原生导出配置见同目录 [`TaskConfiguration.export`](./TaskConfiguration.export)。
