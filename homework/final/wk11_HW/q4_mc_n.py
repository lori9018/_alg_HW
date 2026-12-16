# q4：蒙地卡羅法算 n 變數積分
# AI 聲明：本程式由 AI（Gemini）協助產生，經人工檢視修改。

import math
import random


def integral_mc_nd(f, low, high, n=300000):
    """蒙地卡羅法求 n 變數多重積分 ∫_[low, high] f(x) dx"""
    dim = len(low)
    volume = math.prod(high[d] - low[d] for d in range(dim))

    total = 0.0
    for _ in range(n):
        point = [random.uniform(low[d], high[d]) for d in range(dim)]
        total += f(point)

    return volume * (total / n)


def test():
    random.seed(42)

    # 1. 二維多重積分測試：∬_[0,1]^2 (x^2 + y^2) dx dy = 2/3
    f_poly = lambda v: v[0] ** 2 + v[1] ** 2
    int_2d = integral_mc_nd(f_poly, [0.0, 0.0], [1.0, 1.0], n=300000)
    print(f"∬_[0,1]² (x²+y²) dA (MC)  = {int_2d:.6f} （正解 2/3 ≈ 0.666667）")

    # 2. 3D 單位球超體積測試：理論值 = 4π/3 ≈ 4.188790
    unit_ball = lambda v: 1.0 if sum(c * c for c in v) <= 1.0 else 0.0
    vol_3d = integral_mc_nd(unit_ball, [-1.0] * 3, [1.0] * 3, n=300000)
    exact_vol_3d = (4.0 / 3.0) * math.pi
    print(f"3D 單位球體積 (MC)        = {vol_3d:.6f} （正解 4π/3 ≈ {exact_vol_3d:.6f}）")

    # 3. 4D 單位超球體積測試：理論值 = π²/2 ≈ 4.934802
    vol_4d = integral_mc_nd(unit_ball, [-1.0] * 4, [1.0] * 4, n=300000)
    exact_vol_4d = (math.pi ** 2) / 2.0
    print(f"4D 單位超球體積 (MC)      = {vol_4d:.6f} （正解 π²/2 ≈ {exact_vol_4d:.6f}）")

    # 誤差斷言驗證
    assert abs(int_2d - 2.0 / 3.0) < 1e-2
    assert abs(vol_3d - exact_vol_3d) < 3e-2
    assert abs(vol_4d - exact_vol_4d) < 4e-2
    print("所有測試通過！")


if __name__ == "__main__":
    test()