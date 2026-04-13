# ============================================================
# utils.tcl — 通用工具函数
# ============================================================

# ----------------------------------------------------------
# 计算底部 X 方向反力之和（基底剪力）
# ----------------------------------------------------------
proc calcBaseShearX {bottomNodes} {
    reactions
    set sumRx 0.0
    foreach nd $bottomNodes {
        set sumRx [expr {$sumRx + [nodeReaction $nd 1]}]
    }
    return $sumRx
}

# ----------------------------------------------------------
# 追加一行数据到输出文件
# ----------------------------------------------------------
proc appendResult {filename runID step baseShear disp} {
    set fid [open $filename a]
    puts $fid "$runID $step $baseShear $disp"
    close $fid
}

# ----------------------------------------------------------
# 带备用算法的单步分析
# 返回 0=成功, 1=失败
# ----------------------------------------------------------
proc tryAnalyzeWithFallback {step} {
    set ok [analyze 1]
    if {$ok != 0} {
        puts "  第 $step 步失败，尝试子步..."
        set savedTest       "test NormDispIncr 1.0e-2 5 1"
        set savedAlgorithm  "algorithm Newton"
        set savedIntegrator "integrator LoadControl 1.0"

        test NormDispIncr 1.0e-3 100 5
        algorithm ModifiedNewton -initial
        integrator LoadControl 0.1
        set subOk [analyze 10]

        eval $savedTest
        eval $savedAlgorithm
        eval $savedIntegrator
        analysis Static

        if {$subOk != 0} {
            puts "  子步也失败，跳过此步"
            return 1
        }
    }
    return 0
}

# ----------------------------------------------------------
# 生成三循环三角波的 时间-幅值 列表（力控制 或 位移控制通用）
# amplitude: 峰值（力或位移）
# nCycles:   循环次数
# stepsPerQ: 每 1/4 循环步数
# 返回: {timeList valueList totalSteps}
# 波形: 0 → +amp → 0 → -amp → 0 （一个完整循环）× nCycles
# ----------------------------------------------------------
proc genTriangleWave {amplitude nCycles stepsPerQ} {
    set timeList   {0}
    set valueList  {0}
    set t 0

    for {set c 0} {$c < $nCycles} {incr c} {
        # 0 → +amp
        set t [expr {$t + $stepsPerQ}]
        lappend timeList $t
        lappend valueList $amplitude

        # +amp → 0
        set t [expr {$t + $stepsPerQ}]
        lappend timeList $t
        lappend valueList 0.0

        # 0 → -amp
        set t [expr {$t + $stepsPerQ}]
        lappend timeList $t
        lappend valueList [expr {-$amplitude}]

        # -amp → 0
        set t [expr {$t + $stepsPerQ}]
        lappend timeList $t
        lappend valueList 0.0
    }

    return [list $timeList $valueList $t]
}

