# q6：蒙地卡羅法 integral_mc(f, low, high)，支援 n 維任意（1/2/5/100 維）
# AI 聲明：本程式由 AI（Gemini）協助產生，經人工檢視修改。

import math
import random


def integral_mc(f, low, high, n=100000):
    """
    通用 n 維蒙地卡羅積分：∫_[low, high] f(x) dx
    支援 1/2/5/100 維等任意維度，收斂速度為 O(1/√N)，不受維度災難影響。
    """
    dim = len(low)
    if dim != len(high):
        raise ValueError("low 與 high 的維度必須一致")

    volume = math.prod(high[d] - low[d] for d in range(dim))

    total = 0.0
    for _ in range(n):
        point = [random.uniform(low[d], high[d]) for d in range(dim)]
        total += f(point)

    return volume * (total / n)


def test():
    random.seed(42)

    # 測試函數同 Q5：f(x_1, ..., x_n) = sum(x_i^2)，積分區域 [0, 1]^n
    # 理論解析解：∫_[0,1]^n (x_1^2 + ... + x_n^2) dx = n / 3
    sum_sq = lambda v: sum(c * c for c in v)

    dims = [1, 2, 5, 100]
    results = {}

    print(f"{'維度 (n)':<8} | {'抽樣數 (N)':<10} | {'MC 積分估算值':<16} | {'理論正解 (n/3)':<16} | {'絕對誤差':<12}")
    print("-" * 74)

    for n in dims:
        low = [0.0] * n
        high = [1.0] * n
        approx = integral_mc(sum_sq, low, high, n=100000)
        exact = n / 3.0
        err = abs(approx - exact)
        results[n] = (approx, exact, err)
        print(f"{n:<8} | {100000:<10} | {approx:<16.6f} | {exact:<16.6f} | {err:<12.6f}")

    # 誤差斷言驗證（即使在 100 維空間，10 萬次抽樣仍能穩定收斂至正解附近）
    assert results[1][2] < 1e-2
    assert results[2][2] < 1e-2
    assert results[5][2] < 2e-2
    assert results[100][2] < 0.2
    print("\n所有測試通過！")


if __name__ == "__main__":
    test()