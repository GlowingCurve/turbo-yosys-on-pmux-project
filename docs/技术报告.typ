#set page(
  paper: "a4",
  margin: (x: 2.4cm, top: 2.6cm, bottom: 2.5cm),
  numbering: "1",
)
#set text(
  font: ("Noto Serif CJK SC"),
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
      text(size: 22pt, weight: "bold", tracking: 0.03em, font: ("Noto Serif CJK SC"), it.body),
    )
  },
)
#set heading(numbering: "1.1")
#show heading: set par(justify: false, first-line-indent: 0em)
#show heading: set text(
  font: ("Noto Serif CJK SC"),
  weight: "bold",
)
#show heading.where(body: [摘要]): set heading(numbering: none, outlined: false)
#show heading.where(body: [参考文献]): set heading(numbering: none)
#show heading.where(body: [附录]): set heading(numbering: none)
#show heading.where(level: 1): set align(center)
#show heading.where(level: 1): set text(size: 18pt)
#show heading.where(level: 1): set block(width: 100%, above: 2.0em, below: 1.2em, sticky: true)
#show heading.where(level: 2): set align(center)
#show heading.where(level: 2): set text(size: 14.5pt)
#show heading.where(level: 2): set block(width: 100%, above: 1.5em, below: 0.9em, sticky: true)
#show heading.where(level: 3): set text(size: 12.5pt)
#show heading.where(level: 3): set block(width: 100%, above: 1.2em, below: 0.7em, sticky: true)
#show raw: set text(
  font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"),
  size: 0.92em,
)
#show raw.where(block: false): box.with(
  fill: luma(245),
  inset: (x: 3.5pt, y: 0pt),
  outset: (y: 2.5pt),
  radius: 2.5pt,
)
#show raw.where(block: true): set par(first-line-indent: 0em)
#show raw.where(block: true): set block(
  width: 100%,
  fill: luma(248),
  inset: (x: 1em, y: 0.8em),
  radius: 4pt,
  stroke: 0.5pt + luma(220),
)
#show quote: it => block(
  fill: luma(248),
  inset: (x: 1em, y: 0.8em),
  radius: 4pt,
  stroke: (left: 4pt + rgb("5e81ac")),
  width: 100%,
  {
    set par(first-line-indent: 0em)
    text(fill: luma(60), it.body)
  },
)
#show list: set par(first-line-indent: 0em)
#show bibliography: set text(size: 9pt)
#show bibliography: set par(first-line-indent: 0em, leading: 0.75em, spacing: 0.8em)
#show enum: set par(first-line-indent: 0em)
#show figure: set par(first-line-indent: 0em)
#show table: set par(first-line-indent: 0em)
#show figure.where(kind: table): set figure.caption(position: top)
#show figure.where(kind: table): set block(breakable: true)
#set list(indent: 2em, body-indent: 0.6em, spacing: 0.95em, marker: "•")
#set enum(indent: 2em, body-indent: 0.6em, spacing: 0.95em)
#show link: set text(fill: rgb("1d4ed8"))

#let experiment = json("experiment-final-statistics.json")
#let contest = experiment.filter(row => row.case.starts-with("official_case/"))
#let open-source = experiment.filter(row => not row.case.starts-with("official_case/"))
#let short-case-name(row) = row.case.split("/").last().trim("_top", at: end)
#let fixed-decimal(value, digits) = {
  let scale = calc.pow(10, digits)
  // 补偿缩放时的浮点误差，使小数中点向上舍入。
  let scaled = int(calc.round(value * scale + 1e-9))
  let fraction = str(calc.rem(scaled, scale))
  str(calc.quo(scaled, scale)) + "." + "0" * (digits - fraction.len()) + fraction
}

#let render-abstract-overview() = {
  let c-ink = luma(25)
  let c-axis = luma(50)
  let c-muted = luma(110)
  let c-grid = luma(228)

  let c-blue = rgb("#1D4ED8")
  let c-blue-ink = rgb("#1E3A8A")
  let c-blue-fill = rgb("#1D4ED822")

  let c-teal = rgb("#0F766E")
  let c-teal-ink = rgb("#134E4A")
  let c-teal-fill = rgb("#0F766E1E")

  let avg-red-pct(rows, metric) = {
    rows.map(row => {
      let m = row.at(metric)
      (m.original - m.optimized) / m.original * 100.0
    }).sum() / rows.len()
  }

  let radar-pt(cx, cy, r, axis-idx) = {
    if axis-idx == 0 {
      (cx, cy - r)
    } else if axis-idx == 1 {
      (cx - r * 0.8660254, cy + r * 0.5)
    } else {
      (cx + r * 0.8660254, cy + r * 0.5)
    }
  }

  let draw-seg(x1, y1, x2, y2, stroke-style) = {
    let min-x = if x1 <= x2 { x1 } else { x2 }
    let min-y = if y1 <= y2 { y1 } else { y2 }
    place(
      top + left,
      dx: min-x,
      dy: min-y,
      line(
        start: (x1 - min-x, y1 - min-y),
        end: (x2 - min-x, y2 - min-y),
        stroke: stroke-style,
      ),
    )
  }

  let draw-poly(pts, fill: none, stroke: none) = {
    let min-x = pts.at(0).at(0)
    let min-y = pts.at(0).at(1)
    for p in pts {
      if p.at(0) < min-x { min-x = p.at(0) }
      if p.at(1) < min-y { min-y = p.at(1) }
    }
    place(
      top + left,
      dx: min-x,
      dy: min-y,
      polygon(
        fill: fill,
        stroke: stroke,
        ..pts.map(p => (p.at(0) - min-x, p.at(1) - min-y)),
      ),
    )
  }

  let draw-dot(x, y, r, fill-color, stroke-style) = {
    place(
      top + left,
      dx: x - r,
      dy: y - r,
      circle(radius: r, fill: fill-color, stroke: stroke-style),
    )
  }

  let draw-diamond(x, y, d, fill-color, stroke-style) = {
    place(
      top + left,
      dx: x - d,
      dy: y - d,
      polygon(
        fill: fill-color,
        stroke: stroke-style,
        (d, 0pt),
        (d * 2, d),
        (d, d * 2),
        (0pt, d),
      ),
    )
  }

  let c-lut = avg-red-pct(contest, "lut4")
  let c-time = avg-red-pct(contest, "cpu_time_s")
  let c-mem = avg-red-pct(contest, "peak_memory_mb")

  let o-lut = avg-red-pct(open-source, "lut4")
  let o-time = avg-red-pct(open-source, "cpu_time_s")
  let o-mem = avg-red-pct(open-source, "peak_memory_mb")

  block(width: 100%, above: 0.3em, below: 1.15em, breakable: false, {
    set par(first-line-indent: 0em, justify: false, leading: 0.36em, spacing: 0.25em)

    let total-w = 459pt
    let fig-h = 162pt
    let lw = 196pt
    let rx = 215pt

    align(center, block(width: total-w, height: fig-h, breakable: false, {
      // ================= (a) 三维综合开销对比 =================
      let rcx = 98pt
      let rcy = 78pt
      let r-max = 51pt
      let pct-to-r(red-pct) = {
        let ratio = (50.0 - red-pct) / 50.0
        (if ratio < 0.0 { 0.0 } else { ratio }) * r-max
      }

      let outer-pts = (0, 1, 2).map(i => radar-pt(rcx, rcy, r-max, i))
      let mid-pts = (0, 1, 2).map(i => radar-pt(rcx, rcy, r-max * 0.5, i))

      draw-poly(
        outer-pts,
        fill: none,
        stroke: (paint: c-muted, thickness: 0.85pt, dash: (3.2pt, 2.0pt)),
      )
      draw-poly(
        mid-pts,
        fill: none,
        stroke: (paint: luma(205), thickness: 0.55pt, dash: (2.2pt, 1.8pt)),
      )
      for p in outer-pts {
        draw-seg(rcx, rcy, p.at(0), p.at(1), 0.5pt + luma(205))
      }
      draw-dot(rcx, rcy, 1.1pt, luma(160), none)

      let open-pts = (
        radar-pt(rcx, rcy, pct-to-r(o-lut), 0),
        radar-pt(rcx, rcy, pct-to-r(o-time), 1),
        radar-pt(rcx, rcy, pct-to-r(o-mem), 2),
      )
      let contest-pts = (
        radar-pt(rcx, rcy, pct-to-r(c-lut), 0),
        radar-pt(rcx, rcy, pct-to-r(c-time), 1),
        radar-pt(rcx, rcy, pct-to-r(c-mem), 2),
      )

      draw-poly(open-pts, fill: c-teal-fill, stroke: 1.1pt + c-teal)
      draw-poly(contest-pts, fill: c-blue-fill, stroke: 1.2pt + c-blue)

      for p in open-pts {
        draw-dot(p.at(0), p.at(1), 1.8pt, c-teal, 0.45pt + white)
      }
      for p in contest-pts {
        draw-dot(p.at(0), p.at(1), 1.9pt, c-blue, 0.45pt + white)
      }
      let axis-labels = (
        (
          dx: rcx - 46pt,
          dy: 3.5pt,
          w: 92pt,
          title: [LUT4 数量],
          c-val: c-lut,
          o-val: o-lut,
        ),
        (
          dx: 2pt,
          dy: 106.5pt,
          w: 84pt,
          title: [运行时间],
          c-val: c-time,
          o-val: o-time,
        ),
        (
          dx: 110pt,
          dy: 106.5pt,
          w: 84pt,
          title: [Peak Memory],
          c-val: c-mem,
          o-val: o-mem,
        ),
      )
      for al in axis-labels {
        place(
          top + left,
          dx: al.dx,
          dy: al.dy,
          block(
            width: al.w,
            height: 20pt,
            align(center + horizon, {
              text(size: 7.4pt, weight: "bold", fill: c-ink, al.title)
              linebreak()
              text(size: 6.6pt, weight: "bold", fill: c-blue, "-" + fixed-decimal(al.c-val, 2) + "%")
              h(4.5pt)
              text(size: 6.6pt, weight: "bold", fill: c-teal, "-" + fixed-decimal(al.o-val, 2) + "%")
            }),
          ),
        )
      }

      place(
        top + left,
        dx: 0pt,
        dy: 133pt,
        block(
          width: lw,
          height: 12pt,
          align(
            center + horizon,
            grid(
              columns: (auto, auto, auto),
              gutter: 7.5pt,
              align: center + horizon,
              grid(
                columns: (auto, auto),
                gutter: 3pt,
                align: center + horizon,
                line(
                  length: 9.5pt,
                  stroke: (paint: c-muted, thickness: 0.9pt, dash: (2.6pt, 1.6pt)),
                ),
                text(size: 6.6pt, fill: luma(45))[原版基准],
              ),
              grid(
                columns: (auto, auto),
                gutter: 3pt,
                align: center + horizon,
                box(width: 8pt, height: 5pt, fill: c-blue-fill, stroke: 0.85pt + c-blue),
                text(size: 6.6pt, fill: luma(35))[赛事评测集],
              ),
              grid(
                columns: (auto, auto),
                gutter: 3pt,
                align: center + horizon,
                box(width: 8pt, height: 5pt, fill: c-teal-fill, stroke: 0.85pt + c-teal),
                text(size: 6.6pt, fill: luma(35))[开源 RTL 模块],
              ),
            ),
          ),
        ),
      )

      place(
        top + left,
        dx: 0pt,
        dy: 149pt,
        block(
          width: lw,
          height: 12pt,
          align(
            center + horizon,
            text(size: 8.5pt, fill: c-ink)[(a) 优化效果概览],
          ),
        ),
      )

      // ================= (b) 全量 78 个模块 LUT4 缩减率分布 =================
      let px = 253.5pt
      let py = 6pt
      let pw = 203.5pt
      let ph = 114pt
      let log-min = calc.log(4, base: 10)
      let log-max = calc.log(6500, base: 10)
      let y-min = -10.0
      let y-max = 90.0

      for yv in (0, 20, 40, 60, 80) {
        let sy = py + ph * ((y-max - yv) / (y-max - y-min))
        let grid-stroke = if yv == 0 {
          (paint: luma(150), thickness: 0.6pt, dash: (3.0pt, 2.0pt))
        } else {
          0.45pt + c-grid
        }
        draw-seg(px, sy, px + pw, sy, grid-stroke)
        draw-seg(px, sy, px + 3.0pt, sy, 0.6pt + c-axis)
        draw-seg(px + pw - 3.0pt, sy, px + pw, sy, 0.6pt + c-axis)
        place(
          top + left,
          dx: rx + 14pt,
          dy: sy - 4.5pt,
          block(
            width: 21pt,
            height: 9pt,
            align(right + horizon, text(size: 6.5pt, fill: luma(45), str(yv) + "%")),
          ),
        )
      }

      for yv in (10, 30, 50, 70) {
        let sy = py + ph * ((y-max - yv) / (y-max - y-min))
        draw-seg(px, sy, px + 1.6pt, sy, 0.45pt + luma(95))
        draw-seg(px + pw - 1.6pt, sy, px + pw, sy, 0.45pt + luma(95))
      }

      let minor-xs = (
        5, 6, 7, 8, 9,
        20, 30, 40, 50, 60, 70, 80, 90,
        200, 300, 400, 500, 600, 700, 800, 900,
        2000, 3000, 4000, 5000, 6000,
      )
      for xv in minor-xs {
        let sx = px + pw * ((calc.log(xv, base: 10) - log-min) / (log-max - log-min))
        draw-seg(sx, py + ph - 1.6pt, sx, py + ph, 0.45pt + luma(95))
        draw-seg(sx, py, sx, py + 1.6pt, 0.45pt + luma(95))
      }

      let major-xs = ((10, [$10^1$]), (100, [$10^2$]), (1000, [$10^3$]))
      for item in major-xs {
        let xv = item.at(0)
        let sx = px + pw * ((calc.log(xv, base: 10) - log-min) / (log-max - log-min))
        draw-seg(sx, py, sx, py + ph, 0.45pt + c-grid)
        draw-seg(sx, py + ph - 3.0pt, sx, py + ph, 0.6pt + c-axis)
        draw-seg(sx, py, sx, py + 3.0pt, 0.6pt + c-axis)
        place(
          top + left,
          dx: sx - 12pt,
          dy: py + ph + 2.5pt,
          block(
            width: 24pt,
            height: 10pt,
            align(center + top, text(size: 6.6pt, fill: luma(45), item.at(1))),
          ),
        )
      }

      for row in open-source {
        let orig = row.lut4.original
        let red = (row.lut4.original - row.lut4.optimized) / row.lut4.original * 100.0
        let sx = px + pw * ((calc.log(orig, base: 10) - log-min) / (log-max - log-min))
        let sy = py + ph * ((y-max - red) / (y-max - y-min))
        draw-dot(sx, sy, 2.1pt, rgb("#0F766EA8"), 0.55pt + c-teal)
      }

      for row in contest {
        let orig = row.lut4.original
        let red = (row.lut4.original - row.lut4.optimized) / row.lut4.original * 100.0
        let sx = px + pw * ((calc.log(orig, base: 10) - log-min) / (log-max - log-min))
        let sy = py + ph * ((y-max - red) / (y-max - y-min))
        draw-diamond(sx, sy, 3.4pt, white, none)
        draw-diamond(sx, sy, 2.8pt, c-blue, 0.6pt + c-blue-ink)
      }

      place(
        top + left,
        dx: px,
        dy: py,
        rect(width: pw, height: ph, fill: none, stroke: 0.7pt + c-axis),
      )

      place(
        top + left,
        dx: px + pw - 90pt,
        dy: py + 5pt,
        block(
          width: 85pt,
          height: 27pt,
          fill: rgb("#FFFFFFF2"),
          stroke: 0.5pt + luma(185),
          inset: (x: 5.5pt, y: 3pt),
          align(
            left + horizon,
            grid(
              columns: (8pt, auto),
              row-gutter: 3pt,
              column-gutter: 4pt,
              align: (center + horizon, left + horizon),
              polygon(
                fill: c-blue,
                stroke: 0.55pt + c-blue-ink,
                (2.6pt, 0pt),
                (5.2pt, 2.6pt),
                (2.6pt, 5.2pt),
                (0pt, 2.6pt),
              ),
              text(size: 6.5pt, fill: luma(30), "赛事评测集 (" + str(contest.len()) + ")"),
              circle(radius: 2.1pt, fill: rgb("#0F766EA8"), stroke: 0.55pt + c-teal),
              text(size: 6.5pt, fill: luma(30), "开源 RTL 模块 (" + str(open-source.len()) + ")"),
            ),
          ),
        ),
      )

      place(
        top + left,
        dx: rx + 8pt - 57pt,
        dy: py + ph * 0.5 - 6pt,
        rotate(
          -90deg,
          origin: center + horizon,
          block(
            width: 114pt,
            height: 12pt,
            align(
              center + horizon,
              text(size: 7.2pt, fill: c-ink)[LUT4 缩减比例 (%)],
            ),
          ),
        ),
      )
      place(
        top + left,
        dx: px,
        dy: 133pt,
        block(
          width: pw,
          height: 12pt,
          align(
            center + horizon,
            text(size: 7.2pt, fill: c-ink)[优化前电路规模 (LUT4)],
          ),
        ),
      )

      place(
        top + left,
        dx: px,
        dy: 149pt,
        block(
          width: pw,
          height: 12pt,
          align(
            center + horizon,
            text(size: 8.5pt, fill: c-ink)[(b) LUT4 缩减率分布],
          ),
        ),
      )
    }))
  })
}

