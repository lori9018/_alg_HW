# q2：蒙地卡羅法算單變數積分
# AI 聲明：本程式由 AI（Gemini）協助產生，經人工檢視修改。

import math
import random


def integral_mc_1d(f, a, b, n=100000):
    """蒙地卡羅平均值法求 ∫_a^b f(x) dx"""
    total = sum(f(random.uniform(a, b)) for _ in range(n))
    return (b - a) * (total / n)


def test():
    random.seed(42)

    f1 = lambda x: x * x
    f_pi = lambda x: 4.0 / (1.0 + x * x)

    res_x2 = integral_mc_1d(f1, 0, 1, n=100000)
    res_sin = integral_mc_1d(math.sin, 0, math.pi, n=100000)
    res_pi = integral_mc_1d(f_pi, 0, 1, n=100000)

    print(f"∫₀¹ x² dx (MC, N=100,000)       = {res_x2:.6f} （正解 1/3 ≈ 0.333333）")
    print(f"∫₀^π sin(x) dx (MC, N=100,000)  = {res_sin:.6f} （正解 2.000000）")
    print(f"∫₀¹ 4/(1+x²) dx (MC, N=100,000) = {res_pi:.6f} （正解 π ≈ 3.141593）")

    # 誤差斷言驗證（蒙地卡羅標準誤差為 O(1/√N)，N=100,000 時容許誤差設為 1e-2）
    assert abs(res_x2 - 1 / 3) < 1e-2
    assert abs(res_sin - 2.0) < 1e-2
    assert abs(res_pi - math.pi) < 1e-2
    print("所有測試通過！")


if __name__ == "__main__":
    test()