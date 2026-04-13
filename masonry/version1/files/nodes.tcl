# ============================================================
# nodes.tcl — 3D 网格节点生成
# ============================================================

set area [expr {$dx * $dx}]

set ndivX [expr {int($wallLength / $dx)}]
set ndivY [expr {int($wallHeight / $dy)}]
set ndivZ [expr {int($thickness  / $dz)}]

set nodeID 0
array unset nodeCoords
array unset nodeid
array unset nodecoordx
array unset nodecoordy
array unset nodecoordz

for {set i 0} {$i <= $ndivX} {incr i} {
    set xCoord [expr {$i * $dx}]
    for {set j 0} {$j <= $ndivY} {incr j} {
        set yCoord [expr {$j * $dy}]
        for {set k 0} {$k <= $ndivZ} {incr k} {
            set zCoord [expr {$k * $dz}]
            incr nodeID
            set nodeid($i,$j,$k)    $nodeID
            set nodecoordx($nodeID) $xCoord
            set nodecoordy($nodeID) $yCoord
            set nodecoordz($nodeID) $zCoord
            set nodeCoords($nodeID) [list $xCoord $yCoord $zCoord]
            node $nodeID $xCoord $yCoord $zCoord
        }
    }
}

set totalNodes $nodeID

puts "\n节点生成统计："
puts "  总节点数: $totalNodes"
puts "  三维网格: [expr {$ndivX + 1}] x [expr {$ndivY + 1}] x [expr {$ndivZ + 1}]"
