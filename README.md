# AntForestTrollFools-Ported

Sesame-GR 功能移植到 AntForestTrollFools 的 iOS dylib 项目。

## 构建

在 Mac 上：

```bash
cd AntForestTrollFools-Ported
make
```

产物：`build/AntForestPort-v4.0.0-port.dylib`（arm64 + arm64e 通用 dylib）。

## 使用

1. TrollStore 安装 TrollFools
2. TrollFools 注入 `build/AntForestPort-v4.0.0-port.dylib` 到支付宝
3. 完全杀掉并重开支付宝，进入蚂蚁森林

## 已移植模块（第一批）

| 模块 | 类 | RPC 接口数 | 状态 |
|---|---|---|---|
| 新村集市 | AntForestStallModule | 4 (task.list/finish/award/manure) | ✅ 代码完成 |
| 庄园果园 | AntForestOrchardModule | 10 (orchardIndex/sign/feedAnimal/kitchen/snack/manure/sync/drawLottery/supportAgri) | ✅ 代码完成 |
| 芝麻/会员 | AntForestSesameModule | 7 (alchemy/claimAward/treasureBox/goldenBeanSign/youthPrivilege) | ✅ 代码完成 |

## 模块注册表（AntForestModuleRegistry）

已注册 14 个模块（新村集市/庄园果园/芝麻/金豆/图书阅读/运动/游戏中心/海洋/保护地/绿色金融/DODO/锦鲤小镇/青春特权/蚂蚁保障/包裹游历），每个模块有独立 ID、显示名、冷却时间。

## 项目结构

```
AntForestTrollFools-Ported/
├── Makefile                          # 构建脚本（已更新含新模块）
├── PortEntry.m                       # Hook 入口（原版）
├── antforest/
│   ├── AntForestManager.h/.m         # 核心单例（原版）
│   ├── StepSimulator.h/.m           # 步数模拟（原版）
│   ├── Headers/                      # 支付宝 dump 头文件（原版）
│   ├── DebugTool/                   # 调试工具（原版）
│   └── Modules/                     # 新增模块
│       ├── AntForestModule.h/.m      # 模块基类
│       ├── AntForestModuleRegistry.h/.m  # 模块注册表
│       ├── AntForestStallModule.h/.m    # 新村集市
│       ├── AntForestOrchardModule.h/.m  # 庄园果园
│       └── AntForestSesameModule.h/.m   # 芝麻/会员
```

## 待完成（后续批次）

- [ ] 运动任务模块（AntSportsModule）
- [ ] 海洋任务扩展（AntOceanModule）
- [ ] 游戏中心模块（AntGameModule）
- [ ] 保护地扩展（AntProtectModule）
- [ ] 绿色金融模块（AntGreenFinanceModule）
- [ ] DODO 模块（AntDodoModule）
- [ ] 锦鲤小镇模块（AntOmegakoiModule）
- [ ] 设置面板 UI（PortEntry.m 中新增开关）
- [ ] 页面 URL 识别（PortEntry.m 中新增 isStallURL/isOrchardURL 等）
- [ ] Bridge 注册集成（PortEntry.m 中 registerBridge 调用）

## 移植来源

- Sesame-GR: https://github.com/Dragon813/Sesame-GR (GPLv3)
- AntForestTrollFools: https://github.com/walt-chenp/AntForestTrollFools (MIT)

移植的模块代码遵循 Sesame-GR 的 GPLv3 协议。