# ----------------------------------------------------------
# 执行一次力控制 run（纯力加载，无弹簧）
# runID:       当前 run 编号
# patternTag:  荷载模式 tag
# tsTag:       时间序列 tag
# maxForce:    每个顶部节点分配到的总力峰值（已除以节点数）
# topNodes:    顶部节点列表
# refNode:     控制节点
# bottomNodes: 底部节点列表
# nCycles, stepsPerQ: 循环参数
# outputFile:  输出文件
# 返回: 实测最大绝对位移值
# ----------------------------------------------------------
proc runForceControlled {runID patternTag tsTag maxForceTot topNodes refNode bottomNodes nCycles stepsPerQ outputFile} {
    set nTop [llength $topNodes]
    set forcePerNode [expr {$maxForceTot / $nTop}]

    puts "\n  Run $runID: 力控制"
    puts "  总力峰值 = [format "%.1f" $maxForceTot] N ([format "%.2f" [expr {$maxForceTot/1000.0}]] kN)"
    puts "  每节点力 = [format "%.3f" $forcePerNode] N"

    # 生成三循环波形，幅值 = 1.0（归一化），factor 控制实际力
    set wave [genTriangleWave 1.0 $nCycles $stepsPerQ]
    set tList  [lindex $wave 0]
    set vList  [lindex $wave 1]
    set totalSteps [lindex $wave 2]

    timeSeries Series $tsTag -time $tList -values $vList -factor $maxForceTot

    pattern Plain $patternTag $tsTag {
        foreach nd $topNodes {
            load $nd [expr {1.0 / [llength $topNodes]}] 0.0 0.0
        }
    }

    test NormDispIncr 1.0e-2 5 1
    algorithm Newton
    integrator LoadControl 1
    analysis Static

    set maxAbsDisp 0.0

    for {set step 1} {$step <= $totalSteps} {incr step} {
        set ok [tryAnalyzeWithFallback $step]
        if {$ok != 0} {
            puts "  Run $runID 在第 $step 步失败，提前结束"
            break
        }

        set disp [nodeDisp $refNode 1]
        set sumRx [calcBaseShearX $bottomNodes]

        if {[expr {abs($disp)}] > $maxAbsDisp} {
            set maxAbsDisp [expr {abs($disp)}]
        }

        appendResult $outputFile $runID $step $sumRx $disp

        if {$step % 10 == 0} {
            puts "  Run${runID} 步${step}/${totalSteps}  位移=[format "%.4f" $disp]mm  基底剪力=[format "%.0f" $sumRx]N"
        }
    }

    loadConst -time 0.0
    puts "  Run $runID 完成。实测最大位移 = [format "%.4f" $maxAbsDisp] mm"
    return $maxAbsDisp
}

# ----------------------------------------------------------
# 执行一次弹簧伪位移控制 run
# targetDisp: 目标位移幅值 (mm)
# k_spring:   弹簧刚度
# 其余参数同上
# ----------------------------------------------------------
proc runSpringDisp {runID patternTag tsTag targetDisp k_spring topNodes refNode bottomNodes nCycles stepsPerQ outputFile} {

    puts "\n  Run $runID: 弹簧伪位移控制"
    puts "  目标位移 = [format "%.4f" $targetDisp] mm"
    puts "  等效总力 = [format "%.0f" [expr {$targetDisp * $k_spring}]] N"

    # 波形幅值 = targetDisp, factor = k_spring
    set wave [genTriangleWave $targetDisp $nCycles $stepsPerQ]
    set tList  [lindex $wave 0]
    set vList  [lindex $wave 1]
    set totalSteps [lindex $wave 2]

    timeSeries Series $tsTag -time $tList -values $vList -factor $k_spring

    pattern Plain $patternTag $tsTag {
        foreach nd $topNodes {
            load $nd 1.0 0.0 0.0
        }
    }

    test NormDispIncr 1.0e-2 5 1
    algorithm Newton
    integrator LoadControl 1
    analysis Static

    set maxAbsDisp 0.0

    for {set step 1} {$step <= $totalSteps} {incr step} {
        set ok [tryAnalyzeWithFallback $step]
        if {$ok != 0} {
            puts "  Run $runID 在第 $step 步失败，提前结束"
            break
        }

        set disp [nodeDisp $refNode 1]
        set sumRx [calcBaseShearX $bottomNodes]

        if {[expr {abs($disp)}] > $maxAbsDisp} {
            set maxAbsDisp [expr {abs($disp)}]
        }

        appendResult $outputFile $runID $step $sumRx $disp

        if {$step % 10 == 0} {
            puts "  Run${runID} 步${step}/${totalSteps}  位移=[format "%.4f" $disp]mm  基底剪力=[format "%.0f" $sumRx]N"
        }
    }

    loadConst -time 0.0
    puts "  Run $runID 完成。实测最大位移 = [format "%.4f" $maxAbsDisp] mm"
    return $maxAbsDisp
}
