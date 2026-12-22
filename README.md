# Credit Risk & Loan Approval Analysis

**SQL · SQLite · Power BI · Credit Risk Analytics**

Dự án phân tích 20.000 hồ sơ vay để tìm hiểu quyết định phê duyệt, phân khúc rủi ro tín dụng và mức độ tập trung theo mục đích vay. Dữ liệu được kiểm tra và tổng hợp bằng SQL, sau đó trực quan hóa trong Power BI với bộ lọc tương tác.

> **Phạm vi:** Đây là phân tích mô tả trên hồ sơ đề nghị vay. Dữ liệu không có kết quả trả nợ sau khi cấp vay, vì vậy dự án không tính xác suất vỡ nợ hay hiệu quả thực tế của danh mục.

## Dashboard

![Credit risk dashboard](output/dashboard_portfolio_final.png)

Dashboard được xây dựng theo luồng đọc từ tổng quan xuống chi tiết:

- **KPI:** số hồ sơ, tỷ lệ duyệt, giá trị đề nghị của hồ sơ được duyệt và tỷ lệ hồ sơ có tiền sử vỡ nợ.
- **Phân khúc:** tỷ lệ duyệt theo nhóm điểm tín dụng và giá trị đề nghị được duyệt theo mục đích vay.
- **Ma trận:** tỷ lệ duyệt và số hồ sơ theo tổ hợp điểm tín dụng × tổng tỷ lệ nợ trên thu nhập (DTI).
- **Bộ lọc:** mục đích vay và tình trạng việc làm. Chọn một nhóm trên biểu đồ cũng cho phép xem các chỉ số liên quan.

Mở [Credit Risk Dashboard.pbix](Credit%20Risk%20Dashboard.pbix) bằng Power BI Desktop để tương tác, hoặc xem [ảnh dashboard](output/dashboard_portfolio_final.png). Các thẻ tiền và số hồ sơ được Power BI làm tròn; số chính xác nằm trong báo cáo SQL.

## Bài toán nghiệp vụ

Một nhóm phân tích tín dụng cần hiểu đặc điểm của các hồ sơ được duyệt và bị từ chối, đồng thời xác định những phân khúc nên được xem xét kỹ hơn trong quá trình thẩm định.

Dự án trả lời bốn câu hỏi:

1. Tỷ lệ duyệt và tổng giá trị đề nghị vay của các hồ sơ được duyệt là bao nhiêu?
2. Tỷ lệ duyệt thay đổi thế nào theo điểm tín dụng, DTI và tình trạng việc làm?
3. Các nhóm điểm tín dụng × DTI có quy mô và tỷ lệ duyệt khác nhau ra sao?
4. Mục đích vay nào chiếm tỷ trọng lớn nhất trong giá trị đề nghị của nhóm được duyệt?

## Kết quả chính

| Chỉ số | Kết quả | Diễn giải |
| --- | ---: | --- |
| Tổng hồ sơ | 20.000 | Một dòng cho mỗi hồ sơ trong CSV |
| Hồ sơ được duyệt | 4.780 | Tỷ lệ duyệt **23,90%** |
| Giá trị đề nghị của hồ sơ được duyệt | 91.511.711 | Đơn vị tiền tệ chưa được xác định |
| Tỷ lệ có tiền sử vỡ nợ | 10,01% | Trên toàn bộ hồ sơ; không phải vỡ nợ sau cấp vay |
| Tỷ lệ duyệt: DTI <36% | 39,75% | 11.773 hồ sơ |
| Tỷ lệ duyệt: DTI ≥43% | 0,78% | 6.554 hồ sơ |

Một số quan sát bổ sung:

- Nhóm được duyệt có tỷ lệ ghi nhận tiền sử vỡ nợ **6,51%**, so với **11,10%** trong nhóm bị từ chối.
- Khoản vay cho mục đích **Home** chiếm **29,61%** tổng giá trị đề nghị của nhóm được duyệt; **Debt Consolidation** chiếm **24,74%**.
- `RiskScore` trung bình là **40,13** trong nhóm được duyệt và **54,11** trong nhóm bị từ chối. Ý nghĩa và chiều của điểm chưa được xác nhận bằng data dictionary.

