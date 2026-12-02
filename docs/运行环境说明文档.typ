#set page(
  paper: "a4",
  margin: (x: 2.4cm, top: 2.6cm, bottom: 2.5cm),
  numbering: "1",
)
#set text(
  font: ("Source Han Serif"),
  size: 12pt,
  fill: luma(25),
  lang: "zh",
  region: "cn",
)
#set par(
  justify: true,
  leading: 0.9em,
  spacing: 1.05em,
  first-line-indent: (amount: 2em, all: true),
)
#show title: it => block(
  width: 100%,
  above: 0.8em,
  below: 2.0em,
  {
    set par(justify: false, first-line-indent: 0em)
    align(
      center,
      text(size: 22pt, weight: "bold", tracking: 0.03em, font: ("Source Han Serif"), it.body),
    )
  },
)
#set heading(numbering: "1.1")
#show heading: set par(justify: false, first-line-indent: 0em)
#show heading: set text(
  font: ("Source Han Serif"),
  weight: "bold",
)
#show heading.where(level: 1): set align(center)
#show heading.where(level: 1): set text(size: 18pt)
#show heading.where(level: 1): set block(width: 100%, above: 2.0em, below: 1.2em, sticky: true)
#show heading.where(level: 2): set align(center)
#show heading.where(level: 2): set text(size: 14.5pt)
#show heading.where(level: 2): set block(width: 100%, above: 1.5em, below: 0.9em, sticky: true)
#show heading.where(level: 3): set text(size: 12.5pt)
#show heading.where(level: 3): set block(width: 100%, above: 1.2em, below: 0.7em, sticky: true)

#show raw: set text(
  font: ("DejaVu Sans Mono", "Source Han Sans"),
  size: 0.92em,
)
#show raw.where(block: false): box.with(
  fill: luma(245),
  inset: (x: 3.5pt, y: 0pt),
  outset: (y: 2.5pt),
  radius: 2.5pt,
)
#show raw.where(block: true): it => {
  set par(first-line-indent: 0em, leading: 0.72em)
  show text.where(style: "italic"): set text(style: "normal")
  block(
    width: 100%,
    fill: luma(248),
    inset: (x: 1em, y: 0.8em),
    radius: 4pt,
    stroke: 0.5pt + luma(220),
    breakable: true,
    it,
  )
}
#show list: set par(first-line-indent: 0em)
#show enum: set par(first-line-indent: 0em)
#show figure: set par(first-line-indent: 0em)
#show table: set par(first-line-indent: 0em)
#show figure.where(kind: table): set figure.caption(position: top)
#show figure.where(kind: table): set block(breakable: true)
#set list(indent: 2em, body-indent: 0.6em, spacing: 0.95em, marker: "•")
#set enum(indent: 2em, body-indent: 0.6em, spacing: 0.95em)
#show link: set text(fill: rgb("1d4ed8"))

#title[运行环境说明文档]

= 环境要求与版本信息

本文档说明项目的软硬件环境、软件与工具链版本以及完整的编译部署步骤，用于在 `synth_intel -family cycloneiv` 综合流程下复现原版 Yosys（v0.69 Release）与优化后 Yosys 的 LUT4 数量、运行时间和 Peak Memory 对比结果。

== 硬件与操作系统环境

项目支持在常规 `x86_64` Linux 系统上编译并复现。其中，LUT4 映射数量与逻辑等价性验证结果只取决于软件版本，不受硬件型号影响；如需启用核心隔离与锁频的高精度计时模式（`env_control = true`），系统内核需支持 `cgroup v2` 与 `cpufreq` 接口。标准实验平台配置与最低运行要求如@tab-hw 所示。

