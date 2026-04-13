# ============================================================
# boundary.tcl — 边界条件、顶部节点识别、控制节点
# ============================================================
# 注意：弹簧在此不创建！Run 1-2 是纯力控制不需要弹簧，
# 弹簧将在 Run 3 开始前由 cyclic.tcl 动态创建。

# --- 底部节点：全固定 ---
set bottomNodes {}
for {set i 0} {$i <= $ndivX} {incr i} {
    for {set k 0} {$k <= $ndivZ} {incr k} {
        set nd $nodeid($i,0,$k)
        fix $nd 1 1 1
        lappend bottomNodes $nd
    }
}
puts "底部固定节点数: [llength $bottomNodes]"

# --- 顶部节点列表 ---
set topNodes {}
for {set i 0} {$i <= $ndivX} {incr i} {
    for {set k 0} {$k <= $ndivZ} {incr k} {
        lappend topNodes $nodeid($i,$ndivY,$k)
    }
}

set topY [expr {$ndivY * $dy}]
puts "顶部 Y 坐标: $topY mm"
puts "顶部节点数: [llength $topNodes]"

if {[llength $topNodes] == 0} {
    puts "错误：未找到顶部节点！"
    exit
}

# --- 控制（参考）节点：墙顶中心粒子 ---
set refNode $nodeid([expr {int($ndivX/2)}],$ndivY,[expr {int($ndivZ/2)}])
puts "控制节点 (RefNode): $refNode, 坐标: $nodeCoords($refNode)"

# --- 弹簧状态标志（cyclic.tcl 中检查） ---
set springsCreated 0
