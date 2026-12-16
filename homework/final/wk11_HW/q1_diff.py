# q1：單變數數值微分與積分
# AI 聲明：本程式由 AI（Gemini）協助產生，經人工檢視修改。

import math


def diff(f, x, h=1e-5):
    """中央差分求 f'(x)"""
    return (f(x + h) - f(x - h)) / (2 * h)


def integral_midpoint(f, a, b, n=10000):
    """中點黎曼和求 ∫_a^b f(x) dx"""
    h = (b - a) / n
    return h * sum(f(a + (i + 0.5) * h) for i in range(n))


def integral_simpson(f, a, b, n=1000):
    """辛普森法求 ∫_a^b f(x) dx（n 必須為偶數）"""
    if n % 2 == 1:
        n += 1
    h = (b - a) / n
    s = f(a) + f(b)
    for i in range(1, n):
        s += f(a + i * h) * (4 if i % 2 == 1 else 2)
    return s * h / 3


def test():
    f = lambda x: x * x

    # 微分測試
    df_x2 = diff(f, 2)
    df_sin = diff(math.sin, math.pi / 3)
    print(f"f(x)=x^2, f'(2)          = {df_x2:.10f} （正解 4）")
    print(f"f(x)=sin(x), f'(π/3)    = {df_sin:.10f} （正解 0.5）")

    # 積分測試
    int_mid_x2 = integral_midpoint(f, 0, 1)
    int_simp_x2 = integral_simpson(f, 0, 1)
    int_mid_sin = integral_midpoint(math.sin, 0, math.pi)
    int_simp_sin = integral_simpson(math.sin, 0, math.pi)

    print(f"∫₀¹ x² dx (midpoint)    = {int_mid_x2:.10f} （正解 1/3）")
    print(f"∫₀¹ x² dx (simpson)     = {int_simp_x2:.10f} （正解 1/3）")
    print(f"∫₀^π sin(x) dx (mid)    = {int_mid_sin:.10f} （正解 2）")
    print(f"∫₀^π sin(x) dx (simp)   = {int_simp_sin:.10f} （正解 2）")

    # 誤差斷言驗證
    assert abs(df_x2 - 4) < 1e-8
    assert abs(df_sin - 0.5) < 1e-8
    assert abs(int_mid_x2 - 1 / 3) < 1e-7
    assert abs(int_simp_x2 - 1 / 3) < 1e-12
    assert abs(int_mid_sin - 2) < 1e-7
    assert abs(int_simp_sin - 2) < 1e-11
    print("所有測試通過！")


if __name__ == "__main__":
    test()