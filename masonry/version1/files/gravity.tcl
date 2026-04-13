# ============================================================
# gravity.tcl — 阶段1：竖向恒载
# ============================================================

puts "\n阶段1: 施加竖向重力荷载..."

constraints Transformation
numberer RCM
system BandGeneral

set nodeLoad [expr {$totalGravityLoad / [llength $topNodes]}]

pattern Plain 1 Linear {
    foreach nd $topNodes {
        load $nd 0.0 $nodeLoad 0.0
    }
}

test NormDispIncr $tol_gravity $maxIter 1
algorithm Newton
integrator LoadControl $gravityDt
analysis Static

analyze $gravitySteps

loadConst -time 0.0
puts "竖向荷载施加完成并锁定。"

set initialDisp [nodeDisp $refNode 1]
puts "初始位移: [format "%.6f" $initialDisp] mm"