#title[针对 PMUX 优化的 Yosys]

= 摘要

#render-abstract-overview()

在 Yosys 的 `synth_intel` 综合流程中，并行多路选择器（PMUX）的高效综合面临严峻挑战。一方面，默认流程未进行充分逻辑化简就展开电路，导致后端布尔化简运行效率低、综合质量差；另一方面，基于 RTLIL 开发优化 Pass 需耗费大量精力保证逻辑等价，开发与维护代价高昂，且 Yosys 缺乏更细致的 Pass 调度机制。针对上述挑战，本文首先提出 *Micro Pass，一种开发友好的 RTLIL 逻辑优化框架*；进而利用 PMUX 携带的高层语义，在该框架下*设计并实现了多项 PMUX 专用优化 Pass*，对整个综合流程进行调优。在赛事评测集上，优化后的 Yosys 实现了 *21.29%* 的 LUT4 平均缩减，运行时间平均下降 *11.12%*，Peak Memory 平均下降 *14.04%*。在开源 RTL 样例集上，优化后的 Yosys 实现了 *8.72%* 的 LUT4 平均缩减，运行时间平均下降 *4.77%*，Peak Memory 平均下降 *10.86%*。相关代码已经在 GitHub 上全面开源#footnote[优化后的Yosys：#link("https://github.com/GlowingCurve/turbo-yosys-on-pmux")，完整项目：https://github.com/GlowingCurve/turbo-yosys-on-pmux-project]。

= 介绍

== 现有不足

在 Yosys @wolf2013yosys 的 `synth_intel` 综合流程中，粗粒度（`coarse`）阶段完整保留了 `$pmux`、算术单元等高层次结构，是消除电路冗余的最佳时机。然而，Yosys 默认流程并没有充分利用 `coarse` 阶段的优势，存在三方面明显缺陷。

首先，`coarse` 阶段在流程上缺乏针对 PMUX 单元的逻辑化简。默认流程在 `coarse` 阶段调用 `opt` 时未启用 `-full` 选项，仅进行 `opt_expr`、`opt_muxtree`、`opt_reduce` 等基础清理，导致 PMUX 单元与周边电路之间的大量冗余并没有被化简。

其次，单 Pass 适用条件受限，优化效果不足。以 `opt_share` 为例，该 Pass 仅能处理局部结构，无法充分利用高层次语义，又对扇出施加了独占限制，使其面对复杂 PMUX 电路难以发挥作用。

最后，过早的 `techmap` 导致网表膨胀，损失高层次语义。在高层结构尚未精简的情况下，默认流程过早执行 `techmap` 将高层次单元展开，大幅增大了后端 ABC9 @barzen2023abc9 的输入网表规模，同时损失了分支互斥等高层次语义，使 ABC9 难以完成充分优化。

== 工程挑战

要在 `coarse` 阶段系统性提升综合质量与性能，必须基于 RTLIL 构建面向 PMUX 的专用优化 Pass。然而，这一开发过程面临两项突出的工程与算法挑战：

一方面，RTLIL 等价性的保障需要花费大量精力。RTLIL 具有位宽扩展、`SigMap` 别名解析等多重约束。传统模式下，开发者需在每个 Pass 内重复编写繁琐的合法性检查与死逻辑清理代码来维持每次改写的逻辑等价，极易引入错误的同时，也消耗大量精力。

另一方面，优化手段的执行顺序对最终综合效果有着重要影响。不同化简手段彼此依赖又相互制约。比如合理的常量传播、平衡能够暴露隐藏的公共子表达式，为后续化简创造新的合并机会。反之，不当的调度次序则可能提前破坏有利的电路结构。

== 相关工作

*RTL 级 PMUX 优化。* 商业 FPGA 综合器很早就针对 PMUX 开展了专门重构，例如 Metzgen 等人 @metzgen2005mux 通过重组并平衡二选一选择树减少了 LUT4 开销。近期针对 Yosys 前端的 SmaRTLy @li2025smartly 引入 SAT 消除选择树冗余，借助代数决策图重建电路结构。然而，外部 SAT 求解在大规模电路上运行效率低、工程量大。

*硬件编译器中间表示与 Pass 框架。* 为降低硬件变换的开发与维护成本，FIRRTL @izraelevitz2017firrtl 与基于 MLIR 的 CIRCT @eldridge2021circt 构建了层次化硬件中间表示，提供统一的网表分析与细粒度 Pass 调度。而在 RTLIL @wolf2013yosys 内，现有 Yosys 优化仍以单层 Pass 进行组织。

*逻辑化简与 FPGA 映射。* 在后端阶段，ABC @brayton2010abc 与 ABC9 @barzen2023abc9 借助感知 DAG 的 AIG 局部改写 @mishchenko2006dag、Priority Cuts 映射 @mishchenko2007cuts 以及基于无关项的重综合 @mishchenko2009mfs，能够高效压缩网表。然而，一旦前端过早执行 `techmap`，将 PMUX 与算术单元展开为零散逻辑门，后端优化难度依然极大，优化空间狭小。

== 技术方案

综合上述工程挑战与现有工作，我们认为，这些挑战的解决不应局限在传统 Pass 的框架下，应当从系统设计层面重新考察 Pass 内部的组织结构、优化手段。据此，本文提出两点主张：其一是*设计更加清晰、友好的 RTLIL 逻辑化简框架*，将正确性的保障和优化手段进行解耦，从而提升开发效率；其二是*在整个综合流程上充分优化 PMUX 单元及其周边电路*，前端 `coarse` 阶段和后端 ABC9 映射共同完成逻辑化简工作。

本文的核心贡献如下：

- *提出面向 RTLIL 的 Micro Pass 逻辑化简框架*：Micro Pass 框架将正确性保障与具体优化方法实现解耦。复杂变换得以拆分为轻量级、易调度、可扩展的独立 Micro Pass，从而灵活组合。

- *设计并实现一批 PMUX 专用优化方法，对整个综合流程进行调优*：基于 Micro Pass 框架，本文将优化方法实现为实际的 Pass，也为 ABC9 设计了一套专用映射流程，在调优后的综合流程上对 PMUX 单元及其附加电路进行优化。

- *构建了开源 RTL 样例集并充分评估了优化方法*：我们从多个来源筛选出一批覆盖场景广泛的开源 RTL 模块，充分检验了优化工作的效果及工程实用性。

在第二节，本文叙述 Micro Pass 框架的具体设计。在第三节，本文叙述具体的 PMUX 优化方法。在第四节，本文介绍在 `synth_intel` 综合流程中的具体集成、调优工作。在第五节，本文报告实验方法、各个样例集上的实验数据、案例研究与消融实验数据。

= Micro Pass 框架

#let arch-step-arrow(x, y1, y2, color) = {
  let span = y2 - y1
  let hl = 2.8pt
  let hh = 1.6pt
  place(
    top + left,
    dx: x,
    dy: y1,
    line(start: (0pt, 0pt), end: (0pt, span - hl + 0.5pt), stroke: 0.85pt + color),
  )
  place(
    top + left,
    dx: x - hh,
    dy: y2 - hl,
    polygon(fill: color, stroke: none, (0pt, 0pt), (hh * 2, 0pt), (hh, hl)),
  )
}

#let arch-bi-v-arrow(x, y1, y2, color) = {
  let span = y2 - y1
  let hl = if span <= 15pt { 3.2pt } else { 4.0pt }
  let hh = if span <= 15pt { 1.8pt } else { 2.1pt }
  place(
    top + left,
    dx: x,
    dy: y1 + hl - 0.5pt,
    line(start: (0pt, 0pt), end: (0pt, span - hl * 2 + 1.0pt), stroke: 1.05pt + color),
  )
  place(
    top + left,
    dx: x - hh,
    dy: y1,
    polygon(fill: color, stroke: none, (hh, 0pt), (hh * 2, hl), (0pt, hl)),
  )
  place(
    top + left,
    dx: x - hh,
    dy: y2 - hl,
    polygon(fill: color, stroke: none, (0pt, 0pt), (hh * 2, 0pt), (hh, hl)),
  )
}

#let arch-pillar(y, h, fill-color, lines, font-sz: 8.0pt) = {
  place(
    top + left,
    dx: 0pt,
    dy: y,
    block(
      width: 24pt,
      height: h,
      radius: 4pt,
      fill: fill-color,
      inset: (x: 1pt, y: 3pt),
      align(
        center + horizon,
        text(size: font-sz, weight: "bold", fill: white, lines.join("\n")),
      ),
    ),
  )
}

#let render-arch-overview() = {
  show raw.where(block: false): it => text(
    font: ("JetBrains Mono", "DejaVu Sans Mono", "Noto Sans Mono CJK SC"),
    it.text,
  )
  set par(first-line-indent: 0em, justify: false, leading: 0.38em, spacing: 0.3em)

  let c-slate-border = rgb("#CBD5E1")
  let c-slate-bg = rgb("#F8FAFC")
  let c-slate-dark = rgb("#334155")
  let c-ink = rgb("#0F172A")

  let c-blue = rgb("#1D4ED8")
  let c-blue-bg = rgb("#EFF6FF")
  let c-blue-soft = rgb("#DBEAFE")
  let c-blue-ink = rgb("#1E3A8A")

  let c-teal = rgb("#0F766E")
  let c-teal-bg = rgb("#F0FDFA")
  let c-teal-soft = rgb("#CCFBF1")
  let c-teal-ink = rgb("#134E4A")

  align(center, block(width: 459pt, height: 346pt, breakable: false, {
    // ================= 1. 上层：优化方法层 (y = 0 .. 208pt) =================
    arch-pillar(0pt, 208pt, c-blue, ("优", "化", "方", "法", "层"), font-sz: 8.4pt)
    place(
      top + left,
      dx: 29pt,
      dy: 0pt,
      rect(width: 430pt, height: 208pt, radius: 4pt, fill: c-slate-bg, stroke: 1.0pt + c-blue),
    )

    let pass-cards = (
      (
        x: 36pt,
        y: 7pt,
        w: 133pt,
        name: [分支内部化简],
        code: [opt_pmux_context],
        steps: ([代入分支条件], [消去已知运算], [缩短比较位宽]),
      ),
      (
        x: 177pt,
        y: 7pt,
        w: 134pt,
        name: [公共运算提取],
        code: [opt_pmux_factor],
        steps: ([提取共有运算], [共用重复逻辑], [压缩选择位宽]),
      ),
      (
        x: 319pt,
        y: 7pt,
        w: 133pt,
        name: [算术优化],
        code: [opt_pmux_arith],
        steps: ([提取公共加减], [改写总和减项], [简化最值与取模]),
      ),
      (
        x: 36pt,
        y: 96pt,
        w: 133pt,
        name: [状态与寄存器优化],
        code: [opt_pmux_state],
        steps: ([简化状态判断], [合并多组寄存器]),
      ),
      (
        x: 177pt,
        y: 96pt,
        w: 134pt,
        name: [输出共享],
        code: [opt_pmux_rel],
        steps: ([复用相同或相反输出], [共享关联通道结果]),
      ),
      (
        x: 319pt,
        y: 96pt,
        w: 133pt,
        name: [选择结构重建],
        code: [opt_pmux_select],
        steps: ([合并嵌套选择], [删减多余控制信号], [构建共享选择树]),
      ),
    )

    for pc in pass-cards {
      let ch = 82pt
      let head-h = 23pt
      place(
        top + left,
        dx: pc.x,
        dy: pc.y,
        rect(width: pc.w, height: ch, radius: 3.5pt, fill: white, stroke: none),
      )
      place(
        top + left,
        dx: pc.x,
        dy: pc.y,
        block(
          width: pc.w,
          height: head-h,
          radius: (top: 3.5pt),
          fill: c-blue-bg,
          inset: (x: 4pt, y: 1.5pt),
          align(center + horizon, {
            text(size: 7.6pt, weight: "bold", fill: c-blue-ink, pc.name)
            linebreak()
            text(size: 6.5pt, fill: c-blue, pc.code)
          }),
        ),
      )
      place(
        top + left,
        dx: pc.x,
        dy: pc.y + head-h,
        line(start: (0pt, 0pt), end: (pc.w, 0pt), stroke: 0.6pt + rgb("#BFDBFE")),
      )

      let steps = pc.steps
      let body-h = ch - head-h
      let item-w = pc.w - 14pt
      let item-h = if steps.len() == 2 { 17.5pt } else { 14.2pt }
      let gap = if steps.len() == 2 { 6.5pt } else { 4.2pt }
      let content-h = item-h * steps.len() + gap * (steps.len() - 1)
      let sy0 = pc.y + head-h + (body-h - content-h) * 0.5

      for si in range(steps.len()) {
        let sy = sy0 + (item-h + gap) * si
        place(
          top + left,
          dx: pc.x + 7pt,
          dy: sy,
          block(
            width: item-w,
            height: item-h,
            radius: 2.5pt,
            fill: c-slate-bg,
            stroke: 0.65pt + rgb("#93C5FD"),
            inset: (x: 4pt),
            align(
              center + horizon,
              text(size: 6.9pt, fill: c-ink, steps.at(si)),
            ),
          ),
        )
        if si + 1 < steps.len() {
          arch-step-arrow(pc.x + pc.w * 0.5, sy + item-h, sy + item-h + gap, c-blue)
        }
      }

      place(
        top + left,
        dx: pc.x,
        dy: pc.y,
        rect(width: pc.w, height: ch, radius: 3.5pt, fill: none, stroke: 0.85pt + c-blue),
      )
    }

    // 底部横向可扩展槽位 (y = 184 .. 202pt)
    place(
      top + left,
      dx: 36pt,
      dy: 184pt,
      block(
        width: 416pt,
        height: 18pt,
        radius: 3pt,
        fill: c-blue-bg,
        stroke: (paint: c-blue, thickness: 0.85pt, dash: (3.5pt, 2.2pt)),
        inset: (x: 6pt),
        align(
          center + horizon,
          text(
            size: 6.9pt,
            weight: "bold",
            fill: c-blue-ink,
          )[可进一步扩展],
        ),
      ),
    )

    // ================= 2. 层间 API 调用过渡带 (y = 208 .. 230pt) =================
    let col-centers = (85pt, 191pt, 297pt, 403pt)
    for cx in col-centers {
      arch-bi-v-arrow(cx, 208.5pt, 229.5pt, c-teal)
    }


    // ================= 3. 中下层：基础设施层 (y = 230 .. 306pt) =================
    arch-pillar(230pt, 76pt, c-teal, ("基", "础", "设", "施", "层"), font-sz: 7.6pt)
    place(
      top + left,
      dx: 29pt,
      dy: 230pt,
      rect(width: 430pt, height: 76pt, radius: 4pt, fill: c-slate-bg, stroke: 1.0pt + c-teal),
    )

    let infra-cards = (
      (
        x: 36pt,
        title: [网表索引与查询],
        cls: [PmuxCoarseIndex],
        line1: [],
        line2: [],
      ),
      (
        x: 142pt,
        title: [控制条件分析],
        cls: [PmuxEncoding],
        line1: [],
        line2: [],
      ),
      (
        x: 248pt,
        title: [局部收益评估],
        cls: [PmuxSelectTree],
        line1: [],
        line2: [],
      ),
      (
        x: 354pt,
        title: [改写与检查],
        cls: [PmuxRewrite],
        line1: [],
        line2: [],
      ),
    )

    for ic in infra-cards {
      place(
        top + left,
        dx: ic.x,
        dy: 236pt,
        block(
          width: 98pt,
          height: 64pt,
          radius: 3.5pt,
          fill: white,
          stroke: 0.85pt + c-teal,
          inset: (x: 4pt, y: 4pt),
          align(center + horizon, {
            text(size: 9pt, weight: "bold", fill: c-teal-ink, ic.title)
            v(4pt)
            box(
              radius: 2pt,
              text(size: 8.5pt, weight: "bold", fill: c-teal, ic.cls),
            )
            v(2.5pt)
            text(size: 7.5pt, fill: c-slate-dark, ic.line1)
          }),
        ),
      )
    }

    // ================= 4. 底层基座：Yosys 原生 RTLIL 网表 (y = 306 .. 346pt) =================
    for cx in col-centers {
      arch-bi-v-arrow(cx, 306.5pt, 319.5pt, c-slate-dark)
    }
    place(
      top + left,
      dx: 196pt,
      dy: 307.5pt,
      block(
        width: 96pt,
        height: 11pt,
        radius: 2pt,
        fill: white,
        align(
          center + horizon,
          text(size: 6.3pt, weight: "bold", fill: c-slate-dark)[],
        ),
      ),
    )

    arch-pillar(320pt, 26pt, c-slate-dark, ("底层", "网表"), font-sz: 7.0pt)
    place(
      top + left,
      dx: 29pt,
      dy: 320pt,
      block(
        width: 430pt,
        height: 26pt,
        radius: 4pt,
        fill: rgb("#F1F5F9"),
        stroke: 0.85pt + rgb("#475569"),
        inset: (x: 8pt),
        align(center + horizon, {
          grid(
            columns: (auto, auto, auto, auto, auto),
            gutter: 6pt,
            align: center + horizon,
            text(size: 9pt, weight: "bold", fill: c-ink)[RTLIL],
            box(
              inset: (x: 5pt, y: 2pt),
              radius: 2pt,
              text(size: 8pt, fill: c-slate-dark)[PMUX / MUX],
            ),
            box(

              inset: (x: 5pt, y: 2pt),
              radius: 2pt,
              text(size: 8pt, fill: c-slate-dark)[算术与比较单元],
            ),
            box(
              inset: (x: 5pt, y: 2pt),
              radius: 2pt,
              text(size: 8pt, fill: c-slate-dark)[逻辑单元],
            ),
            box(
              inset: (x: 5pt, y: 2pt),
              radius: 2pt,
              text(size: 8pt, fill: c-slate-dark)[DFF],
            ),
          )
        }),
      ),
    )
  }))
}

