# ========= 1. 设置环境与加载包 =========
setwd("D:/Z-data/test/JGFC/test2/class/slope_reclass")  # 设置工作路径

packages <- c("piecewiseSEM", "readr", "DiagrammeR")
lapply(packages, library, character.only = TRUE)

# ========= 2. 数据读取与标准化 =========
data_set <- read_csv("≥9.csv")  # 示例：读取坡度样本数据（包含 slope, tmp, pre, sos）
data_set <- na.omit(data_set)
df <- as.data.frame(scale(data_set))   # 标准化数据

# ========= 3. 定义 PSEM 模型（坡度 -> 温度、降水 -> 植被物候）=========
model_psem <- psem(
  lm(tmp ~ slope, data = df),
  lm(pre ~ slope + tmp, data = df),
  lm(los ~ slope + tmp + pre, data = df)
)

# ========= 4. 提取并输出 R² 值 =========
r_squared <- rsquared(model_psem)

cat("各内生变量的 R² 值如下：\n")
print(r_squared)

# ========= 5. 提取路径系数 =========
coefs <- coefs(model_psem)

coef_extract <- function(response, predictor) {
  coefs[coefs$Response == response & coefs$Predictor == predictor, "Estimate"]
}

slope_tmp <- as.numeric(coef_extract("tmp", "slope"))
slope_pre <- as.numeric(coef_extract("pre", "slope"))
tmp_pre   <- as.numeric(coef_extract("pre", "tmp"))
slope_los <- as.numeric(coef_extract("los", "slope"))
tmp_los   <- as.numeric(coef_extract("los", "tmp"))
pre_los   <- as.numeric(coef_extract("los", "pre"))

# ========= 6. 计算效应值 =========
indirect1 <- slope_tmp * tmp_los             # slope → tmp → los
indirect2 <- slope_pre * pre_los             # slope → pre → los
total_effect <- indirect1 + indirect2 + slope_los  # 总效应 = 间接1 + 间接2 + 直接

# ========= 7. 绘制柱状图 =========
heights <- rbind(
  "间接效应1" = indirect1,
  "间接效应2" = indirect2,
  "直接效应"  = slope_los,
  "总效应"    = total_effect
)

cols <- c("#8CB3D9", "#F4B183", "#90EE90", "#D9D9D9")

bp <- barplot(
  heights,
  beside = TRUE,
  col    = cols,
  ylim   = c(min(0, heights) - 0.05, max(heights) + 0.05),
  names.arg = "≥9°",
  ylab   = "标准化效应",
  main   = "坡度≥9°对LOS的标准化影响效应分解"
)

text(bp, heights + 0.02 * sign(heights), labels = round(heights, 3), cex = 0.9)

legend(
  "topright",
  legend = rownames(heights),
  fill   = cols,
  bty    = "n",
  cex    = 0.9
)

# ========= 8. 绘制路径关系示意图 =========
edge_label <- function(val) paste0(round(val, 2))

grViz(sprintf("
digraph SEM {
  graph [layout = dot, rankdir = LR]
  node [shape = box, style = filled, color = black, fillcolor = lightgray]
  
  slope     [label = 'Slope']
  tmp       [label = 'Temperature']
  pre       [label = 'Precipitation']
  sos       [label = 'LOS']
  
  slope -> tmp [label = '%s']
  slope -> pre [label = '%s']
  tmp   -> pre [label = '%s']
  slope -> los [label = '%s']
  tmp   -> los [label = '%s']
  pre   -> los [label = '%s']
}
",
edge_label(slope_tmp),
edge_label(slope_pre),
edge_label(tmp_pre),
edge_label(slope_los),
edge_label(tmp_los),
edge_label(pre_los)
))