#[
  #show table: set text(size: 10pt)
  #figure(
    caption: [实验平台配置与通用复现要求],
    table(
      columns: (1.1fr, 2.0fr, 1.9fr),
      stroke: none,
      align: center + horizon,
      inset: (x: 4pt, y: 5pt),
      table.hline(stroke: 1pt),
      table.header([*类别*], [*标准实验平台*], [*通用复现要求*]),
      table.hline(stroke: 0.75pt),
      [操作系统], [Fedora Linux 44 (Workstation Edition)], [主流 Linux 发行版（Ubuntu、Fedora、Debian 等）],
      [Linux 内核], [Linux 7.2.5-200.fc44.x86_64], [Linux 5.15 及以上（控制环境需 cgroup v2）],
      [CPU], [AMD Ryzen 9 9955HX (16 核 32 线程)], [`x86_64` 处理器，建议 4 核及以上],
      [内存], [32 GB DDR5 5600 MT/s], [最低 8 GB，建议 16 GB 及以上],
      [磁盘空间], [NVMe SSD，预留 20 GB], [可用空间 15 GB 及以上],
      table.hline(stroke: 1pt),
    ),
  ) <tab-hw>
]

== 软件与工具链版本

编译原版与优化后 Yosys、运行评测脚本以及执行逻辑等价性验证所需的软件与依赖库版本如@tab-toolchain 所示。对比实验时，原版与优化后 Yosys 需使用相同的编译器与 `Release` 构建配置。

#[
  #show table: set text(size: 10pt)
  #figure(
    caption: [软件与工具链版本清单],
    table(
      columns: (1.2fr, 0.95fr, 1.55fr, 1.7fr),
      stroke: none,
      align: center + horizon,
      inset: (x: 4pt, y: 5pt),
      table.hline(stroke: 1pt),
      table.header([*软件名称*], [*最低版本*], [*标准实测版本*], [*用途*]),
      table.hline(stroke: 0.75pt),
      [Clang / Clang++], [16.0+], [22.1.8 (Fedora 22.1.8-4.fc44)], [编译 Yosys 与 ABC],
      [GCC / G++], [12.0+], [16.2.1 20260819 (Red Hat)], [备选编译器及标准库支持],
      [CMake], [3.20+], [4.3.0], [生成构建配置],
      [Ninja], [1.10+], [1.13.2], [并行构建工具],
      [Python], [3.11+], [3.14.7], [运行编译、评测与分析脚本],
      [GNU Bison], [3.6+], [3.8.2], [生成语法分析器],
      [Flex], [2.6+], [2.6.4], [生成词法分析器],
      [Git], [2.30+], [2.55.0], [拉取仓库与递归子模块],
      [Readline 开发库], [8.0+], [readline-devel 8.3], [命令行交互支持],
      [Tcl 开发库], [8.6+], [tcl-devel 9.0.2], [Tcl 脚本支持],
      [Zlib 开发库], [1.2.11+], [zlib-ng-compat-devel 2.3.3], [压缩读写支持],
      [libffi 开发库], [3.3+], [libffi-devel 3.5.2], [外部函数调用支持],
      [EQY / SBY], [最新版], [YosysHQ OSS CAD Suite], [可选，运行逻辑等价性验证],
      table.hline(stroke: 1pt),
    ),
  ) <tab-toolchain>
]

== 工程目录与源码版本

仓库根目录下包含原版与优化后两份 Yosys 子模块、测试用例集、实验脚本与形式化验证脚本。各目录功能及锁定的 Git 提交版本如@tab-dirs 与@tab-commits 所示。

#[
  #show table: set text(size: 10pt)
  #figure(
    caption: [工程主要目录说明],
    table(
      columns: (1.4fr, 3.2fr),
      stroke: none,
      align: (left + horizon, left + horizon),
      inset: (x: 6pt, y: 5pt),
      table.hline(stroke: 1pt),
      table.header(
        table.cell(align: center)[*路径*],
        table.cell(align: center)[*说明*],
      ),
      table.hline(stroke: 0.75pt),
      [`yosys-original/`], [原版 Yosys（v0.69 Release）源码子模块],
      [`yosys-optimized/`], [优化后 Yosys 源码子模块],
      [`testcase/`], [全部测试用例，含 `official_case`、`avr_case`、`axi_case`、`opencores_case`],
      [`scripts/`], [编译（`build_yosys.py`）、评测（`run_benchmark.py`）与统计（`analyze_benchmark.py`）脚本],
      [`explog/`], [实验记录与归档命令行工具],
      [`formal/`], [基于 EQY 与 SBY 的逻辑等价性验证脚本及单元模型],
      [`experiments.toml`], [评测轮次、计时方式与硬件环境控制配置文件],
      [`explog.toml`], [`explog` 实验流程配置文件],
      table.hline(stroke: 1pt),
    ),
  ) <tab-dirs>
]

