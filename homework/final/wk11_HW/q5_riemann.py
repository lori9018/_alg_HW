# q5：黎曼積分法 integral(f, low, high)，支援 n 維任意（1/2/5/100 維）
# AI 聲明：本程式由 AI（Gemini）協助產生，經人工檢視修改。

import itertools
import math


def integral(f, low, high, steps=None, max_evals=100000):
    """
    通用 n 維中點黎曼積分：∫_[low, high] f(x) dx
    - 若未指定 steps，會依據總計算預算 max_evals 自動分配每維度切分數：
      steps = max(1, int(max_evals ** (1 / dim)))
    - 避免高維度（如 100 維）因 k^n 指數爆炸導致記憶體耗盡或程式卡死。
    """
    dim = len(low)
    if dim != len(high):
        raise ValueError("low 與 high 的維度必須一致")

    if steps is None:
        steps = max(1, int(max_evals ** (1.0 / dim)))

    hs = [(high[d] - low[d]) / steps for d in range(dim)]
    cell_vol = math.prod(hs)

    axes = [
        [low[d] + (i + 0.5) * hs[d] for i in range(steps)]
        for d in range(dim)
    ]

    total = sum(f(point) for point in itertools.product(*axes))
    return total * cell_vol


def test():
    # 測試函數：f(x_1, ..., x_n) = sum(x_i^2)，積分區域 [0, 1]^n
    # 理論解析解：∫_[0,1]^n (x_1^2 + ... + x_n^2) dx = n / 3
    sum_sq = lambda v: sum(c * c for c in v)

    dims = [1, 2, 5, 100]
    results = {}

    print(f"{'維度 (n)':<8} | {'每軸切分數':<10} | {'黎曼積分估算值':<16} | {'理論正解 (n/3)':<16} | {'絕對誤差':<12}")
    print("-" * 74)

    for n in dims:
        low = [0.0] * n
        high = [1.0] * n
        steps_used = max(1, int(100000 ** (1.0 / n)))
        approx = integral(sum_sq, low, high, max_evals=100000)
        exact = n / 3.0
        err = abs(approx - exact)
        results[n] = (approx, exact, err)
        print(f"{n:<8} | {steps_used:<10} | {approx:<16.6f} | {exact:<16.6f} | {err:<12.6f}")

    # 驗證各維度計算行為
    assert results[1][2] < 1e-6                  # 1 維極度精準
    assert results[2][2] < 1e-4                  # 2 維高度精準
    assert results[5][2] < 1e-2                  # 5 維每軸僅能切 10 份，誤差開始放大
    assert abs(results[100][0] - 25.0) < 1e-9    # 100 維退化為單一中心點估值 (100 * 0.5^2 = 25.0)
    print("\n所有測試通過！")


if __name__ == "__main__":
    test()