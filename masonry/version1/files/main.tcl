# ============================================================
# main.tcl — 3D BPD Masonry Wall Analysis 主控脚本
# ============================================================
# 加载方案：8 次 run，每次 3 个循环
#   Run 1-2: 纯力控制（估算剪切强度的 1/4 和 1/2）
#   Run 3:   弹簧伪位移控制（目标 = Run2 实测最大位移 × 2）
#   Run 4-8: 弹簧伪位移控制（名义层间位移角 0.05%~0.25%）
# ============================================================

wipe
model basic -ndm 3 -ndf 3

set scriptDir [file dirname [info script]]

puts "============================================================"
puts "3D BPD Masonry Wall Analysis — 8-Run Cyclic Loading"
puts "============================================================"

# 1) 参数
source [file join $scriptDir parameters.tcl]

# 2) 工具函数
source [file join $scriptDir utils.tcl]

# 3) 材料
source [file join $scriptDir materials.tcl]

# 4) 节点
source [file join $scriptDir nodes.tcl]

# 5) 单元（bonds）
source [file join $scriptDir elements.tcl]

# 6) 边界条件（底部固定 + 顶部节点识别 + 控制节点）
#    注意：弹簧在此阶段不创建，Run 3 之前动态创建
source [file join $scriptDir boundary.tcl]

# 7) 竖向恒载
source [file join $scriptDir gravity.tcl]

# 8) 8 次往复加载
source [file join $scriptDir cyclic.tcl]

puts "\n============================================================"
puts "Analysis complete. Results saved in 'results/' directory."
puts "============================================================"