== 概览

#figure(
  kind: image,
  caption: [Micro Pass 逻辑优化框架架构],
  render-arch-overview(),
) <fig-arch-overview>

Micro Pass 框架自下而上分为*基础设施层*与*优化方法层*，整体架构如@fig-arch-overview 所示。

*基础设施层*将 RTLIL 网表分析、改写等功能封装为 API，涵盖网表索引构建、控制条件分析等。上层优化方法无需重复编写维护网表状态与保障逻辑等价性的代码，只需调用底层 API 即可完成电路改写。

*优化方法层*以 Micro Pass 作为最小的电路变换单元。每个 Micro Pass 仅专注于识别并消除一类特定的电路结构冗余；类型相近的若干 Micro Pass 被归为一个普通 Pass，集成进综合流程；同一普通 Pass 下各 Micro Pass 的执行顺序在代码中显式声明。




== 框架特点

#let draw-callout-arrow(x1, y1, x2, y2, color) = {
  let stroke-style = 1.1pt + color
  let head-len = 5.2pt
  let head-half = 2.4pt
  let dot-r = 1.8pt
  place(
    top + left,
    dx: x1 - dot-r,
    dy: y1 - dot-r,
    circle(radius: dot-r, fill: color, stroke: none),
  )
  let diff = if y2 >= y1 { y2 - y1 } else { y1 - y2 }
  if diff <= 0.5pt {
    place(
      top + left,
      dx: x1,
      dy: y1,
      line(start: (0pt, 0pt), end: (x2 - x1 - head-len + 0.6pt, 0pt), stroke: stroke-style),
    )
  } else {
    let xm = x1 + (x2 - x1) * 0.46
    let y-top = if y1 <= y2 { y1 } else { y2 }
    place(
      top + left,
      dx: x1,
      dy: y1,
      line(start: (0pt, 0pt), end: (xm - x1, 0pt), stroke: stroke-style),
    )
    place(
      top + left,
      dx: xm,
      dy: y-top,
      line(start: (0pt, 0pt), end: (0pt, diff), stroke: stroke-style),
    )
    place(
      top + left,
      dx: xm,
      dy: y2,
      line(start: (0pt, 0pt), end: (x2 - xm - head-len + 0.6pt, 0pt), stroke: stroke-style),
    )
  }
  place(
    top + left,
    dx: x2 - head-len,
    dy: y2 - head-half,
    polygon(
      fill: color,
      stroke: none,
      (0pt, 0pt),
      (head-len, head-half),
      (0pt, head-half * 2),
    ),
  )
}

#let draw-down-arrow(x, y1, y2, color, label-body) = {
  let head-len = 5.0pt
  let head-half = 2.4pt
  place(
    top + left,
    dx: x,
    dy: y1,
    line(start: (0pt, 0pt), end: (0pt, y2 - y1 - head-len + 0.6pt), stroke: 1.1pt + color),
  )
  place(
    top + left,
    dx: x - head-half,
    dy: y2 - head-len,
    polygon(
      fill: color,
      stroke: none,
      (0pt, 0pt),
      (head-half * 2, 0pt),
      (head-half, head-len),
    ),
  )
  place(
    top + left,
    dx: x + 6pt,
    dy: y1 + (y2 - y1) * 0.5 - 5.5pt,
    text(size: 8.3pt, weight: "bold", fill: color, label-body),
  )
}

#let render-annotated-cards(cards, down-link: none) = {
  show raw.where(block: true): set block(
    width: auto,
    fill: none,
    inset: 0pt,
    radius: 0pt,
    stroke: none,
    above: 0pt,
    below: 0pt,
  )
  show raw.where(block: true): set text(size: 8.3pt)
  show raw.where(block: false): box.with(
    fill: white,
    inset: (x: 2.5pt, y: 0pt),
    outset: (y: 1.5pt),
    radius: 2pt,
  )
  set par(first-line-indent: 0em, justify: false, leading: 0.52em, spacing: 0.48em)

  context {
    let total-w = 16.2cm
    let card-w = 10.1cm
    let pad-x = 7pt
    let seg-w = card-w - pad-x * 2
    let note-x = 10.95cm
    let note-w = total-w - note-x
    let title-h = 20pt
    let card-gap = 24pt
    let seg-gap = 3.5pt

    let cy = 0pt
    let card-bounds = ()
    let seg-items = ()
    let callouts = ()

    for ci in range(cards.len()) {
      if ci > 0 {
        cy += card-gap
      }
      let card = cards.at(ci)
      let c-top = cy
      if "title" in card {
        cy += title-h
      }
      cy += 6pt

      let segs = card.segments
      for si in range(segs.len()) {
        if si > 0 {
          cy += seg-gap
        }
        let seg = segs.at(si)
        if "plain" in seg {
          let elem = block(
            width: seg-w,
            inset: (x: 5pt, y: 1.5pt),
            raw(seg.plain, lang: "cpp", block: true),
          )
          let sh = measure(elem).height
          seg-items.push((x: pad-x, y: cy, elem: elem))
          cy += sh
        } else {
          let elem = block(
            width: seg-w,
            inset: (x: 5pt, y: 4.5pt),
            radius: 3pt,
            fill: seg.fill,
            stroke: (paint: seg.border, thickness: 0.95pt, dash: (4pt, 2.5pt)),
            raw(seg.code, lang: "cpp", block: true),
          )
          let sh = measure(elem).height
          seg-items.push((x: pad-x, y: cy, elem: elem))

          let note-elem = block(
            width: note-w,
            inset: (x: 8pt, y: 5.5pt),
            radius: 4pt,
            fill: seg.fill,
            stroke: 1pt + seg.border,
            {
              text(size: 8.8pt, weight: "bold", fill: seg.text-color, seg.tag)
              linebreak()
              text(size: 8.3pt, fill: luma(35), seg.desc)
            },
          )
          let nh = measure(note-elem).height
          callouts.push((
            anchor-y: cy + sh * 0.5,
            nh: nh,
            note-elem: note-elem,
            color: seg.border,
          ))
          cy += sh
        }
      }
      cy += 6pt
      card-bounds.push((
        top: c-top,
        bot: cy,
        has-title: "title" in card,
        title: if "title" in card { card.title } else { none },
      ))
    }

    let min-gap = 7pt
    let placed-notes = ()
    for c in callouts {
      let ny = c.anchor-y - c.nh * 0.5
      if ny < 0pt { ny = 0pt }
      placed-notes.push((
        anchor-y: c.anchor-y,
        nh: c.nh,
        note-elem: c.note-elem,
        color: c.color,
        ny: ny,
      ))
    }

    for i in range(1, placed-notes.len()) {
      let prev = placed-notes.at(i - 1)
      let curr = placed-notes.at(i)
      let overlap = (prev.ny + prev.nh + min-gap) - curr.ny
      if overlap > 0pt {
        let prev-limit = if i >= 2 {
          placed-notes.at(i - 2).ny + placed-notes.at(i - 2).nh + min-gap
        } else {
          0pt
        }
        let can-up = prev.ny - prev-limit
        let shift-up = if can-up < overlap * 0.5 { can-up } else { overlap * 0.5 }
        placed-notes.at(i - 1).ny = prev.ny - shift-up
        placed-notes.at(i).ny = curr.ny + (overlap - shift-up)
      }
    }

    let notes-bot = if placed-notes.len() > 0 {
      let last = placed-notes.at(placed-notes.len() - 1)
      last.ny + last.nh
    } else {
      0pt
    }
    let total-h = if notes-bot > cy { notes-bot } else { cy }

    block(width: total-w, height: total-h, breakable: false, {
      for cb in card-bounds {
        place(
          top + left,
          dx: 0pt,
          dy: cb.top,
          rect(
            width: card-w,
            height: cb.bot - cb.top,
            fill: luma(248),
            stroke: none,
            radius: 4pt,
          ),
        )
        if cb.has-title {
          place(
            top + left,
            dx: 0pt,
            dy: cb.top,
            block(
              width: card-w,
              height: title-h,
              radius: (top: 4pt),
              fill: rgb("#F1F5F9"),
              inset: (x: 8pt),
              align(
                left + horizon,
                text(size: 8.2pt, weight: "bold", fill: rgb("#334155"), cb.title),
              ),
            ),
          )
          place(
            top + left,
            dx: 0pt,
            dy: cb.top + title-h,
            line(start: (0pt, 0pt), end: (card-w, 0pt), stroke: 0.6pt + rgb("#CBD5E1")),
          )
        }
      }

      for item in seg-items {
        place(top + left, dx: item.x, dy: item.y, item.elem)
      }

      for cb in card-bounds {
        place(
          top + left,
          dx: 0pt,
          dy: cb.top,
          rect(
            width: card-w,
            height: cb.bot - cb.top,
            fill: none,
            stroke: 0.7pt + rgb("#CBD5E1"),
            radius: 4pt,
          ),
        )
      }

      if down-link != none and card-bounds.len() >= 2 {
        draw-down-arrow(
          card-w * 0.36,
          card-bounds.at(0).bot + 1.5pt,
          card-bounds.at(1).top - 1.5pt,
          rgb("#1D4ED8"),
          down-link,
        )
      }

      for pn in placed-notes {
        place(top + left, dx: note-x, dy: pn.ny, pn.note-elem)
        let margin-y = 7pt
        let target-y = if pn.anchor-y >= pn.ny + margin-y and pn.anchor-y <= pn.ny + pn.nh - margin-y {
          pn.anchor-y
        } else {
          pn.ny + pn.nh * 0.5
        }
        draw-callout-arrow(pad-x + seg-w, pn.anchor-y, note-x, target-y, pn.color)
      }
    })
  }
}


Micro Pass 框架旨在为 RTLIL 逻辑化简提供一套轻量级、易调度、可扩展的支撑体系，使优化 Pass 的开发与维护更加高效。

*轻量级。* 在代码形态上，每个 Micro Pass 都是基于 RTLIL 的 C++ 函数，既没有繁琐的抽象封装，也没有重新设计中间表示，避免了增加额外开发复杂度和性能开销（@fig-micro-lightweight）。在分析与代价评估上，基础设施不使用高开销的外部求解器（如 SAT），在收益评估中也不引入复杂的全局代价估算，而是直接基于局部 RTLIL 完成轻量级推导与收益估计，使其面对大规模复杂电路依然保持高效。必要时，开发者也可针对特定变换自行实现专门的代价评估逻辑，而无需修改框架。

*易调度。* 框架让 Micro Pass 在普通 Pass 内部通过代码显式调用，调整 Micro Pass 的执行次序只需改动数行代码。如@fig-micro-schedule 所示，整个综合流程形成了“普通 Pass + Micro Pass”的*双层调度结构*：外层在综合过程中统筹各个普通 Pass 的顺序，内层在普通 Pass 内部编排 Micro Pass 的次序。这种分层设计既避免了引入十余种 Micro Pass 带来巨大调度负担，又免去了 Pass 间反复销毁、重建数据结构的开销，充分释放多步协同优化的综合效果上限的同时保证可用的运行效率。

#figure(
  kind: image,
  caption: [Micro Pass 代码结构剖析],
  render-annotated-cards((
    (
      title: [opt_pmux_state.cc],
      segments: (
        (plain: "bool replace_decode(Cell *cell) {"),
        (
          code: (
            "  if (!index.editable(cell))",
            "    return false;",
            "  auto hit = match_onehot_decode(index, cell);",
            "  if (!hit) return false;",
          ).join("\n"),
          border: rgb("#1D4ED8"),
          fill: rgb("#EFF6FF"),
          text-color: rgb("#1E3A8A"),
          tag: [Micro Pass 自身功能],
          desc: [读取 RTLIL 局部结构与索引，仅编写 4 行识别电路结构的代码。],
        ),
        (
          code: (
            "  PmuxRewrite rewrite(module, index, \"onehot\");",
            "  rewrite.connect(cell->getPort(ID::Y), hit->bit);",
            "  rewrite.find_removable({cell});",
            "  if (!rewrite.validate()) return false;",
            "  rewrite.commit();",
          ).join("\n"),
          border: rgb("#0F766E"),
          fill: rgb("#F0FDFA"),
          text-color: rgb("#134E4A"),
          tag: [直接调用基础设施层 API],
          desc: [调用 `PmuxRewrite` 完成改写缓存、边界判定、组合环路检查与提交。],
        ),
        (plain: ("  return true;", "}").join("\n")),
      ),
    ),
  )),
) <fig-micro-lightweight>


#figure(
  kind: image,
  caption: [“普通 Pass + Micro Pass”双层调度结构],
  render-annotated-cards(
    down-link: [展开 opt_pmux_factor.cc],
    (
      (
        title: [synth_intel.cc],
        segments: (
          (plain: ("run(\"opt_pmux_state\");", "run(\"opt_reduce\");").join("\n")),
          (
            code: (
              "run(\"opt_pmux_context\");",
              "run(\"opt_pmux_arith\");",
              "run(\"opt_pmux_factor\");",
              "run(\"opt_pmux_state\");",
            ).join("\n"),
            border: rgb("#1D4ED8"),
            fill: rgb("#EFF6FF"),
            text-color: rgb("#1E3A8A"),
            tag: [外层调度（普通 Pass 级）],
            desc: [前置化简完成后再次调用 `opt_pmux_state` 仅需增加一行。],
          ),
          (plain: ("run(\"opt_pmux_rel\");", "run(\"opt_pmux_select\");").join("\n")),
        ),
      ),
      (
        title: [opt_pmux_factor.cc],
        segments: (
          (
            plain: (
              "pmux_run_pass(design, \"opt_pmux_factor\", header,",
              "  [](Module *module) {",
            ).join("\n"),
          ),
          (
            code: "    PmuxCoarseIndex index(module);",
            border: rgb("#0F766E"),
            fill: rgb("#F0FDFA"),
            text-color: rgb("#134E4A"),
            tag: [调用基础设施层 API],
            desc: [统一构建 `PmuxCoarseIndex` 并同步变更，不用重复构建。],
          ),
          (
            code: (
              "    int rewrites = factor_local_choices(index);",
              "    rewrites += factor_joint_choices(index);",
              "    return rewrites + factor_reductions(index);",
            ).join("\n"),
            border: rgb("#1D4ED8"),
            fill: rgb("#EFF6FF"),
            text-color: rgb("#1E3A8A"),
            tag: [内层调度（Micro Pass 级）],
            desc: [普通 Pass 内 Micro Pass 共享同一份 `index`，调整 Micro Pass 次序只需交换代码行。],
          ),
          (plain: "  });"),
        ),
      ),
    ),
  ),
) <fig-micro-schedule>




*可扩展。* 基础设施层直接建立在原生 RTLIL 之上，不与特定的电路结构绑定。无论是围绕 PMUX 单元继续补充新的化简手段，还是面向算术运算、比较器、DFF 等其他类型的 RTLIL 单元，都可以直接统一在 Micro Pass 框架下完成开发与集成。

== 代码复用分析