#[
  #show table: set text(size: 9.5pt)
  #figure(
    caption: [仓库及核心子模块锁定版本],
    table(
      columns: (1.5fr, 1.3fr, 1.3fr, 1.7fr),
      stroke: none,
      align: center + horizon,
      inset: (x: 4pt, y: 4.5pt),
      table.hline(stroke: 1pt),
      table.header([*模块路径*], [*分支或标签*], [*Commit SHA-1*], [*说明*]),
      table.hline(stroke: 0.75pt),
      [工程主仓库], [`master`], [`4ec1440459`], [评测环境与测试用例],
      [`yosys-original`], [`v0.69`], [`9f75ca1f98`], [原版 Yosys 基准],
      [`yosys-optimized`], [`yosys-remastered`], [`bef6fec2eb`], [优化后 Yosys],
      [`*/abc`], [`v0.69`], [`a51bf4a7bb`], [ABC / ABC9 映射后端],
      [`*/frontends/slang/lib`], [`2026-09-08`], [`b4fd362f4c`], [SystemVerilog 前端接口],
      [`*/libs/slang`], [`v10.0-448-ge222`], [`e222e7dc02`], [Slang 解析库],
      table.hline(stroke: 1pt),
    ),
  ) <tab-commits>
]

= 部署与编译步骤

== 安装系统依赖

在 Fedora / RHEL 系统上执行：

```bash
sudo dnf install -y git clang gcc gcc-c++ cmake ninja-build bison flex \
    python3 python3-pip readline-devel tcl-devel zlib-ng-compat-devel libffi-devel
```

在 Ubuntu / Debian 系统上执行：

```bash
sudo apt-get update
sudo apt-get install -y git clang build-essential cmake ninja-build bison flex \
    python3 python3-pip python3-venv libreadline-dev tcl-dev zlib1g-dev libffi-dev pkg-config
```

== 初始化子模块并编译 Yosys

进入仓库根目录，拉取全部递归子模块（含 `abc`），配置 CMake 构建目录并编译原版与优化后 Yosys，最后安装 `explog` 工具：

```bash
git submodule update --init --recursive

cmake -S yosys-original -B yosys-original/build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++
cmake -S yosys-optimized -B yosys-optimized/build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++

python3 scripts/build_yosys.py --target both
python3 -m pip install -e ./explog
```

若系统开启了全局 Python 包安装保护，可先创建虚拟环境（`python3 -m venv .venv && source .venv/bin/activate`）后再执行 `python3 -m pip install -e ./explog`。编译完成后，可运行以下命令确认可执行文件正常生成：

```bash
./yosys-original/build/yosys -V
./yosys-optimized/build/yosys -V
```

= 实验复现步骤

== 方式一：快速复现（无需管理员权限）

在不控制硬件环境的情况下，可在任意 Linux 机器上直接并发运行测试用例并生成对比报告：

```bash
python3 scripts/run_benchmark.py testcase --no-build --no-env-control \
    --warmup 1 --rounds 3 --jobs 8 --output .work/repro/raw
python3 scripts/analyze_benchmark.py .work/repro/raw --output .work/repro/processed
```

如果只需快速验证赛事评测集，可将命令中的 `testcase` 替换为 `testcase/official_case`。运行结果保存在 `.work/repro/processed/report.md` 与 `results.json`。

== 方式二：标准复现（控制实验环境）

`experiments.toml` 默认开启 `env_control = true`，通过 `cgroup v2` 隔离核心、迁走系统中断并固定 CPU 频率，配合微秒级进程 CPU 时间测量运行时间。运行前需注意两点：

1. 当前用户需具备免密 `sudo` 权限（可通过 `sudo -n true` 检查）。若无管理员权限，请将 `experiments.toml` 中的 `env_control` 改为 `false`。
2. `experiments.toml` 中的 `[environment]` 默认按 16 核 32 线程处理器（9955HX）设置。在其他硬件上开启 `env_control = true` 前，需先通过 `lscpu` 查看本机核心编号和可用频率，修改 `host_cpus`、`isolated_cpus`、`benchmark_cpu` 与 `target_khz`。

