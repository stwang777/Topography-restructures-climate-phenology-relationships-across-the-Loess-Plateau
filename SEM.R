###############################
# 1. 加载包、读数据、拟合模型  #
###############################
library(lavaan)
library(dplyr)

# 读取并清洗数据
data <- read.csv("D:/Z-data/test3/jgfc/los_合并.csv")
data <- na.omit(data)

# 定义 SEM
model <- '
  tmp ~ slope + aspect + dem
  pre ~ slope + aspect + dem
  los ~ tmp + pre
  los ~ slope + aspect + dem
'

# 拟合
fit <- sem(model, data = data)

#####################################
# 2. 计算标准化系数与间接效应数值   #
#####################################
std_est <- parameterEstimates(fit, standardized = TRUE) %>%
  filter(op == "~") %>%
  select(lhs, rhs, std.all)

# 便捷函数：抓取某条路径的标准化系数
get_coef <- function(lhs, rhs) {
  std_est$std.all[std_est$lhs == lhs & std_est$rhs == rhs]
}

# 计算两条间接路径与总效应
get_indirect <- function(from_var) {
  a1 <- get_coef("tmp", from_var)
  b1 <- get_coef("los", "tmp")
  a2 <- get_coef("pre", from_var)
  b2 <- get_coef("los", "pre")
  c(indirect1 = a1 * b1,
    indirect2 = a2 * b2,
    total     = a1 * b1 + a2 * b2)
}

slope_eff  <- get_indirect("slope")
aspect_eff <- get_indirect("aspect")
dem_eff    <- get_indirect("dem")

#####################################
# 3. 图①：并列柱状图（间接效应）   #
#####################################
effect_mat <- matrix(
  c(slope_eff, aspect_eff, dem_eff),
  nrow = 3, byrow = FALSE,
  dimnames = list(
    c("间接效应1(tmp)", "间接效应2(pre)", "总间接效应"),
    c("坡度", "坡向", "海拔")
  )
)

barplot(
  effect_mat,
  beside      = TRUE,
  col         = c("pink", "lightblue", "lightgreen"),
  ylim        = c(min(effect_mat), max(effect_mat) * 1.1),
  ylab        = "标准化效应值",
  main        = "坡度、坡向、海拔对 LOS 的间接效应",
  legend.text = rownames(effect_mat),
  args.legend = list(x = "topright", inset = 0.02)
)

#############################################
# 4. 图②：路径示意图（间接调控温度/降水） #
#############################################
#——准备系数——#
coef_list <- list(
  slope_tmp   = round(get_coef("tmp", "slope"), 3),
  slope_pre   = round(get_coef("pre", "slope"), 3),
  aspect_tmp  = round(get_coef("tmp", "aspect"), 3),
  aspect_pre  = round(get_coef("pre", "aspect"), 3),
  dem_tmp     = round(get_coef("tmp", "dem"), 3),
  dem_pre     = round(get_coef("pre", "dem"), 3),
  tmp_los     = round(get_coef("los", "tmp"), 3),
  pre_los     = round(get_coef("los", "pre"), 3)
)

#——绘图画布——#
plot(c(0, 10), c(0, 10), type = "n", axes = FALSE, xlab = "",
     ylab = "", main = "坡度/坡向/海拔经温度和降水间接调控 LOS 的路径图")

#——绘节点——#
# 左侧：地形因子
left_nodes <- c("坡度", "坡向", "海拔")
left_y     <- c(8, 5, 2)
for (i in 1:3) {
  rect(0.2, left_y[i] - 0.6, 1.8, left_y[i] + 0.6, col = "lightgrey", border = "black")
  text(1, left_y[i], left_nodes[i], cex = 0.9)
}

# 中间：气候因子
mid_nodes <- c("温度", "降水")
mid_y     <- c(7, 3)
for (i in 1:2) {
  rect(4.2, mid_y[i] - 0.6, 5.8, mid_y[i] + 0.6, col = "lightyellow", border = "black")
  text(5, mid_y[i], mid_nodes[i], cex = 0.9)
}

# 右侧：LOS
rect(8.2, 4.4, 9.8, 5.6, col = "lightblue", border = "black")
text(9, 5, "LOS", cex = 1)

#——绘箭头及系数——#
arrow_len <- 0.1  # 箭头长度
# 地形 → 温度/降水
for (i in 1:3) {
  # → 温度
  arrows(1.8, left_y[i], 4.2, 7, length = arrow_len)
  text(3.1, (left_y[i] + 7) / 2 + 0.3,
       coef_list[[c("slope_tmp", "aspect_tmp", "dem_tmp")[i]]], cex = 0.75)
  # → 降水
  arrows(1.8, left_y[i], 4.2, 3, length = arrow_len)
  text(3.1, (left_y[i] + 3) / 2 - 0.3,
       coef_list[[c("slope_pre", "aspect_pre", "dem_pre")[i]]], cex = 0.75)
}

# 温度/降水 → LOS
arrows(5.8, 7, 8.2, 5, length = arrow_len)
text(7, 6.2, coef_list$tmp_los, cex = 0.8)

arrows(5.8, 3, 8.2, 5, length = arrow_len)
text(7, 4.2, coef_list$pre_los, cex = 0.8)

#############################################
# 5. （可选）打印数值，便于核对           #
#############################################
cat("坡度间接效应：\n");  print(slope_eff)
cat("坡向间接效应：\n");  print(aspect_eff)
cat("海拔间接效应：\n");  print(dem_eff)