#let render-micro-metrics() = {
  show raw.where(block: false): it => text(
    font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"),
    it.text,
  )
  set par(first-line-indent: 0em, justify: false, leading: 0.36em, spacing: 0.25em)

  let c-ink = rgb("#0F172A")
  let c-axis = luma(50)
  let c-grid = luma(228)
  let c-slate-dark = rgb("#334155")
  let c-slate-mid = rgb("#64748B")
  let c-slate-border = rgb("#CBD5E1")
  let c-slate-bg = rgb("#F1F5F9")

  let c-blue = rgb("#1D4ED8")
  let c-blue-ink = rgb("#1E3A8A")
  let c-blue-bg = rgb("#EFF6FF")

  let c-teal = rgb("#0F766E")
  let c-teal-ink = rgb("#134E4A")
  let c-teal-bg = rgb("#F0FDFA")

  let draw-seg(x1, y1, x2, y2, stroke-style) = {
    let min-x = if x1 <= x2 { x1 } else { x2 }
    let min-y = if y1 <= y2 { y1 } else { y2 }
    place(
      top + left,
      dx: min-x,
      dy: min-y,
      line(
        start: (x1 - min-x, y1 - min-y),
        end: (x2 - min-x, y2 - min-y),
        stroke: stroke-style,
      ),
    )
  }

  let draw-bi-h-arrow(x1, x2, y, color) = {
    let hl = 3.2pt
    let hh = 1.7pt
    draw-seg(x1 + hl - 0.4pt, y, x2 - hl + 0.4pt, y, 0.8pt + color)
    place(
      top + left,
      dx: x1,
      dy: y - hh,
      polygon(fill: color, stroke: none, (0pt, hh), (hl, 0pt), (hl, hh * 2)),
    )
    place(
      top + left,
      dx: x2 - hl,
      dy: y - hh,
      polygon(fill: color, stroke: none, (0pt, 0pt), (hl, hh), (0pt, hh * 2)),
    )
  }

  block(width: 100%, above: 0.3em, below: 0.2em, breakable: false, {
    align(center, block(width: 459pt, height: 158pt, breakable: false, {
      // ================= (a) 全局代码规模与索引构建开销 =================
      let lw = 214pt
      let bx = 40pt
      let bw = 138pt
      let rx = bx + bw

      // 上半面板标题与图例
      place(
        top + left,
        dx: 0pt,
        dy: 2pt,
        block(
          width: lw,
          height: 12pt,
          grid(
            columns: (auto, 1fr),
            align: (left + horizon, right + horizon),
            text(size: 7.2pt, weight: "bold", fill: c-ink)[总体代码规模 (行)],
            grid(
              columns: (auto, auto, auto),
              gutter: 5pt,
              align: center + horizon,
              grid(
                columns: (auto, auto),
                gutter: 2.2pt,
                align: center + horizon,
                rect(width: 6.5pt, height: 4.8pt, radius: 1pt, fill: c-blue, stroke: none),
                text(size: 6.1pt, fill: c-slate-dark)[优化逻辑],
              ),
              grid(
                columns: (auto, auto),
                gutter: 2.2pt,
                align: center + horizon,
                rect(width: 6.5pt, height: 4.8pt, radius: 1pt, fill: c-teal, stroke: none),
                text(size: 6.1pt, fill: c-slate-dark)[共享设施],
              ),
              grid(
                columns: (auto, auto),
                gutter: 2.2pt,
                align: center + horizon,
                rect(
                  width: 6.5pt,
                  height: 4.8pt,
                  radius: 1pt,
                  fill: c-slate-bg,
                  stroke: (paint: c-slate-mid, thickness: 0.6pt, dash: (1.8pt, 1.2pt)),
                ),
                text(size: 6.1pt, fill: c-slate-dark)[重复实现],
              ),
            ),
          ),
        ),
      )

      let w-opt = bw * (4371.0 / 10497.0)
      let w-inf = bw * (1346.0 / 10497.0)
      let w-dup = bw - w-opt
      let bh = 15.5pt

      // 第 1 条：独立实现
      let y1 = 20pt
      place(
        top + left,
        dx: 0pt,
        dy: y1,
        block(width: 36pt, height: bh, align(right + horizon, text(size: 6.6pt, fill: c-slate-dark)[独立实现])),
      )
      place(
        top + left,
        dx: bx,
        dy: y1,
        block(
          width: w-opt,
          height: bh,
          radius: (left: 2pt),
          fill: c-blue,
          align(center + horizon, text(size: 6.3pt, weight: "bold", fill: white)[4,371]),
        ),
      )
      place(
        top + left,
        dx: bx + w-opt,
        dy: y1,
        block(
          width: w-dup,
          height: bh,
          radius: (right: 2pt),
          fill: c-slate-bg,
          stroke: (paint: c-slate-mid, thickness: 0.7pt, dash: (2.6pt, 1.8pt)),
          align(center + horizon, text(size: 6.2pt, fill: c-slate-dark)[重复 6,126]),
        ),
      )
      place(
        top + left,
        dx: rx + 3.5pt,
        dy: y1,
        block(width: 32pt, height: bh, align(left + horizon, text(size: 6.6pt, fill: c-slate-dark)[10,497])),
      )

      // 第 2 条：本文框架
      let y2 = 42pt
      place(
        top + left,
        dx: 0pt,
        dy: y2,
        block(width: 36pt, height: bh, align(right + horizon, text(size: 6.6pt, weight: "bold", fill: c-ink)[本文框架])),
      )
      place(
        top + left,
        dx: bx,
        dy: y2,
        block(
          width: w-opt,
          height: bh,
          radius: (left: 2pt),
          fill: c-blue,
          align(center + horizon, text(size: 6.3pt, weight: "bold", fill: white)[4,371]),
        ),
      )
      place(
        top + left,
        dx: bx + w-opt,
        dy: y2,
        block(
          width: w-inf,
          height: bh,
          radius: (right: 2pt),
          fill: c-teal,
        ),
      )
      let x-frame-end = bx + w-opt + w-inf
      draw-seg(rx, y1 + bh, rx, y2 + bh, (paint: luma(165), thickness: 0.6pt, dash: (2.2pt, 1.6pt)))
      draw-bi-h-arrow(x-frame-end + 1.8pt, rx - 1.5pt, y2 + bh * 0.5, c-teal)
      let span1 = rx - x-frame-end
      place(
        top + left,
        dx: x-frame-end + (span1 - 32pt) * 0.5,
        dy: y2 + 2.5pt,
        block(
          width: 32pt,
          height: 10.5pt,
          radius: 2pt,
          fill: white,
          align(center + horizon, text(size: 6.3pt, weight: "bold", fill: c-teal-ink)[-45.54%]),
        ),
      )
      place(
        top + left,
        dx: rx + 3.5pt,
        dy: y2,
        block(width: 32pt, height: bh, align(left + horizon, text(size: 6.7pt, weight: "bold", fill: c-ink)[5,717])),
      )

      // 分隔细线
      draw-seg(0pt, 68pt, lw, 68pt, 0.5pt + luma(225))

      // 下半面板：模块索引构建次数
      place(
        top + left,
        dx: 0pt,
        dy: 75pt,
        block(
          width: lw,
          height: 12pt,
          grid(
            columns: (auto, 1fr),
            align: (left + horizon, right + horizon),
            text(size: 7.2pt, weight: "bold", fill: c-ink)[单模块索引构建 (次)],
            grid(
              columns: (auto, auto),
              gutter: 6pt,
              align: center + horizon,
              grid(
                columns: (auto, auto),
                gutter: 2.2pt,
                align: center + horizon,
                rect(width: 6.5pt, height: 4.8pt, radius: 1pt, fill: c-teal, stroke: none),
                text(size: 6.1pt, fill: c-slate-dark)[全量构建],
              ),
              grid(
                columns: (auto, auto),
                gutter: 2.2pt,
                align: center + horizon,
                rect(
                  width: 6.5pt,
                  height: 4.8pt,
                  radius: 1pt,
                  fill: c-slate-bg,
                  stroke: (paint: c-slate-mid, thickness: 0.6pt, dash: (1.8pt, 1.2pt)),
                ),
                text(size: 6.1pt, fill: c-slate-dark)[重复构建],
              ),
            ),
          ),
        ),
      )

      let y3 = 93pt
      place(
        top + left,
        dx: 0pt,
        dy: y3,
        block(width: 36pt, height: bh, align(right + horizon, text(size: 6.6pt, fill: c-slate-dark)[独立构建])),
      )
      place(
        top + left,
        dx: bx,
        dy: y3,
        block(
          width: bw,
          height: bh,
          radius: 2pt,
          fill: c-slate-bg,
          stroke: (paint: c-slate-mid, thickness: 0.7pt, dash: (2.6pt, 1.8pt)),
          align(center + horizon, text(size: 6.2pt, fill: c-slate-dark)[各自构建]),
        ),
      )
      place(
        top + left,
        dx: rx + 3.5pt,
        dy: y3,
        block(width: 32pt, height: bh, align(left + horizon, text(size: 6.6pt, fill: c-slate-dark)[20 次])),
      )

      let y4 = 115pt
      let w-idx = bw * (8.0 / 20.0)
      place(
        top + left,
        dx: 0pt,
        dy: y4,
        block(width: 36pt, height: bh, align(right + horizon, text(size: 6.6pt, weight: "bold", fill: c-ink)[双层调度])),
      )
      place(
        top + left,
        dx: bx,
        dy: y4,
        block(
          width: w-idx,
          height: bh,
          radius: 2pt,
          fill: c-teal,
          align(center + horizon, text(size: 6.2pt, weight: "bold", fill: white)[共享索引]),
        ),
      )
      let x-idx-end = bx + w-idx
      draw-seg(rx, y3 + bh, rx, y4 + bh, (paint: luma(165), thickness: 0.6pt, dash: (2.2pt, 1.6pt)))
      draw-bi-h-arrow(x-idx-end + 1.8pt, rx - 1.5pt, y4 + bh * 0.5, c-teal)
      let span2 = rx - x-idx-end
      place(
        top + left,
        dx: x-idx-end + (span2 - 52pt) * 0.5,
        dy: y4 + 2.5pt,
        block(
          width: 52pt,
          height: 10.5pt,
          radius: 2pt,
          fill: white,
          align(center + horizon, text(size: 7pt, weight: "bold", fill: c-teal-ink)[-60.00%]),
        ),
      )
      place(
        top + left,
        dx: rx + 3.5pt,
        dy: y4,
        block(width: 32pt, height: bh, align(left + horizon, text(size: 6.7pt, weight: "bold", fill: c-ink)[8 次])),
      )

      place(
        top + left,
        dx: 0pt,
        dy: 145pt,
        block(
          width: lw,
          height: 12pt,
          align(center + horizon, text(size: 8.5pt, fill: c-ink)[(a) 代码规模对比与索引构建开销]),
        ),
      )

      // ================= (b) 单项优化代码规模对比 =================
      let px = 290pt
      let py = 6pt
      let pw = 161pt
      let ph = 114pt

      for xv in (0, 250, 500, 750, 1000) {
        let sx = px + pw * (xv / 1000.0)
        if xv > 0 and xv < 1000 {
          draw-seg(sx, py, sx, py + ph, 0.45pt + c-grid)
        }
        draw-seg(sx, py + ph - 2.8pt, sx, py + ph, 0.6pt + c-axis)
        draw-seg(sx, py, sx, py + 2.8pt, 0.6pt + c-axis)
        place(
          top + left,
          dx: sx - 14pt,
          dy: py + ph + 2.5pt,
          block(
            width: 28pt,
            height: 9pt,
            align(center + top, text(size: 6.5pt, fill: luma(45), str(xv))),
          ),
        )
      }

      for xv in (125, 375, 625, 875) {
        let sx = px + pw * (xv / 1000.0)
        draw-seg(sx, py + ph - 1.5pt, sx, py + ph, 0.45pt + luma(100))
        draw-seg(sx, py, sx, py + 1.5pt, 0.45pt + luma(100))
      }

      let bars = (
        (label: [`pmux2shiftx`], val: 854, ours: false),
        (label: [`opt_reduce`], val: 668, ours: false),
        (label: [`opt_muxtree`], val: 643, ours: false),
        (label: [`opt_share`], val: 575, ours: false),
        (label: [*Micro Pass 均值*], val: 273, ours: true),
      )

      for bi in range(bars.len()) {
        let item = bars.at(bi)
        let cy = py + 13pt + 22pt * bi
        let bar-h = 12pt
        let bar-w = pw * (item.val / 1000.0)
        place(
          top + left,
          dx: 224pt,
          dy: cy - bar-h * 0.5,
          block(
            width: 62pt,
            height: bar-h,
            align(
              right + horizon,
              text(
                size: 6.6pt,
                fill: if item.ours { c-blue-ink } else { c-slate-dark },
                item.label,
              ),
            ),
          ),
        )
        place(
          top + left,
          dx: px,
          dy: cy - bar-h * 0.5,
          rect(
            width: bar-w,
            height: bar-h,
            radius: (right: 2pt),
            fill: if item.ours { c-blue } else { rgb("#CBD5E199") },
            stroke: if item.ours { 0.75pt + c-blue-ink } else { 0.65pt + c-slate-mid },
          ),
        )
        place(
          top + left,
          dx: px + bar-w + 3.5pt,
          dy: cy - bar-h * 0.5,
          block(
            width: 24pt,
            height: bar-h,
            align(
              left + horizon,
              text(
                size: 6.5pt,
                weight: if item.ours { "bold" } else { "regular" },
                fill: if item.ours { c-blue-ink } else { c-slate-dark },
                str(item.val),
              ),
            ),
          ),
        )
      }


      place(
        top + left,
        dx: px,
        dy: py,
        rect(width: pw, height: ph, fill: none, stroke: 0.7pt + c-axis),
      )

      place(
        top + left,
        dx: px,
        dy: 131pt,
        block(
          width: pw,
          height: 11pt,
          align(center + horizon, text(size: 7.0pt, fill: c-ink)[代码行数 (LoC)]),
        ),
      )

      place(
        top + left,
        dx: 228pt,
        dy: 145pt,
        block(
          width: 231pt,
          height: 12pt,
          align(center + horizon, text(size: 8.5pt, fill: c-ink)[(b) 单项优化代码规模对比]),
        ),
      )
    }))
  })
}

为评估框架的实际作用，本文统计了基础设施层与优化方法层的源码构成及复用关系。如@tab-infra-reuse 所示，基础设施层包含 5 个头文件，共 1,346 行 C++ 代码；优化方法层的 6 个专用 Pass 共 4,371 行代码，实现 16 项 Micro Pass。借助基础设施层的统一封装，上层优化代码中没有一处需要手动维护 `SigMap`、清理死逻辑及检测组合环路。

#[
  #show table: set text(size: 9pt)
  #show raw.where(block: false): it => text(
    font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"),
    size: 0.92em,
    it.text,
  )
  #let hit = box(baseline: 15%, circle(radius: 2.8pt, fill: rgb("#0F766E"), stroke: none))
  #let miss = box(baseline: 15%, circle(radius: 2.4pt, fill: none, stroke: 0.65pt + rgb("#CBD5E1")))
  #figure(
    caption: [基础设施层复用情况],
    table(
      columns: (1.22fr,  0.56fr, 0.52fr, 0.52fr, 0.52fr, 0.52fr, 0.52fr, 0.52fr, 0.62fr),
      stroke: none,
      align: (
        left + horizon,
        center + horizon,
        center + horizon,
        center + horizon,
        center + horizon,
        center + horizon,
        center + horizon,
        center + horizon,
        center + horizon,
      ),
      inset: (x: 3.5pt, y: 4.5pt),
      table.header(
        table.hline(stroke: 1pt),
        table.cell(rowspan: 2, align: center + horizon)[*基础设施模块*],
        table.cell(rowspan: 2, align: center + horizon)[*行数*],
        table.cell(colspan: 6, align: center + horizon)[*专用优化 Pass*],
        table.cell(rowspan: 2, align: center + horizon)[*复用率*],
        table.hline(start: 2, end: 9, stroke: 0.5pt),
        [`context`], [`factor`], [`arith`], [`state`], [`rel`], [`select`],
        table.hline(stroke: 0.75pt),
      ),
      [`pmux_common`],  [146], hit, hit, hit, hit, hit, hit, [*6/6*],
      [`PmuxCoarseIndex`],  [377], hit, hit, hit, hit, hit, hit, [*6/6*],
      [`PmuxRewrite`],  [173], hit, hit, hit, hit, hit, hit, [*6/6*],
      [`PmuxEncoding`],  [351], miss, miss, miss, hit, hit, hit, [3/6],
      [`PmuxSelectTree`], [299], miss, miss, miss, hit, hit, hit, [3/6],
      [*基础设施合计*], [*1,346*],
      table.hline(stroke: 1pt),
    ),
  ) <tab-infra-reuse>
]

若 6 个专用 Pass 各自实现所需的底层支撑逻辑，总代码量将达到 10,497 行；基于 Micro Pass 框架实现后总代码量为 5,717 行，省去 4,780 行重复代码（缩减 *45.54%*）。同时，一项 Micro Pass 平均仅需 *273 行*代码，专注于电路结构识别与新逻辑构造，较 Yosys 原生 Pass（平均 685 行）缩减 *60.12%*。在综合流程的 `coarse` 阶段，外层 8 次普通 Pass 共调用 20 次 Micro Pass；由于同一普通 Pass 内共享 `PmuxCoarseIndex` 并同步，索引构建由 20 次降至 *8 次*，省去了 *60%* 的重复构建与销毁开销。

#figure(
  kind: image,
  caption: [Micro Pass 框架实际效果],
  render-micro-metrics(),
) <fig-micro-benefit>

= 优化手段

本章叙述我们基于 Micro Pass 框架设计并实现的 PMUX 专用优化手段。