确认配置后，在仓库根目录执行：

```bash
explog init --config explog.toml
explog run --config explog.toml --name "baseline" --message "复现基准对比"
explog list --config explog.toml
```

实验完成后，汇总报告与 JSON 数据保存在 `experiment-data/<ID>/processed/`，也可通过以下命令查看明细或横向对比不同实验：

```bash
python3 scripts/analyze_benchmark.py --exp 1
python3 scripts/analyze_benchmark.py --exp 1 --detail --sort lut4
python3 scripts/analyze_benchmark.py --compare 1 2
```

== 逻辑等价性验证

如需复现赛事评测用例的形式化时序等价性验证，请确保 `PATH` 中包含 `eqy` 与 `sby`（若系统未全局安装 `yosys`，脚本会自动使用编译好的 `yosys-original/build/yosys`），在仓库根目录运行：

```bash
bash formal/run.sh
```

验证通过后，终端末尾会集中输出 9 个评测用例的 `DONE (PASS, rc=0)` 记录，详细网表与证明日志保存在 `.work/eqy/` 下。

= 配置参数与常见问题

== `experiments.toml` 参数说明

#[
  #show table: set text(size: 10pt)
  #figure(
    caption: [`experiments.toml` 主要配置项],
    table(
      columns: (1.5fr, 1.05fr, 2.45fr),
      stroke: none,
      align: (left + horizon, center + horizon, left + horizon),
      inset: (x: 5pt, y: 4.5pt),
      table.hline(stroke: 1pt),
      table.header(
        table.cell(align: center)[*配置项*],
        table.cell(align: center)[*默认值*],
        table.cell(align: center)[*说明*],
      ),
      table.hline(stroke: 0.75pt),
      [`yosys.original`], [`"yosys-original/build/yosys"`], [原版 Yosys 可执行文件路径],
      [`yosys.optimized`], [`"yosys-optimized/build/yosys"`], [优化后 Yosys 可执行文件路径],
      [`yosys.build_optimized`], [`true`], [实验前是否自动增量编译 `yosys-optimized`],
      [`benchmark.cases`], [`["testcase"]`], [待测用例目录列表],
      [`benchmark.warmup_rounds`], [`2`], [预热轮数],
      [`benchmark.formal_rounds`], [`6`], [正式测量轮数，奇偶轮交替原版与优化后执行顺序],
      [`benchmark.timing`], [`"rusage"`], [`"rusage"` 为微秒级纯 CPU 时间，`"yosys_log"` 为日志计时],
      [`benchmark.env_control`], [`true`], [是否开启核心隔离、中断迁移与频率锁定],
      [`benchmark.jobs`], [`1`], [并发进程数，开启 `env_control` 时必须为 `1`],
      [`environment.host_cpus`], [`"0-7,16-23"`], [运行系统进程与中断的核心范围],
      [`environment.isolated_cpus`], [`"8-15,24-31"`], [隔离分区的核心范围],
      [`environment.benchmark_cpu`], [`8`], [绑定运行 Yosys 的隔离核心编号],
      [`environment.target_khz`], [`4000000`], [锁定的 CPU 频率（单位 kHz）],
      [`environment.settle_seconds`], [`60`], [锁定环境后正式测量前的静置时间（秒）],
      table.hline(stroke: 1pt),
    ),
  ) <tab-config>
]

== 常见问题处理

- *编译时提示缺少 `abc` 或 `slang` 文件*：子模块未拉取完整，在仓库根目录执行 `git submodule update --init --recursive` 后重新编译。
- *运行实验时提示 `sudo: a password is required`*：`env_control = true` 需要免密 `sudo` 权限；若不需要控制硬件环境，在命令行添加 `--no-env-control` 或在 `experiments.toml` 中将 `env_control` 设为 `false`。
- *开启 `env_control` 时写入核心或频率失败*：本机 CPU 核心数或支持的频率范围与默认配置不同，根据 `lscpu` 和 `/sys/devices/system/cpu/cpufreq/policy0/` 下的实际参数修改 `experiments.toml`。
- *运行 `formal/run.sh` 提示找不到 `eqy` 或 `sby`*：先安装 YosysHQ OSS CAD Suite 并将其 `bin` 目录加入环境变量 `PATH`。
