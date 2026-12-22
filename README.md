# Credit Risk & Loan Approval Analysis

Phân tích 20.000 hồ sơ vay bằng SQL và trực quan hóa kết quả trong Power BI. Mục tiêu của dự án là tìm hiểu đặc điểm các hồ sơ được duyệt, so sánh các nhóm rủi ro và xem mục đích vay nào chiếm tỷ trọng lớn trong nhóm được duyệt.

**Công cụ:** SQLite, SQL, Python, Power BI

## Câu hỏi phân tích

- Có bao nhiêu hồ sơ được duyệt và tổng số tiền đề nghị của nhóm này là bao nhiêu?
- Tỷ lệ duyệt thay đổi như thế nào theo điểm tín dụng và tỷ lệ nợ trên thu nhập (DTI)?
- Những mục đích vay nào chiếm tỷ trọng lớn trong nhóm hồ sơ được duyệt?
- Nhóm được duyệt và bị từ chối khác nhau thế nào về tiền sử vỡ nợ và điểm rủi ro?

## Kết quả nổi bật

| Chỉ số | Kết quả |
| --- | ---: |
| Tổng hồ sơ | 20.000 |
| Hồ sơ được duyệt | 4.780 (23,90%) |
| Tổng tiền đề nghị của hồ sơ được duyệt | 91.511.711 |
| Hồ sơ có tiền sử vỡ nợ | 10,01% |
| Tỷ lệ duyệt, nhóm DTI dưới 36% | 39,75% |
| Tỷ lệ duyệt, nhóm DTI từ 43% | 0,78% |

Trong nhóm được duyệt, mục đích vay **Home** chiếm 29,61% tổng số tiền đề nghị, tiếp theo là **Debt Consolidation** với 24,74%. Tỷ lệ có tiền sử vỡ nợ là 6,51% ở nhóm được duyệt và 11,10% ở nhóm bị từ chối.

Các kết quả trên mô tả dữ liệu đang có, không chứng minh nguyên nhân hay quy tắc phê duyệt thực tế. Tổng tiền là số tiền *đề nghị*, không phải số tiền đã giải ngân; dữ liệu cũng không ghi rõ đơn vị tiền tệ.

## Dashboard

Dashboard Power BI gồm bốn chỉ số tổng quan, biểu đồ theo nhóm điểm tín dụng và mục đích vay, cùng ma trận điểm tín dụng × DTI. Hai slicer cho phép lọc theo **mục đích vay** và **tình trạng việc làm**.

![Dashboard phân tích rủi ro tín dụng](dashboard_portfolio_final.png)

File Power BI chưa có trong repository này.

## Cách thực hiện

1. Kiểm tra cấu trúc và chất lượng dữ liệu đầu vào, sau đó nạp vào SQLite bằng `run_project.py`.
2. Tạo SQL view để chuẩn hóa các chỉ số và chia nhóm điểm tín dụng, DTI và điểm rủi ro.
3. Viết các truy vấn cho KPI, phân khúc, so sánh quyết định duyệt và mức độ tập trung theo mục đích vay. Các truy vấn sử dụng `CASE`, CTE, window functions và `DENSE_RANK`.
4. Xuất dữ liệu phục vụ Power BI và tạo các measures, biểu đồ, slicer cho dashboard.

## Cấu trúc repository

```text
├── run_project.py           # Nạp dữ liệu và chạy báo cáo SQL
├── sql/
│   ├── 01_views.sql         # View và các nhóm phân tích
│   └── reports/             # Các truy vấn phân tích
├── POWER_BI.md              # Hướng dẫn dựng dashboard và DAX
└── powerbi_theme.json       # Theme dashboard
```

## Chạy phân tích

Cần Python 3 và SQLite có hỗ trợ window functions. Pipeline dùng thư viện chuẩn của Python.

1. Đặt file `Loan.csv` đúng cấu trúc dữ liệu đầu vào vào thư mục gốc của dự án.
2. Chạy `python run_project.py`.
3. Kết quả được xuất vào thư mục `output/`. Script sẽ ghi đè database và các báo cáo do nó tạo.

**Lưu ý:** `Loan.csv` chưa được đưa lên repository, vì vậy hiện chưa thể chạy lại phân tích chỉ từ các file trên GitHub. Xem thêm [hướng dẫn Power BI](POWER_BI.md) để biết các measures và cách dựng báo cáo.

## Giới hạn dữ liệu

- Bộ dữ liệu chưa có thông tin rõ về nguồn, cách lấy mẫu, đơn vị tiền tệ và định nghĩa đầy đủ của `RiskScore`.
- Ngày hồ sơ trải từ năm 2018 đến 2072, có nhiều ngày trong tương lai; không dùng dữ liệu ngày để kết luận xu hướng kinh doanh thực tế.
- Không có kết quả trả nợ sau cấp vay, nên không thể tính tỷ lệ vỡ nợ thực tế, PD hay ECL. `PreviousLoanDefaults` chỉ thể hiện tiền sử vỡ nợ.
- Các ngưỡng chia nhóm điểm tín dụng và DTI được chọn để phân tích mô tả, không phải chính sách tín dụng đã được xác nhận.