== 分支内部化简

当 `$pmux` 的某条数据分支被选中时，它对应的分支条件必然成立。但原版流程没有利用这一信息，导致分支内部许多已经确定的比较、减法和选择逻辑并没有得到消除。

#figure(
  image("figures/fig3_opt_pmux_context.svg", width: 85%),
  caption: [分支内部化简前后对比],
) <fig-context>

`opt_pmux_context` 直接将各分支的分支条件代入对应分支内部进行化简（@fig-context）：消去比较器、减法器和异或门中已知相等的部分，并折叠结果已定的逻辑运算与选择器。

== 公共运算提取

`$pmux` 的不同分支常对同一信号重复做相同的逻辑运算，多 bit `$pmux` 的输出端也常直接连着单 bit 归约运算。原版 `opt_share` 只看单个选择器，且严格要求被提取的单元不能连向其他电路，一旦中间信号被多处共用就无法提取。

#figure(
  image("figures/fig4_opt_pmux_factor.svg", width: 85%),
  caption: [公共运算提取前后对比],
) <fig-factor>

`opt_pmux_factor` 放宽了限制，只要改写后能减少单元开销就允许调整运算与 `$pmux` 的位置（@fig-factor）：一方面把单选择器各分支共有的按位运算、嵌套选择提取到输出端外侧，并联合受同一选择信号控制的多个 `$pmux` 批量复用公共逻辑门；另一方面把多 bit `$pmux` 输出端的单 bit 归约前移到各分支内部，将多 bit 选择压缩为单 bit 选择。

== 算术优化

位于加减法、比较或取模运算中间的 `$pmux` 会挡住常规的算术化简，迫使每条分支各自保留完整的多 bit 加法器、减法器或比较器，经 `techmap` 展开后会产生多条重复的进位链。

#figure(
  image("figures/fig5_opt_pmux_arith.svg", width: 85%),
  caption: [算术优化前后对比],
) <fig-arith>

`opt_pmux_arith` 在各分支条件互斥的前提下，跨过 `$pmux` 化简算术电路（@fig-arith）：提取加减链中的公共运算项、只对有差异的位做窄位宽选择，或将多分支缺项累加改写为总和减去当前排除项，同时完成比较极值与同余取模等算术化简。

== 状态与寄存器优化

状态机电路中，许多状态寄存器始终保持 `one-hot` 编码，用多 bit 的比较器去判断单个状态并不必要；同时，不少电路为不同状态分别设一组 DFFE 采样数据，再在输出端用 `$pmux` 按状态进行选择，占用了更多触发器和选择器。

#figure(
  image("figures/fig6_opt_pmux_state.svg", width: 85%),
  caption: [状态与寄存器优化前后对比],
) <fig-state>

`opt_pmux_state` 结合状态寄存器特性同时精简控制与采样电路（@fig-state）：确认状态寄存器保持 `one-hot` 编码后，直接把多 bit 状态比较换成单根状态位连线；确认各组 DFFE 的写使能与输出选择按状态对应、且合并能减少触发器总位数后，把多组寄存器合并为单组寄存器，并将数据选择前移到寄存器输入端。

== 输出共享

同一组控制信号驱动的多个 `$pmux`，各通道输出经常相等、相反、相差固定异或信号，或者在某个控制位翻转时整体互换。但上游译码写法不同或分支中的局部运算往往掩盖了这种联系，使默认流程为每个通道单独保留一套选择电路。

#figure(
  image("figures/fig7_opt_pmux_rel.svg", width: 85%),
  caption: [输出共享前后对比],
) <fig-rel>

`opt_pmux_rel` 横向比对并行 `$pmux` 各输出位在不同控制编码下的取值关系（@fig-rel）：对满足上述关系且共享后能减少单元开销的通道，删掉重复的选择电路，直接复用基准通道输出并在末端通过简单逻辑或二选一选择器恢复目标信号。

== 选择结构重建

`$pmux` 所构成的选择逻辑中，往往并不是所有的选择位都是必须的，存在着冗余的选择位；而且上游译码电路与 `$pmux` 分开实现，既无法让不同输出位共享中间节点，也不利于后端映射。

#figure(
  image("figures/fig8_opt_pmux_select.svg", width: 85%),
  caption: [选择结构重建前后对比],
) <fig-select>

`opt_pmux_select` 负责清理并重建选择结构（@fig-select）：首先合并外层嵌套选择逻辑并剔除各输出位上冗余的控制信号，进而将仅供当前 `$pmux` 使用的译码电路拆开，重新构建为共享中间节点的选择树。

= 综合流程

#let flow-h-arrow(x1, x2, y, color) = {
  let head-len = 4.2pt
  let head-half = 2.0pt
  place(
    top + left,
    dx: x1,
    dy: y,
    line(start: (0pt, 0pt), end: (x2 - x1 - head-len + 0.6pt, 0pt), stroke: 1.0pt + color),
  )
  place(
    top + left,
    dx: x2 - head-len,
    dy: y - head-half,
    polygon(fill: color, stroke: none, (0pt, 0pt), (head-len, head-half), (0pt, head-half * 2)),
  )
}

#let flow-v-arrow(x, y1, y2, color) = {
  let span = y2 - y1
  let head-len = if span < 6pt { 3.0pt } else { 4.4pt }
  let head-half = if span < 6pt { 1.7pt } else { 2.1pt }
  place(
    top + left,
    dx: x,
    dy: y1,
    line(start: (0pt, 0pt), end: (0pt, span - head-len + 0.5pt), stroke: 0.95pt + color),
  )
  place(
    top + left,
    dx: x - head-half,
    dy: y2 - head-len,
    polygon(fill: color, stroke: none, (0pt, 0pt), (head-half * 2, 0pt), (head-half, head-len)),
  )
}

#let flow-zoom-trapezoid(xt1, xt2, yt, xb1, xb2, yb, stroke-color, fill-color) = {
  let h = yb - yt
  place(
    top + left,
    dx: xb1,
    dy: yt,
    polygon(
      fill: fill-color,
      stroke: none,
      (xt1 - xb1, 0pt),
      (xt2 - xb1, 0pt),
      (xb2 - xb1, h),
      (0pt, h),
    ),
  )
  place(
    top + left,
    dx: xb1,
    dy: yt,
    line(
      start: (xt1 - xb1, 0pt),
      end: (0pt, h),
      stroke: (paint: stroke-color, thickness: 0.95pt, dash: (3.5pt, 2.2pt)),
    ),
  )
  place(
    top + left,
    dx: xt2,
    dy: yt,
    line(
      start: (0pt, 0pt),
      end: (xb2 - xt2, h),
      stroke: (paint: stroke-color, thickness: 0.95pt, dash: (3.5pt, 2.2pt)),
    ),
  )
}

#let flow-pillar(y, h, fill-color, lines) = {
  place(
    top + left,
    dx: 0pt,
    dy: y,
    block(
      width: 22pt,
      height: h,
      radius: 4pt,
      fill: fill-color,
      inset: (x: 1pt, y: 2pt),
      align(
        center + horizon,
        text(size: 7.4pt, weight: "bold", fill: white, lines.join("\n")),
      ),
    ),
  )
}

#let render-synth-flow() = {
  show raw.where(block: false): it => text(
    font: ("DejaVu Sans Mono"),
    it.text,
  )
  set par(first-line-indent: 0em, justify: false, leading: 0.36em, spacing: 0.3em)

  let c-slate-border = rgb("#CBD5E1")
  let c-slate-bg = rgb("#F8FAFC")
  let c-slate-dark = rgb("#334155")
  let c-ink = rgb("#0F172A")

  let c-blue = rgb("#1D4ED8")
  let c-blue-deep = rgb("#1E40AF")
  let c-blue-bg = rgb("#EFF6FF")
  let c-blue-soft = rgb("#DBEAFE")
  let c-blue-ink = rgb("#1E3A8A")

  let c-teal = rgb("#0F766E")
  let c-teal-bg = rgb("#F0FDFA")
  let c-teal-soft = rgb("#CCFBF1")
  let c-teal-ink = rgb("#134E4A")

  align(center, block(width: 459pt, height: 386pt, breakable: false, {
    // 0. 跨层展开投影梯形（底层，严格处于层间过渡带净空区）
    flow-zoom-trapezoid(100pt, 158pt, 44pt, 26pt, 440pt, 64pt, c-blue, rgb("#F0F7FF"))
    flow-zoom-trapezoid(199pt, 279pt, 122pt, 26pt, 440pt, 142pt, c-blue, rgb("#F0F7FF"))

    place(
      top + left,
      dx: 176pt,
      dy: 47.5pt,
      block(
        fill: white,
        inset: (x: 5pt, y: 1.5pt),
        radius: 2pt,
        text(size: 7.2pt, weight: "bold", fill: c-blue-ink)[],
      ),
    )
    place(
      top + left,
      dx: 168pt,
      dy: 125.5pt,
      block(
        fill: white,
        inset: (x: 5pt, y: 1.5pt),
        radius: 2pt,
        text(size: 7.2pt, weight: "bold", fill: c-blue-ink)[],
      ),
    )

    // ================= 第 1 层：synth_intel 全流程总览 (y = 0 .. 44pt) =================
    flow-pillar(0pt, 44pt, c-slate-dark, ("全局", "流程"))
    place(
      top + left,
      dx: 26pt,
      dy: 0pt,
      rect(width: 433pt, height: 44pt, radius: 4pt, fill: c-slate-bg, stroke: 0.7pt + c-slate-border),
    )

    let l1-nodes = (
      (x: 33pt, w: 56pt, kind: "normal", code: [begin], sub:[]),
      (x: 100pt, w: 58pt, kind: "blue", code: [coarse], sub: []),
      (x: 169pt, w: 72pt, kind: "normal", code: [bram / ffram], sub: []),
      (x: 252pt, w: 54pt, kind: "normal", code: [map_ffs], sub: []),
      (x: 317pt, w: 60pt, kind: "teal", code: [ABC9], sub: []),
      (x: 388pt, w: 64pt, kind: "normal", code: [cells / vqm], sub: []),
    )
    for idx in range(l1-nodes.len()) {
      let nd = l1-nodes.at(idx)
      let is-blue = nd.kind == "blue"
      let is-teal = nd.kind == "teal"
      let bg = if is-blue { c-blue-bg } else if is-teal { c-teal-bg } else { white }
      let st = if is-blue {
        (paint: c-blue, thickness: 1.05pt, dash: (3.5pt, 2pt))
      } else if is-teal {
        (paint: c-teal, thickness: 1.05pt, dash: (3.5pt, 2pt))
      } else {
        0.7pt + c-slate-border
      }
      let fg = if is-blue { c-blue-ink } else if is-teal { c-teal-ink } else { c-ink }
      place(
        top + left,
        dx: nd.x,
        dy: 6pt,
        block(
          width: nd.w,
          height: 32pt,
          radius: 3pt,
          fill: bg,
          stroke: st,
          inset: (x: 2pt, y: 2pt),
          align(center + horizon, {
            text(size: 8pt, weight: "bold", fill: fg, nd.code)
          }),
        ),
      )
      if idx + 1 < l1-nodes.len() {
        flow-h-arrow(nd.x + nd.w, l1-nodes.at(idx + 1).x, 22pt, c-slate-dark)
      }
    }
    place(
      top + left,
      dx: 100pt,
      dy: 38pt,
      line(start: (0pt, 0pt), end: (0pt, 6pt), stroke: (paint: c-blue, thickness: 0.95pt, dash: (2.5pt, 1.5pt))),
    )
    place(
      top + left,
      dx: 158pt,
      dy: 38pt,
      line(start: (0pt, 0pt), end: (0pt, 6pt), stroke: (paint: c-blue, thickness: 0.95pt, dash: (2.5pt, 1.5pt))),
    )

    // ================= 第 2 层：Coarse 阶段内部细化 (y = 64 .. 122pt) =================
    flow-pillar(64pt, 58pt, c-blue, ("粗粒", "综合"))
    place(
      top + left,
      dx: 26pt,
      dy: 64pt,
      rect(width: 414pt, height: 58pt, radius: 4pt, fill: c-slate-bg, stroke: 0.9pt + rgb("#93C5FD")),
    )

    let l2-nodes = (
      (
        x: 33pt,
        w: 64pt,
        kind: "normal",
        title: [规范化],
        code: [],
        badge: [],
      ),
      (
        x: 107pt,
        w: 82pt,
        kind: "normal",
        title: [状态机与预清理],
        code: [],
        badge: [],
      ),
      (
        x: 199pt,
        w: 80pt,
        kind: "accent",
        title: [PMUX 专用优化],
        code: [],
        badge: [],
      ),
      (
        x: 289pt,
        w: 68pt,
        kind: "normal",
        title: [比较与算术映射],
        code: [],
        badge: [],
      ),
      (
        x: 367pt,
        w: 66pt,
        kind: "normal",
        title: [存储器粗处理],
        code: [],
        badge: [],
      ),
    )
    for idx in range(l2-nodes.len()) {
      let nd = l2-nodes.at(idx)
      let is-zoom = nd.kind == "zoom"
      let is-acc = nd.kind == "accent"
      let bg = if is-zoom { c-blue-bg } else { white }
      let st = if is-zoom {
        (paint: c-blue, thickness: 1.1pt, dash: (3.5pt, 2pt))
      } else if is-acc {
        0.85pt + c-blue
      } else {
        0.7pt + c-slate-border
      }
      let fg = if is-zoom or is-acc { c-blue-ink } else { c-ink }
      let badge-bg = if is-zoom { c-blue-soft } else if is-acc { c-blue-bg } else { rgb("#F1F5F9") }
      let badge-fg = if is-zoom or is-acc { c-blue-ink } else { c-slate-dark }

      place(
        top + left,
        dx: nd.x,
        dy: 71pt,
        block(
          width: nd.w,
          height: 44pt,
          radius: 3pt,
          fill: bg,
          stroke: st,
          inset: (x: 3pt, y: 3pt),
          align(center + horizon, {
            text(size: 8pt, weight: "bold", fill: fg, nd.title)
            linebreak()
          }),
        ),
      )
      if idx + 1 < l2-nodes.len() {
        flow-h-arrow(nd.x + nd.w, l2-nodes.at(idx + 1).x, 93pt, c-blue)
      }
    }
    place(
      top + left,
      dx: 199pt,
      dy: 115pt,
      line(start: (0pt, 0pt), end: (0pt, 7pt), stroke: (paint: c-blue, thickness: 0.95pt, dash: (2.5pt, 1.5pt))),
    )
    place(
      top + left,
      dx: 279pt,
      dy: 115pt,
      line(start: (0pt, 0pt), end: (0pt, 7pt), stroke: (paint: c-blue, thickness: 0.95pt, dash: (2.5pt, 1.5pt))),
    )

    // ================= 第 3 层：PMUX 专用优化三步流水线 (y = 142 .. 256pt) =================
    flow-pillar(142pt, 114pt, c-blue-deep, ("PMUX", "专用", "优化"))
    place(
      top + left,
      dx: 26pt,
      dy: 142pt,
      rect(width: 414pt, height: 114pt, radius: 4pt, fill: c-slate-bg, stroke: 1.0pt + c-blue),
    )

    let l3-groups = (
      (
        x: 31pt,
        w: 116pt,
        header: [简化控制],
        items: (
          (code: [opt_pmux_state], desc: [], rerun: false),
          (code: [opt_reduce], desc: [], rerun: false),
        ),
      ),
      (
        x: 156pt,
        w: 134pt,
        header: [化简选择器],
        items: (
          (code: [opt_pmux_context], desc: [], rerun: false),
          (code: [opt_pmux_arith], desc: [], rerun: false),
          (code: [opt_pmux_factor], desc: [], rerun: false),
          (code: [opt_pmux_state], desc: [], rerun: false),
        ),
      ),
      (
        x: 299pt,
        w: 136pt,
        header: [共享、重建选择树],
        items: (
          (code: [opt_pmux_rel], desc: [], rerun: false),
          (code: [opt_pmux_select], desc: [], rerun: false),
          (code: [opt_pmux_arith], desc: [], rerun: false),
          (code: [opt_share], desc: [], rerun: false),
        ),
      ),
    )

    for gi in range(l3-groups.len()) {
      let grp = l3-groups.at(gi)
      let gy = 148pt
      let gh = 102pt
      place(
        top + left,
        dx: grp.x,
        dy: gy,
        rect(width: grp.w, height: gh, radius: 3.5pt, fill: white, stroke: none),
      )
      place(
        top + left,
        dx: grp.x,
        dy: gy,
        block(
          width: grp.w,
          height: 16pt,
          radius: (top: 3.5pt),
          fill: c-blue-bg,
          inset: (x: 5pt),
          align(center + horizon, text(size: 7.2pt, weight: "bold", fill: c-blue-ink, grp.header)),
        ),
      )
      place(
        top + left,
        dx: grp.x,
        dy: gy + 16pt,
        line(start: (0pt, 0pt), end: (grp.w, 0pt), stroke: 0.6pt + rgb("#BFDBFE")),
      )

      let items = grp.items
      let item-w = grp.w - 8pt
      let item-h = if items.len() == 2 { 24pt } else { 16.2pt }
      let v-gap = if items.len() == 2 { 10pt } else { 4.2pt }
      let body-h = gh - 16pt
      let content-h = item-h * items.len() + v-gap * (items.len() - 1)
      let start-y = gy + 16pt + (body-h - content-h) * 0.5

      for ii in range(items.len()) {
        let it = items.at(ii)
        let iy = start-y + (item-h + v-gap) * ii
        let ibg = if it.rerun { c-blue-soft } else { c-slate-bg }
        let ist = if it.rerun { 0.85pt + c-blue } else { 0.6pt + c-slate-border }
        let ifg = if it.rerun { c-blue-ink } else { c-ink }

        place(
          top + left,
          dx: grp.x + 4pt,
          dy: iy,
          block(
            width: item-w,
            height: item-h,
            radius: 2.5pt,
            fill: ibg,
            stroke: ist,
            inset: (x: 4pt, y: 1pt),
              align(center + horizon, {
                text(size: 7.2pt, weight: "bold", fill: ifg, it.code)
                linebreak()
                text(size: 6.7pt, fill: c-slate-dark, it.desc)
              })
          ),
        )
        if ii + 1 < items.len() {
          flow-v-arrow(grp.x + grp.w * 0.5, iy + item-h, iy + item-h + v-gap, c-blue)
        }
      }

      place(
        top + left,
        dx: grp.x,
        dy: gy,
        rect(width: grp.w, height: gh, radius: 3.5pt, fill: none, stroke: 0.8pt + rgb("#93C5FD")),
      )

      if gi + 1 < l3-groups.len() {
        flow-h-arrow(grp.x + grp.w, l3-groups.at(gi + 1).x, gy + gh * 0.5, c-blue)
      }
    }

    // ================= 右侧专属无交叉导轨：map_luts -> 第 4 层 =================
    let rail-dot = 1.8pt
    place(
      top + left,
      dx: 347pt - rail-dot,
      dy: 38pt - rail-dot,
      circle(radius: rail-dot, fill: c-teal, stroke: none),
    )
    place(
      top + left,
      dx: 347pt,
      dy: 38pt,
      line(
        start: (0pt, 0pt),
        end: (0pt, 10.5pt),
        stroke: (paint: c-teal, thickness: 1.05pt, dash: (3.5pt, 2pt)),
      ),
    )
    place(
      top + left,
      dx: 347pt,
      dy: 48.5pt,
      line(
        start: (0pt, 0pt),
        end: (104pt, 0pt),
        stroke: (paint: c-teal, thickness: 1.05pt, dash: (3.5pt, 2pt)),
      ),
    )
    place(
      top + left,
      dx: 451pt,
      dy: 48.5pt,
      line(
        start: (0pt, 0pt),
        end: (0pt, 215.5pt),
        stroke: (paint: c-teal, thickness: 1.05pt, dash: (3.5pt, 2pt)),
      ),
    )
    place(
      top + left,
      dx: 412pt,
      dy: 264pt,
      line(
        start: (0pt, 0pt),
        end: (39pt, 0pt),
        stroke: (paint: c-teal, thickness: 1.05pt, dash: (3.5pt, 2pt)),
      ),
    )
    flow-v-arrow(412pt, 264pt, 276pt, c-teal)
    place(
      top + left,
      dx: 222pt,
      dy: 258.5pt,
      block(
        fill: white,
        inset: (x: 5pt, y: 1pt),
        radius: 2pt,
        text(size: 7.2pt, weight: "bold", fill: c-teal-ink)[],
      ),
    )

    // ================= 第 4 层：ABC9 按模块规模分级映射流程 (y = 276 .. 386pt) =================
    flow-pillar(276pt, 110pt, c-teal, ("ABC9", "分级", "映射"))
    place(
      top + left,
      dx: 26pt,
      dy: 276pt,
      rect(width: 433pt, height: 110pt, radius: 4pt, fill: c-slate-bg, stroke: 1.0pt + c-teal),
    )

    // 左侧公共前缀框
    place(
      top + left,
      dx: 33pt,
      dy: 309pt,
      block(
        width: 66pt,
        height: 44pt,
        radius: 3pt,
        fill: white,
        stroke: 0.85pt + c-teal,
        inset: (x: 3pt, y: 3pt),
        align(center + horizon, {
          text(size: 7.3pt, weight: "bold", fill: c-teal-ink)[AIG 压缩]
          linebreak()
          text(size: 6.7pt, fill: c-ink)[&scorr; &sweep]
          linebreak()
          text(size: 6.7pt, fill: c-ink)[&dc2]
        }),
      ),
    )

    // 左分叉干线 (x = 99 .. 117pt, 竖线 x = 107pt, y = 297 / 331 / 365pt)
    place(top + left, dx: 99pt, dy: 331pt, line(start: (0pt, 0pt), end: (8pt, 0pt), stroke: 1.0pt + c-teal))
    place(
      top + left,
      dx: 107pt - 1.7pt,
      dy: 331pt - 1.7pt,
      circle(radius: 1.7pt, fill: c-teal, stroke: none),
    )
    place(top + left, dx: 107pt, dy: 297pt, line(start: (0pt, 0pt), end: (0pt, 68pt), stroke: 1.0pt + c-teal))
    flow-h-arrow(107pt, 117pt, 297pt, c-teal)
    flow-h-arrow(107pt, 117pt, 331pt, c-teal)
    flow-h-arrow(107pt, 117pt, 365pt, c-teal)

    // 中间三条按模块规模分级支路 (x = 117 .. 355pt, w = 238pt, h = 26pt)
    let abc-branches = (
      (
        y: 284pt,
        tier: [中小规模模块],
        script: [&syn2 → &dch -f -r → &if -a (F=1, A=2)],
      ),
      (
        y: 318pt,
        tier: [大规模模块],
        script: [&b → &dch -f -r → &if -a (F=2, A=2) → lutpack (N=2)],
      ),
      (
        y: 352pt,
        tier: [超大规模模块],
        script: [&b → &dch → &if -a (F=4, A=4) → mfs2 + lutpack (N=4)],
      ),
    )
    for br in abc-branches {
      place(
        top + left,
        dx: 117pt,
        dy: br.y,
        rect(width: 238pt, height: 26pt, radius: 3pt, fill: c-teal-bg, stroke: none),
      )
      place(
        top + left,
        dx: 117pt,
        dy: br.y,
        block(
          width: 60pt,
          height: 26pt,
          radius: (left: 3pt),
          fill: c-teal-soft,
          inset: (x: 2pt),
          align(center + horizon, text(size:8pt, weight: "bold", fill: c-teal-ink, br.tier)),
        ),
      )
      place(
        top + left,
        dx: 177pt,
        dy: br.y,
        line(start: (0pt, 0pt), end: (0pt, 26pt), stroke: 0.6pt + c-teal),
      )
      place(
        top + left,
        dx: 177pt,
        dy: br.y,
        block(
          width: 178pt,
          height: 26pt,
          inset: (x: 5pt),
          align(left + horizon, text(size: 7.5pt, fill: c-ink, br.script)),
        ),
      )
      place(
        top + left,
        dx: 117pt,
        dy: br.y,
        rect(width: 238pt, height: 26pt, radius: 3pt, fill: none, stroke: 0.8pt + c-teal),
      )
    }

    // 右汇合干线 (x = 355 .. 373pt, 竖线 x = 363pt)
    place(top + left, dx: 355pt, dy: 297pt, line(start: (0pt, 0pt), end: (8pt, 0pt), stroke: 1.0pt + c-teal))
    place(top + left, dx: 355pt, dy: 331pt, line(start: (0pt, 0pt), end: (8pt, 0pt), stroke: 1.0pt + c-teal))
    place(top + left, dx: 355pt, dy: 365pt, line(start: (0pt, 0pt), end: (8pt, 0pt), stroke: 1.0pt + c-teal))
    place(top + left, dx: 363pt, dy: 297pt, line(start: (0pt, 0pt), end: (0pt, 68pt), stroke: 1.0pt + c-teal))
    place(
      top + left,
      dx: 363pt - 1.7pt,
      dy: 331pt - 1.7pt,
      circle(radius: 1.7pt, fill: c-teal, stroke: none),
    )
    flow-h-arrow(363pt, 373pt, 331pt, c-teal)

    // 右侧公共收尾框
    place(
      top + left,
      dx: 373pt,
      dy: 309pt,
      block(
        width: 79pt,
        height: 44pt,
        radius: 3pt,
        fill: white,
        stroke: 0.85pt + c-teal,
        inset: (x: 3pt, y: 3pt),
        align(center + horizon, {
          text(size: 7.3pt, weight: "bold", fill: c-teal-ink)[写回与清理]
          linebreak()
          text(size: 6.7pt, fill: c-ink)[&save -a; &load]
          linebreak()
          text(size: 6.5pt, fill: c-ink)[opt_pmuxprep -fast]
        }),
      ),
    )
  }))
}

