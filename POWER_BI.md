# Hướng dẫn dựng Power BI

Chạy `python run_project.py`, sau đó dùng **Get data → Text/CSV** nạp `output/08_powerbi_applications.csv` thành bảng `Applications`. Đặt `ApplicationDate` là Date; LoanApproved, PreviousLoanDefaults, BankruptcyHistory là Whole number; các cột tiền/điểm/tỷ lệ là Decimal number. Nếu dùng CSV phân khúc hoặc ma trận tổng hợp, không nối chúng với bảng hồ sơ để tránh nhân dòng. Không cần file PBIX để tái tạo các báo cáo SQL.

Tạo measures trong bảng `Applications`:

```DAX
Applications = COUNTROWS('Applications')
Approved Applications = SUM('Applications'[LoanApproved])
Approval Rate = DIVIDE([Approved Applications], [Applications])
Requested Amount = SUM('Applications'[LoanAmount])
Approved Requested Amount = SUM('Applications'[approved_requested_amount])
Prior Default Rate = AVERAGE('Applications'[PreviousLoanDefaults])
Approved Prior Default Rate =
    CALCULATE([Prior Default Rate], 'Applications'[LoanApproved] = 1)
Average Risk Score = AVERAGE('Applications'[RiskScore])
```

Định dạng ba tỷ lệ là Percentage; tiền hiển thị số, không gắn ký hiệu tiền tệ khi chưa biết đơn vị. `PreviousLoanDefaults` là cờ 0/1 nên trung bình bằng tỷ lệ có tiền sử vỡ nợ.

Gợi ý một trang **Credit risk & approval**:

1. Cards: Applications, Approval Rate, Approved Requested Amount, Prior Default Rate.
2. Column chart: `credit_band` theo trục, Approval Rate làm giá trị; hiển thị thêm Applications trong tooltip.
3. Matrix: hàng `credit_band`, cột `dti_band`, giá trị Approval Rate và Applications; tô màu theo Approval Rate, giữ số lượng để nhận diện ô nhỏ.
4. Bar chart: `LoanPurpose` và Approved Requested Amount; tooltip gồm Applications và Prior Default Rate.
5. Slicers: EmploymentStatus, LoanPurpose. Với lịch, chỉ dùng để rà soát chất lượng; không trình bày xu hướng theo tháng như dữ liệu vận hành thực tế.

Thêm ghi chú rõ trên dashboard: ngưỡng là minh họa; prior default không phải default sau cấp vay; số tiền là giá trị đề nghị của hồ sơ được duyệt; ngày và nguồn cần được xác minh. Các thước đo thay đổi theo filter context, vì thế không cộng các tỷ lệ giữa nhóm.