Những chênh lệch này là quan sát trong dữ liệu, không chứng minh quan hệ nhân quả hoặc quy tắc phê duyệt thực tế. Đặc biệt, một số ô trong ma trận có ít hồ sơ; cần đọc số lượng cùng tỷ lệ.

## Dữ liệu và định nghĩa chỉ số

Nguồn đầu vào là `Loan.csv` và notebook EDA `eda.ipynb` được cung cấp cùng dự án. Mỗi dòng trong CSV đại diện cho một hồ sơ, gồm ngày nộp, thông tin thu nhập và việc làm, đặc điểm khoản vay, lịch sử tín dụng, quyết định duyệt và `RiskScore`.

| Trường / chỉ số | Định nghĩa sử dụng trong dự án |
| --- | --- |
| `LoanApproved` | Cờ quyết định duyệt: 1 là duyệt, 0 là từ chối. |
| Approval rate | Số hồ sơ được duyệt / tổng số hồ sơ trong ngữ cảnh lọc. |
| Approved requested amount | Tổng `LoanAmount` của hồ sơ được duyệt; không khẳng định đã giải ngân. |
| `PreviousLoanDefaults` | Cờ có tiền sử vỡ nợ; trung bình của cờ 0/1 là tỷ lệ hồ sơ có tiền sử này. |
| `TotalDebtToIncomeRatio` | Tổng DTI được dùng để phân nhóm; 0,36 tương ứng 36%. |
| `RiskScore` | Điểm có sẵn trong dữ liệu; chưa rõ phương pháp tạo và chiều rủi ro. |

Để so sánh mô tả, SQL chia nhóm theo các ngưỡng **minh họa**, không đại diện chính sách tín dụng hay mô hình đã hiệu chỉnh:

| Biến | Nhóm |
| --- | --- |
| Credit score | `<580`, `580–669`, `≥670` |
| Total DTI | `<36%`, `36%–<43%`, `≥43%` |
| RiskScore | `<45`, `45–<55`, `≥55` |

## Quy trình phân tích

```text
Loan.csv + eda.ipynb
        ↓
Kiểm tra schema và nạp dữ liệu vào SQLite
        ↓
SQL view: định nghĩa chỉ số và phân nhóm
        ↓
Báo cáo SQL: chất lượng dữ liệu, KPI, phân khúc và tập trung
        ↓
CSV cấp hồ sơ → Power BI Desktop → dashboard tương tác
```

1. **Khảo sát dữ liệu:** notebook gốc xem phân phối các biến và tương quan với `RiskScore`.
2. **Chuẩn bị:** `run_project.py` kiểm tra thứ tự cột, giá trị rỗng, ngày và kiểu dữ liệu trước khi nạp vào SQLite.
3. **Phân tích SQL:** view và các truy vấn sử dụng `CASE`, `GROUP BY`, CTE, window functions, `DENSE_RANK` và `NULLIF` để phân khúc và tính tỷ trọng.
4. **Trực quan hóa:** Power BI đọc bảng hồ sơ xuất từ SQL; DAX tính KPI theo bộ lọc hiện tại.
5. **Kiểm tra:** đối chiếu tổng 20.000 hồ sơ, 4.780 hồ sơ duyệt, tổng giá trị đề nghị được duyệt và kết quả slicer với truy vấn SQL.

## Cấu trúc dự án

```text
├── Loan.csv                         # Dữ liệu đầu vào
├── eda.ipynb                        # Notebook khảo sát ban đầu
├── run_project.py                   # Nạp SQLite và xuất báo cáo SQL
├── Credit Risk Dashboard.pbix       # Dashboard Power BI
├── powerbi_theme.json               # Theme Power BI
├── POWER_BI.md                      # Hướng dẫn dựng dashboard và DAX
├── sql/
│   ├── 01_views.sql                 # View cấp hồ sơ và các phân khúc
│   └── reports/
│       ├── 01_data_quality.sql      # Kiểm tra chất lượng dữ liệu
│       ├── 02_portfolio_kpis.sql    # KPI toàn bộ hồ sơ
│       ├── 03_risk_segments.sql     # Phân khúc rủi ro
│       ├── 04_decision_drivers.sql  # So sánh duyệt / từ chối
│       ├── 05_risk_matrix.sql      # Ma trận credit score × DTI
│       ├── 06_purpose_concentration.sql
│       ├── 07_monthly_monitoring.sql
│       └── 08_powerbi_applications.sql
└── output/
    ├── 01_data_quality.csv … 08_powerbi_applications.csv
    └── dashboard_portfolio_final.png
```

