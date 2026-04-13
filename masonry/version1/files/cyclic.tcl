# ============================================================
# cyclic.tcl — 8 次往复加载
# ============================================================
# Run 1: 力控制, V_shear/4, 3 循环
# Run 2: 力控制, V_shear/2, 3 循环
# Run 3: 弹簧伪位移控制, 目标位移 = Run2最大位移×2, 3 循环
# Run 4: 弹簧伪位移控制, 层间位移角 0.05%, 3 循环
# Run 5: 弹簧伪位移控制, 层间位移角 0.10%, 3 循环
# Run 6: 弹簧伪位移控制, 层间位移角 0.15%, 3 循环
# Run 7: 弹簧伪位移控制, 层间位移角 0.20%, 3 循环
# Run 8: 弹簧伪位移控制, 层间位移角 0.25%, 3 循环
# ============================================================

puts "\n============================================================"
puts "阶段2: 低周往复加载 — 8 次 Run"
puts "============================================================"

# --- 初始化输出文件 ---
set fid [open $outputFile w]
puts $fid "# RunID Step BaseShearX(N) DispX(mm)"
close $fid

# pattern/timeSeries tag 从 10 开始，避免与 gravity 的 tag 1 冲突
set tagBase 10

# ============================================================
# Run 1: 力控制, V_shear / 4
# ============================================================
puts "\n============================================================"
puts "Run 1: 力控制, 最大力 = V_shear/4 = [format "%.1f" $forceRun1] N"
puts "============================================================"

set maxDispRun1 [runForceControlled 1 \
    [expr {$tagBase + 1}] [expr {$tagBase + 1}] \
    $forceRun1 $topNodes $refNode $bottomNodes \
    $numCyclesPerRun $stepsPerQuarter $outputFile]

# ============================================================
# Run 2: 力控制, V_shear / 2
# ============================================================
puts "\n============================================================"
puts "Run 2: 力控制, 最大力 = V_shear/2 = [format "%.1f" $forceRun2] N"
puts "============================================================"

set maxDispRun2 [runForceControlled 2 \
    [expr {$tagBase + 2}] [expr {$tagBase + 2}] \
    $forceRun2 $topNodes $refNode $bottomNodes \
    $numCyclesPerRun $stepsPerQuarter $outputFile]

puts "\n  Run2 实测最大位移 = [format "%.4f" $maxDispRun2] mm"

# ============================================================
# 在 Run 3 之前创建弹簧
# ============================================================
if {$springsCreated == 0} {
    puts "\n创建顶部水平弹簧（为 Run 3-8 准备）..."

    uniaxialMaterial Elastic $matTag_spring $k_spring

    set springNodeBase [expr {$totalNodes + 1000}]
    set springEleBase  [expr {$eleID + 1000}]
    set springCount 0

    foreach nd $topNodes {
        incr springCount
        set virtualNode [expr {$springNodeBase + $springCount}]
        set coord $nodeCoords($nd)
        node $virtualNode [lindex $coord 0] [lindex $coord 1] [lindex $coord 2]
        fix $virtualNode 1 1 1
        element zeroLength [expr {$springEleBase + $springCount}] $nd $virtualNode \
            -mat $matTag_spring -dir 1
    }

    set springsCreated 1
    puts "顶部弹簧创建完成: $springCount 个, 刚度 [format "%.0e" $k_spring] N/mm"
}

# ============================================================
# Run 3: 弹簧伪位移控制, 目标 = Run2 最大位移 × 2
# ============================================================
set dispRun3 [expr {$maxDispRun2 * 2.0}]

puts "\n============================================================"
puts "Run 3: 弹簧伪位移控制, 目标位移 = Run2最大位移×2 = [format "%.4f" $dispRun3] mm"
puts "============================================================"

set maxDispRun3 [runSpringDisp 3 \
    [expr {$tagBase + 3}] [expr {$tagBase + 3}] \
    $dispRun3 $k_spring $topNodes $refNode $bottomNodes \
    $numCyclesPerRun $stepsPerQuarter $outputFile]

# ============================================================
# Run 4: 层间位移角 0.05%
# ============================================================
puts "\n============================================================"
puts "Run 4: 弹簧伪位移控制, 位移角=0.05%, 目标位移=[format "%.4f" $dispRun4] mm"
puts "============================================================"

