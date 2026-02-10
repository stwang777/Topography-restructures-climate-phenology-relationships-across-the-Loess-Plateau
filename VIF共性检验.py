import pandas as pd
from statsmodels.stats.outliers_influence import variance_inflation_factor


def calculate_vif(file_path):
    try:
        # 读取 CSV 文件
        data = pd.read_csv(file_path)

        # 分离自变量和因变量
        y = data['IRSEI']
        X = data.drop('IRSEI', axis=1)

        # 计算 VIF
        vif_data = pd.DataFrame()
        vif_data["feature"] = X.columns
        vif_data["VIF"] = [variance_inflation_factor(X.values, i)
                           for i in range(len(X.columns))]

        # 添加判断结果列
        def vif_judgment(vif):
            if vif < 5:
                return "不存在显著多重共线性"
            elif 5 <= vif < 10:
                return "可能存在一定多重共线性"
            else:
                return "存在严重多重共线性"

        vif_data["判断结果"] = vif_data["VIF"].apply(vif_judgment)

        return vif_data
    except FileNotFoundError:
        print("错误: 文件未找到，请检查文件路径。")
    except KeyError:
        print("错误: 数据中不存在 'MCI' 列，请检查数据。")
    except Exception as e:
        print(f"错误: 发生了一个未知错误: {e}")


if __name__ == "__main__":
    file_path = r"D:\mydata\x.csv"
    vif_result = calculate_vif(file_path)
    if vif_result is not None:
        print("方差膨胀因子（VIF）结果：")
        print(vif_result)

        # 导出结果到 CSV 文件
        output_file = 'D:\\mydata\\vif_results.csv'
        vif_result.to_csv(output_file, index=False)
        print(f"结果已导出到 {output_file}")
