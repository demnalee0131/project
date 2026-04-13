# ============================================================
# parameters.tcl — 所有可调参数集中定义
# ============================================================

# ---------- 几何参数 ----------
set wallLength  2300.0   ;# 墙长 (mm)
set wallHeight  2400.0   ;# 墙高 (mm)
set thickness    200.0   ;# 墙厚 (mm)

set dx 100.0             ;# 粒子间距 X (mm)
set dy 100.0             ;# 粒子间距 Y (mm)
set dz 100.0             ;# 粒子间距 Z (mm)

# ---------- Peridynamic 参数 ----------
set horizonRatio  1.8    ;# horizon = horizonRatio * dx

# ---------- 材料参数 ----------
set det  1
set aph  5
set fpc_brick   [expr {-0.7 * $det}]
set epsc0_brick  -0.0010
set fpcu_brick  [expr {0.30 * $fpc_brick}]
set epsU_brick   -0.0030
set lambda       0.8
set ft_brick    [expr {-2.0 * $fpc_brick / $aph}]
set Ets_brick    1

set matTag_concrete  1   ;# Concrete02Pro 材料编号
set matTag_spring  100   ;# 弹簧弹性材料编号

# ---------- 弹簧参数 ----------
set k_spring  1.0e8      ;# 顶部水平弹簧刚度 (N/mm)

# ---------- 竖向荷载参数 ----------
set totalGravityLoad  -200.0e3   ;# 总竖向力 (N)
set gravitySteps       10        ;# 施加重力荷载的步数
set gravityDt           0.1      ;# 重力 LoadControl 步长

# ---------- 理论剪切强度估算（Turnsek-Cacovic 对角拉伸） ----------
set crossArea    [expr {$wallLength * $thickness}]           ;# 截面面积 mm²
set sigma0       [expr {abs($totalGravityLoad) / $crossArea}] ;# 竖向压应力
set aspectRatio  [expr {$wallHeight / $wallLength}]
# 截面剪应力分布系数 b: 取 max(1.0, min(1.5, H/L))
set bCoeff [expr {max(1.0, min(1.5, $aspectRatio))}]
# V_shear = ft * A / b * sqrt(1 + sigma0/ft)
set V_shear_est [expr {$ft_brick * $crossArea / $bCoeff * sqrt(1.0 + $sigma0 / $ft_brick)}]

puts "------------------------------------------------------------"
puts "理论剪切强度估算 (Turnsek-Cacovic):"
puts "  截面面积 A = [format "%.0f" $crossArea] mm²"
puts "  竖向压应力 σ₀ = [format "%.4f" $sigma0] MPa"
puts "  分布系数 b = [format "%.3f" $bCoeff]"
puts "  ft = [format "%.4f" $ft_brick] MPa"
puts "  估算剪切强度 V = [format "%.1f" $V_shear_est] N = [format "%.2f" [expr {$V_shear_est/1000.0}]] kN"
puts "------------------------------------------------------------"

# ---------- 8 次 Run 的加载参数 ----------
# Run 1: 力控制, 最大力 = V_shear/4
# Run 2: 力控制, 最大力 = V_shear/2
set forceRun1 [expr {$V_shear_est / 4.0}]
set forceRun2 [expr {$V_shear_est / 2.0}]

# Run 4-8: 名义层间位移角 → 目标位移 = drift × wallHeight
set driftRun4  0.0005   ;# 0.05%
set driftRun5  0.0010   ;# 0.10%
set driftRun6  0.0015   ;# 0.15%
set driftRun7  0.0020   ;# 0.20%
set driftRun8  0.0025   ;# 0.25%

set dispRun4 [expr {$driftRun4 * $wallHeight}]
set dispRun5 [expr {$driftRun5 * $wallHeight}]
set dispRun6 [expr {$driftRun6 * $wallHeight}]
set dispRun7 [expr {$driftRun7 * $wallHeight}]
set dispRun8 [expr {$driftRun8 * $wallHeight}]

# Run 3: 目标位移 = Run2 实测最大位移 × 2（运行时动态设定）

# ---------- 循环参数 ----------
set numCyclesPerRun  3     ;# 每次 run 循环 3 次
set stepsPerQuarter  50    ;# 每 1/4 循环的步数（控制加载精度）

# ---------- 求解器参数 ----------
set tol_gravity   1.0e-4
set tol_cyclic    1.0e-2
set maxIter        100

# ---------- 输出参数 ----------
set outputFile     "3d_base_shear_results.txt"
set outputInterval  1
set printInterval   10
