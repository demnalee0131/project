# ============================================================
# elements.tcl — Peridynamic bond (truss) 单元生成
# ============================================================

set horizon [expr {$horizonRatio * $dx}]
set eleID 0
set bondsCreated 0

set maxGridDistX [expr {int(ceil($horizon / $dx))}]
set maxGridDistY [expr {int(ceil($horizon / $dy))}]
set maxGridDistZ [expr {int(ceil($horizon / $dz))}]

for {set i 0} {$i <= $ndivX} {incr i} {
    for {set j 0} {$j <= $ndivY} {incr j} {
        for {set k 0} {$k <= $ndivZ} {incr k} {
            set n1 $nodeid($i,$j,$k)

            set imin [expr {max(0, $i - $maxGridDistX)}]
            set imax [expr {min($ndivX, $i + $maxGridDistX)}]
            set jmin [expr {max(0, $j - $maxGridDistY)}]
            set jmax [expr {min($ndivY, $j + $maxGridDistY)}]
            set kmin [expr {max(0, $k - $maxGridDistZ)}]
            set kmax [expr {min($ndivZ, $k + $maxGridDistZ)}]

            for {set l $imin} {$l <= $imax} {incr l} {
                for {set m $jmin} {$m <= $jmax} {incr m} {
                    for {set n $kmin} {$n <= $kmax} {incr n} {
                        set n2 $nodeid($l,$m,$n)
                        if {$n2 <= $n1} { continue }

                        set dxij [expr {$nodecoordx($n2) - $nodecoordx($n1)}]
                        set dyij [expr {$nodecoordy($n2) - $nodecoordy($n1)}]
                        set dzij [expr {$nodecoordz($n2) - $nodecoordz($n1)}]
                        set dist [expr {sqrt($dxij*$dxij + $dyij*$dyij + $dzij*$dzij)}]

                        if {$dist <= $horizon && $dist > 1.0e-9} {
                            element truss [incr eleID] $n1 $n2 $area $matTag_concrete
                            incr bondsCreated
                        }
                    }
                }
            }
        }
    }
}

puts "创建连接单元完成: 共创建 $bondsCreated 个 bond 单元"
