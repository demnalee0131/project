# ============================================================
# materials.tcl — 材料定义
# ============================================================

uniaxialMaterial Concrete02 $matTag_concrete \
    $fpc_brick $epsc0_brick $fpcu_brick $epsU_brick \
    $lambda $ft_brick $Ets_brick

puts "材料定义完成: Concrete02Pro (tag=$matTag_concrete)"