#figure(
  kind: image,
  caption: [优化后的 `synth_intel` 综合流程示意图],
  render-synth-flow(),
) <fig-synth-flow>

整体综合效果、综合效率与 Pass 执行顺序和前后端配合密切相关。为了在减少 LUT 的同时提高运行效率，我们重新设计了 `synth_intel` 在 `coarse` 阶段与后端映射阶段的执行流程（具体流程如@fig-synth-flow 所示）。

== Coarse 阶段

各个 PMUX 专用 Pass 之间有明确的先后依赖。在完成 `wreduce` 与 `peepopt` 基础清理后，我们按“先简化控制、再化简选择器、最后共享、重建选择树”的顺序分三步执行：

*简化状态与控制信号。* 运行 `opt_pmux_state` 与 `opt_reduce`，尝试尽可能早地在 `one-hot` 状态寄存器做化简，并合并 PMUX 单元中条件或数据相同的分支。

*化简单个选择器。* 依次运行 `opt_pmux_context`、`opt_pmux_arith`、`opt_pmux_factor` 与第二轮 `opt_pmux_state`：先进行分支内部化简，再精简算术单元、尝试在逻辑上做共享，最后跑第二轮 `opt_pmux_state` 进一步寻求寄存器合并的优化空间。

*共享与选择树重建。* 运行 `opt_pmux_rel` 来共享 PMUX 单元的输出，运行 `opt_pmux_select` 删除多余控制信号、重建选择树。由于 `$pmux` 拆成二选一选择树后会让部分的算术运算直接相邻，所以运行 `opt_pmux_arith` 继续寻求化简机会；对前期未开启全局共享的中小规模模块，运行 `opt_share` 清理剩余的重复逻辑。

为了进一步提高综合效率，我们额外实现了 `opt_pmuxprep` 来承担原版 `opt` 的功能。`opt_pmuxprep` 在启动 `opt_muxtree`、`opt_reduce`、`opt_share` 与 `opt_dff` 前会先扫描网表，缺少对应目标单元时直接跳过子步骤，不再做多余的反复迭代；同时，流程会根据模块规模动态决定前期是否开启 `-full`。

== 后端化简

前端 `coarse` 阶段的充分化简大幅减少了送入 `techmap` 的高层单元数量，展开后的门级网表比原版小得多。围绕这一变化，我们对后端 `abc9` 映射流程也做了配套调整。

原版 `synth_intel` 对所有设计统一调用固定的默认 `abc9` 脚本，无法兼顾小模块的化简深度与大模块的运行时间。我们根据不同的电路规模使用不同的 `abc9` 脚本：所有模块先通过 `&scorr`、`&sweep` 与 `&dc2` @mishchenko2006dag 清理冗余并压缩 AIG；随后对耗时压力小的中小规模模块，额外运行 `&syn2` 与 `&dch` 构造更多候选结构，再执行面积优先映射（`&if -a`）@mishchenko2007cuts；对大规模与超大规模模块，则改为按规模加大 `&if -a` 的搜索范围与面积恢复轮数，并使用 `lutpack` 重新打包 LUT（超大规模模块在此之前还会运行 `mfs2` @mishchenko2009mfs 进一步化简），从而在不同规模的电路上实现 LUT4 缩减和运行效率的平衡。


= 实验评估

本章评估上述优化工作在综合质量与运行效率上的实际表现，实验平台如@tab-platform 所示。

#[
  #show table: set text(size: 10pt)
  #figure(
    caption: [实验平台信息],
    table(
      columns: (1.2fr, 3fr),
      stroke: none,
      align: center + horizon,
      inset: (x: 0pt, y: 6pt),
      table.hline(stroke: 1pt),
      table.header(
        [*类别*], [*配置*],
      ),
      table.hline(stroke: 0.75pt),
      [OS Version], [Fedora Linux 44 (Workstation Edition)],
      [Linux Kernel], [Linux 7.2.5-200.fc44.x86_64],
      [CPU], [AMD Ryzen 9 9955HX (32) @ 5.46 GHz],
      [Memory], [32GB 5600MT/s],
      [GCC Version], [16.2.1 20260819 (Red Hat 16.2.1-2)],
      [Clang Version], [22.1.8 (Fedora 22.1.8-4.fc44)],
      table.hline(stroke: 1pt),
    ),
  ) <tab-platform>
]

== 实验方法 <sec-method>
实验在 `synth_intel` 综合流程下对比原版 Yosys 与优化后 Yosys，统计映射后的 LUT4 数量、运行时间以及 Peak Memory。

赛事评测用例的原版综合用时集中在 50 ms 至 200 ms 之间。而为了准确评估优化方法的运行效率，实验需要可以分辨 1% 的用时变化。1% 的用时变化对应 0.5 ms 至 2 ms。Yosys 默认日志输出的时间仅精确到 10 ms，无法分辨这一量级的变化；同时处理器动态调频、跨核心调度与温度波动也会带来毫秒级误差，掩盖真实的用时差异。

本文在计时和实验环境上做出改进。计时上，本文直接采集微秒级精度的 Yosys 进程净 CPU 时间。实验环境上，本文利用 `cgroup` 隔离整个 CCD1，Yosys 独占 CCD1、单线程地在单一物理核心上运行；测量时 CPU 工作频率被锁定在 4.0 GHz，静置 60 s 后开始测量，以此减少 L3 缓存竞争、CPU 动态调频、温度波动等因素造成的干扰。

正式记录前本文先运行 2 个预热轮次，随后运行 6 个正式测量轮次，相邻轮次间交换原版与优化版的执行顺序，提高实验数据可重复性。最终用时取 6 个轮次的算术平均值。

为验证上述测量方案的有效性，我们在全部 9 个赛事评测用例上对“是否控制实验环境”与“日志计时 / 微秒计时”进行了四组对照实验，每组连续运行 15 轮，运行时间稳定性结果如@tab-timing-method 所示，完整实验数据与详细分析见@sec-appendix-timing。

#[
  #show table: set text(size: 10pt)
  #figure(
    caption: [不同测量配置下的运行时间稳定性],
    table(
      columns: (1.5fr, 0.85fr, 1.05fr, 1.05fr, 1.1fr, 1.1fr),
      stroke: none,
      align: center + horizon,
      inset: (x: 4pt, y: 4.5pt),
      table.header(
        table.hline(stroke: 1pt),
        table.cell(rowspan: 2)[*测量配置*],
        table.cell(rowspan: 2)[*计时精度*],
        table.cell(colspan: 2)[*单用例平均变异系数*],
        table.cell(colspan: 2)[*总用时变异系数*],
        table.hline(start: 2, stroke: 0.5pt),
        [*原版*], [*优化后*], [*原版*], [*优化后*],
        table.hline(stroke: 0.75pt),
      ),
      [不控制 + 日志计时], [10 ms], [5.05%], [5.95%], [2.74%], [1.74%],
      [控制 + 日志计时], [10 ms], [1.45%], [1.29%], [0.78%], [0.73%],
      [不控制 + 微秒计时], [1 μs], [3.50%], [4.33%], [0.85%], [1.46%],
      [*控制 + 微秒计时*], [*1 μs*], [*1.39%*], [*1.72%*], [*0.47%*], [*0.73%*],
      table.hline(stroke: 1pt),
    ),
  ) <tab-timing-method>
]

实验表明，日志计时无法反映真实存在的运行时间波动，得到的运行时间精度不足。控制实验环境、采用日志计时时，原版与优化后版本各有 6 个用例的 15 轮运行时间完全落在同一个 0.01 s 刻度上（表观变异系数为 0.00%）；而在相同控制条件下，微秒计时测得上述用例的实际标准差介于 0.58 ms 至 2.05 ms 之间，极差介于 1.59 ms 至 7.49 ms 之间。

同时，控制实验环境大幅降低了运行时间波动。在微秒计时下，控制实验环境后，原版与优化后 Yosys 在全部 9 个评测用例上的变异系数均下降，单用例平均变异系数由 3.50% 与 4.33% 降至 1.39% 与 1.72%（平均标准差仅为 1.65 ms 与 1.58 ms），总用时变异系数由 0.85% 与 1.46% 降至 0.47% 与 0.73%，远小于本文报告的综合时间变化幅度，能够满足实验要求。

