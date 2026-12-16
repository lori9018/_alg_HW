# q3：n 變數數值微分（梯度）與積分（超體積）

**AI 聲明**：本程式與文件由 AI（Gemini）協助產生，經人工檢視修改。

## 微分：多變數梯度（Gradient）

對於 $n$ 變數純量函數 $f(\mathbf{x}) = f(x_1, x_2, \dots, x_n)$，其在點 $\mathbf{x}$ 的梯度 $\nabla f(\mathbf{x})$ 是由各座標軸的一階偏導數所組成的向量，指向函數值上升最快的方向：

$$\nabla f(\mathbf{x}) = \left( \frac{\partial f}{\partial x_1}, \frac{\partial f}{\partial x_2}, \dots, \frac{\partial f}{\partial x_n} \right)$$

數值計算時，每次僅對第 $i$ 個維度加上與減去微小擾動 $h\mathbf{e}_i$（$\mathbf{e}_i$ 為第 $i$ 軸的單位向量），套用中央差分公式：

$$\frac{\partial f}{\partial x_i} \approx \frac{f(\mathbf{x} + h\mathbf{e}_i) - f(\mathbf{x} - h\mathbf{e}_i)}{2h}$$

## 積分：網格中點法與超體積（Hypervolume）

- **多重黎曼積分**：將 $n$ 維積分區域 $\Omega = [a_1, b_1] \times \dots \times [a_n, b_n]$ 的每個維度各自切分為 $k$ 段（第 $d$ 維步長 $h_d = \frac{b_d - a_d}{k}$），整個空間會被切割為 $k^n$ 個微小超長方體，每個網格的超體積為 $\Delta V = \prod_{d=1}^{n} h_d$。取所有網格中心點的函數值加總即得積分近似值：
  $$\int_{\Omega} f(\mathbf{x})\,d\mathbf{x} \approx \Delta V \sum_{i_1=0}^{k-1} \cdots \sum_{i_n=0}^{k-1} f(\mathbf{x}_{i_1, \dots, i_n})$$
- **幾何體的超體積計算**：定義一個指示函數（Indicator Function）$I(\mathbf{x})$，當點 $\mathbf{x}$ 落在目標幾何區域內時回傳 $1$，否則回傳 $0$。對包含該幾何體的外接超長方體做多重積分，即可求得任意形狀（如 $n$ 維超球體 $\sum x_i^2 \le R^2$）的超體積。
- **計算複雜度限制**：網格法的總計算量為 $O(k^n)$，隨著維度 $n$ 增加呈指數成長（即「維度災難」），因此僅適合低維度空間使用。

## 測試結果

```text
∇f(2, 3, 0)              = [12.0, 4.0, 1.0] （正解 [12.0, 4.0, 1.0]）
∬_[0,1]² (x²+y²) dA      = 0.666650 （正解 2/3 ≈ 0.666667）
2D 單位圓面積 (steps=200) = 3.141600 （正解 π ≈ 3.141593）
3D 單位球體積 (steps=40)  = 4.189000 （正解 4π/3 ≈ 4.188790）
所有測試通過！

py q3_grad_integral.py