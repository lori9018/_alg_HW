# q3：n 變數數值微分（梯度）與積分（超體積）
# AI 聲明：本程式由 AI（Gemini）協助產生，經人工檢視修改。

import itertools
import math


def gradient(f, x, h=1e-5):
    """n 變數中央差分法求梯度向量 ∇f(x)"""
    grad = []
    x_list = list(x)
    for i in range(len(x_list)):
        x_plus = x_list.copy()
        x_minus = x_list.copy()
        x_plus[i] += h
        x_minus[i] -= h
        grad.append((f(x_plus) - f(x_minus)) / (2 * h))
    return grad


def integral_nd(f, low, high, steps=30):
    """n 變數網格中點黎曼和求多重積分（或配合指示函數求超體積）"""
    dim = len(low)
    hs = [(high[d] - low[d]) / steps for d in range(dim)]
    cell_vol = math.prod(hs)

    axes = [
        [low[d] + (i + 0.5) * hs[d] for i in range(steps)]
        for d in range(dim)
    ]

    total = sum(f(point) for point in itertools.product(*axes))
    return total * cell_vol


def test():
    # 1. 梯度測試：f(x, y, z) = x^2 * y + sin(z) 在 (2, 3, 0) 的梯度
    # 偏導數：∂f/∂x = 2xy = 12, ∂f/∂y = x^2 = 4, ∂f/∂z = cos(z) = 1
    f_grad = lambda v: (v[0] ** 2) * v[1] + math.sin(v[2])
    g = gradient(f_grad, [2.0, 3.0, 0.0])
    print("∇f(2, 3, 0)              =", [round(val, 6) for val in g], "（正解 [12.0, 4.0, 1.0]）")

    # 2. 二維多重積分測試：∬_[0,1]^2 (x^2 + y^2) dx dy = 2/3
    f_poly = lambda v: v[0] ** 2 + v[1] ** 2
    int_2d = integral_nd(f_poly, [0.0, 0.0], [1.0, 1.0], steps=100)
    print(f"∬_[0,1]² (x²+y²) dA      = {int_2d:.6f} （正解 2/3 ≈ 0.666667）")

    # 3. 超體積測試：利用指示函數計算 2D 單位圓面積（π）與 3D 單位球體積（4π/3）
    disk_2d = lambda v: 1.0 if sum(c * c for c in v) <= 1.0 else 0.0
    ball_3d = lambda v: 1.0 if sum(c * c for c in v) <= 1.0 else 0.0

    area_2d = integral_nd(disk_2d, [-1.0, -1.0], [1.0, 1.0], steps=200)
    vol_3d = integral_nd(ball_3d, [-1.0, -1.0, -1.0], [1.0, 1.0, 1.0], steps=60)
    exact_vol_3d = (4.0 / 3.0) * math.pi

    print(f"2D 單位圓面積 (steps=200) = {area_2d:.6f} （正解 π ≈ {math.pi:.6f}）")
    print(f"3D 單位球體積 (steps=40)  = {vol_3d:.6f} （正解 4π/3 ≈ {exact_vol_3d:.6f}）")

    # 誤差斷言驗證
    for approx, exact in zip(g, [12.0, 4.0, 1.0]):
        assert abs(approx - exact) < 1e-8
    assert abs(int_2d - 2.0 / 3.0) < 1e-4
    assert abs(area_2d - math.pi) < 5e-3
    assert abs(vol_3d - exact_vol_3d) < 1e-2
    print("所有測試通過！")


if __name__ == "__main__":
    test()