== 实验数据

#let representative-cases = (
  "avr_case/b05", "avr_case/fru", "avr_case/huffmanEnc", "avr_case/icctl",
  "avr_case/instruction_buffer", "avr_case/pcache", "avr_case/pi_state_machine", "avr_case/unidec",
  "axi_case/axi_burst_splitter_top", "axi_case/axi_burst_unwrap_top", "axi_case/axi_cdc_top",
  "axi_case/axi_delayer_top", "axi_case/axi_dw_converter_top", "axi_case/axi_dw_upsizer_top",
  "axi_case/axi_fifo_top", "axi_case/axi_to_apb_top", "axi_case/axi_xp_top",
  "opencores_case/ac97_top", "opencores_case/pci_bridge32", "opencores_case/spi_top",
)
#let fixed-decimal(value, digits) = {
  let scale = calc.pow(10, digits)
  // 补偿缩放时的浮点误差，使小数中点向上舍入。
  let scaled = int(calc.round(value * scale + 1e-9))
  let fraction = str(calc.rem(scaled, scale))
  str(calc.quo(scaled, scale)) + "." + "0" * (digits - fraction.len()) + fraction
}
#let experiment-row(row, full-name: false) = {
  let name = if full-name { row.case } else { short-case-name(row) }
  (
    if full-name { [#name] } else { [#name] },
    [#row.lut4.original], [*#row.lut4.optimized*],
    [#fixed-decimal(row.cpu_time_s.original, 4)], [*#fixed-decimal(row.cpu_time_s.optimized, 4)*],
    [#fixed-decimal(row.peak_memory_mb.original, 2)], [*#fixed-decimal(row.peak_memory_mb.optimized, 2)*],
  )
}



=== 赛事评测用例

如@tab-contest 所示，在全部 9 个评测用例上，优化后的 Yosys 较原版实现了 *21.29%* 的 LUT4 平均缩减（LUT4 总数由 2427 降至 1884，总体缩减 *22.37%*），运行时间平均下降 *11.12%*，Peak Memory 平均下降 *14.04%*。所有用例的运行时间与 Peak Memory 均下降。所有样例均通过EQY逻辑等价性验证。

#[
  #show table: set text(size: 10pt)
  #figure(
    caption: [赛事评测用例],
    table(
      columns: (0.95fr, 0.95fr, 0.95fr, 1.15fr, 1.15fr, 1.2fr, 1.2fr),
      stroke: none,
      align: (center + horizon, center + horizon, center + horizon, center + horizon,center + horizon, center + horizon, center + horizon),
      inset: (x: 4pt, y: 4.5pt),
      table.header(
        table.hline(stroke: 1pt),
        table.cell(rowspan: 2, align: center + horizon)[用例],
        table.cell(colspan: 2, align: center + horizon)[LUT4],
        table.cell(colspan: 2, align: center + horizon)[运行时间 (s)],
        table.cell(colspan: 2, align: center + horizon)[Peak Memory (MB)],
        table.hline(start: 1, stroke: 0.5pt),
        table.cell(align: center + horizon)[优化前],
        table.cell(align: center + horizon)[优化后],
        table.cell(align: center + horizon)[优化前],
        table.cell(align: center + horizon)[优化后],
        table.cell(align: center + horizon)[优化前],
        table.cell(align: center + horizon)[优化后],
        table.hline(stroke: 0.75pt),
      ),
      ..contest.map(row => experiment-row(row)).flatten(),
      table.hline(stroke: 1pt),
    ),
  ) <tab-contest>
]

=== 真实开源 IP 用例

为评估上述优化方法在实际工程电路上的表现，我们收集了一批开源 RTL 模块，剔除功能重复或结构近似的设计后，筛选出 69 个覆盖不同应用场景的真实模块用于测试，具体来源如下：

- AVR @goel2020avr：Abstractly Verifying Reachability 形式验证工具的开源基准集，涵盖控制状态机与接口模块。

- PULP AXI @kurth2022pulpaxi：由 ETH Zurich 等机构开发的开源高性能 SoC 互连 IP 库，包含总线仲裁、位宽转换与地址译码等模块。

- OpenCores @albrecht2005iwls：开源数字 IP 社区，涵盖通信接口、外设桥接与加解密等通用数字电路。

在全部 69 个开源 RTL 电路上，优化后的 Yosys 实现了 *8.72%* 的 LUT4 平均缩减（LUT4 总数由 66030 降至 57453，总体缩减 *12.99%*），运行时间平均下降 *4.77%*，Peak Memory 平均下降 *10.86%*。所有模块的 Peak Memory 均下降。
#[
  #show table: set text(size: 10pt)
  #figure(
    caption: [各样例集实验数据],
    table(
      columns: (1.2fr, 1fr, 1.2fr, 1.2fr),
      stroke: none,
      align: center + horizon,
      inset: (x: 4pt, y: 4.5pt),
      table.header(
        table.hline(stroke: 1pt),
        [名称], [LUT4 平均缩减率], [Peak Memory 平均缩减], [运行时间平均缩减],
        table.hline(stroke: 0.75pt),
      ),
      ..(
        ("赛事评测集", "official_case/"),
        ("AVR", "avr_case/"),
        ("PULP AXI", "axi_case/"),
        ("OpenCores", "opencores_case/"),
      ).map(((name, prefix)) => {
        let rows = experiment.filter(row => row.case.starts-with(prefix))
        ([#name],) + ("lut4", "peak_memory_mb", "cpu_time_s").map(metric => {
          let reduction = rows.fold(0, (total, row) => {
            let values = row.at(metric)
            total + 100 * (1 - values.optimized / values.original)
          }) / rows.len()
          [#fixed-decimal(reduction, 2)%]
        })
      }).flatten(),
      table.hline(stroke: 1pt),
    ),
  ) <tab-dataset-summary>
]

@tab-opensource 列出了部分代表性开源 RTL 模块的实验结果，完整实验数据见附录@tab-appendix。

#[
  #show table: set text(size: 9.5pt)
  #figure(
    caption: [部分开源 RTL 模块实验效果],
    table(
      columns: (auto, 0.95fr, 0.95fr, 1.15fr, 1.15fr, 1.2fr, 1.2fr),
      stroke: none,
      align: (left + horizon, center + horizon, center + horizon, center + horizon, center + horizon, center + horizon, center + horizon),
      inset: (x: 4pt, y: 3pt),
      table.header(
        table.hline(stroke: 1pt),
        table.cell(rowspan: 2, align: center + horizon)[用例],
        table.cell(colspan: 2, align: center + horizon)[LUT4],
        table.cell(colspan: 2, align: center + horizon)[运行时间 (s)],
        table.cell(colspan: 2, align: center + horizon)[Peak Memory (MB)],
        table.hline(start: 1, stroke: 0.5pt),
        table.cell(align: center + horizon)[优化前],
        table.cell(align: center + horizon)[优化后],
        table.cell(align: center + horizon)[优化前],
        table.cell(align: center + horizon)[优化后],
        table.cell(align: center + horizon)[优化前],
        table.cell(align: center + horizon)[优化后],
        table.hline(stroke: 0.75pt),
      ),
      ..representative-cases.map(name => experiment-row(open-source.find(row => row.case == name))).flatten(),
      table.hline(stroke: 1pt),
    ),
  ) <tab-opensource>
]

== 案例研究

本节选取两个代表性模块，展示各优化 Pass 在真实电路中的协同过程。

*控制密集型模块pi_state_machine*：该模块是一个 32 位输出总线的接口状态机，RTL 代码在三个状态分支内编写了多层嵌套的选择逻辑、判断逻辑。原版流程未能消除嵌套选择与输出位间的重复结构，展开后送入 `abc9` 的网表包含 376 个与门节点和 1066 条连线，映射后占用 76 个 LUT4。优化流程中，`opt_pmux_factor` 首先完成 7 处公共逻辑提取与重复结构合并，`opt_pmux_rel` 随后识别出 32 位输出总线之间的相等关系并完成 5 处输出共享，最后 `opt_pmux_select` 完成 2 处选择结构重建；送入 `abc9` 的网表缩减至 60 个与门节点和 305 条连线，最终仅需 *12* 个 LUT4（缩减 *84.21%*），综合用时下降 *16.07%*。

*数据通路密集型模块axi_dw_upsizer*：该模块用于 AXI 总线的数据位宽转换。优化流程中，`opt_pmux_context` 根据分支条件完成 46 处分支内部化简，`opt_pmux_factor` 完成 29 处公共逻辑外提与共享，`opt_pmux_rel` 与 `opt_pmux_select` 接着完成 6 处复用与 18 处选择结构重建。经过 `coarse` 阶段化简后，送入 `abc9` 的与门节点数由原版的 35111 降至 21153（缩减 39.75%），连线数由 79810 降至 49638；最终映射后的 LUT4 数量由 5030 降至 *3281*（缩减 *34.77%*），综合用时由 8.4806 s 降至 5.6244 s（下降 *33.68%*），Peak Memory 由 333.72 MB 降至 *247.07 MB*。

== 消融实验

为区分前端 `coarse` 阶段化简与后端 `map_luts` 映射各自的贡献，本节设置一组对照：*仅前端优化*保留 `coarse` 阶段所做的优化，将 `map_luts` 阶段恢复为原版默认流程；*仅后端优化*将 `coarse` 阶段恢复为原版默认流程，仅保留后端 `map_luts` 所做的优化。两组配置与完整流程在相同样例集上相对原版 Yosys 的变化如@tab-ablation 所示。完整实验数据见附录@tab-appendix-release-map-luts 与@tab-appendix-current-map-luts。

#[
  #let ablation-front = json("release-map-luts.json").filter(row => not row.case.starts-with("examples/"))
  #let ablation-back = json("current-map-luts.json").filter(row => not row.case.starts-with("examples/"))
  #let avg-change-str(rows, metric) = {
    let change = rows.fold(0.0, (total, row) => {
      let values = row.at(metric)
      total + 100.0 * (values.optimized / values.original - 1.0)
    }) / rows.len()
    let sign = if change > 0.0 { "+" } else { "-" }
    sign + fixed-decimal(calc.abs(change), 2) + "%"
  }
  #let ablation-group-rows(group-name, pred) = {
    let configs = (
      ("仅前端优化", ablation-front.filter(pred), false),
      ("仅后端优化", ablation-back.filter(pred), false),
      ("完整流程", experiment.filter(pred), true),
    )
    configs.enumerate().map(((idx, item)) => {
      let (cfg-name, rows, is-full) = item
      let fmt(val) = if is-full { [*#val*] } else { [#val] }
      let cells = (
        fmt(cfg-name),
        fmt(avg-change-str(rows, "lut4")),
        fmt(avg-change-str(rows, "cpu_time_s")),
        fmt(avg-change-str(rows, "peak_memory_mb")),
      )
      if idx == 0 {
        (table.cell(rowspan: 3, align: center + horizon)[#group-name],) + cells
      } else {
        cells
      }
    }).flatten()
  }
  #show table: set text(size: 10pt)
  #figure(
    caption: [前后端消融实验结果],
    table(
      columns: (1.15fr, 1.05fr, 1.15fr, 1.2fr, 1.35fr),
      stroke: none,
      align: center + horizon,
      inset: (x: 4pt, y: 4.5pt),
      table.header(
        table.hline(stroke: 1pt),
        [样例集], [流程配置], [LUT4 平均变化], [运行时间平均变化], [Peak Memory 平均变化],
        table.hline(stroke: 0.75pt),
      ),
      ..ablation-group-rows("赛事评测集", row => row.case.starts-with("official_case/")),
      table.hline(stroke: 0.5pt + luma(180)),
      ..ablation-group-rows("开源 RTL 模块", row => not row.case.starts-with("official_case/")),
      table.hline(stroke: 1pt),
    ),
  ) <tab-ablation>
]
实验结果表明，前端优化充分压缩了中间电路规模，弥补了后端深度映射的运行开销。单独启用后端优化时，未经高层精简的网表直接进入 `&syn2`、`&dch` 与 `lutpack` 等步骤，使赛事评测集与开源 RTL 模块的平均运行时间分别增加 3.23% 与 2.86%。引入前端优化后，由于大量冗余单元已经被提前移除，同时 `opt_pmuxprep` 减少无效迭代，单独启用前端优化即可使两组样例集的运行时间分别下降 *11.51%* 与 *6.85%*；前后端优化结合后，前端节省的综合时间覆盖了后端脚本的额外开销，使完整流程在进一步减少 LUT4 的同时，仍能将运行时间分别降低 *11.12%* 与 *4.77%*。

同时，前后端化简在面积缩减上相互配合。  `techmap` 提前展开电路，丢失高层次语义后，单靠后端优化难以充分消除冗余：例如 `test1` 与 `pi_state_machine` 在仅启用后端优化时的 LUT4 缩减率分别为 0.00% 与 2.63%，而仅启用前端优化即可分别实现 *29.17%* 与 *84.21%* 的缩减。与此同时，前端优化所构建出的电路也需要更充分的后端映射来实现最终的 LUT4 缩减。前后端优化结合后，赛事评测集的 LUT4 平均缩减率由单独运行时的 8.90% 和 13.97% 提升至 *21.29%*，开源 RTL 模块的平均缩减率提升至 *8.72%*（总 LUT4 缩减率由 5.00% 和 9.09% 提升至 *12.99%*）；在 `aes` 模块上，仅启用前端或后端优化分别缩减 4.25% 与 2.79%，两者互相配合后，最终缩减率达到 *15.10%*。





= 总结

针对 Yosys 在 `synth_intel` 流程中对 PMUX 化简不足，以及 RTLIL 上开发、维护优化 Pass 代价高昂的问题，本文提出了 Micro Pass 逻辑优化框架。该框架通过基础设施层统一封装共用方法，将正确性保障与具体优化逻辑解耦，并借助“普通 Pass + Micro Pass”的双层调度结构兼顾编排灵活性与运行效率。在此基础上，本文设计并实现了覆盖分支内部化简、公共运算提取等多个方面的六个专用 Pass，配合可感知电路规模的 `abc9` 脚本完成了全流程调优。赛事评测集与 69 个真实开源 IP 上的实验结果表明，优化后的 Yosys 同时降低了 LUT4 数量、运行时间与峰值内存开销。

后续工作可沿两个方向继续推进：一是依托 Micro Pass 的通用底层接口，将粗粒度化简拓展至移位器、乘加单元及复杂复位网络等更多高层次 RTLIL 结构；二是结合模块特征自动调整各 Micro Pass 的组合顺序，适配更多开源 FPGA 综合流程。

我们相信，本文提出的 RTLIL 逻辑化简框架、优化算法及具体实现，将有助于推动开源 EDA 工具链的发展与繁荣。
#bibliography("refs.bib", title: [参考文献], style: "ieee")
#pagebreak()
= 附录

#counter(heading).update((0, 0))
#set heading(
  numbering: (..nums) => {
    let pos = nums.pos()
    if pos.len() == 2 {
      "附录 " + numbering("A", pos.at(1))
    } else if pos.len() >= 3 {
      numbering("A.1", ..pos.slice(1))
    }
  },
  supplement: none,
)

#counter(figure.where(kind: table)).update(0)
#set figure(numbering: n => "A." + str(n))

== 实验方法效果验证 <sec-appendix-timing>

=== 日志计时与微秒计时

日志计时的 10 ms 精度无法准确反映运行时间波动。在控制实验环境下采用日志计时，原版（`test3` 至 `test6`、`test8`、`test9`）与优化后版本（`test3`、`test4`、`test6` 至 `test9`）各有 6 个用例的 15 轮运行时间前后完全相同，标准差显示为 0.00 ms；而在相同控制环境下，微秒计时测得这批用例的实际标准差在 0.58 ms 至 2.05 ms 之间，极差在 1.59 ms 至 7.49 ms 之间。

与此同时，采用日志计时，当实际用时靠近 0.01 s 边界时，约 1 ms 的波动就会引起 10 ms 的改变：例如控制实验环境时，原版 `test2` 与优化后 `test5` 在微秒计时下的标准差仅为 1.16 ms 与 0.72 ms（变异系数为 2.53% 与 0.45%），但在日志计时下均产生 10.00 ms 极差，标准差升高至 2.58 ms 与 4.58 ms（变异系数达到 6.35% 与 2.91%）。


=== 实验环境控制

控制实验环境有效减少了缓存竞争、动态调频与温度波动带来的外部干扰，大幅降低了每轮总用时波动，各测量配置的 15 轮汇总统计如@tab-appendix-timing-rounds 所示。在微秒计时下，控制实验环境后，每轮 9 个用例总用时的标准差在原版上由 8.48 ms 降至 5.59 ms（极差由 34.07 ms 降至 18.20 ms），总用时变异系数由 0.85% 降至 0.47%；在优化后版本上总用时标准差由 12.62 ms 降至 7.61 ms（极差由 46.61 ms 降至 32.30 ms），总用时变异系数由 1.46% 降至 0.73%。