`dashboard_preview.html` là bản xem trước độc lập đã nhúng dữ liệu tại thời điểm tạo. Dashboard Power BI trong file `.pbix` là phiên bản chính; bản HTML không tự cập nhật khi dữ liệu nguồn thay đổi.

## Chạy lại dự án

**Yêu cầu:** Python 3, SQLite đi kèm Python có hỗ trợ window functions (SQLite ≥3.25), và Power BI Desktop nếu muốn mở báo cáo tương tác. Pipeline Python chỉ dùng thư viện chuẩn.

1. Mở terminal tại thư mục dự án.
2. Chạy:

   ```powershell
   python run_project.py
   ```

3. Script tạo lại `output/loan_risk.sqlite`, tạo view và xuất các báo cáo CSV vào `output/`. Các file báo cáo và database do script quản lý sẽ bị ghi đè khi chạy lại; `Loan.csv` và `eda.ipynb` được giữ nguyên.
4. Mở file `.pbix` trong Power BI Desktop. Nếu chuyển dự án sang máy hoặc thư mục khác, vào **Transform data → Data source settings** để cập nhật đường dẫn tới `output/08_powerbi_applications.csv`, sau đó chọn **Refresh**.

Có thể mở database SQLite bằng DB Browser for SQLite hoặc công cụ SQL tương thích. `application_id` được tạo từ thứ tự dòng CSV và chỉ ổn định khi thứ tự nguồn không đổi.

## Chất lượng dữ liệu và giới hạn

- **Nguồn và định nghĩa:** hai tệp đầu vào không cung cấp data dictionary, đơn vị tiền tệ hay thông tin về cách lấy mẫu. Không thể khẳng định dữ liệu đại diện cho khách hàng thực tế.
- **Ngày hồ sơ:** dữ liệu chạy từ `2018-01-01` đến `2072-10-03`, với một hồ sơ mỗi ngày. Có **16.722** ngày sau mốc kiểm tra cố định `2026-12-22`; báo cáo theo tháng dùng để rà soát dữ liệu, không dùng để kết luận xu hướng kinh doanh thực tế.
- **Đối chiếu tài chính:** **4.801** dòng có `NetWorth` khác `TotalAssets - TotalLiabilities` quá 1 đơn vị; **195** dòng có `MonthlyIncome` khác `AnnualIncome / 12` quá 1 đơn vị. Cần xác minh định nghĩa trước khi kết luận đây là lỗi.
- **Kết quả tín dụng:** dữ liệu không cho biết khoản vay được duyệt có giải ngân hay không, cũng không có kết quả trả nợ sau cấp vay. Vì vậy không thể tính dư nợ, default rate tương lai, PD, LGD hay ECL từ bộ dữ liệu này.
- **Kiểm tra trùng:** báo cáo chất lượng chỉ kiểm tra các nhóm trùng theo một tập cột lựa chọn, không xác nhận trùng hoàn toàn. Báo cáo phân khúc dạng long lặp lại mỗi hồ sơ qua các loại phân khúc, nên không cộng số lượng giữa các loại.

## Công cụ và kỹ năng

**SQLite / SQL:** thiết kế view, làm sạch và kiểm tra dữ liệu, phân khúc bằng `CASE`, tổng hợp, CTE, window functions và xếp hạng mức độ tập trung.  
**Power BI:** xây dựng data model đơn bảng, DAX measures, KPI cards, slicers, biểu đồ và ma trận tương tác.  
**Python:** nạp dữ liệu, kiểm tra kiểu và tự động chạy các báo cáo SQL bằng thư viện chuẩn.