set maxDispRun4 [runSpringDisp 4 \
    [expr {$tagBase + 4}] [expr {$tagBase + 4}] \
    $dispRun4 $k_spring $topNodes $refNode $bottomNodes \
    $numCyclesPerRun $stepsPerQuarter $outputFile]

# ============================================================
# Run 5: 层间位移角 0.10%
# ============================================================
puts "\n============================================================"
puts "Run 5: 弹簧伪位移控制, 位移角=0.10%, 目标位移=[format "%.4f" $dispRun5] mm"
puts "============================================================"

set maxDispRun5 [runSpringDisp 5 \
    [expr {$tagBase + 5}] [expr {$tagBase + 5}] \
    $dispRun5 $k_spring $topNodes $refNode $bottomNodes \
    $numCyclesPerRun $stepsPerQuarter $outputFile]

# ============================================================
# Run 6: 层间位移角 0.15%
# ============================================================
puts "\n============================================================"
puts "Run 6: 弹簧伪位移控制, 位移角=0.15%, 目标位移=[format "%.4f" $dispRun6] mm"
puts "============================================================"

set maxDispRun6 [runSpringDisp 6 \
    [expr {$tagBase + 6}] [expr {$tagBase + 6}] \
    $dispRun6 $k_spring $topNodes $refNode $bottomNodes \
    $numCyclesPerRun $stepsPerQuarter $outputFile]

# ============================================================
# Run 7: 层间位移角 0.20%
# ============================================================
puts "\n============================================================"
puts "Run 7: 弹簧伪位移控制, 位移角=0.20%, 目标位移=[format "%.4f" $dispRun7] mm"
puts "============================================================"

set maxDispRun7 [runSpringDisp 7 \
    [expr {$tagBase + 7}] [expr {$tagBase + 7}] \
    $dispRun7 $k_spring $topNodes $refNode $bottomNodes \
    $numCyclesPerRun $stepsPerQuarter $outputFile]

# ============================================================
# Run 8: 层间位移角 0.25%
# ============================================================
puts "\n============================================================"
puts "Run 8: 弹簧伪位移控制, 位移角=0.25%, 目标位移=[format "%.4f" $dispRun8] mm"
puts "============================================================"

set maxDispRun8 [runSpringDisp 8 \
    [expr {$tagBase + 8}] [expr {$tagBase + 8}] \
    $dispRun8 $k_spring $topNodes $refNode $bottomNodes \
    $numCyclesPerRun $stepsPerQuarter $outputFile]

# ============================================================
# 汇总
# ============================================================
puts "\n============================================================"
puts "8 次 Run 加载汇总"
puts "============================================================"
puts [format "  %-6s %-12s %-18s %-18s" "Run" "控制方式" "目标值" "实测最大位移(mm)"]
puts [format "  %-6s %-12s %-18s %-18s" "---" "--------" "------" "----------------"]
puts [format "  %-6d %-12s %-18s %-18.4f" 1 "力控制" "[format "%.0f" $forceRun1] N" $maxDispRun1]
puts [format "  %-6d %-12s %-18s %-18.4f" 2 "力控制" "[format "%.0f" $forceRun2] N" $maxDispRun2]
puts [format "  %-6d %-12s %-18s %-18.4f" 3 "弹簧位移" "[format "%.4f" $dispRun3] mm" $maxDispRun3]
puts [format "  %-6d %-12s %-18s %-18.4f" 4 "弹簧位移" "0.05% ([format "%.3f" $dispRun4] mm)" $maxDispRun4]
puts [format "  %-6d %-12s %-18s %-18.4f" 5 "弹簧位移" "0.10% ([format "%.3f" $dispRun5] mm)" $maxDispRun5]
puts [format "  %-6d %-12s %-18s %-18.4f" 6 "弹簧位移" "0.15% ([format "%.3f" $dispRun6] mm)" $maxDispRun6]
puts [format "  %-6d %-12s %-18s %-18.4f" 7 "弹簧位移" "0.20% ([format "%.3f" $dispRun7] mm)" $maxDispRun7]
puts [format "  %-6d %-12s %-18s %-18.4f" 8 "弹簧位移" "0.25% ([format "%.3f" $dispRun8] mm)" $maxDispRun8]