由于锁定的 4.0 GHz 工作频率低于最高睿频 5.46 GHz，原版与优化后版本的 15 轮总用时均值分别由不控制环境下的 0.9951 s、0.8646 s 变为 1.1985 s、1.0398 s，但优化前后的总用时缩减率（13.11% 与 13.24%）保持稳定，说明固定频率在抑制环境波动的同时完整保留了客观的相对用时比例。

#[
  #let rounds-rows = (
    ("不控制 + 日志计时", "原版", "0.9647", "26.42", "2.74%", "120.00", "4.70", "5.05%", false),
    ("不控制 + 日志计时", "优化后", "0.8387", "14.57", "1.74%", "50.00", "4.70", "5.95%", false),
    ("控制 + 日志计时", "原版", "1.1660", "9.10", "0.78%", "30.00", "1.38", "1.45%", false),
    ("控制 + 日志计时", "优化后", "1.0187", "7.43", "0.73%", "30.00", "1.08", "1.29%", false),
    ("不控制 + 微秒计时", "原版", "0.9951", "8.48", "0.85%", "34.07", "3.07", "3.50%", false),
    ("不控制 + 微秒计时", "优化后", "0.8646", "12.62", "1.46%", "46.61", "3.77", "4.33%", false),
    ("控制 + 微秒计时", "原版", "1.1985", "5.59", "0.47%", "18.20", "1.65", "1.39%", true),
    ("控制 + 微秒计时", "优化后", "1.0398", "7.61", "0.73%", "32.30", "1.58", "1.72%", true),
  )
  #show table: set text(size: 8.8pt)
  #figure(
    caption: [四种测量配置下 15 轮总用时与单用例波动统计],
    table(
      columns: (1.45fr, 0.75fr, 0.92fr, 0.9fr, 0.88fr, 0.88fr, 0.98fr, 0.98fr),
      stroke: none,
      align: (center + horizon, center + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon),
      inset: (x: 4pt, y: 4pt),
      table.header(
        table.hline(stroke: 1pt),
        table.cell(rowspan: 2, align: center + horizon)[*测量配置*],
        table.cell(rowspan: 2, align: center + horizon)[*版本*],
        table.cell(colspan: 4, align: center + horizon)[*每轮用例总用时*],
        table.cell(colspan: 2, align: center + horizon)[*单用例平均波动*],
        table.hline(start: 2, stroke: 0.5pt),
        table.cell(align: center + horizon)[*均值 (s)*],
        table.cell(align: center + horizon)[*标准差 (ms)*],
        table.cell(align: center + horizon)[*变异系数*],
        table.cell(align: center + horizon)[*极差 (ms)*],
        table.cell(align: center + horizon)[*标准差 (ms)*],
        table.cell(align: center + horizon)[*变异系数*],
        table.hline(stroke: 0.75pt),
      ),
      ..rounds-rows.enumerate().map(((idx, r)) => {
        let is-best = r.at(8)
        let fmt(v) = if is-best { [*#v*] } else { [#v] }
        let rest = (
          fmt(r.at(1)), fmt(r.at(2)), fmt(r.at(3)), fmt(r.at(4)),
          fmt(r.at(5)), fmt(r.at(6)), fmt(r.at(7)),
        )
        let head = if calc.rem(idx, 2) == 0 {
          (table.cell(rowspan: 2, align: center + horizon, fmt(r.at(0))),)
        } else {
          ()
        }
        let sep = if idx > 0 and calc.rem(idx, 2) == 0 {
          (table.hline(stroke: 0.45pt + luma(195)),)
        } else {
          ()
        }
        sep + head + rest
      }).flatten(),
      table.hline(stroke: 1pt),
    ),
  ) <tab-appendix-timing-rounds>
]

在单个用例层面，控制实验环境使全部 9 个评测用例的变异系数一致下降，测量误差远小于优化带来的用时变化幅度。各评测用例在四种配置下的 15 轮详细统计数据如@tab-appendix-timing-cases 所示。在微秒计时下对比控制实验环境前后，原版各用例变异系数由 1.53%–6.26% 全面降至 0.39%–3.13%，单用例平均变异系数由 3.50% 降至 1.39%（平均标准差由 3.07 ms 降至 1.65 ms）；优化后各用例变异系数由 2.33%–8.82% 全面降至 0.45%–5.60%，单用例平均变异系数由 4.33% 降至 1.72%（平均标准差由 3.77 ms 降至 1.58 ms）。

在容易受系统调度干扰的 `test1` 上，不控制环境下日志运行时间的 15 轮极差高达 70.00 ms（原版）与 50.00 ms（优化后），不控制微秒计时下优化后极差也达到 34.66 ms（变异系数 8.82%）；控制实验环境并采用微秒计时后，`test1` 优化后极差降至 13.52 ms（变异系数降至 3.03%），其余 8 个用例的标准差全部控制在 0.58 ms 至 2.41 ms 之间，足以可靠分辨毫秒级的运行时间收益。

#[
  #let case-detail-rows = (
    ("test1", "不控制 + 日志计时", "0.1153", "18.07", "15.67%", "70.00", "0.0927", "11.00", "11.87%", "50.00"),
    ("test1", "控制 + 日志计时", "0.1340", "6.32", "4.72%", "20.00", "0.1107", "2.58", "2.33%", "10.00"),
    ("test1", "不控制 + 微秒计时", "0.1167", "3.79", "3.25%", "11.37", "0.0950", "8.38", "8.82%", "34.66"),
    ("test1", "控制 + 微秒计时", "0.1403", "4.39", "3.13%", "18.46", "0.1122", "3.40", "3.03%", "13.52"),
    ("test2", "不控制 + 日志计时", "0.0367", "4.88", "13.31%", "10.00", "0.0333", "4.88", "14.64%", "10.00"),
    ("test2", "控制 + 日志计时", "0.0407", "2.58", "6.35%", "10.00", "0.0407", "2.58", "6.35%", "10.00"),
    ("test2", "不控制 + 微秒计时", "0.0408", "2.55", "6.26%", "8.62", "0.0381", "2.30", "6.04%", "7.17"),
    ("test2", "控制 + 微秒计时", "0.0460", "1.16", "2.53%", "4.00", "0.0430", "2.41", "5.60%", "9.54"),
    ("test3", "不控制 + 日志计时", "0.0400", "0.00", "0.00%", "0.00", "0.0400", "0.00", "0.00%", "0.00"),
    ("test3", "控制 + 日志计时", "0.0500", "0.00", "0.00%", "0.00", "0.0400", "0.00", "0.00%", "0.00"),
    ("test3", "不控制 + 微秒计时", "0.0437", "2.26", "5.17%", "7.58", "0.0414", "2.19", "5.28%", "7.57"),
    ("test3", "控制 + 微秒计时", "0.0502", "0.66", "1.31%", "1.95", "0.0466", "0.58", "1.23%", "1.59"),
    ("test4", "不控制 + 日志计时", "0.0493", "2.58", "5.23%", "10.00", "0.0473", "4.58", "9.67%", "10.00"),
    ("test4", "控制 + 日志计时", "0.0600", "0.00", "0.00%", "0.00", "0.0600", "0.00", "0.00%", "0.00"),
    ("test4", "不控制 + 微秒计时", "0.0514", "3.09", "6.01%", "12.33", "0.0500", "1.85", "3.69%", "8.12"),
    ("test4", "控制 + 微秒计时", "0.0603", "0.63", "1.04%", "2.00", "0.0585", "0.60", "1.03%", "1.87"),
    ("test5", "不控制 + 日志计时", "0.1407", "4.58", "3.25%", "20.00", "0.1273", "4.58", "3.59%", "10.00"),
    ("test5", "控制 + 日志计时", "0.1700", "0.00", "0.00%", "0.00", "0.1573", "4.58", "2.91%", "10.00"),
    ("test5", "不控制 + 微秒计时", "0.1434", "2.21", "1.54%", "7.01", "0.1307", "3.46", "2.64%", "13.08"),
    ("test5", "控制 + 微秒计时", "0.1736", "0.67", "0.39%", "2.67", "0.1586", "0.72", "0.45%", "2.32"),
    ("test6", "不控制 + 日志计时", "0.1640", "5.07", "3.09%", "10.00", "0.1393", "7.04", "5.05%", "20.00"),
    ("test6", "控制 + 日志计时", "0.2000", "0.00", "0.00%", "0.00", "0.1700", "0.00", "0.00%", "0.00"),
    ("test6", "不控制 + 微秒计时", "0.1673", "2.56", "1.53%", "8.90", "0.1419", "4.57", "3.22%", "15.34"),
    ("test6", "控制 + 微秒计时", "0.2063", "1.89", "0.92%", "6.52", "0.1727", "1.60", "0.93%", "6.23"),
    ("test7", "不控制 + 日志计时", "0.1493", "4.58", "3.07%", "20.00", "0.1047", "5.16", "4.93%", "10.00"),
    ("test7", "控制 + 日志计时", "0.1813", "3.52", "1.94%", "10.00", "0.1300", "0.00", "0.00%", "0.00"),
    ("test7", "不控制 + 微秒计时", "0.1548", "3.90", "2.52%", "17.10", "0.1094", "3.83", "3.50%", "12.67"),
    ("test7", "控制 + 微秒计时", "0.1875", "1.72", "0.92%", "6.43", "0.1321", "0.89", "0.67%", "3.20"),
    ("test8", "不控制 + 日志计时", "0.1300", "0.00", "0.00%", "0.00", "0.1200", "0.00", "0.00%", "0.00"),
    ("test8", "控制 + 日志计时", "0.1600", "0.00", "0.00%", "0.00", "0.1500", "0.00", "0.00%", "0.00"),
    ("test8", "不控制 + 微秒计时", "0.1339", "2.79", "2.08%", "10.58", "0.1242", "4.29", "3.46%", "15.72"),
    ("test8", "控制 + 微秒计时", "0.1619", "2.05", "1.26%", "6.19", "0.1515", "2.00", "1.32%", "7.49"),
    ("test9", "不控制 + 日志计时", "0.1393", "2.58", "1.85%", "10.00", "0.1340", "5.07", "3.78%", "10.00"),
    ("test9", "控制 + 日志计时", "0.1700", "0.00", "0.00%", "0.00", "0.1600", "0.00", "0.00%", "0.00"),
    ("test9", "不控制 + 微秒计时", "0.1431", "4.48", "3.13%", "17.05", "0.1339", "3.12", "2.33%", "12.60"),
    ("test9", "控制 + 微秒计时", "0.1725", "1.70", "0.99%", "5.90", "0.1647", "2.00", "1.21%", "5.65"),
  )
  #show table: set text(size: 8.6pt)
  #figure(
    caption: [四种测量配置下的 15 轮详细统计数据],
    table(
      columns: (0.72fr, 1.48fr, 0.85fr, 0.85fr, 0.82fr, 0.82fr, 0.85fr, 0.85fr, 0.82fr, 0.82fr),
      stroke: none,
      align: (center + horizon, center + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon),
      inset: (x: 3pt, y: 3.5pt),
      table.header(
        table.hline(stroke: 1pt),
        table.cell(rowspan: 2, align: center + horizon)[*用例*],
        table.cell(rowspan: 2, align: center + horizon)[*测量配置*],
        table.cell(colspan: 4, align: center + horizon)[*原版 Yosys*],
        table.cell(colspan: 4, align: center + horizon)[*优化后 Yosys*],
        table.hline(start: 2, stroke: 0.5pt),
        table.cell(align: center + horizon)[*均值 (s)*],
        table.cell(align: center + horizon)[*标准差 (ms)*],
        table.cell(align: center + horizon)[*变异系数*],
        table.cell(align: center + horizon)[*极差 (ms)*],
        table.cell(align: center + horizon)[*均值 (s)*],
        table.cell(align: center + horizon)[*标准差 (ms)*],
        table.cell(align: center + horizon)[*变异系数*],
        table.cell(align: center + horizon)[*极差 (ms)*],
        table.hline(stroke: 0.75pt),
      ),
      ..case-detail-rows.enumerate().map(((idx, r)) => {
        let is-best = calc.rem(idx, 4) == 3
        let fmt(v) = if is-best { [*#v*] } else { [#v] }
        let rest = (
          fmt(r.at(1)), fmt(r.at(2)), fmt(r.at(3)), fmt(r.at(4)), fmt(r.at(5)),
          fmt(r.at(6)), fmt(r.at(7)), fmt(r.at(8)), fmt(r.at(9)),
        )
        let head = if calc.rem(idx, 4) == 0 {
          (table.cell(rowspan: 4, align: center + horizon)[*#r.at(0)*],)
        } else {
          ()
        }
        let sep = if idx > 0 and calc.rem(idx, 4) == 0 {
          (table.hline(stroke: 0.45pt + luma(195)),)
        } else {
          ()
        }
        sep + head + rest
      }).flatten(),
      table.hline(stroke: 1pt),
    ),
  ) <tab-appendix-timing-cases>
]

#counter(figure.where(kind: table)).update(0)
#set figure(numbering: n => "B." + str(n))

== 完整实验数据 <sec-appendix-data>

=== 开源 RTL 模块完整数据

#[
  #show table: set text(size: 9pt)
  #figure(
    caption: [开源 RTL 模块的完整实验数据],
    table(
      columns: (auto, 0.95fr, 0.95fr, 1.15fr, 1.15fr, 1.2fr, 1.2fr),
      stroke: none,
      align: (left + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon),
      inset: (x: 4pt, y: 4pt),
      table.header(
        table.hline(stroke: 1pt),
        table.cell(rowspan: 2, align: center + horizon)[*用例*],
        table.cell(colspan: 2, align: center + horizon)[*LUT4*],
        table.cell(colspan: 2, align: center + horizon)[*运行时间 (s)*],
        table.cell(colspan: 2, align: center + horizon)[*Peak Memory (MB)*],
        table.hline(start: 1, stroke: 0.5pt),
        table.cell(align: center + horizon)[*优化前*],
        table.cell(align: center + horizon)[*优化后*],
        table.cell(align: center + horizon)[*优化前*],
        table.cell(align: center + horizon)[*优化后*],
        table.cell(align: center + horizon)[*优化前*],
        table.cell(align: center + horizon)[*优化后*],
        table.hline(stroke: 0.75pt),
      ),
      ..open-source.map(row => experiment-row(row, full-name: true)).flatten(),
      table.hline(stroke: 1pt),
    ),
  ) <tab-appendix>
]

=== 前后端消融实验完整数据

#[
  #show table: set text(size: 9pt)
  #figure(
    caption: [消融实验“仅前端流程”完整实验数据],
    table(
      columns: (auto, 0.95fr, 0.95fr, 1.15fr, 1.15fr, 1.2fr, 1.2fr),
      stroke: none,
      align: (left + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon),
      inset: (x: 4pt, y: 4pt),
      table.header(
        table.hline(stroke: 1pt),
        table.cell(rowspan: 2, align: center + horizon)[*用例*],
        table.cell(colspan: 2, align: center + horizon)[*LUT4*],
        table.cell(colspan: 2, align: center + horizon)[*运行时间 (s)*],
        table.cell(colspan: 2, align: center + horizon)[*Peak Memory (MB)*],
        table.hline(start: 1, stroke: 0.5pt),
        table.cell(align: center + horizon)[*优化前*],
        table.cell(align: center + horizon)[*优化后*],
        table.cell(align: center + horizon)[*优化前*],
        table.cell(align: center + horizon)[*优化后*],
        table.cell(align: center + horizon)[*优化前*],
        table.cell(align: center + horizon)[*优化后*],
        table.hline(stroke: 0.75pt),
      ),
      ..json("release-map-luts.json").map(row => experiment-row(row, full-name: true)).flatten(),
      table.hline(stroke: 1pt),
    ),
  ) <tab-appendix-release-map-luts>
]

#[
  #show table: set text(size: 9pt)
  #figure(
    caption: [消融实验“仅后端流程”完整实验数据],
    table(
      columns: (auto, 0.95fr, 0.95fr, 1.15fr, 1.15fr, 1.2fr, 1.2fr),
      stroke: none,
      align: (left + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon),
      inset: (x: 4pt, y: 4pt),
      table.header(
        table.hline(stroke: 1pt),
        table.cell(rowspan: 2, align: center + horizon)[*用例*],
        table.cell(colspan: 2, align: center + horizon)[*LUT4*],
        table.cell(colspan: 2, align: center + horizon)[*运行时间 (s)*],
        table.cell(colspan: 2, align: center + horizon)[*Peak Memory (MB)*],
        table.hline(start: 1, stroke: 0.5pt),
        table.cell(align: center + horizon)[*优化前*],
        table.cell(align: center + horizon)[*优化后*],
        table.cell(align: center + horizon)[*优化前*],
        table.cell(align: center + horizon)[*优化后*],
        table.cell(align: center + horizon)[*优化前*],
        table.cell(align: center + horizon)[*优化后*],
        table.hline(stroke: 0.75pt),
      ),
      ..json("current-map-luts.json").map(row => experiment-row(row, full-name: true)).flatten(),
      table.hline(stroke: 1pt),
    ),
  ) <tab-appendix-current-map-luts>
]